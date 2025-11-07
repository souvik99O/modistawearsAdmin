import 'package:flutter/material.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class liveorders extends StatefulWidget {
  const liveorders({Key? key}) : super(key: key);

  @override
  State<liveorders> createState() => _liveordersState();
}

class _liveordersState extends State<liveorders> {
  List<dynamic> orders = [];
  bool isLoading = false;
  bool isSyncing = false;
  String? error;
  int currentPage = 1;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders({int? pageNo}) async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final callable = FirebaseFunctions.instance.httpsCallable('getQikinkOrders');

      final result = await callable.call({
        if (pageNo != null) 'pageNo': pageNo,
      });

      setState(() {
        orders = result.data['orders'] ?? [];
        currentPage = pageNo ?? 1;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> syncOrdersWithFirestore() async {
    setState(() {
      isSyncing = true;
    });

    try {
      final firestore = FirebaseFirestore.instance;
      int updatedCount = 0;
      int notFoundCount = 0;

      print('🔄 Starting sync for ${orders.length} orders');

      for (final order in orders) {
        final Map<String, dynamic> orderData = Map<String, dynamic>.from(order as Map);
        final orderIdFromApi = orderData['order_id']; // Keep as original type (number)
        final status = orderData['status']?.toString();
        final trackingLink = orderData['shipping']?['tracking_link']?.toString();

        print('🔍 Processing order ID: $orderIdFromApi, Status: $status');
        print('🔗 Tracking Link: $trackingLink');

        if (orderIdFromApi != null) {
          // Query with the number directly (not converted to string)
          final querySnapshot = await firestore
              .collection('orders')
              .where('pod_api_response.order_id', isEqualTo: orderIdFromApi)
              .get();

          print('📊 Found ${querySnapshot.docs.length} matching documents for order ID: $orderIdFromApi');

          if (querySnapshot.docs.isNotEmpty) {
            // Update each matching document
            for (final doc in querySnapshot.docs) {
              print('📝 Updating document: ${doc.id}');

              final updateData = <String, dynamic>{};

              // Always update status if present
              if (status != null) {
                updateData['orderStatus'] = status;
              }

              // Only update tracking link if it's not the default empty one
              if (trackingLink != null &&
                  trackingLink.isNotEmpty ) {
                updateData['trackingLink'] = trackingLink;
              }

              // Add timestamp for when sync happened
              updateData['lastSyncedAt'] = FieldValue.serverTimestamp();

              if (updateData.isNotEmpty) {
                await doc.reference.update(updateData);
                updatedCount++;
                print('✅ Updated document ${doc.id} with: $updateData');
              } else {
                print('⚠️ No data to update for document ${doc.id}');
              }
            }
          } else {
            notFoundCount++;
            print('❌ No matching document found for order ID: $orderIdFromApi');

            // Let's also try searching by order number as fallback
            final orderNumber = orderData['number']?.toString();
            if (orderNumber != null) {
              print('🔍 Trying fallback search by order number: $orderNumber');
              final fallbackQuery = await firestore
                  .collection('orders')
                  .where('orderNumber', isEqualTo: orderNumber)
                  .get();

              if (fallbackQuery.docs.isNotEmpty) {
                print('✅ Found match by order number!');
                for (final doc in fallbackQuery.docs) {
                  final updateData = <String, dynamic>{};
                  if (status != null) {
                    updateData['orderStatus'] = status;
                  }
                  if (trackingLink != null &&
                      trackingLink.isNotEmpty &&
                      trackingLink != 'https://courierupdates.com/?awb=') {
                    updateData['trackingLink'] = trackingLink;
                  }
                  updateData['lastSyncedAt'] = FieldValue.serverTimestamp();

                  if (updateData.isNotEmpty) {
                    await doc.reference.update(updateData);
                    updatedCount++;
                    notFoundCount--; // Reduce not found count since we found it
                  }
                }
              }
            }
          }
        } else {
          print('⚠️ Order ID is null, skipping');
        }
      }

      print('🎉 Sync completed! Updated: $updatedCount, Not found: $notFoundCount');

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Sync completed! Updated: $updatedCount orders${notFoundCount > 0 ? ', Not found: $notFoundCount' : ''}',
            ),
            backgroundColor: updatedCount > 0 ? Colors.green : Colors.orange,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      print('💥 Sync error: $e');
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sync failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSyncing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Qikink Orders'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          // Sync button
          IconButton(
            icon: isSyncing
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : const Icon(Icons.sync),
            onPressed: isSyncing ? null : syncOrdersWithFirestore,
            tooltip: 'Sync with Firestore',
          ),
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => fetchOrders(),
            tooltip: 'Refresh Orders',
          ),
        ],
      ),
      body: Column(
        children: [
          // Page Navigation
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: currentPage > 1
                      ? () => fetchOrders(pageNo: currentPage - 1)
                      : null,
                  child: const Text('Previous'),
                ),
                Text(
                  'Page $currentPage',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: orders.length >= 10
                      ? () => fetchOrders(pageNo: currentPage + 1)
                      : null,
                  child: const Text('Next'),
                ),
              ],
            ),
          ),

          // Sync Status Banner (optional)
          if (isSyncing)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.blue[50],
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Syncing orders with Firestore...',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          // Orders List
          Expanded(
            child: _buildOrdersList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading orders',
              style: TextStyle(
                fontSize: 18,
                color: Colors.red[700],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => fetchOrders(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (orders.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No orders found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Orders from the last 90 days will appear here',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(order);
      },
    );
  }

  Widget _buildOrderCard(dynamic order) {
    // Cast to the correct type
    final Map<String, dynamic> orderData = Map<String, dynamic>.from(order as Map);

    final orderId = orderData['order_id']?.toString() ?? 'N/A';
    final orderNumber = orderData['number']?.toString() ?? 'N/A';
    final status = orderData['status']?.toString() ?? 'Unknown';
    final totalValue = orderData['total_order_value']?.toString() ?? '0';
    final createdOn = orderData['created_on']?.toString() ?? '';
    final paymentType = orderData['payment_type']?.toString() ?? 'N/A';
    final shippingType = orderData['shipping_type']?.toString() ?? 'N/A';

    // Parse date
    String formattedDate = 'N/A';
    if (createdOn.isNotEmpty) {
      try {
        final date = DateTime.parse(createdOn.replaceAll(' ', 'T'));
        formattedDate = DateFormat('MMM dd, yyyy HH:mm').format(date);
      } catch (e) {
        formattedDate = createdOn;
      }
    }

    // Get status color
    Color statusColor = _getStatusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: ExpansionTile(
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #$orderNumber',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹$totalValue',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Order ID', orderId),
                _buildDetailRow('Payment Type', paymentType),
                _buildDetailRow('Shipping Type', shippingType),

                // Shipping Information
                if (orderData['shipping'] != null) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Shipping Details',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildShippingDetails(orderData['shipping']),
                ],

                // Line Items
                if (orderData['line_items'] != null) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Items',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildLineItems(orderData['line_items']),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShippingDetails(dynamic shipping) {
    // Cast to the correct type
    final Map<String, dynamic> shippingData = Map<String, dynamic>.from(shipping as Map);

    final firstName = shippingData['first_name']?.toString() ?? '';
    final lastName = shippingData['last_name']?.toString() ?? '';
    final phone = shippingData['phone']?.toString() ?? '';
    final city = shippingData['city']?.toString() ?? '';
    final zip = shippingData['zip']?.toString() ?? '';
    final province = shippingData['province']?.toString() ?? '';
    final trackingLink = shippingData['tracking_link']?.toString();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (firstName.isNotEmpty || lastName.isNotEmpty)
            Text(
              '$firstName $lastName'.trim(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          if (phone.isNotEmpty) Text('Phone: $phone'),
          if (city.isNotEmpty || zip.isNotEmpty || province.isNotEmpty)
            Text('$city, $province $zip'),
          if (trackingLink != null && trackingLink.isNotEmpty) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Tracking: $trackingLink')),
                );
              },
              child: Text(
                'Track Package',
                style: TextStyle(
                  color: Colors.blue[600],
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLineItems(List<dynamic> lineItems) {
    return Column(
      children: lineItems.map<Widget>((item) {
        // Cast each item to the correct type
        final Map<String, dynamic> itemData = Map<String, dynamic>.from(item as Map);

        final sku = itemData['sku']?.toString() ?? 'N/A';
        final quantity = itemData['quantity']?.toString() ?? '0';
        final price = itemData['price']?.toString() ?? '0';
        final designs = itemData['designs'] as List<dynamic>? ?? [];

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SKU: $sku',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Qty: $quantity × ₹$price',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (designs.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Designs:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ...designs.map<Widget>((design) {
                  // Cast each design to the correct type
                  final Map<String, dynamic> designData = Map<String, dynamic>.from(design as Map);

                  final designCode = designData['design_code']?.toString() ?? 'N/A';
                  final placement = designData['placement']?.toString() ?? 'N/A';
                  final width = designData['width_inches']?.toString() ?? 'N/A';
                  final height = designData['height_inches']?.toString() ?? 'N/A';

                  return Padding(
                    padding: const EdgeInsets.only(left: 16, top: 4),
                    child: Text(
                      '• $designCode ($placement) - ${width}"×${height}"',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'archived':
        return Colors.grey;
      case 'on hold':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }
}
