class RouteNames {
  RouteNames._();

  // Root
  static const String splash = '/';
  static const String onboarding = '/onboarding';

  // Auth
  static const String login = '/login';
  static const String register = '/register';
  static const String roleSelection = '/role-selection';
  static const String forgotPassword = '/forgot-password';

  // Caller Shell
  static const String callerShell = '/caller';
  static const String callerHome = 'home';
  static const String callerDiscovery = 'discovery';
  static const String callerChat = 'chat';
  static const String callerCall = 'call';
  static const String callerWallet = 'wallet';
  static const String callerProfile = 'profile';

  // Host Shell
  static const String hostShell = '/host';
  static const String hostDashboard = 'dashboard';
  static const String hostChat = 'chat';
  static const String hostCall = 'call';
  static const String hostEarnings = 'earnings';
  static const String hostProfile = 'profile';
  static const String hostSettings = 'settings';

  // Shared Detail Routes
  static const String chatDetail = 'chat/:chatId';
  static const String hostDetail = '/host-detail/:hostId';
  static const String callActive = '/call/active/:callId';
}
