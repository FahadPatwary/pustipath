class AiConfig {
  static const String agentEndpoint = String.fromEnvironment(
    'AI_AGENT_ENDPOINT',
    defaultValue: 'https://qpwlc2x2ardok2zpv6m24qwc.agents.do-ai.run',
  );

  static const String agentSecretKey = String.fromEnvironment(
    'AI_AGENT_SECRET_KEY',
    defaultValue: 'd1RyeDbgBPso-IOmZOHXxQTxep2VCuZ_',
  );

  static String get chatCompletionsUrl =>
      '$agentEndpoint/api/v1/chat/completions';
}
