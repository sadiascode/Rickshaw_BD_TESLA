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
      id: 'folk_bhatiali',
      titleEn: 'Bangla Folk Breeze',
      titleBn: 'বাংলার লোকসুর (ভাটিয়ালি)',
      artist: 'Shonar Bangla Ensemble',
      category: 'Bangla Folk',
      assetPath: 'audio/music_folk.wav',
      durationSeconds: 32,
    ),
    MusicTrack(
      id: 'baul_ektara',
      titleEn: 'Baul Ektara Spirit',
      titleBn: 'বাউল একতারার সুর',
      artist: 'Lalon Inspired Studio',
      category: 'Baul Original',
      assetPath: 'audio/music_baul.wav',
      durationSeconds: 32,
    ),
    MusicTrack(
      id: 'flute_padma',
      titleEn: 'Padma River Flute',
      titleBn: 'পদ্মা নদীর বাঁশি',
      artist: 'Deshi Instrumental',
      category: 'Instrumental',
      assetPath: 'audio/music_flute.wav',
      durationSeconds: 32,
    ),
    MusicTrack(
      id: 'dhaka_groove',
      titleEn: 'Dhaka Rickshaw Groove',
      titleBn: 'ঢাকা রিকশা গ্রুভ',
      artist: 'Rickshaw Rider OST',
      category: 'Game Soundtrack',
      assetPath: 'audio/music_ost.wav',
      durationSeconds: 32,
    ),
  ];
}
