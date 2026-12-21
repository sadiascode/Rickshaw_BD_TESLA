import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/constants/dhaka_locations.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/features/presentation/gameplay/gameplay_screen.dart';
import 'package:rickshaw_game/services/gps_service.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class NavigationScreen extends ConsumerStatefulWidget {
  const NavigationScreen({super.key});

  @override
  ConsumerState<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends ConsumerState<NavigationScreen> {
  GpsStatus? _gpsStatus;
  bool _loadingGps = false;

  Future<void> _checkGps() async {
    setState(() => _loadingGps = true);
    final status = await ref.read(gpsServiceProvider).fetchCurrentPosition();
    if (!mounted) return;
    setState(() {
      _gpsStatus = status;
      _loadingGps = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(profileProvider);
    final selectedId = ref.watch(selectedLocationProvider);
    final isBn = settings.language == AppLanguage.bn;

    return Scaffold(
      appBar: AppBar(title: Text(s.navigation)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Mode A: Dhaka Game World Map
          Text(
            isBn
                ? 'ক. গেম ওয়ার্ল্ড ম্যাপ (ঢাকা)'
                : 'A. Dhaka Game World Map',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.rickshawGold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 260,
            decoration: BoxDecoration(
              color: const Color(0xFF0A1F17),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.bdGreenLight, width: 1.5),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    // Grid lines
                    Positioned.fill(
                      child: CustomPaint(painter: _MapGridPainter()),
                    ),
                    ...DhakaLocations.all.map((loc) {
                      final unlocked =
                          profile.unlockedLocations.contains(loc.id);
                      final isSelected = loc.id == selectedId;
                      return Positioned(
                        left: loc.mapX * (constraints.maxWidth - 110),
                        top: loc.mapY * (constraints.maxHeight - 40),
                        child: GestureDetector(
                          onTap: unlocked
                              ? () => ref
                                  .read(selectedLocationProvider.notifier)
                                  .setLocation(loc.id)
                              : null,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.bdRed
                                  : (unlocked
                                      ? AppTheme.bdGreenDark
                                      : Colors.black54),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.rickshawGold
                                    : Colors.white30,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  unlocked ? Icons.location_on : Icons.lock,
                                  size: 13,
                                  color: isSelected
                                      ? AppTheme.rickshawGold
                                      : Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  loc.name(isBn),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GameplayScreen()),
            ),
            icon: const Icon(Icons.navigation_rounded),
            label: Text(
              isBn
                  ? '${DhakaLocations.byId(selectedId).nameBn} থেকে যাত্রা শুরু করুন'
                  : 'Drive in ${DhakaLocations.byId(selectedId).nameEn}',
            ),
          ),
          const SizedBox(height: 22),

          // Mode B: Optional Real-World GPS
          Text(
            isBn
                ? 'খ. ঐচ্ছিক রিয়েল-ওয়ার্ল্ড জিপিএস'
                : 'B. Optional Real-World GPS',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.rickshawGold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.gpsMode),
                    subtitle: const Text(
                      'Fictional passenger missions remain separate from real addresses.',
                    ),
                    value: settings.realWorldGpsEnabled,
                    onChanged: (v) {
                      ref.read(settingsProvider.notifier).setRealWorldGps(v);
                      if (v) _checkGps();
                    },
                  ),
                  if (settings.realWorldGpsEnabled) ...[
                    const Divider(),
                    if (_loadingGps)
                      const LinearProgressIndicator()
                    else if (_gpsStatus != null)
                      Text(
                        _gpsStatus!.enabled
                            ? 'Lat: ${_gpsStatus!.latitude?.toStringAsFixed(4)}, Lng: ${_gpsStatus!.longitude?.toStringAsFixed(4)} • Speed: ${_gpsStatus!.speedKmh?.toStringAsFixed(1)} km/h'
                            : _gpsStatus!.message,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.rickshawGold,
                        ),
                      ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _checkGps,
                      icon: const Icon(Icons.my_location),
                      label: const Text('Refresh GPS Telemetry'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      final y = size.height * i / 6;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      final x = size.width * i / 6;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    // Simulated Buriganga river curve at bottom
    final riverPaint = Paint()
      ..color = const Color(0xFF0D47A1).withValues(alpha: 0.45)
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0, size.height * 0.92)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.80,
        size.width,
        size.height * 0.94,
      );
    canvas.drawPath(path, riverPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
