import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:modistawearsadmin/components/productgrid.dart';

abstract class BaseCategoryPage extends StatefulWidget {
  final String pageTitle;
  final String pageDescription;
  final String productType;
  final IconData pageIcon;
  final String categoryDescription;

  const BaseCategoryPage({
    Key? key,
    required this.pageTitle,
    required this.pageDescription,
    required this.productType,
    required this.pageIcon,
    required this.categoryDescription,
  }) : super(key: key);
}

abstract class BaseCategoryPageState<T extends BaseCategoryPage> extends State<T>
    with TickerProviderStateMixin {

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;

  TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  @override
  void initState() {
    super.initState();
    _initializeAnimations();

    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text.toLowerCase();
      });
    });
  }

  void _initializeAnimations() {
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
            _buildCollapsibleHeader(),
            _buildSearchSection(),
            _buildCategoryInfoSection(),
            Expanded(child: _buildProductGridSection()),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsibleHeader() {
    return AnimatedBuilder(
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
                Icon(widget.pageIcon, color: Colors.white, size: 28),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.pageTitle,
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        widget.pageDescription,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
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
    );
  }

  Widget _buildSearchSection() {
    return Container(
      padding: EdgeInsets.all(24),
      color: Colors.white,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 1000),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: "Search ${widget.pageTitle.toLowerCase()} by product name or ID...",
              prefixIcon: Icon(Icons.search, color: mediumJungleGreen, size: 24),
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
        ),
      ),
    );
  }

  Widget _buildCategoryInfoSection() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: Colors.white,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: mediumJungleGreen.withOpacity(0.1),
          border: Border.all(color: mediumJungleGreen.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: mediumJungleGreen,
              ),
              child: Icon(
                widget.pageIcon,
                color: Colors.white,
                size: 20,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.pageTitle,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: darkJungleGreen,
                    ),
                  ),
                  Text(
                    widget.categoryDescription,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductGridSection() {
    return Container(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available Products',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: darkJungleGreen,
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ProductGrid(
                productType: widget.productType,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _collapseController.dispose();
    searchController.dispose();
    super.dispose();
  }
}
