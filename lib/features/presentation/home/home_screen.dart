import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/features/presentation/garage/garage_screen.dart';
import 'package:rickshaw_game/features/presentation/gameplay/gameplay_screen.dart';
import 'package:rickshaw_game/features/presentation/mode_select/mode_select_screen.dart';
import 'package:rickshaw_game/features/presentation/music/music_player_screen.dart';
import 'package:rickshaw_game/features/presentation/navigation/navigation_screen.dart';
import 'package:rickshaw_game/features/presentation/profile/profile_screen.dart';
import 'package:rickshaw_game/features/presentation/rickshaw_select/rickshaw_select_screen.dart';
import 'package:rickshaw_game/features/presentation/settings/settings_screen.dart';
import 'package:rickshaw_game/features/presentation/wallet/wallet_screen.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final profile = ref.watch(profileProvider);
    final rickshaw = ref.watch(rickshawConfigProvider);
    final settings = ref.watch(settingsProvider);
    final isBn = settings.language == AppLanguage.bn;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF06291E),
              AppTheme.surfaceDark,
              Color(0xFF1A1208),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar: Profile, Wallet, Language Toggle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfileScreen()),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.rickshawGold.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 14,
                              backgroundColor: AppTheme.bdGreen,
                              child: Icon(Icons.person, size: 16, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.driverName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'LVL ${profile.level} • ${profile.xp}/${profile.xpForNextLevel} XP',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppTheme.rickshawGold.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Wallet pill
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const WalletScreen()),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.bdGreenDark,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.rickshawGold),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.account_balance_wallet_rounded,
                              size: 18,
                              color: AppTheme.rickshawGold,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '৳${profile.walletTaka}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.rickshawGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Quick EN / বাংলা toggle
                    ActionChip(
                      label: Text(
                        isBn ? 'EN' : 'বাংলা',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      backgroundColor: AppTheme.cardDark,
                      side: const BorderSide(color: AppTheme.bdGreenLight),
                      onPressed: () {
                        ref.read(settingsProvider.notifier).setLanguage(
                              isBn ? AppLanguage.en : AppLanguage.bn,
                            );
                      },
                    ),
                  ],
                ),
              ),

              // Hero Banner
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.bdGreen.withValues(alpha: 0.9),
                              const Color(0xFF00402E),
                            ],
                          ),
                          border: Border.all(
                            color: AppTheme.rickshawGold.withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.bdGreen.withValues(alpha: 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.bdRed,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    s.appName,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.tagline,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                            const SizedBox(height: 14),
                            // Selected rickshaw chip
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: rickshaw.bodyColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: rickshaw.hoodColor,
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    isBn
                                        ? rickshaw.preset.nameBn
                                        : rickshaw.preset.nameEn,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.rickshawGold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '• ${rickshaw.effectiveMaxSpeedKmh.round()} KM/H',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Primary PLAY button
                      SizedBox(
                        width: double.infinity,
                        height: 62,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.bdRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: const BorderSide(
                                color: AppTheme.rickshawGold,
                                width: 1.5,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 32),
                          label: Text(
                            s.playGame,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ModeSelectScreen(),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Quick Mode Buttons (Career & Free Ride)
                      Row(
                        children: [
                          Expanded(
                            child: _MenuTile(
                              icon: Icons.work_history_rounded,
                              title: s.careerMode,
                              color: AppTheme.bdGreen,
                              onTap: () {
                                ref
                                    .read(selectedModeProvider.notifier)
                                    .setMode(GameMode.career);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const GameplayScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _MenuTile(
                              icon: Icons.explore_rounded,
                              title: s.freeRide,
                              color: const Color(0xFF00796B),
                              onTap: () {
                                ref
                                    .read(selectedModeProvider.notifier)
                                    .setMode(GameMode.freeRide);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const GameplayScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Grid of Garage, Rickshaw Select, Music, Navigation, Wallet, Settings
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 2.05,
                        children: [
                          _MenuTile(
                            icon: Icons.build_circle_rounded,
                            title: s.rickshawGarage,
                            color: const Color(0xFFE65100),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const GarageScreen(),
                              ),
                            ),
                          ),
                          _MenuTile(
                            icon: Icons.pedal_bike_rounded,
                            title: s.selectRickshaw,
                            color: const Color(0xFFC62828),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RickshawSelectScreen(),
                              ),
                            ),
                          ),
                          _MenuTile(
                            icon: Icons.music_note_rounded,
                            title: s.music,
                            color: const Color(0xFF6A1B9A),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MusicPlayerScreen(),
                              ),
                            ),
                          ),
                          _MenuTile(
                            icon: Icons.map_rounded,
                            title: s.navigation,
                            color: const Color(0xFF1565C0),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const NavigationScreen(),
                              ),
                            ),
                          ),
                          _MenuTile(
                            icon: Icons.account_balance_wallet_rounded,
                            title: s.wallet,
                            color: const Color(0xFF2E7D32),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const WalletScreen(),
                              ),
                            ),
                          ),
                          _MenuTile(
                            icon: Icons.settings_rounded,
                            title: s.settings,
                            color: const Color(0xFF37474F),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.cardDark,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.65), width: 1.2),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppTheme.creamWhite,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
