import '../../Model/app/app_state.dart';

class AppController {
  AppController(this.state);
  final AppState state;
  Future<void> chooseLanguage(String language) => state.setLanguage(language);
  Future<void> chooseRole(UserRole role) => state.setRole(role);
}
