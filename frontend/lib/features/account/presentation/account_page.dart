
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_service.dart';

class AccountPage extends StatefulWidget {
  final VoidCallback onLogout;

  const AccountPage({
    super.key,
    required this.onLogout,
  });

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final AuthService _authService = AuthService();

  bool _isLoggingOut = false;

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari PipoSmart?'),
          content: const Text(
            'Apakah kamu yakin ingin mengakhiri sesi login?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await _authService.logout();

      if (!mounted) return;

      widget.onLogout();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoggingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal keluar: $e'),
          backgroundColor: AppTheme.primaryRed,
        ),
      );
    }
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 5,
      ),
      leading: Icon(
        icon,
        color: iconColor,
        size: 25,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppTheme.darkText,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppTheme.secondaryText,
      ),
      onTap: onTap,
    );
  }

  void _showInformation(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Akun Saya',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkText,
                ),
              ),

              const SizedBox(height: 20),

              // Profile header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        color: AppTheme.primaryRed,
                        size: 34,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Administrator',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Admin PipoSmart',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'PipoSmart Laundry',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Account menu
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _buildMenuItem(
                      icon: Icons.person_outline,
                      iconColor: Colors.blue,
                      title: 'Profil Saya',
                      onTap: () {
                        _showInformation(
                          'Profil Saya',
                          'Akun yang sedang digunakan adalah '
                              'Administrator PipoSmart.',
                        );
                      },
                    ),
                    const Divider(height: 1),

                    _buildMenuItem(
                      icon: Icons.lock_outline,
                      iconColor: Colors.orange,
                      title: 'Ganti Password',
                      onTap: () {
                        _showInformation(
                          'Ganti Password',
                          'Fitur ini belum tersedia pada '
                              'versi PipoSmart saat ini.',
                        );
                      },
                    ),
                    const Divider(height: 1),

                    _buildMenuItem(
                      icon: Icons.info_outline,
                      iconColor: Colors.deepOrange,
                      title: 'Tentang PipoSmart',
                      onTap: () {
                        _showInformation(
                          'Tentang PipoSmart',
                          'PipoSmart adalah aplikasi '
                              'Laundry Management System untuk '
                              'membantu pengelolaan operasional laundry.',
                        );
                      },
                    ),
                    const Divider(height: 1),

                    _buildMenuItem(
                      icon: Icons.description_outlined,
                      iconColor: Colors.teal,
                      title: 'Informasi Aplikasi',
                      onTap: () {
                        _showInformation(
                          'Informasi Aplikasi',
                          'PipoSmart Laundry Management System\n'
                              'Versi 1.0.0',
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Center(
                child: Text(
                  'PipoSmart v1.0.0',
                  style: TextStyle(
                    color: AppTheme.secondaryText,
                    fontSize: 13,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Logout
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: _isLoggingOut ? null : _handleLogout,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  icon: _isLoggingOut
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.logout),
                  label: Text(
                    _isLoggingOut ? 'Memproses...' : 'KELUAR',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
