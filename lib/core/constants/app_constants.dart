import 'package:flutter/material.dart';

class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // =============================================================================
  // APP METADATA
  // =============================================================================
  static const String appName = 'Miles & Memories';
  static const String appTagline = 'Kerala Explorer - God\'s Own Country';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  // =============================================================================
  // API CONFIGURATIONS
  // =============================================================================
  static const String openAIApiKey = 'YOUR_OPENAI_API_KEY_HERE';
  static const String openAIBaseUrl = 'https://api.openai.com/v1';
  static const String gptModel = 'gpt-4-vision-preview';
  
  // Firebase (will be overridden by firebase_options.dart)
  static const String firebaseProjectId = 'miles-and-memories-kerala';
  
  // Google Maps API
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY_HERE';

  // =============================================================================
  // KERALA-SPECIFIC STRINGS
  // =============================================================================
  static const String keralaWelcome = 'Welcome to Kerala! 🌴';
  static const String godsOwnCountry = 'God\'s Own Country';
  static const String exploreKerala = 'Explore Kerala';
  static const String shareYourJourney = 'Share Your Kerala Journey';
  static const String discoverBeauty = 'Discover Kerala\'s Beauty';
  
  // Kerala locations
  static const List<String> keralaCities = [
    'Kochi',
    'Thiruvananthapuram',
    'Kozhikode',
    'Thrissur',
    'Kollam',
    'Palakkad',
    'Alappuzha',
    'Malappuram',
    'Kannur',
    'Kasaragod',
    'Pathanamthitta',
    'Idukki',
    'Ernakulam',
    'Wayanad',
  ];

  static const List<String> keralaTouristSpots = [
    'Munnar',
    'Alleppey Backwaters',
    'Wayanad',
    'Kumarakom',
    'Varkala Beach',
    'Periyar National Park',
    'Fort Kochi',
    'Thekkady',
    'Kovalam Beach',
    'Bekal Fort',
  ];

  // =============================================================================
  // UI STRINGS
  // =============================================================================
  static const String login = 'Login';
  static const String register = 'Create Account';
  static const String signUp = 'Sign Up';
  static const String forgotPassword = 'Forgot Password?';
  static const String resetPassword = 'Reset Password';
  static const String continueWithGoogle = 'Continue with Google';
  
  // Navigation
  static const String home = 'Home';
  static const String search = 'Search';
  static const String camera = 'Camera';
  static const String explore = 'Explore';
  static const String profile = 'Profile';
  
  // Actions
  static const String share = 'Share';
  static const String like = 'Like';
  static const String comment = 'Comment';
  static const String save = 'Save';
  static const String follow = 'Follow';
  static const String unfollow = 'Unfollow';
  static const String post = 'Post';
  static const String cancel = 'Cancel';
  static const String done = 'Done';
  static const String edit = 'Edit';
  static const String delete = 'Delete';
  static const String report = 'Report';
  
  // Messages
  static const String loadingMessage = 'Loading...';
  static const String errorMessage = 'Something went wrong';
  static const String noInternetMessage = 'No internet connection';
  static const String tryAgain = 'Try Again';
  static const String noPostsYet = 'No posts yet';
  static const String startExploring = 'Start exploring Kerala!';

  // =============================================================================
  // DIMENSIONS & SPACING
  // =============================================================================
  // Padding
  static const double paddingXSmall = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  static const double paddingXXLarge = 48.0;

  // Margins
  static const double marginXSmall = 4.0;
  static const double marginSmall = 8.0;
  static const double marginMedium = 16.0;
  static const double marginLarge = 24.0;
  static const double marginXLarge = 32.0;

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 20.0;
  static const double radiusXXLarge = 24.0;
  static const double radiusCircular = 50.0;

  // Sizes
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
  static const double iconSizeXLarge = 48.0;

  // Button heights
  static const double buttonHeightSmall = 36.0;
  static const double buttonHeightMedium = 48.0;
  static const double buttonHeightLarge = 56.0;

  // App Bar
  static const double appBarHeight = 56.0;
  static const double appBarElevation = 0.0;

  // Bottom Navigation
  static const double bottomNavHeight = 70.0;

  // =============================================================================
  // ASSET PATHS
  // =============================================================================
  // Images
  static const String _imagesPath = 'assets/images';
  static const String logoPath = '$_imagesPath/logo.png';
  static const String splashLogoPath = '$_imagesPath/splash_logo.png';
  static const String googleLogoPath = '$_imagesPath/google_logo.png';
  static const String placeholderImagePath = '$_imagesPath/placeholder.png';
  static const String avatarPlaceholderPath = '$_imagesPath/avatar_placeholder.png';
  
  // Kerala specific images
  static const String keralaMapPath = '$_imagesPath/kerala_map.png';
  static const String backwatersPath = '$_imagesPath/backwaters.jpg';
  static const String kathakaliPath = '$_imagesPath/kathakali.jpg';
  static const String coconutTreePath = '$_imagesPath/coconut_tree.jpg';

  // Icons
  static const String _iconsPath = 'assets/icons';
  static const String cameraIconPath = '$_iconsPath/camera.svg';
  static const String locationIconPath = '$_iconsPath/location.svg';
  static const String heartIconPath = '$_iconsPath/heart.svg';

  // Animations
  static const String _animationsPath = 'assets/animations';
  static const String loadingAnimationPath = '$_animationsPath/loading.json';
  static const String successAnimationPath = '$_animationsPath/success.json';
  static const String errorAnimationPath = '$_animationsPath/error.json';
  static const String splashAnimationPath = '$_animationsPath/splash.json';

  // =============================================================================
  // ANIMATION DURATIONS
  // =============================================================================
  static const Duration animationDurationFast = Duration(milliseconds: 200);
  static const Duration animationDurationMedium = Duration(milliseconds: 300);
  static const Duration animationDurationSlow = Duration(milliseconds: 500);
  static const Duration animationDurationXSlow = Duration(milliseconds: 800);

  // Splash screen duration
  static const Duration splashDuration = Duration(milliseconds: 3000);

  // =============================================================================
  // VALIDATION RULES
  // =============================================================================
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 128;
  static const int maxUsernameLength = 30;
  static const int maxBioLength = 150;
  static const int maxCaptionLength = 2000;
  static const int maxCommentLength = 500;

  // File size limits (in MB)
  static const double maxImageSizeMB = 10.0;
  static const double maxVideoSizeMB = 100.0;

  // =============================================================================
  // REGULAR EXPRESSIONS
  // =============================================================================
  static const String emailRegex = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String phoneRegex = r'^[+]*[(]{0,1}[0-9]{1,4}[)]{0,1}[-\s\./0-9]*$';
  static const String usernameRegex = r'^[a-zA-Z0-9_]{3,30}$';

  // =============================================================================
  // PREFERENCES KEYS
  // =============================================================================
  static const String prefIsLoggedIn = 'is_logged_in';
  static const String prefUserId = 'user_id';
  static const String prefUserEmail = 'user_email';
  static const String prefUserName = 'user_name';
  static const String prefThemeMode = 'theme_mode';
  static const String prefLanguage = 'language';
  static const String prefNotificationsEnabled = 'notifications_enabled';
  static const String prefLocationEnabled = 'location_enabled';
  static const String prefFirstTime = 'first_time';
  static const String prefCachedPosts = 'cached_posts';

  // =============================================================================
  // FIREBASE COLLECTIONS
  // =============================================================================
  static const String usersCollection = 'users';
  static const String postsCollection = 'posts';
  static const String commentsCollection = 'comments';
  static const String likesCollection = 'likes';
  static const String followersCollection = 'followers';
  static const String followingCollection = 'following';
  static const String storiesCollection = 'stories';
  static const String notificationsCollection = 'notifications';
  static const String reportsCollection = 'reports';

  // =============================================================================
  // NOTIFICATION TYPES
  // =============================================================================
  static const String notificationTypeLike = 'like';
  static const String notificationTypeComment = 'comment';
  static const String notificationTypeFollow = 'follow';
  static const String notificationTypePost = 'post';

  // =============================================================================
  // ERROR MESSAGES
  // =============================================================================
  static const String errorGeneral = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'Please check your internet connection.';
  static const String errorEmailInvalid = 'Please enter a valid email address.';
  static const String errorPasswordTooShort = 'Password must be at least $minPasswordLength characters.';
  static const String errorPasswordsNotMatch = 'Passwords do not match.';
  static const String errorFieldRequired = 'This field is required.';
  static const String errorUsernameInvalid = 'Username can only contain letters, numbers, and underscores.';
  static const String errorEmailAlreadyExists = 'An account with this email already exists.';
  static const String errorUserNotFound = 'No account found with this email.';
  static const String errorWrongPassword = 'Incorrect password.';
  static const String errorAccountDisabled = 'This account has been disabled.';
  static const String errorTooManyRequests = 'Too many requests. Please try again later.';
  static const String errorCameraPermission = 'Camera permission is required to take photos.';
  static const String errorStoragePermission = 'Storage permission is required to save photos.';
  static const String errorLocationPermission = 'Location permission is required for this feature.';

  // =============================================================================
  // SUCCESS MESSAGES
  // =============================================================================
  static const String successAccountCreated = 'Account created successfully!';
  static const String successLoginCompleted = 'Welcome back!';
  static const String successPasswordReset = 'Password reset email sent!';
  static const String successPostShared = 'Your Kerala moment has been shared!';
  static const String successProfileUpdated = 'Profile updated successfully!';
  static const String successPasswordChanged = 'Password changed successfully!';

  // =============================================================================
  // HASHTAGS
  // =============================================================================
  static const List<String> defaultKeralaTags = [
    '#Kerala',
    '#GodsOwnCountry',
    '#IncredibleIndia',
    '#ExploreKerala',
    '#KeralaTravel',
    '#Backwaters',
    '#NatureLovers',
    '#TravelGram',
    '#Photography',
    '#KeralaFood',
    '#Kathakali',
    '#Ayurveda',
    '#KeralaBeaches',
    '#HillStations',
    '#SpiceGarden',
  ];

  // =============================================================================
  // PAGINATION
  // =============================================================================
  static const int postsPerPage = 10;
  static const int commentsPerPage = 20;
  static const int usersPerPage = 15;

  // =============================================================================
  // KERALA CULTURAL ELEMENTS
  // =============================================================================
  static const List<String> keralaCulturalElements = [
    'Kathakali',
    'Mohiniyattam',
    'Theyyam',
    'Boat Race',
    'Coconut Palm',
    'Backwaters',
    'Houseboat',
    'Chinese Fishing Nets',
    'Spice Gardens',
    'Ayurveda',
    'Temple Architecture',
    'Traditional House',
    'Banana Leaf',
    'Kerala Cuisine',
  ];

  // =============================================================================
  // ENVIRONMENT SPECIFIC
  // =============================================================================
  static const bool isDebugMode = true; // Change to false for release
  static const bool enableAnalytics = true;
  static const bool enableCrashlytics = true;
  static const bool enablePerformanceMonitoring = true;

  // API timeouts
  static const Duration apiTimeoutDuration = Duration(seconds: 30);
  static const Duration imageUploadTimeoutDuration = Duration(minutes: 2);

  // =============================================================================
  // SOCIAL FEATURES
  // =============================================================================
  static const int maxHashtagsPerPost = 10;
  static const int maxMentionsPerPost = 5;
  static const int maxStoriesPerUser = 5;
  static const Duration storyDuration = Duration(hours: 24);

  // =============================================================================
  // URLS
  // =============================================================================
  static const String privacyPolicyUrl = 'https://yourapp.com/privacy-policy';
  static const String termsOfServiceUrl = 'https://yourapp.com/terms-of-service';
  static const String supportUrl = 'https://yourapp.com/support';
  static const String keralaToolismUrl = 'https://www.keralatourism.org/';
  static const String appStoreUrl = 'https://apps.apple.com/app/your-app';
  static const String playStoreUrl = 'https://play.google.com/store/apps/details?id=your.app';
}
