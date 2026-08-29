import 'package:flutter/material.dart';

class IconHelper {
  static const Map<String, IconData> iconMap = {
    // Expense & General
    'fastfood': Icons.fastfood_rounded,
    'restaurant': Icons.restaurant_rounded,
    'local_cafe': Icons.local_cafe_rounded,
    'directions_car': Icons.directions_car_rounded,
    'directions_bus': Icons.directions_bus_rounded,
    'two_wheeler': Icons.two_wheeler_rounded,
    'local_gas_station': Icons.local_gas_station_rounded,
    'flight': Icons.flight_rounded,
    'shopping_bag': Icons.shopping_bag_rounded,
    'shopping_cart': Icons.shopping_cart_rounded,
    'receipt_long': Icons.receipt_long_rounded,
    'home': Icons.home_rounded,
    'electric_bolt': Icons.electric_bolt_rounded,
    'wifi': Icons.wifi_rounded,
    'sports_esports': Icons.sports_esports_rounded,
    'movie': Icons.movie_rounded,
    'fitness_center': Icons.fitness_center_rounded,
    'medical_services': Icons.medical_services_rounded,
    'local_hospital': Icons.local_hospital_rounded,
    'school': Icons.school_rounded,
    'menu_book': Icons.menu_book_rounded,
    'card_giftcard': Icons.card_giftcard_rounded,
    'pets': Icons.pets_rounded,
    'child_care': Icons.child_care_rounded,
    'checkroom': Icons.checkroom_rounded,
    'build': Icons.build_rounded,
    'phone_android': Icons.phone_android_rounded,
    
    // Income
    'account_balance_wallet': Icons.account_balance_wallet_rounded,
    'account_balance': Icons.account_balance_rounded,
    'work': Icons.work_rounded,
    'trending_up': Icons.trending_up_rounded,
    'redeem': Icons.redeem_rounded,
    'store': Icons.store_rounded,
    'payments': Icons.payments_rounded,
    'monetization_on': Icons.monetization_on_rounded,
    'savings': Icons.savings_rounded,
    'paid': Icons.paid_rounded,
    'currency_exchange': Icons.currency_exchange_rounded,
    'handshake': Icons.handshake_rounded,
    'more_horiz': Icons.more_horiz_rounded,
  };

  static IconData getIcon(String? iconName) {
    if (iconName == null || !iconMap.containsKey(iconName)) {
      return Icons.category_rounded;
    }
    return iconMap[iconName]!;
  }

  static List<String> getAllIconNames() {
    return iconMap.keys.toList();
  }
}
