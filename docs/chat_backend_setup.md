# LabMate Chat Backend Setup

This project now uses:

- Flutter app -> Firebase HTTP function `/chat`
- Firebase function -> OpenAI Responses API
- Flutter local fallback replies if backend is unavailable

## Files involved

- `functions/index.js`
- `functions/package.json`
- `firebase.json`
- `lib/features/chatbot/data/backend/medical_chat_backend_service.dart`
- `lib/features/chatbot/application/medical_chat_controller.dart`
- `.vscode/launch.json`
- `chat_backend.local.json`

## 1. Install Firebase CLI

If you do not already have it:

```bash
npm install -g firebase-tools
firebase login
```

## 2. Link the Firebase project

From the repo root:

```bash
firebase use --add
```

Pick the Firebase project used by this app.

## 3. Install Cloud Functions dependencies

From the repo root:

```bash
cd functions
npm install
cd ..
```

## 4. Store the OpenAI API key securely

Use Firebase Secrets, not Flutter `dart-define`, for the OpenAI key:

```bash
firebase functions:secrets:set OPENAI_API_KEY
```

Paste the key when prompted.

## 5. Deploy the chat function

From the repo root:

```bash
firebase deploy --only functions:chat
```

After deployment, Firebase prints a URL like:

```text
https://us-central1-your-project-id.cloudfunctions.net/chat
```

The Flutter app expects the base URL without `/chat`, for example:

```text
https://us-central1-your-project-id.cloudfunctions.net
```

The HTTP function returns a clean JSON payload:

```json
{
  "reply": "..."
}
```

## 6. Configure Flutter to call the backend

Edit `chat_backend.local.json`:

```json
{
  "CHAT_BACKEND_URL": "https://us-central1-your-project-id.cloudfunctions.net"
}
```

Then run the app with:

```bash
flutter run --dart-define-from-file=chat_backend.local.json
```

Or use the VS Code launch target:

- `LabMate (Flutter + Chat Backend)`

## 7. How authentication works

- The Flutter app tries to get the current Firebase ID token.
- If the user is signed in with Firebase, Flutter sends `Authorization: Bearer <token>` to `/chat`.
- The function verifies the token using Firebase Admin SDK.
- If the user is not authenticated, the function returns `401`.
- In that case, Flutter falls back to the local educational reply logic.

This is intentional and safer for production than exposing the AI endpoint publicly.

## 8. Debug logs you should see

### Flutter logs

- `MedicalChatController: request sent to backend service.`
- `MedicalChatController: response received from backend.`
- `MedicalChatController: fallback triggered because backend returned no reply.`
- `MedicalChatController: fallback triggered after backend exception: ...`
- `MedicalChatBackendService: request sent to .../chat`
- `MedicalChatBackendService: response received successfully from backend.`
- `MedicalChatBackendService: backend responded with ...`
- `MedicalChatBackendService: request timed out, backend fallback will be used.`
- `MedicalChatBackendService: no Firebase ID token available, backend request skipped.`

### Firebase Function logs

- `Received authenticated /chat request`
- `Sending request to OpenAI Responses API`
- `Received response from OpenAI Responses API`
- `Rejected unauthenticated /chat request`
- `OpenAI Responses API failed`
- `Unexpected /chat failure`

## 9. How to test

### Test A: backend path

1. Sign in with a real Firebase user in the app.
2. Launch with:

```bash
flutter run --dart-define-from-file=chat_backend.local.json
```

3. Open the `Coach` tab.
4. Ask:

```text
How should I prepare for fasting blood glucose?
```

Expected:

- The response should vary more naturally than the fixed local fallback.
- The reply should still remain non-diagnostic.
- Firebase logs should show authenticated request -> OpenAI request -> response received.
- Flutter logs should show request sent -> response received.

### Test B: fallback path

1. Continue as guest, or sign out.
2. Open `Coach`.
3. Ask the same question.

Expected:

- The backend call is skipped because there is no Firebase ID token.
- The app returns the built-in local rules-based response.
- Flutter logs should show that no Firebase ID token was available and fallback was triggered.

### Test C: backend failure fallback

1. Put a wrong value in `chat_backend.local.json`.
2. Launch the app again.
3. Ask a question in `Coach`.

Expected:

- The HTTP request fails.
- The app falls back to local educational guidance.
- Flutter logs should show request failure or timeout followed by fallback.

## 10. Optional local emulator workflow

You can also run Functions locally:

```bash
cd functions
npm install
cd ..
firebase emulators:start --only functions
```

Then point `CHAT_BACKEND_URL` to the emulator base URL shown by Firebase.

## 11. Notes

- The function uses the OpenAI Responses API.
- The mobile app no longer sends requests directly to OpenAI.
- The backend prompt explicitly forbids diagnosis and preserves a medical disclaimer.
- The client still has a local fallback so the feature remains usable if the backend is down.
