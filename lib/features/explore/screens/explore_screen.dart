import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/kerala_wave_painter.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../../shared/services/firestore_service.dart';
import '../models/location_model.dart';
import '../widgets/featured_location_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/trending_hashtag_card.dart';
import 'location_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  
  late AnimationController _animationController;
  late AnimationController _categoryAnimationController;
  late TabController _tabController;
  
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _categorySlideAnimation;
  
  final ScrollController _scrollController = ScrollController();
  final PageController _featuredPageController = PageController();
  
  List<LocationModel> _featuredLocations = [];
  List<LocationModel> _allLocations = [];
  List<LocationModel> _filteredLocations = [];
  List<String> _categories = [];
  String _selectedCategory = 'All';
  int _currentFeaturedIndex = 0;
  bool _isLoading = true;

  final List<String> _keralaCategories = [
    'All',
    'Backwaters',
    'Hill Stations',
    'Beaches',
    'Wildlife',
    'Cultural',
    'Adventure',
    'Heritage',
    'Wellness',
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _setupAnimations();
    _loadExploreData();
    _startFeaturedAutoPlay();
  }

  void _initializeControllers() {
    _tabController = TabController(length: 4, vsync: this);
    _categories = _keralaCategories;
    _scrollController.addListener(_onScroll);
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _categoryAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
    
    _categorySlideAnimation = Tween<double>(begin: -100.0, end: 0.0).animate(
      CurvedAnimation(parent: _categoryAnimationController, curve: Curves.easeOut),
    );
  }

  Future<void> _loadExploreData() async {
    try {
      // Mock data - In real app, load from Firebase/API
      await Future.delayed(const Duration(seconds: 1));
      
      setState(() {
        _featuredLocations = _createMockFeaturedLocations();
        _allLocations = _createMockAllLocations();
        _filteredLocations = _allLocations;
        _isLoading = false;
      });
      
      _animationController.forward();
      _categoryAnimationController.forward();
      
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to load explore data');
    }
  }

  void _startFeaturedAutoPlay() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && _featuredLocations.isNotEmpty) {
        final nextIndex = (_currentFeaturedIndex + 1) % _featuredLocations.length;
        _featuredPageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        _startFeaturedAutoPlay(); // Continue auto-play
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _categoryAnimationController.dispose();
    _tabController.dispose();
    _scrollController.dispose();
    _featuredPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Kerala-themed App Bar
          _buildKeralaAppBar(),
          
          // Featured Destinations Carousel
          if (!_isLoading) SliverToBoxAdapter(child: _buildFeaturedSection()),
          
          // Categories
          if (!_isLoading) SliverToBoxAdapter(child: _buildCategoriesSection()),
          
          // Trending Hashtags
          if (!_isLoading) SliverToBoxAdapter(child: _buildTrendingHashtags()),
          
          // Explore Grid
          _buildExploreGrid(),
        ],
      ),
    );
  }

  Widget _buildKeralaAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: KeralaColors.primaryGreen,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: KeralaColors.keralaGradient,
          ),
          child: Stack(
            children: [
              AnimatedKeralaWaves(
                height: 120,
                color: Colors.white.withOpacity(0.1),
                waveType: WaveType.backwater,
                duration: const Duration(seconds: 5),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.explore,
                            color: Colors.white,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Explore Kerala',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Discover God\'s Own Country',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                              ],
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
      actions: [
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/search'),
          icon: const Icon(Icons.search, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildFeaturedSection() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          height: 280,
          margin: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Icon(
                      Icons.star,
                      color: KeralaColors.templeGold,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Featured Destinations',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: KeralaColors.teakBrown,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              Expanded(
                child: PageView.builder(
                  controller: _featuredPageController,
                  onPageChanged: (index) {
                    setState(() => _currentFeaturedIndex = index);
                  },
                  itemCount: _featuredLocations.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: FeaturedLocationCard(
                        location: _featuredLocations[index],
                        onTap: () => _navigateToLocationDetail(_featuredLocations[index]),
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Page indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _featuredLocations.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: index == _currentFeaturedIndex ? 24 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: index == _currentFeaturedIndex
                          ? KeralaColors.primaryGreen
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: AnimatedBuilder(
        animation: _categorySlideAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(_categorySlideAnimation.value, 0),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = category == _selectedCategory;
                  
                  return Container(
                    margin: const EdgeInsets.only(right: 12),
                    child: CategoryChip(
                      label: category,
                      isSelected: isSelected,
                      onTap: () => _filterByCategory(category),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrendingHashtags() {
    final trendingTags = [
      {'tag': '#Munnar', 'posts': '2.3K', 'color': KeralaColors.primaryGreen},
      {'tag': '#Alleppey', 'posts': '1.8K', 'color': KeralaColors.backwaterBlue},
      {'tag': '#Wayanad', 'posts': '1.5K', 'color': KeralaColors.coconutGreen},
      {'tag': '#Varkala', 'posts': '1.2K', 'color': KeralaColors.spiceOrange},
    ];

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.trending_up,
                    color: KeralaColors.kathakaliRed,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Trending Now',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: KeralaColors.teakBrown,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: trendingTags.length,
                itemBuilder: (context, index) {
                  final tag = trendingTags[index];
                  return Container(
                    margin: const EdgeInsets.only(right: 12),
                    child: TrendingHashtagCard(
                      hashtag: tag['tag'] as String,
                      postCount: tag['posts'] as String,
                      color: tag['color'] as Color,
                      onTap: () => _searchHashtag(tag['tag'] as String),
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

  Widget _buildExploreGrid() {
    if (_isLoading) {
      return SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverMasonryGrid.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childCount: 6,
          itemBuilder: (context, index) => const ShimmerLoading(
            width: double.infinity,
            height: 200,
            borderRadius: 12,
          ),
        ),
      );
    }
    
    if (_filteredLocations.isEmpty) {
      return SliverToBoxAdapter(
        child: Container(
          height: 300,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_off,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 20),
              Text(
                'No locations found',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try selecting a different category',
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
      padding: const EdgeInsets.all(16),
      sliver: SliverMasonryGrid.count(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childCount: _filteredLocations.length,
        itemBuilder: (context, index) {
          final location = _filteredLocations[index];
          return _buildLocationCard(location, index);
        },
      ),
    );
  }

  Widget _buildLocationCard(LocationModel location, int index) {
    return GestureDetector(
      onTap: () => _navigateToLocationDetail(location),
      child: Hero(
        tag: 'location_${location.id}',
        child: Container(
          height: index % 3 == 0 ? 220 : 180, // Varying heights for masonry effect
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: location.imageUrl,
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
                
                // Gradient overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                      stops: const [0.5, 1.0],
                    ),
                  ),
                ),
                
                // Content
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        location.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location.district,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Category badge
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(location.category),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      location.category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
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

  void _onScroll() {
    // Handle scroll events if needed
  }

  void _filterByCategory(String category) {
    setState(() {
      _selectedCategory = category;
      if (category == 'All') {
        _filteredLocations = _allLocations;
      } else {
        _filteredLocations = _allLocations
            .where((location) => location.category == category)
            .toList();
      }
    });
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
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
      case 'wellness':
        return KeralaColors.spiceOrange;
      default:
        return KeralaColors.primaryGreen;
    }
  }

  void _navigateToLocationDetail(LocationModel location) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => LocationDetailScreen(
          location: location,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          );
        },
      ),
    );
  }

  void _searchHashtag(String hashtag) {
    Navigator.pushNamed(
      context,
      '/search',
      arguments: hashtag,
    );
  }

  // Mock data methods
  List<LocationModel> _createMockFeaturedLocations() {
    return [
      LocationModel(
        id: '1',
        name: 'Munnar Tea Gardens',
        district: 'Idukki',
        category: 'Hill Stations',
        description: 'Rolling hills covered in emerald tea plantations',
        imageUrl: 'https://example.com/munnar.jpg',
        latitude: 10.0889,
        longitude: 77.0595,
        rating: 4.8,
        reviewCount: 2847,
      ),
      LocationModel(
        id: '2', 
        name: 'Alleppey Backwaters',
        district: 'Alappuzha',
        category: 'Backwaters',
        description: 'Serene waterways and traditional houseboats',
        imageUrl: 'https://example.com/alleppey.jpg',
        latitude: 9.4981,
        longitude: 76.3388,
        rating: 4.7,
        reviewCount: 1923,
      ),
      LocationModel(
        id: '3',
        name: 'Varkala Beach',
        district: 'Thiruvananthapuram',
        category: 'Beaches',
        description: 'Dramatic cliffs overlooking pristine beaches',
        imageUrl: 'https://example.com/varkala.jpg',
        latitude: 8.7379,
        longitude: 76.7160,
        rating: 4.6,
        reviewCount: 1567,
      ),
    ];
  }

  List<LocationModel> _createMockAllLocations() {
    return [
      ..._featuredLocations,
      LocationModel(
        id: '4',
        name: 'Wayanad Wildlife Sanctuary',
        district: 'Wayanad',
        category: 'Wildlife',
        description: 'Rich biodiversity in the Western Ghats',
        imageUrl: 'https://example.com/wayanad.jpg',
        latitude: 11.6854,
        longitude: 76.1320,
        rating: 4.5,
        reviewCount: 892,
      ),
      LocationModel(
        id: '5',
        name: 'Fort Kochi',
        district: 'Ernakulam',
        category: 'Heritage',
        description: 'Historic colonial architecture and Chinese fishing nets',
        imageUrl: 'https://example.com/fort-kochi.jpg',
        latitude: 9.9647,
        longitude: 76.2428,
        rating: 4.4,
        reviewCount: 1234,
      ),
      // Add more locations as needed
    ];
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
