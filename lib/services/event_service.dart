import 'dart:math';
import '../models/character.dart';
import '../models/game_event.dart';

class EventService {
  final List<GameEvent> _events = [
    // --- INFANCY / TODDLER (0 - 5) ---
    GameEvent(
      id: "vaccine",
      title: "Vaccination Day",
      description: "It's time for your yearly vaccinations! The pediatrician pulls out a shiny, long syringe.",
      minAge: 1,
      maxAge: 4,
      options: [
        EventOption(
          text: "Scream and cry bloody murder",
          happinessImpact: -10,
          healthImpact: 5,
          outcomeText: "You threw a huge tantrum and bit the nurse. Your parents were embarrassed, but you got immunized.",
        ),
        EventOption(
          text: "Take it like a champ",
          happinessImpact: 15,
          healthImpact: 15,
          outcomeText: "You stared right at the needle and didn't even flinch. The doctor gave you a shiny superhero sticker!",
        ),
        EventOption(
          text: "Bite the doctor's finger",
          happinessImpact: 5,
          healthImpact: -5,
          smartsImpact: 10,
          outcomeText: "You chomped down hard! The doctor cried out. Your mom put you in timeout, but you felt powerful.",
        ),
      ],
    ),
    GameEvent(
      id: "lego_swallow",
      title: "Choking Hazard",
      description: "You found a tiny, red plastic brick on the rug. It looks extremely bright and delicious.",
      minAge: 1,
      maxAge: 5,
      options: [
        EventOption(
          text: "Put it in your mouth and swallow it",
          healthImpact: -30,
          happinessImpact: -20,
          outcomeText: "You choked! Your parents panicked and rushed you to the hospital to have it surgically removed.",
          effectCode: "hospitalize",
        ),
        EventOption(
          text: "Build a tiny tower with it",
          happinessImpact: 15,
          smartsImpact: 5,
          outcomeText: "You stacked it onto another brick. You're an engineering genius!",
        ),
        EventOption(
          text: "Throw it at the cat",
          happinessImpact: -10,
          looksImpact: -5,
          outcomeText: "The cat hissed and scratched your forehead. You learned a valuable lesson about feline combat.",
        ),
      ],
    ),

    // --- CHILDHOOD (6 - 11) ---
    GameEvent(
      id: "bully_billy",
      title: "Schoolyard Shakedown",
      description: "A large bully named Billy corners you in the hallway and demands your lunch money.",
      minAge: 6,
      maxAge: 11,
      options: [
        EventOption(
          text: "Report him to the teacher",
          happinessImpact: -10,
          smartsImpact: 10,
          outcomeText: "The teacher put Billy in detention. However, the other kids started calling you a snitch.",
        ),
        EventOption(
          text: "Fight him back!",
          healthImpact: -20,
          happinessImpact: 20,
          looksImpact: -5,
          outcomeText: "You threw a wild punch and hit him in the nose! He cried, but you got suspended and a black eye.",
        ),
        EventOption(
          text: "Hand over the money (\$5)",
          cashImpact: -5,
          happinessImpact: -25,
          outcomeText: "You gave him your \$5 lunch money. You spent the rest of the day starving and feeling defeated.",
        ),
      ],
    ),
    GameEvent(
      id: "stray_dog",
      title: "Stray Friend",
      description: "A stray golden retriever approaches you outside school, wagging its tail excitedly.",
      minAge: 6,
      maxAge: 14,
      options: [
        EventOption(
          text: "Pet and hug the dog",
          happinessImpact: 25,
          looksImpact: 5,
          healthImpact: -10,
          outcomeText: "The dog licked your face! It was wonderful, but you caught fleas and had to be bathed in smelly shampoo.",
        ),
        EventOption(
          text: "Feed it your sandwich",
          happinessImpact: 20,
          cashImpact: -3,
          outcomeText: "The dog ate your turkey sandwich in one bite and guarded you all the way back to your front gate.",
        ),
        EventOption(
          text: "Run away screaming",
          happinessImpact: -15,
          outcomeText: "You ran home crying. The dog looked very confused.",
        ),
      ],
    ),

    // --- TEENAGER (12 - 17) ---
    GameEvent(
      id: "smoke_peer",
      title: "Behind the Gym",
      description: "A group of older kids invites you behind the gym and offers you an electronic vape.",
      minAge: 12,
      maxAge: 17,
      options: [
        EventOption(
          text: "Say no and walk away",
          healthImpact: 10,
          happinessImpact: -10,
          outcomeText: "They called you a chicken and blew smoke in your face, but your lungs remain healthy and clean.",
        ),
        EventOption(
          text: "Take a huge puff",
          healthImpact: -15,
          happinessImpact: 25,
          looksImpact: -5,
          outcomeText: "You coughed hysterically, making them laugh. You felt lightheaded and dangerously cool.",
        ),
        EventOption(
          text: "Snitch on them to the principal",
          smartsImpact: 10,
          happinessImpact: -20,
          outcomeText: "The principal caught them in the act and suspended them. The group swore vengeance on you.",
        ),
      ],
    ),
    GameEvent(
      id: "chemistry_crush",
      title: "Chemistry Chemistry",
      description: "You have a massive crush on your lab partner in Chemistry class. They are currently struggling with a lab sheet.",
      minAge: 13,
      maxAge: 18,
      options: [
        EventOption(
          text: "Offer to do their homework for them",
          smartsImpact: 5,
          happinessImpact: 15,
          looksImpact: -5,
          outcomeText: "They thanked you and gave you a hug. You spent 4 hours doing homework that wasn't yours.",
        ),
        EventOption(
          text: "Gather your courage and ask them out",
          happinessImpact: 35,
          looksImpact: 10,
          outcomeText: "They blushed and agreed! You went out for ice cream and held hands.",
        ),
        EventOption(
          text: "Do nothing and stare longingly",
          happinessImpact: -10,
          outcomeText: "You stared at them for 45 minutes. They noticed and asked the teacher to swap partners.",
        ),
      ],
    ),

    // --- ADULTHOOD (18 - 50) ---
    GameEvent(
      id: "lottery_ticket",
      title: "The Powerball Jackpot",
      description: "You walk past a convenience store showing a massive \$1,000,000 lottery jackpot. A ticket costs \$5.",
      minAge: 18,
      maxAge: 80,
      options: [
        EventOption(
          text: "Buy a lottery ticket (\$5)",
          cashImpact: -5,
          outcomeText: "You purchased a quick-pick ticket and waited for the numbers to draw.",
          effectCode: "lottery",
        ),
        EventOption(
          text: "Ignore it and walk past",
          happinessImpact: 5,
          outcomeText: "You decided not to waste your money. Good financial discipline!",
        ),
      ],
    ),
    GameEvent(
      id: "overtime_grind",
      title: "Workplace Crunch",
      description: "Your supervisor asks you to stay overtime all weekend to help finish a high-priority quarterly report.",
      minAge: 18,
      maxAge: 65,
      options: [
        EventOption(
          text: "Agree to work all weekend",
          happinessImpact: -15,
          healthImpact: -10,
          smartsImpact: 10,
          cashImpact: 1500,
          outcomeText: "You slept at the office and drank 6 cups of coffee. Your boss gave you a \$1,500 bonus!",
        ),
        EventOption(
          text: "Refuse and go home to sleep",
          happinessImpact: 20,
          smartsImpact: -5,
          outcomeText: "You had a relaxing weekend, but your boss gave you cold shoulders during Monday's meeting.",
        ),
      ],
    ),

    // --- SENIORS (50+) ---
    GameEvent(
      id: "arthritis_flare",
      title: "Creaking Joints",
      description: "You wake up with sharp, burning pain in your knees. It's difficult to climb down the stairs.",
      minAge: 50,
      maxAge: 100,
      options: [
        EventOption(
          text: "Schedule an appointment with a specialist (\$500)",
          cashImpact: -500,
          healthImpact: 15,
          happinessImpact: 5,
          outcomeText: "The doctor prescribed a daily anti-inflammatory pill. The joint pain has mostly receded.",
        ),
        EventOption(
          text: "Ignore it and power through",
          healthImpact: -15,
          happinessImpact: -10,
          outcomeText: "Your knee stiffness worsened, and you fell down the stairs, bruising your hip.",
        ),
        EventOption(
          text: "Try herbal hot-stone massage (\$100)",
          cashImpact: -100,
          happinessImpact: 15,
          healthImpact: -5,
          outcomeText: "It felt extremely relaxing and smelled like lavender, but your knees still creak loudly.",
        ),
      ],
    ),
  ];

  /// Fetches a random event suitable for the character's current age.
  GameEvent? getRandomEventForAge(int age) {
    final random = Random();
    
    // Filter events applicable to this age
    final eligibleEvents = _events
        .where((e) => age >= e.minAge && age <= e.maxAge)
        .toList();

    if (eligibleEvents.isEmpty) return null;

    // 40% chance of NO random event this year, to keep spacing reasonable
    if (random.nextDouble() < 0.40) return null;

    return eligibleEvents[random.nextInt(eligibleEvents.length)];
  }

  /// Processes the chosen option, applying stat changes and custom event effects.
  void applyOption(Character character, EventOption option) {
    int finalCashChange = option.cashImpact;
    String finalOutcome = option.outcomeText;

    // Handle special effect codes
    if (option.effectCode == "lottery") {
      final random = Random();
      // 5% chance to win a mini jackpot in this game version
      if (random.nextInt(100) < 5) {
        finalCashChange = 250000;
        finalOutcome = "OMG! You matched all the numbers! You won the \$250,000 jackpot! Your hands are shaking.";
        character.changeStats(happinessChange: 100);
      } else {
        finalOutcome = "You checked the numbers on TV. Your ticket was completely worthless. Better luck next time!";
        character.changeStats(happinessChange: -5);
      }
    }

    // Apply the standard changes
    character.changeStats(
      happinessChange: option.happinessImpact,
      healthChange: option.healthImpact,
      smartsChange: option.smartsImpact,
      looksChange: option.looksImpact,
      cashChange: finalCashChange,
    );

    // Record outcome to logs
    character.addLog(finalOutcome);
  }
}
