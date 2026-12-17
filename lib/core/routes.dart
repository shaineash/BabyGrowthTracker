/// Named routes for the whole app.
class Routes {
  Routes._();

  static const splash = '/';
  static const welcome = '/welcome';
  static const signUp = '/sign-up';
  static const login = '/login';
  static const role = '/role';
  static const motherSetup = '/mother-setup';
  static const fatherSetup = '/father-setup';
  static const motherHome = '/mother';
  static const fatherHome = '/father';

  /// Where a logged-in parent should go: choose a role first, then finish the
  /// required setup, then the dashboard.
  static String startFor({required bool hasRole, required bool isMother, required bool setupComplete}) {
    if (!hasRole) return role;
    if (!setupComplete) return isMother ? motherSetup : fatherSetup;
    return isMother ? motherHome : fatherHome;
  }
}