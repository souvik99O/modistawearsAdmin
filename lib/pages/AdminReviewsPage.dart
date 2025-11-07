import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class AdminReviewsPage extends StatefulWidget {
  const AdminReviewsPage({Key? key}) : super(key: key);

  @override
  State<AdminReviewsPage> createState() => _AdminReviewsPageState();
}

class _AdminReviewsPageState extends State<AdminReviewsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _searchQuery = '';
  String _statusFilter = 'all';
  String _sortBy = 'newest';
  String _reviewType = 'all'; // New filter for review type
  bool _isLoading = false;

  // Dark Green Jungle Theme Colors
  static const Color primaryGreen = Color(0xFF1B4332);
  static const Color secondaryGreen = Color(0xFF2D5A3D);
  static const Color accentGreen = Color(0xFF40916C);
  static const Color lightGreen = Color(0xFF52B788);
  static const Color darkBackground = Color(0xFF0F1B0F);
  static const Color cardBackground = Color(0xFF1A2E1A);
  static const Color textPrimary = Color(0xFFE8F5E8);
  static const Color textSecondary = Color(0xFFB8D4B8);
  static const Color dangerRed = Color(0xFFDC2626);
  static const Color warningAmber = Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBackground,
      body: Column(
        children: [
          _buildHeader(),
          _buildFilters(),
          Expanded(child: _buildReviewsList()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: cardBackground,
        border: Border(
          bottom: BorderSide(color: secondaryGreen, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reviews & Ratings Management',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage brand reviews, ratings, and product feedback',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Stats Cards
          Row(
            children: [
              FutureBuilder<Map<String, int>>(
                future: _getReviewStats(),
                builder: (context, snapshot) {
                  final stats = snapshot.data ?? {'total': 0, 'pending': 0, 'products': 0};
                  return Row(
                    children: [
                      _buildStatCard('Total Reviews', '${stats['total']}', Icons.rate_review),
                      const SizedBox(width: 16),
                      _buildStatCard('Pending', '${stats['pending']}', Icons.pending),
                      const SizedBox(width: 16),
                      _buildStatCard('Products', '${stats['products']}', Icons.inventory),
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryGreen,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: secondaryGreen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: lightGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: cardBackground,
        border: Border(
          bottom: BorderSide(color: secondaryGreen, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Search
          Expanded(
            flex: 2,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: secondaryGreen),
              ),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                style: GoogleFonts.inter(color: textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search reviews...',
                  hintStyle: GoogleFonts.inter(color: textSecondary),
                  prefixIcon: const Icon(Icons.search, color: textSecondary),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Review Type Filter
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: secondaryGreen),
            ),
            child: DropdownButton<String>(
              value: _reviewType,
              dropdownColor: primaryGreen,
              style: GoogleFonts.inter(color: textPrimary),
              underline: Container(),
              icon: const Icon(Icons.arrow_drop_down, color: textSecondary),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Types')),
                DropdownMenuItem(value: 'brand_reviews', child: Text('Brand Reviews')),
                DropdownMenuItem(value: 'brand_ratings', child: Text('Brand Ratings')),
                DropdownMenuItem(value: 'product_reviews', child: Text('Product Reviews')),
              ],
              onChanged: (value) => setState(() => _reviewType = value!),
            ),
          ),
          const SizedBox(width: 16),

          // Status Filter
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: secondaryGreen),
            ),
            child: DropdownButton<String>(
              value: _statusFilter,
              dropdownColor: primaryGreen,
              style: GoogleFonts.inter(color: textPrimary),
              underline: Container(),
              icon: const Icon(Icons.arrow_drop_down, color: textSecondary),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All Status')),
                DropdownMenuItem(value: 'approved', child: Text('Approved')),
                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                DropdownMenuItem(value: 'rejected', child: Text('Rejected')),
              ],
              onChanged: (value) => setState(() => _statusFilter = value!),
            ),
          ),
          const SizedBox(width: 16),

          // Sort Filter
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: secondaryGreen),
            ),
            child: DropdownButton<String>(
              value: _sortBy,
              dropdownColor: primaryGreen,
              style: GoogleFonts.inter(color: textPrimary),
              underline: Container(),
              icon: const Icon(Icons.arrow_drop_down, color: textSecondary),
              items: const [
                DropdownMenuItem(value: 'newest', child: Text('Newest First')),
                DropdownMenuItem(value: 'oldest', child: Text('Oldest First')),
                DropdownMenuItem(value: 'highest', child: Text('Highest Rated')),
                DropdownMenuItem(value: 'lowest', child: Text('Lowest Rated')),
              ],
              onChanged: (value) => setState(() => _sortBy = value!),
            ),
          ),
          const SizedBox(width: 16),

          // Export Button
          Container(
            height: 40,
            child: ElevatedButton.icon(
              onPressed: () => _exportReviews(),
              icon: const Icon(Icons.download, size: 18),
              label: Text(
                'Export',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _getAllReviews(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: accentGreen),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error loading reviews: ${snapshot.error}',
              style: GoogleFonts.inter(color: dangerRed),
            ),
          );
        }

        final allReviews = snapshot.data ?? [];
        final filteredReviews = _filterReviews(allReviews);

        if (filteredReviews.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.rate_review_outlined, size: 64, color: textSecondary),
                const SizedBox(height: 16),
                Text(
                  'No reviews found',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          color: darkBackground,
          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: filteredReviews.length,
            itemBuilder: (context, index) {
              final review = filteredReviews[index];
              return _buildReviewCard(review);
            },
          ),
        );
      },
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> review) {
    final reviewType = review['type'] ?? 'unknown';
    final timestamp = review['timestamp'] as Timestamp?;
    final date = timestamp?.toDate() ?? DateTime.now();
    final formattedDate = DateFormat('MMM dd, yyyy • HH:mm').format(date);
    final rating = review['rating']?.toDouble() ?? 0.0;
    final status = review['status'] ?? 'approved';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: secondaryGreen, width: 1),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: secondaryGreen, width: 1),
              ),
            ),
            child: Row(
              children: [
                // Type Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getTypeColor(reviewType).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: _getTypeColor(reviewType)),
                  ),
                  child: Text(
                    _getTypeLabel(reviewType),
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _getTypeColor(reviewType),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // User Avatar
                CircleAvatar(
                  radius: 20,
                  backgroundColor: accentGreen,
                  child: Text(
                    (review['userName']?.toString().substring(0, 1).toUpperCase() ?? 'U'),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // User Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            review['userName'] ?? 'Anonymous',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                          if (review['isVerifiedCustomer'] == true) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: lightGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(2),
                                border: Border.all(color: lightGreen),
                              ),
                              child: Text(
                                'VERIFIED',
                                style: GoogleFonts.inter(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w600,
                                  color: lightGreen,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          // Rating Stars
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                index < rating.floor() ? Icons.star : Icons.star_border,
                                color: warningAmber,
                                size: 14,
                              );
                            }),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            rating.toStringAsFixed(1),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: textSecondary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            formattedDate,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Product/Brand Info
                if (review['productName'] != null || review['brandName'] != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: secondaryGreen,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      review['productName'] ?? review['brandName'] ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: _getStatusColor(status)),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(status),
                    ),
                  ),
                ),

                // Actions
                const SizedBox(width: 12),
                PopupMenuButton<String>(
                  color: primaryGreen,
                  icon: const Icon(Icons.more_vert, color: textSecondary, size: 18),
                  onSelected: (value) => _handleAction(value, review),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'approve',
                      child: Row(
                        children: [
                          const Icon(Icons.check, color: lightGreen, size: 16),
                          const SizedBox(width: 8),
                          Text('Approve', style: GoogleFonts.inter(color: textPrimary, fontSize: 12)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'reject',
                      child: Row(
                        children: [
                          const Icon(Icons.close, color: dangerRed, size: 16),
                          const SizedBox(width: 8),
                          Text('Reject', style: GoogleFonts.inter(color: textPrimary, fontSize: 12)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          const Icon(Icons.delete, color: dangerRed, size: 16),
                          const SizedBox(width: 8),
                          Text('Delete', style: GoogleFonts.inter(color: textPrimary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Review Content
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category breakdown for brand ratings
                if (reviewType == 'brand_ratings' && review['categoryRatings'] != null) ...[
                  _buildCategoryRatings(review['categoryRatings']),
                  const SizedBox(height: 12),
                ],

                // Review text
                if (review['reviewText'] != null && review['reviewText'].isNotEmpty) ...[
                  Text(
                    review['reviewText'],
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      height: 1.4,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Additional info
                Row(
                  children: [
                    if (review['helpfulCount'] != null && review['helpfulCount'] > 0) ...[
                      const Icon(Icons.thumb_up, color: textSecondary, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${review['helpfulCount']} helpful',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (review['reviewCategory'] != null) ...[
                      Text(
                        'Category: ${review['reviewCategory']}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRatings(Map<String, dynamic> categoryRatings) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primaryGreen.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Category Ratings:',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: categoryRatings.entries.map((entry) {
              return Text(
                '${entry.key}: ${entry.value}',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: textSecondary,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // Fetch all reviews from different sources
  Future<List<Map<String, dynamic>>> _getAllReviews() async {
    List<Map<String, dynamic>> allReviews = [];

    try {
      // Fetch brand reviews
      if (_reviewType == 'all' || _reviewType == 'brand_reviews') {
        final brandReviews = await _firestore.collection('brand_reviews').get();
        for (var doc in brandReviews.docs) {
          final data = doc.data();
          data['id'] = doc.id;
          data['type'] = 'brand_reviews';
          data['source'] = 'brand_reviews';
          allReviews.add(data);
        }
      }

      // Fetch brand ratings
      if (_reviewType == 'all' || _reviewType == 'brand_ratings') {
        final brandRatings = await _firestore.collection('brand_ratings').get();
        for (var doc in brandRatings.docs) {
          final data = doc.data();
          data['id'] = doc.id;
          data['type'] = 'brand_ratings';
          data['source'] = 'brand_ratings';
          allReviews.add(data);
        }
      }

      // Fetch product reviews
      if (_reviewType == 'all' || _reviewType == 'product_reviews') {
        final productReviews = await _firestore.collection('reviews_and_ratings').get();
        for (var doc in productReviews.docs) {
          final data = doc.data();
          if (data['reviews'] != null) {
            final reviews = data['reviews'] as List;
            for (int i = 0; i < reviews.length; i++) {
              final review = Map<String, dynamic>.from(reviews[i]);
              review['id'] = '${doc.id}_$i';
              review['type'] = 'product_reviews';
              review['source'] = 'reviews_and_ratings';
              review['productId'] = doc.id;

              // Get product name
              try {
                final productDoc = await _firestore.collection('products').doc(doc.id).get();
                if (productDoc.exists) {
                  review['productName'] = productDoc.data()?['name'] ?? 'Unknown Product';
                }
              } catch (e) {
                review['productName'] = 'Unknown Product';
              }

              allReviews.add(review);
            }
          }
        }
      }

      print('📊 Fetched ${allReviews.length} total reviews');
      return allReviews;
    } catch (e) {
      print('❌ Error fetching reviews: $e');
      return [];
    }
  }

  // Get review statistics
  Future<Map<String, int>> _getReviewStats() async {
    try {
      final allReviews = await _getAllReviews();
      final pendingReviews = allReviews.where((r) => r['status'] == 'pending').length;
      final productReviews = await _firestore.collection('reviews_and_ratings').get();

      return {
        'total': allReviews.length,
        'pending': pendingReviews,
        'products': productReviews.docs.length,
      };
    } catch (e) {
      return {'total': 0, 'pending': 0, 'products': 0};
    }
  }

  List<Map<String, dynamic>> _filterReviews(List<Map<String, dynamic>> reviews) {
    List<Map<String, dynamic>> filtered = reviews;

    // Status filter
    if (_statusFilter != 'all') {
      filtered = filtered.where((review) {
        return review['status']?.toString().toLowerCase() == _statusFilter;
      }).toList();
    }

    // Search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((review) {
        final userName = review['userName']?.toString().toLowerCase() ?? '';
        final reviewText = review['reviewText']?.toString().toLowerCase() ?? '';
        final productName = review['productName']?.toString().toLowerCase() ?? '';
        final brandName = review['brandName']?.toString().toLowerCase() ?? '';

        return userName.contains(_searchQuery.toLowerCase()) ||
            reviewText.contains(_searchQuery.toLowerCase()) ||
            productName.contains(_searchQuery.toLowerCase()) ||
            brandName.contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Sort
    filtered.sort((a, b) {
      switch (_sortBy) {
        case 'newest':
          final timestampA = a['timestamp'] as Timestamp?;
          final timestampB = b['timestamp'] as Timestamp?;
          return (timestampB?.millisecondsSinceEpoch ?? 0)
              .compareTo(timestampA?.millisecondsSinceEpoch ?? 0);
        case 'oldest':
          final timestampA = a['timestamp'] as Timestamp?;
          final timestampB = b['timestamp'] as Timestamp?;
          return (timestampA?.millisecondsSinceEpoch ?? 0)
              .compareTo(timestampB?.millisecondsSinceEpoch ?? 0);
        case 'highest':
          return (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0);
        case 'lowest':
          return (a['rating'] ?? 0.0).compareTo(b['rating'] ?? 0.0);
        default:
          return 0;
      }
    });

    return filtered;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return lightGreen;
      case 'rejected':
        return dangerRed;
      case 'pending':
        return warningAmber;
      default:
        return textSecondary;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'brand_reviews':
        return lightGreen;
      case 'brand_ratings':
        return warningAmber;
      case 'product_reviews':
        return accentGreen;
      default:
        return textSecondary;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'brand_reviews':
        return 'BRAND REVIEW';
      case 'brand_ratings':
        return 'BRAND RATING';
      case 'product_reviews':
        return 'PRODUCT REVIEW';
      default:
        return 'UNKNOWN';
    }
  }

  Future<void> _handleAction(String action, Map<String, dynamic> review) async {
    switch (action) {
      case 'approve':
        await _updateReviewStatus(review, 'approved');
        break;
      case 'reject':
        await _updateReviewStatus(review, 'rejected');
        break;
      case 'delete':
        await _showDeleteConfirmation(review);
        break;
    }
  }

  Future<void> _updateReviewStatus(Map<String, dynamic> review, String status) async {
    try {
      setState(() => _isLoading = true);

      final reviewType = review['type'];
      final reviewId = review['id'];

      if (reviewType == 'brand_reviews' || reviewType == 'brand_ratings') {
        // Update document directly
        await _firestore.collection(reviewType).doc(reviewId).update({
          'status': status,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else if (reviewType == 'product_reviews') {
        // Update review in array
        final productId = review['productId'];
        final doc = await _firestore.collection('reviews_and_ratings').doc(productId).get();

        if (doc.exists) {
          final data = doc.data()!;
          final reviews = List.from(data['reviews'] ?? []);

          // Find and update the specific review
          for (int i = 0; i < reviews.length; i++) {
            if (reviews[i]['userId'] == review['userId'] &&
                reviews[i]['createdAt'] == review['createdAt']) {
              reviews[i]['status'] = status;
              reviews[i]['updatedAt'] = FieldValue.serverTimestamp();
              break;
            }
          }

          await _firestore.collection('reviews_and_ratings').doc(productId).update({
            'reviews': reviews,
          });
        }
      }

      _showSuccessMessage('Review $status successfully');
      setState(() {}); // Refresh the list
    } catch (e) {
      _showErrorMessage('Failed to update review: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showDeleteConfirmation(Map<String, dynamic> review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardBackground,
        title: Text(
          'Delete Review',
          style: GoogleFonts.inter(color: textPrimary, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to delete this review? This action cannot be undone.',
          style: GoogleFonts.inter(color: textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: dangerRed,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.inter(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deleteReview(review);
    }
  }

  Future<void> _deleteReview(Map<String, dynamic> review) async {
    try {
      setState(() => _isLoading = true);

      final reviewType = review['type'];
      final reviewId = review['id'];

      if (reviewType == 'brand_reviews' || reviewType == 'brand_ratings') {
        await _firestore.collection(reviewType).doc(reviewId).delete();
      } else if (reviewType == 'product_reviews') {
        final productId = review['productId'];
        final doc = await _firestore.collection('reviews_and_ratings').doc(productId).get();

        if (doc.exists) {
          final data = doc.data()!;
          final reviews = List.from(data['reviews'] ?? []);

          // Remove the specific review
          reviews.removeWhere((r) =>
          r['userId'] == review['userId'] &&
              r['createdAt'] == review['createdAt']);

          await _firestore.collection('reviews_and_ratings').doc(productId).update({
            'reviews': reviews,
          });
        }
      }

      _showSuccessMessage('Review deleted successfully');
      setState(() {}); // Refresh the list
    } catch (e) {
      _showErrorMessage('Failed to delete review: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _exportReviews() {
    _showSuccessMessage('Export functionality will be implemented');
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: lightGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: dangerRed,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
