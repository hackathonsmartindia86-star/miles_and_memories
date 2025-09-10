import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/kerala_wave_painter.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/services/storage_service.dart';
import '../../../shared/services/firestore_service.dart';
import '../../../features/authentication/services/auth_service.dart';
import '../models/user_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with TickerProviderStateMixin {
  
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _locationController = TextEditingController();
  final _websiteController = TextEditingController();
  
  late AnimationController _animationController;
  late AnimationController _imageAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _imageScaleAnimation;
  
  File? _selectedImage;
  String? _currentImageUrl;
  bool _isLoading = true;
  bool _isSaving = false;
  UserModel? _currentUser;
  
  final ImagePicker _imagePicker = ImagePicker();
  List<String> _selectedInterests = [];
  
  final List<String> _keralaInterests = [
    '🌊 Backwaters',
    '🏔️ Hill Stations', 
    '🏖️ Beaches',
    '🎭 Kathakali',
    '🌿 Ayurveda',
    '🍛 Kerala Cuisine',
    '🛶 Boat Racing',
    '🏛️ Temples',
    '🦚 Wildlife',
    '🌶️ Spice Gardens',
    '🏡 Traditional Architecture',
    '🎪 Festivals',
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadUserData();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _imageAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _imageScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _imageAnimationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _loadUserData() async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final firestoreService = Provider.of<FirestoreService>(context, listen: false);
      
      final user = authService.currentUser;
      if (user != null) {
        final userData = await firestoreService.getUser(user.uid);
        
        setState(() {
          _currentUser = userData;
          _nameController.text = userData?.displayName ?? user.displayName ?? '';
          _bioController.text = userData?.bio ?? '';
          _currentImageUrl = userData?.photoURL ?? user.photoURL;
          _selectedInterests = userData?.interests ?? [];
          _isLoading = false;
        });
        
        _animationController.forward();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Failed to load profile data');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _websiteController.dispose();
    _animationController.dispose();
    _imageAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen();
    }
    
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  KeralaColors.primaryGreen,
                  Colors.white,
                ],
                stops: [0.0, 0.3],
              ),
            ),
          ),
          
          // Wave decoration
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: AnimatedKeralaWaves(
              height: 100,
              color: Colors.white.withOpacity(0.2),
              waveType: WaveType.kerala,
              duration: const Duration(seconds: 3),
            ),
          ),
          
          // Content
          CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 120,
                pinned: true,
                backgroundColor: KeralaColors.primaryGreen,
                leading: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                title: const Text(
                  'Edit Profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    child: Text(
                      'Save',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: KeralaColors.keralaGradient,
                    ),
                  ),
                ),
              ),
              
              // Form Content
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(AppConstants.paddingLarge),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Profile Picture Section
                          _buildProfilePictureSection(),
                          
                          const SizedBox(height: 40),
                          
                          // Basic Information
                          _buildBasicInfoSection(),
                          
                          const SizedBox(height: 30),
                          
                          // Kerala Interests
                          _buildInterestsSection(),
                          
                          const SizedBox(height: 30),
                          
                          // Additional Information
                          _buildAdditionalInfoSection(),
                          
                          const SizedBox(height: 40),
                          
                          // Save Button
                          _buildSaveButton(),
                          
                          const SizedBox(height: 100),
                        ],
                      ),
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

  Widget _buildProfilePictureSection() {
    return Center(
      child: Column(
        children: [
          ScaleTransition(
            scale: _imageScaleAnimation,
            child: GestureDetector(
              onTapDown: (_) => _imageAnimationController.forward(),
              onTapUp: (_) {
                _imageAnimationController.reverse();
                _showImagePickerOptions();
              },
              onTapCancel: () => _imageAnimationController.reverse(),
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [
                          KeralaColors.templeGold,
                          KeralaColors.spiceOrange,
                          KeralaColors.kathakaliRed,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: KeralaColors.primaryGreen.withOpacity(0.3),
                          blurRadius: 25,
                          spreadRadius: 5,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: ClipOval(
                        child: _selectedImage != null
                            ? Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              )
                            : _currentImageUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: _currentImageUrl!,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      color: Colors.grey[300],
                                      child: const Icon(
                                        Icons.person,
                                        size: 60,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    errorWidget: (context, url, error) => Container(
                                      color: KeralaColors.primaryGreen,
                                      child: const Icon(
                                        Icons.person,
                                        size: 60,
                                        color: Colors.white,
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: KeralaColors.primaryGreen,
                                    child: const Icon(
                                      Icons.person,
                                      size: 60,
                                      color: Colors.white,
                                    ),
                                  ),
                      ),
                    ),
                  ),
                  
                  // Edit icon
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: KeralaColors.primaryGreen,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          Text(
            'Tap to change profile picture',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.person_outline,
              color: KeralaColors.primaryGreen,
            ),
            const SizedBox(width: 8),
            Text(
              'Basic Information',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        CustomTextField(
          controller: _nameController,
          labelText: 'Full Name',
          hintText: 'Enter your full name',
          prefixIcon: Icons.person_outline,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppConstants.errorFieldRequired;
            }
            if (value.length < 2) {
              return 'Name must be at least 2 characters';
            }
            return null;
          },
        ),
        
        const SizedBox(height: 20),
        
        CustomTextField(
          controller: _bioController,
          labelText: 'Bio',
          hintText: 'Tell others about your Kerala journey...',
          prefixIcon: Icons.description_outlined,
          maxLines: 3,
          maxLength: AppConstants.maxBioLength,
        ),
      ],
    );
  }

  Widget _buildInterestsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.favorite_outline,
              color: KeralaColors.kathakaliRed,
            ),
            const SizedBox(width: 8),
            Text(
              'Kerala Interests',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        Text(
          'Select what you love about Kerala',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        
        const SizedBox(height: 16),
        
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _keralaInterests.map((interest) {
            final isSelected = _selectedInterests.contains(interest);
            return GestureDetector(
              onTap: () => _toggleInterest(interest),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? KeralaColors.primaryGreen 
                      : KeralaColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: KeralaColors.primaryGreen,
                    width: isSelected ? 0 : 1,
                  ),
                ),
                child: Text(
                  interest,
                  style: TextStyle(
                    color: isSelected ? Colors.white : KeralaColors.primaryGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAdditionalInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.info_outline,
              color: KeralaColors.backwaterBlue,
            ),
            const SizedBox(width: 8),
            Text(
              'Additional Information',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        CustomTextField(
          controller: _locationController,
          labelText: 'Location (Optional)',
          hintText: 'e.g., Kochi, Kerala',
          prefixIcon: Icons.location_on_outlined,
        ),
        
        const SizedBox(height: 20),
        
        CustomTextField(
          controller: _websiteController,
          labelText: 'Website (Optional)',
          hintText: 'e.g., www.yourwebsite.com',
          prefixIcon: Icons.link_outlined,
          keyboardType: TextInputType.url,
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return LoadingButton(
      onPressed: _saveProfile,
      isLoading: _isSaving,
      text: 'Save Changes',
      backgroundColor: KeralaColors.primaryGreen,
      textColor: Colors.white,
      icon: Icons.save_outlined,
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: KeralaColors.keralaGradient,
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              SizedBox(height: 20),
              Text(
                'Loading profile...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (_selectedInterests.contains(interest)) {
        _selectedInterests.remove(interest);
      } else {
        if (_selectedInterests.length < 5) {
          _selectedInterests.add(interest);
        } else {
          _showErrorSnackBar('You can select up to 5 interests');
        }
      }
    });
  }

  void _showImagePickerOptions() {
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
              'Change Profile Picture',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: KeralaColors.teakBrown,
              ),
            ),
            
            const SizedBox(height: 20),
            
            ListTile(
              leading: Icon(Icons.camera_alt_outlined, color: KeralaColors.primaryGreen),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            
            ListTile(
              leading: Icon(Icons.photo_library_outlined, color: KeralaColors.primaryGreen),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            
            if (_currentImageUrl != null || _selectedImage != null)
              ListTile(
                leading: Icon(Icons.delete_outline, color: KeralaColors.kathakaliRed),
                title: const Text('Remove Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _removeImage();
                },
              ),
            
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick image');
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _currentImageUrl = null;
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final storageService = Provider.of<StorageService>(context, listen: false);
      final firestoreService = Provider.of<FirestoreService>(context, listen: false);
      
      final user = authService.currentUser;
      if (user == null) return;
      
      String? imageUrl = _currentImageUrl;
      
      // Upload new image if selected
      if (_selectedImage != null) {
        imageUrl = await storageService.uploadProfileImage(_selectedImage!, user.uid);
      }
      
      // Update user profile
      final updatedUser = _currentUser!.copyWith(
        displayName: _nameController.text.trim(),
        bio: _bioController.text.trim(),
        photoURL: imageUrl,
        interests: _selectedInterests,
      );
      
      await firestoreService.createOrUpdateUser(updatedUser);
      
      // Update Firebase Auth profile
      await authService.updateProfile(
        displayName: _nameController.text.trim(),
        photoURL: imageUrl,
      );
      
      if (mounted) {
        Navigator.pop(context);
        _showSuccessSnackBar(AppConstants.successProfileUpdated);
      }
      
    } catch (e) {
      _showErrorSnackBar('Failed to update profile');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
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
