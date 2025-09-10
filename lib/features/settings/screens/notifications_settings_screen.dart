import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/kerala_wave_painter.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';
import '../widgets/notification_toggle_tile.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends State<NotificationsSettingsScreen>
    with TickerProviderStateMixin {
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  // Notification Settings State
  bool _pushNotificationsEnabled = true;
  bool _postLikesEnabled = true;
  bool _commentsEnabled = true;
  bool _followersEnabled = true;
  bool _storiesEnabled = true;
  bool _keralaUpdatesEnabled = true;
  bool _locationRemindersEnabled = false;
  bool _weeklyDigestEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _inAppNotificationsEnabled = true;
  
  String _selectedNotificationSound = 'Default';
  String _selectedDigestDay = 'Sunday';
  TimeOfDay _quietHoursStart = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietHoursEnd = const TimeOfDay(hour: 8, minute: 0);
  bool _quietHoursEnabled = false;

  final List<String> _notificationSounds = [
    'Default',
    'Kerala Drums',
    'Temple Bell',
    'Ocean Waves',
    'Bird Chirping',
    'Silent',
  ];

  final List<String> _digestDays = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    _loadNotificationSettings();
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

  Future<void> _loadNotificationSettings() async {
    // Load settings from SharedPreferences or Firebase
    // This is a mock implementation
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
                  'Notification Settings',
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
                        // Master Toggle
                        _buildMasterToggleSection(),
                        
                        const SizedBox(height: 20),
                        
                        // Push Notifications
                        _buildPushNotificationsSection(),
                        
                        const SizedBox(height: 20),
                        
                        // Sound & Vibration
                        _buildSoundVibrationSection(),
                        
                        const SizedBox(height: 20),
                        
                        // Kerala Updates
                        _buildKeralaUpdatesSection(),
                        
                        const SizedBox(height: 20),
                        
                        // Quiet Hours
                        _buildQuietHoursSection(),
                        
                        const SizedBox(height: 20),
                        
                        // Advanced Settings
                        _buildAdvancedSection(),
                        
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

  Widget _buildMasterToggleSection() {
    return SettingsSection(
      title: 'Notifications',
      icon: Icons.notifications_outlined,
      iconColor: KeralaColors.primaryGreen,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _pushNotificationsEnabled 
                ? KeralaColors.primaryGreen.withOpacity(0.1)
                : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _pushNotificationsEnabled 
                  ? KeralaColors.primaryGreen.withOpacity(0.3)
                  : Colors.grey[300]!,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _pushNotificationsEnabled 
                      ? KeralaColors.primaryGreen 
                      : Colors.grey[400],
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Icon(
                  _pushNotificationsEnabled 
                      ? Icons.notifications_active 
                      : Icons.notifications_off,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Push Notifications',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: KeralaColors.teakBrown,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _pushNotificationsEnabled 
                          ? 'Stay updated with Kerala moments'
                          : 'All notifications are disabled',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              
              Switch(
                value: _pushNotificationsEnabled,
                onChanged: (value) {
                  setState(() => _pushNotificationsEnabled = value);
                  _saveNotificationSettings();
                },
                activeColor: KeralaColors.primaryGreen,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPushNotificationsSection() {
    return SettingsSection(
      title: 'Activity Notifications',
      icon: Icons.forum_outlined,
      iconColor: KeralaColors.backwaterBlue,
      children: [
        NotificationToggleTile(
          title: 'Likes',
          subtitle: 'When someone likes your posts',
          icon: Icons.favorite_outline,
          iconColor: KeralaColors.kathakaliRed,
          value: _postLikesEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _postLikesEnabled = value);
            _saveNotificationSettings();
          },
        ),
        
        NotificationToggleTile(
          title: 'Comments',
          subtitle: 'When someone comments on your posts',
          icon: Icons.comment_outlined,
          iconColor: KeralaColors.spiceOrange,
          value: _commentsEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _commentsEnabled = value);
            _saveNotificationSettings();
          },
        ),
        
        NotificationToggleTile(
          title: 'New Followers',
          subtitle: 'When someone follows you',
          icon: Icons.person_add_outlined,
          iconColor: KeralaColors.primaryGreen,
          value: _followersEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _followersEnabled = value);
            _saveNotificationSettings();
          },
        ),
        
        NotificationToggleTile(
          title: 'Stories',
          subtitle: 'When people you follow post stories',
          icon: Icons.auto_stories_outlined,
          iconColor: KeralaColors.monsoonBlue,
          value: _storiesEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _storiesEnabled = value);
            _saveNotificationSettings();
          },
        ),
      ],
    );
  }

  Widget _buildSoundVibrationSection() {
    return SettingsSection(
      title: 'Sound & Vibration',
      icon: Icons.volume_up_outlined,
      iconColor: KeralaColors.spiceOrange,
      children: [
        NotificationToggleTile(
          title: 'Sound',
          subtitle: 'Play sound for notifications',
          icon: Icons.volume_up_outlined,
          iconColor: KeralaColors.spiceOrange,
          value: _soundEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _soundEnabled = value);
            _saveNotificationSettings();
          },
        ),
        
        if (_soundEnabled && _pushNotificationsEnabled)
          SettingsTile(
            title: 'Notification Sound',
            subtitle: _selectedNotificationSound,
            leading: Icons.music_note_outlined,
            trailing: Icons.arrow_forward_ios,
            enabled: _pushNotificationsEnabled,
            onTap: _showSoundPicker,
          ),
        
        NotificationToggleTile(
          title: 'Vibration',
          subtitle: 'Vibrate for notifications',
          icon: Icons.vibration_outlined,
          iconColor: KeralaColors.kathakaliRed,
          value: _vibrationEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _vibrationEnabled = value);
            _saveNotificationSettings();
          },
        ),
        
        NotificationToggleTile(
          title: 'In-App Notifications',
          subtitle: 'Show notifications while using the app',
          icon: Icons.notifications_active_outlined,
          iconColor: KeralaColors.primaryGreen,
          value: _inAppNotificationsEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _inAppNotificationsEnabled = value);
            _saveNotificationSettings();
          },
        ),
      ],
    );
  }

  Widget _buildKeralaUpdatesSection() {
    return SettingsSection(
      title: 'Kerala Updates',
      icon: Icons.explore_outlined,
      iconColor: KeralaColors.primaryGreen,
      children: [
        NotificationToggleTile(
          title: 'Kerala News & Updates',
          subtitle: 'Tourism updates and travel tips',
          icon: Icons.newspaper_outlined,
          iconColor: KeralaColors.primaryGreen,
          value: _keralaUpdatesEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _keralaUpdatesEnabled = value);
            _saveNotificationSettings();
          },
        ),
        
        NotificationToggleTile(
          title: 'Location Reminders',
          subtitle: 'Nearby Kerala attractions and spots',
          icon: Icons.location_on_outlined,
          iconColor: KeralaColors.kathakaliRed,
          value: _locationRemindersEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _locationRemindersEnabled = value);
            _saveNotificationSettings();
          },
        ),
        
        NotificationToggleTile(
          title: 'Weekly Digest',
          subtitle: 'Weekly summary of Kerala activities',
          icon: Icons.summarize_outlined,
          iconColor: KeralaColors.backwaterBlue,
          value: _weeklyDigestEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _weeklyDigestEnabled = value);
            _saveNotificationSettings();
          },
        ),
        
        if (_weeklyDigestEnabled && _pushNotificationsEnabled)
          SettingsTile(
            title: 'Digest Day',
            subtitle: 'Receive weekly digest on $_selectedDigestDay',
            leading: Icons.calendar_today_outlined,
            trailing: Icons.arrow_forward_ios,
            enabled: _pushNotificationsEnabled,
            onTap: _showDigestDayPicker,
          ),
      ],
    );
  }

  Widget _buildQuietHoursSection() {
    return SettingsSection(
      title: 'Quiet Hours',
      icon: Icons.bedtime_outlined,
      iconColor: KeralaColors.monsoonBlue,
      children: [
        NotificationToggleTile(
          title: 'Enable Quiet Hours',
          subtitle: 'Silence notifications during set hours',
          icon: Icons.bedtime_outlined,
          iconColor: KeralaColors.monsoonBlue,
          value: _quietHoursEnabled,
          enabled: _pushNotificationsEnabled,
          onChanged: (value) {
            setState(() => _quietHoursEnabled = value);
            _saveNotificationSettings();
          },
        ),
        
        if (_quietHoursEnabled && _pushNotificationsEnabled) ...[
          SettingsTile(
            title: 'Start Time',
            subtitle: _formatTime(_quietHoursStart),
            leading: Icons.access_time_outlined,
            trailing: Icons.arrow_forward_ios,
            enabled: _pushNotificationsEnabled,
            onTap: () => _selectTime(true),
          ),
          
          SettingsTile(
            title: 'End Time',
            subtitle: _formatTime(_quietHoursEnd),
            leading: Icons.access_time_filled_outlined,
            trailing: Icons.arrow_forward_ios,
            enabled: _pushNotificationsEnabled,
            onTap: () => _selectTime(false),
          ),
        ],
      ],
    );
  }

  Widget _buildAdvancedSection() {
    return SettingsSection(
      title: 'Advanced',
      icon: Icons.settings_outlined,
      iconColor: KeralaColors.teakBrown,
      children: [
        SettingsTile(
          title: 'Notification History',
          subtitle: 'View recent notifications',
          leading: Icons.history_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _showNotificationHistory,
        ),
        
        SettingsTile(
          title: 'System Settings',
          subtitle: 'Open device notification settings',
          leading: Icons.settings_applications_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _openSystemSettings,
        ),
        
        SettingsTile(
          title: 'Test Notification',
          subtitle: 'Send a test notification',
          leading: Icons.send_outlined,
          trailing: Icons.arrow_forward_ios,
          onTap: _sendTestNotification,
        ),
      ],
    );
  }

  void _showSoundPicker() {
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
              'Choose Notification Sound',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
            
            const SizedBox(height: 20),
            
            ...List.generate(_notificationSounds.length, (index) {
              final sound = _notificationSounds[index];
              final isSelected = sound == _selectedNotificationSound;
              
              return ListTile(
                leading: Icon(
                  sound == 'Silent' ? Icons.volume_off : Icons.music_note,
                  color: isSelected ? KeralaColors.primaryGreen : Colors.grey[600],
                ),
                title: Text(sound),
                trailing: isSelected 
                    ? Icon(Icons.check, color: KeralaColors.primaryGreen)
                    : null,
                onTap: () {
                  setState(() => _selectedNotificationSound = sound);
                  Navigator.pop(context);
                  _saveNotificationSettings();
                },
              );
            }),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showDigestDayPicker() {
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
              'Weekly Digest Day',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
            
            const SizedBox(height: 20),
            
            ...List.generate(_digestDays.length, (index) {
              final day = _digestDays[index];
              final isSelected = day == _selectedDigestDay;
              
              return ListTile(
                leading: Icon(
                  Icons.calendar_today,
                  color: isSelected ? KeralaColors.primaryGreen : Colors.grey[600],
                ),
                title: Text(day),
                trailing: isSelected 
                    ? Icon(Icons.check, color: KeralaColors.primaryGreen)
                    : null,
                onTap: () {
                  setState(() => _selectedDigestDay = day);
                  Navigator.pop(context);
                  _saveNotificationSettings();
                },
              );
            }),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _selectTime(bool isStartTime) async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _quietHoursStart : _quietHoursEnd,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: KeralaColors.primaryGreen,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (time != null) {
      setState(() {
        if (isStartTime) {
          _quietHoursStart = time;
        } else {
          _quietHoursEnd = time;
        }
      });
      _saveNotificationSettings();
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour == 0 ? 12 : hour}:$minute $period';
  }

  void _showNotificationHistory() {
    // Navigate to notification history screen
  }

  void _openSystemSettings() {
    // Open system notification settings
  }

  void _sendTestNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Test notification sent!'),
        backgroundColor: KeralaColors.primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> _saveNotificationSettings() async {
    // Save settings to SharedPreferences or Firebase
    // This is a mock implementation
    await Future.delayed(const Duration(milliseconds: 100));
  }
}
