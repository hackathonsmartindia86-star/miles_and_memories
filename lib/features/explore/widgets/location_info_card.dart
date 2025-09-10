import 'package:flutter/material.dart';
import '../../../core/theme/kerala_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../models/location_model.dart';

class LocationInfoCard extends StatelessWidget {
  final LocationModel location;

  const LocationInfoCard({
    Key? key,
    required this.location,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Info Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KeralaColors.primaryGreen.withOpacity(0.05),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: KeralaColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.info_outline,
                    color: KeralaColors.primaryGreen,
                    size: 20,
                  ),
                ),
                
                const SizedBox(width: 12),
                
                Expanded(
                  child: Text(
                    'Location Details',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: KeralaColors.teakBrown,
                    ),
                  ),
                ),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    location.category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Info Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Basic Info Row 1
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.location_on_outlined,
                        iconColor: KeralaColors.kathakaliRed,
                        title: 'District',
                        value: location.district,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.star_outline,
                        iconColor: KeralaColors.templeGold,
                        title: 'Rating',
                        value: '${location.rating} ⭐',
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Basic Info Row 2
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.reviews_outlined,
                        iconColor: KeralaColors.spiceOrange,
                        title: 'Reviews',
                        value: '${location.reviewCount}+',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.category_outlined,
                        iconColor: KeralaColors.backwaterBlue,
                        title: 'Type',
                        value: location.category,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Coordinates
                _buildCoordinatesSection(),
                
                const SizedBox(height: 16),
                
                // Amenities if available
                if (location.amenities != null && location.amenities!.isNotEmpty)
                  _buildAmenitiesSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: iconColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: iconColor,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 6),
          
          Text(
            value,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCoordinatesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KeralaColors.monsoonBlue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: KeralaColors.monsoonBlue.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.gps_fixed,
                color: KeralaColors.monsoonBlue,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'GPS Coordinates',
                style: TextStyle(
                  color: KeralaColors.monsoonBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Latitude',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      location.latitude.toStringAsFixed(6),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Longitude',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      location.longitude.toStringAsFixed(6),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.local_activity_outlined,
              color: KeralaColors.primaryGreen,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              'Available Amenities',
              style: TextStyle(
                color: KeralaColors.primaryGreen,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: location.amenities!.map((amenity) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: KeralaColors.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: KeralaColors.primaryGreen.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getAmenityIcon(amenity),
                    size: 14,
                    color: KeralaColors.primaryGreen,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    amenity,
                    style: TextStyle(
                      color: KeralaColors.primaryGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _getCategoryColor() {
    switch (location.category.toLowerCase()) {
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

  IconData _getAmenityIcon(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'parking':
        return Icons.local_parking_outlined;
      case 'restaurant':
        return Icons.restaurant_outlined;
      case 'wifi':
        return Icons.wifi_outlined;
      case 'guide':
        return Icons.person_outline;
      case 'restroom':
        return Icons.wc_outlined;
      case 'photography':
        return Icons.camera_alt_outlined;
      case 'boating':
        return Icons.sailing_outlined;
      case 'trekking':
        return Icons.hiking_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }
}

/// Compact version of location info card
class CompactLocationInfoCard extends StatelessWidget {
  final LocationModel location;
  final VoidCallback? onTap;

  const CompactLocationInfoCard({
    Key? key,
    required this.location,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey[200]!,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getCategoryColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _getCategoryIcon(),
                color: _getCategoryColor(),
                size: 20,
              ),
            ),
            
            const SizedBox(width: 12),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 2),
                  
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 12,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location.district,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star,
                      size: 14,
                      color: KeralaColors.templeGold,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      location.rating.toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 2),
                
                Text(
                  '${location.reviewCount} reviews',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor() {
    switch (location.category.toLowerCase()) {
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

  IconData _getCategoryIcon() {
    switch (location.category.toLowerCase()) {
      case 'backwaters':
        return Icons.sailing_outlined;
      case 'hill stations':
        return Icons.landscape_outlined;
      case 'beaches':
        return Icons.beach_access_outlined;
      case 'wildlife':
        return Icons.pets_outlined;
      case 'cultural':
        return Icons.theater_comedy_outlined;
      case 'heritage':
        return Icons.account_balance_outlined;
      default:
        return Icons.place_outlined;
    }
  }
}
