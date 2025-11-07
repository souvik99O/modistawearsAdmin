import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:modistawearsadmin/components/animatedbutton.dart';
import 'package:modistawearsadmin/pages/AddCouponAdminPage.dart';
import 'package:modistawearsadmin/pages/AddThemePage.dart';
import 'package:modistawearsadmin/pages/AdminReviewsPage.dart';
import 'package:modistawearsadmin/pages/DashboardPage.dart';
import 'package:modistawearsadmin/pages/Loginpage.dart';
import 'package:modistawearsadmin/pages/ManageThemePage.dart';
import 'package:modistawearsadmin/pages/addSubcategory.dart';
import 'package:modistawearsadmin/pages/bestselleradminpage.dart';
import 'package:modistawearsadmin/pages/bestsellerspage.dart';
import 'package:modistawearsadmin/pages/bulkadd.dart';
import 'package:modistawearsadmin/pages/differentTypesOfProducts.dart';
import 'package:modistawearsadmin/pages/joggerspage.dart';
import 'package:modistawearsadmin/pages/managecoupons.dart';
import 'package:modistawearsadmin/pages/newarrivalsadminpage.dart';
import 'package:modistawearsadmin/pages/newarrivalspage.dart';
import 'package:modistawearsadmin/pages/ordermanagementpage.dart';
import 'package:modistawearsadmin/pages/productspage.dart';
import 'package:modistawearsadmin/pages/shirtspage.dart';
import 'package:modistawearsadmin/pages/shortspage.dart';
import 'package:modistawearsadmin/pages/tshirtspage.dart';
import 'package:modistawearsadmin/pages/ManageSubcategoriesPage.dart';
import 'package:modistawearsadmin/pages/liveorders.dart';
import 'addproductpage.dart';
import 'customerpage.dart';

class mainpage extends StatefulWidget {
  @override
  State<mainpage> createState() => _mainpage();
}

class _mainpage extends State<mainpage> with TickerProviderStateMixin {
  late AnimationController _sidebarAnimationController;
  late Animation<double> _sidebarAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  // Collapsible state
  bool isCollapsed = false;
  double collapsedWidth = 100;
  double expandedWidth = 260;

  // Color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  // Placeholder pages for all sections
  List pages = [
    DashboardPage(),                    // 0 - Dashboard
    ProductOverviewPage(),              // 1 - Add Products
    AllCategoriesPage(),                     // 2 - All Products
    tshirtspage(),                      // 3 - Couple Products
    joggerspage(),                      // 4 - Traveller Products
    shirtspage(),                       // 5 - GenZ Products
    shortspage(),                       // 6 - HealthFreak Products
    OrderManagementPage(),              // 7 - All Orders
    liveorders(),                       // 8 - Live Orders
    PlaceholderPage("Order History"),   // 9 - Order History
    PlaceholderPage("Category Overview"), // 10 - Category Overview
    customerpage(),                     // 11 - Customer Details
    PlaceholderPage("Send Notifications"), // 12 - Send Notifications
    PlaceholderPage("Customer Analytics"), // 13 - Customer Analytics
    PlaceholderPage("Add Review"),      // 14 - Add Review
    AdminReviewsPage(),  // 15 - Manage Reviews
    PlaceholderPage("Review Analytics"), // 16 - Review Analytics
    PlaceholderPage("Customer Queries"), // 17 - Customer Queries
    PlaceholderPage("Support Tickets"), // 18 - Support Tickets
    PlaceholderPage("Live Chat"),       // 19 - Live Chat
    AddThemePage(),                     // 20 - Add Theme
    AddCouponPage(),                    // 21 - Add Coupon
    ManageThemesPage(),                 // 22 - Manage Themes
    CouponsManagementAdminPage(),       // 23 - Manage Coupons
    PlaceholderPage("Settings"),        // 24 - Settings
    PlaceholderPage("Security Settings"), // 25 - Security Settings
    addSubategory(),                      //26 add subcategory
    ManageSubcategoriesPage(),            //27 manage subcategory
    bulkadd(),
    NewArrivalsAdminPage(),
    BestSellersAdminPage(),
  ];

  int selectedIndex = 0;

  // Updated selection tracking
  Map<String, bool> selections = {
    // Main
    'home': true,

    // Product Management
    'add_products': false,
    'bulk_products': false,
    'new_Arrivals': false,
    'best_Seller': false,
    'all_products': false,
    'couple_products': false,
    'traveller_products': false,
    'genz_products': false,
    'healthfreak_products': false,

    // Order Management
    'all_orders': false,
    'live_orders': false,
    'order_history': false,

    // Subcategories & Categories
    'add_subcategory': false,
    'manage_subcategories': false,
    'category_overview': false,

    // Customer Management
    'customer_details': false,
    'send_notifications': false,
    'customer_analytics': false,

    // Reviews Management
    'add_review': false,
    'manage_reviews': false,
    'review_analytics': false,

    // Queries Management
    'customer_queries': false,
    'support_tickets': false,
    'live_chat': false,

    // Theme & Coupons
    'add_theme': false,
    'add_coupon': false,
    'manage_themes': false,
    'manage_coupons': false,

    // Settings
    'settings': false,
    'security': false,
  };

  @override
  void initState() {
    super.initState();
    _sidebarAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _sidebarAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _sidebarAnimationController, curve: Curves.easeInOut),
    );
    _sidebarAnimationController.forward();

    // Collapse animation controller
    _collapseController = AnimationController(
      duration: Duration(milliseconds: 300),
      animationBehavior: AnimationBehavior.preserve,
      vsync: this,
    );
    _collapseAnimation = Tween<double>(begin: expandedWidth, end: collapsedWidth).animate(
      CurvedAnimation(parent: _collapseController, curve: Curves.easeInOut,reverseCurve: Curves.easeInOut),
    );
  }

  void _updateSelection(String key, int index) {
    setState(() {
      selections.updateAll((k, v) => false);
      selections[key] = true;
      selectedIndex = index;
    });
  }

  void _toggleSidebar() {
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
      body: Row(
        children: [
          // Professional Collapsible Sidebar
          _buildProfessionalSidebar(),

          // Main Content Area
          Expanded(
            child: Container(
              margin: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: pages[selectedIndex],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalSidebar() {
    return FadeTransition(
      opacity: _sidebarAnimation,
      child: AnimatedBuilder(
        animation: _collapseAnimation,
        builder: (context, child) {
          return Container(
            width: _collapseAnimation.value,
            decoration: BoxDecoration(
              color: darkJungleGreen,
              border: Border(right: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Column(
              children: [
                // Professional Header
                Container(
                  padding: EdgeInsets.all(isCollapsed ? 12 : 20),
                  decoration: BoxDecoration(
                    color: lightJungleGreen,
                    border: Border(bottom: BorderSide(color: Colors.grey.shade600)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                        ),
                        child: Icon(Icons.admin_panel_settings, color: Colors.white, size: 20),
                      ),
                      if (!isCollapsed) ...[
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Modista Wears',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Admin Panel',
                                style: GoogleFonts.inter(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      IconButton(
                        onPressed: _toggleSidebar,
                        icon: Icon(
                          isCollapsed ? Icons.menu : Icons.menu_open,
                          color: Colors.white,
                          size: 20,
                        ),
                        padding: EdgeInsets.all(4),
                        constraints: BoxConstraints(minWidth: 32, minHeight: 32),
                      ),
                    ],
                  ),
                ),

                // Navigation Menu
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    children: [
                      if (!isCollapsed) ...[
                        _buildMenuSection("MAIN", [
                          _buildProfessionalMenuItem(
                            icon: Icons.dashboard,
                            title: 'Dashboard',
                            isSelected: selections['home']!,
                            onTap: () => _updateSelection('home', 0),
                          ),
                        ]),

                        _buildMenuSection("PRODUCTS", [
                          _buildProfessionalMenuItem(
                            icon: Icons.add_box,
                            title: 'Add Products',
                            isSelected: selections['add_products']!,
                            onTap: () => _updateSelection('add_products', 1),
                          ),
                          _buildProfessionalMenuItem(
                            icon: Icons.upload_file,
                            title: 'Bulk Products',
                            isSelected: selections['bulk_products']!,
                            onTap: () => _updateSelection('bulk_products', 28),
                          ),
                          _buildProfessionalMenuItem(
                            icon: Icons.new_label,
                            title: 'New Arrivals',
                            isSelected: selections['new_Arrivals']!,
                            onTap: () => _updateSelection('new_Arrivals', 29),
                          ),
                          _buildProfessionalMenuItem(
                            icon: Icons.star,
                            title: 'Best Sellers',
                            isSelected: selections['best_Seller']!,
                            onTap: () => _updateSelection('best_Seller', 30),
                          ),
                          _buildProductsExpansionTile(),
                        ]),

                        _buildMenuSection("ORDERS", [
                          _buildProfessionalMenuItem(
                            icon: Icons.shopping_cart,
                            title: 'All Orders',
                            isSelected: selections['all_orders']!,
                            onTap: () => _updateSelection('all_orders', 7),
                          ),
                          _buildProfessionalMenuItem(
                            icon: Icons.local_shipping,
                            title: 'Live Orders',
                            isSelected: selections['live_orders']!,
                            onTap: () => _updateSelection('live_orders', 8),
                          ),
                          _buildProfessionalMenuItem(
                            icon: Icons.history,
                            title: 'Order History',
                            isSelected: selections['order_history']!,
                            onTap: () => _updateSelection('order_history', 9),
                          ),
                        ]),

                        _buildMenuSection("CUSTOMERS", [
                          _buildProfessionalMenuItem(
                            icon: Icons.people,
                            title: 'Customer Details',
                            isSelected: selections['customer_details']!,
                            onTap: () => _updateSelection('customer_details', 11),
                          ),
                        ]),

                          _buildProfessionalMenuItem(
                            icon: Icons.notifications,
                            title: 'Send Notifications',
                            isSelected: selections['send_notifications']!,
                            onTap: () => _updateSelection('send_notifications', 12),
                          ),

                        _buildProfessionalMenuItem(
                          icon: Icons.reviews,
                          title: 'Manage Reviews',
                          isSelected: selections['manage_reviews']!,
                          onTap: () => _updateSelection('manage_reviews', 15),
                        ),




                        _buildMenuSection("SUBCATEGORY", [
                          _buildProfessionalMenuItem(
                            icon: Icons.add_box,
                            title: 'Add a Subcategory',
                            isSelected: selections['add_subcategory']!,
                            onTap: () => _updateSelection('add_subcategory', 26),
                          ),
                          _buildProfessionalMenuItem(
                            icon: Icons.upload_file,
                            title: 'Mnage Existing Subcategories',
                            isSelected: selections['manage_subcategories']!,
                            onTap: () => _updateSelection('manage_subcategory', 27),
                          )]),















                        _buildMenuSection("SETTINGS", [
                          _buildProfessionalMenuItem(
                            icon: Icons.palette,
                            title: 'Add Themes',
                            isSelected: selections['add_theme']!,
                            onTap: () => _updateSelection('add_theme', 20),
                          ),

                          _buildProfessionalMenuItem(
                            icon: Icons.edit_note_sharp,
                            title: 'Manage Themes',
                            isSelected: selections['manage_themes']!,
                            onTap: () => _updateSelection('manage_themes', 22),
                          ),


                          _buildProfessionalMenuItem(
                            icon: Icons.local_offer,
                            title: 'Add Coupons',
                            isSelected: selections['add_coupon']!,
                            onTap: () => _updateSelection('add_coupon', 21),
                          ),


                          _buildProfessionalMenuItem(
                            icon: Icons.edit_attributes_rounded,
                            title: 'Manage Coupons',
                            isSelected: selections['manage_coupons']!,
                            onTap: () => _updateSelection('manage_coupon', 23),
                          ),



                        ]),
                      ] else ...[
                        // Collapsed menu items (icons only)
                        _buildCollapsedMenuItem(Icons.dashboard, 'Dashboard', selections['home']!, () => _updateSelection('home', 0)),
                        _buildCollapsedMenuItem(Icons.add_box, 'Add Products', selections['add_products']!, () => _updateSelection('add_products', 1)),
                        _buildCollapsedMenuItem(Icons.inventory_2, 'All Products', selections['all_products']!, () => _updateSelection('all_products', 2)),
                        _buildCollapsedMenuItem(Icons.shopping_cart, 'All Orders', selections['all_orders']!, () => _updateSelection('all_orders', 7)),
                        _buildCollapsedMenuItem(Icons.people, 'Customers', selections['customer_details']!, () => _updateSelection('customer_details', 11)),
                        _buildCollapsedMenuItem(Icons.palette, 'Themes', selections['add_theme']!, () => _updateSelection('add_theme', 20)),
                        _buildCollapsedMenuItem(Icons.local_offer, 'Coupons', selections['add_coupon']!, () => _updateSelection('add_coupon', 21)),
                      ],
                    ],
                  ),
                ),

                // Logout Section
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: Colors.grey.shade600)),
                  ),
                  child: isCollapsed
                      ? _buildCollapsedMenuItem(Icons.logout, 'Logout', false, _showLogoutDialog, isLogout: true)
                      : _buildProfessionalMenuItem(
                    icon: Icons.logout,
                    title: 'Logout',
                    isSelected: false,
                    isLogout: true,
                    onTap: _showLogoutDialog,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCollapsedMenuItem(IconData icon, String tooltip, bool isSelected, VoidCallback onTap, {bool isLogout = false}) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? mediumJungleGreen.withOpacity(0.3) : Colors.transparent,
                border: isSelected ? Border.all(color: mediumJungleGreen.withOpacity(0.5)) : null,
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: 20,
                  color: isLogout
                      ? Colors.red.shade300
                      : isSelected
                      ? Colors.white
                      : Colors.grey[400],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductsExpansionTile() {
    bool isAnyProductSelected = selections['all_products']! ||
        selections['couple_products']! ||
        selections['traveller_products']! ||
        selections['genz_products']! ||
        selections['healthfreak_products']!;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          childrenPadding: EdgeInsets.only(left: 8),
          leading: Icon(
            Icons.inventory_2,
            size: 18,
            color: isAnyProductSelected ? Colors.white : Colors.grey[400],
          ),
          title: Text(
            'All Products',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: isAnyProductSelected ? FontWeight.w500 : FontWeight.w400,
              color: isAnyProductSelected ? Colors.white : Colors.grey[300],
            ),
          ),
          trailing: Icon(
            Icons.expand_more,
            color: isAnyProductSelected ? Colors.white : Colors.grey[400],
            size: 18,
          ),
          backgroundColor: isAnyProductSelected ? mediumJungleGreen.withOpacity(0.3) : Colors.transparent,
          collapsedBackgroundColor: isAnyProductSelected ? mediumJungleGreen.withOpacity(0.3) : Colors.transparent,
          children: [
            _buildSubMenuItem(
              icon: Icons.view_list,
              title: 'View All Products',
              isSelected: selections['all_products']!,
              onTap: () => _updateSelection('all_products', 2),
            ),
            _buildSubMenuItem(
              icon: Icons.favorite,
              title: 'Couple Products',
              isSelected: selections['couple_products']!,
              onTap: () => _updateSelection('couple_products', 3),
            ),
            _buildSubMenuItem(
              icon: Icons.flight,
              title: 'Traveller Products',
              isSelected: selections['traveller_products']!,
              onTap: () => _updateSelection('traveller_products', 4),
            ),
            _buildSubMenuItem(
              icon: Icons.trending_up,
              title: 'GenZ Products',
              isSelected: selections['genz_products']!,
              onTap: () => _updateSelection('genz_products', 5),
            ),
            _buildSubMenuItem(
              icon: Icons.fitness_center,
              title: 'HealthFreak Products',
              isSelected: selections['healthfreak_products']!,
              onTap: () => _updateSelection('healthfreak_products', 6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubMenuItem({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? mediumJungleGreen.withOpacity(0.5) : Colors.transparent,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 14,
                  color: isSelected ? Colors.white : Colors.grey[400],
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                      color: isSelected ? Colors.white : Colors.grey[300],
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 3,
                    height: 3,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey[500],
              letterSpacing: 1.0,
            ),
          ),
        ),
        ...items,
        SizedBox(height: 8),
      ],
    );
  }

  Widget _buildProfessionalMenuItem({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? mediumJungleGreen.withOpacity(0.3) : Colors.transparent,
              border: isSelected ? Border.all(color: mediumJungleGreen.withOpacity(0.5)) : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isLogout
                      ? Colors.red.shade300
                      : isSelected
                      ? Colors.white
                      : Colors.grey[400],
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                      color: isLogout
                          ? Colors.red.shade300
                          : isSelected
                          ? Colors.white
                          : Colors.grey[300],
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          child: Container(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.logout, color: Colors.red.shade600, size: 32),
                ),
                SizedBox(height: 16),
                Text(
                  "Confirm Logout",
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Are you sure you want to logout from the admin panel?",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        child: Text("Cancel"),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          try {
                            await FirebaseAuth.instance.signOut();
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => Loginpage()),
                            );
                          } on FirebaseAuthException catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.message!)),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        child: Text("Logout", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _sidebarAnimationController.dispose();
    _collapseController.dispose();
    super.dispose();
  }
}

// Placeholder page widget for sections not yet implemented
class PlaceholderPage extends StatelessWidget {
  final String title;

  const PlaceholderPage(this.title, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
              ),
              child: Icon(
                Icons.construction,
                size: 64,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 24),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "This section is under development",
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("$title functionality coming soon!"),
                    backgroundColor: Colors.grey.shade700,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade700,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: Text("Learn More"),
            ),
          ],
        ),
      ),
    );
  }
}
