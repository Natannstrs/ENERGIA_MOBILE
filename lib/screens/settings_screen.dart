import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../services/storage_service.dart';

/// Halaman Pengaturan (Settings Screen)
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _soundEnabled;
  late bool _musicEnabled;
  late String _playerName;
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _soundEnabled = StorageService.isSoundEnabled();
    _musicEnabled = StorageService.isMusicEnabled();
    _playerName = StorageService.getPlayerName();
    _nameController = TextEditingController(text: _playerName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _toggleSound(bool val) async {
    await StorageService.setSoundEnabled(val);
    setState(() {
      _soundEnabled = val;
    });
  }

  Future<void> _toggleMusic(bool val) async {
    await StorageService.setMusicEnabled(val);
    setState(() {
      _musicEnabled = val;
    });
  }

  void _showEditNameDialog() {
    _nameController.text = _playerName;
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Ubah Nama Engineer',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: TextField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'Masukkan nama baru...',
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: AppColors.secondaryText)),
            ),
            ElevatedButton(
              onPressed: () async {
                final newName = _nameController.text.trim();
                if (newName.isNotEmpty) {
                  await StorageService.savePlayerName(newName);
                  if (!mounted) return;
                  setState(() {
                    _playerName = newName;
                  });
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _confirmResetData() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.errorRed),
              SizedBox(width: 8),
              Text(
                'Reset Seluruh Data?',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          content: const Text(
            'Tindakan ini akan mengembalikan skor, progres misi, dan preferensi lokal ke pengaturan awal.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: AppColors.secondaryText)),
            ),
            ElevatedButton(
              onPressed: () async {
                await StorageService.resetAll();
                if (!mounted) return;
                setState(() {
                  _playerName = StorageService.getPlayerName();
                  _soundEnabled = StorageService.isSoundEnabled();
                  _musicEnabled = StorageService.isMusicEnabled();
                });
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Data progres berhasil di-reset.'),
                    backgroundColor: AppColors.forestGreen,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorRed,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Reset', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            // 1. Profil Engineer
            _buildSectionHeader('Profil Engineer'),
            Material(
              color: AppColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: AppColors.softMint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_rounded, color: AppColors.primaryGreen),
                ),
                title: Text(
                  _playerName,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: const Text(
                  'Energy Engineer ID #01',
                  style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                ),
                trailing: TextButton.icon(
                  onPressed: _showEditNameDialog,
                  icon: const Icon(Icons.edit_rounded, size: 16, color: AppColors.primaryGreen),
                  label: const Text('Ubah', style: TextStyle(color: AppColors.primaryGreen)),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 2. Audio & Efek Suara
            _buildSectionHeader('Audio & Efek Suara'),
            Material(
              color: AppColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    value: _musicEnabled,
                    onChanged: _toggleMusic,
                    activeThumbColor: AppColors.primaryGreen,
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.softMint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.music_note_rounded, color: AppColors.primaryGreen, size: 20),
                    ),
                    title: const Text(
                      'Musik Latar (BGM)',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Musik tema bertema masa depan hijau',
                      style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _soundEnabled,
                    onChanged: _toggleSound,
                    activeThumbColor: AppColors.primaryGreen,
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.softMint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.volume_up_rounded, color: AppColors.primaryGreen, size: 20),
                    ),
                    title: const Text(
                      'Efek Suara (SFX)',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Suara interaksi tombol dan sambungan grid',
                      style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 3. Tentang Aplikasi
            _buildSectionHeader('Tentang ENERGIA'),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.eco_rounded, color: AppColors.emeraldGreen, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'ENERGIA — Eco City Builder',
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'ENERGIA adalah game edukasi puzzle strategi dan simulasi energi terbarukan untuk mendukung kesadaran lingkungan hidup generasi masa depan.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _buildInfoRow('Versi Aplikasi', '1.0.0 (Phase 1 Foundation)'),
                  const SizedBox(height: 6),
                  _buildInfoRow('Tagline', 'Build Energy, Shape the Future.'),
                  const SizedBox(height: 6),
                  _buildInfoRow('Tim Pengembang', 'ENERGIA Studio & Tech Team'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 4. Manajemen Data
            _buildSectionHeader('Manajemen Progres'),
            Material(
              color: AppColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.delete_sweep_rounded, color: AppColors.errorRed, size: 20),
                ),
                title: const Text(
                  'Reset Progres Game',
                  style: TextStyle(
                    color: AppColors.errorRed,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: const Text(
                  'Hapus seluruh data misi dan skor lokal',
                  style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.errorRed),
                onTap: _confirmResetData,
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primaryText,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
