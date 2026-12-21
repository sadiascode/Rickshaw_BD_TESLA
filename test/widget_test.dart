import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rickshaw_game/core/constants/dhaka_locations.dart';
import 'package:rickshaw_game/game/rickshaw_engine.dart';
import 'package:rickshaw_game/main.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';
import 'package:rickshaw_game/models/rickshaw_config.dart';

void main() {
  testWidgets('App launches and transitions to HomeScreen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RickshawApp()));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Play Game'), findsOneWidget);
    expect(find.text('Career Mode'), findsOneWidget);
    expect(find.text('Free Ride'), findsOneWidget);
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

    // Accelerate forward
    engine.isAccelerating = true;
    for (var i = 0; i < 60; i++) {
      engine.update(0.016, isRainy: false);
    }
    expect(engine.speedKmh, greaterThan(5.0));
    expect(engine.roadZ, greaterThan(1.0));

    // Accept passenger mission
    engine.acceptMission();
    expect(engine.activeMission!.status, MissionStatus.ridingToDestination);

    // Complete drop-off
    final completed = engine.completeDropOff();
    expect(completed, isNotNull);
    expect(completed!.estimatedFare, greaterThan(0));
  });
}
