import 'package:flutter/material.dart';
import 'package:pasar_splindid_app/app/app_scope.dart';
import 'package:pasar_splindid_app/core/widgets/shared_widgets.dart';
import 'package:pasar_splindid_app/features/settings/domain/entities/member_profile.dart';
import 'package:pasar_splindid_app/features/settings/presentation/viewmodels/settings_viewmodel.dart';
import 'package:pasar_splindid_app/features/settings/data/services/ai_chat_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppScope.of(context).dependencies.settingsViewModel,
    builder: (context, _) {
      final SettingsViewModel viewModel = AppScope.of(context)
          .dependencies
          .settingsViewModel;
      final profile = viewModel.profile;
      final preferences = viewModel.notificationPreferences;
      return PageBody(
        children: [
          const PageIntro(
            title: 'Pengaturan',
            description: 'Kelola profil, keamanan, dan preferensi akunmu.',
          ),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE6EEE6),
                        shape: BoxShape.circle,
                      ),
                      child: Avatar(size: 64, asset: profile.photoAsset),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profile.email,
                            style: const TextStyle(fontSize: 10, color: muted),
                          ),
                          const SizedBox(height: 5),
                          const BadgeTag('★ Anggota Senior'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Bergabung sejak Januari 2024 • ${profile.city}',
                  style: TextStyle(fontSize: 10, color: muted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 37,
                        child: FilledButton.icon(
                          onPressed: () => openPage(
                            context,
                            EditProfilePage(profile: profile),
                          ),
                          icon: const Icon(Icons.edit, size: 15),
                          label: const Text(
                            'Edit Profil',
                            style: TextStyle(fontSize: 10),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE8F3E9),
                            foregroundColor: forest,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          const Text(
            'Akun & preferensi',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 9),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              children: [
                SettingsRow(
                  icon: Icons.verified_user_outlined,
                  title: 'Akun & Keamanan',
                  subtitle: 'Kata sandi, nomor telepon, dan privasi',
                  onTap: () => openPage(context, const AccountSecurityPage()),
                ),
                SettingsRow(
                  icon: Icons.notifications_none,
                  title: 'Notifikasi',
                  subtitle: 'Atur kabar yang ingin kamu terima',
                  onTap: () =>
                      openPage(context, const NotificationSettingsPage()),
                ),
                SwitchRow(
                  title: 'Aktivitas komunitas',
                  subtitle: 'Balasan, suka, dan kabar dari grup',
                  value: preferences[0],
                  onChanged: (v) =>
                      viewModel.updateNotificationPreference(0, v),
                ),
                SwitchRow(
                  title: 'Promo & penawaran',
                  subtitle: 'Info produk dan promo dari pedagang',
                  value: preferences[2],
                  onChanged: (v) =>
                      viewModel.updateNotificationPreference(2, v),
                ),
                SettingsRow(
                  icon: Icons.help_outline,
                  title: 'Pusat Bantuan',
                  subtitle: 'Pertanyaan umum dan bantuan pelanggan',
                  onTap: () => openPage(context, const HelpCenterPage()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F3E9),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Row(
              children: [
                Icon(Icons.eco_outlined, color: forest, size: 23),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bersama menjaga Pasar Splendid',
                        style: TextStyle(
                          color: forest,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Belanja bijak, rawat hewan, dan dukung pedagang lokal.',
                        style: TextStyle(color: muted, fontSize: 9),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: FilledButton.icon(
              onPressed: () => showInfo(
                context,
                'Keluar akun',
                'Kamu berhasil keluar dari akun.',
              ),
              icon: const Icon(Icons.logout, size: 17),
              label: const Text(
                'Keluar Akun',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFB91F24),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 14),
            child: Center(
              child: Text(
                'Pasar Splendid • Versi 1.0.0',
                style: TextStyle(color: muted, fontSize: 9),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class BadgeTag extends StatelessWidget {
  const BadgeTag(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF0DF),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 9,
        color: Color(0xFFD45211),
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE6EAE7))),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3EB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: forest, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 9, color: muted),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF59665E), size: 20),
        ],
      ),
    ),
  );
}

class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(13, 6, 10, 6),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(subtitle, style: const TextStyle(fontSize: 9, color: muted)),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: forest,
          activeThumbColor: Colors.white,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    ),
  );
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.profile});
  final MemberProfile profile;
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final name = TextEditingController(text: widget.profile.name);
  late final city = TextEditingController(text: widget.profile.city);
  late final bio = TextEditingController(text: widget.profile.bio);
  late String photoAsset = widget.profile.photoAsset;
  @override
  void dispose() {
    name.dispose();
    city.dispose();
    bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SubPage(
    title: 'Edit Profil',
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _ProfileCard(profile: widget.profile, photoAsset: photoAsset),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _choosePhoto,
              icon: const Icon(Icons.camera_alt_outlined, size: 16),
              label: const Text('Ganti Foto'),
            ),
          ),
          const SizedBox(height: 16),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Informasi profil',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: name,
            decoration: const InputDecoration(
              labelText: 'Nama lengkap',
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: city,
            decoration: const InputDecoration(
              labelText: 'Kota',
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: bio,
            maxLines: 3,
            maxLength: 150,
            decoration: const InputDecoration(
              labelText: 'Bio singkat (opsional)',
              hintText: 'Ceritakan sedikit tentang dirimu...',
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                try {
                  AppScope.of(context).dependencies.settingsViewModel
                      .saveProfile(
                        MemberProfile(
                          name: name.text.trim(),
                          email: widget.profile.email,
                          city: city.text.trim(),
                          bio: bio.text.trim(),
                          photoAsset: photoAsset,
                        ),
                      );
                  final navigator = Navigator.of(context);
                  navigator.pop();
                  showInfo(
                    navigator.context,
                    'Profil tersimpan',
                    'Perubahan profil berhasil disimpan.',
                  );
                } on ArgumentError catch (error) {
                  showInfo(
                    context,
                    'Data profil belum valid',
                    error.message?.toString() ??
                        'Periksa kembali nama dan email.',
                  );
                }
              },
              style: FilledButton.styleFrom(backgroundColor: forest),
              child: const Text('Simpan perubahan'),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _choosePhoto() async {
    const assets = [
      'assets/images/profile.png',
      'assets/images/guppy.png',
      'assets/images/flowers.png',
      'assets/images/community_garden.png',
      'assets/images/birds.png',
      'assets/images/aquascape.png',
      'assets/images/market_bird.png',
      'assets/images/koi.png',
      'assets/images/hamster.png',
      'assets/images/rabbit.png',
    ];
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: GridView.count(
          padding: const EdgeInsets.all(16),
          crossAxisCount: 4,
          shrinkWrap: true,
          children: [
            for (final asset in assets)
              InkWell(
                onTap: () => Navigator.pop(context, asset),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Image.asset(asset, fit: BoxFit.cover),
                ),
              ),
          ],
        ),
      ),
    );
    if (selected != null) setState(() => photoAsset = selected);
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, this.photoAsset});
  final MemberProfile profile;
  final String? photoAsset;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
    ),
    child: Row(
      children: [
        Avatar(size: 58, asset: photoAsset ?? profile.photoAsset),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 5),
              const BadgeTag('★ Anggota Senior'),
              const SizedBox(height: 5),
              const Text(
                'Anggota sejak Januari 2024',
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class AccountSecurityPage extends StatelessWidget {
  const AccountSecurityPage({super.key});
  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).dependencies.settingsViewModel.profile;
    return SubPage(
      title: 'Akun & Keamanan',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PageIntro(
            title: 'Akun & Keamanan',
            description: 'Kelola informasi akun dan lindungi aksesmu.',
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Avatar(asset: p.photoAsset),
                  title: Text(
                    p.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Anggota sejak Januari 2024'),
                  trailing: const Icon(
                    Icons.verified_user_outlined,
                    color: forest,
                  ),
                ),
                ListTile(
                  title: const Text(
                    'Alamat email',
                    style: TextStyle(fontSize: 11, color: muted),
                  ),
                  subtitle: Text(p.email, style: const TextStyle(color: ink)),
                  trailing: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BadgeTag('Terverifikasi'),
                      Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () => openPage(
                    context,
                    ChangeContactPage(email: true, current: p.email),
                  ),
                ),
                ListTile(
                  title: const Text(
                    'Nomor telepon',
                    style: TextStyle(fontSize: 11, color: muted),
                  ),
                  subtitle: Text(
                    AppScope.of(context).dependencies.settingsViewModel.phone,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openPage(
                    context,
                    ChangeContactPage(
                      email: false,
                      current: AppScope.of(context)
                          .dependencies
                          .settingsViewModel
                          .phone,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Keamanan akun',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          SettingsRow(
            icon: Icons.lock_outline,
            title: 'Ubah kata sandi',
            subtitle: 'Terakhir diubah 12 September 2026',
            onTap: () => openPage(context, const ChangePasswordPage()),
          ),
          const SizedBox(height: 16),
          const _SecurityNotice(),
        ],
      ),
    );
  }
}

class ChangeContactPage extends StatefulWidget {
  const ChangeContactPage({
    super.key,
    required this.email,
    required this.current,
  });
  final bool email;
  final String current;
  @override
  State<ChangeContactPage> createState() => _ChangeContactPageState();
}

class _ChangeContactPageState extends State<ChangeContactPage> {
  final value = TextEditingController(),
      password = TextEditingController(),
      code = TextEditingController();
  bool codeSent = false;
  @override
  void dispose() {
    value.dispose();
    password.dispose();
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SubPage(
    title: widget.email ? 'Ganti Alamat Email' : 'Ganti Nomor Telepon',
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PageIntro(
          title: widget.email ? 'Ganti Alamat Email' : 'Ganti Nomor Telepon',
          description: widget.email
              ? 'Perbarui email untuk masuk dan pemulihan akun.'
              : 'Gunakan nomor aktif untuk keamanan akunmu.',
        ),
        _InfoCard(
          title: 'Andi Saputra',
          detail: widget.current,
          badge: widget.email ? 'Terverifikasi' : null,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Column(
            children: [
              _LabeledField(
                label: widget.email ? 'Email baru' : 'Nomor baru',
                controller: value,
                hint: widget.email
                    ? 'Masukkan alamat email baru'
                    : 'Contoh: 81234567890',
              ),
              _LabeledField(
                label: 'Kata sandi saat ini',
                controller: password,
                obscure: true,
              ),
              if (codeSent)
                _LabeledField(
                  label: 'Kode verifikasi',
                  controller: code,
                  hint: 'Masukkan kode verifikasi (demo: 123456)',
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _SecurityNotice(),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () {
            final newValue = value.text.trim();
            final phoneDigits = newValue
                .replaceAll(RegExp(r'\D'), '')
                .replaceFirst(RegExp(r'^(0|62)'), '');
            final valid = widget.email
                ? RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(newValue)
                : RegExp(r'^8[0-9]{7,11}$').hasMatch(phoneDigits);
            if (!valid || password.text.isEmpty) {
              showInfo(
                context,
                'Periksa data',
                widget.email
                    ? 'Masukkan email yang valid dan kata sandi saat ini.'
                    : 'Masukkan nomor Indonesia yang valid dan kata sandi saat ini.',
              );
              return;
            }
            if (!AppScope.of(context).dependencies.settingsViewModel
                .isCurrentPassword(password.text)) {
              showInfo(
                context,
                'Kata sandi saat ini salah',
                'Periksa kembali kata sandi akunmu.',
              );
              return;
            }
            if (!codeSent) {
              setState(() => codeSent = true);
              showInfo(
                context,
                'Kode verifikasi dikirim',
                'Untuk simulasi aplikasi, gunakan kode 123456.',
              );
              return;
            }
            if (code.text.trim() != '123456') {
              showInfo(
                context,
                'Kode belum sesuai',
                'Periksa kode verifikasi lalu coba lagi.',
              );
              return;
            }
            AppScope.of(context).dependencies.settingsViewModel.updateContact(
              email: widget.email,
              value: widget.email ? newValue : '+62$phoneDigits',
            );
            Navigator.pop(context);
            showInfo(
              context,
              'Kontak diperbarui',
              'Informasi akun berhasil diperbarui dan diverifikasi.',
            );
          },
          style: FilledButton.styleFrom(
            backgroundColor: forest,
            minimumSize: const Size.fromHeight(48),
          ),
          child: Text(
            codeSent
                ? 'Verifikasi dan Simpan'
                : (widget.email
                      ? 'Kirim Kode Verifikasi'
                      : 'Kirim Kode via SMS'),
          ),
        ),
      ],
    ),
  );
}

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});
  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final old = TextEditingController(),
      next = TextEditingController(),
      confirm = TextEditingController();
  @override
  void dispose() {
    old.dispose();
    next.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SubPage(
    title: 'Ubah Kata Sandi',
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const PageIntro(
          title: 'Ubah Kata Sandi',
          description: 'Buat kata sandi baru untuk melindungi akunmu.',
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Terakhir diubah 12 September 2026',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ),
              const SizedBox(height: 10),
              _LabeledField(
                label: 'Kata sandi saat ini',
                controller: old,
                obscure: true,
              ),
              _LabeledField(
                label: 'Kata sandi baru',
                controller: next,
                obscure: true,
              ),
              _LabeledField(
                label: 'Konfirmasi kata sandi baru',
                controller: confirm,
                obscure: true,
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '◦ Minimal 8 karakter.\n◦ Gabungkan huruf besar, huruf kecil, dan angka.\n◦ Harus berbeda dari kata sandi saat ini.',
                  style: TextStyle(color: muted, fontSize: 10, height: 1.8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _SecurityNotice(),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () {
            final viewModel = AppScope.of(context)
                .dependencies
                .settingsViewModel;
            final strong = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9]).{8,}$')
                .hasMatch(next.text);
            if (confirm.text != next.text || !strong) {
              showInfo(
                context,
                'Kata sandi belum valid',
                'Gunakan minimal 8 karakter dengan huruf besar, huruf kecil, dan angka. Pastikan konfirmasi sama.',
              );
              return;
            }
            if (!viewModel.changePassword(old.text, next.text)) {
              showInfo(
                context,
                'Kata sandi saat ini salah',
                'Masukkan kata sandi saat ini dengan benar.',
              );
              return;
            }
            Navigator.pop(context);
            showInfo(
              context,
              'Kata sandi tersimpan',
              'Gunakan kata sandi baru saat masuk berikutnya.',
            );
          },
          style: FilledButton.styleFrom(
            backgroundColor: forest,
            minimumSize: const Size.fromHeight(48),
          ),
          child: const Text('Simpan Kata Sandi'),
        ),
      ],
    ),
  );
}

class _SecurityNotice extends StatelessWidget {
  const _SecurityNotice();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0xFFE8F3E9),
      borderRadius: BorderRadius.circular(13),
    ),
    child: const Row(
      children: [
        Icon(Icons.shield_outlined, color: forest),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jaga akunmu tetap aman',
                style: TextStyle(
                  color: forest,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Jangan bagikan kata sandi atau kode verifikasi kepada siapa pun.',
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.detail, this.badge});
  final String title, detail;
  final String? badge;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            if (badge != null) BadgeTag(badge!),
          ],
        ),
        const Divider(),
        const Text(
          'Alamat saat ini',
          style: TextStyle(color: muted, fontSize: 10),
        ),
        Text(detail),
      ],
    ),
  );
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.controller,
    this.hint,
    this.obscure = false,
  });
  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          maxLines: 1,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF8FAF8),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: Color(0xFFDDE4DE)),
            ),
          ),
        ),
      ],
    ),
  );
}

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final search = TextEditingController();
  final message = TextEditingController();
  final chatScroll = ScrollController();
  final chatService = AiChatService();
  final questions = [
    'Bagaimana cara menghubungi pedagang?',
    'Bagaimana cara mengubah kata sandi?',
    'Bagaimana cara melaporkan masalah?',
  ];
  final messages = <_ChatMessage>[
    const _ChatMessage(
      role: 'assistant',
      content: 'Halo! Ada yang bisa saya bantu tentang Pasar Splendid?',
    ),
  ];
  bool sending = false;

  @override
  void dispose() {
    search.dispose();
    message.dispose();
    chatScroll.dispose();
    chatService.close();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = message.text.trim();
    if (text.isEmpty || sending) return;

    setState(() {
      messages.add(_ChatMessage(role: 'user', content: text));
      message.clear();
      sending = true;
    });
    _scrollChatToEnd();

    try {
      final contextMessages = messages
          .where((entry) => !entry.isError)
          .toList()
          .reversed
          .take(12)
          .toList()
          .reversed
          .map((entry) => {'role': entry.role, 'content': entry.content})
          .toList();
      final reply = await chatService.sendMessage(contextMessages);
      if (!mounted) return;
      setState(
        () => messages.add(_ChatMessage(role: 'assistant', content: reply)),
      );
    } catch (error) {
      if (!mounted) return;
      final detail = error is AiChatException
          ? error.message
          : 'Asisten belum terhubung. Periksa server chat lalu coba lagi.';
      setState(
        () => messages.add(
          _ChatMessage(role: 'assistant', content: detail, isError: true),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => sending = false);
        _scrollChatToEnd();
      }
    }
  }

  void _scrollChatToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!chatScroll.hasClients) return;
      chatScroll.animateTo(
        chatScroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = questions
        .where(
          (question) =>
              question.toLowerCase().contains(search.text.toLowerCase()),
        )
        .toList();

    return SubPage(
      title: 'Pusat Bantuan',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PageIntro(
            title: 'Pusat Bantuan',
            description: 'Temukan jawaban atau ngobrol dengan asisten kami.',
          ),
          TextField(
            controller: search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Cari pertanyaan atau topik bantuan',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Pertanyaan umum',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              children: filtered
                  .map(
                    (question) => ExpansionTile(
                      title: Text(
                        question,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            question.contains('pedagang')
                                ? 'Buka menu Pasar, pilih kategori, lalu pilih stan untuk melihat produk dan menghubungi pedagang.'
                                : question.contains('sandi')
                                ? 'Pilih Akun & Keamanan lalu Ubah kata sandi.'
                                : 'Hubungi dukungan melalui formulir bantuan di bawah.',
                            style: const TextStyle(fontSize: 11, color: muted),
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F3E9),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.smart_toy_outlined,
                      color: forest,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Asisten Splendid',
                            style: TextStyle(
                              color: forest,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Chat AI • Siap membantu',
                            style: TextStyle(fontSize: 10, color: muted),
                          ),
                        ],
                      ),
                    ),
                    if (sending)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: forest,
                        ),
                      )
                    else
                      const Icon(
                        Icons.chat_bubble_outline,
                        color: forest,
                        size: 19,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 230,
                  child: ListView.builder(
                    controller: chatScroll,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final item = messages[index];
                      final fromUser = item.role == 'user';
                      return Align(
                        alignment: fromUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 270),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: fromUser
                                ? forest
                                : item.isError
                                ? const Color(0xFFFFE8E6)
                                : const Color(0xFFF3F5F3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item.content,
                            style: TextStyle(
                              fontSize: 11,
                              color: fromUser ? Colors.white : ink,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: message,
                        enabled: !sending,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: const InputDecoration(
                          hintText: 'Tulis pertanyaanmu...',
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: sending ? null : _sendMessage,
                      icon: const Icon(Icons.send, color: forest),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const _SecurityNotice(),
        ],
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.role,
    required this.content,
    this.isError = false,
  });

  final String role;
  final String content;
  final bool isError;
}

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});
  @override
  Widget build(BuildContext context) => const SubPage(
    title: 'Pesanan Saya',
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          NoticeRow(
            icon: Icons.shopping_bag_outlined,
            title: 'Belum ada pesanan',
            detail: 'Pesanan dari pedagang akan muncul di sini.',
          ),
        ],
      ),
    ),
  );
}

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});
  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppScope.of(context).dependencies.settingsViewModel,
    builder: (context, _) => SubPage(
      title: 'Preferensi Notifikasi',
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children:
              ['Aktivitas komunitas', 'Pesanan dan stan', 'Promo & penawaran']
                  .asMap()
                  .entries
                  .map(
                    (e) => SwitchListTile(
                      title: Text(
                        e.value,
                        style: const TextStyle(fontSize: 13),
                      ),
                      value: AppScope.of(context)
                          .dependencies
                          .settingsViewModel
                          .notificationPreferences[e.key],
                      activeTrackColor: forest,
                      onChanged: (v) =>
                          AppScope.of(context).dependencies.settingsViewModel
                              .updateNotificationPreference(e.key, v),
                    ),
                  )
                  .toList(),
        ),
      ),
    ),
  );
}

class UtilityPage extends StatelessWidget {
  const UtilityPage({super.key, required this.title, required this.detail});
  final String title, detail;
  @override
  Widget build(BuildContext context) => SubPage(
    title: title,
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          const SizedBox(height: 30),
          const Icon(Icons.spa_outlined, color: forest, size: 48),
          const SizedBox(height: 12),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, height: 1.5),
          ),
          const SizedBox(height: 18),
          if (title == 'Akun & Keamanan')
            const NoticeRow(
              icon: Icons.lock_outline,
              title: 'Kata sandi',
              detail: 'Terakhir diperbarui baru-baru ini',
            ),
        ],
      ),
    ),
  );
}
