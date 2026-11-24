import 'package:flutter/material.dart';

import '../models/destination.dart';

class DestinationMedia {
  static const String angkorWat =
      'https://upload.wikimedia.org/wikipedia/commons/4/41/Angkor_Wat.jpg';
  static const String bayon =
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fa/Bayon%2C_Angkor_Thom%2C_Camboya%2C_2013-08-17%2C_DD_37.JPG/3840px-Bayon%2C_Angkor_Thom%2C_Camboya%2C_2013-08-17%2C_DD_37.JPG';
  static const String taProhm =
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8c/Ta_Prohm_%28III%29.jpg/3840px-Ta_Prohm_%28III%29.jpg';
  static const String banteaySrei =
      'https://upload.wikimedia.org/wikipedia/commons/3/3c/Banteay_Srei_full2.jpg';
  static const String bokor =
      'https://upload.wikimedia.org/wikipedia/commons/d/df/Scenic_View_from_Bokor_Hill_Station_-_Near_Kampot_-_Cambodia_-_04_%2848528869996%29.jpg';
  static const String kohRong =
      'https://upload.wikimedia.org/wikipedia/commons/2/23/Sok_San_Bungalows_koh_Rong_island_Cambodia.jpg';
  static const String kampot =
      'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/64/2016_Kampot%2C_Budynek_ze_sklepami.jpg/3840px-2016_Kampot%2C_Budynek_ze_sklepami.jpg';
  static const String phnomPenh =
      'https://upload.wikimedia.org/wikipedia/commons/8/84/Phnom_Penh_skyline_from_TK_district_Dec_2024.jpg';

  static const List<String> gallery = <String>[
    angkorWat,
    bayon,
    taProhm,
    banteaySrei,
    bokor,
    kohRong,
    kampot,
    phnomPenh,
  ];

  static String imageFor(Destination destination) {
    if (destination.images.isNotEmpty) {
      return destination.images.first;
    }

    final String name = destination.name.toLowerCase();
    final String location = destination.location.toLowerCase();

    if (name.contains('angkor')) return angkorWat;
    if (name.contains('bayon')) return bayon;
    if (name.contains('ta prohm')) return taProhm;
    if (name.contains('banteay srei')) return banteaySrei;
    if (name.contains('bokor')) return bokor;
    if (name.contains('koh rong')) return kohRong;
    if (name.contains('phnom penh') || location.contains('phnom penh')) {
      return phnomPenh;
    }
    if (location.contains('kampot')) return kampot;
    if (destination.categories.contains('Islands') ||
        destination.categories.contains('Beaches')) {
      return kohRong;
    }
    if (destination.categories.contains('Temples')) return angkorWat;
    if (destination.categories.contains('Mountains')) return bokor;
    if (destination.categories.contains('Forests')) return taProhm;
    return phnomPenh;
  }

  static double ratingFor(Destination destination) {
    final int hash = destination.id.codeUnits.fold<int>(
      0,
      (int value, int codeUnit) => value + codeUnit,
    );
    return 4.3 + (hash % 7) * 0.1;
  }

  static IconData iconFor(String category) {
    switch (category) {
      case 'Temples':
        return Icons.account_balance_outlined;
      case 'Mountains':
        return Icons.terrain_outlined;
      case 'Beaches':
        return Icons.beach_access_outlined;
      case 'Islands':
        return Icons.sailing_outlined;
      case 'Forests':
        return Icons.forest_outlined;
      default:
        return Icons.place_outlined;
    }
  }
}
