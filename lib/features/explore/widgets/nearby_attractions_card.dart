import 'package:flutter/material.dart';
import '../../../core/theme/kerala_colors.dart';

class NearbyAttractionsCard extends StatelessWidget {
  final List<String> attractions;
  final String? title;
  final VoidCallback? onSeeAll;

  const NearbyAttractionsCard({
    Key? key,
    required this.attractions,
    this.title,
    this.onSeeAll,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: KeralaColors.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.near_me_outlined,
                  color: KeralaColors.primaryGreen,
                  size: 20,
                ),
              ),
              
              const SizedBox(width: 12),
              
              Expanded(
                child: Text(
                  title ?? 'Nearby Attractions',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: KeralaColors.teakBrown,
                  ),
                ),
              ),
              
              if (onSeeAll != null)
                TextButton(
                  onPressed: onSeeAll,
                  child: Text(
                    'See All',
                    style: TextStyle(
                      color: KeralaColors.primaryGreen,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Attractions List
          if (attractions.isEmpty)
            _buildEmptyState()
          else
            Column(
              children: attractions.asMap().entries.map((entry) {
                final index = entry.key;
                final attraction = entry.value;
                return _buildAttractionItem(attraction, index);
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildAttractionItem(String attraction, int index) {
    // Parse attraction string to extract name and distance
    final parts = attraction.split(' - ');
    final name = parts.isNotEmpty ? parts[0] : attraction;
    final distance = parts.length > 1 ? parts[1] : '';

    return Container(
      margin: EdgeInsets.only(bottom: index < attractions.length - 1 ? 12 : 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: KeralaColors.primaryGreen.withOpacity(0.03),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: KeralaColors.primaryGreen.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          // Attraction Icon
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _getAttractionColor(index).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getAttractionIcon(name),
              color: _getAttractionColor(index),
              size: 16,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Attraction Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                if (distance.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.directions_walk,
                        size: 12,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        distance,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          
          // Attraction Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getAttractionColor(index),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _getAttractionType(name),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey[200]!,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.location_off_outlined,
            size: 40,
            color: Colors.grey[400],
          ),
          
          const SizedBox(height: 12),
          
          Text(
            'No Nearby Attractions',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          
          const SizedBox(height: 4),
          
          Text(
            'Nearby places will appear here when available',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Color _getAttractionColor(int index) {
    final colors = [
      KeralaColors.primaryGreen,
      KeralaColors.kathakaliRed,
      KeralaColors.backwaterBlue,
      KeralaColors.spiceOrange,
      KeralaColors.monsoonBlue,
      KeralaColors.templeGold,
    ];
    return colors[index % colors.length];
  }

  IconData _getAttractionIcon(String name) {
    final lowercaseName = name.toLowerCase();
    
    if (lowercaseName.contains('temple') || lowercaseName.contains('church')) {
      return Icons.account_balance;
    } else if (lowercaseName.contains('beach')) {
      return Icons.beach_access;
    } else if (lowercaseName.contains('museum')) {
      return Icons.museum;
    } else if (lowercaseName.contains('park') || lowercaseName.contains('garden')) {
      return Icons.park;
    } else if (lowercaseName.contains('restaurant') || lowercaseName.contains('hotel')) {
      return Icons.restaurant;
    } else if (lowercaseName.contains('station') || lowercaseName.contains('point')) {
      return Icons.landscape;
    } else {
      return Icons.place;
    }
  }

  String _getAttractionType(String name) {
    final lowercaseName = name.toLowerCase();
    
    if (lowercaseName.contains('temple') || lowercaseName.contains('church')) {
      return 'Religious';
    } else if (lowercaseName.contains('beach')) {
      return 'Beach';
    } else if (lowercaseName.contains('museum')) {
      return 'Cultural';
    } else if (lowercaseName.contains('park') || lowercaseName.contains('garden')) {
      return 'Nature';
    } else if (lowercaseName.contains('restaurant') || lowercaseName.contains('hotel')) {
      return 'Dining';
    } else if (lowercaseName.contains('station') || lowercaseName.contains('point')) {
      return 'Scenic';
    } else {
      return 'Tourist';
    }
  }
}

/// Horizontal scrolling nearby attractions
class HorizontalNearbyAttractionsCard extends StatelessWidget {
  final List<Map<String, dynamic>> attractions;
  final String? title;

  const HorizontalNearbyAttractionsCard({
    Key? key,
    required this.attractions,
    this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  Icons.explore_outlined,
                  color: KeralaColors.primaryGreen,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  title!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: KeralaColors.teakBrown,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: attractions.length,
            itemBuilder: (context, index) {
              final attraction = attractions[index];
              return _buildHorizontalAttractionCard(attraction, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHorizontalAttractionCard(Map<String, dynamic> attraction, int index) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image/Icon section
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: _getAttractionColor(index).withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Center(
              child: Icon(
                _getAttractionIcon(attraction['name'] ?? ''),
                color: _getAttractionColor(index),
                size: 30,
              ),
            ),
          ),
          
          // Info section
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Text(
                    attraction['name'] ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 4),
                  
                  Text(
                    attraction['distance'] ?? '',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getAttractionColor(int index) {
    final colors = [
      KeralaColors.primaryGreen,
      KeralaColors.kathakaliRed,
      KeralaColors.backwaterBlue,
      KeralaColors.spiceOrange,
      KeralaColors.monsoonBlue,
      KeralaColors.templeGold,
    ];
    return colors[index % colors.length];
  }

  IconData _getAttractionIcon(String name) {
    final lowercaseName = name.toLowerCase();
    
    if (lowercaseName.contains('temple') || lowercaseName.contains('church')) {
      return Icons.account_balance;
    } else if (lowercaseName.contains('beach')) {
      return Icons.beach_access;
    } else if (lowercaseName.contains('museum')) {
      return Icons.museum;
    } else if (lowercaseName.contains('park')) {
      return Icons.park;
    } else if (lowercaseName.contains('restaurant')) {
      return Icons.restaurant;
    } else {
      return Icons.place;
    }
  }
}
