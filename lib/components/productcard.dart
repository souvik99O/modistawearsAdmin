import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:modistawearsadmin/pages/editproduct.dart';

class productcard extends StatelessWidget {
  int index;
  AsyncSnapshot<QuerySnapshot> snapshot;
  List<QueryDocumentSnapshot>? filteredProducts;

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  productcard({super.key, required this.snapshot, required this.index, this.filteredProducts});

  void showDeleteConfirmation(BuildContext context, Map<String, dynamic> productData) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          title: Text(
            "Delete Product",
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
          content: Text(
            "Are you sure you want to delete ${productData['name']}?",
            style: GoogleFonts.inter(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text("Cancel", style: GoogleFonts.inter()),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => Center(child: CircularProgressIndicator(color: darkJungleGreen)),
                );

                try {
                  String productId = productData['productid'];
                  List<String> imageUrls = List<String>.from(productData['imageurl'] ?? []);

                  // Delete images from Firebase Storage
                  for (String imageUrl in imageUrls) {
                    try {
                      await FirebaseStorage.instance.refFromURL(imageUrl).delete();
                    } catch (e) {
                      print("Error deleting image: $e");
                    }
                  }

                  WriteBatch batch = FirebaseFirestore.instance.batch();

                  // Delete from main product collections
                  batch.delete(FirebaseFirestore.instance.collection('products').doc(productId));
                  batch.delete(FirebaseFirestore.instance.collection('best_sellers').doc(productId));
                  batch.delete(FirebaseFirestore.instance.collection('new_arrivals').doc(productId));
                  batch.delete(FirebaseFirestore.instance.collection('display_products').doc(productId));

                  // Update display_theme collection - remove productId from product_ids array
                  QuerySnapshot displayThemeSnapshot = await FirebaseFirestore.instance
                      .collection('display_theme')
                      .where('product_ids', arrayContains: productId)
                      .get();

                  for (QueryDocumentSnapshot doc in displayThemeSnapshot.docs) {
                    batch.update(doc.reference, {
                      'product_ids': FieldValue.arrayRemove([productId])
                    });
                  }

                  // Update subcategories collection - remove productId from productIds array
                  QuerySnapshot subcategoriesSnapshot = await FirebaseFirestore.instance
                      .collection('subcategories')
                      .where('productIds', arrayContains: productId)
                      .get();

                  for (QueryDocumentSnapshot doc in subcategoriesSnapshot.docs) {
                    batch.update(doc.reference, {
                      'productIds': FieldValue.arrayRemove([productId])
                    });
                  }

                  // Commit all operations in a single batch
                  await batch.commit();

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Product deleted successfully from all collections!"),
                      backgroundColor: mediumJungleGreen,
                    ),
                  );

                } catch (e) {
                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Error: $e"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: Text("Delete", style: GoogleFonts.inter(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final productData = filteredProducts != null
        ? filteredProducts![index].data() as Map<String, dynamic>
        : snapshot.data?.docs[index].data() as Map<String, dynamic>;

    return Container(
      margin: EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: IntrinsicHeight(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image Column
              Container(
                width: 100,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: AspectRatio(
                    aspectRatio: 0.8,
                    child: CachedNetworkImage(
                      imageUrl: productData['imageurl']?.first ?? '',
                      placeholder: (context, url) => Container(
                        color: Colors.grey[200],
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: mediumJungleGreen,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[200],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_not_supported, size: 30, color: Colors.grey),
                            SizedBox(height: 4),
                            Text(
                              "No Image",
                              style: GoogleFonts.inter(
                                color: Colors.grey,
                                fontSize: 8,
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              SizedBox(width: 16),

              // Product Details Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Product Information
                    _infoRow("Name:", productData['name'] ?? 'Unknown'),
                    _infoRow("Id:", productData['productid'] ?? 'Unknown'),
                    _infoRow("Category:", productData['category']?.toString() ?? 'None'),
                    _infoRow("Stock:", "10(dummy)"),
                    _infoRow("Pending:", "5"),
                    _infoRow("Ordered:", "8"),
                    _infoRow("Price:", "₹${productData['priceBYcustomer']?.toString() ?? '0'}"),
                    _infoRow("POD Rate:", "₹${productData['pod rate']?.toString() ?? '0'}"),

                    SizedBox(height: 12),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => editproductpage(productid: productData['productid']),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: darkJungleGreen,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            child: Text(
                              "Edit",
                              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => showDeleteConfirmation(context, productData),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            child: Text(
                              "Delete",
                              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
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
        ),
      ),
    );
  }

  Widget _infoRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
        text: TextSpan(
          text: "$key ",
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
          children: [
            TextSpan(
              text: value,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: darkJungleGreen,
              ),
            )
          ],
        ),
      ),
    );
  }
}
