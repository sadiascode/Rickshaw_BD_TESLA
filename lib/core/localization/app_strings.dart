enum AppLanguage { en, bn }

class AppStrings {
  final AppLanguage lang;
  const AppStrings(this.lang);

  bool get isBn => lang == AppLanguage.bn;

  String get appName => isBn ? 'রিকশা রাইডার বাংলাদেশ' : 'Rickshaw Rider Bangladesh';
  String get tagline => isBn ? 'ঢাকার রাস্তায় আসল রিকশা চালানোর অভিজ্ঞতা' : 'Drive a Traditional Rickshaw on Dhaka Streets';
  String get playGame => isBn ? 'খেলা শুরু করুন' : 'Play Game';
  String get careerMode => isBn ? 'ক্যারিয়ার মোড' : 'Career Mode';
  String get freeRide => isBn ? 'ফ্রি রাইড' : 'Free Ride';
  String get challengeMode => isBn ? 'চ্যালেঞ্জ মোড' : 'Challenge Mode';
  String get rickshawGarage => isBn ? 'রিকশা গ্যারেজ' : 'Rickshaw Garage';
  String get music => isBn ? 'বাংলা গান ও রেডিও' : 'Music Player';
  String get settings => isBn ? 'সেটিংস' : 'Settings';
  String get profile => isBn ? 'প্রোফাইল' : 'Profile';
  String get wallet => isBn ? 'ওয়ালেট' : 'Wallet';
  String get navigation => isBn ? 'নেভিগেশন' : 'Navigation';
  String get selectMode => isBn ? 'গেম মোড বেছে নিন' : 'Select Game Mode';
  String get selectRickshaw => isBn ? 'রিকশা বেছে নিন' : 'Select Your Rickshaw';

  String get careerDesc => isBn
      ? 'পুরানো রিকশা দিয়ে শুরু করুন, যাত্রী পরিবহন করে টাকা আয় করুন ও আপগ্রেড করুন।'
      : 'Start with a classic rickshaw, earn Taka by transporting passengers, and upgrade.';
  String get freeRideDesc => isBn
      ? 'কোনো মিশন ছাড়াই ঢাকার রাস্তায় স্বাধীনভাবে রিকশা চালান।'
      : 'Cruise freely through Dhaka streets, weather, and traffic with no time pressure.';
  String get challengeDesc => isBn
      ? 'সময়ের মধ্যে যাত্রী পৌঁছে দিন এবং ট্রাফিক এড়িয়ে বোনাস জিতুন!'
      : 'Beat the clock, dodge Dhaka traffic, and earn high-value bonus fares!';

  String get acceptRide => isBn ? 'রাইড নিন' : 'ACCEPT RIDE';
  String get reject => isBn ? 'বাতিল' : 'REJECT';
  String get dropPassenger => isBn ? 'যাত্রী নামান' : 'DROP PASSENGER';
  String get passengerRequest => isBn ? 'যাত্রীর অনুরোধ' : 'Passenger Request';
  String get pickup => isBn ? 'পিকআপ' : 'Pickup';
  String get destination => isBn ? 'গন্তব্য' : 'Destination';
  String get distance => isBn ? 'দূরত্ব' : 'Distance';
  String get estimatedFare => isBn ? 'সম্ভাব্য ভাড়া' : 'Estimated Fare';
  String get estimatedTime => isBn ? 'সম্ভাব্য সময়' : 'Estimated Time';
  String get fare => isBn ? 'ভাড়া' : 'Fare';
  String get bonus => isBn ? 'বোনাস' : 'Bonus';
  String get totalEarnings => isBn ? 'মোট আয়' : 'Total Earnings';
  String get rideComplete => isBn ? 'ট্রিপ সম্পন্ন!' : 'Ride Complete!';
  String get continueDriving => isBn ? 'ড্রাইভিং চালিয়ে যান' : 'Continue Driving';

  String get languageLabel => isBn ? 'ভাষা (Language)' : 'Language';
  String get graphicsQuality => isBn ? 'গ্রাফিক্স কোয়ালিটি' : 'Graphics Quality';
  String get musicVolume => isBn ? 'গানের ভলিউম' : 'Music Volume';
  String get sfxVolume => isBn ? 'সাউন্ড এফেক্ট ভলিউম' : 'SFX Volume';
  String get voiceNav => isBn ? 'বাংলা ভয়েস নেভিগেশন' : 'Bangla Voice Navigation';
  String get gpsMode => isBn ? 'রিয়েল-ওয়ার্ল্ড জিপিএস মোড' : 'Real-World GPS Mode';
  String get timeOfDay => isBn ? 'দিনের সময়' : 'Time of Day';
  String get weather => isBn ? 'আবহাওয়া' : 'Weather';
}
