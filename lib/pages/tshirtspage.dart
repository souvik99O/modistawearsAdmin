import 'package:flutter/material.dart';
import 'package:modistawearsadmin/pages/BasseCategoryPage.dart';


class tshirtspage extends BaseCategoryPage {
  const tshirtspage({Key? key}) : super(
    key: key,
    pageTitle: "T-Shirts Collection",
    pageDescription: "Manage couple category t-shirts for your website",
    productType: "couple",
    pageIcon: Icons.checkroom,
    categoryDescription: "Perfect designs for couples looking to match their style",
  );

  @override
  State<tshirtspage> createState() => _tshirtspageState();
}

class _tshirtspageState extends BaseCategoryPageState<tshirtspage> {
  // No additional customization needed for T-shirts page
  // All functionality is inherited from the base class
}
