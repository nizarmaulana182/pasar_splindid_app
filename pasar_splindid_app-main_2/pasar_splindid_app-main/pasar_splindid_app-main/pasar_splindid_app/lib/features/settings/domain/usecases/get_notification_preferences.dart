import '../repositories/settings_repository.dart';

class GetNotificationPreferences {
  const GetNotificationPreferences(this.repository);
  final SettingsRepository repository;

  List<bool> execute() => repository.notificationPreferences;
}
