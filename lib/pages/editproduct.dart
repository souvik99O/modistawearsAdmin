import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';
import 'package:modistawearsadmin/components/imagepreviewer.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modistawearsadmin/pages/statemanagement.dart';
import 'package:provider/provider.dart';

class editproductpage extends StatefulWidget {
  String productid;

  editproductpage({required this.productid});

  @override
  State<editproductpage> createState() => _editproductpageState();
}

class _editproductpageState extends State<editproductpage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Image management variables
  List<String> existingImageUrls = [];
  List<bool> imagesToDelete = [];
  List<Uint8List> filebytesList = [];
  List<FilePickerResult> imgList = [];
  List<String> imgnameList = [];
  List<String> imageurlList = [];
  bool isLoading = false;

  // Form controllers
  TextEditingController namecontroller = TextEditingController();
  TextEditingController typecontroller = TextEditingController();
  TextEditingController descriptioncontroller = TextEditingController();
  TextEditingController longdescriptioncontroller = TextEditingController();
  TextEditingController podcontroller = TextEditingController();
  TextEditingController additemcountcontroller = TextEditingController();
  TextEditingController pricecountcontroller = TextEditingController();
  TextEditingController discountcontroller = TextEditingController();

  // Key highlights controllers
  TextEditingController designController = TextEditingController();
  TextEditingController fitController = TextEditingController();
  TextEditingController neckController = TextEditingController();
  TextEditingController occasionController = TextEditingController();
  TextEditingController sleevestyleController = TextEditingController();
  TextEditingController washcareController = TextEditingController();
  TextEditingController tagsController = TextEditingController();
  TextEditingController colorsController = TextEditingController();

  // Category and subcategory variables - NOW DYNAMIC
  String? selectedCategory;
  List<Map<String, dynamic>> availableSubCategories = []; // Changed to dynamic list
  List<String> selectedSubCategories = [];
  bool isLoadingSubCategories = false;

  // Size variables
  bool vxxl = false;
  bool vxl = false;
  bool vl = false;
  bool vm = false;
  bool vs = false;
  bool vxs = false;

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

    // Load subcategories first, then fetch product data
    loadSubCategories().then((_) {
      fetchandpopulatetheform();
    });
  }

  // NEW: Method to fetch subcategories from Firestore
  Future<void> loadSubCategories() async {
    setState(() {
      isLoadingSubCategories = true;
    });

    try {
      final QuerySnapshot subcategoriesSnapshot = await FirebaseFirestore.instance
          .collection('subcategories')
          .orderBy('subcategory_name')
          .get();

      setState(() {
        availableSubCategories = subcategoriesSnapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return {
            'id': doc.id,
            'subcategoryid': data['subcategoryid'] ?? '',
            'subcategory_name': data['subcategory_name'] ?? '',
            'description': data['description'] ?? '',
            'theme_image': data['theme_image'] ?? '',
            'productIds': data['productIds'] ?? [],
          };
        }).toList();
        isLoadingSubCategories = false;
      });

      print("Loaded ${availableSubCategories.length} subcategories");
    } catch (e) {
      print("Error loading subcategories: $e");
      setState(() {
        isLoadingSubCategories = false;
      });
      _showErrorSnackBar("Error loading subcategories: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade400, Colors.green.shade600],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.edit_rounded, color: Colors.white, size: 24),
            ),
            SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Product',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  'Update product information',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              loadSubCategories();
            },
            icon: Icon(Icons.refresh_rounded, color: Colors.grey[700]),
            tooltip: "Refresh Subcategories",
          ),
          SizedBox(width: 8),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Consumer<statemanagement>(
          builder: (context, c, child) => SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade400, Colors.green.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.edit_rounded, color: Colors.white, size: 32),
                      SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Edit Product',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Product ID: ${widget.productid}',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),

                // Display existing images section
                buildExistingImagesSection(),

                // Image upload section
                DottedBorder(
                  borderType: BorderType.RRect,
                  radius: const Radius.circular(10),
                  dashPattern: const [7, 5],
                  color: Colors.green,
                  strokeWidth: 1.5,
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.white,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: Icon(Icons.add, size: 50),
                            color: Colors.green,
                            onPressed: () {
                              pickimages();
                            },
                          ),
                          Text(
                            "Browse Or Drop Additional Product Images Here.",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // Display new image previews
                if (c.flag == 1 && filebytesList.isNotEmpty)
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: filebytesList.asMap().entries.map((entry) {
                      int index = entry.key;
                      Uint8List filebytes = entry.value;
                      return Stack(
                        children: [
                          imagepreviewer(
                              imagename: imgnameList[index], filebytes: filebytes),
                          Positioned(
                            top: 5,
                            right: 5,
                            child: GestureDetector(
                              onTap: () => removeImage(index),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),

                SizedBox(height: 35),

                // Product Name and Category Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Product Name",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text("*", style: TextStyle(color: Colors.red)),
                            ],
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: namecontroller,
                            decoration: InputDecoration(
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.green),
                              ),
                              contentPadding: EdgeInsets.all(10),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            style: GoogleFonts.poppins(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 20),
                    Expanded(
                      child: buildDynamicSubCategoriesSection(),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                // POD Rate and Customer Price
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "POD Rate",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text("*", style: TextStyle(color: Colors.red)),
                            ],
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: podcontroller,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.green),
                              ),
                              contentPadding: EdgeInsets.all(10),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            style: GoogleFonts.poppins(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Customer Price",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text("*", style: TextStyle(color: Colors.red)),
                            ],
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: pricecountcontroller,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.green),
                              ),
                              contentPadding: EdgeInsets.all(10),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            style: GoogleFonts.poppins(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                // Count and Description
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Count",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text("*", style: TextStyle(color: Colors.red)),
                            ],
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: additemcountcontroller,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.green),
                              ),
                              contentPadding: EdgeInsets.all(10),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            style: GoogleFonts.poppins(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Product Description",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: descriptioncontroller,
                            decoration: InputDecoration(
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.green),
                              ),
                              contentPadding: EdgeInsets.all(10),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            style: GoogleFonts.poppins(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                // Washcare and Discount
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Washcare",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: longdescriptioncontroller,
                            maxLines: 3,
                            decoration: InputDecoration(
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.green),
                              ),
                              contentPadding: EdgeInsets.all(10),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            style: GoogleFonts.poppins(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Discount (%)",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: discountcontroller,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Colors.green),
                              ),
                              contentPadding: EdgeInsets.all(10),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            style: GoogleFonts.poppins(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                buildKeyHighlightsSection(),
                buildColorsAndTagsSection(),
                buildCategoriesSection(),
                buildSizesSection(),

                SizedBox(height: 25),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () {
                      if (validateForm()) {
                        addproducttodb();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      disabledBackgroundColor: Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isLoading
                        ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          "Updating...",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    )
                        : Text(
                      "Update Product",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // NEW: Dynamic subcategories section that fetches from Firestore
  Widget buildDynamicSubCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Sub Category",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text("*", style: TextStyle(color: Colors.red)),
            Spacer(),
            if (isLoadingSubCategories)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
        SizedBox(height: 8),
        Container(
          height: 200,
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: isLoadingSubCategories
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.green),
                SizedBox(height: 10),
                Text(
                  "Loading subcategories...",
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
              ],
            ),
          )
              : availableSubCategories.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.category_outlined, size: 40, color: Colors.grey),
                SizedBox(height: 10),
                Text(
                  "No subcategories found",
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                ),
                TextButton(
                  onPressed: loadSubCategories,
                  child: Text("Retry", style: GoogleFonts.poppins(color: Colors.green)),
                ),
              ],
            ),
          )
              : SingleChildScrollView(
            child: Column(
              children: availableSubCategories.map((subcategory) {
                String subcategoryName = subcategory['subcategory_name'];
                return RadioListTile<String>(
                  title: Row(
                    children: [
                      // Show theme image if available
                      if (subcategory['theme_image'] != null &&
                          subcategory['theme_image'].toString().isNotEmpty)
                        Container(
                          width: 30,
                          height: 30,
                          margin: EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: Image.network(
                              subcategory['theme_image'],
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(Icons.category, size: 20, color: Colors.grey);
                              },
                            ),
                          ),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subcategoryName,
                              style: GoogleFonts.poppins(fontSize: 14),
                            ),
                            if (subcategory['description'] != null &&
                                subcategory['description'].toString().isNotEmpty)
                              Text(
                                subcategory['description'],
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  value: subcategoryName,
                  groupValue: selectedCategory,
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value;
                      typecontroller.text = value!;
                    });
                  },
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // Load existing images
  void loadExistingImages(List<String> imageUrls) async {
    setState(() {
      existingImageUrls = imageUrls;
      imagesToDelete = List.filled(imageUrls.length, false);
    });
  }

  // UPDATED: Fetch and populate form data with correct data type handling
  Future<void> fetchandpopulatetheform() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection("products")
          .where('productid', isEqualTo: widget.productid)
          .get();

      if (doc.docs.isNotEmpty) {
        print("Document found");
        final data = doc.docs[0].data();

        setState(() {
          namecontroller.text = data['name']?.toString() ?? '';
          podcontroller.text = data['pod rate']?.toString() ?? '';
          descriptioncontroller.text = data['description']?.toString() ?? '';
          longdescriptioncontroller.text = data['longDescription']?.toString() ?? '';
          pricecountcontroller.text = data['priceBYcustomer']?.toString() ?? '';
          discountcontroller.text = data['discount']?.toString() ?? '';
          additemcountcontroller.text = data['additemcount']?.toString() ?? '';

          // Load existing images
          if (data['imageurl'] != null && data['imageurl'] is List) {
            loadExistingImages(List<String>.from(data['imageurl']));
          }

          // Handle tags
          if (data['tags'] != null) {
            if (data['tags'] is List) {
              tagsController.text = (data['tags'] as List).join(', ');
            } else {
              tagsController.text = data['tags'].toString();
            }
          }

          // Handle colors
          if (data['colors'] != null) {
            if (data['colors'] is List) {
              colorsController.text = (data['colors'] as List).join(', ');
            } else {
              colorsController.text = data['colors'].toString();
            }
          }

          // Handle category
          if (data['category'] != null) {
            if (data['category'] is List) {
              selectedSubCategories = List<String>.from(data['category']);
            } else {
              selectedSubCategories = [data['category'].toString()];
            }
          }

          // UPDATED: Handle subCategories - check if it's String or List
          if (data['subCategories'] != null) {
            if (data['subCategories'] is String) {
              selectedCategory = data['subCategories'];
              typecontroller.text = data['subCategories'];
            } else if (data['subCategories'] is List) {
              List subCats = data['subCategories'] as List;
              if (subCats.isNotEmpty) {
                selectedCategory = subCats.first.toString();
                typecontroller.text = subCats.first.toString();
              }
            }
          }

          // Handle key highlights as a map with string values
          if (data['keyhighlights'] != null && data['keyhighlights'] is Map) {
            final highlights = Map<String, dynamic>.from(data['keyhighlights']);

            fitController.text = highlights['fit']?.toString() ?? '';
            designController.text = highlights['design']?.toString() ?? '';
            sleevestyleController.text = highlights['sleevestyle']?.toString() ?? '';
            occasionController.text = highlights['occasion']?.toString() ?? '';
            neckController.text = highlights['neck']?.toString() ?? '';
            washcareController.text = highlights['washcare']?.toString() ?? '';
          }

          // Handle sizes - list of strings
          if (data['sizes'] != null && data['sizes'] is List) {
            final sizes = List<String>.from(data['sizes']);
            vxxl = sizes.contains('XXL');
            vxl = sizes.contains('XL');
            vl = sizes.contains('L');
            vm = sizes.contains('M');
            vs = sizes.contains('S');
            vxs = sizes.contains('XS');
          }
        });
      } else {
        print("No document found");
        _showErrorSnackBar("Product not found");
      }
    } catch (e) {
      print("Error fetching product: $e");
      _showErrorSnackBar("Error loading product data: $e");
    }
  }

  // Enhanced update function with cross-collection updates
  Future<void> addproducttodb() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Upload new images if any
      List<String> newImageUrls = [];
      if (filebytesList.isNotEmpty) {
        newImageUrls = await uploadImagesToStorage();
      }

      // Get final image URLs (existing + new - deleted)
      List<String> finalImageUrls = getFinalImageUrls(newImageUrls);

      // Prepare product data with correct structure
      Map<String, dynamic> productData = {
        'updatedAt': FieldValue.serverTimestamp(),
        "name": namecontroller.text.trim(),
        "category": selectedSubCategories, // Array of selected categories
        "description": descriptioncontroller.text.trim(),
        "longDescription": longdescriptioncontroller.text.trim(),
        "pod rate": podcontroller.text.trim(),
        "additemcount": additemcountcontroller.text.trim(),
        "priceBYcustomer": pricecountcontroller.text.trim(),
        "sizes": checksizes(),
        "colors": checkcolors(),
        "discount": discountcontroller.text.trim(),
        "keyhighlights": fetchkeyhighlights(),
        "tags": checktags(),
        'subCategories': typecontroller.text.trim(), // String (subcategory)
        "imageurl": finalImageUrls,
      };

      // Update main products collection
      final productQuery = await FirebaseFirestore.instance
          .collection('products')
          .where('productid', isEqualTo: widget.productid)
          .get();

      if (productQuery.docs.isNotEmpty) {
        await productQuery.docs.first.reference.update(productData);

        // Update in new_arrivals if exists
        await updateInCollection('new_arrivals', productData);

        // Update in best_sellers if exists
        await updateInCollection('best_sellers', productData);

        _showSuccessSnackBar("Product updated successfully across all collections!");
        Navigator.pop(context);
      } else {
        _showErrorSnackBar("Product not found in main collection");
      }
    } catch (e) {
      _showErrorSnackBar("Error updating product: $e");
      print("Error updating product: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Helper function to update product in specific collection
  Future<void> updateInCollection(String collectionName, Map<String, dynamic> productData) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection(collectionName)
          .where('productid', isEqualTo: widget.productid)
          .get();

      if (query.docs.isNotEmpty) {
        await query.docs.first.reference.update(productData);
        print("Updated product in $collectionName collection");
      }
    } catch (e) {
      print("Error updating product in $collectionName: $e");
    }
  }

  // Method to get final image URLs (existing + new - deleted)
  List<String> getFinalImageUrls(List<String> newImageUrls) {
    List<String> finalUrls = [];

    // Add existing images that are not marked for deletion
    for (int i = 0; i < existingImageUrls.length; i++) {
      if (i < imagesToDelete.length && !imagesToDelete[i]) {
        finalUrls.add(existingImageUrls[i]);
      }
    }

    // Add new uploaded images
    finalUrls.addAll(newImageUrls);

    return finalUrls;
  }

  void markImageForDeletion(int index) {
    setState(() {
      imagesToDelete[index] = !imagesToDelete[index];
    });
  }

  Widget buildExistingImagesSection() {
    if (existingImageUrls.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Current Product Images",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: existingImageUrls.asMap().entries.map((entry) {
            int index = entry.key;
            String imageUrl = entry.value;
            bool isMarkedForDeletion = index < imagesToDelete.length ? imagesToDelete[index] : false;

            return Stack(
              children: [
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isMarkedForDeletion ? Colors.red : Colors.grey,
                      width: isMarkedForDeletion ? 3 : 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: Icon(Icons.error, color: Colors.red),
                        );
                      },
                    ),
                  ),
                ),
                if (isMarkedForDeletion)
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.red.withOpacity(0.7),
                    ),
                    child: Center(
                      child: Icon(Icons.delete, color: Colors.white, size: 40),
                    ),
                  ),
                Positioned(
                  top: 5,
                  right: 5,
                  child: GestureDetector(
                    onTap: () => markImageForDeletion(index),
                    child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isMarkedForDeletion ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        isMarkedForDeletion ? Icons.undo : Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  Widget buildKeyHighlightsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Key Highlights",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "GSM",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: designController,
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      contentPadding: EdgeInsets.all(10),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Fit",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: fitController,
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      contentPadding: EdgeInsets.all(10),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Neck",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: neckController,
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      contentPadding: EdgeInsets.all(10),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Occasion",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: occasionController,
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      contentPadding: EdgeInsets.all(10),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Sleeve Style",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: sleevestyleController,
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      contentPadding: EdgeInsets.all(10),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Fabric",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: washcareController,
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      contentPadding: EdgeInsets.all(10),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
      ],
    );
  }

  Widget buildColorsAndTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Colors (comma separated)",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: colorsController,
          decoration: InputDecoration(
            hintText: "Red, Blue, Green",
            hintStyle: GoogleFonts.poppins(color: Colors.grey),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.green),
            ),
            contentPadding: EdgeInsets.all(10),
            filled: true,
            fillColor: Colors.white,
          ),
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        SizedBox(height: 20),
        Text(
          "Tags (comma separated)",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: tagsController,
          decoration: InputDecoration(
            hintText: "trendy, casual, summer",
            hintStyle: GoogleFonts.poppins(color: Colors.grey),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.green),
            ),
            contentPadding: EdgeInsets.all(10),
            filled: true,
            fillColor: Colors.white,
          ),
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  Widget buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Category",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 10),
            IconButton(
              onPressed: _showAddSubCategoryDialog,
              icon: Icon(Icons.add_circle, color: Colors.green),
              iconSize: 30,
            ),
          ],
        ),
        SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 5,
          children: ['couple', 'healthfreak', 'traveller', 'genz'].map((category) {
            bool isSelected = selectedSubCategories.contains(category);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: isSelected,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedSubCategories.add(category);
                      } else {
                        selectedSubCategories.remove(category);
                      }
                    });
                  },
                ),
                Flexible(
                  child: Text(
                    category,
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  Widget buildSizesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Sizes Available : ",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 10),
            Checkbox(
              value: vxxl,
              onChanged: (value) {
                setState(() {
                  vxxl = !vxxl;
                });
              },
            ),
            Text("XXL", style: GoogleFonts.poppins(fontSize: 14)),
            SizedBox(width: 10),
            Checkbox(
              value: vxl,
              onChanged: (value) {
                setState(() {
                  vxl = !vxl;
                });
              },
            ),
            Text("XL", style: GoogleFonts.poppins(fontSize: 14)),
            SizedBox(width: 10),
            Checkbox(
              value: vl,
              onChanged: (value) {
                setState(() {
                  vl = !vl;
                });
              },
            ),
            Text("L", style: GoogleFonts.poppins(fontSize: 14)),
            SizedBox(width: 10),
            Checkbox(
              value: vm,
              onChanged: (value) {
                setState(() {
                  vm = !vm;
                });
              },
            ),
            Text("M", style: GoogleFonts.poppins(fontSize: 14)),
            SizedBox(width: 10),
            Checkbox(
              value: vs,
              onChanged: (value) {
                setState(() {
                  vs = !vs;
                });
              },
            ),
            Text("S", style: GoogleFonts.poppins(fontSize: 14)),
            SizedBox(width: 10),
            Checkbox(
              value: vxs,
              onChanged: (value) {
                setState(() {
                  vxs = !vxs;
                });
              },
            ),
            Text("XS", style: GoogleFonts.poppins(fontSize: 14)),
          ],
        ),
        SizedBox(height: 20),
      ],
    );
  }

  void _showAddSubCategoryDialog() {
    TextEditingController subCategoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Add New Category", style: GoogleFonts.poppins()),
          content: TextField(
            controller: subCategoryController,
            decoration: InputDecoration(
              hintText: "Enter category name",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Cancel", style: GoogleFonts.poppins()),
            ),
            ElevatedButton(
              onPressed: () {
                String newCategory = subCategoryController.text.trim();
                if (newCategory.isNotEmpty) {
                  setState(() {
                    selectedSubCategories.add(newCategory);
                  });
                  Navigator.of(context).pop();
                  _showSuccessSnackBar("Category '$newCategory' added successfully!");
                }
              },
              child: Text("Save", style: GoogleFonts.poppins()),
            ),
          ],
        );
      },
    );
  }

  // Helper methods
  List<String> checksizes() {
    List<String> sizes = [];
    if (vxxl == true) sizes.add("XXL");
    if (vxl == true) sizes.add("XL");
    if (vl == true) sizes.add("L");
    if (vm == true) sizes.add("M");
    if (vs == true) sizes.add("S");
    if (vxs == true) sizes.add("XS");
    return sizes;
  }

  List<String> checkcolors() {
    if (colorsController.text.isEmpty) return [];
    return colorsController.text.split(',').map((color) => color.trim()).toList();
  }

  Map<String, String> fetchkeyhighlights() {
    return {
      "design": designController.text.trim(),
      "fit": fitController.text.trim(),
      "neck": neckController.text.trim(),
      "occasion": occasionController.text.trim(),
      "sleevestyle": sleevestyleController.text.trim(),
      "washcare": washcareController.text.trim(),
    };
  }

  List<String> checktags() {
    if (tagsController.text.isEmpty) return [];
    return tagsController.text.split(',').map((tag) => tag.trim()).toList();
  }

  Future<void> pickimages() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final stateManager = Provider.of<statemanagement>(context, listen: false);

        setState(() {
          for (var file in result.files) {
            if (file.bytes != null) {
              filebytesList.add(file.bytes!);
              imgnameList.add(file.name);
              imgList.add(result);
            }
          }
        });

        stateManager.flag = 1;
      }
    } catch (e) {
      _showErrorSnackBar("Error picking images: $e");
    }
  }

  Future<List<String>> uploadImagesToStorage() async {
    List<String> downloadUrls = [];

    try {
      for (int i = 0; i < filebytesList.length; i++) {
        String fileName = '${DateTime.now().millisecondsSinceEpoch}_${imgnameList[i]}';
        Reference storageRef = FirebaseStorage.instance
            .ref()
            .child('product_images')
            .child(fileName);

        UploadTask uploadTask = storageRef.putData(filebytesList[i]);
        TaskSnapshot snapshot = await uploadTask;
        String downloadUrl = await snapshot.ref.getDownloadURL();
        downloadUrls.add(downloadUrl);
      }

      return downloadUrls;
    } catch (e) {
      throw Exception('Error uploading images: $e');
    }
  }

  void removeImage(int index) {
    setState(() {
      filebytesList.removeAt(index);
      imgnameList.removeAt(index);
      imgList.removeAt(index);
      if (imageurlList.length > index) {
        imageurlList.removeAt(index);
      }
    });
    final stateManager = Provider.of<statemanagement>(context, listen: false);
    if (filebytesList.isEmpty) {
      stateManager.flag = 0;
    }
  }

  bool validateForm() {
    if (namecontroller.text.trim().isEmpty) {
      _showErrorSnackBar("Product name is required");
      return false;
    }

    if (selectedCategory == null || selectedCategory!.isEmpty) {
      _showErrorSnackBar("Sub category is required");
      return false;
    }

    if (podcontroller.text.trim().isEmpty) {
      _showErrorSnackBar("POD rate is required");
      return false;
    }

    if (pricecountcontroller.text.trim().isEmpty) {
      _showErrorSnackBar("Customer price is required");
      return false;
    }

    if (existingImageUrls.isEmpty && filebytesList.isEmpty) {
      _showErrorSnackBar("At least one product image is required");
      return false;
    }

    return true;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    namecontroller.dispose();
    typecontroller.dispose();
    descriptioncontroller.dispose();
    longdescriptioncontroller.dispose();
    podcontroller.dispose();
    additemcountcontroller.dispose();
    pricecountcontroller.dispose();
    discountcontroller.dispose();
    designController.dispose();
    fitController.dispose();
    neckController.dispose();
    occasionController.dispose();
    sleevestyleController.dispose();
    washcareController.dispose();
    tagsController.dispose();
    colorsController.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
