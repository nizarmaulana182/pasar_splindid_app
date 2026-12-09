import 'package:flutter/foundation.dart';

import '../../domain/entities/member_profile.dart';
import '../../domain/usecases/get_member_profile.dart';
import '../../domain/usecases/get_notification_preferences.dart';
import '../../domain/usecases/update_member_profile.dart';
import '../../domain/usecases/update_notification_preference.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required this.getMemberProfile,
    required this.getNotificationPreferences,
    required this.updateMemberProfile,
    required this.updateNotificationPreferenceUseCase,
  });

  final GetMemberProfile getMemberProfile;
  final GetNotificationPreferences getNotificationPreferences;
  final UpdateMemberProfile updateMemberProfile;
  final UpdateNotificationPreference updateNotificationPreferenceUseCase;
  String phone = '+62 812-3456-7890';
  String _password = 'splendid123';

  MemberProfile get profile => getMemberProfile.execute();
  List<bool> get notificationPreferences =>
      getNotificationPreferences.execute();

  void saveProfile(MemberProfile profile) {
    updateMemberProfile.execute(profile);
    notifyListeners();
  }

  void updateNotificationPreference(int index, bool value) {
    updateNotificationPreferenceUseCase.execute(index, value);
    notifyListeners();
  }

  bool changePassword(String current, String next) {
    if (current != _password || next.length < 8 || next == current) return false;
    _password = next;
    notifyListeners();
    return true;
  }

  bool isCurrentPassword(String value) => value == _password;

  void updateContact({required bool email, required String value}) {
    if (email) {
      final p = profile;
      saveProfile(MemberProfile(name: p.name, email: value, city: p.city, bio: p.bio, photoAsset: p.photoAsset));
    } else {
      phone = value;
      notifyListeners();
    }
  }
}
