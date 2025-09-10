import 'package:flutter/material.dart';
import '../core/theme/kerala_colors.dart';
import '../features/home/screens/home_screen.dart';
import '../features/camera/screens/camera_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/search/screens/search_screen.dart';
import '../features/explore/screens/explore_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with TickerProviderStateMixin {
  
  int _currentIndex = 0;
  late PageController _pageController;
  late List<AnimationController> _animationControllers;
  late List<Animation<double>> _animations;

  final List<Widget> _screens = [
    const HomeScreen(),
    const SearchScreen(),
    const SizedBox.shrink(), // Camera placeholder
    const ExploreScreen(),
    const ProfileScreen(),
  ];

  final List<IconData> _icons = [
    Icons.home_outlined,
    Icons.search_outlined,
    Icons.camera_alt_outlined,
    Icons.explore_outlined,
    Icons.person_outline,
  ];

  final List<IconData> _selectedIcons = [
    Icons.home,
    Icons.search,
    Icons.camera_alt,
    Icons.explore,
    Icons.person,
  ];

  final List<String> _labels = [
    'Home',
    'Search',
    'Camera',
    'Explore',
    'Profile',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    
    // Initialize animation controllers for each tab
    _animationControllers = List.generate(
      5,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      ),
    );
    
    _animations = _animationControllers.map((controller) {
      return Tween<double>(begin: 1.0, end: 1.2).animate(
        CurvedAnimation(parent: controller, curve: Curves.elasticOut),
      );
    }).toList();
    
    // Animate the first tab
    _animationControllers[0].forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final controller in _animationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: _screens,
      ),
      
      bottomNavigationBar: Container(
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
        child: SafeArea(
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(5, (index) {
                return _buildNavItem(index);
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final isSelected = _currentIndex == index;
    final isCamera = index == 2;
    
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      child: AnimatedBuilder(
        animation: _animations[index],
        builder: (context, child) {
          return Transform.scale(
            scale: _animations[index].value,
            child: Container(
              width: isCamera ? 60 : 50,
              height: isCamera ? 60 : 50,
              decoration: BoxDecoration(
                color: isCamera 
                  ? KeralaColors.primaryGreen 
                  : isSelected 
                    ? KeralaColors.primaryGreen.withOpacity(0.1) 
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(isCamera ? 30 : 25),
                boxShadow: isCamera ? [
                  BoxShadow(
                    color: KeralaColors.primaryGreen.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ] : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isSelected ? _selectedIcons[index] : _icons[index],
                    color: isCamera 
                      ? Colors.white 
                      : isSelected 
                        ? KeralaColors.primaryGreen 
                        : Colors.grey[600],
                    size: isCamera ? 28 : 24,
                  ),
                  
                  if (!isCamera) ...[
                    const SizedBox(height: 2),
                    Text(
                      _labels[index],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected 
                          ? KeralaColors.primaryGreen 
                          : Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _onTabTapped(int index) {
    if (index == 2) {
      // Open camera screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const CameraScreen(),
        ),
      );
      return;
    }
    
    // Reset all animations
    for (int i = 0; i < _animationControllers.length; i++) {
      if (i == index) {
        _animationControllers[i].forward();
      } else {
        _animationControllers[i].reverse();
      }
    }
    
    setState(() {
      _currentIndex = index;
    });
    
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    if (index == 2) return; // Skip camera page
    
    setState(() {
      _currentIndex = index;
    });
    
    // Update animations
    for (int i = 0; i < _animationControllers.length; i++) {
      if (i == index) {
        _animationControllers[i].forward();
      } else {
        _animationControllers[i].reverse();
      }
    }
  }
}
