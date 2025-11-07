import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:modistawearsadmin/pages/OrderDetailPage.dart';

class OrderManagementPage extends StatefulWidget {
  const OrderManagementPage({super.key});

  @override
  State<OrderManagementPage> createState() => _OrderManagementPageState();
}

class _OrderManagementPageState extends State<OrderManagementPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  TextEditingController searchController = TextEditingController();
  String searchQuery = "";
  String selectedFilter = "pod_pending";
  bool isCollapsed = false;

  final List<Map<String, String>> filterOptions = [
    {"key": "pod_pending", "label": "POD Pending (Confirmed)"},
    {"key": "pod_done", "label": "POD Done (Processing)"},
    {"key": "cancelled", "label": "Cancelled"},
    {"key": "shipped", "label": "Shipped"},
    {"key": "delivered", "label": "Delivered"},
  ];

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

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

  List<QueryDocumentSnapshot> filterOrders(List<QueryDocumentSnapshot> orders) {
    List<QueryDocumentSnapshot> filtered = orders;

    // Filter based on selected filter
    filtered = filtered.where((order) {
      final data = order.data() as Map<String, dynamic>;
      final orderStatus = (data['orderStatus'] ?? '').toString().toLowerCase();

      switch (selectedFilter) {
        case "pod_pending":
        // Show confirmed orders that don't have complete POD response
          if (orderStatus != "confirmed") return false;

          if (data.containsKey('pod_api_response')) {
            final podApiResponse = data['pod_api_response'] as Map<String, dynamic>?;
            if (podApiResponse != null) {
              bool hasMessage = podApiResponse.containsKey('message');
              bool hasOrderId = podApiResponse.containsKey('order_id');
              bool hasStatusCode = podApiResponse.containsKey('status_code');
              bool hasPodCreatedAt = data.containsKey('pod_created_at');

              if (hasMessage && hasOrderId && hasStatusCode && hasPodCreatedAt) {
                return false; // POD already created
              }
            }
          }
          return true;

        case "pod_done":
        // Show ANY orders that have complete POD response (regardless of status)
          if (data.containsKey('pod_api_response')) {
            final podApiResponse = data['pod_api_response'] as Map<String, dynamic>?;
            if (podApiResponse != null) {
              bool hasMessage = podApiResponse.containsKey('message');
              bool hasOrderId = podApiResponse.containsKey('order_id');
              bool hasStatusCode = podApiResponse.containsKey('status_code');
              bool hasPodCreatedAt = data.containsKey('pod_created_at');

              return hasMessage && hasOrderId && hasStatusCode && hasPodCreatedAt;
            }
          }
          return false;

        case "cancelled":
          return orderStatus == "cancelled";

        case "shipped":
          return orderStatus == "shipped";

        case "delivered":
          return orderStatus == "delivered";

        default:
          return true;
      }
    }).toList();

    // Apply search filter
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((order) {
        final data = order.data() as Map<String, dynamic>;
        final orderId = order.id.toLowerCase();
        final orderNumber = (data['orderNumber'] ?? '').toString().toLowerCase();

        final shipping = data['shippingAddress'] as Map<String, dynamic>? ?? {};
        final customerName = (shipping['name'] ?? '').toString().toLowerCase();
        final customerPhone = (shipping['phone'] ?? '').toString().toLowerCase();

        return orderId.contains(searchQuery) ||
            orderNumber.contains(searchQuery) ||
            customerName.contains(searchQuery) ||
            customerPhone.contains(searchQuery);
      }).toList();
    }

    return filtered;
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

  String _getPageTitle() {
    switch (selectedFilter) {
      case "pod_pending":
        return "POD Order Management";
      case "pod_done":
        return "POD Completed Orders";
      case "cancelled":
        return "Cancelled Orders";
      case "shipped":
        return "Shipped Orders";
      case "delivered":
        return "Delivered Orders";
      default:
        return "Order Management";
    }
  }

  String _getPageSubtitle() {
    switch (selectedFilter) {
      case "pod_pending":
        return "Orders pending POD creation";
      case "pod_done":
        return "Orders with POD completed";
      case "cancelled":
        return "Cancelled orders";
      case "shipped":
        return "Shipped orders";
      case "delivered":
        return "Delivered orders";
      default:
        return "Manage orders";
    }
  }

  Color _getStatusIndicatorColor() {
    switch (selectedFilter) {
      case "pod_pending":
        return Colors.orange;
      case "pod_done":
        return Colors.green;
      case "cancelled":
        return Colors.red;
      case "shipped":
        return Colors.purple;
      case "delivered":
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getStatusBadgeText() {
    switch (selectedFilter) {
      case "pod_pending":
        return "POD PENDING";
      case "pod_done":
        return "POD DONE";
      case "cancelled":
        return "CANCELLED";
      case "shipped":
        return "SHIPPED";
      case "delivered":
        return "DELIVERED";
      default:
        return "ALL";
    }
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
                        Icon(Icons.shopping_bag, color: Colors.white, size: 28),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _getPageTitle(),
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                _getPageSubtitle(),
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Status Indicator
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatusIndicatorColor().withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _getStatusIndicatorColor(), width: 1),
                          ),
                          child: Text(
                            _getStatusBadgeText(),
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _getStatusIndicatorColor(),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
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

            // Search and Filter Section
            Container(
              padding: EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                children: [
                  // Info Banner
                  Container(
                    padding: EdgeInsets.all(12),
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _getFilterDescription(),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.blue[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search Bar
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: "Search orders, customers, or phone numbers...",
                      prefixIcon: Icon(Icons.search, color: mediumJungleGreen),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: darkJungleGreen, width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                  SizedBox(height: 16),

                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: filterOptions.map((filter) {
                        final isSelected = selectedFilter == filter["key"];
                        return Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(filter["label"]!),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                selectedFilter = filter["key"]!;
                              });
                            },
                            selectedColor: mediumJungleGreen.withOpacity(0.1),
                            backgroundColor: Colors.grey.shade100,
                            checkmarkColor: darkJungleGreen,
                            labelStyle: GoogleFonts.inter(
                              color: isSelected ? darkJungleGreen : Colors.grey[700],
                              fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                              fontSize: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                              side: BorderSide(
                                color: isSelected ? mediumJungleGreen : Colors.grey.shade300,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // Orders List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('orders')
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
                            "Loading orders...",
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
                          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            "No orders found",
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

                  List<QueryDocumentSnapshot> filteredOrders = filterOrders(snapshot.data!.docs);

                  if (filteredOrders.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            "No orders match your criteria",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Try adjusting your filters or search",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      // Results Count
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        color: Colors.grey.shade50,
                        child: Row(
                          children: [
                            Text(
                              "${filteredOrders.length} orders found",
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: darkJungleGreen,
                              ),
                            ),
                            Spacer(),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getStatusIndicatorColor().withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: _getStatusIndicatorColor().withOpacity(0.3)),
                              ),
                              child: Text(
                                _getStatusBadgeText(),
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusIndicatorColor(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Professional Order List
                      Expanded(
                        child: ListView.builder(
                          padding: EdgeInsets.all(24),
                          itemCount: filteredOrders.length,
                          itemBuilder: (context, index) {
                            final orderDoc = filteredOrders[index];
                            final orderData = orderDoc.data() as Map<String, dynamic>;
                            final orderId = orderDoc.id;

                            return _buildProfessionalOrderRow(orderId, orderData);
                          },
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
    );
  }

  String _getFilterDescription() {
    switch (selectedFilter) {
      case "pod_pending":
        return "Showing confirmed orders that need POD creation";
      case "pod_done":
        return "Showing orders with POD completed (any status)";
      case "cancelled":
        return "Showing cancelled orders";
      case "shipped":
        return "Showing shipped orders";
      case "delivered":
        return "Showing delivered orders";
      default:
        return "Showing all orders";
    }
  }

  Widget _buildProfessionalOrderRow(String orderId, Map<String, dynamic> orderData) {
    final shipping = orderData['shippingAddress'] as Map<String, dynamic>? ?? {};
    final customerName = shipping['name']?.toString().isNotEmpty == true
        ? shipping['name']
        : 'Customer Name Not Provided';

    final total = (orderData['totalAmount'] ?? 0).toDouble();
    final currency = orderData['currency'] ?? 'INR';
    final items = orderData['items'] as List? ?? [];
    final status = orderData['orderStatus'] ?? 'unknown';
    final createdAt = orderData['createdAt'] as Timestamp?;
    final dateStr = createdAt != null
        ? DateFormat('MMM dd, yyyy').format(createdAt.toDate())
        : 'Unknown';

    // Check if this order has POD completed
    final hasPodCompleted = _hasPodCompleted(orderData);

    return Container(
      margin: EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: InkWell(
        onTap: () async {
          // Only navigate to OrderDetailPage if not in POD Done filter
          if (selectedFilter != "pod_done") {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderDetailPage(
                  orderId: orderId,
                  orderData: orderData,
                ),
              ),
            );
          } else {
            // For POD Done orders, show a snackbar or do nothing
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("POD already completed for this order"),
                backgroundColor: Colors.green[600],
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Status Indicator
              Container(
                width: 8,
                height: 40,
                decoration: BoxDecoration(
                  color: _getStatusIndicatorColor(),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(width: 12),

              // Order ID
              SizedBox(
                width: 280,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "#${orderData['orderNumber'] ?? orderId.substring(0, 8)}",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: darkJungleGreen,
                      ),
                    ),
                    Text(
                      _getOrderStatusText(status, hasPodCompleted),
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: _getStatusIndicatorColor(),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Customer Name
              Expanded(
                flex: 2,
                child: Text(
                  customerName,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[800],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // Items Count
              SizedBox(
                width: 80,
                child: Text(
                  "${items.length} items",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ),

              // Amount
              SizedBox(
                width: 100,
                child: Text(
                  "$currency $total",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: mediumJungleGreen,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),

              // Date
              SizedBox(
                width: 100,
                child: Text(
                  dateStr,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              // Status
              SizedBox(
                width: 100,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.1),
                    border: Border.all(color: _getStatusColor(status), width: 1),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: GoogleFonts.inter(
                      color: _getStatusColor(status),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

              // Arrow (only show for clickable items)
              SizedBox(
                width: 24,
                child: selectedFilter != "pod_done"
                    ? Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[400],
                  size: 14,
                )
                    : Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _hasPodCompleted(Map<String, dynamic> orderData) {
    if (orderData.containsKey('pod_api_response')) {
      final podApiResponse = orderData['pod_api_response'] as Map<String, dynamic>?;
      if (podApiResponse != null) {
        bool hasMessage = podApiResponse.containsKey('message');
        bool hasOrderId = podApiResponse.containsKey('order_id');
        bool hasStatusCode = podApiResponse.containsKey('status_code');
        bool hasPodCreatedAt = orderData.containsKey('pod_created_at');

        return hasMessage && hasOrderId && hasStatusCode && hasPodCreatedAt;
      }
    }
    return false;
  }

  String _getOrderStatusText(String status, bool hasPodCompleted) {
    switch (selectedFilter) {
      case "pod_pending":
        return "POD Pending";
      case "pod_done":
        return "POD Completed";
      case "cancelled":
        return "Cancelled";
      case "shipped":
        return "Shipped";
      case "delivered":
        return "Delivered";
      default:
        return status.toUpperCase();
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.blue;
      case 'processing':
        return Colors.green;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return mediumJungleGreen;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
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
