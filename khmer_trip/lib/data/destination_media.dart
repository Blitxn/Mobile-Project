import 'package:flutter/material.dart';

import '../models/destination.dart';

class DestinationMedia {
  static const String angkorWat = 'Assets/Angkor_Wat.png';
  static const String bayon = 'Assets/Bayon_Temple.png';
  static const String taProhm = 'Assets/Ta_Promh_Temple.png';
  static const String banteaySrei = 'Assets/Banteay_Srei.png';
  static const String bokor = 'Assets/Cambodia_Mountain_Fog_View.png';
  static const String kohRong = 'Assets/Koh_Rong_Beach.png';
  static const String kampot = 'Assets/Cambodia_Highland_View.png';
  static const String phnomPenh = 'Assets/Cambodia_Countryside_Hiking.png';
  static const String kirirom = 'Assets/Cambodia_Countryside_Hiking.png';
  static const String phnomKulen = 'Assets/Phnom_Kulen_Waterfall.png';
  static const String phnomAural = 'Assets/Phnom_Aural_Mountain.png';
  static const String phnomSamkos =
      'Assets/Cambodia_Mountain_Fog_View.png';
  static const String senMonorom = 'Assets/Cambodia_Highland_View.png';
  static const String otres = 'Assets/Cambodia_Tropical_Beach.png';
  static const String ochheuteal = 'Assets/Cambodian_Tropical_Beach.png';
  static const String sokha = 'Assets/Sokha_Beach.png';
  static const String independence =
      'Assets/Sihanoukville_Beach.png';
  static const String kep = 'Assets/Kep_Beach.png';
  static const String kohKong = 'Assets/Koh_Kong_White_Beach.png';
  static const String kohRongSamloem =
      'Assets/Koh_Rong_Sanloem_Beach.png';
  static const String kohTaKiev = 'Assets/Cambodia_Island_Beach.png';
  static const String kohThmei = 'Assets/Koh_Thmei_Island.png';
  static const String kohTonsay = 'Assets/Cambodia_Paradise_Beach.png';
  static const String kohSdach = 'Assets/Koh_Sdach_Beach.png';
  static const String preahVihear =
      'Assets/Preah_Vihear_Temple_View.png';
  static const String samborPreiKuk = 'Assets/Sambor_Preikuk.png';
  static const String virachey = 'Assets/Cambodia_Forest_Resort.png';
  static const String phnomPrich = 'Assets/Cambodia_Forest_Resort.png';
  static const String keoSeima = 'Assets/Cambodia_Forest_Resort.png';
  static const String preyLang = 'Assets/Prey_Lang_Forest.png';
  static const String botumSakor = 'Assets/Cambodia_Coastal_Beach.png';
  static const String tatai = 'Assets/Cambodia_Waterfall.png';

  static const List<String> gallery = <String>[
    angkorWat,
    bayon,
    taProhm,
    banteaySrei,
    bokor,
    kohRong,
    kampot,
    phnomPenh,
    kirirom,
    phnomKulen,
    phnomAural,
    phnomSamkos,
    senMonorom,
    otres,
    ochheuteal,
    sokha,
    independence,
    kep,
    kohKong,
    kohRongSamloem,
    kohTaKiev,
    kohThmei,
    kohTonsay,
    kohSdach,
    preahVihear,
    samborPreiKuk,
    virachey,
    phnomPrich,
    keoSeima,
    preyLang,
    botumSakor,
    tatai,
  ];

  static String imageFor(Destination destination) {
    if (destination.images.isNotEmpty) {
      return destination.images.first;
    }

    final String name = destination.name.toLowerCase();

    if (name.contains('bokor')) return bokor;
    if (name.contains('kirirom')) return kirirom;
    if (name.contains('phnom kulen')) return phnomKulen;
    if (name.contains('phnom aural')) return phnomAural;
    if (name.contains('phnom samkos')) return phnomSamkos;
    if (name.contains('sen monorom')) return senMonorom;
    if (name.contains('otres')) return otres;
    if (name.contains('ochheuteal')) return ochheuteal;
    if (name.contains('sokha')) return sokha;
    if (name.contains('independence')) return independence;
    if (name.contains('kep beach')) return kep;
    if (name.contains('koh kong')) return kohKong;
    if (name.contains('koh rong samloem')) return kohRongSamloem;
    if (name.contains('koh rong')) return kohRong;
    if (name.contains('koh ta kiev')) return kohTaKiev;
    if (name.contains('koh thmei')) return kohThmei;
    if (name.contains('koh tonsay')) return kohTonsay;
    if (name.contains('koh sdach')) return kohSdach;
    if (name.contains('angkor')) return angkorWat;
    if (name.contains('bayon')) return bayon;
    if (name.contains('ta prohm')) return taProhm;
    if (name.contains('banteay srei')) return banteaySrei;
    if (name.contains('preah vihear')) return preahVihear;
    if (name.contains('sambor prei kuk')) return samborPreiKuk;
    if (name.contains('virachey')) return virachey;
    if (name.contains('phnom prich')) return phnomPrich;
    if (name.contains('keo seima')) return keoSeima;
    if (name.contains('prey lang')) return preyLang;
    if (name.contains('botum sakor')) return botumSakor;
    if (name.contains('tatai')) return tatai;
    if (destination.categories.contains('Islands') ||
        destination.categories.contains('Beaches')) {
      return kohRong;
    }
    if (destination.categories.contains('Temples')) return angkorWat;
    if (destination.categories.contains('Mountains')) return bokor;
    if (destination.categories.contains('Forests')) return preyLang;
    return angkorWat;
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
