import 'package:rickshaw_game/core/constants/dhaka_locations.dart';

class DialogueOption {
  final String id;
  final String textBn;
  final String? hintEn;
  const DialogueOption({
    required this.id,
    required this.textBn,
    this.hintEn,
  });
}

class DialogueManager {
  static String passengerGreeting(DhakaLocation dest, int index) {
    if (index.isEven) {
      return 'ভাই, ${dest.nameBn} যাবেন?';
    }
    return 'মামা, ${dest.nameBn} যাব। কত নিবেন?';
  }

  static List<DialogueOption> initialDriverOptions() => const [
        DialogueOption(id: 'yes', textBn: 'জি, যাব।', hintEn: 'Yes, I will go'),
        DialogueOption(
          id: 'where',
          textBn: 'কোথায় যাবেন?',
          hintEn: 'Where to?',
        ),
        DialogueOption(
          id: 'how_much',
          textBn: 'ভাড়া কত দিবেন?',
          hintEn: 'How much fare?',
        ),
        DialogueOption(id: 'no', textBn: 'যাব না।', hintEn: 'No, decline'),
      ];

  static List<DialogueOption> negotiationDriverOptions({
    required int highFare,
    required int fairFare,
  }) =>
      [
        DialogueOption(
          id: 'ask_high',
          textBn: '$highFare টাকা দিতে হবে।',
          hintEn: 'Ask ৳$highFare',
        ),
        DialogueOption(
          id: 'ask_fair',
          textBn: '$fairFare টাকা হলে যেতে পারি।',
          hintEn: 'Accept ৳$fairFare',
        ),
        DialogueOption(
          id: 'reject_fare',
          textBn: 'না ভাই, এই ভাড়ায় যাব না।',
          hintEn: 'Decline fare',
        ),
      ];

  static const String driverAcceptBoard = 'ঠিক আছে, উঠে বসেন।';
  static const String driverReject = 'না ভাই, যাব না।';
  static const String driverTraffic = 'সামনে একটু যানজট আছে।';
  static const String driverAlmostThere = 'আর একটু গেলেই পৌঁছে যাব।';
  static const String driverArrived =
      'এই যে, আপনার গন্তব্য এসে গেছে। ভাড়া দিয়ে নামেন।';

  static const String passengerHurry = 'ভাই, একটু তাড়াতাড়ি যাবেন?';
  static const String passengerRouteCheck = 'এই রাস্তা দিয়ে গেলে হবে?';
  static const String passengerHowFar = 'ভাই, আর কত দূর?';
  static const String passengerDropHere = 'এইখানেই নামিয়ে দেন।';
}
