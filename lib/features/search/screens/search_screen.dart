import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../../../shared/services/firestore_service.dart';
import '../../../features/home/models/post_model.dart';
import '../../../features/profile/models/user_model.dart';
import '../widgets/search_suggestion_chip.dart';
import '../widgets/search_result_card.dart';
import '../widgets/trending_searches.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  Timer? _debounceTimer;
  String _currentQuery = '';
  bool _isSearching = false;
  bool _showSuggestions = true;
  
  List<PostModel> _searchResults = [];
  List<UserModel> _userResults = [];
  List<String> _recentSearches = [];
  
  int _selectedTabIndex = 0;
  late TabController _tabController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _setupAnimations();
    _loadRecentSearches();
  }

  void _initializeControllers() {
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(_onFocusChanged);
  }

  void _setupAnimations() {
    _animationController = AnimationController(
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
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _animationController.dispose();
    _tabController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Scaffold(
      body: Column(
        children: [
          // Kerala-themed search header
          _buildSearchHeader(),
          
          // Search suggestions or results
          Expanded(
            child: _showSuggestions ? _buildSuggestions() : _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            KeralaColors.primaryGreen,
            KeralaColors.coconutGreen,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Column(
            children: [
              // Search bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  decoration: InputDecoration(
                    hintText: 'Search Kerala destinations, posts, people...',
                    hintStyle: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 16,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: KeralaColors.primaryGreen,
                      size: 24,
                    ),
                    suffixIcon: _currentQuery.isNotEmpty
                        ? IconButton(
                            onPressed: _clearSearch,
                            icon: Icon(
                              Icons.clear,
                              color: Colors.grey[600],
                            ),
                          )
                        : Icon(
                            Icons.mic_outlined,
                            color: Colors.grey[500],
                          ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                  onSubmitted: _performSearch,
                ),
              ),
              
              // Quick filters (when searching)
              if (!_showSuggestions) ...[
                const SizedBox(height: 16),
                _buildQuickFilters(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickFilters() {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip('All', 0),
          _buildFilterChip('Posts', 1),
          _buildFilterChip('People', 2),
          _buildFilterChip('Places', 3),
          _buildFilterChip('Recent', 4),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _selectedTabIndex == index;
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : KeralaColors.primaryGreen,
            fontWeight: FontWeight.w600,
          ),
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedTabIndex = index);
          _filterResults();
        },
        backgroundColor: Colors.white.withOpacity(0.2),
        selectedColor: Colors.white.withOpacity(0.3),
        side: BorderSide(
          color: Colors.white.withOpacity(0.5),
        ),
      ),
    );
  }

  Widget _buildSuggestions() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Trending in Kerala
              _buildTrendingSection(),
              
              const SizedBox(height: 30),
              
              // Kerala Destinations
              _buildDestinationsSection(),
              
              const SizedBox(height: 30),
              
              // Recent Searches
              if (_recentSearches.isNotEmpty) _buildRecentSearches(),
              
              const SizedBox(height: 30),
              
              // Quick Actions
              _buildQuickActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.trending_up,
              color: KeralaColors.kathakaliRed,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Trending in Kerala',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            '#Munnar',
            '#Alleppey',
            '#KeralaFood',
            '#Kathakali',
            '#Backwaters',
            '#Wayanad',
          ].map((tag) => SearchSuggestionChip(
            label: tag,
            onPressed: () => _performSearch(tag),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildDestinationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              color: KeralaColors.primaryGreen,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Popular Kerala Destinations',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: AppConstants.keralaTouristSpots.length,
            itemBuilder: (context, index) {
              final destination = AppConstants.keralaTouristSpots[index];
              return Container(
                width: 160,
                margin: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () => _performSearch(destination),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: KeralaColors.keralaGradient,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.7),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                destination,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Kerala, India',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecentSearches() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.history,
                  color: Colors.grey[600],
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Recent Searches',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: KeralaColors.teakBrown,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: _clearRecentSearches,
              child: Text(
                'Clear All',
                style: TextStyle(
                  color: KeralaColors.primaryGreen,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        Column(
          children: _recentSearches.take(5).map((search) {
            return ListTile(
              leading: Icon(
                Icons.search,
                color: Colors.grey[500],
                size: 20,
              ),
              title: Text(search),
              trailing: IconButton(
                onPressed: () => _removeRecentSearch(search),
                icon: Icon(
                  Icons.close,
                  color: Colors.grey[400],
                  size: 18,
                ),
              ),
              onTap: () => _performSearch(search),
              contentPadding: EdgeInsets.zero,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: KeralaColors.teakBrown,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.camera_alt_outlined,
                title: 'Scan QR',
                subtitle: 'Find profiles',
                color: KeralaColors.primaryGreen,
                onPressed: _scanQR,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                icon: Icons.explore_outlined,
                title: 'Explore',
                subtitle: 'Discover Kerala',
                color: KeralaColors.backwaterBlue,
                onPressed: _exploreKerala,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return Column(
      children: [
        // Results count
        if (!_isSearching) _buildResultsHeader(),
        
        // Results or loading
        Expanded(
          child: _isSearching 
              ? _buildLoadingResults()
              : _buildResultsList(),
        ),
      ],
    );
  }

  Widget _buildResultsHeader() {
    final totalResults = _searchResults.length + _userResults.length;
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      child: Row(
        children: [
          Text(
            '$totalResults results for "$_currentQuery"',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _showSearchFilters,
            icon: Icon(
              Icons.tune,
              color: KeralaColors.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingResults() {
    return ListView.builder(
      itemCount: 6,
      itemBuilder: (context, index) => Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: 8,
        ),
        child: const ShimmerLoading(width: double.infinity, height: 120),
      ),
    );
  }

  Widget _buildResultsList() {
    if (_searchResults.isEmpty && _userResults.isEmpty) {
      return _buildEmptyResults();
    }
    
    return ListView.builder(
      itemCount: _searchResults.length + _userResults.length,
      itemBuilder: (context, index) {
        if (index < _searchResults.length) {
          return SearchResultCard(
            post: _searchResults[index],
            query: _currentQuery,
          );
        } else {
          final userIndex = index - _searchResults.length;
          return SearchResultCard(
            user: _userResults[userIndex],
            query: _currentQuery,
          );
        }
      },
    );
  }

  Widget _buildEmptyResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 20),
          Text(
            'No Results Found',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching for something else',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  // Event handlers
  void _onSearchChanged() {
    final query = _searchController.text;
    
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (query.isEmpty) {
        setState(() {
          _showSuggestions = true;
          _currentQuery = '';
        });
      } else if (query != _currentQuery) {
        _performSearch(query);
      }
    });
  }

  void _onFocusChanged() {
    if (_searchFocusNode.hasFocus && _searchController.text.isEmpty) {
      setState(() => _showSuggestions = true);
    }
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) return;
    
    setState(() {
      _currentQuery = query;
      _isSearching = true;
      _showSuggestions = false;
    });
    
    _addToRecentSearches(query);
    
    try {
      final firestoreService = Provider.of<FirestoreService>(context, listen: false);
      final results = await firestoreService.searchPosts(query);
      
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _showSuggestions = true;
      _currentQuery = '';
      _searchResults.clear();
      _userResults.clear();
    });
  }

  void _filterResults() {
    // Implement filtering based on selected tab
  }

  void _addToRecentSearches(String query) {
    if (!_recentSearches.contains(query)) {
      _recentSearches.insert(0, query);
      if (_recentSearches.length > 10) {
        _recentSearches.removeLast();
      }
      _saveRecentSearches();
    }
  }

  void _removeRecentSearch(String search) {
    setState(() {
      _recentSearches.remove(search);
    });
    _saveRecentSearches();
  }

  void _clearRecentSearches() {
    setState(() {
      _recentSearches.clear();
    });
    _saveRecentSearches();
  }

  void _loadRecentSearches() {
    // Load from SharedPreferences
  }

  void _saveRecentSearches() {
    // Save to SharedPreferences
  }

  void _showSearchFilters() {
    // Show filter bottom sheet
  }

  void _scanQR() {
    // Implement QR scanning
  }

  void _exploreKerala() {
    // Navigate to explore screen
  }
}
