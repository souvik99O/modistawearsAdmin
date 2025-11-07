import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:modistawearsadmin/pages/compactusercard.dart';

class customerpage extends StatefulWidget {
  const customerpage({super.key});

  @override
  State<customerpage> createState() => _customerpageState();
}

class _customerpageState extends State<customerpage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _collapseController;
  late Animation<double> _collapseAnimation;

  bool isCollapsed = false;

  // Dark Jungle Green color scheme
  final Color darkJungleGreen = Color(0xFF1A2421);
  final Color lightJungleGreen = Color(0xFF2D4A3D);
  final Color mediumJungleGreen = Color(0xFF3E6B5A);

  // Controllers and state variables
  TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> allUsers = [];
  List<Map<String, dynamic>> filteredUsers = [];
  bool isLoading = true;
  String selectedSort = "name_asc";
  String selectedGenderFilter = "all";
  String selectedRoleFilter = "all";

  // Sort options
  final List<Map<String, dynamic>> sortOptions = [
    {"label": "Name A-Z", "value": "name_asc"},
    {"label": "Name Z-A", "value": "name_desc"},
    {"label": "Email A-Z", "value": "email_asc"},
    {"label": "Email Z-A", "value": "email_desc"},
    {"label": "Newest First", "value": "newest"},
    {"label": "Oldest First", "value": "oldest"},
  ];

  // Filter options
  final List<Map<String, dynamic>> genderFilters = [
    {"label": "All Genders", "value": "all"},
    {"label": "Male", "value": "Male"},
    {"label": "Female", "value": "Female"},
    {"label": "Other", "value": "Other"},
  ];

  final List<Map<String, dynamic>> roleFilters = [
    {"label": "All Roles", "value": "all"},
    {"label": "User", "value": "user"},
    {"label": "Admin", "value": "admin"},
  ];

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

    searchController.addListener(_filterUsers);
    fetchUsers();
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

  Future<List<Map<String, dynamic>>> fetchUsers() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('Users')
          .get();

      if (snapshot.docs.isEmpty) {
        setState(() {
          allUsers = [];
          isLoading = false;
        });
        _applyFiltersAndSort();
        return [];
      }

      List<Map<String, dynamic>> users = [];

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        // Handle address properly - it can be List or Map
        Map<String, dynamic> addressMap = {};
        if (data['address'] != null) {
          if (data['address'] is List && (data['address'] as List).isNotEmpty) {
            var firstAddress = (data['address'] as List)[0];
            if (firstAddress is Map) {
              addressMap = Map<String, dynamic>.from(firstAddress);
            }
          } else if (data['address'] is Map) {
            addressMap = Map<String, dynamic>.from(data['address']);
          }
        }

        Map<String, dynamic> userEntry = {
          'id': doc.id,
          'userID': data['userID'] ?? '',
          'name': data['name'] ?? 'Unknown',
          'email': data['email'] ?? 'No email',
          'mobile': data['mobile'] ?? 'No mobile',
          'gender': data['gender'] ?? 'Not specified',
          'role': data['role'] ?? 'user',
          'dob': data['dob'] ?? '',
          'lastUpdated': data['lastUpdated'],
          'address': addressMap,
          'cart': data['cart'] != null
              ? List<dynamic>.from(data['cart'])
              : [],
          'wishlist': data['wishlist'] != null
              ? List<dynamic>.from(data['wishlist'])
              : [],
        };

        users.add(userEntry);
      }

      setState(() {
        allUsers = users;
        isLoading = false;
      });

      _applyFiltersAndSort();
      return users;
    } catch (e) {
      setState(() {
        allUsers = [];
        isLoading = false;
      });
      return [];
    }
  }

  void _filterUsers() {
    _applyFiltersAndSort();
  }

  void _applyFiltersAndSort() {
    List<Map<String, dynamic>> filtered = List.from(allUsers);

    // Apply search filter
    if (searchController.text.isNotEmpty) {
      filtered = filtered.where((user) {
        String searchTerm = searchController.text.toLowerCase();
        return (user['name']?.toString().toLowerCase().contains(searchTerm) ?? false) ||
            (user['email']?.toString().toLowerCase().contains(searchTerm) ?? false) ||
            (user['mobile']?.toString().toLowerCase().contains(searchTerm) ?? false) ||
            (user['userID']?.toString().toLowerCase().contains(searchTerm) ?? false);
      }).toList();
    }

    // Apply gender filter
    if (selectedGenderFilter != "all") {
      filtered = filtered.where((user) {
        return user['gender']?.toString().toLowerCase() == selectedGenderFilter.toLowerCase();
      }).toList();
    }

    // Apply role filter
    if (selectedRoleFilter != "all") {
      filtered = filtered.where((user) {
        return user['role']?.toString().toLowerCase() == selectedRoleFilter.toLowerCase();
      }).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      switch (selectedSort) {
        case "name_asc":
          return (a['name'] ?? '').toString().toLowerCase().compareTo((b['name'] ?? '').toString().toLowerCase());
        case "name_desc":
          return (b['name'] ?? '').toString().toLowerCase().compareTo((a['name'] ?? '').toString().toLowerCase());
        case "email_asc":
          return (a['email'] ?? '').toString().toLowerCase().compareTo((b['email'] ?? '').toString().toLowerCase());
        case "email_desc":
          return (b['email'] ?? '').toString().toLowerCase().compareTo((a['email'] ?? '').toString().toLowerCase());
        case "newest":
          Timestamp timestampA = a['lastUpdated'] ?? Timestamp.now();
          Timestamp timestampB = b['lastUpdated'] ?? Timestamp.now();
          return timestampB.compareTo(timestampA);
        case "oldest":
          Timestamp timestampA = a['lastUpdated'] ?? Timestamp.now();
          Timestamp timestampB = b['lastUpdated'] ?? Timestamp.now();
          return timestampA.compareTo(timestampB);
        default:
          return 0;
      }
    });

    setState(() {
      filteredUsers = filtered;
    });
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
              ),
              child: Column(
                children: [
                  // Modal Header
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: darkJungleGreen,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Sort & Filter Users",
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close, size: 24, color: Colors.white),
                        ),
                      ],
                    ),
                  ),

                  // Modal Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Sort Section
                          Text(
                            "Sort By",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: darkJungleGreen,
                            ),
                          ),
                          SizedBox(height: 16),
                          ...sortOptions.map((option) {
                            return RadioListTile<String>(
                              title: Text(
                                option['label'],
                                style: GoogleFonts.inter(fontSize: 16),
                              ),
                              value: option['value'],
                              groupValue: selectedSort,
                              onChanged: (value) {
                                setModalState(() {
                                  selectedSort = value!;
                                });
                              },
                              activeColor: mediumJungleGreen,
                            );
                          }).toList(),

                          SizedBox(height: 24),

                          // Gender Filter Section
                          Text(
                            "Filter by Gender",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: darkJungleGreen,
                            ),
                          ),
                          SizedBox(height: 16),
                          ...genderFilters.map((option) {
                            return RadioListTile<String>(
                              title: Text(
                                option['label'],
                                style: GoogleFonts.inter(fontSize: 16),
                              ),
                              value: option['value'],
                              groupValue: selectedGenderFilter,
                              onChanged: (value) {
                                setModalState(() {
                                  selectedGenderFilter = value!;
                                });
                              },
                              activeColor: mediumJungleGreen,
                            );
                          }).toList(),

                          SizedBox(height: 24),

                          // Role Filter Section
                          Text(
                            "Filter by Role",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: darkJungleGreen,
                            ),
                          ),
                          SizedBox(height: 16),
                          ...roleFilters.map((option) {
                            return RadioListTile<String>(
                              title: Text(
                                option['label'],
                                style: GoogleFonts.inter(fontSize: 16),
                              ),
                              value: option['value'],
                              groupValue: selectedRoleFilter,
                              onChanged: (value) {
                                setModalState(() {
                                  selectedRoleFilter = value!;
                                });
                              },
                              activeColor: mediumJungleGreen,
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),

                  // Apply Button
                  Container(
                    padding: EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _applyFiltersAndSort();
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mediumJungleGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: Text(
                          "Apply Filters",
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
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
                        Icon(Icons.people, color: Colors.white, size: 28),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Customer Management',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'View all registered customers',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                            });
                            fetchUsers();
                          },
                          icon: Icon(Icons.refresh, color: Colors.white),
                          tooltip: "Refresh Users",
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

            // Search and Filter Section
            Container(
              padding: EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: "Search by name, email, mobile, or user ID...",
                      prefixIcon: Icon(Icons.search, color: mediumJungleGreen),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: mediumJungleGreen),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: darkJungleGreen, width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.all(16),
                    ),
                    style: GoogleFonts.inter(fontSize: 16),
                  ),
                  SizedBox(height: 16),

                  // Filter Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _showFilterModal,
                      icon: Icon(Icons.filter_alt, color: Colors.white),
                      label: Text(
                        "Sort & Filter",
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mediumJungleGreen,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Users List
            Expanded(
              child: isLoading
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: darkJungleGreen, strokeWidth: 2),
                    SizedBox(height: 16),
                    Text(
                      "Loading users...",
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              )
                  : filteredUsers.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      "No users found",
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Try adjusting your search or filters",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              )
                  : Column(
                children: [
                  // Results Count
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    color: Colors.grey.shade50,
                    child: Text(
                      "${filteredUsers.length} users found",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: darkJungleGreen,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  // Users List
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.all(24),
                      itemCount: filteredUsers.length,
                      itemBuilder: (context, index) {
                        return CompactUserCard(user: filteredUsers[index]);
                      },
                    ),
                  ),
                ],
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
    searchController.dispose();
    super.dispose();
  }
}
