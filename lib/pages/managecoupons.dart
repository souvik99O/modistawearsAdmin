import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:modistawearsadmin/pages/AddCouponAdminPage.dart';

class CouponsManagementAdminPage extends StatefulWidget {
  const CouponsManagementAdminPage({super.key});

  @override
  State<CouponsManagementAdminPage> createState() => _CouponsManagementAdminPageState();
}

class _CouponsManagementAdminPageState extends State<CouponsManagementAdminPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  TextEditingController searchController = TextEditingController();
  String searchQuery = "";
  String selectedFilter = "all"; // all, active, inactive, expired

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    _collapseController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _collapseAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _collapseController, curve: Curves.easeInOut),
    );

    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text.toLowerCase();
      });
    });
  }

  void _toggleCollapse() {
    setState(() {
      isCollapsed = !isCollapsed;
      if (isCollapsed) {
        _collapseController.forward();
      } else {
        _collapseController.reverse();
      }
    });
  }

  // Function to filter coupons based on search query and filter
  List<QueryDocumentSnapshot> filterCoupons(List<QueryDocumentSnapshot> coupons) {
    List<QueryDocumentSnapshot> filtered = coupons;

    // Apply search filter
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((coupon) {
        final data = coupon.data() as Map<String, dynamic>;
        final name = (data['couponName'] ?? '').toString().toLowerCase();
        final code = (data['couponCode'] ?? '').toString().toLowerCase();
        return name.contains(searchQuery) || code.contains(searchQuery);
      }).toList();
    }

    // Apply status filter
    if (selectedFilter != "all") {
      filtered = filtered.where((coupon) {
        final data = coupon.data() as Map<String, dynamic>;
        final isActive = data['isActive'] ?? false;
        final endDate = (data['endDate'] as Timestamp?)?.toDate();
        final now = DateTime.now();

        switch (selectedFilter) {
          case "active":
            return isActive && (endDate == null || endDate.isAfter(now));
          case "inactive":
            return !isActive;
          case "expired":
            return endDate != null && endDate.isBefore(now);
          default:
            return true;
        }
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            // Collapsible Header Section
            AnimatedBuilder(
              animation: _collapseAnimation,
              builder: (context, child) {
                return Container(
                  height: (1 - _collapseAnimation.value) * 120,
                  padding: EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: (1 - _collapseAnimation.value) * 16,
                  ),
                  decoration: BoxDecoration(
                    color: darkJungleGreen,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Opacity(
                    opacity: 1 - _collapseAnimation.value,
                    child: Row(
                      children: [
                        Icon(Icons.local_offer, color: Colors.white, size: 28),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Coupons Management',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Manage promotional coupons',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {});
                          },
                          icon: Icon(Icons.refresh, color: Colors.white),
                          tooltip: "Refresh Coupons",
                        ),
                        IconButton(
                          onPressed: _toggleCollapse,
                          icon: Icon(
                            isCollapsed ? Icons.expand_more : Icons.expand_less,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // Search and Filter Bar
            Container(
              padding: EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: "Search coupons by name or code...",
                      prefixIcon: Icon(Icons.search, color: mediumJungleGreen),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: mediumJungleGreen),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: darkJungleGreen, width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.all(16),
                    ),
                    style: GoogleFonts.inter(fontSize: 16),
                  ),

                  SizedBox(height: 16),

                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip("All", "all"),
                        SizedBox(width: 8),
                        _buildFilterChip("Active", "active"),
                        SizedBox(width: 8),
                        _buildFilterChip("Inactive", "inactive"),
                        SizedBox(width: 8),
                        _buildFilterChip("Expired", "expired"),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Coupons List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("coupons")
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: darkJungleGreen, strokeWidth: 2),
                          SizedBox(height: 16),
                          Text(
                            "Loading coupons...",
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.local_offer_outlined, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            "No coupons found",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Create your first promotional coupon",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Filter coupons based on search query and filter
                  List<QueryDocumentSnapshot> filteredCoupons = filterCoupons(snapshot.data!.docs);

                  if (filteredCoupons.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            "No coupons match your criteria",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      // Results count
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        color: Colors.grey.shade50,
                        child: Text(
                          "${filteredCoupons.length} coupon(s) found",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: darkJungleGreen,
                          ),
                        ),
                      ),

                      // Coupons list
                      Expanded(
                        child: ListView.builder(
                          padding: EdgeInsets.all(24),
                          itemCount: filteredCoupons.length,
                          itemBuilder: (context, index) => Padding(
                            padding: EdgeInsets.only(bottom: 16),
                            child: _buildCouponCard(filteredCoupons[index]),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddCouponPage(),
            ),
          );
        },
        backgroundColor: mediumJungleGreen,
        foregroundColor: Colors.white,
        icon: Icon(Icons.add),
        label: Text(
          'Add Coupon',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    bool isSelected = selectedFilter == value;
    return FilterChip(
      label: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: isSelected ? Colors.white : mediumJungleGreen,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          selectedFilter = value;
        });
      },
      backgroundColor: Colors.grey.shade100,
      selectedColor: mediumJungleGreen,
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(
          color: isSelected ? mediumJungleGreen : Colors.grey.shade300,
        ),
      ),
    );
  }

  Widget _buildCouponCard(QueryDocumentSnapshot coupon) {
    final data = coupon.data() as Map<String, dynamic>;
    final couponName = data['couponName'] ?? '';
    final couponCode = data['couponCode'] ?? '';
    final description = data['description'] ?? '';
    final isActive = data['isActive'] ?? false;
    final usageCount = data['currentUsageCount'] ?? 0;
    final startDate = (data['startDate'] as Timestamp?)?.toDate();
    final endDate = (data['endDate'] as Timestamp?)?.toDate();
    final lightImageUrl = (data['lightThemeImages'] as List?)?.isNotEmpty == true
        ? data['lightThemeImages'][0] : '';

    // Determine coupon status
    final now = DateTime.now();
    String status = 'Active';
    Color statusColor = Colors.green;

    if (!isActive) {
      status = 'Inactive';
      statusColor = Colors.grey;
    } else if (endDate != null && endDate.isBefore(now)) {
      status = 'Expired';
      statusColor = Colors.red;
    } else if (startDate != null && startDate.isAfter(now)) {
      status = 'Scheduled';
      statusColor = Colors.orange;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // Coupon Header with Image
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: darkJungleGreen,
            ),
            child: Stack(
              children: [
                if (lightImageUrl.isNotEmpty)
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    child: Image.network(
                      lightImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildDefaultCouponHeader(couponCode);
                      },
                    ),
                  )
                else
                  _buildDefaultCouponHeader(couponCode),

                // Status Badge
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor,
                    ),
                    child: Text(
                      status,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Coupon Details
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and Code
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            couponName,
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: darkJungleGreen,
                            ),
                          ),
                          SizedBox(height: 4),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: mediumJungleGreen.withOpacity(0.1),
                              border: Border.all(color: mediumJungleGreen.withOpacity(0.3)),
                            ),
                            child: Text(
                              couponCode,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: mediumJungleGreen,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Usage Count
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$usageCount',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: mediumJungleGreen,
                            ),
                          ),
                          Text(
                            'Uses',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12),

                // Description
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 16),

                // Dates
                Row(
                  children: [
                    Expanded(
                      child: _buildDateInfo(
                        'Start Date',
                        startDate,
                        Icons.play_arrow,
                        Colors.green,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: _buildDateInfo(
                        'End Date',
                        endDate,
                        Icons.stop,
                        Colors.red,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _viewCouponDetails(coupon),
                        icon: Icon(Icons.visibility, size: 18),
                        label: Text('View'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: mediumJungleGreen,
                          side: BorderSide(color: mediumJungleGreen),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editCoupon(coupon),
                        icon: Icon(Icons.edit, size: 18),
                        label: Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.orange.shade700,
                          side: BorderSide(color: Colors.orange.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _toggleCouponStatus(coupon),
                        icon: Icon(
                          isActive ? Icons.pause : Icons.play_arrow,
                          size: 18,
                        ),
                        label: Text(isActive ? 'Disable' : 'Enable'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isActive ? Colors.red.shade700 : Colors.green.shade700,
                          side: BorderSide(
                            color: isActive ? Colors.red.shade300 : Colors.green.shade300,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _deleteCoupon(coupon),
                      icon: Icon(Icons.delete_outline, color: Colors.red),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultCouponHeader(String couponCode) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [darkJungleGreen, lightJungleGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_offer, color: Colors.white, size: 32),
            SizedBox(height: 8),
            Text(
              couponCode,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateInfo(String label, DateTime? date, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text(
            date != null ? DateFormat('MMM dd, yyyy').format(date) : 'Not set',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: darkJungleGreen,
            ),
          ),
        ],
      ),
    );
  }

  void _viewCouponDetails(QueryDocumentSnapshot coupon) {
    final data = coupon.data() as Map<String, dynamic>;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        title: Row(
          children: [
            Icon(Icons.local_offer, color: mediumJungleGreen),
            SizedBox(width: 8),
            Text(
              'Coupon Details',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Name', data['couponName'] ?? ''),
              _buildDetailRow('Code', data['couponCode'] ?? ''),
              _buildDetailRow('Description', data['description'] ?? ''),
              _buildDetailRow('Terms & Conditions', data['termsAndConditions'] ?? ''),
              _buildDetailRow('Usage Count', '${data['currentUsageCount'] ?? 0}'),
              _buildDetailRow('Status', data['isActive'] ? 'Active' : 'Inactive'),
              if (data['startDate'] != null)
                _buildDetailRow(
                  'Start Date',
                  DateFormat('MMM dd, yyyy').format((data['startDate'] as Timestamp).toDate()),
                ),
              if (data['endDate'] != null)
                _buildDetailRow(
                  'End Date',
                  DateFormat('MMM dd, yyyy').format((data['endDate'] as Timestamp).toDate()),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: darkJungleGreen,
            ),
          ),
        ],
      ),
    );
  }

  void _editCoupon(QueryDocumentSnapshot coupon) {
    // Navigate to edit coupon page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditCouponAdminPage(couponDoc: coupon),
      ),
    );
  }

  void _toggleCouponStatus(QueryDocumentSnapshot coupon) async {
    final data = coupon.data() as Map<String, dynamic>;
    final isActive = data['isActive'] ?? false;

    try {
      await FirebaseFirestore.instance
          .collection('coupons')
          .doc(coupon.id)
          .update({'isActive': !isActive});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isActive ? 'Coupon disabled successfully' : 'Coupon enabled successfully',
          ),
          backgroundColor: mediumJungleGreen,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating coupon: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _deleteCoupon(QueryDocumentSnapshot coupon) {
    final data = coupon.data() as Map<String, dynamic>;
    final couponName = data['couponName'] ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text(
              'Delete Coupon',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "$couponName"? This action cannot be undone.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.inter()),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _performDeleteCoupon(coupon);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: Text('Delete', style: GoogleFonts.inter(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _performDeleteCoupon(QueryDocumentSnapshot coupon) async {
    try {
      final data = coupon.data() as Map<String, dynamic>;

      // Delete images from storage
      if (data['darkThemeImages'] != null) {
        List<String> darkImages = List<String>.from(data['darkThemeImages']);
        for (String imageUrl in darkImages) {
          try {
            await FirebaseStorage.instance.refFromURL(imageUrl).delete();
          } catch (e) {
            print("Error deleting dark theme image: $e");
          }
        }
      }
      if (data['lightThemeImages'] != null) {
        List<String> lightImages = List<String>.from(data['lightThemeImages']);
        for (String imageUrl in lightImages) {
          try {
            await FirebaseStorage.instance.refFromURL(imageUrl).delete();
          } catch (e) {
            print("Error deleting light theme image: $e");
          }
        }
      }

      // Delete coupon document
      await FirebaseFirestore.instance.collection('coupons').doc(coupon.id).delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Coupon deleted successfully'),
          backgroundColor: mediumJungleGreen,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting coupon: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _collapseController.dispose();
    searchController.dispose();
    super.dispose();
  }
}

// Placeholder for EditCouponAdminPage
class EditCouponAdminPage extends StatelessWidget {
  final QueryDocumentSnapshot couponDoc;

  const EditCouponAdminPage({super.key, required this.couponDoc});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Color(0xFF1A2421),
        foregroundColor: Colors.white,
        title: Text('Edit Coupon', style: GoogleFonts.inter()),
      ),
      body: Center(
        child: Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.construction, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Edit Coupon Page',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A2421),
                ),
              ),
              SizedBox(height: 8),
              Text(
                'This functionality is under development',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
