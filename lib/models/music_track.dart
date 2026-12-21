class MusicTrack {
  final String id;
  final String titleEn;
  final String titleBn;
  final String artist;
  final String category;
  final String assetPath;
  final int durationSeconds;

  const MusicTrack({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.artist,
    required this.category,
    required this.assetPath,
    required this.durationSeconds,
  });

  static const List<MusicTrack> playlist = [
    MusicTrack(
      id: 'folk_lokogiti',
      titleEn: 'Bangla Lokogiti (Bhatiali)',
      titleBn: 'বাংলা লোকগীতি (ভাটিয়ালি)',
      artist: 'Ektara & Dotara Ensemble',
      category: 'Lokogiti',
      assetPath: 'audio/music_folk.wav',
      durationSeconds: 32,
    ),
    MusicTrack(
      id: 'baul_ektara',
      titleEn: 'Baul Ektara Spirit',
      titleBn: 'বাউল একতারার সুর',
      artist: 'Baul Folk Studio',
      category: 'Baul Song',
      assetPath: 'audio/music_baul.wav',
      durationSeconds: 32,
    ),
    MusicTrack(
      id: 'flute_padma',
      titleEn: 'Padma Bamboo Flute',
      titleBn: 'পদ্মা নদীর বাঁশি',
      artist: 'Deshi Banshi',
      category: 'Flute Folk',
      assetPath: 'audio/music_flute.wav',
      durationSeconds: 32,
    ),
    MusicTrack(
      id: 'dotara_groove',
      titleEn: 'Gram Bangla Dotara',
      titleBn: 'গ্রাম বাংলার দোতারা',
      artist: 'Traditional Dotara',
      category: 'Dotara Folk',
      assetPath: 'audio/music_ost.wav',
      durationSeconds: 32,
    ),
  ];
}
