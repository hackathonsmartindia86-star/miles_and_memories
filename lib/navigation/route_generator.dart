import 'package:flutter/material.dart';

// Authentication Screens
import '../features/authentication/screens/splash_screen.dart';
import '../features/authentication/screens/welcome_screen.dart';
import '../features/authentication/screens/login_screen.dart';
import '../features/authentication/screens/register_screen.dart';

// Main Navigation
import '../navigation/main_navigation.dart';

// Camera Screens
import '../features/camera/screens/camera_screen.dart';
import '../features/camera/screens/image_preview_screen.dart';

// Profile Screens
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/user_profile_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';

// Post & Comments Screens
import '../features/posts/screens/post_detail_screen.dart';
import '../features/posts/screens/comments_screen.dart';

// Settings Screens
import '../features/settings/screens/settings_screen.dart';
import '../features/settings/screens/notifications_settings_screen.dart';
import '../features/settings/screens/privacy_settings_screen.dart';

// Search & Explore Screens
import '../features/search/screens/search_screen.dart';
import '../features/explore/screens/explore_screen.dart';
import '../features/explore/screens/location_detail_screen.dart';

// Home Screen
import '../features/home/screens/home_screen.dart';

// Kerala Colors for error screen theming
import '../core/theme/kerala_colors.dart';

class RouteGenerator {
  static Route<dynamic>? generateRoute(RouteSettings settings) {
    // Extract arguments
    final args = settings.arguments;

    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );

      case '/welcome':
        return _createCustomRoute(
          const WelcomeScreen(),
          settings,
          TransitionType.fade,
        );

      case '/login':
        return _createCustomRoute(
          const LoginScreen(),
          settings,
          TransitionType.slideFromRight,
        );

      case '/register':
        return _createCustomRoute(
          const RegisterScreen(),
          settings,
          TransitionType.slideFromRight,
        );

      case '/main':
        return _createCustomRoute(
          const MainNavigation(),
          settings,
          TransitionType.fade,
        );

      case '/home':
        return _createCustomRoute(
          const HomeScreen(),
          settings,
          TransitionType.fade,
        );

      case '/search':
        return _createCustomRoute(
          const SearchScreen(),
          settings,
          TransitionType.slideFromRight,
        );

      case '/explore':
        return _createCustomRoute(
          const ExploreScreen(),
          settings,
          TransitionType.slideFromRight,
        );

      case '/camera':
        return _createCustomRoute(
          const CameraScreen(),
          settings,
          TransitionType.slideFromBottom,
        );

      case '/image-preview':
        if (args is Map<String, dynamic>) {
          return _createCustomRoute(
            ImagePreviewScreen(
              imagePath: args['imagePath'] as String,
              isFromCamera: args['isFromCamera'] as bool,
            ),
            settings,
            TransitionType.slideFromBottom,
          );
        }
        return _errorRoute(settings);

      case '/profile':
        return _createCustomRoute(
          const ProfileScreen(),
          settings,
          TransitionType.slideFromRight,
        );

      case '/user-profile':
        if (args is String) {
          return _createCustomRoute(
            UserProfileScreen(userId: args),
            settings,
            TransitionType.slideFromRight,
          );
        }
        return _errorRoute(settings);

      case '/edit-profile':
        return _createCustomRoute(
          const EditProfileScreen(),
          settings,
          TransitionType.slideFromBottom,
        );

      case '/post-detail':
        if (args is String) {
          return _createCustomRoute(
            PostDetailScreen(postId: args),
            settings,
            TransitionType.slideFromRight,
          );
        }
        return _errorRoute(settings);

      case '/comments':
        if (args is Map<String, dynamic>) {
          return _createCustomRoute(
            CommentsScreen(
              postId: args['postId'] as String,
              postOwnerId: args['postOwnerId'] as String,
            ),
            settings,
            TransitionType.slideFromBottom,
          );
        }
        return _errorRoute(settings);

      case '/location-detail':
        if (args is Map<String, dynamic>) {
          return _createCustomRoute(
            LocationDetailScreen(
              location: args['location'],
            ),
            settings,
            TransitionType.slideFromRight,
          );
        }
        return _errorRoute(settings);

      case '/settings':
        return _createCustomRoute(
          const SettingsScreen(),
          settings,
          TransitionType.slideFromRight,
        );

      case '/notifications-settings':
        return _createCustomRoute(
          const NotificationsSettingsScreen(),
          settings,
          TransitionType.slideFromRight,
        );

      case '/privacy-settings':
        return _createCustomRoute(
          const PrivacySettingsScreen(),
          settings,
          TransitionType.slideFromRight,
        );

      default:
        return _errorRoute(settings);
    }
  }

  static Route<dynamic> _createCustomRoute(
    Widget page,
    RouteSettings settings,
    TransitionType transitionType,
  ) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: _getTransitionDuration(transitionType),
      reverseTransitionDuration: _getReverseTransitionDuration(transitionType),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return _buildTransition(transitionType, animation, child);
      },
    );
  }

  static Duration _getTransitionDuration(TransitionType type) {
    switch (type) {
      case TransitionType.fade:
        return const Duration(milliseconds: 300);
      case TransitionType.slideFromRight:
        return const Duration(milliseconds: 350);
      case TransitionType.slideFromBottom:
        return const Duration(milliseconds: 400);
      case TransitionType.scale:
        return const Duration(milliseconds: 450);
      case TransitionType.kerala:
        return const Duration(milliseconds: 600);
    }
  }

  static Duration _getReverseTransitionDuration(TransitionType type) {
    switch (type) {
      case TransitionType.fade:
        return const Duration(milliseconds: 250);
      case TransitionType.slideFromRight:
        return const Duration(milliseconds: 300);
      case TransitionType.slideFromBottom:
        return const Duration(milliseconds: 350);
      case TransitionType.scale:
        return const Duration(milliseconds: 400);
      case TransitionType.kerala:
        return const Duration(milliseconds: 500);
    }
  }

  static Widget _buildTransition(
    TransitionType type,
    Animation<double> animation,
    Widget child,
  ) {
    switch (type) {
      case TransitionType.fade:
        return FadeTransition(
          opacity: animation,
          child: child,
        );

      case TransitionType.slideFromRight:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          )),
          child: child,
        );

      case TransitionType.slideFromBottom:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.0, 1.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: child,
        );

      case TransitionType.scale:
        return ScaleTransition(
          scale: Tween<double>(
            begin: 0.8,
            end: 1.0,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          )),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );

      case TransitionType.kerala:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.0, 0.1),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          )),
          child: FadeTransition(
            opacity: Tween<double>(
              begin: 0.0,
              end: 1.0,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
          ),
        );
    }
  }

  static Route<dynamic> _errorRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
          backgroundColor: KeralaColors.kathakaliRed,
          foregroundColor: Colors.white,
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                KeralaColors.primaryGreen,
                Colors.white,
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: KeralaColors.kathakaliRed,
                ),
                const SizedBox(height: 16),
                Text(
                  'Route not found',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: KeralaColors.teakBrown,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Path: ${settings.name}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/',
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KeralaColors.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Go to Home'),
                ),
              ],
            ),
          ),
        ),
      ),
      settings: settings,
    );
  }
}

enum TransitionType {
  fade,
  slideFromRight,
  slideFromBottom,
  scale,
  kerala,
}
