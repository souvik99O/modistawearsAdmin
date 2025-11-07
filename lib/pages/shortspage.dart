import 'package:flutter/material.dart';
import 'package:modistawearsadmin/pages/BasseCategoryPage.dart';


class shortspage extends BaseCategoryPage {
  const shortspage({Key? key}) : super(
    key: key,
    pageTitle: "Shorts Collection",
    pageDescription: "Manage health freak category shorts for your website",
    productType: "healthfreak",
    pageIcon: Icons.fitness_center,
    categoryDescription: "Athletic shorts perfect for fitness enthusiasts",
  );

  @override
  State<shortspage> createState() => _shortspageState();
}

class _shortspageState extends BaseCategoryPageState<shortspage> {
  // No additional customization needed for Shorts page
  // All functionality is inherited from the base class
}
