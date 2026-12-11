import 'package:flutter/material.dart';

import '../models/spend_category.dart';

class CategoryStyle {
  const CategoryStyle({required this.icon, required this.color});

  final IconData icon;
  final Color color;
}

CategoryStyle categoryStyle(SpendCategory category) {
  switch (category) {
    case SpendCategory.food:
      return const CategoryStyle(
        icon: Icons.restaurant_rounded,
        color: Color(0xFFF97316),
      );
    case SpendCategory.transport:
      return const CategoryStyle(
        icon: Icons.directions_car_rounded,
        color: Color(0xFF3B82F6),
      );
    case SpendCategory.shopping:
      return const CategoryStyle(
        icon: Icons.shopping_bag_rounded,
        color: Color(0xFFEC4899),
      );
    case SpendCategory.bills:
      return const CategoryStyle(
        icon: Icons.receipt_long_rounded,
        color: Color(0xFF8B5CF6),
      );
    case SpendCategory.health:
      return const CategoryStyle(
        icon: Icons.health_and_safety_rounded,
        color: Color(0xFF14B8A6),
      );
    case SpendCategory.education:
      return const CategoryStyle(
        icon: Icons.school_rounded,
        color: Color(0xFF6366F1),
      );
    case SpendCategory.entertainment:
      return const CategoryStyle(
        icon: Icons.movie_rounded,
        color: Color(0xFFF43F5E),
      );
    case SpendCategory.rent:
      return const CategoryStyle(
        icon: Icons.home_rounded,
        color: Color(0xFFA16207),
      );
    case SpendCategory.salary:
      return const CategoryStyle(
        icon: Icons.payments_rounded,
        color: Color(0xFF10B981),
      );
    case SpendCategory.freelance:
      return const CategoryStyle(
        icon: Icons.work_rounded,
        color: Color(0xFF06B6D4),
      );
    case SpendCategory.gift:
      return const CategoryStyle(
        icon: Icons.card_giftcard_rounded,
        color: Color(0xFFEAB308),
      );
    case SpendCategory.other:
      return const CategoryStyle(
        icon: Icons.category_rounded,
        color: Color(0xFF64748B),
      );
  }
}
