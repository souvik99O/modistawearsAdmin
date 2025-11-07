import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ManageThemesPage extends StatefulWidget {
  const ManageThemesPage({super.key});

  @override
  State<ManageThemesPage> createState() => _ManageThemesPageState();
}

class _ManageThemesPageState extends State<ManageThemesPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  List<Map<String, dynamic>> themes = [];
  bool isLoading = true;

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

    fetchThemes();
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

  Future<void> fetchThemes() async {
    try {
      setState(() {
        isLoading = true;
      });

      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('display_theme')
          .orderBy('createdAt', descending: true)
          .get();

      List<Map<String, dynamic>> fetchedThemes = [];

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        fetchedThemes.add({
          'id': doc.id,
          'themeId': data['themeId'] ?? doc.id,
          'theme_name': data['theme_name'] ?? 'Unknown Theme',
          'description': data['description'] ?? '',
          'main_page_image_url': data['main_page_image_url'] ?? '',
          'inner_page_image_url': data['inner_page_image_url'] ?? '',
          'product_ids': data['product_ids'] ?? [],
          'isActive': data['isActive'] ?? true,
          'createdAt': data['createdAt'],
        });
      }

      setState(() {
        themes = fetchedThemes;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching themes: $e");
      setState(() {
        isLoading = false;
      });
      _showErrorSnackBar("Error fetching themes: $e");
    }
  }

  Future<void> deleteTheme(Map<String, dynamic> theme) async {
    bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          title: Text(
            "Delete Theme",
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Are you sure you want to delete this theme?",
                style: GoogleFonts.inter(),
              ),
              SizedBox(height: 10),
              Text(
                "Theme: ${theme['theme_name']}",
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "WARNING",
                          style: GoogleFonts.inter(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      "This will permanently delete the theme and its associated images.",
                      style: GoogleFonts.inter(color: Colors.red.shade700),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Text(
                "This action cannot be undone.",
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text("Cancel", style: GoogleFonts.inter()),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: Text(
                "Delete",
                style: GoogleFonts.inter(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(color: darkJungleGreen),
                SizedBox(width: 20),
                Text("Deleting theme...", style: GoogleFonts.inter()),
              ],
            ),
          ),
        );

        // Delete images from storage
        if (theme['main_page_image_url'] != null && theme['main_page_image_url'].isNotEmpty) {
          try {
            await FirebaseStorage.instance.refFromURL(theme['main_page_image_url']).delete();
          } catch (e) {
            print("Error deleting main page image: $e");
          }
        }

        if (theme['inner_page_image_url'] != null && theme['inner_page_image_url'].isNotEmpty) {
          try {
            await FirebaseStorage.instance.refFromURL(theme['inner_page_image_url']).delete();
          } catch (e) {
            print("Error deleting inner page image: $e");
          }
        }

        // Delete theme document
        await FirebaseFirestore.instance
            .collection('display_theme')
            .doc(theme['id'])
            .delete();

        Navigator.of(context).pop(); // Close loading dialog

        _showSuccessSnackBar("Theme deleted successfully!");
        fetchThemes(); // Refresh the list
      } catch (e) {
        Navigator.of(context).pop(); // Close loading dialog
        _showErrorSnackBar("Error deleting theme: $e");
      }
    }
  }

  void _editTheme(Map<String, dynamic> theme) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditThemePage(
          theme: theme,
          onUpdated: fetchThemes,
        ),
      ),
    );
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
                        Icon(Icons.palette, color: Colors.white, size: 28),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Manage Themes',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'View and edit display themes',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: fetchThemes,
                          icon: Icon(Icons.refresh, color: Colors.white),
                          tooltip: "Refresh",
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
              child: isLoading
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: darkJungleGreen, strokeWidth: 2),
                    SizedBox(height: 16),
                    Text(
                      "Loading themes...",
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              )
                  : themes.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.palette_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      "No themes found",
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: fetchThemes,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mediumJungleGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      child: Text("Retry", style: GoogleFonts.inter(color: Colors.white)),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: EdgeInsets.all(24),
                itemCount: themes.length,
                itemBuilder: (context, index) {
                  return ThemeCard(
                    theme: themes[index],
                    onEdit: () => _editTheme(themes[index]),
                    onDelete: () => deleteTheme(themes[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _collapseController.dispose();
    super.dispose();
  }
}

class ThemeCard extends StatelessWidget {
  final Map<String, dynamic> theme;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

   ThemeCard({
    Key? key,
    required this.theme,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    List<String> productIds = List<String>.from(theme['product_ids'] ?? []);
    bool isActive = theme['isActive'] ?? true;

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: mediumJungleGreen.withOpacity(0.1),
                  ),
                  child: Icon(Icons.palette, color: mediumJungleGreen, size: 24),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              theme['theme_name'],
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: darkJungleGreen,
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isActive ? mediumJungleGreen : Colors.red,
                            ),
                            child: Text(
                              isActive ? "Active" : "Inactive",
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        theme['description'] ?? 'No description',
                        style: GoogleFonts.inter(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            // Images Row
            Row(
              children: [
                Expanded(
                  child: _buildImagePreview(
                    "Main Page Image",
                    theme['main_page_image_url'],
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildImagePreview(
                    "Inner Page Image",
                    theme['inner_page_image_url'],
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            // Stats Row
            Row(
              children: [
                _buildStatItem(
                  Icons.shopping_bag,
                  "${productIds.length}",
                  "Products",
                  mediumJungleGreen,
                ),
                SizedBox(width: 24),
                _buildStatItem(
                  Icons.fingerprint,
                  theme['themeId'] ?? 'N/A',
                  "Theme ID",
                  darkJungleGreen,
                ),
              ],
            ),

            SizedBox(height: 20),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: Icon(Icons.edit, size: 18),
                  label: Text("Edit"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: mediumJungleGreen,
                    side: BorderSide(color: mediumJungleGreen),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: onDelete,
                  icon: Icon(Icons.delete, size: 18),
                  label: Text("Delete"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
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

  Widget _buildImagePreview(String title, String? imageUrl) {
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
        SizedBox(height: 8),
        Container(
          height: 120,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: imageUrl != null && imageUrl.isNotEmpty
              ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey[200],
              child: Icon(Icons.broken_image, color: Colors.grey),
            ),
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: Colors.grey[200],
                child: Center(child: CircularProgressIndicator(color: mediumJungleGreen)),
              );
            },
          )
              : Container(
            color: Colors.grey[200],
            child: Icon(Icons.image_not_supported, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, Color color) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkJungleGreen,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Edit Theme Page
class EditThemePage extends StatefulWidget {
  final Map<String, dynamic> theme;
  final VoidCallback onUpdated;

  const EditThemePage({
    Key? key,
    required this.theme,
    required this.onUpdated,
  }) : super(key: key);

  @override
  State<EditThemePage> createState() => _EditThemePageState();
}

class _EditThemePageState extends State<EditThemePage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  late TextEditingController themeNameController;
  late TextEditingController descriptionController;
  bool isActive = true;
  bool isLoading = false;

  String? currentMainPageImageUrl;
  String? currentInnerPageImageUrl;
  Uint8List? newMainPageImageBytes;
  String? newMainPageImageName;
  Uint8List? newInnerPageImageBytes;
  String? newInnerPageImageName;

  List<Map<String, dynamic>> selectedProducts = [];
  List<Map<String, dynamic>> allProducts = [];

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

    themeNameController = TextEditingController(text: widget.theme['theme_name']);
    descriptionController = TextEditingController(text: widget.theme['description']);
    isActive = widget.theme['isActive'] ?? true;
    currentMainPageImageUrl = widget.theme['main_page_image_url'];
    currentInnerPageImageUrl = widget.theme['inner_page_image_url'];

    fetchAllProducts();
    fetchSelectedProducts();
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
      });
    } catch (e) {
      print("Error fetching products: $e");
    }
  }

  Future<void> fetchSelectedProducts() async {
    List<String> productIds = List<String>.from(widget.theme['product_ids'] ?? []);

    if (productIds.isEmpty) return;

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('productid', whereIn: productIds)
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
        selectedProducts = products;
      });
    } catch (e) {
      print("Error fetching selected products: $e");
    }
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
            newMainPageImageBytes = result.files.first.bytes;
            newMainPageImageName = result.files.first.name;
          } else {
            newInnerPageImageBytes = result.files.first.bytes;
            newInnerPageImageName = result.files.first.name;
          }
        });
      }
    } catch (e) {
      _showErrorSnackBar("Error picking image: $e");
    }
  }

  Future<String?> uploadImage(Uint8List imageBytes, String imageName, String folder) async {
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

  Future<void> updateTheme() async {
    if (themeNameController.text.trim().isEmpty) {
      _showErrorSnackBar("Theme name is required");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      String? mainPageUrl = currentMainPageImageUrl;
      String? innerPageUrl = currentInnerPageImageUrl;

      // Upload new main page image if selected
      if (newMainPageImageBytes != null) {
        mainPageUrl = await uploadImage(newMainPageImageBytes!, newMainPageImageName!, 'main_page');

        // Delete old image
        if (currentMainPageImageUrl != null && currentMainPageImageUrl!.isNotEmpty) {
          try {
            await FirebaseStorage.instance.refFromURL(currentMainPageImageUrl!).delete();
          } catch (e) {
            print("Error deleting old main page image: $e");
          }
        }
      }

      // Upload new inner page image if selected
      if (newInnerPageImageBytes != null) {
        innerPageUrl = await uploadImage(newInnerPageImageBytes!, newInnerPageImageName!, 'inner_page');

        // Delete old image
        if (currentInnerPageImageUrl != null && currentInnerPageImageUrl!.isNotEmpty) {
          try {
            await FirebaseStorage.instance.refFromURL(currentInnerPageImageUrl!).delete();
          } catch (e) {
            print("Error deleting old inner page image: $e");
          }
        }
      }

      // Prepare product IDs
      List<String> productIds = selectedProducts
          .map((product) => product['productid'].toString())
          .toList();

      // Update theme data
      Map<String, dynamic> updateData = {
        'theme_name': themeNameController.text.trim(),
        'description': descriptionController.text.trim(),
        'isActive': isActive,
        'product_ids': productIds,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (mainPageUrl != null) {
        updateData['main_page_image_url'] = mainPageUrl;
      }

      if (innerPageUrl != null) {
        updateData['inner_page_image_url'] = innerPageUrl;
      }

      await FirebaseFirestore.instance
          .collection('display_theme')
          .doc(widget.theme['id'])
          .update(updateData);

      _showSuccessSnackBar("Theme updated successfully!");
      widget.onUpdated();
      Navigator.pop(context);
    } catch (e) {
      _showErrorSnackBar("Error updating theme: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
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
                        Icon(Icons.edit, color: Colors.white, size: 28),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Edit Theme',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Modify theme settings and content',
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
                      title: "Basic Details",
                      child: Column(
                        children: [
                          _buildTextField(
                            controller: themeNameController,
                            label: "Theme Name",
                            hint: "Enter theme name",
                            icon: Icons.title,
                          ),
                          SizedBox(height: 20),
                          _buildTextField(
                            controller: descriptionController,
                            label: "Description",
                            hint: "Enter theme description",
                            icon: Icons.description,
                            maxLines: 3,
                          ),
                          SizedBox(height: 20),

                          // Active Status
                          Row(
                            children: [
                              Text(
                                "Status",
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: darkJungleGreen,
                                ),
                              ),
                              SizedBox(width: 20),
                              Switch(
                                value: isActive,
                                onChanged: (value) {
                                  setState(() {
                                    isActive = value;
                                  });
                                },
                                activeColor: mediumJungleGreen,
                              ),
                              SizedBox(width: 8),
                              Text(
                                isActive ? "Active" : "Inactive",
                                style: GoogleFonts.inter(
                                  color: isActive ? mediumJungleGreen : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24),

                    // Images Section
                    _buildSection(
                      title: "Theme Images",
                      child: Column(
                        children: [
                          // Main Page Image
                          _buildImageEditSection(
                            title: "Main Page Image",
                            currentImageUrl: currentMainPageImageUrl,
                            newImageBytes: newMainPageImageBytes,
                            onTap: () => pickImage(true),
                          ),
                          SizedBox(height: 20),

                          // Inner Page Image
                          _buildImageEditSection(
                            title: "Inner Page Image",
                            currentImageUrl: currentInnerPageImageUrl,
                            newImageBytes: newInnerPageImageBytes,
                            onTap: () => pickImage(false),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24),

                    // Products Section
                    _buildSection(
                      title: "Selected Products",
                      child: Column(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _showProductSelectionModal,
                            icon: Icon(Icons.edit, color: Colors.white),
                            label: Text(
                              "Edit Products (${selectedProducts.length} selected)",
                              style: GoogleFonts.inter(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: mediumJungleGreen,
                              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                          ),

                          if (selectedProducts.isNotEmpty) ...[
                            SizedBox(height: 16),
                            Container(
                              height: 120,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: selectedProducts.length,
                                itemBuilder: (context, index) {
                                  final product = selectedProducts[index];
                                  List<String> imageUrls = List<String>.from(product['imageurl'] ?? []);

                                  return Container(
                                    width: 100,
                                    margin: EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey.shade300),
                                    ),
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            width: double.infinity,
                                            child: imageUrls.isNotEmpty
                                                ? Image.network(
                                              imageUrls[0],
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) =>
                                                  Icon(Icons.broken_image),
                                            )
                                                : Icon(Icons.image_not_supported),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.all(4),
                                          child: Text(
                                            product['name'],
                                            style: GoogleFonts.inter(fontSize: 10),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    SizedBox(height: 40),

                    // Update Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : updateTheme,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mediumJungleGreen,
                          disabledBackgroundColor: Colors.grey,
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
                            SizedBox(width: 10),
                            Text(
                              "Updating...",
                              style: GoogleFonts.inter(color: Colors.white),
                            ),
                          ],
                        )
                            : Text(
                          "Update Theme",
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: darkJungleGreen,
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: mediumJungleGreen),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: mediumJungleGreen, width: 2),
            ),
          ),
          style: GoogleFonts.inter(),
        ),
      ],
    );
  }

  Widget _buildImageEditSection({
    required String title,
    required String? currentImageUrl,
    required Uint8List? newImageBytes,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: darkJungleGreen,
          ),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: newImageBytes != null
                ? Image.memory(
              newImageBytes,
              fit: BoxFit.cover,
            )
                : currentImageUrl != null && currentImageUrl.isNotEmpty
                ? Image.network(
              currentImageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image, size: 50, color: Colors.grey),
                    Text("Tap to change image", style: GoogleFonts.inter()),
                  ],
                ),
              ),
            )
                : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
                  SizedBox(height: 8),
                  Text("Tap to add image", style: GoogleFonts.inter()),
                ],
              ),
            ),
          ),
        ),
      ],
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

// Product Selection Modal with Dark Jungle Green Theme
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
                      fontSize: 24,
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
                  mainAxisExtent: 280,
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
                      padding: EdgeInsets.symmetric(vertical: 16),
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
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                    child: Text(
                      "Select Products",
                      style: GoogleFonts.inter(color: Colors.white),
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
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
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
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                    ),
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
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product['name'] ?? 'Unknown Product',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: darkJungleGreen,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      product['description'] ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '₹${product['priceBYcustomer']}',
                      style: GoogleFonts.inter(
                        fontSize: 16,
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
