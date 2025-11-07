import 'package:flutter/material.dart';
import 'package:modistawearsadmin/pages/BasseCategoryPage.dart';


class shirtspage extends BaseCategoryPage {
  const shirtspage({Key? key}) : super(
    key: key,
    pageTitle: "Shirts Collection",
    pageDescription: "Manage GenZ category shirts for your website",
    productType: "genz",
    pageIcon: Icons.business_center,
    categoryDescription: "Trendy shirts designed for the GenZ generation",
  );

  @override
  State<shirtspage> createState() => _shirtspageState();
}

class _shirtspageState extends BaseCategoryPageState<shirtspage> {
  // No additional customization needed for Shirts page
  // All functionality is inherited from the base class
}
