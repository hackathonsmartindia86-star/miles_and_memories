import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../../shared/services/firestore_service.dart';
import '../../../features/authentication/services/auth_service.dart';
import '../models/comment_model.dart';
import '../widgets/comment_tile.dart';
import '../widgets/reply_tile.dart';

class CommentsScreen extends StatefulWidget {
  final String postId;
  final String postOwnerId;
  
  const CommentsScreen({
    Key? key, 
    required this.postId,
    required this.postOwnerId,
  }) : super(key: key);

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen>
    with TickerProviderStateMixin {
  
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _commentFocusNode = FocusNode();
  
  late AnimationController _sendAnimationController;
  late AnimationController _listAnimationController;
  late Animation<double> _sendScaleAnimation;
  late Animation<double> _listFadeAnimation;
  
  List<CommentModel> _comments = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _replyingTo;
  CommentModel? _replyingToComment;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadComments();
    _commentFocusNode.addListener(_onFocusChanged);
  }

  void _initializeAnimations() {
    _sendAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _sendScaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _sendAnimationController, curve: Curves.easeInOut),
    );
    
    _listFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _listAnimationController, curve: Curves.easeIn),
    );
  }

  Future<void> _loadComments() async {
    try {
      final firestoreService = Provider.of<FirestoreService>(context, listen: false);
      final commentsStream = firestoreService.getComments(widget.postId);
      
      commentsStream.listen((snapshot) {
        setState(() {
          _comments = snapshot.docs.map((doc) => CommentModel.fromFirestore(doc)).toList();
          _isLoading = false;
        });
        
        if (!_listAnimationController.isCompleted) {
          _listAnimationController.forward();
        }
      });
      
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to load comments');
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    _commentFocusNode.dispose();
    _sendAnimationController.dispose();
    _listAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildKeralaAppBar(),
      body: Column(
        children: [
          // Comments list
          Expanded(
            child: _buildCommentsList(),
          ),
          
          // Comment input
          _buildCommentInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildKeralaAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Icon(
          Icons.arrow_back,
          color: KeralaColors.primaryGreen,
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Comments',
            style: TextStyle(
              color: KeralaColors.teakBrown,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!_isLoading)
            Text(
              '${_comments.length} ${_comments.length == 1 ? 'comment' : 'comments'}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                KeralaColors.primaryGreen.withOpacity(0.3),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCommentsList() {
    if (_isLoading) {
      return ListView.builder(
        itemCount: 6,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingLarge,
            vertical: 8,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerLoading(width: 40, height: 40, borderRadius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ShimmerLoading(width: 120, height: 16, borderRadius: 8),
                    const SizedBox(height: 8),
                    const ShimmerLoading(width: double.infinity, height: 14, borderRadius: 4),
                    const SizedBox(height: 4),
                    const ShimmerLoading(width: 200, height: 14, borderRadius: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    if (_comments.isEmpty) {
      return _buildEmptyComments();
    }
    
    return FadeTransition(
      opacity: _listFadeAnimation,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _comments.length,
        itemBuilder: (context, index) {
          final comment = _comments[index];
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: CommentTile(
              comment: comment,
              onReply: () => _startReply(comment),
              onLike: () => _toggleCommentLike(comment),
              onReport: () => _reportComment(comment),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyComments() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: KeralaColors.primaryGreen.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chat_bubble_outline,
              size: 60,
              color: KeralaColors.primaryGreen.withOpacity(0.7),
            ),
          ),
          
          const SizedBox(height: 24),
          
          Text(
            'Start the Conversation',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: KeralaColors.teakBrown,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Be the first to share your thoughts\nabout this Kerala moment!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
              height: 1.4,
            ),
          ),
          
          const SizedBox(height: 32),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
                  Icons.tips_and_updates_outlined,
                  size: 16,
                  color: KeralaColors.primaryGreen,
                ),
                const SizedBox(width: 8),
                Text(
                  'Share your Kerala experience',
                  style: TextStyle(
                    color: KeralaColors.primaryGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    final currentUser = Provider.of<AuthService>(context, listen: false).currentUser;
    
    return Container(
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
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reply indicator
          if (_replyingTo != null) _buildReplyIndicator(),
          
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // User avatar
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [KeralaColors.primaryGreen, KeralaColors.coconutGreen],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: CachedNetworkImage(
                      imageUrl: currentUser?.photoURL ?? '',
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.person, color: Colors.grey, size: 20),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: KeralaColors.primaryGreen,
                        child: const Icon(Icons.person, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Comment input field
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: _commentFocusNode.hasFocus 
                          ? KeralaColors.primaryGreen.withOpacity(0.5)
                          : Colors.grey[300]!,
                    ),
                  ),
                  child: TextField(
                    controller: _commentController,
                    focusNode: _commentFocusNode,
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: _replyingTo != null 
                          ? 'Reply to $_replyingTo...'
                          : 'Add a comment...',
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 8),
              
              // Send button
              ScaleTransition(
                scale: _sendScaleAnimation,
                child: GestureDetector(
                  onTapDown: (_) => _sendAnimationController.forward(),
                  onTapUp: (_) {
                    _sendAnimationController.reverse();
                    _sendComment();
                  },
                  onTapCancel: () => _sendAnimationController.reverse(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _commentController.text.trim().isEmpty
                          ? Colors.grey[300]
                          : KeralaColors.primaryGreen,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: _commentController.text.trim().isNotEmpty ? [
                        BoxShadow(
                          color: KeralaColors.primaryGreen.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ] : null,
                    ),
                    child: _isSending
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.send,
                            color: Colors.white,
                            size: 18,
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

  Widget _buildReplyIndicator() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: KeralaColors.primaryGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: KeralaColors.primaryGreen.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.reply,
            size: 16,
            color: KeralaColors.primaryGreen,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Replying to $_replyingTo',
              style: TextStyle(
                color: KeralaColors.primaryGreen,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          GestureDetector(
            onTap: _cancelReply,
            child: Icon(
              Icons.close,
              size: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  void _onFocusChanged() {
    setState(() {}); // Rebuild to update input decoration
  }

  Future<void> _sendComment() async {
    final commentText = _commentController.text.trim();
    if (commentText.isEmpty || _isSending) return;
    
    setState(() => _isSending = true);
    
    try {
      final firestoreService = Provider.of<FirestoreService>(context, listen: false);
      await firestoreService.addComment(widget.postId, commentText);
      
      _commentController.clear();
      _cancelReply();
      
      // Scroll to bottom to show new comment
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
      
    } catch (e) {
      _showErrorSnackBar('Failed to send comment');
    } finally {
      setState(() => _isSending = false);
    }
  }

  void _startReply(CommentModel comment) {
    setState(() {
      _replyingTo = comment.userName;
      _replyingToComment = comment;
    });
    _commentFocusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyingTo = null;
      _replyingToComment = null;
    });
  }

  Future<void> _toggleCommentLike(CommentModel comment) async {
    // Implement comment like functionality
  }

  void _reportComment(CommentModel comment) {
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
              'Report Comment',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
            
            const SizedBox(height: 20),
            
            ListTile(
              leading: Icon(Icons.flag_outlined, color: KeralaColors.kathakaliRed),
              title: const Text('Inappropriate Content'),
              onTap: () {
                Navigator.pop(context);
                _showSuccessSnackBar('Comment reported successfully');
              },
            ),
            
            ListTile(
              leading: Icon(Icons.block_outlined, color: Colors.grey[600]),
              title: const Text('Block User'),
              onTap: () {
                Navigator.pop(context);
                _showSuccessSnackBar('User blocked successfully');
              },
            ),
            
            const SizedBox(height: 10),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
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
