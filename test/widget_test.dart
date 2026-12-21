import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rickshaw_game/core/constants/dhaka_locations.dart';
import 'package:rickshaw_game/game/conversation/conversation_controller.dart';
import 'package:rickshaw_game/game/conversation/dialogue_manager.dart';
import 'package:rickshaw_game/game/rickshaw_engine.dart';
import 'package:rickshaw_game/game/road/road_network.dart';
import 'package:rickshaw_game/game/road/road_segment.dart';
import 'package:rickshaw_game/main.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/models/music_track.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';
import 'package:rickshaw_game/models/rickshaw_config.dart';
import 'package:rickshaw_game/services/voice_nav_service.dart';

void main() {
  testWidgets('App launches and transitions to HomeScreen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RickshawApp()));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Play Game'), findsOneWidget);
    expect(find.text('Career Mode'), findsOneWidget);
    expect(find.text('Free Ride'), findsOneWidget);
  });

  test('RoadNetwork builds curved segments, intersections, and Dhaka routes', () {
    final network = RoadNetwork();
    network.initForLocation('new_market');
    expect(network.segments.length, greaterThan(50));
    expect(network.segments.any((s) => s.curvature.abs() > 0.1), isTrue);
    expect(
      network.segments.any((s) => s.intersection != IntersectionType.none),
      isTrue,
    );

    final waypoints = network.getWaypointsBn(
      DhakaLocations.byId('new_market'),
      DhakaLocations.byId('dhanmondi'),
    );
    expect(waypoints, contains('সাইন্স ল্যাব মোড়'));
  });

  test('RickshawEngine driving physics & passenger mission flow', () {
    final engine = RickshawEngine();
    engine.initSession(
      gameMode: GameMode.career,
      location: DhakaLocations.byId('new_market'),
      config: const RickshawConfig(),
      sensitivity: 1.0,
    );

    expect(engine.activeMission, isNotNull);
    expect(engine.activeMission!.status, MissionStatus.waitingAtRoadside);

    engine.isAccelerating = true;
    for (var i = 0; i < 60; i++) {
      engine.update(0.016, isRainy: false);
    }
    expect(engine.speedKmh, greaterThan(5.0));
    expect(engine.roadZ, greaterThan(1.0));

    engine.acceptMission(agreedFare: 90);
    expect(engine.activeMission!.status, MissionStatus.ridingToDestination);
    expect(engine.activeMission!.estimatedFare, 90);

    final completed = engine.completeDropOff();
    expect(completed, isNotNull);
    expect(completed!.estimatedFare, 90);
  });

  test('Accepted ride lays Dhaka waypoints on the road before drop-off', () {
    final engine = RickshawEngine();
    engine.initSession(
      gameMode: GameMode.career,
      location: DhakaLocations.byId('new_market'),
      config: const RickshawConfig(),
      sensitivity: 1.0,
    );
    for (var n = 0; n < 12; n++) {
      engine.acceptMission(agreedFare: 90);
      final mission = engine.activeMission!;

      final areas = <String>{};
      for (var z = engine.roadZ;
          z <= mission.destinationRoadZ;
          z += RoadNetwork.segmentLength) {
        final area = engine.roadNetwork.segmentAt(z).subAreaBn;
        if (area != null) areas.add(area);
      }

      final waypoints = engine.roadNetwork.getWaypointsBn(
        mission.pickup,
        mission.destination,
      );
      expect(areas, containsAll(waypoints));
      expect(
        engine.roadNetwork.segmentAt(mission.destinationRoadZ).locationId,
        mission.destination.id,
      );
      engine.rejectMission();
    }
  });

  test('Two-way Bangla conversation & fare negotiation flow', () async {
    final voice = VoiceNavService();
    final conv = ConversationController(voiceService: voice, ttsEnabled: false);

    final mission = PassengerMission(
      id: 'test_m',
      passengerName: 'করিম সাহেব',
      pickup: DhakaLocations.byId('new_market'),
      destination: DhakaLocations.byId('dhanmondi'),
      totalDistanceKm: 2.0,
      remainingDistanceKm: 2.0,
      estimatedFare: 80,
      bonusPotential: 15,
      spawnRoadZ: 40,
      spawnLaneX: 0.78,
      destinationRoadZ: 400,
      greetingBn: 'ভাই, ধানমন্ডি ২৭ যাবেন?',
    );

    conv.startNegotiation(mission);
    expect(conv.stage, NegotiationStage.initialInquiry);
    expect(conv.driverOptions.length, 4);

    int? agreed;
    await conv.handleDriverOption(
      DialogueManager.initialDriverOptions().first, // "জি, যাব।"
      mission,
      onAgreed: (f) => agreed = f,
      onRejected: () {},
    );
    expect(conv.stage, NegotiationStage.fareOffer);

    await conv.handleDriverOption(
      conv.driverOptions.firstWhere((o) => o.id == 'ask_fair'),
      mission,
      onAgreed: (f) => agreed = f,
      onRejected: () {},
    );
    expect(conv.stage, NegotiationStage.accepted);
    expect(agreed, 80);
  });

  test('Bangladeshi music collection covers all 4 artist/genre groups', () {
    expect(
      MusicTrack.playlist.any((t) => t.collection == MusicCollection.jamesRock),
      isTrue,
    );
    expect(
      MusicTrack.playlist
          .any((t) => t.collection == MusicCollection.lalonKonnaSumi),
      isTrue,
    );
    expect(
      MusicTrack.playlist.any((t) => t.collection == MusicCollection.lokogiti),
      isTrue,
    );
    expect(
      MusicTrack.playlist.any((t) => t.collection == MusicCollection.baul),
      isTrue,
    );
    for (final track in MusicTrack.playlist) {
      expect(track.titleBn.isNotEmpty, isTrue);
      expect(track.artistBn.isNotEmpty, isTrue);
      expect(track.assetPath.startsWith('audio/'), isTrue);
    }
  });
}
