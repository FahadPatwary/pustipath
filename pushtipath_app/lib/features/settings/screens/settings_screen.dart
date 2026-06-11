import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/language_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool locationEnabled = true;
  bool dataBackupEnabled = true;
  bool darkModeEnabled = false;
  String selectedTheme = 'light';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      notificationsEnabled = prefs.getBool('notifications') ?? true;
      locationEnabled = prefs.getBool('location') ?? true;
      dataBackupEnabled = prefs.getBool('backup') ?? true;
      darkModeEnabled = prefs.getBool('darkMode') ?? false;
      selectedTheme = prefs.getString('theme') ?? 'light';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', notificationsEnabled);
    await prefs.setBool('location', locationEnabled);
    await prefs.setBool('backup', dataBackupEnabled);
    await prefs.setBool('darkMode', darkModeEnabled);
    await prefs.setString('theme', selectedTheme);
  }

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    final l = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F6),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.settings,
          style: GoogleFonts.hindSiliguri(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF00A651)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Section
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/profile'),
              child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Builder(builder: (context) {
                final user = context.watch<FirebaseAuthService>().currentUser;
                final name = user?.fullName ?? 'User';
                final role = switch (user?.role.toString()) {
                  'UserRole.chw' => l.roleChw,
                  'UserRole.volunteer' => l.roleVolunteer,
                  _ => l.roleGuardian,
                };
                final location = [user?.upazila, user?.district]
                    .where((s) => s != null && s.isNotEmpty)
                    .join(', ');
                final subtitle =
                    [role, if (location.isNotEmpty) location].join(' • ');
                final phone = user?.phoneNumber ?? '';
                return Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFF00A651).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Color(0xFF00A651),
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.hindSiliguri(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          style: GoogleFonts.hindSiliguri(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                        if (phone.isNotEmpty)
                        Text(
                          phone,
                          style: GoogleFonts.hindSiliguri(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/profile'),
                    icon: const Icon(Icons.edit, color: Color(0xFF00A651)),
                  ),
                ],
              );
              }),
            ),
            ), // GestureDetector

            // General Settings
            _buildSettingsSection(
              AppLocalizations.of(context)!.generalSettings,
              [
                _buildSwitchTile(
                  l.notifications,
                  l.pushNotifications,
                  Icons.notifications,
                  notificationsEnabled,
                  (value) {
                    setState(() {
                      notificationsEnabled = value;
                    });
                    _saveSettings();
                  },
                ),
                _buildSwitchTile(
                  l.locationServices,
                  l.locationServices,
                  Icons.location_on,
                  locationEnabled,
                  (value) {
                    setState(() {
                      locationEnabled = value;
                    });
                    _saveSettings();
                  },
                ),
                _buildSwitchTile(
                  AppLocalizations.of(context)!.dataBackup,
                  l.dataBackup,
                  Icons.backup,
                  dataBackupEnabled,
                  (value) {
                    setState(() {
                      dataBackupEnabled = value;
                    });
                    _saveSettings();
                  },
                ),
                _buildTile(
                  AppLocalizations.of(context)!.language,
                  languageService.isBangla ? l.bangla : l.english,
                  Icons.language,
                  () => _showLanguageDialog(languageService),
                ),
                _buildTile(
                  AppLocalizations.of(context)!.theme,
                  selectedTheme,
                  Icons.palette,
                  () => _showThemeDialog(),
                ),
              ],
            ),

            // Privacy & Security
            _buildSettingsSection(
              AppLocalizations.of(context)!.privacySecurity,
              [
                _buildTile(
                  AppLocalizations.of(context)!.changePassword,
                  AppLocalizations.of(context)!.changePassword,
                  Icons.lock,
                  () => _showChangePasswordDialog(),
                ),
                _buildTile(
                  AppLocalizations.of(context)!.privacyPolicy,
                  AppLocalizations.of(context)!.privacyPolicy,
                  Icons.privacy_tip,
                  () => _showPrivacyPolicy(),
                ),
                _buildTile(
                  l.dataLoaded,
                  l.dataBackup,
                  Icons.download,
                  () => _exportData(),
                ),
              ],
            ),

            // Support & Help
            _buildSettingsSection(
              l.helpCenter,
              [
                _buildTile(
                  l.helpCenter,
                  l.faq,
                  Icons.help,
                  () => Navigator.pushNamed(context, '/help'),
                ),
                _buildTile(
                  AppLocalizations.of(context)!.contactSupport,
                  AppLocalizations.of(context)!.contactSupport,
                  Icons.contact_support,
                  () => _showContactDialog(),
                ),
                _buildTile(
                  AppLocalizations.of(context)!.reports,
                  l.userGuide,
                  Icons.feedback,
                  () => _showFeedbackDialog(),
                ),
                _buildTile(
                  AppLocalizations.of(context)!.aboutApp,
                  'v1.0.0',
                  Icons.info,
                  () => Navigator.pushNamed(context, '/impact_about'),
                ),
              ],
            ),

            // Account Actions
            Container(
              margin: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showLogoutDialog(),
                      icon: const Icon(Icons.logout, color: Colors.white),
                      label: Text(
                        AppLocalizations.of(context)!.logout,
                        style: GoogleFonts.hindSiliguri(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showDeleteAccountDialog(),
                      icon: const Icon(Icons.delete_forever, color: Colors.white),
                      label: Text(
                        AppLocalizations.of(context)!.deleteAccount,
                        style: GoogleFonts.hindSiliguri(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: GoogleFonts.hindSiliguri(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF00A651),
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF00A651)),
      title: Text(
        title,
        style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.hindSiliguri(
          color: Colors.grey.shade600,
          fontSize: 12,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF00A651),
      ),
    );
  }

  Widget _buildTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF00A651)),
      title: Text(
        title,
        style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.hindSiliguri(
          color: Colors.grey.shade600,
          fontSize: 12,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)!.profile,
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.firstName,
                labelStyle: GoogleFonts.hindSiliguri(),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.phoneNumber,
                labelStyle: GoogleFonts.hindSiliguri(),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: GoogleFonts.hindSiliguri(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context)!.dataUpdated,
                    style: GoogleFonts.hindSiliguri(),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
            ),
            child: Text(
              AppLocalizations.of(context)!.save,
              style: GoogleFonts.hindSiliguri(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(LanguageService languageService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          languageService.isBangla ? AppLocalizations.of(context)!.selectLanguageBangla : 'Select Language',
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Text(AppLocalizations.of(context)!.bangla, style: GoogleFonts.hindSiliguri()),
              value: 'bn',
              groupValue: languageService.currentLocale.languageCode,
              onChanged: (value) {
                languageService.setBangla();
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: Text('English', style: GoogleFonts.hindSiliguri()),
              value: 'en',
              groupValue: languageService.currentLocale.languageCode,
              onChanged: (value) {
                languageService.setEnglish();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)!.theme,
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Text(AppLocalizations.of(context)!.lightTheme, style: GoogleFonts.hindSiliguri()),
              value: AppLocalizations.of(context)!.lightTheme,
              groupValue: selectedTheme,
              onChanged: (value) {
                setState(() {
                  selectedTheme = value!;
                  darkModeEnabled = false;
                });
                _saveSettings();
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: Text(AppLocalizations.of(context)!.darkTheme, style: GoogleFonts.hindSiliguri()),
              value: AppLocalizations.of(context)!.darkTheme,
              groupValue: selectedTheme,
              onChanged: (value) {
                setState(() {
                  selectedTheme = value!;
                  darkModeEnabled = true;
                });
                _saveSettings();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)!.changePassword,
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.changePassword,
                labelStyle: GoogleFonts.hindSiliguri(),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.changePassword,
                labelStyle: GoogleFonts.hindSiliguri(),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.changePassword,
                labelStyle: GoogleFonts.hindSiliguri(),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: GoogleFonts.hindSiliguri(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context)!.dataUpdated,
                    style: GoogleFonts.hindSiliguri(),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
            ),
            child: Text(
              AppLocalizations.of(context)!.save,
              style: GoogleFonts.hindSiliguri(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)!.privacyPolicy,
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Text(
            AppLocalizations.of(context)!.privacyPolicy,
            style: GoogleFonts.hindSiliguri(),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
            ),
            child: Text(
              AppLocalizations.of(context)!.ok,
              style: GoogleFonts.hindSiliguri(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.dataLoaded,
          style: GoogleFonts.hindSiliguri(),
        ),
      ),
    );
  }

  void _showContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)!.contactSupport,
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Email: support@pushtipath.com',
              style: GoogleFonts.hindSiliguri(),
            ),
            const SizedBox(height: 8),
            Text(
              'Phone: 01700000000',
              style: GoogleFonts.hindSiliguri(),
            ),
            const SizedBox(height: 8),
            Text(
              'Address: Dhaka, Bangladesh',
              style: GoogleFonts.hindSiliguri(),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
            ),
            child: Text(
              AppLocalizations.of(context)!.ok,
              style: GoogleFonts.hindSiliguri(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)!.reports,
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          maxLines: 4,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.userGuide,
            hintStyle: GoogleFonts.hindSiliguri(),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: GoogleFonts.hindSiliguri(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context)!.dataSaved,
                    style: GoogleFonts.hindSiliguri(),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
            ),
            child: Text(
              AppLocalizations.of(context)!.save,
              style: GoogleFonts.hindSiliguri(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          AppLocalizations.of(ctx)!.logout,
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: Text(
          AppLocalizations.of(ctx)!.logoutConfirm,
          style: GoogleFonts.hindSiliguri(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              AppLocalizations.of(ctx)!.cancel,
              style: GoogleFonts.hindSiliguri(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<FirebaseAuthService>().logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: Text(
              AppLocalizations.of(ctx)!.logout,
              style: GoogleFonts.hindSiliguri(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)!.deleteAccount,
          style: GoogleFonts.hindSiliguri(fontWeight: FontWeight.bold),
        ),
        content: Text(
          AppLocalizations.of(context)!.validationError,
          style: GoogleFonts.hindSiliguri(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: GoogleFonts.hindSiliguri(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context)!.dataDeleted,
                    style: GoogleFonts.hindSiliguri(),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(
              AppLocalizations.of(context)!.deleteAccount,
              style: GoogleFonts.hindSiliguri(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}



