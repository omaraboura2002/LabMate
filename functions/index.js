const admin = require("firebase-admin");
const {onRequest} = require("firebase-functions/v2/https");
const {defineSecret} = require("firebase-functions/params");
const logger = require("firebase-functions/logger");

admin.initializeApp();

const openAiApiKey = defineSecret("OPENAI_API_KEY");

exports.chat = onRequest(
  {
    region: "us-central1",
    cors: true,
    secrets: [openAiApiKey],
    timeoutSeconds: 60,
  },
  async (req, res) => {
    if (req.method !== "POST") {
      logger.warn("Rejected /chat request with invalid method", {
        method: req.method,
      });
      res.status(405).json({error: "Method not allowed"});
      return;
    }

    const authHeader = req.headers.authorization || "";
    let decodedToken = null;
    if (authHeader.startsWith("Bearer ")) {
      const idToken = authHeader.slice("Bearer ".length).trim();
      try {
        decodedToken = await admin.auth().verifyIdToken(idToken);
      } catch (error) {
        logger.warn("Invalid Firebase ID token for /chat", {
          message: error instanceof Error ? error.message : String(error),
        });
      }
    }

    if (!decodedToken) {
      logger.warn("Rejected unauthenticated /chat request");
      res.status(401).json({error: "Unauthorized"});
      return;
    }

    const body = req.body || {};
    const message = String(body.message || "").trim();
    if (!message) {
      res.status(400).json({error: "Message is required"});
      return;
    }

    const locale = String(body.locale || "en");
    const recentResults = Array.isArray(body.recentResults) ? body.recentResults : [];
    const references = Array.isArray(body.references) ? body.references : [];
    const conversation = Array.isArray(body.conversation) ? body.conversation : [];
    const apiKey = openAiApiKey.value();
    if (!apiKey) {
      logger.error("OPENAI_API_KEY secret is missing for /chat");
      res.status(500).json({error: "Chat backend is not configured"});
      return;
    }

    logger.info("Received authenticated /chat request", {
      uid: decodedToken.uid,
      locale,
      recentResultsCount: recentResults.length,
      referenceCount: references.length,
      conversationCount: conversation.length,
    });

    const instructions = buildInstructions(locale);
    const prompt = buildPrompt({
      message,
      recentResults,
      references,
      conversation,
      userId: decodedToken.uid,
    });

    try {
      logger.info("Sending request to OpenAI Responses API", {
        uid: decodedToken.uid,
      });

      const response = await fetch("https://api.openai.com/v1/responses", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Authorization": `Bearer ${apiKey}`,
        },
        body: JSON.stringify({
          model: "gpt-4.1-mini",
          instructions,
          input: [
            {
              role: "user",
              content: [
                {
                  type: "input_text",
                  text: prompt,
                },
              ],
            },
          ],
        }),
      });

      if (!response.ok) {
        const errorBody = await response.text();
        logger.error("OpenAI Responses API failed", {
          uid: decodedToken.uid,
          status: response.status,
          body: errorBody,
        });
        res.status(502).json({
          error: "Upstream AI provider failed",
        });
        return;
      }

      const data = await response.json();
      const text = extractOutputText(data);
      if (!text) {
        logger.error("OpenAI Responses API returned empty text", {
          uid: decodedToken.uid,
          responseId: data.id || null,
        });
        res.status(502).json({
          error: "No response text returned from AI provider",
        });
        return;
      }

      logger.info("Received response from OpenAI Responses API", {
        uid: decodedToken.uid,
        responseId: data.id || null,
        replyLength: text.length,
      });

      res.set("Cache-Control", "no-store");
      res.status(200).json({
        reply: appendDisclaimer(text, locale),
      });
    } catch (error) {
      logger.error("Unexpected /chat failure", {
        uid: decodedToken.uid,
        message: error instanceof Error ? error.message : String(error),
      });
      res.status(500).json({error: "Unexpected server error"});
    }
  },
);

function buildInstructions(locale) {
  const arabic = locale.toLowerCase().startsWith("ar");
  const disclaimer = arabic ?
    "هذه المحادثة تقدم إرشادات تعليمية عامة فقط ولا تقدم تشخيصًا طبيًا." :
    "This chat offers general educational guidance only and does not provide medical diagnosis.";

  return "You are LabMate Coach, an educational assistant inside a medical lab mobile app. " +
    "You must provide only general, non-diagnostic guidance. " +
    "Never diagnose, confirm disease, prescribe treatment, or replace a clinician. " +
    "Use the lab references and saved results provided in the prompt. " +
    "Keep answers concise, supportive, and safe. " +
    "If values seem urgent or critical, recommend contacting a qualified healthcare professional. " +
    `Always preserve the spirit of this disclaimer: ${disclaimer} ` +
    "End every answer with one short disclaimer sentence.";
}

function buildPrompt({
  message,
  recentResults,
  references,
  conversation,
  userId,
}) {
  const conversationText = conversation
      .slice(-6)
      .map((item) => `${item.isBot ? "assistant" : "user"}: ${item.text}`)
      .join("\n");

  const resultText = recentResults.length === 0 ? "No saved results." :
    recentResults.map((result) =>
      `- ${result.name}: ${result.status}${result.value != null ? ` (${result.value} ${result.unit})` : ""} on ${result.date}. Explanation: ${result.explanation}`,
    ).join("\n");

  const referenceText = references.length === 0 ? "No reference summaries." :
    references.map((reference) =>
      `- ${reference.name} (${reference.shortName}): sample=${reference.sampleType}, fasting=${reference.fastingRequirement}, range=${reference.normalRange}, prep=${reference.instructions}, restrictions=${reference.restrictions}`,
    ).join("\n");

  return `User id: ${userId || "guest-or-local"}\n` +
    `Conversation so far:\n${conversationText || "No previous messages."}\n\n` +
    `Latest saved patient results:\n${resultText}\n\n` +
    `Available in-app test reference data:\n${referenceText}\n\n` +
    `User question:\n${message}`;
}

function extractOutputText(data) {
  if (typeof data.output_text === "string" && data.output_text.trim()) {
    return data.output_text.trim();
  }

  const output = Array.isArray(data.output) ? data.output : [];
  const parts = [];

  for (const item of output) {
    const content = Array.isArray(item.content) ? item.content : [];
    for (const block of content) {
      if (typeof block.text === "string" && block.text.trim()) {
        parts.push(block.text.trim());
      }
    }
  }

  return parts.join("\n").trim();
}

function appendDisclaimer(text, locale) {
  const disclaimer = locale.startsWith("ar") ?
    "هذه المعلومات تعليمية فقط ولا تمثل تشخيصًا طبيًا." :
    "This information is educational only and is not a medical diagnosis.";

  return text.includes(disclaimer) ? text : `${text}\n\n${disclaimer}`;
}
