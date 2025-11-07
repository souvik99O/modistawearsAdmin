import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';

class AddThemePage extends StatefulWidget {
  const AddThemePage({super.key});

  @override
  State<AddThemePage> createState() => _AddThemePageState();
}

class _AddThemePageState extends State<AddThemePage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  // Controllers
  TextEditingController themeNameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  // Image handling
  Uint8List? mainPageImageBytes;
  String? mainPageImageName;
  String? mainPageImageUrl;

  Uint8List? innerPageImageBytes;
  String? innerPageImageName;
  String? innerPageImageUrl;

  // Selected products
  List<Map<String, dynamic>> selectedProducts = [];
  List<Map<String, dynamic>> allProducts = [];
  bool isLoadingProducts = false;

  bool isLoading = false;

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

    fetchAllProducts();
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

  Future<void> fetchAllProducts() async {
    setState(() {
      isLoadingProducts = true;
    });

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('products')
          .orderBy('createdAt', descending: true)
          .get();

      List<Map<String, dynamic>> products = [];

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        products.add({
          'id': doc.id,
          'productid': data['productid'] ?? '',
          'name': data['name'] ?? 'Unknown Product',
          'description': data['description'] ?? '',
          'imageurl': data['imageurl'] ?? [],
          'priceBYcustomer': data['priceBYcustomer'] ?? '0',
          'discount': data['discount'] ?? '0',
        });
      }

      setState(() {
        allProducts = products;
        isLoadingProducts = false;
      });
    } catch (e) {
      print("Error fetching products: $e");
      setState(() {
        isLoadingProducts = false;
      });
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
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        SizedBox(width: 16),
                        Icon(Icons.palette, color: Colors.white, size: 28),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Add New Theme',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Create display themes for your website',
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
            ),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Basic Details Section
                    _buildSection(
                      title: "Basic Theme Information",
                      child: Column(
                        children: [
                          _buildTextField(
                            controller: themeNameController,
                            label: "Theme Name",
                            hint: "Enter theme name",
                            required: true,
                          ),
                          SizedBox(height: 16),
                          _buildTextField(
                            controller: descriptionController,
                            label: "Description",
                            hint: "Enter theme description",
                            required: true,
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),

                    // Image Upload Section
                    _buildSection(
                      title: "Theme Images",
                      child: Column(
                        children: [
                          _buildImageUploadSection(
                            title: "Main Page Display Image",
                            subtitle: "This image will be displayed on the main page",
                            imageBytes: mainPageImageBytes,
                            onTap: () => pickImage(true),
                            onRemove: () => removeImage(true),
                          ),
                          SizedBox(height: 24),
                          _buildImageUploadSection(
                            title: "Inner Page Display Image",
                            subtitle: "This image will be displayed on inner pages",
                            imageBytes: innerPageImageBytes,
                            onTap: () => pickImage(false),
                            onRemove: () => removeImage(false),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),

                    // Product Selection Section
                    _buildSection(
                      title: "Selected Products",
                      child: _buildProductSelection(),
                    ),
                    SizedBox(height: 32),

                    // Submit Button
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
                color: darkJungleGreen,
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool required = false,
    int maxLines = 1,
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
          decoration: InputDecoration(
            hintText: hint,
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

  Widget _buildImageUploadSection({
    required String title,
    required String subtitle,
    required Uint8List? imageBytes,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: darkJungleGreen,
          ),
        ),
        SizedBox(height: 4),
        Text(
          subtitle,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 12),

        DottedBorder(
          borderType: BorderType.RRect,
          radius: const Radius.circular(4),
          dashPattern: const [8, 4],
          color: mediumJungleGreen,
          strokeWidth: 2,
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: Colors.white,
            ),
            child: imageBytes != null
                ? Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    image: DecorationImage(
                      image: MemoryImage(imageBytes),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            )
                : InkWell(
              onTap: onTap,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_upload,
                      size: 48,
                      color: mediumJungleGreen,
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Upload Image",
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: darkJungleGreen,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Click to browse files",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Choose products to feature in this theme",
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 12),

        // Add Products Button
        Container(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _showProductSelectionModal,
            icon: Icon(Icons.add_shopping_cart, color: mediumJungleGreen),
            label: Text(
              selectedProducts.isEmpty
                  ? "Select Products"
                  : "Add More Products (${selectedProducts.length} selected)",
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: mediumJungleGreen,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: mediumJungleGreen),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),

        // Selected Products Display
        if (selectedProducts.isNotEmpty) ...[
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: mediumJungleGreen.withOpacity(0.1),
              border: Border.all(color: mediumJungleGreen.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Selected Products (${selectedProducts.length})",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: darkJungleGreen,
                  ),
                ),
                SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    mainAxisExtent: 100,
                  ),
                  itemCount: selectedProducts.length,
                  itemBuilder: (context, index) {
                    return _buildSelectedProductCard(selectedProducts[index], index);
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSelectedProductCard(Map<String, dynamic> product, int index) {
    List<String> imageUrls = List<String>.from(product['imageurl'] ?? []);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: Colors.grey[200],
                  child: imageUrls.isNotEmpty
                      ? Image.network(
                    imageUrls[0],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Icon(Icons.broken_image, color: Colors.grey),
                  )
                      : Icon(Icons.image_not_supported, color: Colors.grey),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['name'] ?? 'Unknown',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '₹${product['priceBYcustomer']}',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        color: mediumJungleGreen,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedProducts.removeAt(index);
                });
              },
              child: Container(
                padding: EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : addThemeToDb,
        style: ElevatedButton.styleFrom(
          backgroundColor: mediumJungleGreen,
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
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
              "Creating Theme...",
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        )
            : Text(
          "Create Theme",
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _showProductSelectionModal() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ProductSelectionModal(
          allProducts: allProducts,
          selectedProducts: selectedProducts,
          onProductsSelected: (products) {
            setState(() {
              selectedProducts = products;
            });
          },
        );
      },
    );
  }

  Future<void> pickImage(bool isMainPage) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          if (isMainPage) {
            mainPageImageBytes = result.files.first.bytes;
            mainPageImageName = result.files.first.name;
          } else {
            innerPageImageBytes = result.files.first.bytes;
            innerPageImageName = result.files.first.name;
          }
        });
      }
    } catch (e) {
      _showErrorSnackBar("Error picking image: $e");
    }
  }

  void removeImage(bool isMainPage) {
    setState(() {
      if (isMainPage) {
        mainPageImageBytes = null;
        mainPageImageName = null;
        mainPageImageUrl = null;
      } else {
        innerPageImageBytes = null;
        innerPageImageName = null;
        innerPageImageUrl = null;
      }
    });
  }

  String _generateThemeId(String name) {
    String cleanName = name.toLowerCase().replaceAll(' ', '_');
    String randomSuffix = Random().nextInt(999).toString().padLeft(3, '0');
    return "theme_${cleanName}_$randomSuffix";
  }

  Future<String?> uploadImageToStorage(Uint8List imageBytes, String imageName, String folder) async {
    try {
      String fileName = '${DateTime.now().millisecondsSinceEpoch}_$imageName';
      Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('theme_images')
          .child(folder)
          .child(fileName);

      UploadTask uploadTask = storageRef.putData(imageBytes);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Error uploading image: $e');
    }
  }

  bool validateForm() {
    if (themeNameController.text.trim().isEmpty) {
      _showErrorSnackBar("Theme name is required");
      return false;
    }
    if (descriptionController.text.trim().isEmpty) {
      _showErrorSnackBar("Description is required");
      return false;
    }
    if (mainPageImageBytes == null) {
      _showErrorSnackBar("Main page image is required");
      return false;
    }
    if (innerPageImageBytes == null) {
      _showErrorSnackBar("Inner page image is required");
      return false;
    }
    if (selectedProducts.isEmpty) {
      _showErrorSnackBar("Please select at least one product");
      return false;
    }
    return true;
  }

  Future<void> addThemeToDb() async {
    if (!validateForm()) return;

    setState(() {
      isLoading = true;
    });

    try {
      // Upload images
      String? mainPageUrl = await uploadImageToStorage(
          mainPageImageBytes!, mainPageImageName!, 'main_page');
      String? innerPageUrl = await uploadImageToStorage(
          innerPageImageBytes!, innerPageImageName!, 'inner_page');

      // Generate theme ID
      String themeId = _generateThemeId(themeNameController.text.trim());

      // Check if theme with this ID already exists
      DocumentSnapshot existingDoc = await FirebaseFirestore.instance
          .collection('display_theme')
          .doc(themeId)
          .get();

      while (existingDoc.exists) {
        themeId = _generateThemeId(themeNameController.text.trim());
        existingDoc = await FirebaseFirestore.instance
            .collection('display_theme')
            .doc(themeId)
            .get();
      }

      // Prepare product IDs
      List<String> productIds = selectedProducts
          .map((product) => product['productid'].toString())
          .toList();

      // Prepare theme data
      Map<String, dynamic> themeData = {
        'themeId': themeId,
        'theme_name': themeNameController.text.trim(),
        'description': descriptionController.text.trim(),
        'main_page_image_url': mainPageUrl,
        'inner_page_image_url': innerPageUrl,
        'product_ids': productIds,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
      };

      // Add to Firestore
      await FirebaseFirestore.instance
          .collection('display_theme')
          .doc(themeId)
          .set(themeData);

      // Clear form
      _clearForm();
      _showSuccessSnackBar("Theme created successfully!");

    } catch (e) {
      _showErrorSnackBar("Error creating theme: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _clearForm() {
    setState(() {
      themeNameController.clear();
      descriptionController.clear();
      mainPageImageBytes = null;
      mainPageImageName = null;
      mainPageImageUrl = null;
      innerPageImageBytes = null;
      innerPageImageName = null;
      innerPageImageUrl = null;
      selectedProducts.clear();
    });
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
        backgroundColor: mediumJungleGreen,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _collapseController.dispose();
    themeNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}

// Product Selection Modal
class ProductSelectionModal extends StatefulWidget {
  final List<Map<String, dynamic>> allProducts;
  final List<Map<String, dynamic>> selectedProducts;
  final Function(List<Map<String, dynamic>>) onProductsSelected;

  const ProductSelectionModal({
    Key? key,
    required this.allProducts,
    required this.selectedProducts,
    required this.onProductsSelected,
  }) : super(key: key);

  @override
  State<ProductSelectionModal> createState() => _ProductSelectionModalState();
}

class _ProductSelectionModalState extends State<ProductSelectionModal> {
  List<Map<String, dynamic>> tempSelectedProducts = [];
  TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> filteredProducts = [];

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  @override
  void initState() {
    super.initState();
    tempSelectedProducts = List.from(widget.selectedProducts);
    filteredProducts = widget.allProducts;
    searchController.addListener(_filterProducts);
  }

  void _filterProducts() {
    setState(() {
      if (searchController.text.isEmpty) {
        filteredProducts = widget.allProducts;
      } else {
        filteredProducts = widget.allProducts.where((product) {
          return product['name']
              .toString()
              .toLowerCase()
              .contains(searchController.text.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.shopping_bag, color: mediumJungleGreen, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Select Products",
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: darkJungleGreen,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Search Bar
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search products...",
                prefixIcon: Icon(Icons.search, color: mediumJungleGreen),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide(color: mediumJungleGreen),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide(color: darkJungleGreen, width: 2),
                ),
              ),
            ),
            SizedBox(height: 16),

            // Selected Count
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mediumJungleGreen.withOpacity(0.1),
                border: Border.all(color: mediumJungleGreen.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: mediumJungleGreen),
                  SizedBox(width: 8),
                  Text(
                    "${tempSelectedProducts.length} products selected",
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: darkJungleGreen,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Products Grid
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 200,
                ),
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  return _buildProductCard(filteredProducts[index]);
                },
              ),
            ),

            SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                    child: Text("Cancel"),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onProductsSelected(tempSelectedProducts);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mediumJungleGreen,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                    child: Text(
                      "Select Products",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    List<String> imageUrls = List<String>.from(product['imageurl'] ?? []);
    bool isSelected = tempSelectedProducts.any((p) => p['productid'] == product['productid']);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            tempSelectedProducts.removeWhere((p) => p['productid'] == product['productid']);
          } else {
            tempSelectedProducts.add(product);
          }
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: isSelected ? mediumJungleGreen : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: Colors.grey[200],
                    child: imageUrls.isNotEmpty
                        ? Image.network(
                      imageUrls[0],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.broken_image, color: Colors.grey),
                    )
                        : Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                  if (isSelected)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: mediumJungleGreen,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Product Details
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product['name'] ?? 'Unknown Product',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: darkJungleGreen,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '₹${product['priceBYcustomer']}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: mediumJungleGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
