import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// The categories the user can choose (the same list as the backend, without UNCATEGORIZED).
const List<String> selectableCategories = [
  'FOOD',
  'GROCERIES',
  'ELECTRONICS',
  'HEALTHCARE',
  'CLOTHING',
  'HOME',
  'TRANSPORT',
  'ENTERTAINMENT',
  'PERSONAL_CARE',
  'OTHER',
];

/// Categories have no colors of their own; in charts they take navy shades by rank.
IconData categoryIcon(String category) {
  switch (category) {
    case 'FOOD':
      return Icons.restaurant_outlined;
    case 'GROCERIES':
      return Icons.shopping_basket_outlined;
    case 'ELECTRONICS':
      return Icons.devices_outlined;
    case 'HEALTHCARE':
      return Icons.medical_services_outlined;
    case 'CLOTHING':
      return Icons.checkroom_outlined;
    case 'HOME':
      return Icons.chair_outlined;
    case 'TRANSPORT':
      return Icons.directions_car_outlined;
    case 'ENTERTAINMENT':
      return Icons.confirmation_number_outlined;
    case 'PERSONAL_CARE':
      return Icons.spa_outlined;
    case 'OTHER':
      return Icons.category_outlined;
    default:
      return Icons.help_outline;
  }
}

/// The category name in the app's language.
String categoryName(String category, AppLocalizations t) {
  switch (category) {
    case 'FOOD':
      return t.categoryFood;
    case 'GROCERIES':
      return t.categoryGroceries;
    case 'ELECTRONICS':
      return t.categoryElectronics;
    case 'HEALTHCARE':
      return t.categoryHealthcare;
    case 'CLOTHING':
      return t.categoryClothing;
    case 'HOME':
      return t.categoryHome;
    case 'TRANSPORT':
      return t.categoryTransport;
    case 'ENTERTAINMENT':
      return t.categoryEntertainment;
    case 'PERSONAL_CARE':
      return t.categoryPersonalCare;
    case 'OTHER':
      return t.categoryOther;
    default:
      return t.categoryUncategorized;
  }
}
