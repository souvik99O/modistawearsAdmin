import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:modistawearsadmin/components/imagepreviewer.dart';
import 'package:modistawearsadmin/pages/statemanagement.dart';
import 'package:provider/provider.dart';
import 'dart:math';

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

abstract class BaseProductPage extends StatefulWidget {
  final String pageTitle;
  final String pageDescription;
  final String collectionName;
  final String successMessage;

  const BaseProductPage({
    Key? key,
    required this.pageTitle,
    required this.pageDescription,
    required this.collectionName,
    required this.successMessage,
  }) : super(key: key);
}

abstract class BaseProductPageState<T extends BaseProductPage> extends State<T>
    with TickerProviderStateMixin {

  // Animation Controllers
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;
  bool isLoading = false;

  // Color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  // Image handling
  List<Uint8List> filebytesList = [];
  List<FilePickerResult> imgList = [];
  List<String> imgnameList = [];
  List<String> imageurlList = [];

  // Common controllers
  TextEditingController namecontroller = TextEditingController();
  TextEditingController skuController = TextEditingController(); // Added SKU controller
  TextEditingController typecontroller = TextEditingController();
  TextEditingController descriptioncontroller = TextEditingController();
  TextEditingController longdescriptioncontroller = TextEditingController();
  TextEditingController podcontroller = TextEditingController();
  TextEditingController additemcountcontroller = TextEditingController();
  TextEditingController pricecountcontroller = TextEditingController();
  TextEditingController discountcontroller = TextEditingController();
  TextEditingController designController = TextEditingController();
  TextEditingController fitController = TextEditingController();
  TextEditingController neckController = TextEditingController();
  TextEditingController occasionController = TextEditingController();
  TextEditingController sleevestyleController = TextEditingController();
  TextEditingController washcareController = TextEditingController();
  TextEditingController tagsController = TextEditingController();

  // Color management
  List<Map<String, dynamic>> selectedColors = [];
  TextEditingController colorNameController = TextEditingController();
  Color? selectedColorValue;

  String? selectedCategory;
  List<String> selectedSubCategories = [];
  List<String> availableSubCategories = ['couple', 'healthfreak', 'traveller', 'genz'];
  List<Map<String, dynamic>> availableSubcategoriesFromFirestore = [];
  bool isLoadingSubcategories = true;

  // Size selections
  bool vxxl = false, vxl = false, vl = false, vm = false, vs = false, vxs = false;

  // Predefined colors for quick selection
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
    {'name': 'Light Baby Pink', 'color': ColorHex.fromHex('#FFB6C1')},
    {'name': 'Mint', 'color': ColorHex.fromHex('#7AEBE9')},
    {'name': 'Baby Blue', 'color': ColorHex.fromHex('#89CFF0')},
    {'name': 'Mustard Yellow', 'color': ColorHex.fromHex('#FFCD58')},
    {'name': 'Maroon', 'color': ColorHex.fromHex('#800000')},
    {'name': 'Royal Blue', 'color': ColorHex.fromHex('#112A73')},
    {'name': 'Grey Melange', 'color': ColorHex.fromHex('#CCCAC9')},
    {'name': 'Navy Blue', 'color': ColorHex.fromHex('#202A44')},
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    fetchSubcategoriesFromFirestore();
  }

  void _initializeAnimations() {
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
  }

  // Abstract methods to be implemented by subclasses
  String generateProductId();
  Map<String, dynamic> buildProductData(String productId, List<String> imageUrls);
  bool validateSpecificFields();
  Future<void> performAdditionalOperations(String productId, Map<String, dynamic> productData);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            _buildCollapsibleHeader(),
            Expanded(
              child: Consumer<statemanagement>(
                builder: (context, c, child) => SingleChildScrollView(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildImageUploadSection(c),
                      SizedBox(height: 24),
                      _buildBasicInformationSection(),
                      SizedBox(height: 24),
                      _buildProductDetailsSection(),
                      SizedBox(height: 24),
                      _buildColorsAndCategoriesSection(),
                      SizedBox(height: 24),
                      _buildSizesSection(),
                      SizedBox(height: 32),
                      _buildSubmitButton(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorsAndCategoriesSection() {
    return _buildSection(
      title: "Colors & Categories",
      child: Column(
        children: [
          _buildColorSelectionSection(),
          SizedBox(height: 24),
          _buildTextField(
            label: "Tags (comma separated)",
            controller: tagsController,
            hintText: "trendy, casual, summer, comfortable",
          ),
          SizedBox(height: 16),
          _buildCategorySelection(),
        ],
      ),
    );
  }

  Widget _buildColorSelectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Available Colors",
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: darkJungleGreen,
          ),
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
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 12),

              // Predefined colors grid
              Text(
                "Quick Select:",
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600]),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: predefinedColors.map((colorData) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedColorValue = colorData['color'];
                        colorNameController.text = colorData['name'];
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colorData['color'],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selectedColorValue == colorData['color']
                              ? mediumJungleGreen
                              : Colors.grey.shade300,
                          width: selectedColorValue == colorData['color'] ? 3 : 1,
                        ),
                      ),
                      child: colorData['color'] == Colors.white
                          ? Icon(Icons.palette, size: 20, color: Colors.grey)
                          : null,
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 16),

              // Custom color picker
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
                      style: GoogleFonts.inter(fontSize: 14),
                    ),
                  ),
                  SizedBox(width: 12),

                  // Color preview and picker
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

                  // Add button
                  ElevatedButton(
                    onPressed: _addColor,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mediumJungleGreen,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    child: Text(
                      "Add",
                      style: GoogleFonts.inter(color: Colors.white),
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
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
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
                      style: GoogleFonts.inter(fontSize: 12),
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
                // Material colors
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

    // Check if color name already exists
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

      // Clear inputs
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

  List<Map<String, String>> checkcolors() {
    return selectedColors.map((color) => {
      'name': color['name'] as String,
      'hex': color['hex'] as String,
    }).toList();
  }

  Widget _buildCollapsibleHeader() {
    return AnimatedBuilder(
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
                Icon(Icons.add_box, color: Colors.white, size: 28),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.pageTitle,
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        widget.pageDescription,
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
    );
  }

  Widget _buildImageUploadSection(statemanagement c) {
    return _buildSection(
      title: "Product Images",
      required: true,
      child: Column(
        children: [
          DottedBorder(
            borderType: BorderType.RRect,
            radius: Radius.circular(4),
            dashPattern: [8, 4],
            color: mediumJungleGreen,
            strokeWidth: 2,
            child: Container(
              height: 200,
              width: double.infinity,
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(Icons.add_photo_alternate, size: 48),
                      color: mediumJungleGreen,
                      onPressed: pickimages,
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Click to upload product images",
                      style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[600]),
                    ),
                    Text(
                      "Supports multiple images",
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 16),
          if (c.flag == 1 && filebytesList.isNotEmpty)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: filebytesList.asMap().entries.map((entry) {
                int index = entry.key;
                Uint8List filebytes = entry.value;
                return Stack(
                  children: [
                    imagepreviewer(imagename: imgnameList[index], filebytes: filebytes),
                    Positioned(
                      top: 5,
                      right: 5,
                      child: GestureDetector(
                        onTap: () => removeImage(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.close, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  // Updated Basic Information Section with SKU field
  Widget _buildBasicInformationSection() {
    return _buildSection(
      title: "Basic Information",
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: "Product Name",
                  controller: namecontroller,
                  required: true,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  label: "SKU",
                  controller: skuController,
                  required: true,
                  hintText: "e.g., TSH-001-BLK-M",
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildSubcategoryDropdown()),
              SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  label: "POD Rate",
                  controller: podcontroller,
                  required: true,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: "Customer Price",
                  controller: pricecountcontroller,
                  required: true,
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  label: "Stock Count",
                  controller: additemcountcontroller,
                  required: true,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: "Discount (%)",
                  controller: discountcontroller,
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(width: 16),
              Expanded(child: Container()), // Empty space for alignment
            ],
          ),
          SizedBox(height: 16),
          _buildTextField(
            label: "Product Description",
            controller: descriptioncontroller,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildProductDetailsSection() {
    return _buildSection(
      title: "Product Details",
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildTextField(label: "GSM", controller: designController),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildTextField(label: "Fit", controller: fitController),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextField(label: "Neck Style", controller: neckController),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildTextField(label: "Occasion", controller: occasionController),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextField(label: "Sleeve Style", controller: sleevestyleController),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildTextField(label: "Fabric", controller: washcareController),
              ),
            ],
          ),
          SizedBox(height: 16),
          _buildTextField(
            label: "Wash Care Instructions",
            controller: longdescriptioncontroller,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildSizesSection() {
    return _buildSection(
      title: "Available Sizes",
      child: _buildSizeSelection(),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : addproducttodb,
        style: ElevatedButton.styleFrom(
          backgroundColor: mediumJungleGreen,
          disabledBackgroundColor: Colors.grey,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        child: isLoading
            ? Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            SizedBox(width: 12),
            Text(
              "Adding Product...",
              style: GoogleFonts.inter(color: Colors.white, fontSize: 16),
            ),
          ],
        )
            : Text(
          "Add Product",
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // Common utility methods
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

  Widget _buildSection({required String title, required Widget child, bool required = false}) {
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
            child: Row(
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: darkJungleGreen,
                  ),
                ),
                if (required) Text(" *", style: TextStyle(color: Colors.red, fontSize: 16)),
              ],
            ),
          ),
          Padding(padding: EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool required = false,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
            if (required) Text(" *", style: TextStyle(color: Colors.red)),
          ],
        ),
        SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: mediumJungleGreen),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.all(12),
          ),
          style: GoogleFonts.inter(fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildSubcategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Sub Category",
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
            Text(" *", style: TextStyle(color: Colors.red)),
            SizedBox(width: 8),
            IconButton(
              onPressed: fetchSubcategoriesFromFirestore,
              icon: Icon(Icons.refresh, color: mediumJungleGreen, size: 18),
            ),
          ],
        ),
        SizedBox(height: 8),
        Container(
          height: 200,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(4),
          ),
          child: isLoadingSubcategories
              ? Center(child: CircularProgressIndicator(color: mediumJungleGreen))
              : availableSubcategoriesFromFirestore.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.category_outlined, size: 32, color: Colors.grey),
                SizedBox(height: 8),
                Text("No subcategories found", style: GoogleFonts.inter(color: Colors.grey)),
              ],
            ),
          )
              : SingleChildScrollView(
            child: Column(
              children: availableSubcategoriesFromFirestore.map((subcategory) {
                return RadioListTile<String>(
                  title: Text(
                    formatSubcategoryName(subcategory['subcategory_name']),
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                  subtitle: subcategory['description'].isNotEmpty
                      ? Text(
                    subcategory['description'],
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600]),
                  )
                      : null,
                  value: subcategory['subcategory_name'],
                  groupValue: selectedCategory,
                  activeColor: mediumJungleGreen,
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

  Widget _buildCategorySelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Product Categories",
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: availableSubCategories.map((category) {
            bool isSelected = selectedSubCategories.contains(category);
            return FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    selectedSubCategories.add(category);
                  } else {
                    selectedSubCategories.remove(category);
                  }
                });
              },
              selectedColor: mediumJungleGreen.withOpacity(0.2),
              checkmarkColor: mediumJungleGreen,
              labelStyle: GoogleFonts.inter(
                color: isSelected ? mediumJungleGreen : Colors.grey[700],
                fontSize: 12,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSizeSelection() {
    final sizes = [
      {'label': 'XXL', 'value': vxxl, 'setter': (val) => setState(() => vxxl = val)},
      {'label': 'XL', 'value': vxl, 'setter': (val) => setState(() => vxl = val)},
      {'label': 'L', 'value': vl, 'setter': (val) => setState(() => vl = val)},
      {'label': 'M', 'value': vm, 'setter': (val) => setState(() => vm = val)},
      {'label': 'S', 'value': vs, 'setter': (val) => setState(() => vs = val)},
      {'label': 'XS', 'value': vxs, 'setter': (val) => setState(() => vxs = val)},
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: sizes.map((size) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: size['value'] as bool,
              onChanged: (value) => (size['setter'] as Function)(value ?? false),
              activeColor: mediumJungleGreen,
            ),
            Text(size['label'] as String, style: GoogleFonts.inter(fontSize: 14)),
          ],
        );
      }).toList(),
    );
  }

  // Common utility methods
  Future<void> fetchSubcategoriesFromFirestore() async {
    try {
      setState(() => isLoadingSubcategories = true);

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
      setState(() => isLoadingSubcategories = false);
    }
  }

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

  List checksizes() {
    List sizes = [];
    if (vxxl) sizes.add("XXL");
    if (vxl) sizes.add("XL");
    if (vl) sizes.add("L");
    if (vm) sizes.add("M");
    if (vs) sizes.add("S");
    if (vxs) sizes.add("XS");
    return sizes;
  }

  List<String> checktags() {
    if (tagsController.text.isEmpty) return [];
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

  // SKU uniqueness check
  Future<bool> _checkSKUExists(String sku) async {
    try {
      // Check in main products collection
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('sku', isEqualTo: sku.toUpperCase())
          .limit(1)
          .get();

      return querySnapshot.docs.isNotEmpty;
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

    return validateSpecificFields();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: mediumJungleGreen),
    );
  }

  Future<void> addproducttodb() async {
    if (!validateForm()) return;

    // Check SKU uniqueness before proceeding
    bool skuExists = await _checkSKUExists(skuController.text.trim());
    if (skuExists) {
      _showErrorSnackBar("SKU already exists. Please use a different SKU.");
      return;
    }

    setState(() => isLoading = true);

    try {
      List<String> imageUrls = await uploadImagesToStorage();
      String productId = generateProductId();

      Map<String, dynamic> productData = buildProductData(productId, imageUrls);

      // Add to main products collection
      await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .set(productData);

      // Add to specific collection
      await FirebaseFirestore.instance
          .collection(widget.collectionName)
          .doc(productId)
          .set(productData);

      // Perform any additional operations
      await performAdditionalOperations(productId, productData);

      _clearForm();
      _showSuccessSnackBar(widget.successMessage);

    } catch (e) {
      _showErrorSnackBar("Error adding product: $e");
      print("Error adding product: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _clearForm() {
    setState(() {
      // Clear all controllers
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
      tagsController.clear();
      colorNameController.clear();

      // Clear lists
      filebytesList.clear();
      imgnameList.clear();
      imgList.clear();
      imageurlList.clear();
      selectedSubCategories.clear();
      selectedColors.clear();
      selectedCategory = null;
      selectedColorValue = null;

      // Reset size selections
      vxxl = vxl = vl = vm = vs = vxs = false;
      isLoading = false;
    });

    final stateManager = Provider.of<statemanagement>(context, listen: false);
    stateManager.flag = 0;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _collapseController.dispose();
    colorNameController.dispose();
    skuController.dispose(); // Dispose SKU controller
    super.dispose();
  }
}
