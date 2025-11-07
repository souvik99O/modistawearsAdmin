import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Deep dark green color scheme
  static const Color darkGreen = Color(0xFF06402B);
  static const Color mediumGreen = Color(0xFF0D5A3F);
  static const Color lightGreen = Color(0xFF4CAF50);

  DateTime? startDate;
  DateTime? endDate;
  bool isLoading = false;
  List<String> selectedOrderIds = [];
  bool selectAll = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Order Management',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        backgroundColor: darkGreen,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warning Message Card
            _buildWarningCard(),
            SizedBox(height: 24),

            // Date Range Selector
            _buildDateRangeSelector(),
            SizedBox(height: 24),

            // Orders List
            _buildOrdersList(),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[200]!, width: 1),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.red[700],
            size: 28,
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Important Notice',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Do not delete orders unnecessarily. Deletion will permanently remove user order history and cannot be undone. Only cancelled and delivered orders can be deleted.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red[600],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRangeSelector() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Date Range',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildDateButton(
                  'Start Date',
                  startDate,
                      () => _selectStartDate(),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildDateButton(
                  'End Date',
                  endDate,
                      () => _selectEndDate(),
                ),
              ),
            ],
          ),

          if (startDate != null && endDate != null) ...[
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: lightGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: lightGreen.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: lightGreen, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Showing orders from ${DateFormat('MMM dd, yyyy').format(startDate!)} to ${DateFormat('MMM dd, yyyy').format(endDate!)}',
                      style: TextStyle(
                        color: darkGreen,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDateButton(String label, DateTime? date, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4),
            Text(
              date != null
                  ? DateFormat('MMM dd, yyyy').format(date)
                  : 'Select Date',
              style: TextStyle(
                fontSize: 16,
                color: date != null ? darkGreen : Colors.grey[500],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with bulk actions
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Orders in Selected Range',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (selectedOrderIds.isNotEmpty)
                  ElevatedButton.icon(
                    onPressed: () => _showBulkDeleteConfirmation(),
                    icon: Icon(Icons.delete_outline, size: 18),
                    label: Text('Delete Selected (${selectedOrderIds.length})'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[600],
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
              ],
            ),
          ),

          // Orders list
          Container(
            height: 500,
            child: StreamBuilder<QuerySnapshot>(
              stream: _getFilteredOrdersStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: darkGreen),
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
                          'No orders found in selected date range',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final orders = snapshot.data!.docs;
                final deletableOrders = orders.where((order) {
                  final data = order.data() as Map<String, dynamic>;
                  final status = data['orderStatus']?.toString().toLowerCase() ?? '';
                  return status == 'cancelled' || status == 'delivered';
                }).toList();

                return Column(
                  children: [
                    // Select all header
                    if (deletableOrders.isNotEmpty)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: selectAll,
                              onChanged: (value) => _toggleSelectAll(deletableOrders),
                              activeColor: darkGreen,
                            ),
                            Text(
                              'Select All Deletable Orders (${deletableOrders.length})',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: darkGreen,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Orders list
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.all(20),
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          final orderData = order.data() as Map<String, dynamic>;
                          return _buildOrderCard(order.id, orderData);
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
    );
  }

  Widget _buildOrderCard(String orderId, Map<String, dynamic> orderData) {
    final orderNumber = orderData['orderNumber'] ?? orderId;
    final orderStatus = orderData['orderStatus']?.toString().toLowerCase() ?? '';
    final totalAmount = (orderData['totalAmount'] ?? 0).toDouble();
    final itemCount = orderData['itemCount'] ?? 0;
    final orderDate = orderData['createdAt'];

    final isDeletable = orderStatus == 'cancelled' || orderStatus == 'delivered';
    final isSelected = selectedOrderIds.contains(orderId);

    String formattedDate = 'Unknown Date';
    if (orderDate != null && orderDate is Timestamp) {
      formattedDate = DateFormat('MMM dd, yyyy HH:mm').format(orderDate.toDate());
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDeletable ? Colors.white : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? darkGreen : Colors.grey[200]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            // Checkbox for deletable orders
            if (isDeletable)
              Checkbox(
                value: isSelected,
                onChanged: (value) => _toggleOrderSelection(orderId),
                activeColor: darkGreen,
              )
            else
              Container(width: 48), // Spacer for non-deletable orders

            // Status indicator
            Container(
              width: 4,
              height: 60,
              decoration: BoxDecoration(
                color: _getStatusColor(orderStatus),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            SizedBox(width: 16),

            // Order info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          orderNumber,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDeletable ? darkGreen : Colors.grey[600],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _buildStatusChip(orderStatus, isDeletable),
                    ],
                  ),

                  SizedBox(height: 8),

                  Text(
                    '$itemCount items • ₹${totalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),

                  SizedBox(height: 4),

                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),

            // Individual delete button
            if (isDeletable)
              IconButton(
                onPressed: () => _showSingleDeleteConfirmation(orderId, orderNumber),
                icon: Icon(Icons.delete_outline, color: Colors.red[600]),
                tooltip: 'Delete Order',
              )
            else
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Protected',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.orange[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status, bool isDeletable) {
    Color chipColor = _getStatusColor(status);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: chipColor,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      case 'processing':
      case 'confirmed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Stream<QuerySnapshot> _getFilteredOrdersStream() {
    Query query = FirebaseFirestore.instance.collection('orders');

    if (startDate != null && endDate != null) {
      query = query
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate!))
          .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate!.add(Duration(days: 1))));
    }

    return query.orderBy('createdAt', descending: true).limit(100).snapshots();
  }

  void _selectStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now().subtract(Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: darkGreen),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() {
        startDate = date;
        selectedOrderIds.clear();
        selectAll = false;
      });
    }
  }

  void _selectEndDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: endDate ?? DateTime.now(),
      firstDate: startDate ?? DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: darkGreen),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() {
        endDate = date;
        selectedOrderIds.clear();
        selectAll = false;
      });
    }
  }

  void _toggleOrderSelection(String orderId) {
    setState(() {
      if (selectedOrderIds.contains(orderId)) {
        selectedOrderIds.remove(orderId);
      } else {
        selectedOrderIds.add(orderId);
      }
      selectAll = false;
    });
  }

  void _toggleSelectAll(List<QueryDocumentSnapshot> deletableOrders) {
    setState(() {
      if (selectAll) {
        selectedOrderIds.clear();
        selectAll = false;
      } else {
        selectedOrderIds = deletableOrders.map((order) => order.id).toList();
        selectAll = true;
      }
    });
  }

  void _showSingleDeleteConfirmation(String orderId, String orderNumber) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red[600]),
            SizedBox(width: 8),
            Text('Confirm Deletion'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete this order?'),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                orderNumber,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 12),
            Text(
              'This action cannot be undone and will permanently remove the user\'s order history.',
              style: TextStyle(
                color: Colors.red[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteOrder(orderId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600]),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showBulkDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red[600]),
            SizedBox(width: 8),
            Text('Confirm Bulk Deletion'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to delete ${selectedOrderIds.length} selected orders?'),
            SizedBox(height: 12),
            Text(
              'This action cannot be undone and will permanently remove users\' order history.',
              style: TextStyle(
                color: Colors.red[600],
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _bulkDeleteOrders();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600]),
            child: Text('Delete All', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _deleteOrder(String orderId) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order deleted successfully'),
          backgroundColor: lightGreen,
        ),
      );

      setState(() {
        selectedOrderIds.remove(orderId);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete order: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  void _bulkDeleteOrders() async {
    setState(() => isLoading = true);

    try {
      WriteBatch batch = FirebaseFirestore.instance.batch();

      for (String orderId in selectedOrderIds) {
        batch.delete(FirebaseFirestore.instance.collection('orders').doc(orderId));
      }

      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${selectedOrderIds.length} orders deleted successfully'),
          backgroundColor: lightGreen,
        ),
      );

      setState(() {
        selectedOrderIds.clear();
        selectAll = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete orders: $e'),
          backgroundColor: Colors.red[600],
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }
}
