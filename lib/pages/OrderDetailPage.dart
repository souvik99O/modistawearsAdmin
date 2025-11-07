import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:intl/intl.dart';

class OrderDetailPage extends StatefulWidget {
  final String orderId;
  final Map<String, dynamic> orderData;

  const OrderDetailPage({
    Key? key,
    required this.orderId,
    required this.orderData,
  }) : super(key: key);

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}


class _OrderDetailPageState extends State<OrderDetailPage> {
  // Simple color scheme
  final Color darkGreen = Color(0xFF1A2421);
  final Color lightGreen = Color(0xFF2D4A3D);
  final Color mediumGreen = Color(0xFF3E6B5A);

  // POD configuration data for each item
  Map<int, Map<String, dynamic>> podConfigurations = {};

  // Placement options
  final Map<String, String> placementOptions = {
  "fr" : "Front",
  "bk" : "Back",
  "lp" : "LeftPocket",
  "rp" : "RightPocket",
  "rs" : "RightShoulder",
  "ls" : "LeftShoulder",
};

@override
void initState() {
  super.initState();
  // Initialize POD configurations for each item
  final items = widget.orderData['items'] as List? ?? [];
  for (int i = 0; i < items.length; i++) {
    podConfigurations[i] = {
      'sku': '',
      'designCodes': <Map<String, dynamic>>[],
      'configType': 'none', // 'sku', 'design', or 'none'
    };
  }
}

// Helper function to format dates
String formatDate(dynamic timestamp) {
  if (timestamp == null) return 'Unknown';
  try {
    if (timestamp is Timestamp) {
      return DateFormat('MMM dd, yyyy - hh:mm a').format(timestamp.toDate());
    }
    return timestamp.toString();
  } catch (e) {
    return 'Invalid date';
  }
}

// Function to update order status
Future<void> updateOrderStatus(String newStatus) async {
  try {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .update({'orderStatus': newStatus});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Order status updated to $newStatus"),
        backgroundColor: mediumGreen,
      ),
    );
    setState(() {
      widget.orderData['status'] = newStatus;
    });
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Error updating order: $e"),
        backgroundColor: Colors.red,
      ),
    );
  }
}

@override
Widget build(BuildContext context) {
  // Get order data
  final status = widget.orderData['orderStatus'] ?? 'status unknown';
  final total = (widget.orderData['totalAmount'] ?? 0).toDouble();
  final currency = widget.orderData['currency'] ?? 'INR';
  final items = widget.orderData['items'] as List? ?? [];
  final shipping = widget.orderData['shippingAddress'] as Map<String, dynamic>? ?? {};
  final customerName = shipping['name'] ?? 'Unknown Customer';
  final customerPhone = shipping['phone'] ?? 'No phone';

  return Scaffold(
    backgroundColor: Colors.grey[100],
    body: Column(
      children: [
        // Fixed Header Section
        Container(
          height: 120,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: darkGreen,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back, color: Colors.white),
              ),
              SizedBox(width: 16),
              Icon(Icons.receipt_long, color: Colors.white, size: 28),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '#${widget.orderData['orderNumber']}',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '$currency $total • ${status.toUpperCase()}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _createPODOrder,
                icon: Icon(Icons.print, size: 16),
                label: Text(
                  "Create POD",
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: darkGreen,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ],
          ),
        ),

        // Content Area
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Information
                  _buildSection(
                    title: "Customer Information",
                    child: _buildInfoTable([
                      ["Customer Name", customerName],
                      ["Phone Number", customerPhone],
                      ["Order Date", formatDate(widget.orderData['createdAt'])],
                      ["Payment Status", widget.orderData['paymentStatus'] ?? 'unknown'],
                    ]),
                  ),

                  SizedBox(height: 24),

                  // Shipping Address
                  _buildSection(
                    title: "Shipping Address",
                    child: _buildAddressInfo(shipping),
                  ),

                  SizedBox(height: 24),

                  // Order Items
                  _buildSection(
                    title: "Order Items (${items.length})",
                    child: _buildItemsTable(items, currency),
                  ),

                  SizedBox(height: 24),

                  // Payment Information
                  _buildSection(
                    title: "Payment Information",
                    child: _buildInfoTable([
                      ["Razorpay Order ID", widget.orderData['razorpayOrderId'] ?? 'N/A'],
                      ["Razorpay Payment ID", widget.orderData['razorpayPaymentId'] ?? 'N/A'],
                      ["Platform Fee", "${widget.orderData['platformFee'] ?? 0}"],
                      ["Owner Amount", "${widget.orderData['ownerAmount'] ?? 0}"],
                      ["Total Amount", "$currency $total"],
                    ]),
                  ),

                  SizedBox(height: 32),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _showStatusUpdateDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: mediumGreen,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                          child: Text(
                            "Update Status",
                            style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _createPODOrder,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: darkGreen,
                            side: BorderSide(color: darkGreen),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                          child: Text(
                            "Create POD Order",
                            style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// Helper function to build sections
Widget _buildSection({required String title, required Widget child}) {
  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: darkGreen,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(16),
          child: child,
        ),
      ],
    ),
  );
}

// Helper function to build address information
Widget _buildAddressInfo(Map<String, dynamic> shipping) {
  final customerName = shipping['name'] ?? 'Unknown Customer';
  final customerPhone = shipping['phone'] ?? 'No phone';
  final customerCity = shipping['city'] ?? 'Unknown City';
  final customerState = shipping['state'] ?? 'Unknown State';
  final customerPincode = shipping['pincode'] ?? 'Unknown Pincode';
  final customerLine1 = shipping['address'] ?? '';
  final customerLine2 = shipping['line2'] ?? '';
  final addressType = shipping['addressType'] ?? 'Unknown';

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Name and Phone section
      Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: mediumGreen.withOpacity(0.1),
          border: Border.all(color: mediumGreen.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.person, color: mediumGreen, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customerName,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: darkGreen,
                    ),
                  ),
                  Text(
                    customerPhone,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: mediumGreen),
              child: Text(
                addressType.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: 12),

      // Address details
      _buildInfoTable([
        ["Address Line 1", customerLine1.isNotEmpty ? customerLine1 : 'Not provided'],
        ["Address Line 2", customerLine2.isNotEmpty ? customerLine2 : 'Not provided'],
        ["City", customerCity],
        ["State", customerState],
        ["Pincode", customerPincode],
      ]),
    ],
  );
}

// Helper function to build information tables
Widget _buildInfoTable(List<List<String>> data) {
  return Column(
    children: data.map((row) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 150,
              child: Text(
                row[0],
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
            ),
            Expanded(
              child: Text(
                row[1],
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: darkGreen,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList(),
  );
}

// Helper function to build items table with POD configuration
Widget _buildItemsTable(List items, String currency) {
  return Column(
    children: [
      // Table header
      Container(
        padding: EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            SizedBox(width: 60, child: Text("Image", style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[700]))),
            Expanded(flex: 2, child: Text("Product Details", style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[700]))),
            Expanded(flex: 3, child: Text("POD Configuration", style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[700]))),
            SizedBox(width: 60, child: Text("Qty", style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[700]), textAlign: TextAlign.center)),
            SizedBox(width: 80, child: Text("Price", style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[700]), textAlign: TextAlign.right)),
            SizedBox(width: 80, child: Text("Total", style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[700]), textAlign: TextAlign.right)),
          ],
        ),
      ),
      // Item rows
      ...items.asMap().entries.map((entry) {
        int index = entry.key;
        var item = entry.value;
        final quantity = item['quantity'] ?? 1;
        final price = (item['price'] ?? 0).toDouble();
        final itemTotal = quantity * price;
        final selectedSize = item['size'] ?? 'N/A';
        final selectedColor = item['color'] ?? '';
        final category = item['subcategory'] ?? 'N/A';

        return Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 60,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(
                    item['imageUrl'] ?? '',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 40,
                      height: 40,
                      color: Colors.grey[300],
                      child: Icon(Icons.image_not_supported, size: 20),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name'] ?? 'Unknown Product',
                      style: GoogleFonts.inter(fontSize: 14, color: darkGreen, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      "Size: $selectedSize",
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Row(
                      children: [
                        Text(
                          "Colour:",
                          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600]),
                        ),
                        SizedBox(width: 8),
                        CircleAvatar(maxRadius: 7, backgroundColor: HexColor(selectedColor)),
                      ],
                    ),
                    Text(
                      item['subcategory'] ?? 'Unknown Product',
                      style: GoogleFonts.inter(fontSize: 14, color: darkGreen, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: _buildPODConfigurationFields(index),
              ),
              SizedBox(
                width: 60,
                child: Text(
                  "$quantity",
                  style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[700]),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: 80,
                child: Text(
                  "$currency $price",
                  style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[700]),
                  textAlign: TextAlign.right,
                ),
              ),
              SizedBox(
                width: 80,
                child: Text(
                  "$currency $itemTotal",
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: mediumGreen),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    ],
  );
}

// POD Configuration Fields Widget - Updated with mutual exclusivity
Widget _buildPODConfigurationFields(int itemIndex) {
  final config = podConfigurations[itemIndex]!;
  final configType = config['configType'] as String;

  return Container(
    padding: EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.grey[50],
      border: Border.all(color: Colors.grey[300]!),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Configuration Type Selection
        Row(
          children: [
            Text(
              "Configuration:",
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: darkGreen),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Row(
                children: [
                  // SKU Option
                  InkWell(
                    onTap: () {
                      setState(() {
                        if (configType == 'sku') {
                          config['configType'] = 'none';
                          config['sku'] = '';
                        } else {
                          config['configType'] = 'sku';
                          config['designCodes'] = <Map<String, dynamic>>[];
                        }
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: configType == 'sku' ? mediumGreen : Colors.transparent,
                        border: Border.all(
                          color: configType == 'sku' ? mediumGreen : Colors.grey[400]!,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "SKU",
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: configType == 'sku' ? Colors.white : Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  // Design Codes Option
                  InkWell(
                    onTap: () {
                      setState(() {
                        if (configType == 'design') {
                          config['configType'] = 'none';
                          config['designCodes'] = <Map<String, dynamic>>[];
                        } else {
                          config['configType'] = 'design';
                          config['sku'] = '';
                        }
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: configType == 'design' ? mediumGreen : Colors.transparent,
                        border: Border.all(
                          color: configType == 'design' ? mediumGreen : Colors.grey[400]!,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Design",
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: configType == 'design' ? Colors.white : Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        SizedBox(height: 12),

        // SKU Field (only show if SKU is selected)
        if (configType == 'sku') ...[
          Row(
            children: [
              Text(
                "SKU:",
                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: darkGreen),
              ),
              SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: config['sku'],
                  style: GoogleFonts.inter(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: "Enter SKU",
                    hintStyle: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    isDense: true,
                  ),
                  onChanged: (value) {
                    setState(() {
                      config['sku'] = value;
                    });
                  },
                ),
              ),
            ],
          ),
        ],

        // Design Codes Section (only show if Design is selected)
        if (configType == 'design') ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Design Codes:",
                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: darkGreen),
              ),
              IconButton(
                onPressed: () => _addDesignCode(itemIndex),
                icon: Icon(Icons.add_circle, color: mediumGreen, size: 20),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(),
              ),
            ],
          ),

          // Design Code List
          ...((config['designCodes'] as List<Map<String, dynamic>>).asMap().entries.map((entry) {
            int designIndex = entry.key;
            Map<String, dynamic> designCode = entry.value;

            return Container(
              margin: EdgeInsets.only(bottom: 8),
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: designCode['code'],
                          style: GoogleFonts.inter(fontSize: 11),
                          decoration: InputDecoration(
                            hintText: "Design Code",
                            hintStyle: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500]),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            isDense: true,
                          ),
                          onChanged: (value) {
                            setState(() {
                              designCode['code'] = value;
                            });
                          },
                        ),
                      ),
                      SizedBox(width: 8),
                      IconButton(
                        onPressed: () => _removeDesignCode(itemIndex, designIndex),
                        icon: Icon(Icons.remove_circle, color: Colors.red, size: 18),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Placement:",
                    style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                  ),
                  SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: placementOptions.entries.map((option) {
                      return InkWell(
                        onTap: () {
                          setState(() {
                            designCode['placement'] = option.key;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: designCode['placement'] == option.key ? mediumGreen : Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: designCode['placement'] == option.key ? mediumGreen : Colors.grey[400]!,
                            ),
                          ),
                          child: Text(
                            option.value,
                            style: GoogleFonts.inter(
                              fontSize: 9,
                              color: designCode['placement'] == option.key ? Colors.white : Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          }).toList()),

          if ((config['designCodes'] as List).isEmpty)
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                border: Border.all(color: Colors.orange[200]!),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                "Add design codes and placement options",
                style: GoogleFonts.inter(fontSize: 10, color: Colors.orange[700]),
              ),
            ),
        ],

        // Show status when no configuration is selected
        if (configType == 'none') ...[
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              border: Border.all(color: Colors.blue[200]!),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              "Select SKU or Design configuration above",
              style: GoogleFonts.inter(fontSize: 10, color: Colors.blue[700]),
            ),
          ),
        ],
      ],
    ),
  );
}

// Add design code
void _addDesignCode(int itemIndex) {
  setState(() {
    (podConfigurations[itemIndex]!['designCodes'] as List<Map<String, dynamic>>).add({
      'code': '',
      'placement': 'fr', // Default to front
    });
  });
}

// Remove design code
void _removeDesignCode(int itemIndex, int designIndex) {
  setState(() {
    (podConfigurations[itemIndex]!['designCodes'] as List<Map<String, dynamic>>).removeAt(designIndex);
  });
}

// Function to show status update dialog
void _showStatusUpdateDialog() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      title: Text(
        "Update Order Status",
        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          'confirmed',
          'processing',
          'shipped',
          'delivered',
          'cancelled',
        ].map((status) {
          return ListTile(
            title: Text(
              status.toUpperCase(),
              style: GoogleFonts.inter(),
            ),
            onTap: () {
              Navigator.pop(context);
              updateOrderStatus(status);
            },
          );
        }).toList(),
      ),
    ),
  );
}

// Function to create POD order - Updated validation
void _createPODOrder() async {
  List items = widget.orderData['items'] as List? ?? [];

  // Validate POD configurations
  bool isValid = true;
  String errorMessage = '';

  for (int i = 0; i < items.length; i++) {
    final config = podConfigurations[i]!;
    final configType = config['configType'] as String;

    if (configType == 'none') {
      isValid = false;
      errorMessage = 'Item ${i + 1}: Please select either SKU or Design configuration';
      break;
    }

    if (configType == 'sku') {
      if (config['sku'].toString().trim().isEmpty) {
        isValid = false;
        errorMessage = 'Item ${i + 1}: SKU cannot be empty';
        break;
      }
    }

    if (configType == 'design') {
      final designCodes = config['designCodes'] as List<Map<String, dynamic>>;
      if (designCodes.isEmpty) {
        isValid = false;
        errorMessage = 'Item ${i + 1}: Please add at least one design code';
        break;
      }

      for (int j = 0; j < designCodes.length; j++) {
        if (designCodes[j]['code'].toString().trim().isEmpty) {
          isValid = false;
          errorMessage = 'Item ${i + 1}: Design code ${j + 1} cannot be empty';
          break;
        }
        if (designCodes[j]['placement'] == null) {
          isValid = false;
          errorMessage = 'Item ${i + 1}: Please select placement for design code ${j + 1}';
          break;
        }
      }

      if (!isValid) break;
    }
  }

  if (!isValid) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  print("POD Configurations: $podConfigurations");

  // Show loading dialog with progress
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(mediumGreen),
              strokeWidth: 3,
            ),
            SizedBox(height: 20),
            Text(
              "Creating POD Orders...",
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: darkGreen,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Processing ${items.length} items",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  try {
    int successCount = 0;
    int failureCount = 0;

    for (int i = 0; i < items.length; i++) {
      try {
        final config = podConfigurations[i]!;
        await _singleProductCreate(
          items[i]['productId'],
          items[i]['quantity'],
          items[i]['size'],
          items[i]['color'],
          items[i]['price'],
          config,
        );
        successCount++;
      } catch (e) {
        failureCount++;
        print("Failed to create POD for item ${i + 1}: $e");
      }
    }

    // Close loading dialog
    Navigator.of(context).pop();

    // Show results dialog
    _showResultsDialog(successCount, failureCount, items.length);

  } catch (e) {
    // Close loading dialog
    Navigator.of(context).pop();

    // Show error snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Failed to create POD orders: $e",
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: Duration(seconds: 4),
      ),
    );
  }
}

  Future<void> _singleProductCreate(String orderNumber, int quantity, String size, String color, int price, Map<String, dynamic> podConfig) async {
    try {
      print("Creating POD order for: $orderNumber");
      print("POD Config: $podConfig");

      final callable = FirebaseFunctions.instance.httpsCallable('createPODOrder');

      // Safe name splitting
      String firstName = '';
      String lastName = '';
      String fullName = widget.orderData['shippingAddress']['name'] ?? '';
      List<String> nameParts = fullName.split(' ');

      if (nameParts.isNotEmpty) {
        firstName = nameParts[0];
        if (nameParts.length > 1) {
          lastName = nameParts.sublist(1).join(' ');
        }
      }

      String shortOrder = widget.orderData['orderNumber'].substring(
        widget.orderData['orderNumber'].length - 8,
      );
      String uniqueCode = generateAlphaNumericCode(4);
      String finalOrderNumber = "${shortOrder}_$uniqueCode";

      Map<String, dynamic> callData = {
        "orderNumber": finalOrderNumber,
        "actualOrderNumber": widget.orderData['orderNumber'],
        "qikinkShipping": 1,
        "gateway": "Prepaid",
        "totalOrderValue": price.toDouble(),
        "shippingAddress": {
          "firstName": firstName,
          "lastName": lastName,
          "address1": widget.orderData['shippingAddress']['address'] ?? '',
          "address2": widget.orderData['shippingAddress']['line2'] ?? '',
          "phone": widget.orderData['shippingAddress']['phone'] ?? '',
          "email": "sgdeep99@gmail.com",
          "city": widget.orderData['shippingAddress']['city'] ?? '',
          "zip": widget.orderData['shippingAddress']['pincode'] ?? '',
          "province": widget.orderData['shippingAddress']['state'] ?? '',
          "countryCode": "IN",
        }
      };

      // Add configuration based on type
      final configType = podConfig['configType'] as String;

      if (configType == 'sku') {
        // For SKU mode - pass the lineItems with SKU
        callData["lineItems"] = [
          {
            "quantity": quantity,
            "price": price,
            "sku": podConfig['sku'].toString(), // Ensure it's a string
          }
        ];
        print("SKU Mode - Final lineItems: ${callData["lineItems"]}");

      } else if (configType == 'design') {
        // For design mode - pass lineItems without SKU + designCodes
        callData["lineItems"] = [
          {
            "quantity": quantity,
            "price": price,
          }
        ];
        callData["designCodes"] = podConfig['designCodes'];
        callData["productSku"] = orderNumber; // SKU from database for design mode
        print("Design Mode - designCodes: ${callData["designCodes"]}");
      }

      final result = await callable.call(callData);
      print("POD Order Success: ${result.data}");

    } catch (e) {
      print("POD Order failed: $e");
      throw e;
    }
  }

// Helper function to show results dialog
// Helper function to show results dialog
  void _showResultsDialog(int successCount, int failureCount, int totalItems) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(
              successCount == totalItems ? Icons.check_circle : Icons.info,
              color: successCount == totalItems ? Colors.green : Colors.orange,
              size: 28,
            ),
            SizedBox(width: 12),
            Text(
              "POD Order Results",
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: darkGreen,
              ),
            ),
          ],
        ),
        content: Container(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildResultRow("Total Items", totalItems.toString(), Colors.blue),
              SizedBox(height: 8),
              _buildResultRow("Successful", successCount.toString(), Colors.green),
              SizedBox(height: 8),
              _buildResultRow("Failed", failureCount.toString(), Colors.red),

              if (failureCount > 0) ...[
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.orange[700], size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Some orders failed. Check console for details.",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.orange[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              "Close",
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: mediumGreen,
              ),
            ),
          ),
          if (successCount > 0)
            ElevatedButton(
              onPressed: () {
                // Close the dialog first
                Navigator.of(context).pop();

                // Show success message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        SizedBox(width: 12),
                        Text(
                          "$successCount POD orders created successfully!",
                          style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    backgroundColor: Colors.green[600],
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    duration: Duration(seconds: 2), // Shorter duration
                  ),
                );

                // Close the OrderDetailPage and return to previous screen

                  Navigator.of(context).pop(); // This closes the OrderDetailPage

              },
              style: ElevatedButton.styleFrom(
                backgroundColor: mediumGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                "OK",
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

// Helper function to build result rows
Widget _buildResultRow(String label, String value, Color color) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 14,
          color: Colors.grey[700],
        ),
      ),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    ],
  );
}

String generateAlphaNumericCode(int length) {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final rand = Random.secure();
  return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
}
}
