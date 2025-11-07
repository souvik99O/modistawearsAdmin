import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:modistawearsadmin/pages/statemanagement.dart';
import 'package:provider/provider.dart';

class AddCouponPage extends StatefulWidget {
  const AddCouponPage({super.key});

  @override
  State<AddCouponPage> createState() => _AddCouponPageState();
}

class _AddCouponPageState extends State<AddCouponPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  // Image management variables for theme-specific images
  List<Uint8List> lightThemeImages = [];
  List<Uint8List> darkThemeImages = [];
  List<String> lightThemeImageNames = [];
  List<String> darkThemeImageNames = [];
  bool isLoading = false;
  bool displayOnHomepage = false;

  // Form controllers
  TextEditingController couponCodeController = TextEditingController();
  TextEditingController couponNameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController discountPercentController = TextEditingController();
  TextEditingController discountValueController = TextEditingController();
  TextEditingController minimumOrderController = TextEditingController();
  TextEditingController maximumDiscountController = TextEditingController();
  TextEditingController usageLimitController = TextEditingController();
  TextEditingController userUsageLimitController = TextEditingController();
  TextEditingController termsController = TextEditingController();

  // Date controllers
  DateTime? startDate;
  DateTime? endDate;

  // Coupon type and settings
  String discountType = 'percentage';
  String couponType = 'general';
  String applicableOn = 'all_products';
  String userEligibility = 'all_users';

  // Status variables
  bool isActive = true;
  bool isPublic = true;
  bool allowFreeShipping = false;
  bool stackWithOtherCoupons = false;
  bool autoApply = false;
  bool showOnHomepage = false;

  // Category and product selection
  List<String> selectedCategories = [];
  List<String> selectedProducts = [];
  List<String> excludedCategories = [];
  List<String> excludedProducts = [];

  // Available options
  List<String> availableCategories = ['couple', 'healthfreak', 'traveller', 'genz'];
  List<Map<String, dynamic>> availableProducts = [];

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

    loadProducts();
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

  Future<void> loadProducts() async {
    try {
      final QuerySnapshot productsSnapshot = await FirebaseFirestore.instance
          .collection('products')
          .limit(50)
          .get();

      setState(() {
        availableProducts = productsSnapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return {
            'id': doc.id,
            'productid': data['productid'] ?? '',
            'name': data['name'] ?? '',
            'price': data['priceBYcustomer'] ?? '0',
          };
        }).toList();
      });
    } catch (e) {
      print("Error loading products: $e");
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
                        Icon(Icons.local_offer, color: Colors.white, size: 28),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Add New Coupon',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Create discount coupons for your website',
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
              child: Consumer<statemanagement>(
                builder: (context, c, child) => SingleChildScrollView(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Basic Coupon Information
                      _buildSection(
                        title: "Basic Coupon Information",
                        child: buildBasicCouponInfoSection(),
                      ),
                      SizedBox(height: 24),

                      // Display Settings Section
                      _buildSection(
                        title: "Display Settings",
                        child: buildDisplaySettingsSection(),
                      ),
                      SizedBox(height: 24),

                      // Theme-specific Image Upload Section (conditional)
                      if (displayOnHomepage) ...[
                        _buildSection(
                          title: "Theme Images",
                          child: buildThemeImageUploadSection(),
                        ),
                        SizedBox(height: 24),
                      ],

                      // Discount Configuration
                      _buildSection(
                        title: "Discount Configuration",
                        child: buildDiscountConfigSection(),
                      ),
                      SizedBox(height: 24),

                      // Usage Limits and Restrictions
                      _buildSection(
                        title: "Usage Limits & Restrictions",
                        child: buildUsageLimitsSection(),
                      ),
                      SizedBox(height: 24),

                      // Validity Period
                      _buildSection(
                        title: "Validity Period",
                        child: buildValidityPeriodSection(),
                      ),
                      SizedBox(height: 24),

                      // Applicable Products/Categories
                      _buildSection(
                        title: "Applicable On",
                        child: buildApplicabilitySection(),
                      ),
                      SizedBox(height: 24),

                      // User Eligibility
                      _buildSection(
                        title: "User Eligibility",
                        child: buildUserEligibilitySection(),
                      ),
                      SizedBox(height: 24),

                      // Coupon Settings
                      _buildSection(
                        title: "Coupon Settings",
                        child: buildCouponSettingsSection(),
                      ),
                      SizedBox(height: 24),

                      // Terms and Conditions
                      _buildSection(
                        title: "Terms & Conditions",
                        child: buildTermsSection(),
                      ),
                      SizedBox(height: 32),

                      // Submit button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : () {
                            if (validateForm()) {
                              addCouponToDb();
                            }
                          },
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
                              SizedBox(width: 12),
                              Text(
                                "Creating Coupon...",
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          )
                              : Text(
                            "Create Coupon",
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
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

  Widget buildDisplaySettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          title: Text(
            "Display on Homepage/Poster",
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            "Enable this to show coupon images on homepage",
            style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600]),
          ),
          value: displayOnHomepage,
          onChanged: (value) {
            setState(() {
              displayOnHomepage = value!;
              if (!displayOnHomepage) {
                lightThemeImages.clear();
                darkThemeImages.clear();
                lightThemeImageNames.clear();
                darkThemeImageNames.clear();
              }
            });
          },
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: mediumJungleGreen,
        ),
        if (displayOnHomepage)
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: mediumJungleGreen.withOpacity(0.1),
              border: Border.all(color: mediumJungleGreen.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: mediumJungleGreen, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "You will need to upload images for both light and dark themes below",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: darkJungleGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget buildThemeImageUploadSection() {
    return Column(
      children: [
        // Light Theme Image Upload
        buildSingleThemeImageUpload(
          title: "Light Theme Image",
          subtitle: "Image to display in light mode",
          images: lightThemeImages,
          imageNames: lightThemeImageNames,
          onUpload: () => pickThemeImage(true),
          onRemove: (index) => removeThemeImage(true, index),
          icon: Icons.light_mode,
          color: Colors.orange,
        ),

        SizedBox(height: 20),

        // Dark Theme Image Upload
        buildSingleThemeImageUpload(
          title: "Dark Theme Image",
          subtitle: "Image to display in dark mode",
          images: darkThemeImages,
          imageNames: darkThemeImageNames,
          onUpload: () => pickThemeImage(false),
          onRemove: (index) => removeThemeImage(false, index),
          icon: Icons.dark_mode,
          color: mediumJungleGreen,
        ),
      ],
    );
  }

  Widget buildSingleThemeImageUpload({
    required String title,
    required String subtitle,
    required List<Uint8List> images,
    required List<String> imageNames,
    required VoidCallback onUpload,
    required Function(int) onRemove,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 8),

        DottedBorder(
          borderType: BorderType.RRect,
          radius: const Radius.circular(4),
          dashPattern: const [8, 4],
          color: color,
          strokeWidth: 1.5,
          child: Container(
            height: 120,
            width: double.infinity,
            color: Colors.white,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.add_photo_alternate, size: 32),
                    color: color,
                    onPressed: onUpload,
                  ),
                  Text(
                    "Upload ${title}",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Display uploaded images
        if (images.isNotEmpty) ...[
          SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: images.asMap().entries.map((entry) {
              int index = entry.key;
              Uint8List imageBytes = entry.value;
              return Stack(
                children: [
                  Container(
                    width: 80,
                    height: 60,
                    decoration: BoxDecoration(
                      border: Border.all(color: color, width: 2),
                    ),
                    child: Image.memory(
                      imageBytes,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () => onRemove(index),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget buildBasicCouponInfoSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildTextField("Coupon Code*", couponCodeController, required: true, hintText: "e.g., SAVE20"),
            ),
            SizedBox(width: 16),
            Expanded(
              child: _buildTextField("Coupon Name*", couponNameController, required: true, hintText: "e.g., Summer Sale"),
            ),
          ],
        ),
        SizedBox(height: 16),
        _buildTextField("Description", descriptionController, maxLines: 3, hintText: "Describe your coupon offer"),
        SizedBox(height: 16),
        _buildDropdownField("Coupon Type", couponType, ['general', 'first_time', 'referral', 'seasonal'], (value) {
          setState(() {
            couponType = value!;
          });
        }),
      ],
    );
  }

  Widget buildDiscountConfigSection() {
    return Column(
      children: [
        _buildDropdownField("Discount Type", discountType, ['percentage', 'fixed_amount', 'free_shipping'], (value) {
          setState(() {
            discountType = value!;
          });
        }),
        SizedBox(height: 16),
        if (discountType == 'percentage') ...[
          Row(
            children: [
              Expanded(
                child: _buildTextField("Discount Percentage*", discountPercentController,
                    keyboardType: TextInputType.number, required: true, hintText: "e.g., 20"),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildTextField("Maximum Discount Amount", maximumDiscountController,
                    keyboardType: TextInputType.number, hintText: "e.g., 500"),
              ),
            ],
          ),
        ] else if (discountType == 'fixed_amount') ...[
          Row(
            children: [
              Expanded(
                child: _buildTextField("Discount Amount*", discountValueController,
                    keyboardType: TextInputType.number, required: true, hintText: "e.g., 100"),
              ),
              SizedBox(width: 16),
              Expanded(child: SizedBox()),
            ],
          ),
        ],
        SizedBox(height: 16),
        _buildTextField("Minimum Order Value", minimumOrderController,
            keyboardType: TextInputType.number, hintText: "e.g., 999"),
      ],
    );
  }

  Widget buildUsageLimitsSection() {
    return Row(
      children: [
        Expanded(
          child: _buildTextField("Total Usage Limit", usageLimitController,
              keyboardType: TextInputType.number, hintText: "e.g., 100"),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildTextField("Per User Limit", userUsageLimitController,
              keyboardType: TextInputType.number, hintText: "e.g., 1"),
        ),
      ],
    );
  }

  Widget buildValidityPeriodSection() {
    return Row(
      children: [
        Expanded(
          child: _buildDateField("Start Date*", startDate, (date) {
            setState(() {
              startDate = date;
            });
          }),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildDateField("End Date*", endDate, (date) {
            setState(() {
              endDate = date;
            });
          }),
        ),
      ],
    );
  }

  Widget buildApplicabilitySection() {
    return Column(
      children: [
        _buildDropdownField("Apply To", applicableOn,
            ['all_products', 'specific_categories', 'specific_products'], (value) {
              setState(() {
                applicableOn = value!;
              });
            }),

        if (applicableOn == 'specific_categories') ...[
          SizedBox(height: 16),
          _buildCategorySelection(),
        ],

        if (applicableOn == 'specific_products') ...[
          SizedBox(height: 16),
          _buildProductSelection(),
        ],
      ],
    );
  }

  Widget buildUserEligibilitySection() {
    return _buildDropdownField("Eligible Users", userEligibility,
        ['all_users', 'new_users', 'existing_users', 'premium_users'], (value) {
          setState(() {
            userEligibility = value!;
          });
        });
  }

  Widget buildCouponSettingsSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                title: Text("Active", style: GoogleFonts.inter(fontSize: 14)),
                value: isActive,
                onChanged: (value) {
                  setState(() {
                    isActive = value!;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: mediumJungleGreen,
              ),
            ),
            Expanded(
              child: CheckboxListTile(
                title: Text("Public", style: GoogleFonts.inter(fontSize: 14)),
                value: isPublic,
                onChanged: (value) {
                  setState(() {
                    isPublic = value!;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: mediumJungleGreen,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                title: Text("Free Shipping", style: GoogleFonts.inter(fontSize: 14)),
                value: allowFreeShipping,
                onChanged: (value) {
                  setState(() {
                    allowFreeShipping = value!;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: mediumJungleGreen,
              ),
            ),
            Expanded(
              child: CheckboxListTile(
                title: Text("Stack with Others", style: GoogleFonts.inter(fontSize: 14)),
                value: stackWithOtherCoupons,
                onChanged: (value) {
                  setState(() {
                    stackWithOtherCoupons = value!;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: mediumJungleGreen,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                title: Text("Auto Apply", style: GoogleFonts.inter(fontSize: 14)),
                value: autoApply,
                onChanged: (value) {
                  setState(() {
                    autoApply = value!;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: mediumJungleGreen,
              ),
            ),
            Expanded(
              child: CheckboxListTile(
                title: Text("Show on Homepage", style: GoogleFonts.inter(fontSize: 14)),
                value: showOnHomepage,
                onChanged: (value) {
                  setState(() {
                    showOnHomepage = value!;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: mediumJungleGreen,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildTermsSection() {
    return _buildTextField("Terms & Conditions", termsController, maxLines: 5,
        hintText: "Enter detailed terms and conditions for this coupon");
  }

  Widget _buildTextField(String label, TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool required = false,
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
          keyboardType: keyboardType,
          maxLines: maxLines,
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

  Widget _buildDropdownField(String label, String value, List<String> options, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(4),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: SizedBox(),
            items: options.map((String option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(
                  option.replaceAll('_', ' ').toUpperCase(),
                  style: GoogleFonts.inter(fontSize: 14),
                ),
              );
            }).toList(),
            onChanged: onChanged,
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
          "Select Categories",
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),
        ),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: availableCategories.map((category) {
            bool isSelected = selectedCategories.contains(category);
            return FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    selectedCategories.add(category);
                  } else {
                    selectedCategories.remove(category);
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

  Widget _buildProductSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Select Products",
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[700]),
        ),
        SizedBox(height: 8),
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(4),
          ),
          child: ListView.builder(
            itemCount: availableProducts.length,
            itemBuilder: (context, index) {
              final product = availableProducts[index];
              bool isSelected = selectedProducts.contains(product['productid']);

              return CheckboxListTile(
                title: Text(product['name'], style: GoogleFonts.inter(fontSize: 14)),
                subtitle: Text("₹${product['price']}", style: GoogleFonts.inter(fontSize: 12)),
                value: isSelected,
                onChanged: (selected) {
                  setState(() {
                    if (selected!) {
                      selectedProducts.add(product['productid']);
                    } else {
                      selectedProducts.remove(product['productid']);
                    }
                  });
                },
                dense: true,
                activeColor: mediumJungleGreen,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(String label, DateTime? selectedDate, Function(DateTime) onDateSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(Duration(days: 365)),
            );
            if (picked != null) {
              onDateSelected(picked);
            }
          },
          child: Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, color: mediumJungleGreen, size: 20),
                SizedBox(width: 10),
                Text(
                  selectedDate != null
                      ? "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"
                      : "Select Date",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: selectedDate != null ? Colors.black : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> pickThemeImage(bool isLightTheme) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          if (isLightTheme) {
            lightThemeImages.clear();
            lightThemeImageNames.clear();
            lightThemeImages.add(result.files.first.bytes!);
            lightThemeImageNames.add(result.files.first.name);
          } else {
            darkThemeImages.clear();
            darkThemeImageNames.clear();
            darkThemeImages.add(result.files.first.bytes!);
            darkThemeImageNames.add(result.files.first.name);
          }
        });
      }
    } catch (e) {
      _showErrorSnackBar("Error picking image: $e");
    }
  }

  void removeThemeImage(bool isLightTheme, int index) {
    setState(() {
      if (isLightTheme) {
        lightThemeImages.removeAt(index);
        lightThemeImageNames.removeAt(index);
      } else {
        darkThemeImages.removeAt(index);
        darkThemeImageNames.removeAt(index);
      }
    });
  }

  Future<void> addCouponToDb() async {
    setState(() {
      isLoading = true;
    });

    try {
      List<String> lightThemeUrls = [];
      List<String> darkThemeUrls = [];

      if (displayOnHomepage) {
        if (lightThemeImages.isNotEmpty) {
          lightThemeUrls = await uploadThemeImagesToStorage(lightThemeImages, lightThemeImageNames, 'light');
        }
        if (darkThemeImages.isNotEmpty) {
          darkThemeUrls = await uploadThemeImagesToStorage(darkThemeImages, darkThemeImageNames, 'dark');
        }
      }

      String couponId = DateTime.now().millisecondsSinceEpoch.toString();

      double discountPercent = double.tryParse(discountPercentController.text) ?? 0;
      double discountAmount = double.tryParse(discountValueController.text) ?? 0;
      double minimumOrder = double.tryParse(minimumOrderController.text) ?? 0;
      double maxDiscount = double.tryParse(maximumDiscountController.text) ?? 0;
      int totalUsageLimit = int.tryParse(usageLimitController.text) ?? 0;
      int userUsageLimit = int.tryParse(userUsageLimitController.text) ?? 1;

      Map<String, dynamic> couponData = {
        'couponId': couponId,
        'couponCode': couponCodeController.text.trim().toUpperCase(),
        'couponName': couponNameController.text.trim(),
        'description': descriptionController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'discountType': discountType,
        'discountPercent': discountPercent,
        'discountAmount': discountAmount,
        'minimumOrderValue': minimumOrder,
        'maximumDiscountAmount': maxDiscount,
        'totalUsageLimit': totalUsageLimit,
        'userUsageLimit': userUsageLimit,
        'currentUsageCount': 0,
        'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
        'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
        'couponType': couponType,
        'applicableOn': applicableOn,
        'selectedCategories': selectedCategories,
        'selectedProducts': selectedProducts,
        'excludedCategories': excludedCategories,
        'excludedProducts': excludedProducts,
        'userEligibility': userEligibility,
        'isActive': isActive,
        'isPublic': isPublic,
        'allowFreeShipping': allowFreeShipping,
        'stackWithOtherCoupons': stackWithOtherCoupons,
        'autoApply': autoApply,
        'showOnHomepage': showOnHomepage,
        'displayOnHomepage': displayOnHomepage,
        'lightThemeImages': lightThemeUrls,
        'darkThemeImages': darkThemeUrls,
        'termsAndConditions': termsController.text.trim(),
        'totalSavings': 0.0,
        'usedByUsers': [],
      };

      await FirebaseFirestore.instance
          .collection('coupons')
          .doc(couponId)
          .set(couponData);

      _showSuccessSnackBar("Coupon created successfully!");
      Navigator.pop(context);

    } catch (e) {
      _showErrorSnackBar("Error creating coupon: $e");
      print("Error creating coupon: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<List<String>> uploadThemeImagesToStorage(List<Uint8List> images, List<String> imageNames, String theme) async {
    List<String> downloadUrls = [];

    try {
      for (int i = 0; i < images.length; i++) {
        String fileName = '${DateTime.now().millisecondsSinceEpoch}_${theme}_${imageNames[i]}';
        Reference storageRef = FirebaseStorage.instance
            .ref()
            .child('coupon_images')
            .child(theme)
            .child(fileName);

        UploadTask uploadTask = storageRef.putData(images[i]);
        TaskSnapshot snapshot = await uploadTask;
        String downloadUrl = await snapshot.ref.getDownloadURL();
        downloadUrls.add(downloadUrl);
      }

      return downloadUrls;
    } catch (e) {
      throw Exception('Error uploading $theme theme images: $e');
    }
  }

  bool validateForm() {
    if (couponCodeController.text.trim().isEmpty) {
      _showErrorSnackBar("Coupon code is required");
      return false;
    }

    if (couponNameController.text.trim().isEmpty) {
      _showErrorSnackBar("Coupon name is required");
      return false;
    }

    if (discountType == 'percentage' && discountPercentController.text.trim().isEmpty) {
      _showErrorSnackBar("Discount percentage is required");
      return false;
    }

    if (discountType == 'fixed_amount' && discountValueController.text.trim().isEmpty) {
      _showErrorSnackBar("Discount amount is required");
      return false;
    }

    if (startDate == null || endDate == null) {
      _showErrorSnackBar("Start and end dates are required");
      return false;
    }

    if (startDate!.isAfter(endDate!)) {
      _showErrorSnackBar("Start date must be before end date");
      return false;
    }

    if (displayOnHomepage) {
      if (lightThemeImages.isEmpty || darkThemeImages.isEmpty) {
        _showErrorSnackBar("Both light and dark theme images are required when displaying on homepage");
        return false;
      }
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
        backgroundColor: mediumJungleGreen,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _collapseController.dispose();
    couponCodeController.dispose();
    couponNameController.dispose();
    descriptionController.dispose();
    discountPercentController.dispose();
    discountValueController.dispose();
    minimumOrderController.dispose();
    maximumDiscountController.dispose();
    usageLimitController.dispose();
    userUsageLimitController.dispose();
    termsController.dispose();
    super.dispose();
  }
}
