import 'package:flutter/material.dart';
import '../features/authentication/screens/splash_screen.dart';
import '../features/authentication/screens/welcome_screen.dart';
import '../features/authentication/screens/login_screen.dart';
import '../features/authentication/screens/register_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/camera/screens/camera_screen.dart';
import '../features/camera/screens/image_preview_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/user_profile_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/search/screens/search_screen.dart';
import '../features/explore/screens/explore_screen.dart';
import '../features/explore/screens/location_detail_screen.dart';
import '../features/posts/screens/post_detail_screen.dart';
import '../features/posts/screens/comments_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/settings/screens/notifications_settings_screen.dart';
import '../features/settings/screens/privacy_settings_screen.dart';
import '../navigation/main_navigation.dart';

class AppRouter {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String mainNavigation = '/main';
  static const String camera = '/camera';
  static const String imagePreview = '/image-preview';
  static const String profile = '/profile';
  static const String userProfile = '/user-profile';
  static const String editProfile = '/edit-profile';
  static const String search = '/search';
  static const String explore = '/explore';
  static const String locationDetail = '/location-detail';
  static const String postDetail = '/post-detail';
  static const String comments = '/comments';
  static const String settings = '/settings';
  static const String notificationsSettings = '/notifications-settings';
  static const String privacySettings = '/privacy-settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _createRoute(const SplashScreen());

      case welcome:
        return _createRoute(const WelcomeScreen());

      case login:
        return _createSlideRoute(const LoginScreen());

      case register:
        return _createSlideRoute(const RegisterScreen());

      case mainNavigation:
        return _createFadeRoute(const MainNavigation());

      case home:
        return _createRoute(const HomeScreen());

      case camera:
        return _createSlideUpRoute(const CameraScreen());

      case imagePreview:
        final args = settings.arguments as Map<String, dynamic>?;
        return _createSlideUpRoute(
          ImagePreviewScreen(
            imagePath: args?['imagePath'] ?? '',
            isFromCamera: args?['isFromCamera'] ?? false,
          ),
        );

      case profile:
        return _createRoute(const ProfileScreen());

      case userProfile:
        final userId = settings.arguments as String;
        return _createSlideRoute(UserProfileScreen(userId: userId));

      case editProfile:
        return _createSlideUpRoute(const EditProfileScreen());

      case search:
        return _createRoute(const SearchScreen());

      case explore:
        return _createRoute(const ExploreScreen());

      case locationDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return _createSlideRoute(
          LocationDetailScreen(
            locationName: args['locationName'],
            locationData: args['locationData'],
          ),
        );

      case postDetail:
        final postId = settings.arguments as String;
        return _createSlideRoute(PostDetailScreen(postId: postId));

      case comments:
        final args = settings.arguments as Map<String, dynamic>;
        return _createSlideUpRoute(
          CommentsScreen(
            postId: args['postId'],
            postOwnerId: args['postOwnerId'],
          ),
        );

      case settings:
        return _createSlideRoute(const SettingsScreen());

      case notificationsSettings:
        return _createSlideRoute(const NotificationsSettingsScreen());

      case privacySettings:
        return _createSlideRoute(const PrivacySettingsScreen());

      default:
        return _createRoute(
          Scaffold(
            body: Center(
              child: Text('Route not found: ${settings.name}'),
            ),
          ),
        );
    }
  }

  // Standard route with no animation
  static PageRouteBuilder _createRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return child;
      },
    );
  }

  // Fade transition
  static PageRouteBuilder _createFadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 400),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    );
  }

  // Slide from right transition
  static PageRouteBuilder _createSlideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  // Slide from bottom transition
  static PageRouteBuilder _createSlideUpRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  // Scale transition
  static PageRouteBuilder _createScaleRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 400),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeOutBack;
        var tween = Tween(begin: 0.8, end: 1.0).chain(
          CurveTween(curve: curve),
        );

        return ScaleTransition(
          scale: animation.drive(tween),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  // Custom Kerala-themed transition
  static PageRouteBuilder _createKeralaRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 600),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Slide and fade combination
        const slideBegin = Offset(0.0, 0.1);
        const slideEnd = Offset.zero;
        const slideCurve = Curves.easeOutCubic;

        var slideTween = Tween(begin: slideBegin, end: slideEnd).chain(
          CurveTween(curve: slideCurve),
        );

        var fadeTween = Tween(begin: 0.0, end: 1.0).chain(
          CurveTween(curve: Curves.easeInOut),
        );

        return SlideTransition(
          position: animation.drive(slideTween),
          child: FadeTransition(
            opacity: animation.drive(fadeTween),
            child: child,
          ),
        );
      },
    );
  }
}
