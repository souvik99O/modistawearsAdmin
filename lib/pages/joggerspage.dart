import 'package:flutter/material.dart';
import 'package:modistawearsadmin/pages/BasseCategoryPage.dart';


class joggerspage extends BaseCategoryPage {
  const joggerspage({Key? key}) : super(
    key: key,
    pageTitle: "Joggers Collection",
    pageDescription: "Manage traveller category joggers for your website",
    productType: "traveller",
    pageIcon: Icons.directions_run,
    categoryDescription: "Comfortable joggers perfect for travel and adventure",
  );

  @override
  State<joggerspage> createState() => _joggerspageState();
}

class _joggerspageState extends BaseCategoryPageState<joggerspage> {
  // No additional customization needed for Joggers page
  // All functionality is inherited from the base class
}
