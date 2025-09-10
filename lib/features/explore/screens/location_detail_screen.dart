import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../models/location_model.dart';
import '../widgets/location_info_card.dart';
import '../widgets/location_gallery.dart';
import '../widgets/nearby_attractions_card.dart';

class LocationDetailScreen extends StatefulWidget {
  final LocationModel location;
  
  const LocationDetailScreen({
    Key? key,
    required this.location,
  }) : super(key: key);

  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen>
    with TickerProviderStateMixin {
  
  late AnimationController _animationController;
  late AnimationController _fabAnimationController;
  late TabController _tabController;
  
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fabScaleAnimation;
  
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;
  bool _isBookmarked = false;
  
  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _setupScrollListener();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _tabController = TabController(length: 4, vsync: this);
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
    
    _fabScaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.easeInOut),
    );
    
    _animationController.forward();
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
    _animationController.dispose();
    _fabAnimationController.dispose();
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Hero App Bar with location image
          _buildLocationAppBar(),
          
          // Location Info
          SliverToBoxAdapter(
            child: _buildLocationInfo(),
          ),
          
          // Tab Bar
          SliverToBoxAdapter(
            child: _buildTabBar(),
          ),
          
          // Tab Content
          SliverToBoxAdapter(
            child: _buildTabContent(),
          ),
        ],
      ),
      
      // Action Buttons
      floatingActionButton: _buildFloatingActions(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      
      // Bottom App Bar
      bottomNavigationBar: _buildBottomAppBar(),
    );
  }

  Widget _buildLocationAppBar() {
    return SliverAppBar(
      expandedHeight: 350,
      pinned: true,
      backgroundColor: KeralaColors.primaryGreen,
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
            onPressed: _toggleBookmark,
            icon: Icon(
              _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: _isBookmarked ? KeralaColors.templeGold : Colors.white,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            borderRadius: BorderRadius.circular(25),
          ),
          child: IconButton(
            onPressed: _shareLocation,
            icon: const Icon(Icons.share, color: Colors.white),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        title: AnimatedOpacity(
          opacity: _showAppBarTitle ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Text(
            widget.location.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(
                  color: Colors.black54,
                  blurRadius: 4,
                  offset: Offset(1, 1),
                ),
              ],
            ),
          ),
        ),
        background: Hero(
          tag: 'location_${widget.location.id}',
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: widget.location.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => const ShimmerLoading(
                  width: double.infinity,
                  height: double.infinity,
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.error, color: Colors.grey, size: 50),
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
                      Colors.black.withOpacity(0.7),
                    ],
                    stops: const [0.0, 0.6, 1.0],
                  ),
                ),
              ),
              
              // Location info overlay
              if (!_showAppBarTitle)
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.location.name,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              const Shadow(
                                color: Colors.black54,
                                blurRadius: 8,
                                offset: Offset(2, 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.white.withOpacity(0.9),
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.location.district}, Kerala',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getCategoryColor().withOpacity(0.9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                widget.location.category,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationInfo() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Rating and reviews
              Row(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: KeralaColors.templeGold,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.location.rating.toString(),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: KeralaColors.teakBrown,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${widget.location.reviewCount} reviews)',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  
                  const Spacer(),
                  
                  // Quick actions
                  Row(
                    children: [
                      _buildQuickAction(
                        icon: Icons.directions,
                        label: 'Directions',
                        onTap: _openDirections,
                      ),
                      const SizedBox(width: 16),
                      _buildQuickAction(
                        icon: Icons.camera_alt,
                        label: 'Photos',
                        onTap: _viewPhotos,
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Description
              Text(
                'About This Place',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: KeralaColors.teakBrown,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                widget.location.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.5,
                  color: Colors.grey[700],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Location details cards
              LocationInfoCard(location: widget.location),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: KeralaColors.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: KeralaColors.primaryGreen.withOpacity(0.3),
              ),
            ),
            child: Icon(
              icon,
              color: KeralaColors.primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: KeralaColors.primaryGreen,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        indicatorColor: KeralaColors.primaryGreen,
        labelColor: KeralaColors.primaryGreen,
        unselectedLabelColor: Colors.grey[600],
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        tabs: const [
          Tab(text: 'Gallery'),
          Tab(text: 'Reviews'),
          Tab(text: 'Nearby'),
          Tab(text: 'Tips'),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return SizedBox(
      height: 400,
      child: TabBarView(
        controller: _tabController,
        children: [
          // Gallery
          LocationGallery(locationId: widget.location.id),
          
          // Reviews
          _buildReviewsTab(),
          
          // Nearby
          _buildNearbyTab(),
          
          // Tips
          _buildTipsTab(),
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: KeralaColors.primaryGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kerala Traveler ${index + 1}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: List.generate(5, (starIndex) {
                            return Icon(
                              starIndex < 4 ? Icons.star : Icons.star_border,
                              size: 14,
                              color: KeralaColors.templeGold,
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '2 days ago',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Amazing place with breathtaking views! Perfect for photography and peaceful moments. The Kerala beauty at its finest.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNearbyTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        NearbyAttractionsCard(
          attractions: [
            'Tea Museum - 2.5 km',
            'Echo Point - 15 km', 
            'Top Station - 32 km',
            'Eravikulam National Park - 13 km',
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Hotels & Restaurants Nearby',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: KeralaColors.teakBrown,
          ),
        ),
        const SizedBox(height: 12),
        // Add nearby hotels and restaurants
      ],
    );
  }

  Widget _buildTipsTab() {
    final tips = [
      '🌅 Visit early morning for best views and fewer crowds',
      '🧥 Carry warm clothes as it can get cold in the evenings',
      '📸 Don\'t forget your camera - perfect photo opportunities everywhere',
      '☔ Check weather conditions before visiting during monsoon',
      '🚗 Parking can be limited, arrive early',
      '💧 Stay hydrated and carry water bottles',
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tips.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: KeralaColors.primaryGreen.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: KeralaColors.primaryGreen.withOpacity(0.2),
            ),
          ),
          child: Text(
            tips[index],
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.4,
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: _fabScaleAnimation,
          child: FloatingActionButton(
            onPressed: _openDirections,
            backgroundColor: KeralaColors.primaryGreen,
            heroTag: 'directions',
            child: const Icon(Icons.directions, color: Colors.white),
          ),
        ),
        const SizedBox(height: 12),
        ScaleTransition(
          scale: _fabScaleAnimation,
          child: FloatingActionButton(
            onPressed: _checkIn,
            backgroundColor: KeralaColors.kathakaliRed,
            heroTag: 'checkin',
            child: const Icon(Icons.camera_alt, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomAppBar() {
    return BottomAppBar(
      color: Colors.white,
      elevation: 20,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            TextButton.icon(
              onPressed: _addToWishlist,
              icon: Icon(
                Icons.favorite_border,
                color: KeralaColors.kathakaliRed,
              ),
              label: Text(
                'Wishlist',
                style: TextStyle(color: KeralaColors.kathakaliRed),
              ),
            ),
            const SizedBox(width: 16),
            TextButton.icon(
              onPressed: _writeReview,
              icon: Icon(
                Icons.rate_review,
                color: KeralaColors.primaryGreen,
              ),
              label: Text(
                'Review',
                style: TextStyle(color: KeralaColors.primaryGreen),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor() {
    switch (widget.location.category.toLowerCase()) {
      case 'backwaters':
        return KeralaColors.backwaterBlue;
      case 'hill stations':
        return KeralaColors.primaryGreen;
      case 'beaches':
        return KeralaColors.monsoonBlue;
      case 'wildlife':
        return KeralaColors.coconutGreen;
      case 'cultural':
        return KeralaColors.kathakaliRed;
      case 'heritage':
        return KeralaColors.teakBrown;
      default:
        return KeralaColors.primaryGreen;
    }
  }

  void _toggleBookmark() {
    setState(() => _isBookmarked = !_isBookmarked);
    
    _fabAnimationController.forward().then((_) {
      _fabAnimationController.reverse();
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isBookmarked 
              ? 'Added to bookmarks' 
              : 'Removed from bookmarks',
        ),
        backgroundColor: KeralaColors.primaryGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _shareLocation() {
    // Implement share functionality
  }

  void _openDirections() {
    // Implement directions to location
  }

  void _viewPhotos() {
    // Switch to gallery tab
    _tabController.animateTo(0);
  }

  void _checkIn() {
    // Open camera for check-in
  }

  void _addToWishlist() {
    // Add to user wishlist
  }

  void _writeReview() {
    // Open review writing screen
  }
}
