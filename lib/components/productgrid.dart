// product_grid.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:modistawearsadmin/components/productcard.dart';

class ProductGrid extends StatelessWidget {
  final String? productType;

  // Constructor now only takes productType parameter
  const ProductGrid({Key? key, this.productType}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _getFilteredProductsStream(),
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No products found"));
        }

        return GridView.builder(
          itemCount: snapshot.data!.docs.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisSpacing: 5,
              mainAxisSpacing: 5,
              crossAxisCount: 2,
              childAspectRatio: 1.65
          ),
          itemBuilder: (context, index) => productcard(index: index, snapshot: snapshot),
        );
      },
    );
  }

  Stream<QuerySnapshot> _getFilteredProductsStream() {
    final productsRef = FirebaseFirestore.instance.collection("products");

    // If filtering by type
    if (productType != null && productType!.isNotEmpty) {
      return productsRef.where('category', arrayContains: productType).snapshots();
    }

    // No filter, return all products
    return productsRef.snapshots();
  }
}