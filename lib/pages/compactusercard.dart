import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CompactUserCard extends StatelessWidget {
  final Map<String, dynamic> user;

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  CompactUserCard({Key? key, required this.user}) : super(key: key);

  IconData getGenderIcon(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'male':
        return Icons.male;
      case 'female':
        return Icons.female;
      default:
        return Icons.person;
    }
  }

  Color getGenderColor(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'male':
        return Colors.blue;
      case 'female':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: user['role'] == 'admin' ? Colors.orange.shade100 : mediumJungleGreen.withOpacity(0.1),
          ),
          child: Icon(
            Icons.person,
            color: user['role'] == 'admin' ? Colors.orange : mediumJungleGreen,
            size: 24,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                user['name'] ?? 'Unknown User',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: darkJungleGreen,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Gender Icon
            Icon(
              getGenderIcon(user['gender']),
              color: getGenderColor(user['gender']),
              size: 20,
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              "ID: ${user['userID'] ?? 'N/A'}",
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 2),
            Text(
              user['email'] ?? 'No email',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Role Badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: user['role'] == 'admin' ? Colors.orange : mediumJungleGreen,
              ),
              child: Text(
                (user['role'] ?? 'user').toUpperCase(),
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
        onTap: () {
          // Navigate to detailed user page
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => UserDetailPage(user: user),
            ),
          );
        },
      ),
    );
  }
}

class UserDetailPage extends StatefulWidget {
  final Map<String, dynamic> user;

  const UserDetailPage({Key? key, required this.user}) : super(key: key);

  @override
  State<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends State<UserDetailPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;
  int selectedTabIndex = 0; // 0: Details, 1: Cart, 2: Wishlist

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  // Store fetched product data
  Map<String, Map<String, dynamic>> productCache = {};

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

    // Pre-fetch product data
    _fetchProductData();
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

  // Fetch product details for cart and wishlist items
  Future<void> _fetchProductData() async {
    try {
      List cart = widget.user['cart'] ?? [];
      List wishlist = widget.user['wishlist'] ?? [];

      Set<String> productIds = {};

      // Collect all product IDs
      for (var item in cart) {
        String productId = '';
        if (item is String) {
          productId = item;
        } else if (item is Map && item['prodid'] != null) {
          productId = item['prodid'].toString();
        }
        if (productId.isNotEmpty) {
          productIds.add(productId);
        }
      }

      for (var item in wishlist) {
        String productId = '';
        if (item is String) {
          productId = item;
        } else if (item is Map && item['prodid'] != null) {
          productId = item['prodid'].toString();
        }
        if (productId.isNotEmpty) {
          productIds.add(productId);
        }
      }

      // Fetch product details from Firestore
      for (String productId in productIds) {
        try {
          QuerySnapshot querySnapshot = await FirebaseFirestore.instance
              .collection('products')
              .where('productid', isEqualTo: productId)
              .limit(1)
              .get();

          if (querySnapshot.docs.isNotEmpty) {
            Map<String, dynamic> productData = querySnapshot.docs.first.data() as Map<String, dynamic>;
            productCache[productId] = productData;
          }
        } catch (e) {
          print('Error fetching product $productId: $e');
        }
      }

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Error fetching product data: $e');
    }
  }

  String formatDate(dynamic timestamp) {
    if (timestamp == null) return 'Not available';

    try {
      if (timestamp is Timestamp) {
        return "${timestamp.toDate().day}/${timestamp.toDate().month}/${timestamp.toDate().year}";
      } else if (timestamp is String) {
        return timestamp;
      }
      return 'Invalid date';
    } catch (e) {
      return 'Invalid date';
    }
  }

  String formatLastUpdated(dynamic timestamp) {
    if (timestamp == null) return 'Never';

    try {
      if (timestamp is Timestamp) {
        DateTime date = timestamp.toDate();
        Duration difference = DateTime.now().difference(date);

        if (difference.inDays > 0) {
          return '${difference.inDays} days ago';
        } else if (difference.inHours > 0) {
          return '${difference.inHours} hours ago';
        } else if (difference.inMinutes > 0) {
          return '${difference.inMinutes} minutes ago';
        } else {
          return 'Just now';
        }
      }
      return 'Unknown';
    } catch (e) {
      return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    List cart = widget.user['cart'] ?? [];
    List wishlist = widget.user['wishlist'] ?? [];
    Map address = widget.user['address'] ?? {};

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
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        SizedBox(width: 16),
                        Icon(Icons.person, color: Colors.white, size: 28),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                widget.user['name'] ?? 'User Details',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Customer Information',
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
            ),

            // Tab Navigation
            Container(
              color: Colors.white,
              child: Row(
                children: [
                  _buildTabButton("Details", 0, Icons.person_outline),
                  _buildTabButton("Cart (${cart.length})", 1, Icons.shopping_cart_outlined),
                  _buildTabButton("Wishlist (${wishlist.length})", 2, Icons.favorite_outline),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: _buildTabContent(cart, wishlist, address),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String title, int index, IconData icon) {
    bool isSelected = selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTabIndex = index;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? mediumJungleGreen : Colors.white,
            border: Border(
              bottom: BorderSide(
                color: isSelected ? mediumJungleGreen : Colors.grey.shade300,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey[600],
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.white : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(List cart, List wishlist, Map address) {
    switch (selectedTabIndex) {
      case 0:
        return _buildDetailsTab(address);
      case 1:
        return _buildCartTab(cart);
      case 2:
        return _buildWishlistTab(wishlist);
      default:
        return _buildDetailsTab(address);
    }
  }

  Widget _buildDetailsTab(Map address) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: mediumJungleGreen,
                    ),
                    child: Icon(Icons.person, color: Colors.white, size: 32),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user['name'] ?? 'Unknown User',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: darkJungleGreen,
                          ),
                        ),
                        SizedBox(height: 4),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: widget.user['role'] == 'admin' ? Colors.orange : mediumJungleGreen,
                          ),
                          child: Text(
                            (widget.user['role'] ?? 'user').toUpperCase(),
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 24),

              // User Details
              _buildDetailRow("User ID", widget.user['userID'] ?? 'N/A', Icons.fingerprint),
              _buildDetailRow("Email", widget.user['email'] ?? 'No email', Icons.email),
              _buildDetailRow("Mobile", widget.user['mobile'] ?? 'Not provided', Icons.phone),
              _buildDetailRow("Gender", widget.user['gender'] ?? 'Not specified', Icons.person_outline),
              _buildDetailRow("Date of Birth", formatDate(widget.user['dob']), Icons.cake),

              if (address.isNotEmpty) ...[
                SizedBox(height: 16),
                Text(
                  "Address",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkJungleGreen,
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: mediumJungleGreen.withOpacity(0.1),
                    border: Border.all(color: mediumJungleGreen.withOpacity(0.3)),
                  ),
                  child: Text(
                    "${address['street'] ?? ''}, ${address['city'] ?? ''}, ${address['state'] ?? ''} ${address['pin_code'] ?? ''}".trim(),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: darkJungleGreen,
                    ),
                  ),
                ),
              ],

              SizedBox(height: 16),

              // Last Updated
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, color: Colors.grey[600], size: 16),
                    SizedBox(width: 8),
                    Text(
                      "Last updated: ${formatLastUpdated(widget.user['lastUpdated'])}",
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
        ),
      ),
    );
  }

  Widget _buildCartTab(List cart) {
    if (cart.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "Cart is Empty",
              style: GoogleFonts.inter(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "This customer hasn't added any items to cart",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: mediumJungleGreen.withOpacity(0.1),
              border: Border.all(color: mediumJungleGreen.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.shopping_cart, color: mediumJungleGreen),
                SizedBox(width: 12),
                Text(
                  "Cart Items (${cart.length})",
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkJungleGreen,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          ...cart.asMap().entries.map((entry) {
            int index = entry.key;
            var item = entry.value;
            return _buildProductCard(item, index, true);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildWishlistTab(List wishlist) {
    if (wishlist.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "Wishlist is Empty",
              style: GoogleFonts.inter(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "This customer hasn't added any items to wishlist",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.pink.withOpacity(0.1),
              border: Border.all(color: Colors.pink.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.favorite, color: Colors.pink),
                SizedBox(width: 12),
                Text(
                  "Wishlist Items (${wishlist.length})",
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkJungleGreen,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          ...wishlist.asMap().entries.map((entry) {
            int index = entry.key;
            var item = entry.value;
            return _buildProductCard(item, index, false);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildProductCard(dynamic item, int index, bool isCart) {
    String productId = '';

    // Extract product ID
    if (item is String) {
      productId = item;
    } else if (item is Map && item['productid'] != null) {
      productId = item['productid'].toString();
    }

    // Get product data from cache
    Map<String, dynamic>? productData = productCache[productId];

    // Extract product details
    String productName = productData?['name'] ?? 'Unknown Product';
    String productPrice = productData?['priceBYcustomer'] ?? 'N/A';
    String subCategory = productData?['subCategories'] ?? '';
    String podRate = productData?['pod_rate'] ?? '0';
    List sizes = productData?['sizes'] ?? [];
    List imageUrls = productData?['imageurl'] ?? [];

    // For cart items, extract additional details
    String selectedSize = '';
    String selectedColor = '';
    int quantity = 1;

    if (item is Map) {
      selectedSize = item['selectedSize']?.toString() ?? '';
      selectedColor = item['selectedColor']?.toString() ?? '';
      quantity = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            // Product Image
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: imageUrls.isNotEmpty
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrls[0],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.image_not_supported, color: Colors.grey, size: 30);
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: mediumJungleGreen,
                      ),
                    );
                  },
                ),
              )
                  : Icon(
                isCart ? Icons.shopping_bag : Icons.favorite,
                color: isCart ? mediumJungleGreen : Colors.pink,
                size: 30,
              ),
            ),
            SizedBox(width: 16),

            // Product Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    productName,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: darkJungleGreen,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),

                  // Product ID
                  Text(
                    "ID: $productId",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 4),

                  // Category
                  if (subCategory.isNotEmpty) ...[
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: mediumJungleGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        subCategory,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: mediumJungleGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                  ],

                  // Price and POD Rate
                  Row(
                    children: [
                      if (productPrice != 'N/A') ...[
                        Text(
                          "₹$productPrice",
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: mediumJungleGreen,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          "POD: ₹$podRate",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 4),

                  // Cart-specific details
                  if (isCart) ...[
                    Row(
                      children: [
                        if (selectedSize.isNotEmpty) ...[
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "Size: $selectedSize",
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          SizedBox(width: 4),
                        ],
                        if (selectedColor.isNotEmpty) ...[
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _parseColor(selectedColor),
                              borderRadius: BorderRadius.circular(2),
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                          ),
                          SizedBox(width: 4),
                        ],
                        if (quantity > 1) ...[
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: mediumJungleGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "Qty: $quantity",
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: mediumJungleGreen,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ] else ...[
                    // Wishlist - show available sizes
                    if (sizes.isNotEmpty) ...[
                      Text(
                        "Sizes: ${sizes.join(', ')}",
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ],
              ),
            ),

            // Item Type Badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isCart ? mediumJungleGreen : Colors.pink,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                isCart ? "CART" : "WISH",
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to parse color from hex string
  Color _parseColor(String? colorString) {
    if (colorString == null || colorString.isEmpty) return Colors.grey;
    try {
      if (colorString.startsWith('#')) {
        return Color(int.parse(colorString.substring(1), radix: 16) + 0xFF000000);
      }
      return Colors.grey;
    } catch (e) {
      return Colors.grey;
    }
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: mediumJungleGreen, size: 20),
          SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: darkJungleGreen,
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
    super.dispose();
  }
}
