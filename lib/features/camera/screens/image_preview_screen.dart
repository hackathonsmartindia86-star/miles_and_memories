import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../../core/theme/kerala_colors.dart';
import '../../../shared/services/image_analysis_service.dart';
import '../../../shared/services/storage_service.dart';
import '../../../shared/services/firestore_service.dart';
import '../../../features/authentication/services/auth_service.dart';
import '../widgets/ai_analysis_card.dart';
import '../widgets/location_picker.dart';

class ImagePreviewScreen extends StatefulWidget {
  final String imagePath;
  final bool isFromCamera;

  const ImagePreviewScreen({
    Key? key,
    required this.imagePath,
    required this.isFromCamera,
  }) : super(key: key);

  @override
  State<ImagePreviewScreen> createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends State<ImagePreviewScreen>
    with TickerProviderStateMixin {
  
  final TextEditingController _captionController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  late AnimationController _uploadAnimationController;
  late Animation<double> _uploadProgressAnimation;
  
  Map<String, dynamic>? _aiAnalysis;
  String? _selectedLocation;
  bool _isAnalyzing = false;
  bool _isUploading = false;
  bool _showAiCard = false;

  @override
  void initState() {
    super.initState();
    
    _uploadAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _uploadProgressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _uploadAnimationController, curve: Curves.easeInOut),
    );
    
    // Start AI analysis immediately
    _analyzeImage();
  }

  @override
  void dispose() {
    _captionController.dispose();
    _scrollController.dispose();
    _uploadAnimationController.dispose();
    super.dispose();
  }

  Future<void> _analyzeImage() async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      final imageAnalysisService = Provider.of<ImageAnalysisService>(context, listen: false);
      final analysis = await imageAnalysisService.analyzeImage(File(widget.imagePath));
      
      if (mounted) {
        setState(() {
          _aiAnalysis = analysis;
          _isAnalyzing = false;
          _showAiCard = true;
        });
        
        // Auto-fill caption from AI analysis
        if (analysis['caption'] != null) {
          _captionController.text = analysis['caption'];
        }
      }
    } catch (e) {
      debugPrint('Error analyzing image: $e');
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
        _showErrorSnackBar('Failed to analyze image');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Image
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 3.0,
              child: Image.file(
                File(widget.imagePath),
                fit: BoxFit.contain,
              ),
            ),
          ),
          
          // Gradient overlays
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.transparent,
                  Colors.transparent,
                  Colors.black.withOpacity(0.8),
                ],
                stops: const [0.0, 0.3, 0.6, 1.0],
              ),
            ),
          ),
          
          // Top Controls
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(22.5),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  
                  if (_isAnalyzing)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: KeralaColors.primaryGreen.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'AI Analyzing...',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          
          // Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.4,
            minChildSize: 0.2,
            maxChildSize: 0.8,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    // Handle
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    
                    Expanded(
                      child: SingleChildScrollView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // AI Analysis Card
                            if (_showAiCard && _aiAnalysis != null)
                              AIAnalysisCard(analysis: _aiAnalysis!),
                            
                            const SizedBox(height: 20),
                            
                            // Caption Input
                            _buildCaptionInput(),
                            
                            const SizedBox(height: 20),
                            
                            // Location Picker
                            LocationPicker(
                              onLocationSelected: (location) {
                                setState(() {
                                  _selectedLocation = location;
                                });
                              },
                            ),
                            
                            const SizedBox(height: 30),
                            
                            // Upload Button
                            _buildUploadButton(),
                            
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          // Upload Progress Overlay
          if (_isUploading)
            Container(
              color: Colors.black.withOpacity(0.8),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _uploadProgressAnimation,
                        builder: (context, child) {
                          return CircularProgressIndicator(
                            value: _uploadProgressAnimation.value,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              KeralaColors.primaryGreen,
                            ),
                            strokeWidth: 6,
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Sharing your Kerala moment...',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: KeralaColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This may take a few seconds',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCaptionInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.edit_outlined,
              size: 20,
              color: KeralaColors.primaryGreen,
            ),
            const SizedBox(width: 8),
            Text(
              'Caption',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _captionController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Share your Kerala experience...',
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: KeralaColors.primaryGreen,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isUploading ? null : _uploadPost,
        style: ElevatedButton.styleFrom(
          backgroundColor: KeralaColors.primaryGreen,
          disabledBackgroundColor: Colors.grey[300],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 8,
          shadowColor: KeralaColors.primaryGreen.withOpacity(0.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.share_outlined,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Text(
              'Share to Kerala Explorer',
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

  Future<void> _uploadPost() async {
    if (_captionController.text.trim().isEmpty) {
      _showErrorSnackBar('Please add a caption');
      return;
    }

    setState(() {
      _isUploading = true;
    });
    
    _uploadAnimationController.forward();

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final storageService = Provider.of<StorageService>(context, listen: false);
      final firestoreService = Provider.of<FirestoreService>(context, listen: false);
      
      final currentUser = authService.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Upload image to Firebase Storage
      final imageUrl = await storageService.uploadImage(
        File(widget.imagePath),
        'posts/${currentUser.uid}/${DateTime.now().millisecondsSinceEpoch}',
      );

      // Extract hashtags from AI analysis or caption
      final hashtags = _extractHashtags();

      // Create post data
      final postData = {
        'userId': currentUser.uid,
        'userName': currentUser.displayName ?? 'Anonymous',
        'userProfileImage': currentUser.photoURL ?? '',
        'imageUrl': imageUrl,
        'caption': _captionController.text.trim(),
        'hashtags': hashtags,
        'location': _selectedLocation,
        'createdAt': DateTime.now(),
        'likesCount': 0,
        'commentsCount': 0,
        'aiAnalysis': _aiAnalysis,
      };

      // Save to Firestore
      await firestoreService.createPost(postData);

      // Success - navigate back to home
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        _showSuccessSnackBar('Your Kerala moment has been shared!');
      }
      
    } catch (e) {
      debugPrint('Error uploading post: $e');
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
        _uploadAnimationController.reset();
        _showErrorSnackBar('Failed to share post. Please try again.');
      }
    }
  }

  List<String> _extractHashtags() {
    final hashtags = <String>[];
    
    // Add hashtags from AI analysis
    if (_aiAnalysis != null && _aiAnalysis!['hashtags'] != null) {
      hashtags.addAll(List<String>.from(_aiAnalysis!['hashtags']));
    }
    
    // Extract hashtags from caption
    final words = _captionController.text.split(' ');
    for (final word in words) {
      if (word.startsWith('#') && word.length > 1) {
        hashtags.add(word);
      }
    }
    
    // Always add Kerala-related hashtags
    if (!hashtags.any((tag) => tag.toLowerCase().contains('kerala'))) {
      hashtags.add('#Kerala');
    }
    
    return hashtags.take(10).toList(); // Limit to 10 hashtags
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
