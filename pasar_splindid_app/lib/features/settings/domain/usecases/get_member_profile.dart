import '../entities/member_profile.dart';
import '../repositories/settings_repository.dart';

class GetMemberProfile {
  const GetMemberProfile(this.repository);
  final SettingsRepository repository;

  MemberProfile execute() => repository.getProfile();
}
