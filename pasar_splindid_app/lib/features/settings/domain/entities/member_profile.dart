class MemberProfile {
  const MemberProfile({
    required this.name,
    required this.email,
    required this.city,
    this.bio = '',
    this.photoAsset = 'assets/images/profile.png',
  });

  final String name;
  final String email;
  final String city;
  final String bio;
  final String photoAsset;
}
