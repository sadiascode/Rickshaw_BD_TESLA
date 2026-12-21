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
      id: 'Jems',
      titleEn: 'Kushtia River Folk (Instrumental)',
      titleBn: 'কুষ্টিয়ার নদীর সুর (ইন্সট্রুমেন্টাল)',
      artistEn: 'Lalon Konna Sumi (লালন কন্যা সুমি)',
      artistBn: 'লালন কন্যা সুমি',
      genreEn: 'Bangla Folk & Baul',
      genreBn: 'ফোক ও বাউল',
      collection: MusicCollection.lalonKonnaSumi,
      assetPath: 'audio/nagar-baul-james_james_pakhi-ore-ja.mp3',
      durationSeconds: 32,
      isTributeInstrumental: true,
    ),

    // 3. Traditional Bangladeshi Lokogiti
    MusicTrack(
      id: 'Jems',
      titleEn: 'Bangla Lokogiti (Bhatiali)',
      titleBn: 'ঐতিহ্যবাহী লোকগীতি (ভাটিয়ালি)',
      artistEn: 'Traditional Folk Ensemble',
      artistBn: 'ঐতিহ্যবাহী লোকগীতি শিল্পী',
      genreEn: 'Lokogiti',
      genreBn: 'লোকগীতি',
      collection: MusicCollection.lokogiti,
      assetPath: 'audio/nagar-baul-james_tumi-hasle.mp3',
      durationSeconds: 32,
    ),

  ];
}
