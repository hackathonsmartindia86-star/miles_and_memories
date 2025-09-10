import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/kerala_wave_painter.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../../shared/widgets/animated_counter.dart';
import '../services/profile_service.dart';
import '../models/user_model.dart';
import '../../../features/home/models/post_model.dart';
import '../../../shared/services/firestore_service.dart';
import '../../../features/authentication/services/auth_service.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;
  
  const UserProfileScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen>
    with TickerProviderStateMixin {
  
  late AnimationController _headerAnimationController;
  late AnimationController _followAnimationController;
  late Animation<double> _headerFadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _followScaleAnimation;
  
  final ScrollController _scrollController = ScrollController();
  
  UserModel? _user;
  List<PostModel> _userPosts = [];
  bool _isLoading = true;
  bool _isFollowing = false;
  bool _isFollowLoading = false;
  bool _showAppBarTitle = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _setupScrollListener();
    _loadUserProfile();
  }

  void _initializeAnimations() {
    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _followAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _headerFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerAnimationController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerAnimationController, curve: Curves.easeOut));
    
    _followScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _followAnimationController, curve: Curves.easeInOut),
    );
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      final shouldShowTitle = _scrollController.offset > 200;
      if (shouldShowTitle != _showAppBarTitle) {
        setState(() => _showAppBarTitle = shouldShowTitle);
      }
    });
  }

  Future<void> _loadUserProfile() async {
    try {
      final firestoreService = Provider.of<FirestoreService>(context, listen: false);
      
      // Load user data and posts in parallel
      final userFuture = firestoreService.getUser(widget.userId);
      final postsFuture = firestoreService.getUserPosts(widget.userId).first;
      
      final results = await Future.wait([userFuture, postsFuture]);
      
      setState(() {
        _user = results[0] as UserModel?;
        _userPosts = results[1] as List<PostModel>;
        _isLoading = false;
      });
      
      _checkFollowStatus();
      _headerAnimationController.forward();
      
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to load profile');
    }
  }

  Future<void> _checkFollowStatus() async {
    // Check if current user is following this user
    final currentUser = Provider.of<AuthService>(context, listen: false).currentUser;
    if (currentUser == null) return;
    
    // Implement follow status check
    // setState(() => _isFollowing = ...");
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    _followAnimationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen();
    }
    
    if (_user == null) {
      return _buildErrorScreen();
    }
    
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Kerala-themed App Bar
          _buildKeralaAppBar(),
          
          // Profile Header
          SliverToBoxAdapter(
            child: _buildProfileHeader(),
          ),
          
          // Follow Actions
          SliverToBoxAdapter(
            child: _buildActionSection(),
          ),
          
          // Stats Section
          SliverToBoxAdapter(
            child: _buildStatsSection(),
          ),
          
          // Kerala Journey Section
          SliverToBoxAdapter(
            child: _buildKeralaJourneySection(),
          ),
          
          // Posts Grid
          _buildPostsGrid(),
        ],
      ),
    );
  }

  Widget _buildKeralaAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: KeralaColors.primaryGreen,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back, color: Colors.white),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: KeralaColors.keralaGradient,
          ),
          child: AnimatedKeralaWaves(
            height: 120,
            color: Colors.white.withOpacity(0.15),
            waveType: WaveType.kerala,
            duration: const Duration(seconds: 4),
          ),
        ),
        title: AnimatedOpacity(
          opacity: _showAppBarTitle ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Text(
            _user?.displayName ?? 'Kerala Explorer',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: _showProfileMenu,
          icon: const Icon(Icons.more_vert, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildProfileHeader() {
    return FadeTransition(
      opacity: _headerFadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Column(
            children: [
              // Profile Picture with Kerala Design
              Hero(
                tag: 'profile_${_user!.uid}',
                child: Stack(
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
                            KeralaColors.kathakaliRed,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: KeralaColors.primaryGreen.withOpacity(0.3),
                            blurRadius: 25,
                            spreadRadius: 5,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: _user!.photoURL ?? '',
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
                    
                    // Kerala Verified Badge
                    if (_user!.isVerified)
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: KeralaColors.templeGold,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.verified,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Name and Title
              Text(
                _user!.displayName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: KeralaColors.teakBrown,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 8),
              
              // Bio with Kerala theming
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  _user!.bio.isEmpty ? 'Kerala Explorer 🌴' : _user!.bio,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Join date
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: Colors.grey[500],
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Exploring since ${_formatDate(_user!.joinedAt)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionSection() {
    final currentUser = Provider.of<AuthService>(context, listen: false).currentUser;
    final isOwnProfile = currentUser?.uid == widget.userId;
    
    if (isOwnProfile) {
      return const SizedBox.shrink();
    }
    
    return FadeTransition(
      opacity: _headerFadeAnimation,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
        child: Row(
          children: [
            // Follow Button
            Expanded(
              child: ScaleTransition(
                scale: _followScaleAnimation,
                child: ElevatedButton(
                  onPressed: _isFollowLoading ? null : _toggleFollow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isFollowing 
                        ? Colors.grey[300] 
                        : KeralaColors.primaryGreen,
                    foregroundColor: _isFollowing 
                        ? Colors.black87 
                        : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: _isFollowing ? 2 : 8,
                    shadowColor: KeralaColors.primaryGreen.withOpacity(0.3),
                  ),
                  child: _isFollowLoading 
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _isFollowing ? Colors.black54 : Colors.white,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isFollowing 
                                  ? Icons.person_remove_outlined 
                                  : Icons.person_add_outlined,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isFollowing ? 'Unfollow' : 'Follow',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Message Button
            Expanded(
              child: OutlinedButton(
                onPressed: _sendMessage,
                style: OutlinedButton.styleFrom(
                  foregroundColor: KeralaColors.primaryGreen,
                  side: BorderSide(color: KeralaColors.primaryGreen),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.message_outlined, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Message',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return FadeTransition(
      opacity: _headerFadeAnimation,
      child: Container(
        margin: const EdgeInsets.all(AppConstants.paddingLarge),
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
              count: _userPosts.length,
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
              count: _user!.followersCount,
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
              count: _user!.followingCount,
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
    return GestureDetector(
      onTap: () => _showStatDetail(label),
      child: Column(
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
      ),
    );
  }

  Widget _buildKeralaJourneySection() {
    return FadeTransition(
      opacity: _headerFadeAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              KeralaColors.primaryGreen.withOpacity(0.05),
              KeralaColors.coconutGreen.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: KeralaColors.primaryGreen.withOpacity(0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: KeralaColors.primaryGreen,
                ),
                const SizedBox(width: 8),
                Text(
                  '${_user!.displayName}\'s Kerala Journey',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: KeralaColors.teakBrown,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Kerala locations visited (mock data)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _getVisitedLocations().map((location) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: KeralaColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: KeralaColors.primaryGreen.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 14,
                        color: KeralaColors.primaryGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        location,
                        style: TextStyle(
                          color: KeralaColors.primaryGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostsGrid() {
    if (_userPosts.isEmpty) {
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
                '${_user!.displayName} hasn\'t shared any Kerala moments yet',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
                textAlign: TextAlign.center,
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
          (context, index) => _buildPostGridItem(_userPosts[index]),
          childCount: _userPosts.length,
        ),
      ),
    );
  }

  Widget _buildPostGridItem(PostModel post) {
    return GestureDetector(
      onTap: () => _openPostDetail(post),
      child: Hero(
        tag: 'user_post_${post.id}',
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
                
                // Engagement overlay
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                        const SizedBox(width: 4),
                        Text(
                          '${post.likesCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.comment,
                          size: 12,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${post.commentsCount}',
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

  Widget _buildLoadingScreen() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: KeralaColors.keralaGradient,
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              SizedBox(height: 20),
              Text(
                'Loading profile...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: KeralaColors.keralaGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.white.withOpacity(0.7),
              ),
              const SizedBox(height: 20),
              Text(
                'Profile Not Found',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This user may not exist or profile is private',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: KeralaColors.primaryGreen,
                ),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper methods
  List<String> _getVisitedLocations() {
    return [
      'Munnar',
      'Alleppey',
      'Fort Kochi',
      'Wayanad',
      'Varkala',
      'Thekkady',
    ];
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  Future<void> _toggleFollow() async {
    setState(() => _isFollowLoading = true);
    
    _followAnimationController.forward().then((_) {
      _followAnimationController.reverse();
    });
    
    try {
      // Implement follow/unfollow logic
      await Future.delayed(const Duration(milliseconds: 500)); // Mock API call
      
      setState(() {
        _isFollowing = !_isFollowing;
        if (_isFollowing) {
          _user = _user!.copyWith(followersCount: _user!.followersCount + 1);
        } else {
          _user = _user!.copyWith(followersCount: _user!.followersCount - 1);
        }
      });
      
    } catch (e) {
      _showErrorSnackBar('Failed to ${_isFollowing ? 'unfollow' : 'follow'} user');
    } finally {
      setState(() => _isFollowLoading = false);
    }
  }

  void _sendMessage() {
    // Navigate to chat screen
  }

  void _showStatDetail(String statType) {
    // Show followers/following list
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
              leading: const Icon(Icons.report_outlined),
              title: const Text('Report User'),
              onTap: () {
                Navigator.pop(context);
                _reportUser();
              },
            ),
            ListTile(
              leading: const Icon(Icons.block_outlined),
              title: const Text('Block User'),
              onTap: () {
                Navigator.pop(context);
                _blockUser();
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text('Share Profile'),
              onTap: () {
                Navigator.pop(context);
                _shareProfile();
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

  void _reportUser() {
    // Implement report functionality
  }

  void _blockUser() {
    // Implement block functionality
  }

  void _shareProfile() {
    // Implement share functionality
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
