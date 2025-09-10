import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/kerala_wave_painter.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';
import '../widgets/privacy_toggle_tile.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({Key? key}) : super(key: key);

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen>
    with TickerProviderStateMixin {
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  // Privacy Settings State
  bool _profileVisibility = true; // true = public, false = private
  bool _showLocationInPosts = true;
  bool _allowTagging = true;
  bool _showOnlineStatus = true;
  bool _allowMessageRequests = true;
  bool _shareAnalytics = false;
  bool _personalizedAds = true;
  bool _dataBackup = true;
  bool _downloadLocation = true;
  bool _twoFactorAuth = false;
  bool _loginAlerts = true;
  bool _privacyScreen = false;
  
  String _selectedProfileDiscovery = 'Everyone';
  String _selectedDataRetention = '1 Year';
  
  final List<String> _profileDiscoveryOptions = [
    'Everyone',
    'Kerala Users Only',
    'Friends Only',
    'Nobody',
  ];
  
  final List<String> _dataRetentionOptions = [
    '6 Months',
    '1 Year',
    '2 Years',
    'Until Deleted',
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    _loadPrivacySettings();
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _animationController.forward();
  }

  Future<void> _loadPrivacySettings() async {
    // Load privacy settings from secure storage or Firebase
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Kerala-themed background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  KeralaColors.primaryGreen,
                  Colors.white,
                ],
                stops: [0.0, 0.25],
              ),
            ),
          ),
          
          // Wave decoration  
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: AnimatedKeralaWaves(
              height: 60,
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
                expandedHeight: 100,
                pinned: true,
                backgroundColor: KeralaColors.primaryGreen,
                leading: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                title: const Text(
                  'Privacy Settings',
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
              
              // Privacy Warning
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: KeralaColors.kathakaliRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: KeralaColors.kathakaliRed.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.security_outlined,
                        color: KeralaColors.kathakaliRed,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Privacy Protection',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: KeralaColors.kathakaliRed,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Control how your Kerala journey is shared with others',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                        // Account Privacy
                        _buildAccountPrivacySection(),
                        
                        const SizedBox(height: 20),
                        
                        // Location Privacy
                        _buildLocationPrivacySection(),
                        
                        const SizedBox(height: 20),
                        
                        // Interaction Privacy
                        _buildInteractionPrivacySection(),
                        
                        const SizedBox(height: 20),
                        
                        // Data & Analytics
                        _buildDataAnalyticsSection(),
                        
                        const SizedBox(height: 20),
                        
                        // Security
                        _buildSecuritySection(),
                        
                        const SizedBox(height: 20),
                        
                        // Data Management
                        _buildDataManagementSection(),
                        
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

  Widget _buildAccountPrivacySection() {
    return SettingsSection(
      title: 'Account Privacy',
      icon: Icons.account_circle_outlined,
      iconColor: KeralaColors.primaryGreen,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _profileVisibility 
                ? KeralaColors.primaryGreen.withOpacity(0.1)
                : KeralaColors.kathakaliRed.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _profileVisibility 
                  ? KeralaColors.primaryGreen.withOpacity(0.3)
                  : KeralaColors.kathakaliRed.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _profileVisibility 
                      ? KeralaColors.primaryGreen 
                      : KeralaColors.kathakaliRed,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Icon(
                  _profileVisibility ? Icons.public : Icons.lock,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _profileVisibility ? 'Public Profile' : 'Private Profile',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: KeralaColors.teakBrown,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _profileVisibility 
                          ? 'Anyone can see your Kerala posts'
                          : 'Only approved followers can see your posts',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              
              Switch(
                value: _profileVisibility,
                onChanged: (value) {
                  setState(() => _profileVisibility = value);
                  _savePrivacySettings();
                },
                activeColor: KeralaColors.primaryGreen,
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        SettingsTile(
          title: 'Profile Discovery',
          subtitle: 'Who can find your profile - $_selectedProfileDiscovery',
          leading: Icons.search_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _showProfileDiscoveryOptions,
        ),
        
        PrivacyToggleTile(
          title: 'Show Online Status',
          subtitle: 'Let others see when you\'re active',
          icon: Icons.circle,
          iconColor: Colors.green,
          value: _showOnlineStatus,
          onChanged: (value) {
            setState(() => _showOnlineStatus = value);
            _savePrivacySettings();
          },
        ),
      ],
    );
  }

  Widget _buildLocationPrivacySection() {
    return SettingsSection(
      title: 'Location & Travel',
      icon: Icons.location_on_outlined,
      iconColor: KeralaColors.kathakaliRed,
      children: [
        PrivacyToggleTile(
          title: 'Location in Posts',
          subtitle: 'Add Kerala location tags to your posts',
          icon: Icons.location_on_outlined,
          iconColor: KeralaColors.kathakaliRed,
          value: _showLocationInPosts,
          onChanged: (value) {
            setState(() => _showLocationInPosts = value);
            _savePrivacySettings();
          },
        ),
        
        PrivacyToggleTile(
          title: 'Download Location Data',
          subtitle: 'Save location data for offline viewing',
          icon: Icons.download_outlined,
          iconColor: KeralaColors.backwaterBlue,
          value: _downloadLocation,
          onChanged: (value) {
            setState(() => _downloadLocation = value);
            _savePrivacySettings();
          },
        ),
      ],
    );
  }

  Widget _buildInteractionPrivacySection() {
    return SettingsSection(
      title: 'Interactions',
      icon: Icons.people_outline,
      iconColor: KeralaColors.spiceOrange,
      children: [
        PrivacyToggleTile(
          title: 'Allow Tagging',
          subtitle: 'Others can tag you in their Kerala posts',
          icon: Icons.local_offer_outlined,
          iconColor: KeralaColors.spiceOrange,
          value: _allowTagging,
          onChanged: (value) {
            setState(() => _allowTagging = value);
            _savePrivacySettings();
          },
        ),
        
        PrivacyToggleTile(
          title: 'Message Requests',
          subtitle: 'Allow messages from Kerala travelers',
          icon: Icons.message_outlined,
          iconColor: KeralaColors.backwaterBlue,
          value: _allowMessageRequests,
          onChanged: (value) {
            setState(() => _allowMessageRequests = value);
            _savePrivacySettings();
          },
        ),
      ],
    );
  }

  Widget _buildDataAnalyticsSection() {
    return SettingsSection(
      title: 'Data & Analytics',
      icon: Icons.analytics_outlined,
      iconColor: KeralaColors.monsoonBlue,
      children: [
        PrivacyToggleTile(
          title: 'Share Analytics',
          subtitle: 'Help improve Kerala Explorer with usage data',
          icon: Icons.analytics_outlined,
          iconColor: KeralaColors.monsoonBlue,
          value: _shareAnalytics,
          onChanged: (value) {
            setState(() => _shareAnalytics = value);
            _savePrivacySettings();
          },
        ),
        
        PrivacyToggleTile(
          title: 'Personalized Ads',
          subtitle: 'Show ads based on your Kerala interests',
          icon: Icons.ads_click_outlined,
          iconColor: KeralaColors.templeGold,
          value: _personalizedAds,
          onChanged: (value) {
            setState(() => _personalizedAds = value);
            _savePrivacySettings();
          },
        ),
        
        SettingsTile(
          title: 'Data Retention',
          subtitle: 'Keep data for $_selectedDataRetention',
          leading: Icons.schedule_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _showDataRetentionOptions,
        ),
      ],
    );
  }

  Widget _buildSecuritySection() {
    return SettingsSection(
      title: 'Security',
      icon: Icons.security_outlined,
      iconColor: KeralaColors.kathakaliRed,
      children: [
        PrivacyToggleTile(
          title: 'Two-Factor Authentication',
          subtitle: 'Extra security for your account',
          icon: Icons.verified_user_outlined,
          iconColor: KeralaColors.kathakaliRed,
          value: _twoFactorAuth,
          onChanged: (value) {
            if (value) {
              _setup2FA();
            } else {
              setState(() => _twoFactorAuth = value);
              _savePrivacySettings();
            }
          },
        ),
        
        PrivacyToggleTile(
          title: 'Login Alerts',
          subtitle: 'Get notified of new device logins',
          icon: Icons.notification_important_outlined,
          iconColor: KeralaColors.spiceOrange,
          value: _loginAlerts,
          onChanged: (value) {
            setState(() => _loginAlerts = value);
            _savePrivacySettings();
          },
        ),
        
        PrivacyToggleTile(
          title: 'Privacy Screen',
          subtitle: 'Hide app content when in background',
          icon: Icons.privacy_tip_outlined,
          iconColor: KeralaColors.teakBrown,
          value: _privacyScreen,
          onChanged: (value) {
            setState(() => _privacyScreen = value);
            _savePrivacySettings();
          },
        ),
      ],
    );
  }

  Widget _buildDataManagementSection() {
    return SettingsSection(
      title: 'Data Management',
      icon: Icons.storage_outlined,
      iconColor: KeralaColors.teakBrown,
      children: [
        PrivacyToggleTile(
          title: 'Auto Data Backup',
          subtitle: 'Backup your Kerala memories to cloud',
          icon: Icons.backup_outlined,
          iconColor: KeralaColors.backwaterBlue,
          value: _dataBackup,
          onChanged: (value) {
            setState(() => _dataBackup = value);
            _savePrivacySettings();
          },
        ),
        
        SettingsTile(
          title: 'Download My Data',
          subtitle: 'Export all your Kerala Explorer data',
          leading: Icons.download_for_offline_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _initiateDataDownload,
        ),
        
        SettingsTile(
          title: 'Delete Account',
          subtitle: 'Permanently remove your account',
          leading: Icons.delete_forever_outlined,
          leadingColor: KeralaColors.kathakaliRed,
          titleColor: KeralaColors.kathakaliRed,
          trailing: Icons.arrow_forward_ios,
          onTap: _showDeleteAccountDialog,
        ),
      ],
    );
  }

  void _showProfileDiscoveryOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            const SizedBox(height: 20),
            
            Text(
              'Who can find your profile?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
            
            const SizedBox(height: 20),
            
            ...List.generate(_profileDiscoveryOptions.length, (index) {
              final option = _profileDiscoveryOptions[index];
              final isSelected = option == _selectedProfileDiscovery;
              
              return ListTile(
                leading: Icon(
                  _getDiscoveryIcon(option),
                  color: isSelected ? KeralaColors.primaryGreen : Colors.grey[600],
                ),
                title: Text(option),
                subtitle: Text(_getDiscoveryDescription(option)),
                trailing: isSelected 
                    ? Icon(Icons.check, color: KeralaColors.primaryGreen)
                    : null,
                onTap: () {
                  setState(() => _selectedProfileDiscovery = option);
                  Navigator.pop(context);
                  _savePrivacySettings();
                },
              );
            }),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showDataRetentionOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            const SizedBox(height: 20),
            
            Text(
              'Data Retention Period',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'How long to keep your data after account deletion',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            
            const SizedBox(height: 20),
            
            ...List.generate(_dataRetentionOptions.length, (index) {
              final option = _dataRetentionOptions[index];
              final isSelected = option == _selectedDataRetention;
              
              return ListTile(
                leading: Icon(
                  Icons.schedule,
                  color: isSelected ? KeralaColors.primaryGreen : Colors.grey[600],
                ),
                title: Text(option),
                trailing: isSelected 
                    ? Icon(Icons.check, color: KeralaColors.primaryGreen)
                    : null,
                onTap: () {
                  setState(() => _selectedDataRetention = option);
                  Navigator.pop(context);
                  _savePrivacySettings();
                },
              );
            }),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  IconData _getDiscoveryIcon(String option) {
    switch (option) {
      case 'Everyone':
        return Icons.public;
      case 'Kerala Users Only':
        return Icons.location_on;
      case 'Friends Only':
        return Icons.people;
      case 'Nobody':
        return Icons.visibility_off;
      default:
        return Icons.help;
    }
  }

  String _getDiscoveryDescription(String option) {
    switch (option) {
      case 'Everyone':
        return 'Anyone can find and view your profile';
      case 'Kerala Users Only':
        return 'Only users with Kerala interests';
      case 'Friends Only':
        return 'Only people you follow can find you';
      case 'Nobody':
        return 'Your profile won\'t appear in searches';
      default:
        return '';
    }
  }

  void _setup2FA() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(Icons.security, color: KeralaColors.primaryGreen),
            const SizedBox(width: 8),
            const Text('Setup 2FA'),
          ],
        ),
        content: const Text(
          'Two-factor authentication adds an extra layer of security to your Kerala Explorer account.\n\n'
          'You\'ll need an authenticator app like Google Authenticator or Authy.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _twoFactorAuth = true);
              _savePrivacySettings();
              // Navigate to 2FA setup screen
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: KeralaColors.primaryGreen,
            ),
            child: const Text('Setup', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _initiateDataDownload() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Download Data'),
        content: const Text(
          'We\'ll prepare a download of all your Kerala Explorer data including:\n\n'
          '• Posts and photos\n'
          '• Comments and likes\n'
          '• Profile information\n'
          '• Location data\n\n'
          'This may take up to 48 hours. We\'ll notify you when ready.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSuccessSnackBar('Data download request submitted');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: KeralaColors.primaryGreen,
            ),
            child: const Text('Request', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(Icons.warning, color: KeralaColors.kathakaliRed),
            const SizedBox(width: 8),
            const Text('Delete Account'),
          ],
        ),
        content: const Text(
          'This action cannot be undone. Your Kerala memories, posts, and profile will be permanently deleted.\n\n'
          'Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to account deletion confirmation screen
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: KeralaColors.kathakaliRed,
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _savePrivacySettings() async {
    // Save privacy settings to secure storage
    await Future.delayed(const Duration(milliseconds: 100));
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: KeralaColors.primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
