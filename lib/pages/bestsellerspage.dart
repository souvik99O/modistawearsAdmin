import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:modistawearsadmin/components/imagepreviewer.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modistawearsadmin/pages/statemanagement.dart';
import 'dart:typed_data';
import 'package:provider/provider.dart';

// Color extension for hex conversion
extension ColorHex on Color {
  static Color fromHex(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  String toHex({bool leadingHashSign = true}) => '${leadingHashSign ? '#' : ''}'
      '${alpha.toRadixString(16).padLeft(2, '0')}'
      '${red.toRadixString(16).padLeft(2, '0')}'
      '${green.toRadixString(16).padLeft(2, '0')}'
      '${blue.toRadixString(16).padLeft(2, '0')}';
}

class addbestsellers extends StatefulWidget {
  @override
  State<addbestsellers> createState() => _addbestsellersState();
}

class _addbestsellersState extends State<addbestsellers> {
  List<Uint8List> filebytesList = [];
  List<FilePickerResult> imgList = [];
  bool isLoading = false;

  List<String> imgnameList = [];
  List<String> imageurlList = [];
  TextEditingController namecontroller = TextEditingController();
  TextEditingController skuController = TextEditingController(); // Added SKU controller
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

  String? selectedCategory;

  // Color management
  List<Map<String, dynamic>> selectedColors = [];
  TextEditingController colorNameController = TextEditingController();
  Color? selectedColorValue;

  // Predefined colors with your specified color codes
  final List<Map<String, dynamic>> predefinedColors = [
    {'name': 'Brick Red', 'color': ColorHex.fromHex('#cb4154')},
    {'name': 'Charcoal Melange', 'color': ColorHex.fromHex('#36454f')},
    {'name': 'Coffee Brown', 'color': ColorHex.fromHex('#735c36')},
    {'name': 'Copper', 'color': ColorHex.fromHex('#B87333')},
    {'name': 'Flag Green', 'color': ColorHex.fromHex('#046A38')},
    {'name': 'Flamingo', 'color': ColorHex.fromHex('#FC8EAC')},
    {'name': 'Golden Yellow', 'color': ColorHex.fromHex('#FFB81C')},
    {'name': 'Jade', 'color': ColorHex.fromHex('#BCFFE7')},
    {'name': 'Mushroom', 'color': ColorHex.fromHex('#A89C90')},
    {'name': 'Off White', 'color': ColorHex.fromHex('#FAF9F6')},
    {'name': 'Orange', 'color': ColorHex.fromHex('#FF8C00')},
    {'name': 'Peach', 'color': ColorHex.fromHex('#FFDAB9')},
    {'name': 'Petrol Blue', 'color': ColorHex.fromHex('#046A38')},
    {'name': 'Purple', 'color': ColorHex.fromHex('#682860')},
    {'name': 'Sky Blue', 'color': ColorHex.fromHex('#00B5E2')},
    {'name': 'Steel Grey', 'color': ColorHex.fromHex('#494B4D')},
    {'name': 'Yellow', 'color': ColorHex.fromHex('#EED202')},
    {'name': 'White', 'color': ColorHex.fromHex('#FFFFFF')},
    {'name': 'Black', 'color': ColorHex.fromHex('#000000')},
    {'name': 'Olive Green', 'color': ColorHex.fromHex('#535724')},
    {'name': 'Coral', 'color': ColorHex.fromHex('#FF7F50')},
    {'name': 'Lavender', 'color': ColorHex.fromHex('#BCADE0')},
    {'name': 'Light Pink', 'color': ColorHex.fromHex('#FFB6C1')},
    {'name': 'Mint', 'color': ColorHex.fromHex('#7AEBE9')},
    {'name': 'Baby Blue', 'color': ColorHex.fromHex('#89CFF0')},
    {'name': 'Mustard Yellow', 'color': ColorHex.fromHex('#FFCD58')},
    {'name': 'Maroon', 'color': ColorHex.fromHex('#800000')},
    {'name': 'Royal Blue', 'color': ColorHex.fromHex('#112A73')},
    {'name': 'Grey Melange', 'color': ColorHex.fromHex('#CCCAC9')},
    {'name': 'Navy', 'color': ColorHex.fromHex('#202A44')},
  ];

  // Sub categories - now these are the main categories (as arrays)
  List<String> availableSubCategories = [
    'couple',
    'healthfreak',
    'traveller',
    'genz',
  ];

  List<String> selectedSubCategories = [];

  // Dynamic subcategories from Firestore
  List<Map<String, dynamic>> availableSubcategoriesFromFirestore = [];
  bool isLoadingSubcategories = true;

  bool vxxl = false;
  bool vxl = false;
  bool vl = false;
  bool vm = false;
  bool vs = false;
  bool vxs = false;

  @override
  void initState() {
    super.initState();
    fetchSubcategoriesFromFirestore();
  }

  // Function to fetch subcategories from Firestore
  Future<void> fetchSubcategoriesFromFirestore() async {
    try {
      setState(() {
        isLoadingSubcategories = true;
      });

      QuerySnapshot subcategorySnapshot = await FirebaseFirestore.instance
          .collection('subcategories')
          .orderBy('createdAt')
          .get();

      List<Map<String, dynamic>> fetchedSubcategories = [];

      for (var doc in subcategorySnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        fetchedSubcategories.add({
          'id': doc.id,
          'subcategoryid': data['subcategoryid'] ?? doc.id,
          'subcategory_name': data['subcategory_name'] ?? 'Unknown',
          'description': data['description'] ?? '',
        });
      }

      setState(() {
        availableSubcategoriesFromFirestore = fetchedSubcategories;
        isLoadingSubcategories = false;
      });
    } catch (e) {
      print("Error fetching subcategories: $e");
      setState(() {
        isLoadingSubcategories = false;
      });
    }
  }

  // Function to format subcategory name for display
  String formatSubcategoryName(String name) {
    if (name.isEmpty) return 'Unknown Category';

    return name
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isNotEmpty
        ? word[0].toUpperCase() + word.substring(1).toLowerCase()
        : '')
        .join(' ');
  }

  // SKU uniqueness check
  Future<bool> _checkSKUExists(String sku) async {
    try {
      // Check in main products collection
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('sku', isEqualTo: sku.toUpperCase())
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) return true;

      // Check in best_sellers collection
      QuerySnapshot bestSellersSnapshot = await FirebaseFirestore.instance
          .collection('best_sellers')
          .where('sku', isEqualTo: sku.toUpperCase())
          .limit(1)
          .get();

      return bestSellersSnapshot.docs.isNotEmpty;
    } catch (e) {
      print("Error checking SKU: $e");
      return false;
    }
  }

  // SKU format validation
  bool _isValidSKU(String sku) {
    // Basic SKU validation - adjust pattern as needed
    // This example expects format like: ABC-123-DEF or ABC123DEF
    RegExp skuPattern = RegExp(r'^[A-Z0-9\-_]{3,20}$');
    return skuPattern.hasMatch(sku.toUpperCase());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Best sellers Collection"),),
      body: Consumer<statemanagement>(
        builder: (context, c, child) => Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Align(
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  //------------------------------ui of image upload section--------------------------------
                  DottedBorder(
                    borderType: BorderType.RRect,
                    radius: const Radius.circular(10),
                    dashPattern: const [7, 5],
                    color: Colors.grey,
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
                              color: Colors.black54,
                              onPressed: () {
                                pickimages();
                              },
                            ),
                            const Text(
                              "Browse Or Drop Product Images Here.",
                              style: TextStyle(fontSize: 20, color: Colors.grey),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 20),

                  // Display multiple image previews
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
                                imagename: imgnameList[index],
                                filebytes: filebytes),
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

                  const SizedBox(height: 35),

                  //------------------------------ui of basic product details with SKU---------------------------
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  "Product Name",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*", style: TextStyle(color: Colors.red)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: namecontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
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
                                const Text(
                                  "SKU",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*", style: TextStyle(color: Colors.red)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: skuController,
                              decoration: InputDecoration(
                                hintText: "e.g., TSH-001-BLK-M",
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  "Sub Category",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*", style: TextStyle(color: Colors.red)),
                                SizedBox(width: 10),
                                // Refresh button to reload subcategories
                                IconButton(
                                  onPressed: fetchSubcategoriesFromFirestore,
                                  icon: Icon(Icons.refresh, color: Colors.blue),
                                  iconSize: 20,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 300, // Fixed height for scrollable area
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: isLoadingSubcategories
                                  ? Center(
                                child: CircularProgressIndicator(),
                              )
                                  : availableSubcategoriesFromFirestore.isEmpty
                                  ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.category_outlined,
                                        size: 48, color: Colors.grey),
                                    SizedBox(height: 8),
                                    Text(
                                      "No subcategories found",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                    SizedBox(height: 8),
                                    ElevatedButton(
                                      onPressed: fetchSubcategoriesFromFirestore,
                                      child: Text("Retry"),
                                    ),
                                  ],
                                ),
                              )
                                  : SingleChildScrollView(
                                child: Column(
                                  children: availableSubcategoriesFromFirestore
                                      .map((subcategory) {
                                    return RadioListTile<String>(
                                      title: Text(
                                        formatSubcategoryName(
                                            subcategory['subcategory_name']),
                                      ),
                                      subtitle: subcategory['description'].isNotEmpty
                                          ? Text(
                                        subcategory['description'],
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      )
                                          : null,
                                      value: subcategory['subcategory_name'],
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
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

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
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*", style: TextStyle(color: Colors.red)),
                              ],
                            ),
                            SizedBox(height: 8),
                            TextField(
                              controller: podcontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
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
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*", style: TextStyle(color: Colors.red)),
                              ],
                            ),
                            SizedBox(height: 8),
                            TextField(
                              controller: pricecountcontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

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
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                Text("*", style: TextStyle(color: Colors.red)),
                              ],
                            ),
                            SizedBox(height: 8),
                            TextField(
                              controller: additemcountcontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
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
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 8),
                            TextField(
                              controller: descriptioncontroller,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  //------------------------------ui of additional product details---------------------
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Washcare",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            TextField(
                              controller: longdescriptioncontroller,
                              maxLines: 3,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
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
                                  "Discount (%)",
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            TextField(
                              controller: discountcontroller,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none),
                                focusColor: Colors.white70,
                                hoverColor: Colors.white70,
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  //------------------------------ui of key highlights------------------------------
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Key Highlights",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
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
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 8),
                                TextField(
                                  controller: designController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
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
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 8),
                                TextField(
                                  controller: fitController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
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
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 8),
                                TextField(
                                  controller: neckController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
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
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 8),
                                TextField(
                                  controller: occasionController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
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
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 8),
                                TextField(
                                  controller: sleevestyleController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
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
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 8),
                                TextField(
                                  controller: washcareController,
                                  decoration: InputDecoration(
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusColor: Colors.white70,
                                    hoverColor: Colors.white70,
                                    contentPadding: const EdgeInsets.all(10),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: InputBorder.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  //------------------------------Enhanced Color Selection Section---------------------------
                  _buildColorSelectionSection(),

                  SizedBox(height: 20),

                  //------------------------------ui of category section (now checkboxes)--------------------
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            "Category",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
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
                        children: availableSubCategories.map((category) {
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
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  //------------------------------ui of tags section---------------------------
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Tags (comma separated)",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      TextField(
                        controller: tagsController,
                        decoration: InputDecoration(
                          hintText: "trendy, casual, summer",
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none),
                          focusColor: Colors.white70,
                          hoverColor: Colors.white70,
                          contentPadding: const EdgeInsets.all(10),
                          filled: true,
                          fillColor: Colors.white,
                          border: InputBorder.none,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 25),

                  //------------------------------ui of sizes section--------------------------
                  Row(
                    children: [
                      Text(
                        "Sizes Available : ",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                      Text("XXL"),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vxl,
                        onChanged: (value) {
                          setState(() {
                            vxl = !vxl;
                          });
                        },
                      ),
                      Text("XL"),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vl,
                        onChanged: (value) {
                          setState(() {
                            vl = !vl;
                          });
                        },
                      ),
                      Text("L"),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vm,
                        onChanged: (value) {
                          setState(() {
                            vm = !vm;
                          });
                        },
                      ),
                      Text("M"),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vs,
                        onChanged: (value) {
                          setState(() {
                            vs = !vs;
                          });
                        },
                      ),
                      Text("S"),
                      SizedBox(width: 10),
                      Checkbox(
                        value: vxs,
                        onChanged: (value) {
                          setState(() {
                            vxs = !vxs;
                          });
                        },
                      ),
                      Text("XS"),
                    ],
                  ),

                  SizedBox(height: 25),

                  //------------------------------submit button section----------------------
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : () {
                        addproducttodb();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        disabledBackgroundColor: Colors.grey,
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
                            "Saving...",
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      )
                          : Text(
                        "Submit",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Enhanced Color Selection Widget
  Widget _buildColorSelectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Available Colors",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),

        // Color addition section
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey.shade50,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Add New Color",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 12),

              // Predefined colors grid
              Text(
                "Quick Select:",
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 10, // 10 colors per row
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  childAspectRatio: 1,
                ),
                itemCount: predefinedColors.length,
                itemBuilder: (context, index) {
                  final colorData = predefinedColors[index];
                  return Tooltip(
                    message: colorData['name'],
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedColorValue = colorData['color'];
                          colorNameController.text = colorData['name'];
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: colorData['color'],
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: selectedColorValue == colorData['color']
                                ? Colors.blue
                                : Colors.grey.shade300,
                            width: selectedColorValue == colorData['color'] ? 2 : 1,
                          ),
                        ),
                        child: (colorData['name'] == 'White' || colorData['name'] == 'Off White')
                            ? Icon(Icons.palette, size: 16, color: Colors.grey[400])
                            : null,
                      ),
                    ),
                  );
                },
              ),

              SizedBox(height: 16),

              // Custom color picker section
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: colorNameController,
                      decoration: InputDecoration(
                        labelText: "Color Name",
                        hintText: "e.g., Navy Blue",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        contentPadding: EdgeInsets.all(12),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),

                  GestureDetector(
                    onTap: _showColorPicker,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: selectedColorValue ?? Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                      child: selectedColorValue == null
                          ? Icon(Icons.color_lens, color: Colors.grey[600])
                          : null,
                    ),
                  ),

                  SizedBox(width: 12),

                  ElevatedButton(
                    onPressed: _addColor,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    child: Text(
                      "Add",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        SizedBox(height: 16),

        // Selected colors display
        if (selectedColors.isNotEmpty) ...[
          Text(
            "Selected Colors:",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: selectedColors.asMap().entries.map((entry) {
              int index = entry.key;
              Map<String, dynamic> colorData = entry.value;
              Color color = ColorHex.fromHex(colorData['hex']);

              return Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      colorData['name'],
                      style: TextStyle(fontSize: 12),
                    ),
                    SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _removeColor(index),
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Pick a Color"),
        content: Container(
          width: 300,
          height: 400,
          child: SingleChildScrollView(
            child: Column(
              children: [
                ...Colors.primaries.map((color) {
                  return Container(
                    margin: EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        for (int shade in [100, 300, 500, 700, 900])
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedColorValue = color[shade] ?? color;
                                });
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: 40,
                                color: color[shade] ?? color,
                                margin: EdgeInsets.only(right: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
        ],
      ),
    );
  }

  void _addColor() {
    if (colorNameController.text.trim().isEmpty || selectedColorValue == null) {
      _showErrorSnackBar("Please enter a color name and select a color");
      return;
    }

    bool colorExists = selectedColors.any(
          (color) => color['name'].toLowerCase() == colorNameController.text.trim().toLowerCase(),
    );

    if (colorExists) {
      _showErrorSnackBar("Color name already exists");
      return;
    }

    setState(() {
      selectedColors.add({
        'name': colorNameController.text.trim(),
        'hex': selectedColorValue!.toHex(),
      });

      colorNameController.clear();
      selectedColorValue = null;
    });

    _showSuccessSnackBar("Color added successfully");
  }

  void _removeColor(int index) {
    setState(() {
      selectedColors.removeAt(index);
    });
  }

  // Updated checkcolors method to return structured color data
  List<Map<String, String>> checkcolors() {
    return selectedColors.map((color) => {
      'name': color['name'] as String,
      'hex': color['hex'] as String,
    }).toList();
  }

  // Rest of your existing methods remain the same...
  String productidgenerator() {
    String prodid;
    String iterables = "ABCDEFGHIJKLMNOPQRSTUVWXYZ123456789";
    Random rand = Random();
    prodid = "prd_${typecontroller.text.isNotEmpty ? typecontroller.text[0].toUpperCase() : 'X'}_${List.generate(5, (index) => iterables[rand.nextInt(iterables.length)]).join()}";
    return prodid;
  }

  List checksizes() {
    List sizes = [];
    if (vxxl == true) sizes.add("XXL");
    if (vxl == true) sizes.add("XL");
    if (vl == true) sizes.add("L");
    if (vm == true) sizes.add("M");
    if (vs == true) sizes.add("S");
    if (vxs == true) sizes.add("XS");
    return sizes;
  }

  List<String> checktags() {
    if (tagsController.text.isEmpty) {
      return [];
    }
    return tagsController.text.split(',').map((tag) => tag.trim()).toList();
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

  void _showAddSubCategoryDialog() {
    TextEditingController subCategoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Add New Category"),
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
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                String newCategory = subCategoryController.text.trim();
                if (newCategory.isNotEmpty && !availableSubCategories.contains(newCategory)) {
                  setState(() {
                    availableSubCategories.add(newCategory);
                  });
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Category '$newCategory' added successfully!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error picking images: $e"),
          backgroundColor: Colors.red,
        ),
      );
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

  // Updated validation with SKU checks
  bool validateForm() {
    if (namecontroller.text.trim().isEmpty) {
      _showErrorSnackBar("Product name is required");
      return false;
    }

    // SKU validation
    if (skuController.text.trim().isEmpty) {
      _showErrorSnackBar("SKU is required");
      return false;
    }

    // Optional: Add SKU format validation
    if (!_isValidSKU(skuController.text.trim())) {
      _showErrorSnackBar("Please enter a valid SKU format (3-20 characters, letters, numbers, hyphens, underscores)");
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
    if (additemcountcontroller.text.trim().isEmpty) {
      _showErrorSnackBar("Count is required");
      return false;
    }
    if (filebytesList.isEmpty) {
      _showErrorSnackBar("At least one product image is required");
      return false;
    }
    if (checksizes().isEmpty) {
      _showErrorSnackBar("Please select at least one size");
      return false;
    }
    if (selectedColors.isEmpty) {
      _showErrorSnackBar("Please add at least one color");
      return false;
    }
    return true;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Function to update subcategories collection
  Future<void> updateSubcategoriesCollection(String productId, String subcategoryName) async {
    try {
      String subcategoryId = _generateSubcategoryId(subcategoryName);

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
          'subcategory_name': subcategoryName,
          'productIds': [productId],
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print("Error updating subcategories collection: $e");
      throw Exception('Error updating subcategories: $e');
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

  Future<void> addproducttodb() async {
    if (!validateForm()) {
      return;
    }

    // Check SKU uniqueness before proceeding
    bool skuExists = await _checkSKUExists(skuController.text.trim());
    if (skuExists) {
      _showErrorSnackBar("SKU already exists. Please use a different SKU.");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      List<String> imageUrls = await uploadImagesToStorage();
      String productId = productidgenerator();

      double discountPercentage = 0.0;
      if (discountcontroller.text.trim().isNotEmpty) {
        discountPercentage = double.tryParse(discountcontroller.text.trim()) ?? 0.0;
      }

      double originalPrice = double.tryParse(pricecountcontroller.text.trim()) ?? 0.0;
      double discountedPrice = originalPrice;
      if (discountPercentage > 0) {
        discountedPrice = originalPrice - (originalPrice * discountPercentage / 100);
      }

      Map<String, dynamic> productData = {
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        "name": namecontroller.text.trim(),
        "sku": skuController.text.trim().toUpperCase(), // Added SKU field
        "category": selectedSubCategories,
        "description": descriptioncontroller.text.trim(),
        "longDescription": longdescriptioncontroller.text.trim(),
        "pod rate": podcontroller.text.trim(),
        "productid": productId,
        "additemcount": additemcountcontroller.text.trim(),
        "priceBYcustomer": pricecountcontroller.text.trim(),
        "originalPrice": originalPrice.toString(),
        "discountedPrice": discountedPrice.toString(),
        "discountPercentage": discountPercentage.toString(),
        "sizes": checksizes(),
        "imageurl": imageUrls,
        "colors": checkcolors(), // Now returns structured color data
        "discount": discountcontroller.text.trim(),
        "keyhighlights": fetchkeyhighlights(),
        "tags": checktags(),
        'subCategories': typecontroller.text.trim(),
        'isBestSeller': true,
      };

      await FirebaseFirestore.instance
          .collection('best_sellers')
          .doc(productId)
          .set(productData);

      await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .set(productData);

      await updateSubcategoriesCollection(productId, typecontroller.text.trim());

      _clearForm();

      _showSuccessSnackBar("Product added to both collections and subcategories updated successfully!");

    } catch (e) {
      _showErrorSnackBar("Error adding product: $e");
      print("Error adding product: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _clearForm() {
    setState(() {
      tagsController.clear();
      namecontroller.clear();
      skuController.clear(); // Clear SKU controller
      typecontroller.clear();
      descriptioncontroller.clear();
      longdescriptioncontroller.clear();
      podcontroller.clear();
      additemcountcontroller.clear();
      pricecountcontroller.clear();
      discountcontroller.clear();
      designController.clear();
      fitController.clear();
      neckController.clear();
      occasionController.clear();
      sleevestyleController.clear();
      washcareController.clear();
      colorNameController.clear();

      filebytesList.clear();
      imgnameList.clear();
      imgList.clear();
      imageurlList.clear();

      selectedSubCategories.clear();
      selectedColors.clear();
      selectedCategory = null;
      selectedColorValue = null;

      vxxl = false;
      vxl = false;
      vl = false;
      vm = false;
      vs = false;
      vxs = false;

      isLoading = false;
    });

    final stateManager = Provider.of<statemanagement>(context, listen: false);
    stateManager.flag = 0;
  }
}
