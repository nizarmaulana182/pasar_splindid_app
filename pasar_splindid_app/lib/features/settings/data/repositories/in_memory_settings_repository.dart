import '../../domain/entities/member_profile.dart';
import '../../domain/repositories/settings_repository.dart';

class InMemorySettingsRepository implements SettingsRepository {
  MemberProfile _profile = const MemberProfile(
    name: 'Andi Saputra',
    email: 'andi.saputra@email.com',
    city: 'Kota Malang',
  );
  final List<bool> _preferences = [true, true, false];

  @override
  MemberProfile getProfile() => _profile;

  @override
  void saveProfile(MemberProfile profile) => _profile = profile;

  @override
  List<bool> get notificationPreferences => List.unmodifiable(_preferences);

  @override
  void saveNotificationPreference(int index, bool value) =>
      _preferences[index] = value;
}
