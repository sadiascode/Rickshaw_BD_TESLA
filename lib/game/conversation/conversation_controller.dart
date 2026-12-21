import 'package:flutter/foundation.dart';
import 'package:rickshaw_game/game/conversation/dialogue_manager.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';
import 'package:rickshaw_game/services/audio_service.dart';
import 'package:rickshaw_game/services/voice_nav_service.dart';

enum NegotiationStage {
  idle,
  initialInquiry,
  fareOffer,
  accepted,
  rejected,
}

class SubtitleLine {
  final VoiceSpeaker speaker;
  final String speakerNameBn;
  final String textBn;

  const SubtitleLine({
    required this.speaker,
    required this.speakerNameBn,
    required this.textBn,
  });
}

class ConversationController extends ChangeNotifier {
  final VoiceNavService voiceService;
  final AudioService? audioService;
  bool ttsEnabled;

  ConversationController({
    required this.voiceService,
    this.audioService,
    this.ttsEnabled = true,
  });

  SubtitleLine? activeSubtitle;
  NegotiationStage stage = NegotiationStage.idle;
  int currentOfferFare = 0;
  int passengerMaxBudget = 0;
  String passengerPromptBn = '';
  List<DialogueOption> driverOptions = const [];

  bool get isMuted => voiceService.isMuted;

  void toggleMute() {
    voiceService.setMuted(!voiceService.isMuted);
    notifyListeners();
  }

  Future<void> skipSubtitle() async {
    await voiceService.skipCurrent();
    await audioService?.duckMusic(false);
    activeSubtitle = null;
    notifyListeners();
  }

  Future<void> speakTurn({
    required VoiceSpeaker speaker,
    required String speakerNameBn,
    required String textBn,
    double? pitchOverride,
  }) async {
    await voiceService.enqueue(
      text: textBn,
      speaker: speaker,
      enabled: ttsEnabled,
      pitchOverride: pitchOverride,
      onStart: () {
        audioService?.duckMusic(true);
        activeSubtitle = SubtitleLine(
          speaker: speaker,
          speakerNameBn: speakerNameBn,
          textBn: textBn,
        );
        notifyListeners();
      },
      onComplete: () {
        if (activeSubtitle?.textBn == textBn) {
          activeSubtitle = null;
          audioService?.duckMusic(false);
          notifyListeners();
        }
      },
    );
  }

  void startNegotiation(PassengerMission mission) {
    stage = NegotiationStage.initialInquiry;
    // Passenger initially offers slightly below estimated fare
    currentOfferFare = (mission.estimatedFare * 0.78).round();
    passengerMaxBudget = (mission.estimatedFare * 1.15).round();
    passengerPromptBn = DialogueManager.passengerGreeting(
      mission.destination,
      mission.pickup.baseFare,
    );
    driverOptions = DialogueManager.initialDriverOptions();
    notifyListeners();

    speakTurn(
      speaker: VoiceSpeaker.passenger,
      speakerNameBn: mission.passengerName,
      textBn: passengerPromptBn,
    );
  }

  Future<void> handleDriverOption(
    DialogueOption option,
    PassengerMission mission, {
    required void Function(int agreedFare) onAgreed,
    required VoidCallback onRejected,
  }) async {
    await speakTurn(
      speaker: VoiceSpeaker.driver,
      speakerNameBn: 'রিকশা চালক (আপনি)',
      textBn: option.textBn,
    );

    if (option.id == 'no' || option.id == 'reject_fare') {
      stage = NegotiationStage.rejected;
      passengerPromptBn = 'আচ্ছা ঠিক আছে ভাই, অন্য রিকশা দেখি।';
      driverOptions = const [];
      notifyListeners();
      await speakTurn(
        speaker: VoiceSpeaker.passenger,
        speakerNameBn: mission.passengerName,
        textBn: passengerPromptBn,
      );
      onRejected();
      return;
    }

    if (option.id == 'yes' || option.id == 'where' || option.id == 'how_much') {
      stage = NegotiationStage.fareOffer;
      passengerPromptBn =
          '${mission.destination.nameBn} যাব। $currentOfferFare টাকা দিব।';
      final highFare = (mission.estimatedFare * 1.15).round();
      final fairFare = mission.estimatedFare;
      driverOptions = DialogueManager.negotiationDriverOptions(
        highFare: highFare,
        fairFare: fairFare,
      );
      notifyListeners();
      await speakTurn(
        speaker: VoiceSpeaker.passenger,
        speakerNameBn: mission.passengerName,
        textBn: passengerPromptBn,
      );
      return;
    }

    if (option.id == 'ask_high' || option.id == 'ask_fair') {
      final asked = option.id == 'ask_high'
          ? (mission.estimatedFare * 1.15).round()
          : mission.estimatedFare;

      if (asked <= passengerMaxBudget) {
        stage = NegotiationStage.accepted;
        driverOptions = const [];
        passengerPromptBn = 'আচ্ছা ঠিক আছে, চলেন।';
        notifyListeners();
        await speakTurn(
          speaker: VoiceSpeaker.passenger,
          speakerNameBn: mission.passengerName,
          textBn: passengerPromptBn,
        );
        await speakTurn(
          speaker: VoiceSpeaker.driver,
          speakerNameBn: 'রিকশা চালক (আপনি)',
          textBn: DialogueManager.driverAcceptBoard,
        );
        onAgreed(asked);
      } else {
        // Passenger counter-offers
        currentOfferFare = mission.estimatedFare;
        passengerPromptBn =
            'এত বেশি হয়ে যায়! $currentOfferFare টাকা দিচ্ছি, চলেন।';
        driverOptions = [
          DialogueOption(
            id: 'ask_fair',
            textBn: '$currentOfferFare টাকা হলে যেতে পারি।',
          ),
          const DialogueOption(
            id: 'reject_fare',
            textBn: 'না ভাই, এই ভাড়ায় যাব না।',
          ),
        ];
        notifyListeners();
        await speakTurn(
          speaker: VoiceSpeaker.passenger,
          speakerNameBn: mission.passengerName,
          textBn: passengerPromptBn,
        );
      }
    }
  }

  Future<void> playInRideExchange({
    required String passengerLine,
    required String driverLine,
    required String passengerName,
  }) async {
    await speakTurn(
      speaker: VoiceSpeaker.passenger,
      speakerNameBn: passengerName,
      textBn: passengerLine,
    );
    await speakTurn(
      speaker: VoiceSpeaker.driver,
      speakerNameBn: 'রিকশা চালক (আপনি)',
      textBn: driverLine,
    );
  }
}
