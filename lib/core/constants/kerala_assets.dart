/// Kerala Tourism App Assets
/// Comprehensive asset management for Kerala-themed social media app
/// 
/// Usage:
/// Image.asset(KeralaAssets.Images.logo)
/// SvgPicture.asset(KeralaAssets.Icons.coconutTree)

class KeralaAssets {
  KeralaAssets._(); // Private constructor to prevent instantiation

  /// Image assets for Kerala Tourism App
  static const Images images = Images._();
  
  /// Icon assets (SVG format preferred)
  static const Icons icons = Icons._();
  
  /// Animation assets (Lottie JSON files)
  static const Animations animations = Animations._();
  
  /// Audio assets for Kerala app
  static const Audio audio = Audio._();
  
  /// Kerala-specific cultural assets
  static const Cultural cultural = Cultural._();
  
  /// Location-specific assets
  static const Locations locations = Locations._();
}

/// Image Assets
class Images {
  const Images._();
  
  // App Identity
  static const String logo = 'assets/images/app/logo.png';
  static const String logoWhite = 'assets/images/app/logo_white.png';
  static const String splashLogo = 'assets/images/app/splash_logo.png';
  static const String appIcon = 'assets/images/app/app_icon.png';
  
  // Authentication & Onboarding
  static const String welcomeBackground = 'assets/images/auth/welcome_bg.jpg';
  static const String loginBackground = 'assets/images/auth/login_bg.jpg';
  static const String registerBackground = 'assets/images/auth/register_bg.jpg';
  static const String onboarding1 = 'assets/images/onboarding/slide_1.jpg';
  static const String onboarding2 = 'assets/images/onboarding/slide_2.jpg';
  static const String onboarding3 = 'assets/images/onboarding/slide_3.jpg';
  
  // Kerala Landscapes & Nature
  static const String munnarHills = 'assets/images/kerala/munnar_hills.jpg';
  static const String aleppeyBackwaters = 'assets/images/kerala/aleppey_backwaters.jpg';
  static const String varkalaBench = 'assets/images/kerala/varkala_beach.jpg';
  static const String wayanadForest = 'assets/images/kerala/wayanad_forest.jpg';
  static const String kochiPort = 'assets/images/kerala/kochi_port.jpg';
  static const String kumarakomLake = 'assets/images/kerala/kumarakom_lake.jpg';
  static const String thekkadyWildlife = 'assets/images/kerala/thekkady_wildlife.jpg';
  static const String kovalachBeach = 'assets/images/kerala/kovalam_beach.jpg';
  
  // Cultural Elements
  static const String kathakaliMask = 'assets/images/culture/kathakali_mask.png';
  static const String elephant = 'assets/images/culture/elephant.png';
  static const String houseboat = 'assets/images/culture/houseboat.png';
  static const String coconutTree = 'assets/images/culture/coconut_tree.png';
  static const String fishingNet = 'assets/images/culture/chinese_fishing_net.png';
  static const String temple = 'assets/images/culture/kerala_temple.png';
  static const String theyyam = 'assets/images/culture/theyyam.png';
  static const String snakeBoat = 'assets/images/culture/snake_boat.png';
  
  // Food & Spices
  static const String keralaFood = 'assets/images/food/kerala_food.jpg';
  static const String spiceGarden = 'assets/images/food/spice_garden.jpg';
  static const String coconutWater = 'assets/images/food/coconut_water.png';
  static const String bananaLeaf = 'assets/images/food/banana_leaf.png';
  static const String fishCurry = 'assets/images/food/fish_curry.jpg';
  static const String appam = 'assets/images/food/appam.jpg';
  static const String puttu = 'assets/images/food/puttu.jpg';
  
  // UI Elements
  static const String placeholder = 'assets/images/ui/placeholder.png';
  static const String avatarPlaceholder = 'assets/images/ui/avatar_placeholder.png';
  static const String noData = 'assets/images/ui/no_data.png';
  static const String networkError = 'assets/images/ui/network_error.png';
  static const String emptyState = 'assets/images/ui/empty_state.png';
  
  // Third-party logos
  static const String googleLogo = 'assets/images/logos/google_logo.png';
  static const String facebookLogo = 'assets/images/logos/facebook_logo.png';
  static const String appleLogo = 'assets/images/logos/apple_logo.png';
  
  // Achievement badges
  static const String exploreBadge = 'assets/images/badges/explorer_badge.png';
  static const String photographerBadge = 'assets/images/badges/photographer_badge.png';
  static const String culturalBadge = 'assets/images/badges/cultural_badge.png';
  static const String natureLoverBadge = 'assets/images/badges/nature_lover_badge.png';
}

/// Icon Assets (SVG preferred for scalability)
class Icons {
  const Icons._();
  
  // Navigation Icons
  static const String home = 'assets/icons/navigation/home.svg';
  static const String search = 'assets/icons/navigation/search.svg';
  static const String camera = 'assets/icons/navigation/camera.svg';
  static const String explore = 'assets/icons/navigation/explore.svg';
  static const String profile = 'assets/icons/navigation/profile.svg';
  
  // Kerala Cultural Icons
  static const String ayurveda = 'assets/icons/kerala/ayurveda.svg';
  static const String dance = 'assets/icons/kerala/dance.svg';
  static const String boat = 'assets/icons/kerala/boat.svg';
  static const String templeIcon = 'assets/icons/kerala/temple.svg';
  static const String spices = 'assets/icons/kerala/spices.svg';
  static const String coconut = 'assets/icons/kerala/coconut.svg';
  static const String backwater = 'assets/icons/kerala/backwater.svg';
  static const String hillStation = 'assets/icons/kerala/hill_station.svg';
  
  // Activity Icons
  static const String like = 'assets/icons/actions/like.svg';
  static const String comment = 'assets/icons/actions/comment.svg';
  static const String share = 'assets/icons/actions/share.svg';
  static const String bookmark = 'assets/icons/actions/bookmark.svg';
  static const String follow = 'assets/icons/actions/follow.svg';
  
  // Category Icons
  static const String nature = 'assets/icons/categories/nature.svg';
  static const String culture = 'assets/icons/categories/culture.svg';
  static const String food = 'assets/icons/categories/food.svg';
  static const String adventure = 'assets/icons/categories/adventure.svg';
  static const String heritage = 'assets/icons/categories/heritage.svg';
  
  // Weather Icons
  static const String sunny = 'assets/icons/weather/sunny.svg';
  static const String rainy = 'assets/icons/weather/rainy.svg';
  static const String cloudy = 'assets/icons/weather/cloudy.svg';
  static const String monsoon = 'assets/icons/weather/monsoon.svg';
}

/// Animation Assets (Lottie JSON files)
class Animations {
  const Animations._();
  
  // Loading Animations
  static const String loading = 'assets/animations/loading.json';
  static const String keralaLoading = 'assets/animations/kerala_loading.json';
  static const String elephantLoading = 'assets/animations/elephant_loading.json';
  static const String boatLoading = 'assets/animations/boat_loading.json';
  
  // Success Animations
  static const String success = 'assets/animations/success.json';
  static const String celebration = 'assets/animations/celebration.json';
  static const String checkmark = 'assets/animations/checkmark.json';
  
  // Error Animations
  static const String error = 'assets/animations/error.json';
  static const String networkError = 'assets/animations/network_error.json';
  static const String emptyState = 'assets/animations/empty_state.json';
  
  // Splash & Onboarding
  static const String splash = 'assets/animations/splash.json';
  static const String welcome = 'assets/animations/welcome.json';
  static const String keralaIntro = 'assets/animations/kerala_intro.json';
  
  // Kerala Cultural Animations
  static const String kathakali = 'assets/animations/kathakali_dance.json';
  static const String elephant = 'assets/animations/elephant_walk.json';
  static const String waves = 'assets/animations/ocean_waves.json';
  static const String palmTrees = 'assets/animations/palm_trees.json';
  static const String fireflies = 'assets/animations/fireflies.json';
  
  // Interactive Animations
  static const String heartBeat = 'assets/animations/heart_beat.json';
  static const String typing = 'assets/animations/typing.json';
  static const String upload = 'assets/animations/upload.json';
  static const String download = 'assets/animations/download.json';
}

/// Audio Assets
class Audio {
  const Audio._();
  
  // Notification Sounds
  static const String notification = 'assets/audio/notification.mp3';
  static const String keralaDrums = 'assets/audio/kerala_drums.mp3';
  static const String templeBell = 'assets/audio/temple_bell.mp3';
  static const String oceanWaves = 'assets/audio/ocean_waves.mp3';
  static const String birdChirping = 'assets/audio/bird_chirping.mp3';
  
  // UI Sounds
  static const String buttonTap = 'assets/audio/button_tap.mp3';
  static const String cameraClick = 'assets/audio/camera_click.mp3';
  static const String messageReceived = 'assets/audio/message_received.mp3';
  static const String success = 'assets/audio/success.mp3';
  static const String error = 'assets/audio/error.mp3';
  
  // Background Music
  static const String keralaClassical = 'assets/audio/kerala_classical.mp3';
  static const String natureSounds = 'assets/audio/nature_sounds.mp3';
}

/// Cultural Assets
class Cultural {
  const Cultural._();
  
  // Traditional Art
  static const String muralPainting = 'assets/cultural/mural_painting.jpg';
  static const String woodCarving = 'assets/cultural/wood_carving.jpg';
  static const String metalWork = 'assets/cultural/metal_work.jpg';
  
  // Festivals
  static const String onam = 'assets/cultural/festivals/onam.jpg';
  static const String vishu = 'assets/cultural/festivals/vishu.jpg';
  static const String thrissurPooram = 'assets/cultural/festivals/thrissur_pooram.jpg';
  static const String boatRace = 'assets/cultural/festivals/boat_race.jpg';
  
  // Traditional Dress
  static const String mundu = 'assets/cultural/dress/mundu.png';
  static const String saree = 'assets/cultural/dress/kerala_saree.png';
  static const String setMundu = 'assets/cultural/dress/set_mundu.png';
  
  // Architecture
  static const String traditionalHouse = 'assets/cultural/architecture/traditional_house.jpg';
  static const String palace = 'assets/cultural/architecture/palace.jpg';
  static const String synagogue = 'assets/cultural/architecture/synagogue.jpg';
  static const String mosque = 'assets/cultural/architecture/mosque.jpg';
}

/// Location-specific Assets
class Locations {
  const Locations._();
  
  // Districts
  static const String thiruvananthapuram = 'assets/locations/districts/thiruvananthapuram.jpg';
  static const String kollam = 'assets/locations/districts/kollam.jpg';
  static const String pathanamthitta = 'assets/locations/districts/pathanamthitta.jpg';
  static const String alappuzha = 'assets/locations/districts/alappuzha.jpg';
  static const String kottayam = 'assets/locations/districts/kottayam.jpg';
  static const String idukki = 'assets/locations/districts/idukki.jpg';
  static const String ernakulam = 'assets/locations/districts/ernakulam.jpg';
  static const String thrissur = 'assets/locations/districts/thrissur.jpg';
  static const String palakkad = 'assets/locations/districts/palakkad.jpg';
  static const String malappuram = 'assets/locations/districts/malappuram.jpg';
  static const String kozhikode = 'assets/locations/districts/kozhikode.jpg';
  static const String wayanad = 'assets/locations/districts/wayanad.jpg';
  static const String kannur = 'assets/locations/districts/kannur.jpg';
  static const String kasaragod = 'assets/locations/districts/kasaragod.jpg';
  
  // Famous Spots
  static const String munnarTeaGardens = 'assets/locations/spots/munnar_tea_gardens.jpg';
  static const String aleppeyHouseboat = 'assets/locations/spots/aleppey_houseboat.jpg';
  static const String varkalaBench = 'assets/locations/spots/varkala_beach.jpg';
  static const String kumarakomBirdSanctuary = 'assets/locations/spots/kumarakom_bird_sanctuary.jpg';
  static const String periyarNationalPark = 'assets/locations/spots/periyar_national_park.jpg';
  static const String bekalFort = 'assets/locations/spots/bekal_fort.jpg';
  static const String athirappallyFalls = 'assets/locations/spots/athirappally_falls.jpg';
  
  // Maps & Markers
  static const String keralaMap = 'assets/maps/kerala_map.png';
  static const String districtBoundaries = 'assets/maps/district_boundaries.png';
  static const String touristMap = 'assets/maps/tourist_map.png';
  
  // Map Markers
  static const String locationMarker = 'assets/icons/map/location_marker.png';
  static const String beachMarker = 'assets/icons/map/beach_marker.png';
  static const String hillStationMarker = 'assets/icons/map/hill_station_marker.png';
  static const String templeMarker = 'assets/icons/map/temple_marker.png';
  static const String wildlifeMarker = 'assets/icons/map/wildlife_marker.png';
}

/// Asset Helper Functions
extension AssetHelper on String {
  /// Check if asset exists (useful for debugging)
  bool get isValidAsset {
    try {
      // This would need to be implemented with actual asset checking logic
      return isNotEmpty && startsWith('assets/');
    } catch (e) {
      return false;
    }
  }
  
  /// Get file extension
  String get extension {
    return split('.').last.toLowerCase();
  }
  
  /// Check if asset is an image
  bool get isImage {
    const imageExtensions = ['png', 'jpg', 'jpeg', 'gif', 'webp'];
    return imageExtensions.contains(extension);
  }
  
  /// Check if asset is an SVG
  bool get isSvg => extension == 'svg';
  
  /// Check if asset is an animation
  bool get isAnimation => extension == 'json';
  
  /// Check if asset is audio
  bool get isAudio {
    const audioExtensions = ['mp3', 'wav', 'aac', 'm4a'];
    return audioExtensions.contains(extension);
  }
}

/// Asset Categories for easy organization
class AssetCategories {
  static const List<String> authentication = [
    Images.welcomeBackground,
    Images.loginBackground,
    Images.registerBackground,
    Images.googleLogo,
    Images.facebookLogo,
    Images.appleLogo,
  ];
  
  static const List<String> kerala = [
    Images.munnarHills,
    Images.aleppeyBackwaters,
    Images.varkalaBench,
    Images.wayanadForest,
    Images.kochiPort,
    Images.kumarakomLake,
    Images.thekkadyWildlife,
    Images.kovalachBeach,
  ];
  
  static const List<String> cultural = [
    Images.kathakaliMask,
    Images.elephant,
    Images.houseboat,
    Images.coconutTree,
    Images.fishingNet,
    Images.temple,
    Images.theyyam,
    Images.snakeBoat,
  ];
  
  static const List<String> food = [
    Images.keralaFood,
    Images.spiceGarden,
    Images.coconutWater,
    Images.bananaLeaf,
    Images.fishCurry,
    Images.appam,
    Images.puttu,
  ];
}

/// Asset Preloader for performance optimization
class AssetPreloader {
  static Future<void> preloadCriticalAssets() async {
    // Preload essential assets for faster app startup
    const criticalAssets = [
      Images.logo,
      Images.splashLogo,
      Images.placeholder,
      Images.avatarPlaceholder,
      Animations.loading,
      Animations.success,
      Animations.error,
    ];
    
    // Implementation would cache these assets
    for (final asset in criticalAssets) {
      try {
        // Preload asset
        print('Preloading: $asset');
      } catch (e) {
        print('Failed to preload: $asset');
      }
    }
  }
  
  static Future<void> preloadKeralaAssets() async {
    // Preload Kerala-specific assets for explore screen
    for (final asset in AssetCategories.kerala) {
      try {
        // Preload asset
        print('Preloading Kerala asset: $asset');
      } catch (e) {
        print('Failed to preload Kerala asset: $asset');
      }
    }
  }
}
