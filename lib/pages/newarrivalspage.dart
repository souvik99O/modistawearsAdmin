import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:modistawearsadmin/pages/BaseProductPage.dart';
import 'dart:math';


class addnewarrivals extends BaseProductPage {
  const addnewarrivals({Key? key}) : super(
    key: key,
    pageTitle: "Add New Arrivals",
    pageDescription: "Add products to new arrivals collection",
    collectionName: "new_arrivals",
    successMessage: "Product added to new arrivals successfully!",
  );

  @override
  State<addnewarrivals> createState() => _addnewarrivalsState();
}

class _addnewarrivalsState extends BaseProductPageState<addnewarrivals> {

  @override
  String generateProductId() {
    String prodid;
    String iterables = "ABCDEFGHIJKLMNOPQRSTUVWXYZ123456789";
    Random rand = Random();
    prodid = "new_${typecontroller.text[0].toUpperCase()}_${List.generate(5, (index) => iterables[rand.nextInt(iterables.length)]).join()}";
    return prodid;
  }

  @override
  Map<String, dynamic> buildProductData(String productId, List<String> imageUrls) {
    double discountPercentage = 0.0;
    if (discountcontroller.text.trim().isNotEmpty) {
      discountPercentage = double.tryParse(discountcontroller.text.trim()) ?? 0.0;
    }

    double originalPrice = double.tryParse(pricecountcontroller.text.trim()) ?? 0.0;
    double discountedPrice = originalPrice;
    if (discountPercentage > 0) {
      discountedPrice = originalPrice - (originalPrice * discountPercentage / 100);
    }

    return {
      'SKU': skuController.text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      "name": namecontroller.text.trim(),
      "category": selectedSubCategories,
      "description": descriptioncontroller.text.trim(),
      "longDescription": longdescriptioncontroller.text.trim(),
      "pod rate": podcontroller.text.trim(),
      "productid": productId,
      "additemcount": additemcountcontroller.text.trim(),
      "priceBYcustomer": pricecountcontroller.text.trim(),
      "sizes": checksizes(),
      "imageurl": imageUrls,
      "colors": checkcolors(),
      "discount": discountcontroller.text.trim(),
      "keyhighlights": fetchkeyhighlights(),
      "tags": checktags(),
      'subCategories': typecontroller.text.trim(),
      'isNewArrival': true,
      'arrivalDate': FieldValue.serverTimestamp(),
    };
  }

  @override
  bool validateSpecificFields() {
    // No additional validation needed for new arrivals
    return true;
  }

  @override
  Future<void> performAdditionalOperations(String productId, Map<String, dynamic> productData) async {
    // Update subcategories collection
    try {
      String subcategoryId = _generateSubcategoryId(typecontroller.text.trim());

      DocumentReference subcategoryRef = FirebaseFirestore.instance
          .collection('subcategories')
          .doc(subcategoryId);

      DocumentSnapshot subcategoryDoc = await subcategoryRef.get();

      if (subcategoryDoc.exists) {
        await subcategoryRef.update({
          'productIds': FieldValue.arrayUnion([productId])
        });
      } else {
        await subcategoryRef.set({
          'subcategoryid': subcategoryId,
          'subcategory_name': typecontroller.text.trim(),
          'productIds': [productId],
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print("Error updating subcategories collection: $e");
    }
  }

  String _generateSubcategoryId(String subcategoryName) {
    var matchingSubcategory = availableSubcategoriesFromFirestore
        .firstWhere((sub) => sub['subcategory_name'] == subcategoryName,
        orElse: () => {});

    if (matchingSubcategory.isNotEmpty) {
      return matchingSubcategory['subcategoryid'];
    }

    Map<String, String> subcategoryIdMap = {
      'classic_crew_tshirt': '01',
      'acid_wash_oversized_tee': '02',
      'acid_wash_hoodie': '03',
      'sweatshirt': '04',
      'terry_oversized_tee': '05',
    };

    return subcategoryIdMap[subcategoryName] ?? '99';
  }
}
