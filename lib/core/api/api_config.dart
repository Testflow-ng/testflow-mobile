class ApiConfig {
  ApiConfig._();

  /// The Cloudflare gateway in front of the backend.
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://api.testflow.com.ng',
  );

  /// The backend's Google *web* OAuth client. The phone's Google sheet issues
  /// its ID token for this audience so the backend can verify it. Public, not
  /// a secret.
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '269430353155-i87ouh9mvs1rubce29backr1pdblmf2e.apps.googleusercontent.com',
  );
}
