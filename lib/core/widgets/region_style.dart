import 'package:flutter/material.dart';

/// Original, easily replaceable visual identity per region
/// (colour + icon; SRS 9 requirement for non-administrative look).
class RegionStyle {
  const RegionStyle(this.color, this.icon);

  final Color color;
  final IconData icon;

  static const _styles = <String, RegionStyle>{
    'number_valley': RegionStyle(Color(0xFF2E7D32), Icons.terrain),
    'sum_village': RegionStyle(Color(0xFFEF6C00), Icons.cottage),
    'multiplication_forest': RegionStyle(Color(0xFF33691E), Icons.forest),
    'division_harbour': RegionStyle(Color(0xFF01579B), Icons.anchor),
    'operations_kingdom': RegionStyle(Color(0xFF6A1B9A), Icons.castle),
    'symbol_temple': RegionStyle(Color(0xFF4E342E), Icons.account_balance),
    'factor_forge': RegionStyle(Color(0xFFBF360C), Icons.construction),
    'fraction_islands': RegionStyle(Color(0xFF00838F), Icons.beach_access),
    'decimal_market': RegionStyle(Color(0xFFF9A825), Icons.storefront),
    'measurement_workshop': RegionStyle(Color(0xFF455A64), Icons.straighten),
    'time_city': RegionStyle(Color(0xFF283593), Icons.schedule),
    'data_garden': RegionStyle(Color(0xFF558B2F), Icons.yard),
    'angle_laboratory': RegionStyle(Color(0xFF00695C), Icons.architecture),
    'triangle_mountain': RegionStyle(Color(0xFF5D4037), Icons.change_history),
  };

  static RegionStyle of(String theme) =>
      _styles[theme] ?? const RegionStyle(Color(0xFF2E7D32), Icons.map);
}
