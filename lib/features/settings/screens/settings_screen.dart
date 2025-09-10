import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/kerala_wave_painter.dart';
import '../../../features/authentication/services/auth_service.dart';
import 'notifications_settings_screen.dart';
import 'privacy_settings_screen.dart';
import '../widgets/settings_tile.dart';
import '../widgets/settings_section.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  bool _notificationsEnabled = true;
  bool _locationEnabled = true;
  bool _darkModeEnabled = false;
  bool _autoPlayVideos = true;
  String _appVersion = '';
  
  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadAppVersion();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _animationController.forward();
  }

  Future<void> _loadAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthService>(context, listen: false).currentUser;
    
    return Scaffold(
      body: Stack(
        children: [
          // Background with Kerala theming
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  KeralaColors.primaryGreen,
                  Colors.white,
                ],
                stops: [0.0, 0.3],
              ),
            ),
          ),
          
          // Wave decoration
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: AnimatedKeralaWaves(
              height: 80,
              color: Colors.white.withOpacity(0.15),
              waveType: WaveType.kerala,
              duration: const Duration(seconds: 4),
            ),
          ),
          
          // Content
          CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 120,
                pinned: true,
                backgroundColor: KeralaColors.primaryGreen,
                leading: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                title: const Text(
                  'Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: KeralaColors.keralaGradient,
                    ),
                  ),
                ),
              ),
              
              // Settings Content
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(AppConstants.paddingLarge),
                    child: Column(
                      children: [
                        // Profile Section
                        _buildProfileSection(user),
                        
                        const SizedBox(height: 30),
                        
                        // App Settings
                        _buildAppSettingsSection(),
                        
                        const SizedBox(height: 20),
                        
                        // Privacy & Security
                        _buildPrivacySection(),
                        
                        const SizedBox(height: 20),
                        
                        // Support
                        _buildSupportSection(),
                        
                        const SizedBox(height: 20),
                        
                        // About
                        _buildAboutSection(),
                        
                        const SizedBox(height: 30),
                        
                        // Sign Out
                        _buildSignOutSection(),
                        
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection(user) {
    return SettingsSection(
      title: 'Profile',
      icon: Icons.person_outline,
      iconColor: KeralaColors.primaryGreen,
      children: [
        if (user != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KeralaColors.primaryGreen.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: KeralaColors.primaryGreen.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: const LinearGradient(
                      colors: [KeralaColors.primaryGreen, KeralaColors.coconutGreen],
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: user.photoURL != null
                        ? Image.network(user.photoURL!, fit: BoxFit.cover)
                        : const Icon(Icons.person, color: Colors.white),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName ?? 'Kerala Explorer',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: KeralaColors.teakBrown,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email ?? '',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                
                Icon(
                  Icons.edit_outlined,
                  color: KeralaColors.primaryGreen,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
        ],
        
        SettingsTile(
          title: 'Edit Profile',
          subtitle: 'Update your Kerala profile',
          leading: Icons.edit_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: () => Navigator.pushNamed(context, '/edit-profile'),
        ),
        
        SettingsTile(
          title: 'My Posts',
          subtitle: 'View and manage your posts',
          leading: Icons.photo_library_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: () {
            // Navigate to user posts
          },
        ),
      ],
    );
  }

  Widget _buildAppSettingsSection() {
    return SettingsSection(
      title: 'App Settings',
      icon: Icons.settings_outlined,
      iconColor: KeralaColors.backwaterBlue,
      children: [
        SettingsTile(
          title: 'Notifications',
          subtitle: 'Manage your notification preferences',
          leading: Icons.notifications_outlined,
          trailing: Switch(
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() => _notificationsEnabled = value);
            },
            activeColor: KeralaColors.primaryGreen,
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NotificationsSettingsScreen()),
          ),
        ),
        
        SettingsTile(
          title: 'Location Services',
          subtitle: 'Allow location for Kerala spots',
          leading: Icons.location_on_outlined,
          trailing: Switch(
            value: _locationEnabled,
            onChanged: (value) {
              setState(() => _locationEnabled = value);
              _showLocationDialog(value);
            },
            activeColor: KeralaColors.primaryGreen,
          ),
        ),
        
        SettingsTile(
          title: 'Dark Mode',
          subtitle: 'Switch to dark theme',
          leading: Icons.dark_mode_outlined,
          trailing: Switch(
            value: _darkModeEnabled,
            onChanged: (value) {
              setState(() => _darkModeEnabled = value);
              // Implement theme switching
            },
            activeColor: KeralaColors.primaryGreen,
          ),
        ),
        
        SettingsTile(
          title: 'Auto-play Videos',
          subtitle: 'Automatically play videos in feed',
          leading: Icons.play_circle_outline,
          trailing: Switch(
            value: _autoPlayVideos,
            onChanged: (value) {
              setState(() => _autoPlayVideos = value);
            },
            activeColor: KeralaColors.primaryGreen,
          ),
        ),
        
        SettingsTile(
          title: 'Language',
          subtitle: 'English (India)',
          leading: Icons.language_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _showLanguageDialog,
        ),
      ],
    );
  }

  Widget _buildPrivacySection() {
    return SettingsSection(
      title: 'Privacy & Security',
      icon: Icons.security_outlined,
      iconColor: KeralaColors.kathakaliRed,
      children: [
        SettingsTile(
          title: 'Privacy Settings',
          subtitle: 'Control your privacy preferences',
          leading: Icons.privacy_tip_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PrivacySettingsScreen()),
          ),
        ),
        
        SettingsTile(
          title: 'Blocked Users',
          subtitle: 'Manage blocked accounts',
          leading: Icons.block_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: () {
            // Navigate to blocked users
          },
        ),
        
        SettingsTile(
          title: 'Data & Storage',
          subtitle: 'Manage your data usage',
          leading: Icons.storage_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _showDataStorageDialog,
        ),
        
        SettingsTile(
          title: 'Two-Factor Authentication',
          subtitle: 'Add extra security to your account',
          leading: Icons.verified_user_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: () {
            // Implement 2FA setup
          },
        ),
      ],
    );
  }

  Widget _buildSupportSection() {
    return SettingsSection(
      title: 'Support',
      icon: Icons.help_outline,
      iconColor: KeralaColors.spiceOrange,
      children: [
        SettingsTile(
          title: 'Help Center',
          subtitle: 'Get help with Kerala Explorer',
          leading: Icons.help_outline,
          trailing: Icons.arrow_forward_ios,
          onTap: _openHelpCenter,
        ),
        
        SettingsTile(
          title: 'Report a Problem',
          subtitle: 'Let us know about issues',
          leading: Icons.bug_report_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _reportProblem,
        ),
        
        SettingsTile(
          title: 'Contact Us',
          subtitle: 'Get in touch with our team',
          leading: Icons.contact_support_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _contactSupport,
        ),
        
        SettingsTile(
          title: 'Rate Kerala Explorer',
          subtitle: 'Share your experience',
          leading: Icons.star_outline,
          trailing: Icons.arrow_forward_ios,
          onTap: _rateApp,
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return SettingsSection(
      title: 'About',
      icon: Icons.info_outline,
      iconColor: KeralaColors.monsoonBlue,
      children: [
        SettingsTile(
          title: 'Terms of Service',
          subtitle: 'Read our terms and conditions',
          leading: Icons.description_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: () => _openWebPage(AppConstants.termsOfServiceUrl),
        ),
        
        SettingsTile(
          title: 'Privacy Policy',
          subtitle: 'How we handle your data',
          leading: Icons.policy_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: () => _openWebPage(AppConstants.privacyPolicyUrl),
        ),
        
        SettingsTile(
          title: 'Open Source Licenses',
          subtitle: 'View third-party licenses',
          leading: Icons.code_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _showLicenses,
        ),
        
        SettingsTile(
          title: 'Version',
          subtitle: 'App version $_appVersion',
          leading: Icons.info_outlined,
          onTap: _showAppInfo,
        ),
      ],
    );
  }

  Widget _buildSignOutSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ElevatedButton(
        onPressed: _signOut,
        style: ElevatedButton.styleFrom(
          backgroundColor: KeralaColors.kathakaliRed,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout, size: 20),
            const SizedBox(width: 8),
            Text(
              'Sign Out',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationDialog(bool enabled) {
    if (!enabled) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(Icons.location_on, color: KeralaColors.primaryGreen),
            const SizedBox(width: 8),
            const Text('Location Access'),
          ],
        ),
        content: const Text(
          'Kerala Explorer uses your location to:\n\n'
          '• Show nearby Kerala attractions\n'
          '• Tag your posts with locations\n'
          '• Provide personalized recommendations\n\n'
          'Your location data is only used to enhance your Kerala experience.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: KeralaColors.primaryGreen)),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Choose Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English (India)'),
              trailing: const Icon(Icons.check, color: KeralaColors.primaryGreen),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              title: const Text('Malayalam (മലയാളം)'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              title: const Text('Hindi (हिन्दी)'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showDataStorageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Data & Storage'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Storage Usage:'),
            SizedBox(height: 8),
            Text('• Images: 128 MB'),
            Text('• Cache: 45 MB'),
            Text('• App Data: 12 MB'),
            SizedBox(height: 16),
            Text('Total: 185 MB'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement clear cache
            },
            child: Text('Clear Cache', style: TextStyle(color: KeralaColors.kathakaliRed)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: TextStyle(color: KeralaColors.primaryGreen)),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out of Kerala Explorer?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              try {
                await Provider.of<AuthService>(context, listen: false).signOut();
                if (mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                }
              } catch (e) {
                _showErrorSnackBar('Failed to sign out');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: KeralaColors.kathakaliRed,
            ),
            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _openHelpCenter() {
    // Open help center URL
  }

  void _reportProblem() {
    // Open problem reporting screen
  }

  void _contactSupport() {
    // Open contact support
  }

  void _rateApp() {
    // Open app store for rating
  }

  void _openWebPage(String url) {
    // Open web page with url_launcher
  }

  void _showLicenses() {
    showLicensePage(context: context);
  }

  void _showAppInfo() {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: _appVersion,
      applicationIcon: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const KeralaColors.keralaGradient,
        ),
        child: const Icon(Icons.explore, color: Colors.white, size: 32),
      ),
      children: [
        const Text('Discover and share the beauty of God\'s Own Country with Kerala Explorer.'),
      ],
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: KeralaColors.kathakaliRed,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
