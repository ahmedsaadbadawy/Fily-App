class AppConfig {
  static const String baseUrl = 'https://api.example.com/api/';

  // SAMPLE endpoints: replace per app
  static const String register = 'register';
  static const String login = 'login';
  static const String forgetPassword = 'forget/password';
  static const String checkResetCode = 'code/check/password';
  static const String resendCode = 'resend-code';
  static const String resetPassword = 'reset/password';

  // Pattern for endpoints with parameters:
  // static String fileReview(int fileId) => 'files/$fileId/review';
}
