import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:modistawearsadmin/components/productcard.dart';

class AllCategoriesPage extends StatefulWidget {
  const AllCategoriesPage({Key? key}) : super(key: key);

  @override
  State<AllCategoriesPage> createState() => _AllCategoriesPageState();
}

class _AllCategoriesPageState extends State<AllCategoriesPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;

  TextEditingController searchController = TextEditingController();
  String searchQuery = "";
  String selectedCategory = "all";
  String selectedSubcategory = "all";

  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  List<Map<String, dynamic>> subcategories = [];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _fetchSubcategories();
    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text.toLowerCase();
      });
    });
  }

  void _initializeAnimations() {
    _animationController = AnimationController(duration: Duration(milliseconds: 800), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));
    _animationController.forward();

    _collapseController = AnimationController(duration: Duration(milliseconds: 300), vsync: this);
    _collapseAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _collapseController, curve: Curves.easeInOut));
  }

  void _toggleCollapse() {
    setState(() {
      isCollapsed = !isCollapsed;
      isCollapsed ? _collapseController.forward() : _collapseController.reverse();
    });
  }

  Future<void> _fetchSubcategories() async {
    final snapshot = await FirebaseFirestore.instance.collection('subcategories').get();
    setState(() {
      subcategories = [
        ...snapshot.docs.map((doc) => doc.data()).toList()
      ];
    });
  }

  List<QueryDocumentSnapshot> filterProducts(List<QueryDocumentSnapshot> products) {
    List<QueryDocumentSnapshot> filtered = products;

    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((product) {
        final data = product.data() as Map<String, dynamic>;
        final name = (data['name'] ?? '').toString().toLowerCase();
        final productId = (data['productid'] ?? '').toString().toLowerCase();
        return name.contains(searchQuery) || productId.contains(searchQuery);
      }).toList();
    }

    if (selectedSubcategory != "all") {
      filtered = filtered.where((product) {
        final data = product.data() as Map<String, dynamic>;
        final subcat = (data['subCategories'] ?? '').toString();
        return subcat == selectedSubcategory;
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            _buildCollapsibleHeader(),
            _buildSearchSection(),
            _buildSubcategoryFilter(),
            Expanded(child: _buildProductsList()),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsibleHeader() {
    return AnimatedBuilder(
      animation: _collapseAnimation,
      builder: (context, child) {
        return Container(
          height: (1 - _collapseAnimation.value) * 120,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: (1 - _collapseAnimation.value) * 16),
          decoration: BoxDecoration(color: darkJungleGreen, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: Offset(0, 2))]),
          child: Opacity(
            opacity: 1 - _collapseAnimation.value,
            child: Row(
              children: [
                Icon(Icons.category, color: Colors.white, size: 28),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('All Categories', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                      Text('Browse products from all categories', style: GoogleFonts.inter(fontSize: 14, color: Colors.white.withOpacity(0.8))),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _toggleCollapse,
                  icon: Icon(isCollapsed ? Icons.expand_more : Icons.expand_less, color: Colors.white),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchSection() {
    return Container(
      padding: EdgeInsets.all(24),
      color: Colors.white,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 1000),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: "Search products across all subcategories...",
              prefixIcon: Icon(Icons.search, color: mediumJungleGreen, size: 24),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: mediumJungleGreen)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: darkJungleGreen, width: 2)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade300)),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.all(16),
            ),
            style: GoogleFonts.inter(fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildSubcategoryFilter() {
    return Container(
      height: 48,
      color: Colors.white,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        separatorBuilder: (_, __) => SizedBox(width: 12),
        itemCount: subcategories.length,
        itemBuilder: (context, index) {
          final subcat = subcategories[index];
          final isSelected = selectedSubcategory == subcat['subcategory_name'];

          return ChoiceChip(
            label: Text(subcat['subcategory_name'], style: GoogleFonts.inter(fontSize: 14)),
            selected: isSelected,
            onSelected: (_) {
              setState(() {
                selectedSubcategory = subcat['subcategory_name'];
              });
            },
            selectedColor: darkJungleGreen,
            backgroundColor: Colors.grey[200],
            labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
          );
        },
      ),
    );
  }

  Widget _buildProductsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("products").orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: darkJungleGreen));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text("No products found", style: GoogleFonts.inter(fontSize: 18, color: Colors.grey[600])));
        }

        List<QueryDocumentSnapshot> filteredProducts = filterProducts(snapshot.data!.docs);

        if (filteredProducts.isEmpty) {
          return Center(child: Text("No products match your filters", style: GoogleFonts.inter(fontSize: 18, color: Colors.grey[600])));
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            int crossAxisCount = constraints.maxWidth > 1600 ? 4 : constraints.maxWidth > 1200 ? 3 : constraints.maxWidth > 800 ? 2 : 1;
            double itemWidth = (constraints.maxWidth - (24 * 2) - (16 * (crossAxisCount - 1))) / crossAxisCount;

            return SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: Wrap(
                spacing: 16,
                runSpacing: 16,
                children: filteredProducts.map((doc) {
                  int index = filteredProducts.indexOf(doc);
                  return SizedBox(
                    width: itemWidth,
                    child: productcard(index: index, snapshot: snapshot, filteredProducts: filteredProducts),
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _collapseController.dispose();
    searchController.dispose();
    super.dispose();
  }
}