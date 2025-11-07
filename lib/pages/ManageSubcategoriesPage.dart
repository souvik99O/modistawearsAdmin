import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

class ManageSubcategoriesPage extends StatefulWidget {
  const ManageSubcategoriesPage({super.key});

  @override
  State<ManageSubcategoriesPage> createState() => _ManageSubcategoriesPageState();
}

class _ManageSubcategoriesPageState extends State<ManageSubcategoriesPage> {
  List<Map<String, dynamic>> subcategories = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSubcategories();
  }

  Future<void> fetchSubcategories() async {
    try {
      setState(() {
        isLoading = true;
      });

      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('subcategories')
          .orderBy('createdAt', descending: true)
          .get();

      List<Map<String, dynamic>> fetchedSubcategories = [];

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        fetchedSubcategories.add({
          'id': doc.id,
          'subcategoryid': data['subcategoryid'] ?? doc.id,
          'subcategory_name': data['subcategory_name'] ?? 'Unknown',
          'description': data['description'] ?? '',
          'theme_image': data['theme_image'] ?? '',
          'productIds': data['productIds'] ?? [],
          'isActive': data['isActive'] ?? true,
          'createdAt': data['createdAt'],
        });
      }

      setState(() {
        subcategories = fetchedSubcategories;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching subcategories: $e");
      setState(() {
        isLoading = false;
      });
      _showErrorSnackBar("Error fetching subcategories: $e");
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

  Future<void> deleteSubcategory(Map<String, dynamic> subcategory) async {
    List<String> productIds = List<String>.from(subcategory['productIds'] ?? []);

    // Show warning dialog
    bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Delete Subcategory"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Are you sure you want to delete this subcategory?"),
              SizedBox(height: 10),
              Text(
                "Subcategory: ${formatSubcategoryName(subcategory['subcategory_name'])}",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              if (productIds.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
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
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        "This will also delete ${productIds.length} product(s) associated with this subcategory:",
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "• All products will be removed from products collection\n"
                            "• All products will be removed from best_sellers collection\n"
                            "• All products will be removed from new_arrivals collection",
                        style: TextStyle(
                          color: Colors.red.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.green, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "No products are associated with this subcategory.",
                          style: TextStyle(color: Colors.green.shade700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 10),
              Text(
                "This action cannot be undone.",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: Text(
                "Delete",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        // Show loading dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 20),
                Text("Deleting subcategory and products..."),
              ],
            ),
          ),
        );

        // Delete all associated products from all collections
        WriteBatch batch = FirebaseFirestore.instance.batch();

        for (String productId in productIds) {
          // Delete from products collection
          batch.delete(
              FirebaseFirestore.instance.collection('products').doc(productId)
          );

          // Delete from best_sellers collection
          batch.delete(
              FirebaseFirestore.instance.collection('best_sellers').doc(productId)
          );

          // Delete from new_arrivals collection
          batch.delete(
              FirebaseFirestore.instance.collection('new_arrivals').doc(productId)
          );
        }

        // Delete the subcategory
        batch.delete(
            FirebaseFirestore.instance.collection('subcategories').doc(subcategory['id'])
        );

        // Commit the batch
        await batch.commit();

        // Delete theme image from storage if exists
        if (subcategory['theme_image'] != null && subcategory['theme_image'].isNotEmpty) {
          try {
            await FirebaseStorage.instance.refFromURL(subcategory['theme_image']).delete();
          } catch (e) {
            print("Error deleting image: $e");
          }
        }

        Navigator.of(context).pop(); // Close loading dialog

        _showSuccessSnackBar(
            "Subcategory and ${productIds.length} associated products deleted successfully!"
        );

        fetchSubcategories(); // Refresh the list
      } catch (e) {
        Navigator.of(context).pop(); // Close loading dialog
        _showErrorSnackBar("Error deleting subcategory: $e");
      }
    }
  }

  void _editSubcategory(Map<String, dynamic> subcategory) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditSubcategoryPage(
          subcategory: subcategory,
          onUpdated: fetchSubcategories,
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
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Subcategories"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: fetchSubcategories,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : subcategories.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.category_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "No subcategories found",
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: fetchSubcategories,
              child: Text("Retry"),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: subcategories.length,
        itemBuilder: (context, index) {
          final subcategory = subcategories[index];
          return SubcategoryCard(
            subcategory: subcategory,
            onEdit: () => _editSubcategory(subcategory),
            onDelete: () => deleteSubcategory(subcategory),
            formatName: formatSubcategoryName,
          );
        },
      ),
    );
  }
}

class SubcategoryCard extends StatelessWidget {
  final Map<String, dynamic> subcategory;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String Function(String) formatName;

  const SubcategoryCard({
    Key? key,
    required this.subcategory,
    required this.onEdit,
    required this.onDelete,
    required this.formatName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    List<String> productIds = List<String>.from(subcategory['productIds'] ?? []);
    bool isActive = subcategory['isActive'] ?? true;

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Theme Image
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: subcategory['theme_image'] != null &&
                      subcategory['theme_image'].isNotEmpty
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      subcategory['theme_image'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.broken_image, color: Colors.grey),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(child: CircularProgressIndicator());
                      },
                    ),
                  )
                      : Icon(Icons.category, color: Colors.grey, size: 40),
                ),
                SizedBox(width: 16),

                // Subcategory Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatName(subcategory['subcategory_name']),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isActive ? Colors.green : Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isActive ? "Active" : "Inactive",
                              style: TextStyle(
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
                        subcategory['description'] ?? 'No description',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.inventory, size: 16, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            "${productIds.length} products",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(width: 16),
                          Icon(Icons.fingerprint, size: 16, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            "ID: ${subcategory['subcategoryid']}",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 16),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: Icon(Icons.edit, size: 18),
                  label: Text("Edit"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue,
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: onDelete,
                  icon: Icon(Icons.delete, size: 18),
                  label: Text("Delete"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class EditSubcategoryPage extends StatefulWidget {
  final Map<String, dynamic> subcategory;
  final VoidCallback onUpdated;

  const EditSubcategoryPage({
    Key? key,
    required this.subcategory,
    required this.onUpdated,
  }) : super(key: key);

  @override
  State<EditSubcategoryPage> createState() => _EditSubcategoryPageState();
}

class _EditSubcategoryPageState extends State<EditSubcategoryPage> {
  late TextEditingController nameController;
  late TextEditingController descriptionController;
  bool isActive = true;
  bool isLoading = false;

  String? currentImageUrl;
  Uint8List? newImageBytes;
  String? newImageName;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.subcategory['subcategory_name']);
    descriptionController = TextEditingController(text: widget.subcategory['description']);
    isActive = widget.subcategory['isActive'] ?? true;
    currentImageUrl = widget.subcategory['theme_image'];
  }

  Future<void> pickImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          newImageBytes = result.files.first.bytes;
          newImageName = result.files.first.name;
        });
      }
    } catch (e) {
      _showErrorSnackBar("Error picking image: $e");
    }
  }

  Future<String?> uploadImage() async {
    if (newImageBytes == null || newImageName == null) return null;

    try {
      String fileName = '${DateTime.now().millisecondsSinceEpoch}_$newImageName';
      Reference storageRef = FirebaseStorage.instance
          .ref()
          .child('subcategory_images')
          .child(fileName);

      UploadTask uploadTask = storageRef.putData(newImageBytes!);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Error uploading image: $e');
    }
  }

  Future<void> updateSubcategory() async {
    if (nameController.text.trim().isEmpty) {
      _showErrorSnackBar("Subcategory name is required");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      String? imageUrl = currentImageUrl;

      // Upload new image if selected
      if (newImageBytes != null) {
        imageUrl = await uploadImage();

        // Delete old image if exists and new image uploaded successfully
        if (imageUrl != null && currentImageUrl != null && currentImageUrl!.isNotEmpty) {
          try {
            await FirebaseStorage.instance.refFromURL(currentImageUrl!).delete();
          } catch (e) {
            print("Error deleting old image: $e");
          }
        }
      }

      // Update subcategory data
      Map<String, dynamic> updateData = {
        'subcategory_name': nameController.text.trim(),
        'description': descriptionController.text.trim(),
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (imageUrl != null) {
        updateData['theme_image'] = imageUrl;
      }

      await FirebaseFirestore.instance
          .collection('subcategories')
          .doc(widget.subcategory['id'])
          .update(updateData);

      _showSuccessSnackBar("Subcategory updated successfully!");
      widget.onUpdated();
      Navigator.pop(context);
    } catch (e) {
      _showErrorSnackBar("Error updating subcategory: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Subcategory"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            Text(
              "Theme Image",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: newImageBytes != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(
                    newImageBytes!,
                    fit: BoxFit.cover,
                  ),
                )
                    : currentImageUrl != null && currentImageUrl!.isNotEmpty
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    currentImageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image, size: 50, color: Colors.grey),
                              Text("Tap to change image"),
                            ],
                          ),
                        ),
                  ),
                )
                    : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
                      SizedBox(height: 8),
                      Text("Tap to add image"),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 30),

            // Name Field
            Row(
              children: [
                Text(
                  "Subcategory Name",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text("*", style: TextStyle(color: Colors.red)),
              ],
            ),
            SizedBox(height: 8),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                hintText: "Enter subcategory name",
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.green)),
                contentPadding: const EdgeInsets.all(15),
                filled: true,
                fillColor: Colors.white,
              ),
            ),

            SizedBox(height: 20),

            // Description Field
            Row(
              children: [
                Text(
                  "Description",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text("*", style: TextStyle(color: Colors.red)),
              ],
            ),
            SizedBox(height: 8),
            TextField(
              controller: descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Enter subcategory description",
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.green)),
                contentPadding: const EdgeInsets.all(15),
                filled: true,
                fillColor: Colors.white,
              ),
            ),

            SizedBox(height: 20),

            // Active Status
            Row(
              children: [
                Text(
                  "Status",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(width: 20),
                Switch(
                  value: isActive,
                  onChanged: (value) {
                    setState(() {
                      isActive = value;
                    });
                  },
                  activeColor: Colors.green,
                ),
                SizedBox(width: 8),
                Text(
                  isActive ? "Active" : "Inactive",
                  style: TextStyle(
                    color: isActive ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            SizedBox(height: 40),

            // Update Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : updateSubcategory,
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
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                )
                    : Text(
                  "Update Subcategory",
                  style: TextStyle(color: Colors.white, fontSize: 16),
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
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
