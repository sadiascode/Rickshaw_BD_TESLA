import 'package:flutter/material.dart';

class DhakaLocation {
  final String id;
  final String nameEn;
  final String nameBn;
  final String descriptionEn;
  final String descriptionBn;
  final double mapX; // Normalized 0..1 on Dhaka map
  final double mapY; // Normalized 0..1 on Dhaka map
  final int baseFare;
  final int unlockLevel;
  final Color themeColor;
  final List<String> roadsideSignsBn;
  final bool isVillage;

  const DhakaLocation({
    required this.id,
    required this.nameEn,
    required this.nameBn,
    required this.descriptionEn,
    required this.descriptionBn,
    required this.mapX,
    required this.mapY,
    required this.baseFare,
    required this.unlockLevel,
    required this.themeColor,
    required this.roadsideSignsBn,
    this.isVillage = false,
  });

  String name(bool isBn) => isBn ? nameBn : nameEn;
}

class DhakaLocations {
  static const List<DhakaLocation> all = [
    DhakaLocation(
      id: 'new_market',
      nameEn: 'New Market',
      nameBn: 'নিউ মার্কেট',
      descriptionEn: 'Bustling shopping hub with bookstalls, cloth markets & heavy rickshaw lanes.',
      descriptionBn: 'বইয়ের দোকান, কাপড়ের বাজার আর রিকশার ব্যস্ত সড়ক।',
      mapX: 0.34,
      mapY: 0.62,
      baseFare: 60,
      unlockLevel: 1,
      themeColor: Color(0xFFE65100),
      roadsideSignsBn: ['নিউ মার্কেট গেট ২', 'বই বিচিত্রা', 'মায়ের দোয়া চা স্টল', 'ঢাকা কলেজ মোড়'],
    ),
    DhakaLocation(
      id: 'dhanmondi',
      nameEn: 'Dhanmondi 27',
      nameBn: 'ধানমন্ডি ২৭',
      descriptionEn: 'Tree-lined avenues, lakefront cafés, coaching centers & evening traffic.',
      descriptionBn: 'গাছঘেরা রাস্তা, লেকপাড়ের ক্যাফে আর সন্ধ্যার জ্যাম।',
      mapX: 0.25,
      mapY: 0.48,
      baseFare: 75,
      unlockLevel: 1,
      themeColor: Color(0xFF2E7D32),
      roadsideSignsBn: ['ধানমন্ডি ২৭', 'রবীন্দ্র সরোবর', 'তাজমহল কাবাব', 'সবুজ বাংলা ফার্মেসি'],
    ),
    DhakaLocation(
      id: 'old_dhaka',
      nameEn: 'Old Dhaka (Chawkbazar)',
      nameBn: 'পুরান ঢাকা (চকবাজার)',
      descriptionEn: 'Historic narrow lanes, biryani houses, heritage arches & dense rickshaw bells.',
      descriptionBn: 'ঐতিহ্যবাহী সরু গলি, বিরিয়ানির দোকান আর রিকশার টুংটাং।',
      mapX: 0.48,
      mapY: 0.84,
      baseFare: 70,
      unlockLevel: 1,
      themeColor: Color(0xFFC62828),
      roadsideSignsBn: ['চকবাজার শাহী মসজিদ', 'হাজী বিরিয়ানি', 'বংশাল রিকশা স্ট্যান্ড', 'লালবাগ কেল্লা'],
    ),
    DhakaLocation(
      id: 'farmgate',
      nameEn: 'Farmgate',
      nameBn: 'ফার্মগেট',
      descriptionEn: 'Major Dhaka transit junction with foot-overbridges, buses & street food.',
      descriptionBn: 'ব্যস্ততম মোড়, ফুটওভার ব্রিজ, বাস আর চটপটি-ফুচকা।',
      mapX: 0.42,
      mapY: 0.42,
      baseFare: 80,
      unlockLevel: 1,
      themeColor: Color(0xFF1565C0),
      roadsideSignsBn: ['ফার্মগেট মোড়', 'আনন্দ সিনেমা হল', 'মামা হালিম', 'খামারবাড়ি'],
    ),
    DhakaLocation(
      id: 'motijheel',
      nameEn: 'Motijheel',
      nameBn: 'মতিঝিল',
      descriptionEn: 'Commercial heart of Dhaka with Shapla Chattar, banks & office commuters.',
      descriptionBn: 'শাপলা চত্বর, ব্যাংক পাড়া আর অফিসগামী যাত্রী।',
      mapX: 0.70,
      mapY: 0.72,
      baseFare: 95,
      unlockLevel: 2,
      themeColor: Color(0xFF00695C),
      roadsideSignsBn: ['শাপলা চত্বর', 'দৈনিক বাংলা মোড়', 'সোনালী ব্যাংক ভবন', 'মতিঝিল বাণিজ্যিক এলাকা'],
    ),
    DhakaLocation(
      id: 'mirpur',
      nameEn: 'Mirpur 10',
      nameBn: 'মিরপুর ১০',
      descriptionEn: 'Vibrant roundabout, metro rail pillars, stadium crowd & local bazaars.',
      descriptionBn: 'মিরপুর গোলচত্বর, মেট্রোরেল, স্টেডিয়াম আর বাজার।',
      mapX: 0.22,
      mapY: 0.18,
      baseFare: 100,
      unlockLevel: 2,
      themeColor: Color(0xFF6A1B9A),
      roadsideSignsBn: ['মিরপুর ১০ গোলচত্বর', 'শের-ই-বাংলা স্টেডিয়াম', 'বিসমিল্লাহ মুদি দোকান', 'মেট্রো স্টেশন'],
    ),
    DhakaLocation(
      id: 'residential',
      nameEn: 'Uttara Sector 7',
      nameBn: 'উত্তরা আবাসিক এলাকা',
      descriptionEn: 'Wide residential lanes, lakeside parks, schools & calm neighborhood rides.',
      descriptionBn: 'শান্ত আবাসিক রাস্তা, লেক পার্ক আর স্কুল গেট।',
      mapX: 0.62,
      mapY: 0.16,
      baseFare: 90,
      unlockLevel: 3,
      themeColor: Color(0xFF0277BD),
      roadsideSignsBn: ['উত্তরা সেক্টর ৭', 'জমজম টাওয়ার', 'রাজলক্ষ্মী', 'সবুজ ছায়া পার্ক'],
    ),
    DhakaLocation(
      id: 'village',
      nameEn: 'Keraniganj Village Road',
      nameBn: 'কেরানীগঞ্জ গ্রামের রাস্তা',
      descriptionEn: 'Green paddy fields, bamboo bridges, banyan tree tea stalls & river breeze.',
      descriptionBn: 'সবুজ ধানক্ষেত, বটতলার চায়ের দোকান আর নদীর বাতাস।',
      mapX: 0.78,
      mapY: 0.45,
      baseFare: 85,
      unlockLevel: 3,
      themeColor: Color(0xFF558B2F),
      roadsideSignsBn: ['বটতলা বাজার', 'রহিমের চায়ের দোকান', 'নদীর ঘাট', 'সবুজ গ্রাম স্ট্যান্ড'],
      isVillage: true,
    ),
  ];

  static DhakaLocation byId(String id) =>
      all.firstWhere((loc) => loc.id == id, orElse: () => all.first);
}
