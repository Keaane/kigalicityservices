import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/auth_provider.dart';
import '../../providers/listing_provider.dart';
import '../../theme/app_theme.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

const _emailNotifKey = 'privacy_email_notifications';
const _locationTrackingKey = 'privacy_location_tracking';
const _dataSharingKey = 'privacy_data_sharing';

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _emailNotifications = true;
  bool _locationTracking = true;
  bool _dataSharing = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _emailNotifications = prefs.getBool(_emailNotifKey) ?? true;
      _locationTracking = prefs.getBool(_locationTrackingKey) ?? true;
      _dataSharing = prefs.getBool(_dataSharingKey) ?? false;
    });
  }

  Future<void> _setEmailNotifications(bool value) async {
    setState(() => _emailNotifications = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_emailNotifKey, value);
  }

  Future<void> _setLocationTracking(bool value) async {
    setState(() => _locationTracking = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_locationTrackingKey, value);
  }

  Future<void> _setDataSharing(bool value) async {
    setState(() => _dataSharing = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dataSharingKey, value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          'Privacy & Security',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(context, 'Privacy Settings'),
            _settingTile(
              context: context,
              icon: Icons.notifications_outlined,
              title: 'Email Notifications',
              subtitle: 'Get updates about your listings',
              trailing: Switch(
                value: _emailNotifications,
                onChanged: _setEmailNotifications,
                activeTrackColor: colors.primary.withValues(alpha: 0.5),
              ),
            ),
            _settingTile(
              context: context,
              icon: Icons.location_on_outlined,
              title: 'Location Tracking',
              subtitle: 'Use location for nearby places',
              trailing: Switch(
                value: _locationTracking,
                onChanged: _setLocationTracking,
                activeTrackColor: colors.primary.withValues(alpha: 0.5),
              ),
            ),
            _settingTile(
              context: context,
              icon: Icons.share_outlined,
              title: 'Data Sharing',
              subtitle: 'Anonymous usage data',
              trailing: Switch(
                value: _dataSharing,
                onChanged: _setDataSharing,
                activeTrackColor: colors.primary.withValues(alpha: 0.5),
              ),
            ),

            const SizedBox(height: 24),

            _sectionHeader(context, 'Security Settings'),
            _settingTile(
              context: context,
              icon: Icons.lock_outline,
              title: 'Change Password',
              subtitle: 'Update your account password',
              trailing: Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
              onTap: () => _showChangePasswordDialog(context),
            ),

            const SizedBox(height: 24),

            _sectionHeader(context, 'Account Actions'),
            _settingTile(
              context: context,
              icon: Icons.download_outlined,
              title: 'Download My Data',
              subtitle: 'Export your data and listings',
              trailing: Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
              onTap: () => _showDownloadDataDialog(context),
            ),
            _settingTile(
              context: context,
              icon: Icons.delete_outline,
              title: 'Delete Account',
              subtitle: 'Delete account and all data',
              trailing: Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
              onTap: () => _showDeleteAccountDialog(context),
              isDestructive: true,
            ),

            const SizedBox(height: 24),

            _sectionHeader(context, 'Legal'),
            _settingTile(
              context: context,
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: 'Privacy and data handling',
              trailing: Icon(Icons.open_in_new, color: colors.onSurfaceVariant),
              onTap: () => _showPrivacyPolicy(context),
            ),
            _settingTile(
              context: context,
              icon: Icons.description_outlined,
              title: 'Terms of Service',
              subtitle: 'Terms and conditions',
              trailing: Icon(Icons.open_in_new, color: colors.onSurfaceVariant),
              onTap: () => _showTermsOfService(context),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _settingTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
    bool isDestructive = false,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      child: ListTile(
        leading: Icon(
          icon,
          color: isDestructive ? colors.error : colors.onSurface,
          size: 24,
        ),
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: isDestructive ? colors.error : colors.onSurface,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        trailing: trailing,
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Change Password',
            style: Theme.of(dialogContext).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: currentPasswordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Current Password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: newPasswordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'New Password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: confirmPasswordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Confirm New Password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (newPasswordController.text != confirmPasswordController.text) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(
                            content: const Text('Passwords do not match'),
                            backgroundColor: Theme.of(dialogContext).colorScheme.error,
                          ),
                        );
                        return;
                      }

                      if (newPasswordController.text.length < 6) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(
                            content: const Text('Password must be at least 6 characters'),
                            backgroundColor: Theme.of(dialogContext).colorScheme.error,
                          ),
                        );
                        return;
                      }

                      setState(() => isLoading = true);

                      try {
                        final auth = Provider.of<AuthProvider>(dialogContext, listen: false);
                        final success = await auth.updatePassword(
                          currentPasswordController.text,
                          newPasswordController.text,
                        );

                        if (success && context.mounted) {
                          Navigator.pop(dialogContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Password updated successfully'),
                              backgroundColor: AppSemanticColors.success,
                            ),
                          );
                        } else if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(auth.errorMessage ?? 'Failed to update password'),
                              backgroundColor: Theme.of(context).colorScheme.error,
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Update failed'),
                              backgroundColor: Theme.of(dialogContext).colorScheme.error,
                            ),
                          );
                        }
                      } finally {
                        if (context.mounted) setState(() => isLoading = false);
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDownloadDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Download Your Data',
          style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        content: Text(
          "We'll export a copy of your listings and account data.",
          style: Theme.of(ctx).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              
              final auth = Provider.of<AuthProvider>(context, listen: false);
              final listingProvider = Provider.of<ListingProvider>(context, listen: false);
              
              final String exportData = jsonEncode({
                'user': {
                  'uid': auth.user?.uid,
                  'email': auth.user?.email,
                },
                'listings': listingProvider.userListings.map((l) => {
                  'id': l.id,
                  'name': l.name,
                  'category': l.category,
                  'description': l.description,
                  'address': l.address,
                  'contactNumber': l.contactNumber,
                  'latitude': l.latitude,
                  'longitude': l.longitude,
                }).toList(),
              });
              
              try {
                final file = File('${Directory.systemTemp.path}/kigali_services_export.json');
                await file.writeAsString(exportData);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Exported to ${file.path}'),
                      backgroundColor: AppSemanticColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Failed to export data'),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Request Export'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        final colors = Theme.of(ctx).colorScheme;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Delete Account',
            style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.error,
            ),
          ),
          content: Text(
            'This cannot be undone. All your data will be deleted. Continue?',
            style: Theme.of(ctx).textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _confirmAccountDeletion(context);
              },
              child: Text(
                'Delete Account',
                style: TextStyle(color: colors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmAccountDeletion(BuildContext context) {
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        final colors = Theme.of(ctx).colorScheme;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Confirm Account Deletion',
            style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Enter your password to confirm.',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (passwordController.text.isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: const Text('Enter your password'),
                      backgroundColor: colors.error,
                    ),
                  );
                  return;
                }

                Navigator.pop(ctx);

                try {
                  final auth = Provider.of<AuthProvider>(ctx, listen: false);
                  final success = await auth.deleteAccount(passwordController.text);

                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Account deleted successfully'),
                        backgroundColor: AppSemanticColors.success,
                      ),
                    );
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(auth.errorMessage ?? 'Failed to delete account'),
                        backgroundColor: colors.error,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Something went wrong'),
                        backgroundColor: colors.error,
                      ),
                    );
                  }
                }
              },
              child: Text(
                'Delete Forever',
                style: TextStyle(color: colors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Privacy Policy',
          style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600),
        ),
        content: SingleChildScrollView(
          child: Text(
            'We collect account info, your listings, and location when you use the map. '
            'We don\'t sell your data. It\'s only used to run the app.',
            style: Theme.of(ctx).textTheme.bodyMedium,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Terms of Service',
          style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600),
        ),
        content: SingleChildScrollView(
          child: Text(
            'Use the app responsibly. Provide accurate listing info. '
            'We can suspend accounts that break these terms.',
            style: Theme.of(ctx).textTheme.bodyMedium,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}