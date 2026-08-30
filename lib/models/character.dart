import 'dart:math';
import 'relationship.dart';

class Character {
  String name;
  int age;
  String gender;
  String country;
  int cash;
  
  // Stats (0 to 100)
  int happiness;
  int health;
  int smarts;
  int looks;

  String? job;
  String? school;
  List<String> logs;
  bool isAlive;
  String deathReason;

  // New expansion states
  String? relationshipStatus;
  List<String> pets;
  List<String> assets;
  bool hasDriversLicense;
  bool isVampire;
  bool inCommune;
  int followers;
  Map<String, int> martialArts; // Tracks style -> belt level
  List<String> wildlifeDiscoveries; // List of discoveries
  int flightHours; // Hours accumulated at flight school
  List<Relationship> relationships;

  // Assets Screen specific systems
  int loans = 0;
  Map<String, double> stocks = {"GGL": 0.0, "APL": 0.0, "TSL": 0.0, "AMZ": 0.0};
  Map<String, double> cryptos = {"BTC": 0.0, "ETH": 0.0, "DOGE": 0.0};
  Map<String, int> stockPrices = {"GGL": 150, "APL": 120, "TSL": 250, "AMZ": 180};
  Map<String, int> cryptoPrices = {"BTC": 60000, "ETH": 3000, "DOGE": 1};
  int bondsValue = 0;
  List<String> museumCollection = [];
  int museumTicketPrice = 10;
  bool museumOpen = false;
  List<Map<String, dynamic>> zooAnimals = [];
  int zooTicketPrice = 15;
  bool zooOpen = false;
  List<Map<String, dynamic>> raceCars = [];
  Map<String, int> socialFollowers = {
    "Facebook": 0,
    "Instagram": 0,
    "YouTube": 0,
    "TikTok": 0,
    "Twitch": 0,
    "SoundCloud": 0,
    "OnlyFans": 0,
  };
  Map<String, bool> socialAccounts = {
    "Facebook": false,
    "Instagram": false,
    "YouTube": false,
    "TikTok": false,
    "Twitch": false,
    "SoundCloud": false,
    "OnlyFans": false,
  };

  Character({
    required this.name,
    this.age = 0,
    required this.gender,
    required this.country,
    this.cash = 0,
    required this.happiness,
    required this.health,
    required this.smarts,
    required this.looks,
    this.job,
    this.school = "None",
    required this.logs,
    this.isAlive = true,
    this.deathReason = "",
    this.relationshipStatus,
    List<String>? initialPets,
    List<String>? initialAssets,
    this.hasDriversLicense = false,
    this.isVampire = false,
    this.inCommune = false,
    this.followers = 0,
    this.flightHours = 0,
    Map<String, int>? initialMartialArts,
    List<String>? initialWildlifeDiscoveries,
    List<Relationship>? initialRelationships,
  })  : pets = initialPets ?? [],
        assets = initialAssets ?? [],
        wildlifeDiscoveries = initialWildlifeDiscoveries ?? [],
        relationships = initialRelationships ?? [],
        martialArts = initialMartialArts ?? {
          "Jiu-Jitsu": 0,
          "Judo": 0,
          "Karate": 0,
          "Krav Maga": 0,
          "Kung Fu": 0,
          "Taekwondo": 0,
        };

  /// Factory constructor to generate a random starting character at age 0.
  factory Character.random() {
    final random = Random();
    final firstNamesMale = ["Liam", "Noah", "Oliver", "Elijah", "James", "Benjamin", "Lucas", "Ahmad", "John", "Michael"];
    final firstNamesFemale = ["Olivia", "Emma", "Charlotte", "Amelia", "Sophia", "Isabella", "Ava", "Sarah", "Mary", "Emily"];
    final lastNames = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis", "Rodriguez", "Khan"];
    final countries = ["United States", "United Kingdom", "Canada", "Australia", "Germany", "Pakistan", "United Arab Emirates", "Japan", "Brazil", "South Africa"];

    final isMale = random.nextBool();
    final firstName = isMale 
        ? firstNamesMale[random.nextInt(firstNamesMale.length)] 
        : firstNamesFemale[random.nextInt(firstNamesFemale.length)];
    final lastName = lastNames[random.nextInt(lastNames.length)];
    final genderStr = isMale ? "Male" : "Female";
    final selectedCountry = countries[random.nextInt(countries.length)];

    final parentLastName = lastName;
    final motherFirstName = firstNamesFemale[random.nextInt(firstNamesFemale.length)];
    final fatherFirstName = firstNamesMale[random.nextInt(firstNamesMale.length)];

    final motherAge = 20 + random.nextInt(16); // 20 to 35
    final fatherAge = 22 + random.nextInt(19); // 22 to 40

    final initialRels = [
      Relationship(
        name: "$motherFirstName $parentLastName",
        type: "Parent",
        age: motherAge,
        gender: "Female",
        relationshipLevel: 80 + random.nextInt(21),
      ),
      Relationship(
        name: "$fatherFirstName $parentLastName",
        type: "Parent",
        age: fatherAge,
        gender: "Male",
        relationshipLevel: 80 + random.nextInt(21),
      ),
    ];

    // Generate siblings (50% chance)
    if (random.nextBool()) {
      final numSiblings = 1 + random.nextInt(2);
      for (int i = 0; i < numSiblings; i++) {
        final sibIsMale = random.nextBool();
        final sibFirstName = sibIsMale
            ? firstNamesMale[random.nextInt(firstNamesMale.length)]
            : firstNamesFemale[random.nextInt(firstNamesFemale.length)];
        final sibAge = 1 + random.nextInt(10); // 1 to 10 years older
        initialRels.add(
          Relationship(
            name: "$sibFirstName $parentLastName",
            type: "Sibling",
            age: sibAge,
            gender: sibIsMale ? "Male" : "Female",
            relationshipLevel: 50 + random.nextInt(41),
          ),
        );
      }
    }

    final character = Character(
      name: "$firstName $lastName",
      age: 0,
      gender: genderStr,
      country: selectedCountry,
      cash: 0,
      happiness: 70 + random.nextInt(31), // 70 to 100
      health: 80 + random.nextInt(21),    // 80 to 100
      smarts: 40 + random.nextInt(56),    // 40 to 95
      looks: 30 + random.nextInt(66),     // 30 to 95
      logs: [],
      initialRelationships: initialRels,
    );

    character.addLog("I was born a ${character.gender.toLowerCase()} in ${character.country}.");
    character.addLog("My name is ${character.name}.");
    return character;
  }

  /// Clamps values between 0 and 100
  int _clampStat(int val) {
    if (val < 0) return 0;
    if (val > 100) return 100;
    return val;
  }

  /// Adds a custom message to the character's chronological life log.
  void addLog(String message) {
    logs.add("Age $age: $message");
  }

  /// Updates stats and clamps them. Performs checks for death.
  void changeStats({
    int happinessChange = 0,
    int healthChange = 0,
    int smartsChange = 0,
    int looksChange = 0,
    int cashChange = 0,
  }) {
    if (!isAlive) return;

    // Commune mode forces happiness to max, but makes cash change ineffective if positive
    int finalCashChange = cashChange;
    if (inCommune) {
      happiness = 100;
      if (cashChange > 0) {
        finalCashChange = 0; // cannot make private money in a commune
      }
    } else {
      happiness = _clampStat(happiness + happinessChange);
    }

    // Vampire mode locks health at 100 (undead status) unless harmed by special options
    if (isVampire) {
      health = 100;
    } else {
      health = _clampStat(health + healthChange);
    }

    smarts = _clampStat(smarts + smartsChange);
    looks = _clampStat(looks + looksChange);
    cash += finalCashChange;

    if (health <= 0 && !isVampire) {
      die("poor health");
    }
  }

  /// Triggered when the character dies.
  void die(String reason) {
    if (!isAlive) return;
    isAlive = false;
    deathReason = reason;
    addLog("I died of $reason at the age of $age. Rest in Peace.");
  }

  /// Ages the character up by 1 year. Adjusts school/job situations.
  void ageUp() {
    if (!isAlive) return;
    
    age += 1;
    
    // Natural age effects (vampires are immortal and don't decay)
    int healthImpact = 0;
    if (age > 50 && !isVampire) {
      final random = Random();
      healthImpact = -random.nextInt(3); // natural aging decline
    }

    // Automatically handle school enrollment milestones
    if (age == 6) {
      school = "Primary School";
      addLog("I started attending Primary School.");
    } else if (age == 12) {
      school = "High School";
      addLog("I started attending High School.");
    } else if (age == 18) {
      school = "Finished School";
      addLog("I graduated from High School.");
    }

    // Apply job salary / taxes (Commune members work for free)
    int cashFlow = 0;
    if (job != null && !inCommune) {
      cashFlow += 25000 + (smarts * 150); // Salary based on smarts
    }

    final random = Random();

    // 1. Debt payments: 10% principal + 5% interest
    if (loans > 0) {
      final interest = (loans * 0.05).toInt();
      final principal = (loans * 0.10).toInt();
      final totalPayment = interest + principal;
      cashFlow -= totalPayment;
      loans = max(0, loans - principal);
      addLog("I paid \$$totalPayment towards my outstanding debt (\$$interest interest, \$$principal principal).");
    }

    // 2. Bond yields: 5% annual interest
    if (bondsValue > 0) {
      final yield = (bondsValue * 0.05).toInt();
      cashFlow += yield;
      addLog("I earned \$$yield interest from my government bonds.");
    }

    // 3. Property & Asset maintenance/rental
    for (final asset in assets) {
      if (asset.contains("Second-hand Sedan") || asset.contains("Car")) {
        cashFlow -= 200; // Sedan maintenance
      } else if (asset.contains("Exotic Supercar") || asset.contains("Sports Car")) {
        cashFlow -= 1000; // Supercar maintenance
      } else if (asset.contains("Cozy Apartment")) {
        cashFlow -= 500; // maintenance
        cashFlow += 1200; // rent income
      } else if (asset.contains("Luxury Mansion")) {
        cashFlow -= 3000; // maintenance
        cashFlow += 8000; // rent income
      } else if (asset.contains("Private Jet")) {
        cashFlow -= 15000; // pilot + fuel + hangar
      } else if (asset.contains("Superyacht")) {
        cashFlow -= 20000; // dock + crew
      } else if (asset.contains("Private Island")) {
        cashFlow -= 5000;
      }
    }

    // 4. Museum Passive Income
    if (museumOpen && museumCollection.isNotEmpty) {
      final visitors = museumCollection.length * 100 + random.nextInt(150);
      final revenue = visitors * museumTicketPrice;
      final maint = museumCollection.length * 150;
      final net = revenue - maint;
      cashFlow += net;
      addLog("My Museum of Collectibles hosted $visitors visitors, earning net \$$net (Revenue: \$$revenue, Maint: \$$maint).");
    }

    // 5. Zoo Passive Income & Animal Aging
    if (zooOpen && zooAnimals.isNotEmpty) {
      double totalWellness = 0;
      for (final animal in zooAnimals) {
        // Wellness drops naturally by 5 to 15%
        int drop = 5 + random.nextInt(11);
        animal['wellness'] = max(0, animal['wellness'] - drop);
        totalWellness += animal['wellness'];
      }
      final avgWellness = totalWellness / zooAnimals.length;
      final visitors = (zooAnimals.length * 200 * (avgWellness / 100)).toInt() + random.nextInt(100);
      final revenue = visitors * zooTicketPrice;
      final maint = zooAnimals.length * 400;
      final net = revenue - maint;
      cashFlow += net;
      addLog("My Exotic Zoo hosted $visitors visitors, earning net \$$net (Avg animal wellness: ${avgWellness.toStringAsFixed(0)}%).");
    }

    // 6. Social Media growth & passive ad revenue
    socialAccounts.forEach((platform, active) {
      if (active) {
        // Natural follower growth if they have accounts
        final currentFollowers = socialFollowers[platform] ?? 0;
        final growthPercent = 0.05 + random.nextDouble() * 0.15;
        final newFollowers = (currentFollowers * (1.0 + growthPercent)).toInt() + 20;
        socialFollowers[platform] = newFollowers;
        
        // Passive monetization (over 10,000 followers, yields $0.05/follower annually)
        if (newFollowers > 10000) {
          final payout = (newFollowers * 0.05).toInt();
          cashFlow += payout;
          addLog("I earned \$$payout in ad revenue from my $platform account.");
        }
      }
    });

    // 7. Stock & Crypto Price Fluctuations
    stockPrices.keys.toList().forEach((ticker) {
      final currentPrice = stockPrices[ticker] ?? 100;
      // Change: -10% to +15%
      final changePercent = -0.10 + random.nextDouble() * 0.25;
      final newPrice = max(5, (currentPrice * (1.0 + changePercent)).toInt());
      stockPrices[ticker] = newPrice;
    });

    cryptoPrices.keys.toList().forEach((ticker) {
      final currentPrice = cryptoPrices[ticker] ?? 100;
      // Change: -30% to +40%
      final changePercent = -0.30 + random.nextDouble() * 0.70;
      final newPrice = max(1, (currentPrice * (1.0 + changePercent)).toInt());
      cryptoPrices[ticker] = newPrice;
    });

    // Social Media passive growth (legacy followers counter)
    if (followers > 0) {
      int growth = (followers * (random.nextDouble() * 0.15)).toInt() + 10;
      followers += growth;
    }

    // Relationships natural aging & death check
    for (final rel in relationships) {
      if (!rel.isDeceased) {
        rel.age += 1;
        
        bool died = false;
        if (rel.type == "Parent") {
          if (rel.age > 75) {
            died = random.nextInt(100) < (rel.age - 70) * 1.5;
          }
        } else {
          if (rel.age > 80) {
            died = random.nextInt(100) < (rel.age - 75) * 2.0;
          }
        }

        if (died) {
          rel.isDeceased = true;
          addLog("My ${rel.type.toLowerCase()} ${rel.name} passed away at the age of ${rel.age}.");
          final happinessHit = rel.relationshipLevel > 50 ? -25 : -10;
          changeStats(happinessChange: happinessHit);
        }
      }
    }

    changeStats(
      healthChange: healthImpact,
      cashChange: cashFlow,
    );

    // Old age natural death risk (vampires don't die of old age)
    if (age > 75 && !isVampire) {
      if (random.nextInt(100) < (age - 70) * 1.5) {
        die("old age");
      }
    }
  }

  /// Create a deep copy of the current state of this character.
  Character clone() {
    final cloned = Character(
      name: name,
      age: age,
      gender: gender,
      country: country,
      cash: cash,
      happiness: happiness,
      health: health,
      smarts: smarts,
      looks: looks,
      job: job,
      school: school,
      logs: List<String>.from(logs),
      isAlive: isAlive,
      deathReason: deathReason,
      relationshipStatus: relationshipStatus,
      initialPets: List<String>.from(pets),
      initialAssets: List<String>.from(assets),
      hasDriversLicense: hasDriversLicense,
      isVampire: isVampire,
      inCommune: inCommune,
      followers: followers,
      flightHours: flightHours,
      initialWildlifeDiscoveries: List<String>.from(wildlifeDiscoveries),
      initialMartialArts: Map<String, int>.from(martialArts),
      initialRelationships: relationships.map((r) => r.clone()).toList(),
    );

    // Copy new assets properties
    cloned.loans = loans;
    cloned.stocks = Map<String, double>.from(stocks);
    cloned.cryptos = Map<String, double>.from(cryptos);
    cloned.stockPrices = Map<String, int>.from(stockPrices);
    cloned.cryptoPrices = Map<String, int>.from(cryptoPrices);
    cloned.bondsValue = bondsValue;
    cloned.museumCollection = List<String>.from(museumCollection);
    cloned.museumTicketPrice = museumTicketPrice;
    cloned.museumOpen = museumOpen;
    cloned.zooAnimals = zooAnimals.map((a) => Map<String, dynamic>.from(a)).toList();
    cloned.zooTicketPrice = zooTicketPrice;
    cloned.zooOpen = zooOpen;
    cloned.raceCars = raceCars.map((c) => Map<String, dynamic>.from(c)).toList();
    cloned.socialFollowers = Map<String, int>.from(socialFollowers);
    cloned.socialAccounts = Map<String, bool>.from(socialAccounts);

    return cloned;
  }
}
