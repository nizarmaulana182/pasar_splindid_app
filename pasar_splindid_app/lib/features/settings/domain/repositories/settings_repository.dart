import '../entities/member_profile.dart';

abstract interface class SettingsRepository {
  MemberProfile getProfile();
  void saveProfile(MemberProfile profile);
  List<bool> get notificationPreferences;
  void saveNotificationPreference(int index, bool value);
}
