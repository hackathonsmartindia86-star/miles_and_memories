import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/kerala_wave_painter.dart';
import '../../../shared/widgets/animated_counter.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../services/profile_service.dart';
import '../models/user_model.dart';
import '../../../features/authentication/services/auth_service.dart';
import '../../../features/home/models/post_model.dart';
import '../../../shared/services/firestore_service.dart';
import 'edit_profile_screen.dart';
import '../../../features/settings/screens/settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  
  late AnimationController _headerAnimationController;
  late AnimationController _contentAnimationController;
  late Animation<double> _headerFadeAnimation;
  late Animation<Offset> _headerSlideAnimation;
  late Animation<double> _contentFadeAnimation;
  
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;
  
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _setupScrollListener();
  }

  void _initializeAnimations() {
    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _contentAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _headerFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerAnimationController, curve: Curves.easeInOut),
    );
    
    _headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0.0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerAnimationController, curve: Curves.easeOut));
    
    _contentFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _contentAnimationController, curve: Curves.easeIn),
    );
    
    // Start animations
    _headerAnimationController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _contentAnimationController.forward();
    });
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      final shouldShowTitle = _scrollController.offset > 200;
      if (shouldShowTitle != _showAppBarTitle) {
        setState(() => _showAppBarTitle = shouldShowTitle);
      }
    });
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    _contentAnimationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Scaffold(
      body: Consumer<AuthService>(
        builder: (context, authService, child) {
          final user = authService.currentUser;
          if (user == null) {
            return _buildNotLoggedInView();
          }
          
          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Custom App Bar with Kerala theming
              _buildKeralaAppBar(user),
              
              // Profile Header
              SliverToBoxAdapter(
                child: _buildProfileHeader(user),
              ),
              
              // Stats Section
              SliverToBoxAdapter(
                child: _buildStatsSection(),
              ),
              
              // Kerala Achievements Section
              SliverToBoxAdapter(
                child: _buildAchievementsSection(),
              ),
              
              // Posts Grid
              _buildPostsGrid(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildKeralaAppBar(user) {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: KeralaColors.primaryGreen,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: KeralaColors.keralaGradient,
          ),
          child: AnimatedKeralaWaves(
            height: 120,
            color: Colors.white.withOpacity(0.1),
            waveType: WaveType.kerala,
          ),
        ),
        title: AnimatedOpacity(
          opacity: _showAppBarTitle ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Text(
            user.displayName ?? 'Kerala Explorer',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SettingsScreen()),
          ),
          icon: const Icon(Icons.settings_outlined, color: Colors.white),
        ),
        IconButton(
          onPressed: _showProfileMenu,
          icon: const Icon(Icons.more_vert, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildProfileHeader(user) {
    return FadeTransition(
      opacity: _headerFadeAnimation,
      child: SlideTransition(
        position: _headerSlideAnimation,
        child: Container(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Column(
            children: [
              // Profile Picture with Kerala-style border
              Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [
                          KeralaColors.templeGold,
                          KeralaColors.spiceOrange,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: KeralaColors.primaryGreen.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: user.photoURL ?? '',
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.grey,
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            decoration: BoxDecoration(
                              color: KeralaColors.primaryGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  // Online status indicator
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Name and Verification
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      user.displayName ?? 'Kerala Explorer',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: KeralaColors.teakBrown,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.verified,
                    color: KeralaColors.primaryGreen,
                    size: 20,
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Bio
              Text(
                'Kerala Explorer 🌴 | Capturing moments from God\'s Own Country',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 20),
              
              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    icon: Icons.edit_outlined,
                    label: 'Edit Profile',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                    ),
                  ),
                  _buildActionButton(
                    icon: Icons.share_outlined,
                    label: 'Share Profile',
                    onPressed: _shareProfile,
                  ),
                  _buildActionButton(
                    icon: Icons.qr_code_outlined,
                    label: 'QR Code',
                    onPressed: _showQRCode,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          label: Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: KeralaColors.primaryGreen.withOpacity(0.1),
            foregroundColor: KeralaColors.primaryGreen,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: KeralaColors.primaryGreen.withOpacity(0.3),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return FadeTransition(
      opacity: _contentFadeAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              count: 156,
              label: 'Posts',
              icon: Icons.photo_camera_outlined,
              color: KeralaColors.primaryGreen,
            ),
            Container(
              width: 1,
              height: 40,
              color: Colors.grey[300],
            ),
            _buildStatItem(
              count: 2847,
              label: 'Followers',
              icon: Icons.people_outlined,
              color: KeralaColors.kathakaliRed,
            ),
            Container(
              width: 1,
              height: 40,
              color: Colors.grey[300],
            ),
            _buildStatItem(
              count: 1205,
              label: 'Following',
              icon: Icons.person_add_outlined,
              color: KeralaColors.spiceOrange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required int count,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        AnimatedCounter(
          value: count,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: KeralaColors.teakBrown,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementsSection() {
    return FadeTransition(
      opacity: _contentFadeAnimation,
      child: Container(
        margin: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  color: KeralaColors.templeGold,
                ),
                const SizedBox(width: 8),
                Text(
                  'Kerala Explorer Badges',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: KeralaColors.teakBrown,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _getAchievements().length,
                itemBuilder: (context, index) {
                  final achievement = _getAchievements()[index];
                  return Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 12),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: achievement['color'].withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: achievement['color'],
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            achievement['icon'],
                            color: achievement['color'],
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          achievement['title'],
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostsGrid() {
    return Consumer<FirestoreService>(
      builder: (context, firestoreService, child) {
        return StreamBuilder<List<PostModel>>(
          stream: firestoreService.getUserPosts(
            Provider.of<AuthService>(context, listen: false).currentUser!.uid,
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 2,
                  mainAxisSpacing: 2,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => const ShimmerLoading(
                    width: double.infinity,
                    height: double.infinity,
                  ),
                  childCount: 9,
                ),
              );
            }
            
            final posts = snapshot.data ?? [];
            
            if (posts.isEmpty) {
              return SliverToBoxAdapter(
                child: Container(
                  height: 300,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.photo_camera_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'No Posts Yet',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Start sharing your Kerala adventures!',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            
            return SliverPadding(
              padding: const EdgeInsets.all(4),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 2,
                  mainAxisSpacing: 2,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildPostGridItem(posts[index]),
                  childCount: posts.length,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPostGridItem(PostModel post) {
    return GestureDetector(
      onTap: () => _openPostDetail(post),
      child: Hero(
        tag: 'post_${post.id}',
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: post.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const ShimmerLoading(
                    width: double.infinity,
                    height: double.infinity,
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.error, color: Colors.grey),
                  ),
                ),
                
                // Post overlay with stats
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite,
                          size: 12,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${post.likesCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotLoggedInView() {
    return Container(
      decoration: const BoxDecoration(
        gradient: KeralaColors.keralaGradient,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 80,
              color: Colors.white.withOpacity(0.7),
            ),
            const SizedBox(height: 20),
            Text(
              'Please Sign In',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to view your Kerala journey',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper methods
  List<Map<String, dynamic>> _getAchievements() {
    return [
      {
        'title': 'Backwater Explorer',
        'icon': Icons.rowing_outlined,
        'color': KeralaColors.backwaterBlue,
      },
      {
        'title': 'Hill Station Lover',
        'icon': Icons.landscape_outlined,
        'color': KeralaColors.primaryGreen,
      },
      {
        'title': 'Cultural Explorer',
        'icon': Icons.theater_comedy_outlined,
        'color': KeralaColors.kathakaliRed,
      },
      {
        'title': 'Spice Hunter',
        'icon': Icons.local_florist_outlined,
        'color': KeralaColors.spiceOrange,
      },
      {
        'title': 'Beach Walker',
        'icon': Icons.beach_access_outlined,
        'color': KeralaColors.monsoonBlue,
      },
    ];
  }

  void _shareProfile() {
    // Implement share functionality
  }

  void _showQRCode() {
    // Implement QR code display
  }

  void _showProfileMenu() {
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
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & Support'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: KeralaColors.kathakaliRed),
              title: const Text('Sign Out', style: TextStyle(color: KeralaColors.kathakaliRed)),
              onTap: () async {
                Navigator.pop(context);
                await Provider.of<AuthService>(context, listen: false).signOut();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openPostDetail(PostModel post) {
    Navigator.pushNamed(
      context,
      '/post-detail',
      arguments: post.id,
    );
  }
}
