class ChatBackendConfig {
  const ChatBackendConfig({
    required this.baseUrl,
  });

  final String baseUrl;

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  static const current = ChatBackendConfig(
    baseUrl: String.fromEnvironment(
      'CHAT_BACKEND_URL',
      defaultValue: '',
    ),
  );
}
