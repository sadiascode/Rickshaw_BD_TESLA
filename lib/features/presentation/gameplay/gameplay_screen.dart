import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/constants/dhaka_locations.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/features/presentation/gameplay/widgets/navigation_card.dart';
import 'package:rickshaw_game/features/presentation/gameplay/widgets/passenger_request_dialog.dart';
import 'package:rickshaw_game/features/presentation/gameplay/widgets/ride_complete_dialog.dart';
import 'package:rickshaw_game/features/presentation/music/music_player_screen.dart';
import 'package:rickshaw_game/game/painters/minimap_painter.dart';
import 'package:rickshaw_game/game/painters/road_world_painter.dart';
import 'package:rickshaw_game/game/rickshaw_engine.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';
import 'package:rickshaw_game/models/weather_time.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class GameplayScreen extends ConsumerStatefulWidget {
  const GameplayScreen({super.key});

  @override
  ConsumerState<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends ConsumerState<GameplayScreen>
    with SingleTickerProviderStateMixin {
  late final RickshawEngine _engine;
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final FocusNode _focusNode = FocusNode();

  String? _voiceBannerText;
  bool _pausedForDialog = false;
  PassengerMission? _completedRideSummary;
  int _completedBonus = 0;

  @override
  void initState() {
    super.initState();
    _engine = RickshawEngine();

    final mode = ref.read(selectedModeProvider);
    final locId = ref.read(selectedLocationProvider);
    final config = ref.read(rickshawConfigProvider);
    final settings = ref.read(settingsProvider);

    _engine.initSession(
      gameMode: mode,
      location: DhakaLocations.byId(locId),
      config: config,
      sensitivity: settings.steeringSensitivity,
    );

    _engine.onVoiceMessage = (msg) {
      if (!mounted) return;
      setState(() => _voiceBannerText = msg);
      final ttsEnabled = ref.read(settingsProvider).voiceNavigationEnabled;
      ref.read(voiceNavServiceProvider).speakBangla(msg, enabled: ttsEnabled);
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted && _voiceBannerText == msg) {
          setState(() => _voiceBannerText = null);
        }
      });
    };

    _engine.onCollision = () {
      ref.read(audioServiceProvider).playBusHorn();
    };

    _engine.onPassengerRequest = () {
      if (!mounted) return;
      setState(() => _pausedForDialog = true);
    };

    _engine.onArrivedAtDestination = () {
      if (!mounted) return;
      ref.read(audioServiceProvider).playBell();
    };

    if (settings.weather == WeatherMode.rainy) {
      ref.read(audioServiceProvider).setRainAmbience(true);
    }

    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 0.016
        : (elapsed - _lastTick).inMicroseconds / 1000000.0;
    _lastTick = elapsed;

    if (_pausedForDialog || _completedRideSummary != null) return;

    final isRainy = ref.read(settingsProvider).weather == WeatherMode.rainy;
    _engine.update(dt, isRainy: isRainy);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focusNode.dispose();
    ref.read(audioServiceProvider).setRainAmbience(false);
    if (_engine.sessionDistanceKm > 0.05) {
      ref
          .read(profileProvider.notifier)
          .addDistanceOnly(_engine.sessionDistanceKm);
    }
    _engine.dispose();
    super.dispose();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    final isDown = event is KeyDownEvent || event is KeyRepeatEvent;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      _engine.isAccelerating = isDown;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.keyS) {
      _engine.isBraking = isDown;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      _engine.isSteeringLeft = isDown;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      _engine.isSteeringRight = isDown;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space && event is KeyDownEvent) {
      _engine.triggerHorn();
      ref.read(audioServiceProvider).playBell();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(profileProvider);
    final musicUi = ref.watch(musicUiProvider);
    final isBn = settings.language == AppLanguage.bn;

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKey,
      child: Scaffold(
        body: AnimatedBuilder(
          animation: _engine,
          builder: (context, _) {
            final mission = _engine.activeMission;
            return Stack(
              children: [
                // 2.5D / Top-Down Road World Canvas
                Positioned.fill(
                  child: CustomPaint(
                    painter: RoadWorldPainter(
                      engine: _engine,
                      timeOfDay: settings.timeOfDay,
                      weather: settings.weather,
                      graphicsQuality: settings.graphicsQuality,
                    ),
                  ),
                ),

                // Top HUD Row
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Back + Area badge
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black54,
                              ),
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                            const SizedBox(width: 8),

                            // Navigation Card or Free Ride Area badge
                            if (mission != null &&
                                (mission.status ==
                                        MissionStatus.ridingToDestination ||
                                    mission.status ==
                                        MissionStatus.arrivedAtDestination))
                              Expanded(
                                child: NavigationCard(
                                  mission: mission,
                                  isBn: isBn,
                                ),
                              )
                            else
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '📍 ${_engine.currentLocation.name(isBn)} • ${_engine.mode == GameMode.freeRide ? s.freeRide : (isBn ? "যাত্রী খুঁজুন..." : "Look for Passengers")}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),

                            const SizedBox(width: 8),

                            // Wallet Balance
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.bdGreenDark.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.rickshawGold),
                              ),
                              child: Text(
                                '৳${profile.walletTaka}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.rickshawGold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Second HUD row: Mini-map + Camera + Music + Speedometer
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Mini-map
                            SizedBox(
                              width: 86,
                              height: 76,
                              child: CustomPaint(
                                painter: MiniMapPainter(
                                  currentLocation: _engine.currentLocation,
                                  mission: mission,
                                ),
                              ),
                            ),

                            // Challenge timer if active
                            if (_engine.challengeTimeRemaining != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.bdRed.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '⏱️ ${_engine.challengeTimeRemaining!.ceil()}s',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),

                            // Right side: Camera & Music & Speedometer
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton.filled(
                                      style: IconButton.styleFrom(
                                        backgroundColor: Colors.black54,
                                      ),
                                      tooltip: 'Switch Camera',
                                      onPressed: _engine.toggleCamera,
                                      icon: Icon(
                                        _engine.cameraMode ==
                                                CameraViewMode.chase25D
                                            ? Icons.videocam_rounded
                                            : Icons.map_outlined,
                                        color: AppTheme.rickshawGold,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    GestureDetector(
                                      onLongPress: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const MusicPlayerScreen(),
                                        ),
                                      ),
                                      child: IconButton.filled(
                                        style: IconButton.styleFrom(
                                          backgroundColor: musicUi.isPlaying
                                              ? AppTheme.bdGreen
                                              : Colors.black54,
                                        ),
                                        onPressed: () => ref
                                            .read(musicUiProvider.notifier)
                                            .toggle(),
                                        icon: Icon(
                                          musicUi.isPlaying
                                              ? Icons.music_note_rounded
                                              : Icons.music_off_rounded,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                // Speedometer
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.72),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppTheme.rickshawGold
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${_engine.speedKmh.round()}',
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: AppTheme.rickshawGold,
                                          height: 1.0,
                                        ),
                                      ),
                                      const Text(
                                        'KM/H',
                                        style: TextStyle(
                                          fontSize: 9,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        // Bangla Voice Navigation Text Banner
                        if (_voiceBannerText != null)
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.bdGreen.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppTheme.rickshawGold),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.record_voice_over_rounded,
                                    size: 16,
                                    color: AppTheme.rickshawGold,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      _voiceBannerText!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // DROP PASSENGER Button when arrived
                if (mission != null &&
                    mission.status == MissionStatus.arrivedAtDestination)
                  Positioned(
                    bottom: 132,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.bdRed,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(
                              color: AppTheme.rickshawGold,
                              width: 2,
                            ),
                          ),
                        ),
                        onPressed: () {
                          final zeroCrash = _engine.crashesThisRide == 0;
                          final bonus = mission.bonusPotential +
                              (zeroCrash ? 10 : 0);
                          final completed = _engine.completeDropOff();
                          if (completed != null) {
                            ref.read(profileProvider.notifier).completeRide(
                                  pickupName: completed.pickup.name(isBn),
                                  destinationName:
                                      completed.destination.name(isBn),
                                  distanceKm: completed.totalDistanceKm,
                                  fare: completed.estimatedFare,
                                  bonus: bonus,
                                  zeroCrash: zeroCrash,
                                );
                            ref.read(audioServiceProvider).playCoin();
                            setState(() {
                              _completedRideSummary = completed;
                              _completedBonus = bonus;
                            });
                          }
                        },
                        icon: const Icon(Icons.hail_rounded, size: 24),
                        label: Text(
                          s.dropPassenger,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Bottom Driving Controls
                Positioned(
                  bottom: 18,
                  left: 16,
                  right: 16,
                  child: SafeArea(
                    top: false,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left & Right Steering
                        Row(
                          children: [
                            _ControlButton(
                              icon: Icons.arrow_left_rounded,
                              size: 64,
                              color: Colors.black54,
                              onDown: () => _engine.isSteeringLeft = true,
                              onUp: () => _engine.isSteeringLeft = false,
                            ),
                            const SizedBox(width: 12),
                            _ControlButton(
                              icon: Icons.arrow_right_rounded,
                              size: 64,
                              color: Colors.black54,
                              onDown: () => _engine.isSteeringRight = true,
                              onUp: () => _engine.isSteeringRight = false,
                            ),
                          ],
                        ),

                        // Horn (Bell)
                        _ControlButton(
                          icon: Icons.notifications_active_rounded,
                          size: 54,
                          color: AppTheme.rickshawGold.withValues(alpha: 0.85),
                          iconColor: Colors.black,
                          onDown: () {
                            _engine.triggerHorn();
                            ref.read(audioServiceProvider).playBell();
                          },
                          onUp: () {},
                        ),

                        // Brake & Accelerator
                        Row(
                          children: [
                            _ControlButton(
                              icon: Icons.pan_tool_rounded,
                              label: isBn ? 'ব্রেক' : 'BRAKE',
                              size: 62,
                              color: AppTheme.bdRed.withValues(alpha: 0.88),
                              onDown: () => _engine.isBraking = true,
                              onUp: () => _engine.isBraking = false,
                            ),
                            const SizedBox(width: 12),
                            _ControlButton(
                              icon: Icons.speed_rounded,
                              label: isBn ? 'প্যাডেল' : 'GO',
                              size: 70,
                              color: AppTheme.bdGreen.withValues(alpha: 0.92),
                              onDown: () => _engine.isAccelerating = true,
                              onUp: () => _engine.isAccelerating = false,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Passenger Request Overlay
                if (_pausedForDialog &&
                    mission != null &&
                    mission.status == MissionStatus.requestingPickup)
                  Container(
                    color: Colors.black54,
                    child: Center(
                      child: PassengerRequestDialog(
                        mission: mission,
                        s: s,
                        isBn: isBn,
                        onAccept: () {
                          setState(() => _pausedForDialog = false);
                          _engine.acceptMission();
                        },
                        onReject: () {
                          setState(() => _pausedForDialog = false);
                          _engine.rejectMission();
                        },
                      ),
                    ),
                  ),

                // Ride Complete Overlay
                if (_completedRideSummary != null)
                  Container(
                    color: Colors.black54,
                    child: Center(
                      child: RideCompleteDialog(
                        s: s,
                        pickupName: _completedRideSummary!.pickup.name(isBn),
                        destinationName:
                            _completedRideSummary!.destination.name(isBn),
                        distanceKm: _completedRideSummary!.totalDistanceKm,
                        fare: _completedRideSummary!.estimatedFare,
                        bonus: _completedBonus,
                        onContinue: () {
                          setState(() => _completedRideSummary = null);
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ControlButton extends StatefulWidget {
  final IconData icon;
  final String? label;
  final double size;
  final Color color;
  final Color iconColor;
  final VoidCallback onDown;
  final VoidCallback onUp;

  const _ControlButton({
    required this.icon,
    this.label,
    required this.size,
    required this.color,
    this.iconColor = Colors.white,
    required this.onDown,
    required this.onUp,
  });

  @override
  State<_ControlButton> createState() => _ControlButtonState();
}

class _ControlButtonState extends State<_ControlButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        widget.onDown();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onUp();
      },
      onTapCancel: () {
        setState(() => _pressed = false);
        widget.onUp();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 60),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: _pressed ? 0.9 : 0.35),
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 3)),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: widget.iconColor, size: widget.size * 0.48),
              if (widget.label != null)
                Text(
                  widget.label!,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: widget.iconColor,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
