import '../repositories/settings_repository.dart';

class UpdateNotificationPreference {
  const UpdateNotificationPreference(this.repository);
  final SettingsRepository repository;

  void execute(int index, bool value) {
    if (index < 0 || index >= repository.notificationPreferences.length) {
      throw RangeError.index(index, repository.notificationPreferences);
    }
    repository.saveNotificationPreference(index, value);
  }
}
