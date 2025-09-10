import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/theme/kerala_colors.dart';
import '../models/post_model.dart';
import '../../profile/screens/user_profile_screen.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  
  const PostCard({Key? key, required this.post}) : super(key: key);

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> 
    with TickerProviderStateMixin {
  
  late AnimationController _likeAnimationController;
  late AnimationController _scaleAnimationController;
  late Animation<double> _scaleAnimation;
  
  bool isLiked = false;
  bool showHeart = false;

  @override
  void initState() {
    super.initState();
    
    _likeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _scaleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleAnimationController, curve: Curves.easeInOut),
    );
    
    isLiked = widget.post.isLikedByCurrentUser;
  }

  @override
  void dispose() {
    _likeAnimationController.dispose();
    _scaleAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: KeralaColors.primaryGreen.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with user info
                _buildPostHeader(),
                
                // Image with Kerala-style overlay
                _buildImageSection(),
                
                // Actions (like, comment, share)
                _buildActionSection(),
                
                // Caption and hashtags
                _buildCaptionSection(),
                
                // Comments preview
                _buildCommentsPreview(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPostHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _navigateToProfile(),
            child: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22.5),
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
                  borderRadius: BorderRadius.circular(20),
                  child: CachedNetworkImage(
                    imageUrl: widget.post.userProfileImage,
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
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _navigateToProfile(),
                  child: Text(
                    widget.post.userName,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: KeralaColors.teakBrown,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 14,
                      color: KeralaColors.kathakaliRed,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.post.location ?? 'Kerala, India',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      timeago.format(widget.post.createdAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: Colors.grey[600],
            ),
            onSelected: (value) => _handleMenuAction(value),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    const Text('Report'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share_outlined, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    const Text('Share'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return GestureDetector(
      onTap: () => _handleImageTap(),
      onTapDown: (_) => _scaleAnimationController.forward(),
      onTapUp: (_) => _scaleAnimationController.reverse(),
      onTapCancel: () => _scaleAnimationController.reverse(),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: 300,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: widget.post.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[300],
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        KeralaColors.primaryGreen,
                      ),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.error, color: Colors.grey),
                ),
              ),
            ),
          ),
          
          // Kerala-style gradient overlay
          Container(
            width: double.infinity,
            height: 300,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  Colors.black.withOpacity(0.1),
                ],
              ),
            ),
          ),
          
          // Animated heart for double tap
          if (showHeart)
            Positioned.fill(
              child: Center(
                child: AnimatedBuilder(
                  animation: _likeAnimationController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _likeAnimationController.value,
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
    );
  }

  Widget _buildActionSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Like button
          GestureDetector(
            onTap: _toggleLike,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isLiked ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(isLiked),
                size: 28,
                color: isLiked ? KeralaColors.kathakaliRed : Colors.grey[600],
              ),
            ),
          ),
          
          const SizedBox(width: 20),
          
          // Comment button
          GestureDetector(
            onTap: _openComments,
            child: Icon(
              Icons.chat_bubble_outline,
              size: 26,
              color: Colors.grey[600],
            ),
          ),
          
          const SizedBox(width: 20),
          
          // Share button
          GestureDetector(
            onTap: _sharePost,
            child: Icon(
              Icons.send_outlined,
              size: 26,
              color: Colors.grey[600],
            ),
          ),
          
          const Spacer(),
          
          // Save button
          GestureDetector(
            onTap: _toggleSave,
            child: Icon(
              Icons.bookmark_border,
              size: 26,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptionSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Likes count
          if (widget.post.likesCount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${widget.post.likesCount} likes',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: KeralaColors.teakBrown,
                ),
              ),
            ),
          
          // Caption
          RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.black87,
                height: 1.3,
              ),
              children: [
                TextSpan(
                  text: widget.post.userName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const TextSpan(text: ' '),
                TextSpan(text: widget.post.caption),
              ],
            ),
          ),
          
          // Hashtags
          if (widget.post.hashtags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: widget.post.hashtags.take(5).map((hashtag) {
                  return GestureDetector(
                    onTap: () => _searchHashtag(hashtag),
                    child: Text(
                      hashtag,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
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

  Widget _buildCommentsPreview() {
    if (widget.post.commentsCount == 0) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: GestureDetector(
        onTap: _openComments,
        child: Text(
          'View all ${widget.post.commentsCount} comments',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ),
    );
  }

  void _handleImageTap() {
    setState(() {
      showHeart = true;
    });
    
    _likeAnimationController.forward().then((_) {
      setState(() {
        showHeart = false;
      });
      _likeAnimationController.reset();
    });
    
    if (!isLiked) {
      _toggleLike();
    }
  }

  void _toggleLike() {
    setState(() {
      isLiked = !isLiked;
    });
    
    // TODO: Implement Firebase like functionality
    // firestoreService.toggleLike(widget.post.id);
  }

  void _toggleSave() {
    // TODO: Implement save functionality
  }

  void _sharePost() {
    // TODO: Implement share functionality
  }

  void _openComments() {
    // TODO: Navigate to comments screen
  }

  void _searchHashtag(String hashtag) {
    // TODO: Navigate to hashtag search
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserProfileScreen(userId: widget.post.userId),
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'report':
        // TODO: Implement report functionality
        break;
      case 'share':
        _sharePost();
        break;
    }
  }
}
