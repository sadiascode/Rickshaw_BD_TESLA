enum MusicCollection {
  jamesRock,
  lalonKonnaSumi,
  lokogiti,
  baul,
}

class MusicTrack {
  final String id;
  final String titleEn;
  final String titleBn;
  final String artistEn;
  final String artistBn;
  final String genreEn;
  final String genreBn;
  final MusicCollection collection;
  final String assetPath;
  final int durationSeconds;
  final bool isTributeInstrumental;

  const MusicTrack({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.artistEn,
    required this.artistBn,
    required this.genreEn,
    required this.genreBn,
    required this.collection,
    required this.assetPath,
    required this.durationSeconds,
    this.isTributeInstrumental = false,
  });

  static const List<MusicTrack> playlist = [
    // 1. James (জেমস) — Bangladeshi Rock


    MusicTrack(
      id: 'james_pakhi_ore_ja',
      titleEn: 'Pakhi Ore Ja',
      titleBn: 'পাখি ওরে যা',
      artistEn: 'James (Nagar Baul)',
      artistBn: 'জেমস (নগর বাউল)',
      genreEn: 'Bangla Rock',
      genreBn: 'বাংলা রক',
      collection: MusicCollection.jamesRock,
      assetPath: 'audio/nagar-baul-james_james_pakhi-ore-ja.mp3',
      durationSeconds: 60,
    ),

    // 2. Balam & Julee

    MusicTrack(
      id: 'balam_aajhor_bristi',
      titleEn: 'Aajhor Bristi',
      titleBn: 'আঝোর বৃষ্টি',
      artistEn: 'Balam Ft. Julee',
      artistBn: 'বালাম ও জুলি',
      genreEn: 'Bangla Pop',
      genreBn: 'বাংলা পপ',
      collection: MusicCollection.lokogiti,
      assetPath:
      'audio/01 - Balam Ft. Julee - Aajhor Bristi (music.com.bd).mp3',
      durationSeconds: 60,
    ),

    // 3. James (জেমস) — Nagar Baul

    MusicTrack(
      id: 'james_tumi_hasle',
      titleEn: 'Tumi Hasle',
      titleBn: 'তুমি হাসলে',
      artistEn: 'James (Nagar Baul)',
      artistBn: 'জেমস (নগর বাউল)',
      genreEn: 'Bangla Rock',
      genreBn: 'বাংলা রক',
      collection: MusicCollection.jamesRock,
      assetPath: 'audio/nagar-baul-james_tumi-hasle.mp3',
      durationSeconds: 60,
    ),


  ];
}
