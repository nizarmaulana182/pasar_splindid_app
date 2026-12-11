import '../entities/member_profile.dart';
import '../repositories/settings_repository.dart';

class UpdateMemberProfile {
  const UpdateMemberProfile(this.repository);
  final SettingsRepository repository;

  void execute(MemberProfile profile) {
    if (profile.name.trim().isEmpty || !profile.email.contains('@')) {
      throw ArgumentError('Nama dan email harus diisi dengan benar.');
    }
    repository.saveProfile(profile);
  }
}
