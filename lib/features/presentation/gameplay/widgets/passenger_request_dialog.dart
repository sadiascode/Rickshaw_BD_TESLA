import 'package:flutter/material.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/game/conversation/conversation_controller.dart';
import 'package:rickshaw_game/game/conversation/dialogue_manager.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';

class PassengerRequestDialog extends StatelessWidget {
  final PassengerMission mission;
  final ConversationController conversation;
  final AppStrings s;
  final bool isBn;
  final ValueChanged<DialogueOption> onSelectOption;
  final VoidCallback onQuickAccept;
  final VoidCallback onQuickReject;

  const PassengerRequestDialog({
    super.key,
    required this.mission,
    required this.conversation,
    required this.s,
    required this.isBn,
    required this.onSelectOption,
    required this.onQuickAccept,
    required this.onQuickReject,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: conversation,
      builder: (context, _) {
        final options = conversation.driverOptions;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardDark.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.rickshawGold, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.7),
                blurRadius: 22,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppTheme.bdGreen,
                    child: Icon(Icons.hail_rounded, color: AppTheme.rickshawGold),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.passengerRequest,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.rickshawGold,
                          ),
                        ),
                        Text(
                          mission.passengerName,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: conversation.isMuted ? 'Unmute Voice' : 'Mute Voice',
                    onPressed: conversation.toggleMute,
                    icon: Icon(
                      conversation.isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: AppTheme.rickshawGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Passenger spoken Bangla bubble
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Text(
                  '${mission.passengerName}: "${conversation.passengerPromptBn}"',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _InfoRow(s.pickup, mission.pickup.name(isBn)),
              _InfoRow(s.destination, mission.destination.name(isBn)),
              _InfoRow(
                s.distance,
                '${mission.totalDistanceKm.toStringAsFixed(1)} KM',
              ),
              _InfoRow(
                s.estimatedFare,
                '৳${mission.estimatedFare}',
                highlight: true,
              ),
              const SizedBox(height: 12),

              // Driver Bangla Response Options
              if (options.isNotEmpty) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    isBn ? 'আপনার উত্তর (চালক):' : 'Driver Response (Bangla):',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.rickshawGold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: options.map((opt) {
                    final isDecline =
                        opt.id == 'no' || opt.id == 'reject_fare';
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDecline
                            ? AppTheme.bdRed.withValues(alpha: 0.85)
                            : AppTheme.bdGreen,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () => onSelectOption(opt),
                      child: Text(opt.textBn),
                    );
                  }).toList(),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onQuickReject,
                        child: Text(s.reject),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: onQuickAccept,
                        child: Text(s.acceptRide),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _InfoRow(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: highlight ? 16 : 12,
              color: highlight ? AppTheme.rickshawGold : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
