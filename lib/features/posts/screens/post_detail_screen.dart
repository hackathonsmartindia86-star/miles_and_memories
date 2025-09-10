import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../../shared/services/firestore_service.dart';
import '../../../features/home/models/post_model.dart';
import '../../../features/authentication/services/auth_service.dart';
import '../widgets/comment_preview_card.dart';
import 'comments_screen.dart';

class PostDetailScreen extends StatefulWidget {
  final String postId;
  
  const PostDetailScreen({Key? key, required this.postId}) : super(key: key);

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen>
    with TickerProviderStateMixin {
  
  late AnimationController _animationController;
  late AnimationController _likeAnimationController;
  late AnimationController _shareAnimationController;
  
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _likeScaleAnimation;
  late Animation<double> _shareScaleAnimation;
  
  PostModel? _post;
  bool _isLoading = true;
  bool _isLiked = false;
  bool _showFullCaption = false;
  bool _isLikeLoading = false;
  bool _showHeart = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadPost();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _likeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _shareAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
    
    _likeScaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _likeAnimationController, curve: Curves.elasticOut),
    );
    
    _shareScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _shareAnimationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _loadPost() async {
    try {
      final firestoreService = Provider.of<FirestoreService>(context, listen: false);
      // In a real app, you'd fetch the post by ID
      // For now, we'll simulate loading
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Mock post data
      setState(() {
        _post = _createMockPost();
        _isLoading = false;
      });
      
      _animationController.forward();
      
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to load post');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _likeAnimationController.dispose();
    _shareAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen();
    }
    
    if (_post == null) {
      return _buildErrorScreen();
    }
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Main content
          CustomScrollView(
            slivers: [
              // Image section
              SliverAppBar(
                expandedHeight: MediaQuery.of(context).size.height * 0.6,
                pinned: false,
                backgroundColor: Colors.transparent,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: IconButton(
                      onPressed: _showPostMenu,
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(
                    tag: 'post_${widget.postId}',
                    child: GestureDetector(
                      onTap: _showFullScreenImage,
                      onDoubleTap: _handleDoubleTap,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: _post!.imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const ShimmerLoading(
                              width: double.infinity,
                              height: double.infinity,
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[800],
                              child: const Icon(
                                Icons.error,
                                color: Colors.white,
                                size: 50,
                              ),
                            ),
                          ),
                          
                          // Gradient overlay
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.6),
                                ],
                                stops: const [0.0, 0.7, 1.0],
                              ),
                            ),
                          ),
                          
                          // Double tap heart animation
                          if (_showHeart)
                            Positioned.fill(
                              child: Center(
                                child: AnimatedBuilder(
                                  animation: _likeAnimationController,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: _likeAnimationController.value * 2,
                                      child: Opacity(
                                        opacity: 1.0 - _likeAnimationController.value,
                                        child: Icon(
                                          Icons.favorite,
                                          size: 100,
                                          color: KeralaColors.kathakaliRed,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              // Content section
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25),
                    ),
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Post header
                          _buildPostHeader(),
                          
                          // Action buttons
                          _buildActionButtons(),
                          
                          // Likes and stats
                          _buildLikesSection(),
                          
                          // Caption
                          _buildCaptionSection(),
                          
                          // Comments preview
                          _buildCommentsSection(),
                          
                          const SizedBox(height: 100), // Space for bottom actions
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // Bottom action bar
          _buildBottomActionBar(),
        ],
      ),
    );
  }

  Widget _buildPostHeader() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      child: Row(
        children: [
          // Profile picture
          GestureDetector(
            onTap: () => _navigateToProfile(),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(
                  colors: [KeralaColors.primaryGreen, KeralaColors.coconutGreen],
                ),
                border: Border.all(
                  color: KeralaColors.templeGold,
                  width: 2,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(23),
                  child: CachedNetworkImage(
                    imageUrl: _post!.userProfileImage,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.person, color: Colors.grey),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: KeralaColors.primaryGreen,
                      child: const Icon(Icons.person, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _navigateToProfile(),
                  child: Text(
                    _post!.userName,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: KeralaColors.teakBrown,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (_post!.location != null) ...[
                      Icon(
                        Icons.location_on,
                        size: 14,
                        color: KeralaColors.kathakaliRed,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _post!.location!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      timeago.format(_post!.createdAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
      child: Row(
        children: [
          // Like button
          ScaleTransition(
            scale: _likeScaleAnimation,
            child: GestureDetector(
              onTap: _toggleLike,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  _isLiked ? Icons.favorite : Icons.favorite_border,
                  key: ValueKey(_isLiked),
                  size: 32,
                  color: _isLiked ? KeralaColors.kathakaliRed : Colors.grey[600],
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 20),
          
          // Comment button
          GestureDetector(
            onTap: _openComments,
            child: Icon(
              Icons.chat_bubble_outline,
              size: 30,
              color: Colors.grey[600],
            ),
          ),
          
          const SizedBox(width: 20),
          
          // Share button
          ScaleTransition(
            scale: _shareScaleAnimation,
            child: GestureDetector(
              onTapDown: (_) => _shareAnimationController.forward(),
              onTapUp: (_) {
                _shareAnimationController.reverse();
                _sharePost();
              },
              onTapCancel: () => _shareAnimationController.reverse(),
              child: Icon(
                Icons.send_outlined,
                size: 30,
                color: Colors.grey[600],
              ),
            ),
          ),
          
          const Spacer(),
          
          // Save button
          GestureDetector(
            onTap: _toggleSave,
            child: Icon(
              Icons.bookmark_border,
              size: 30,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLikesSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
      margin: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Likes count
          if (_post!.likesCount > 0)
            GestureDetector(
              onTap: _showLikesList,
              child: RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.black87,
                  ),
                  children: [
                    TextSpan(
                      text: '${_post!.likesCount}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(
                      text: _post!.likesCount == 1 ? ' like' : ' likes',
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCaptionSection() {
    final hasLongCaption = _post!.caption.length > 100;
    final displayCaption = _showFullCaption || !hasLongCaption
        ? _post!.caption
        : '${_post!.caption.substring(0, 100)}...';
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
      margin: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.black87,
                height: 1.4,
              ),
              children: [
                TextSpan(
                  text: _post!.userName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const TextSpan(text: ' '),
                TextSpan(text: displayCaption),
              ],
            ),
          ),
          
          if (hasLongCaption && !_showFullCaption)
            GestureDetector(
              onTap: () => setState(() => _showFullCaption = true),
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'more',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
          
          // Hashtags
          if (_post!.hashtags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _post!.hashtags.map((hashtag) {
                  return GestureDetector(
                    onTap: () => _searchHashtag(hashtag),
                    child: Text(
                      hashtag,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: KeralaColors.primaryGreen,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCommentsSection() {
    if (_post!.commentsCount == 0) {
      return const SizedBox.shrink();
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
      margin: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: _openComments,
            child: Text(
              'View all ${_post!.commentsCount} comments',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Recent comments preview
          ...List.generate(
            (_post!.commentsCount > 2 ? 2 : _post!.commentsCount),
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CommentPreviewCard(
                comment: _getMockComment(index),
                onTap: _openComments,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          left: AppConstants.paddingLarge,
          right: AppConstants.paddingLarge,
          top: 12,
          bottom: MediaQuery.of(context).padding.bottom + 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _openComments,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: Colors.grey[300]!,
                    ),
                  ),
                  child: Text(
                    'Add a comment...',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 12),
            
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: KeralaColors.primaryGreen,
                borderRadius: BorderRadius.circular(22.5),
                boxShadow: [
                  BoxShadow(
                    color: KeralaColors.primaryGreen.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: _openComments,
                icon: const Icon(
                  Icons.send,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            const Text(
              'Post not found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  // Helper methods
  PostModel _createMockPost() {
    return PostModel(
      id: widget.postId,
      userId: 'user123',
      userName: 'Kerala Wanderer',
      userProfileImage: 'https://example.com/profile.jpg',
      imageUrl: 'https://example.com/kerala-image.jpg',
      caption: 'Mesmerizing sunset at Varkala Beach! The golden hues painting the sky as waves gently kiss the cliff. Kerala never fails to amaze with its natural beauty. 🌅✨',
      hashtags: ['#VarkalaBeach', '#KeralaBeaches', '#SunsetViews', '#GodsOwnCountry', '#IncredibleIndia'],
      location: 'Varkala Beach, Kerala',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      likesCount: 342,
      commentsCount: 28,
      isLikedByCurrentUser: false,
    );
  }

  Map<String, dynamic> _getMockComment(int index) {
    final comments = [
      {
        'userName': 'TravelBug_India',
        'comment': 'Absolutely stunning! Adding this to my Kerala itinerary 😍',
        'timeAgo': '2h',
      },
      {
        'userName': 'Kerala_Explorer',
        'comment': 'Varkala is magical during sunset! Great capture 📸',
        'timeAgo': '1h',
      },
    ];
    return comments[index];
  }

  void _handleDoubleTap() {
    if (!_isLiked) {
      _toggleLike();
    }
    
    setState(() => _showHeart = true);
    _likeAnimationController.forward().then((_) {
      setState(() => _showHeart = false);
      _likeAnimationController.reset();
    });
  }

  Future<void> _toggleLike() async {
    if (_isLikeLoading) return;
    
    setState(() {
      _isLikeLoading = true;
      _isLiked = !_isLiked;
    });
    
    _likeAnimationController.forward().then((_) {
      _likeAnimationController.reverse();
    });
    
    try {
      // Implement like/unlike logic
      await Future.delayed(const Duration(milliseconds: 300));
      
    } catch (e) {
      // Revert on error
      setState(() => _isLiked = !_isLiked);
      _showErrorSnackBar('Failed to ${_isLiked ? 'like' : 'unlike'} post');
    } finally {
      setState(() => _isLikeLoading = false);
    }
  }

  void _toggleSave() {
    // Implement save functionality
  }

  void _sharePost() {
    // Implement share functionality
  }

  void _openComments() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CommentsScreen(
          postId: widget.postId,
          postOwnerId: _post!.userId,
        ),
      ),
    );
  }

  void _showFullScreenImage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: Center(
            child: PhotoView(
              imageProvider: CachedNetworkImageProvider(_post!.imageUrl),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToProfile() {
    Navigator.pushNamed(
      context,
      '/user-profile',
      arguments: _post!.userId,
    );
  }

  void _searchHashtag(String hashtag) {
    Navigator.pushNamed(
      context,
      '/search',
      arguments: hashtag,
    );
  }

  void _showLikesList() {
    // Show list of users who liked the post
  }

  void _showPostMenu() {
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
              title: const Text('Report Post'),
              onTap: () {
                Navigator.pop(context);
                // Implement report functionality
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Copy Link'),
              onTap: () {
                Navigator.pop(context);
                // Implement copy link
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text('Share Post'),
              onTap: () {
                Navigator.pop(context);
                _sharePost();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: KeralaColors.kathakaliRed,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
