abstract final class AppEnvironment {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://qrztidzfjrclrjcrsajq.supabase.co',
  );

  // Publishable keys are designed to be included in public client apps.
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_A_QLMk-Nfni2NxTzDUHBmg_y58HHRpy',
  );

  static const egovApiBaseUrl = String.fromEnvironment(
    'EGOV_API_BASE_URL',
    defaultValue: 'https://egov-ai-core-ws.oueg.info',
  );

  static const egovAiAccessCode = String.fromEnvironment('EGOV_AI_ACCESS_CODE');

  static const eVerifyClientId = String.fromEnvironment('EVERIFY_CLIENT_ID');
  static const eVerifyClientSecret = String.fromEnvironment(
    'EVERIFY_CLIENT_SECRET',
  );
  static const eVerifyPublicKey = String.fromEnvironment('EVERIFY_PUBLIC_KEY');
  static const eMessageAccessToken = String.fromEnvironment(
    'EMESSAGE_ACCESS_TOKEN',
  );
  static const egovPayApiKey = String.fromEnvironment('EGOVPAY_API_KEY');
  static const egovPaySettlementTemplateUuid = String.fromEnvironment(
    'EGOVPAY_SETTLEMENT_TEMPLATE_UUID',
  );
  static const eReportAccessToken = String.fromEnvironment(
    'EREPORT_ACCESS_TOKEN',
  );
  static const faceLivenessApiKey = String.fromEnvironment(
    'FACE_LIVENESS_API_KEY',
  );
  static const compassApiKey = String.fromEnvironment('COMPASS_API_KEY');
}
