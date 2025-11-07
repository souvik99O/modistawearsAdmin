import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:modistawearsadmin/pages/addproductpage.dart';
import 'package:modistawearsadmin/pages/bestselleradminpage.dart';
import 'package:modistawearsadmin/pages/mainpage.dart';
import 'package:modistawearsadmin/pages/newarrivalspage.dart';
import 'package:modistawearsadmin/pages/bestsellerspage.dart';
import 'package:modistawearsadmin/pages/displayproductspage.dart';

class ProductOverviewPage extends StatefulWidget {
  const ProductOverviewPage({super.key});

  @override
  State<ProductOverviewPage> createState() => _ProductOverviewPageState();
}

class _ProductOverviewPageState extends State<ProductOverviewPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;

  // Color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  // Statistics data
  int totalProducts = 0;
  int totalSubcategories = 0;
  int newThisWeek = 0;
  bool isLoadingStats = true;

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

    // Fetch statistics
    _fetchStatistics();
  }
  Future<void> _fetchStatistics() async {
    try {
      setState(() {
        isLoadingStats = true;
      });

      // Get total products count using AggregateQuery
      final productsQuery = FirebaseFirestore.instance.collection('products');
      final productsCountQuery = productsQuery.count();
      final productsSnapshot = await productsCountQuery.get();

      // Get total subcategories count using AggregateQuery
      final subcategoriesQuery = FirebaseFirestore.instance.collection('subcategories');
      final subcategoriesCountQuery = subcategoriesQuery.count();
      final subcategoriesSnapshot = await subcategoriesCountQuery.get();

      // Get products added in the last week using AggregateQuery
      final oneWeekAgo = DateTime.now().subtract(Duration(days: 7));
      final newProductsQuery = FirebaseFirestore.instance
          .collection('products')
          .where('createdAt', isGreaterThan: Timestamp.fromDate(oneWeekAgo));
      final newProductsCountQuery = newProductsQuery.count();
      final newProductsSnapshot = await newProductsCountQuery.get();

      setState(() {
        totalProducts = productsSnapshot.count ?? 0;
        totalSubcategories = subcategoriesSnapshot.count ?? 0;
        newThisWeek = newProductsSnapshot.count ?? 0;
        isLoadingStats = false;
      });
    } catch (e) {
      print("Error fetching statistics: $e");
      setState(() {
        isLoadingStats = false;
      });
    }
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
                        Icon(Icons.dashboard_customize, color: Colors.white, size: 28),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Product Management',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Manage your product inventory and categories',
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
                            _fetchStatistics(); // Refresh stats
                          },
                          icon: Icon(Icons.refresh, color: Colors.white),
                          tooltip: "Refresh Statistics",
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

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Statistics Cards
                    _buildStatisticsCards(),
                    SizedBox(height: 32),

                    // Product Categories Section
                    _buildCategoriesSection(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Overview Statistics',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: darkJungleGreen,
              ),
            ),
            if (isLoadingStats)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: mediumJungleGreen,
                ),
              ),
          ],
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                "Total Products",
                isLoadingStats ? "..." : totalProducts.toString(),
                Icons.inventory_2,
                "From products collection",
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                "Categories",
                "4", // Fixed as you mentioned
                Icons.category,
                "Active categories",
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                "Sub Categories",
                isLoadingStats ? "..." : totalSubcategories.toString(),
                Icons.folder,
                "From subcategories collection",
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                "New This Week",
                isLoadingStats ? "..." : newThisWeek.toString(),
                Icons.new_releases,
                "Recently added",
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, String subtitle) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: mediumJungleGreen.withOpacity(0.1),
                ),
                child: Icon(icon, color: mediumJungleGreen, size: 20),
              ),
              if (!isLoadingStats && value != "4") // Don't show trend for fixed categories
                Icon(Icons.trending_up, color: Colors.green, size: 16),
            ],
          ),
          SizedBox(height: 16),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: darkJungleGreen,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Management Actions',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: darkJungleGreen,
          ),
        ),
        SizedBox(height: 16),
        _buildCategoriesGrid(context),
      ],
    );
  }

  Widget _buildCategoriesGrid(BuildContext context) {
    final categories = [
      {
        'title': 'Add Products',
        'icon': Icons.add_box,
        'destination': addproductpage(),
        'description': 'Add new products to inventory',
      },
      {
        'title': 'New Arrivals',
        'icon': Icons.new_releases,
        'destination': addnewarrivals(),
        'description': 'Latest product additions',
      },
      {
        'title': 'Best Sellers',
        'icon': Icons.trending_up,
        'destination': addbestsellers(),
        'description': 'Top performing products',
      },
      {
        'title': 'Display Products',
        'icon': Icons.visibility,
        'destination': PlaceholderPage("BHAG JAA YAHA SE"),
        'description': 'Manage product display',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.5,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return _buildProfessionalNavigationCard(
          context,
          title: category['title'] as String,
          icon: category['icon'] as IconData,
          destination: category['destination'] as Widget,
          description: category['description'] as String,
        );
      },
    );
  }

  Widget _buildProfessionalNavigationCard(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Widget destination,
        required String description,
      }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => destination),
        );
      },
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mediumJungleGreen.withOpacity(0.1),
              ),
              child: Icon(
                icon,
                size: 24,
                color: mediumJungleGreen,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: darkJungleGreen,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey[400],
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _collapseController.dispose();
    super.dispose();
  }
}
