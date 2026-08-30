import 'dart:math';
import 'package:flutter/material.dart';
import '../models/character.dart';
import '../models/relationship.dart';

class ActivitiesScreen extends StatefulWidget {
  final Character character;
  final VoidCallback onActivityPerformed;
  final VoidCallback? onTimeMachineUsed;

  const ActivitiesScreen({
    super.key,
    required this.character,
    required this.onActivityPerformed,
    this.onTimeMachineUsed,
  });

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  void _showMessage(String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F0F13),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(content, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK", style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showActivityCategory(String title, String emoji, Color accentColor, List<Widget> items) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: const Color(0xFF0F0F13),
          appBar: AppBar(
            backgroundColor: const Color(0xFF161622),
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            title: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white70, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: accentColor.withValues(alpha: 0.3)),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              ...items,
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final character = widget.character;
    final age = character.age;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161622), elevation: 0, surfaceTintColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Activities", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // 1. Mind & Body
          _buildCategoryCard(
            title: "Mind & Body",
            emoji: "🧠",
            subtitle: "Gym, Library, Meditate, and Martial Arts",
            icon: Icons.spa,
            color: Colors.teal,
            onTap: () => _showActivityCategory("Mind & Body", "🧠", Colors.teal, [
              _buildSubActivityTile(
                title: "Acting Lessons",
                emoji: "🎭",
                subtitle: "Cost: \$100 | +Looks, +Smarts",
                onTap: () {
                  if (character.cash < 100) {
                    _showMessage("Insufficient Funds", "Acting lessons cost \$100.");
                    return;
                  }
                  character.changeStats(cashChange: -100, looksChange: 3, smartsChange: 2, happinessChange: 5);
                  character.addLog("I took professional acting lessons to improve my expressiveness.");
                  widget.onActivityPerformed();
                  _showMessage("Acting Lessons", "You practiced dramatic reading and expressions. You feel more confident! (-\$100)");
                },
              ),
              _buildSubActivityTile(
                title: "Read a Book",
                emoji: "📖",
                subtitle: "Cost: Free | +Smarts, +Happiness",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Select a Book", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: const Text("Which book would you like to read?"),
                      actionsAlignment: MainAxisAlignment.center,
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(smartsChange: 8, happinessChange: 4);
                            character.addLog("I read the classic novel 'To Kill a Mockingbird'.");
                            widget.onActivityPerformed();
                            _showMessage("Book Finished", "You finished reading 'To Kill a Mockingbird'. You feel enlightened!");
                          },
                          child: const Text("To Kill a Mockingbird", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(smartsChange: 7, happinessChange: 5);
                            character.addLog("I read the sci-fi novel '1984'.");
                            widget.onActivityPerformed();
                            _showMessage("Book Finished", "You finished reading '1984'. It got you thinking about society.");
                          },
                          child: const Text("1984", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Start a Diet",
                emoji: "🥗",
                subtitle: "Start a healthy or junk food lifestyle",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Select Diet", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: const Text("Choose a diet to restock your pantry:"),
                      actionsAlignment: MainAxisAlignment.center,
                      actions: [
                        TextButton(
                          onPressed: () {
                            if (character.cash < 100) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$100.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -100, healthChange: 10, looksChange: 4);
                            character.addLog("I started a Mediterranean Diet.");
                            widget.onActivityPerformed();
                            _showMessage("Diet Started", "You stocked up on fish, nuts, and olive oil. (+Health, -\$100)");
                          },
                          child: const Text("Mediterranean (\$100)", style: TextStyle(color: Colors.greenAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            if (character.cash < 150) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$150.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -150, healthChange: 12, happinessChange: 5);
                            character.addLog("I started a Vegan Diet.");
                            widget.onActivityPerformed();
                            _showMessage("Diet Started", "You went completely plant-based! (+Health, -\$150)");
                          },
                          child: const Text("Vegan (\$150)", style: TextStyle(color: Colors.greenAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            if (character.cash < 50) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$50.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -50, healthChange: -15, looksChange: -5, happinessChange: 20);
                            character.addLog("I started a Junk Food Diet.");
                            widget.onActivityPerformed();
                            _showMessage("Diet Started", "You stocked up on chips, soda, and burgers! (+Happiness, -Health, -\$50)");
                          },
                          child: const Text("Junk Food (\$50)", style: TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Tend the Garden",
                emoji: "🌱",
                subtitle: "Cost: Free | +Happiness, +Health",
                onTap: () {
                  character.changeStats(happinessChange: 10, healthChange: 4);
                  character.addLog("I spent the afternoon gardening in my backyard.");
                  widget.onActivityPerformed();
                  _showMessage("Gardening", "You pulled some weeds and planted flowers. You feel peaceful. (+Happiness)");
                },
              ),
              _buildSubActivityTile(
                title: "Go to Gym",
                emoji: "💪",
                subtitle: "Cost: \$20 | +Health, +Looks",
                onTap: () {
                  if (character.cash < 20) {
                    _showMessage("Insufficient Funds", "You need \$20 to enter the gym.");
                    return;
                  }
                  character.changeStats(healthChange: 8, looksChange: 6, happinessChange: 5, cashChange: -20);
                  character.addLog("I worked out at the local gym.");
                  widget.onActivityPerformed();
                  _showMessage("Gym Workout", "You had an energetic workout! (-\$20)");
                },
              ),
              _buildSubActivityTile(
                title: "Practice Instruments",
                emoji: "🎵",
                subtitle: "Cost: Free | Practice from a list of 25 instruments",
                onTap: () {
                  final instruments = [
                    "Accordion", "Banjo", "Bass Guitar", "Cello", "Didgeridoo",
                    "Drums", "Flute", "Guitar", "Harmonica", "Harp", "Kazoo",
                    "Keyboard", "Midi Keyboard", "Organ", "Pan Flute", "Piano",
                    "Recorder", "Saxophone", "Steel Drum", "Tambourine",
                    "Triangle", "Trombone", "Trumpet", "Tuba", "Violin"
                  ];
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Select Instrument", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 300,
                        child: ListView(
                          children: instruments.map((inst) {
                            return ListTile(
                              title: Text(inst, style: const TextStyle(color: Colors.white70)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx); // Close dialog
                                character.changeStats(smartsChange: 5, happinessChange: 8);
                                character.addLog("I practiced playing the $inst.");
                                widget.onActivityPerformed();
                                _showMessage("$inst Practice", "You spent an hour practicing the $inst! (+Smarts, +Happiness)");
                              },
                            );
                          }).toList(),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Read Books at Library",
                emoji: "📚",
                subtitle: "Cost: Free | +Smarts",
                onTap: () {
                  character.changeStats(smartsChange: 7, happinessChange: 3);
                  character.addLog("I spent the afternoon reading at the public library.");
                  widget.onActivityPerformed();
                  _showMessage("Library", "You read books about science and culture. (+Smarts)");
                },
              ),
              _buildSubActivityTile(
                title: "Practice Martial Arts",
                emoji: "🥋",
                subtitle: "Cost: Free | Train in 6 different fighting styles",
                onTap: () {
                  final styles = ["Jiu-Jitsu", "Judo", "Karate", "Krav Maga", "Kung Fu", "Taekwondo"];
                  final belts = ["None", "White", "Blue", "Red", "Brown", "Black"];
                  
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Select Martial Art Style", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 250,
                        child: ListView(
                          children: styles.map((style) {
                            final currentLvl = character.martialArts[style] ?? 0;
                            final currentBelt = belts[currentLvl];
                            return ListTile(
                              title: Text(style, style: const TextStyle(color: Colors.white)),
                              subtitle: Text("Current Belt: $currentBelt", style: const TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx); // Close dialog
                                final lvl = character.martialArts[style] ?? 0;
                                if (lvl >= 5) {
                                  _showMessage("Grandmaster", "You already hold a Black belt in $style!");
                                  return;
                                }

                                final nextBelt = belts[lvl + 1];
                                final isSuccess = Random().nextBool();

                                if (isSuccess) {
                                  setState(() {
                                    character.martialArts[style] = lvl + 1;
                                  });
                                  character.changeStats(happinessChange: 15, healthChange: 5);
                                  character.addLog("I passed my sparring test in $style and earned my $nextBelt belt!");
                                  widget.onActivityPerformed();
                                  _showMessage("Promotion Success!", "Congratulations! You successfully passed your promotion test. You now hold a $nextBelt belt in $style.");
                                } else {
                                  character.changeStats(happinessChange: -5, healthChange: -3);
                                  character.addLog("I failed my $style belt promotion test.");
                                  widget.onActivityPerformed();
                                  _showMessage("Failed Test", "You tripped during sparring. Your $style instructor told you to train harder before trying again.");
                                }
                              },
                            );
                          }).toList(),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Meditate",
                emoji: "🧘",
                subtitle: "Cost: Free | +Happiness, +Health",
                onTap: () {
                  character.changeStats(happinessChange: 12, healthChange: 3);
                  character.addLog("I practiced mindfulness meditation.");
                  widget.onActivityPerformed();
                  _showMessage("Meditation", "You feel fully relaxed and aligned. (+Happiness)");
                },
              ),
              _buildSubActivityTile(
                title: "Memory Test Mini-Game",
                emoji: "🧩",
                subtitle: "Test your recall to gain Smarts",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Memory Recall", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: const Text("Quick! Memorize this pattern: [9, 2, 7, 5]\n\n"
                          "What was the correct order?"),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(smartsChange: -5, happinessChange: -5);
                            character.addLog("I failed the memory recall test.");
                            widget.onActivityPerformed();
                            _showMessage("Wrong Answer", "No, the pattern was 9-2-7-5. Better luck next time!");
                          },
                          child: const Text("9, 7, 2, 5", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(smartsChange: 10, happinessChange: 10);
                            character.addLog("I passed the memory recall test successfully.");
                            widget.onActivityPerformed();
                            _showMessage("Perfect Recall!", "Correct! Your memory is razor-sharp. (+Smarts, +Happiness)");
                          },
                          child: const Text("9, 2, 7, 5", style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(smartsChange: -5);
                            _showMessage("Wrong Answer", "Incorrect. The pattern was 9-2-7-5.");
                          },
                          child: const Text("2, 9, 7, 5", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Modeling Lessons",
                emoji: "👗",
                subtitle: "Cost: \$150 | +Looks, +Happiness",
                onTap: () {
                  if (character.cash < 150) {
                    _showMessage("Insufficient Funds", "Modeling lessons cost \$150.");
                    return;
                  }
                  character.changeStats(cashChange: -150, looksChange: 8, happinessChange: 6);
                  character.addLog("I took professional modeling lessons.");
                  widget.onActivityPerformed();
                  _showMessage("Modeling Class", "You practiced your posture, stride, and facial expressions on the catwalk! (+Looks, -\$150)");
                },
              ),
              _buildSubActivityTile(
                title: "Go for a Walk",
                emoji: "🚶",
                subtitle: "Cost: Free | Hike or park stroll",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Select Duration", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      actionsAlignment: MainAxisAlignment.center,
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(healthChange: 4, happinessChange: 4);
                            character.addLog("I went for a 30-minute walk.");
                            widget.onActivityPerformed();
                            _showMessage("Stroll", "You walked around the local neighborhood. (+Health)");
                          },
                          child: const Text("30 mins", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(healthChange: 8, happinessChange: 8);
                            character.addLog("I went for a 1-hour walk.");
                            widget.onActivityPerformed();
                            _showMessage("Hike", "You did a long, brisk walk through the local reserve. (+Health, +Happiness)");
                          },
                          child: const Text("1 hour", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Voice Lessons",
                emoji: "🎤",
                subtitle: "Cost: \$120 | +Happiness, +Looks, +Smarts",
                onTap: () {
                  if (character.cash < 120) {
                    _showMessage("Insufficient Funds", "Voice lessons cost \$120.");
                    return;
                  }
                  character.changeStats(cashChange: -120, happinessChange: 8, looksChange: 2, smartsChange: 2);
                  character.addLog("I took professional vocal lessons.");
                  widget.onActivityPerformed();
                  _showMessage("Vocal Coaching", "You trained your diaphragm, tone, and pitch. You sounded fantastic! (-\$120)");
                },
              ),
            ]),
          ),

          // 2. Love & Romance
          _buildCategoryCard(
            title: "Love & Romance",
            emoji: "💕",
            subtitle: "Dating App and Hook Ups",
            icon: Icons.favorite,
            color: Colors.pink,
            isLocked: age < 18,
            onTap: () {
              if (age < 18) {
                _showMessage("Locked", "You must be at least 18 to seek romance.");
                return;
              }
              _showActivityCategory("Love & Romance", "💕", Colors.pink, [
                _buildSubActivityTile(
                  title: "Dating App",
                  emoji: "💞",
                  subtitle: "Search for an opposite-sex partner (Free)",
                  onTap: () {
                    if (character.relationshipStatus != null) {
                      _showMessage("Busy", "You are already in a relationship (${character.relationshipStatus})! Break up first if you want to date others.");
                      return;
                    }
                    final random = Random();
                    final isMale = character.gender == "Male";
                    final maleNames = ["John", "David", "James", "Lucas", "Liam", "Oliver", "Noah", "Michael", "Benjamin", "Ahmad"];
                    final femaleNames = ["Emma", "Olivia", "Ava", "Sophia", "Sarah", "Mary", "Emily", "Charlotte", "Amelia", "Isabella"];
                    
                    final matchedName = isMale
                        ? femaleNames[random.nextInt(femaleNames.length)]
                        : maleNames[random.nextInt(maleNames.length)];
                    final matchedAge = age - 3 + random.nextInt(7);
                    
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: const Color(0xFF0F0F13),
                        title: const Text("Dating App Match!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: Text("We found a match! Meet $matchedName, Age $matchedAge. Would you like to start dating them?", style: const TextStyle(color: Colors.white70)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text("Reject", style: TextStyle(color: Colors.redAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() {
                                character.relationshipStatus = "Dating $matchedName (Age $matchedAge)";
                                character.relationships.add(
                                  Relationship(
                                    name: matchedName,
                                    type: "Lover",
                                    age: matchedAge,
                                    gender: isMale ? "Female" : "Male",
                                  ),
                                );
                              });
                              character.changeStats(happinessChange: 25);
                              character.addLog("I started dating $matchedName via a dating app.");
                              widget.onActivityPerformed();
                              _showMessage("New Couple!", "You are now dating $matchedName!");
                            },
                            child: const Text("Accept", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                _buildSubActivityTile(
                  title: "Gay Dating App",
                  emoji: "🏳️‍🌈",
                  subtitle: "Search for a same-sex partner (Free)",
                  onTap: () {
                    if (character.relationshipStatus != null) {
                      _showMessage("Busy", "You are already in a relationship (${character.relationshipStatus})! Break up first.");
                      return;
                    }
                    final random = Random();
                    final isMale = character.gender == "Male";
                    final maleNames = ["John", "David", "James", "Lucas", "Liam", "Oliver", "Noah", "Michael", "Benjamin", "Ahmad"];
                    final femaleNames = ["Emma", "Olivia", "Ava", "Sophia", "Sarah", "Mary", "Emily", "Charlotte", "Amelia", "Isabella"];
                    
                    final matchedName = isMale
                        ? maleNames[random.nextInt(maleNames.length)]
                        : femaleNames[random.nextInt(femaleNames.length)];
                    final matchedAge = age - 3 + random.nextInt(7);
                    
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: const Color(0xFF0F0F13),
                        title: const Text("Gay Dating App Match!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: Text("We found a same-sex match! Meet $matchedName, Age $matchedAge. Start dating?", style: const TextStyle(color: Colors.white70)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text("Reject", style: TextStyle(color: Colors.redAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() {
                                character.relationshipStatus = "Dating $matchedName (Age $matchedAge)";
                                character.relationships.add(
                                  Relationship(
                                    name: matchedName,
                                    type: "Lover",
                                    age: matchedAge,
                                    gender: isMale ? "Male" : "Female",
                                  ),
                                );
                              });
                              character.changeStats(happinessChange: 25);
                              character.addLog("I started dating $matchedName via a gay dating app.");
                              widget.onActivityPerformed();
                              _showMessage("New Couple!", "You are now dating $matchedName!");
                            },
                            child: const Text("Accept", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                _buildSubActivityTile(
                  title: "Celebrity Dating App",
                  emoji: "⭐",
                  subtitle: "Seek high-profile romance (\$1,000)",
                  onTap: () {
                    if (character.relationshipStatus != null) {
                      _showMessage("Busy", "You are already in a relationship (${character.relationshipStatus})!");
                      return;
                    }
                    if (character.cash < 1000) {
                      _showMessage("Insufficient Funds", "Celebrity matches cost \$1,000. You cannot afford this!");
                      return;
                    }
                    final random = Random();
                    final isMale = character.gender == "Male";
                    final celebMale = ["Brad (Movie Star)", "Keanu (Action Hero)", "Justin (Singer)", "Cristiano (Athlete)"];
                    final celebFemale = ["Taylor (Popstar)", "Zendaya (Supermodel)", "Scarlett (Actress)", "Ariana (Diva)"];
                    
                    final matchedName = isMale
                        ? celebFemale[random.nextInt(celebFemale.length)]
                        : celebMale[random.nextInt(celebMale.length)];
                    final matchedAge = 22 + random.nextInt(15);
                    
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: const Color(0xFF0F0F13),
                        title: const Text("Celebrity Match! \u2728", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: Text("Sensational! We matched you with $matchedName, Age $matchedAge. Would you like to date them?", style: const TextStyle(color: Colors.white70)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text("Reject", style: TextStyle(color: Colors.redAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() {
                                character.relationshipStatus = "Dating $matchedName (Celeb, Age $matchedAge)";
                                character.relationships.add(
                                  Relationship(
                                    name: matchedName,
                                    type: "Lover",
                                    age: matchedAge,
                                    gender: isMale ? "Female" : "Male",
                                  ),
                                );
                              });
                              character.changeStats(cashChange: -1000, happinessChange: 40, looksChange: 15);
                              character.addLog("I started dating celebrity $matchedName.");
                              widget.onActivityPerformed();
                              _showMessage("Famous Couple!", "You are now officially dating $matchedName! (-\$1,000)");
                            },
                            child: const Text("Accept", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                _buildSubActivityTile(
                  title: "Date Locally",
                  emoji: "🏡",
                  subtitle: "Ask out a local school/workmate (Free)",
                  onTap: () {
                    if (character.relationshipStatus != null) {
                      _showMessage("Busy", "You are already in a relationship.");
                      return;
                    }
                    final random = Random();
                    final isMale = character.gender == "Male";
                    final names = isMale 
                        ? ["Emma", "Olivia", "Sophia", "Sarah", "Emily"] 
                        : ["John", "David", "James", "Lucas", "Liam"];
                    final matchedName = names[random.nextInt(names.length)];
                    
                    final gotAccepted = random.nextInt(100) < 70; // 70% chance to succeed

                    if (gotAccepted) {
                      setState(() {
                        character.relationshipStatus = "Dating $matchedName (Local)";
                        character.relationships.add(
                          Relationship(
                            name: matchedName,
                            type: "Lover",
                            age: age,
                            gender: isMale ? "Female" : "Male",
                          ),
                        );
                      });
                      character.changeStats(happinessChange: 20);
                      character.addLog("I asked out $matchedName locally and they accepted.");
                      widget.onActivityPerformed();
                      _showMessage("Yes!", "You asked out $matchedName and they happily agreed to go out with you!");
                    } else {
                      character.changeStats(happinessChange: -15);
                      character.addLog("I asked out $matchedName locally and was rejected.");
                      widget.onActivityPerformed();
                      _showMessage("Rejected", "You asked out $matchedName, but they said they just want to be friends. (-Happiness)");
                    }
                  },
                ),
                _buildSubActivityTile(
                  title: "Hook Up",
                  emoji: "🔥",
                  subtitle: "Look for a quick fling (Free)",
                  onTap: () {
                    final random = Random();
                    final partnerNames = ["Jessie", "Jordan", "Alex", "Taylor", "Morgan", "Sam", "Skyler", "Casey"];
                    final partner = partnerNames[random.nextInt(partnerNames.length)];
                    final caughtDisease = random.nextInt(100) < 10; // 10% chance

                    if (caughtDisease) {
                      character.changeStats(healthChange: -25, happinessChange: -15);
                      character.addLog("I had a fling with $partner and contracted a severe cold.");
                      widget.onActivityPerformed();
                      _showMessage("Bad Outcome", "You hooked up with $partner. It was fun, but you woke up coughing and caught a nasty virus! (-25% Health)");
                    } else {
                      character.changeStats(happinessChange: 20);
                      character.addLog("I had a brief fling with a stranger named $partner.");
                      widget.onActivityPerformed();
                      _showMessage("Fling Success", "You spent the night with $partner. You feel highly satisfied. (+20% Happiness)");
                    }
                  },
                ),
                _buildSubActivityTile(
                  title: "Mail-Order Spouse",
                  emoji: "💌",
                  subtitle: "Import and marry a partner (\$10,000)",
                  onTap: () {
                    if (character.relationshipStatus != null) {
                      _showMessage("Busy", "You are already in a relationship! Break up first.");
                      return;
                    }
                    if (character.cash < 10000) {
                      _showMessage("Insufficient Funds", "A mail-order spouse registry costs \$10,000. You cannot afford this!");
                      return;
                    }
                    final random = Random();
                    final isMale = character.gender == "Male";
                    final names = isMale
                        ? ["Anastasia", "Elena", "Svetlana", "Natasha", "Sofia"]
                        : ["Dimitri", "Igor", "Vladimir", "Sergei", "Nikolai"];
                    final countries = ["Ukraine", "Colombia", "Thailand", "Philippines", "Russia"];
                    
                    final matchedName = names[random.nextInt(names.length)];
                    final country = countries[random.nextInt(countries.length)];
                    
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: const Color(0xFF0F0F13),
                        title: const Text("Mail-Order Catalog", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: Text("We found a profile! Meet $matchedName from $country. Would you like to import and marry them immediately?", style: const TextStyle(color: Colors.white70)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text("Cancel", style: TextStyle(color: Colors.redAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() {
                                character.relationshipStatus = "Married to $matchedName ($country)";
                                character.relationships.add(
                                  Relationship(
                                    name: matchedName,
                                    type: "Spouse",
                                    age: widget.character.age,
                                    gender: isMale ? "Female" : "Male",
                                  ),
                                );
                              });
                              character.changeStats(cashChange: -10000, happinessChange: 35);
                              character.addLog("I ordered and married a mail-order spouse named $matchedName from $country.");
                              widget.onActivityPerformed();
                              _showMessage("Just Married!", "You paid the broker fees and married $matchedName! (-\$10,000)");
                            },
                            child: const Text("Marry", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                _buildSubActivityTile(
                  title: "Threesome",
                  emoji: "🎲",
                  subtitle: "Suggest a group encounter (Risky)",
                  onTap: () {
                    final random = Random();
                    final isSingle = character.relationshipStatus == null;

                    if (isSingle) {
                      // Single threesome
                      final success = random.nextBool();
                      if (success) {
                        character.changeStats(happinessChange: 35);
                        character.addLog("I found a couple and had a successful threesome.");
                        widget.onActivityPerformed();
                        _showMessage("Wild Night", "You met a lovely open couple at a party and had an unforgettable night! (+35% Happiness)");
                      } else {
                        character.changeStats(happinessChange: -10);
                        character.addLog("I tried to find a couple for a threesome but was rejected.");
                        widget.onActivityPerformed();
                        _showMessage("Rejected", "No couples were interested in adding a third. (-Happiness)");
                      }
                    } else {
                      // Dating/Married threesome - partner reaction
                      final partnerReaction = random.nextInt(100);
                      if (partnerReaction < 70) {
                        // Disaster: Break up and slap
                        final partner = character.relationshipStatus;
                        setState(() {
                          character.relationshipStatus = null;
                        });
                        character.changeStats(happinessChange: -40, healthChange: -10);
                        character.addLog("I proposed a threesome. My partner was outraged, slapped me, and broke up with me!");
                        widget.onActivityPerformed();
                        _showMessage("Relationship Over!", "Your partner ($partner) was deeply offended by your proposal, slapped you across the face, and broke up with you immediately! (-40% Happiness, -10% Health)");
                      } else {
                        // Success
                        character.changeStats(happinessChange: 50);
                        character.addLog("My partner agreed to a threesome and we invited a stranger.");
                        widget.onActivityPerformed();
                        _showMessage("Adventure!", "Your partner smiled and agreed! You invited a cute stranger back and had a wild time. (+50% Happiness)");
                      }
                    }
                  },
                ),
                if (character.relationshipStatus != null)
                  _buildSubActivityTile(
                    title: "Break Up",
                  emoji: "💔",
                    subtitle: "End your current relationship",
                    onTap: () {
                      final currentPartner = character.relationshipStatus;
                      setState(() {
                        character.relationshipStatus = null;
                      });
                      character.changeStats(happinessChange: -20);
                      character.addLog("I broke up with my partner: $currentPartner.");
                      widget.onActivityPerformed();
                      _showMessage("Single Again", "You broke off your relationship. You feel lonely but free.");
                    },
                  ),
              ]);
            },
          ),

          // 3. Pets & Animals
          _buildCategoryCard(
            title: "Pets & Animals",
            emoji: "🐾",
            subtitle: "Adopt pets and visit the zoo",
            icon: Icons.pets,
            color: Colors.orange,
            onTap: () => _showActivityCategory("Pets & Animals", "🐾", Colors.orange, [
              _buildSubActivityTile(
                title: "Animal Shelter",
                emoji: "🐕",
                subtitle: "Cost: \$50 | Adopt a rescue animal",
                onTap: () {
                  if (character.cash < 50) {
                    _showMessage("Insufficient Funds", "Adoption fee is \$50.");
                    return;
                  }
                  final shelterPets = [
                    "Bella (Mutt Dog)", "Oliver (Stray Cat)", "Goldy (Goldfish)", 
                    "Nibbles (Hamster)", "Barnaby (Rescue Parrot)"
                  ];
                  final pet = shelterPets[Random().nextInt(shelterPets.length)];
                  character.pets.add(pet);
                  character.changeStats(cashChange: -50, happinessChange: 20);
                  character.addLog("I adopted a rescue pet from the shelter: $pet.");
                  widget.onActivityPerformed();
                  _showMessage("Rescue Pet Adopted", "You rescued $pet! You feel a warm sense of satisfaction. (-\$50)");
                },
              ),
              _buildSubActivityTile(
                title: "Cat Breeders",
                emoji: "🐱",
                subtitle: "Cost: \$500 | Purchase a purebred feline",
                onTap: () {
                  if (character.cash < 500) {
                    _showMessage("Insufficient Funds", "Purebred cats cost \$500.");
                    return;
                  }
                  final pedigreeCats = [
                    "Simba (Persian Cat)", "Luna (Siamese Cat)", "Cleo (Bengal Cat)", 
                    "Milo (Maine Coon Cat)", "Chloe (Sphynx Cat)"
                  ];
                  final pet = pedigreeCats[Random().nextInt(pedigreeCats.length)];
                  character.pets.add(pet);
                  character.changeStats(cashChange: -500, happinessChange: 18);
                  character.addLog("I purchased a purebred cat from a breeder: $pet.");
                  widget.onActivityPerformed();
                  _showMessage("Cat Purchased", "You purchased a beautiful purebred $pet! (-\$500)");
                },
              ),
              _buildSubActivityTile(
                title: "Dog Breeders",
                emoji: "🐶",
                subtitle: "Cost: \$800 | Purchase a pedigree canine",
                onTap: () {
                  if (character.cash < 800) {
                    _showMessage("Insufficient Funds", "Pedigree dogs cost \$800.");
                    return;
                  }
                  final pedigreeDogs = [
                    "Max (German Shepherd)", "Rocky (Golden Retriever)", 
                    "Daisy (French Bulldog)", "Buddy (Labrador Retriever)", 
                    "Coco (Poodle)"
                  ];
                  final pet = pedigreeDogs[Random().nextInt(pedigreeDogs.length)];
                  character.pets.add(pet);
                  character.changeStats(cashChange: -800, happinessChange: 22);
                  character.addLog("I purchased a pedigree dog from a breeder: $pet.");
                  widget.onActivityPerformed();
                  _showMessage("Dog Purchased", "You purchased a gorgeous pedigree $pet! (-\$800)");
                },
              ),
              _buildSubActivityTile(
                title: "Exotic Pet Dealer",
                emoji: "🦎",
                subtitle: "Cost: \$2,500 | Purchase a rare, exotic pet",
                onTap: () {
                  if (character.cash < 2500) {
                    _showMessage("Insufficient Funds", "Exotic pets cost \$2,500.");
                    return;
                  }
                  final exoticPets = [
                    "Fang (Tarantula)", "Slinky (Ball Python)", 
                    "Ozzy (Chimpanzee)", "Kiwi (Scarlet Macaw)", 
                    "Spike (Bearded Dragon)"
                  ];
                  final pet = exoticPets[Random().nextInt(exoticPets.length)];
                  character.pets.add(pet);
                  character.changeStats(cashChange: -2500, happinessChange: 25, looksChange: 5);
                  character.addLog("I bought an exotic pet from a dealer: $pet.");
                  widget.onActivityPerformed();
                  _showMessage("Exotic Pet Purchased", "Sensational! You purchased a rare and exotic $pet! (-\$2,500)");
                },
              ),
              _buildSubActivityTile(
                title: "Horse Ranch",
                emoji: "🐴",
                subtitle: "Cost: \$10,000 | Purchase a horse",
                onTap: () {
                  if (character.cash < 10000) {
                    _showMessage("Insufficient Funds", "Horses cost \$10,000.");
                    return;
                  }
                  final horses = [
                    "Thunder (Stallion)", "Pegasus (Mare)", 
                    "Spirit (Mustang)", "Clover (Clydesdale)"
                  ];
                  final pet = horses[Random().nextInt(horses.length)];
                  character.pets.add(pet);
                  character.changeStats(cashChange: -10000, happinessChange: 35);
                  character.addLog("I bought a horse from a ranch: $pet.");
                  widget.onActivityPerformed();
                  _showMessage("Horse Purchased", "You purchased a magnificent $pet! You can keep it on your ranch. (-\$10,000)");
                },
              ),
              _buildSubActivityTile(
                title: "Pet Store",
                emoji: "🐠",
                subtitle: "Cost: \$150 | Purchase a standard small pet",
                onTap: () {
                  if (character.cash < 150) {
                    _showMessage("Insufficient Funds", "Pet store purchases cost \$150.");
                    return;
                  }
                  final storePets = [
                    "Goldy (Goldfish)", "Fluffy (Rabbit)", 
                    "Squeak (Guinea Pig)", "Tweety (Canary)"
                  ];
                  final pet = storePets[Random().nextInt(storePets.length)];
                  character.pets.add(pet);
                  character.changeStats(cashChange: -150, happinessChange: 15);
                  character.addLog("I bought a small pet from the pet store: $pet.");
                  widget.onActivityPerformed();
                  _showMessage("Pet Purchased", "You bought a cute little $pet! (-\$150)");
                },
              ),
              _buildSubActivityTile(
                title: "Visit Zoo",
                emoji: "🦁",
                subtitle: "Cost: \$20 | +Happiness",
                onTap: () {
                  if (character.cash < 20) {
                    _showMessage("Insufficient Funds", "You need \$20 to enter the zoo.");
                    return;
                  }
                  final animalEvents = [
                    "saw a massive silverback gorilla beating its chest.",
                    "fed a tall giraffe some fresh leaves.",
                    "watched penguins slide down an ice ramp.",
                    "spotted a sleeping jaguar in its enclosure."
                  ];
                  final event = animalEvents[Random().nextInt(animalEvents.length)];
                  character.changeStats(cashChange: -20, happinessChange: 15);
                  character.addLog("I visited the zoo and $event");
                  widget.onActivityPerformed();
                  _showMessage("Zoo Outing", "You had a wonderful time at the zoo and $event (-\$20)");
                },
              ),
            ]),
          ),

          // 4. Salon & Spa
          _buildCategoryCard(
            title: "Salon & Spa",
            emoji: "💅",
            subtitle: "Haircuts, massages, and wax treatments",
            icon: Icons.content_cut,
            color: Colors.lightGreen,
            onTap: () => _showActivityCategory("Salon & Spa", "💅", Colors.lightGreen, [
              _buildSubActivityTile(
                title: "Barber",
                emoji: "💈",
                subtitle: "Cost: \$30 | +Looks, +Happiness",
                onTap: () {
                  if (character.cash < 30) {
                    _showMessage("Insufficient Funds", "You need \$30 for the barber.");
                    return;
                  }
                  character.changeStats(cashChange: -30, looksChange: 6, happinessChange: 4);
                  character.addLog("I visited the barber and got a fresh haircut.");
                  widget.onActivityPerformed();
                  _showMessage("Barber", "You got a neat haircut. You look clean and sharp! (-\$30)");
                },
              ),
              _buildSubActivityTile(
                title: "Dye Job",
                emoji: "🎨",
                subtitle: "Cost: \$75 | Dye your hair a new color",
                onTap: () {
                  if (character.cash < 75) {
                    _showMessage("Insufficient Funds", "A hair dye job costs \$75.");
                    return;
                  }
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Select Hair Color", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      actionsAlignment: MainAxisAlignment.center,
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -75, looksChange: 8, happinessChange: 10);
                            character.addLog("I dyed my hair neon blue.");
                            widget.onActivityPerformed();
                            _showMessage("Dye Job Complete", "You dyed your hair neon blue! You look highly distinct. (-\$75)");
                          },
                          child: const Text("Neon Blue", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -75, looksChange: 8, happinessChange: 10);
                            character.addLog("I dyed my hair platinum blonde.");
                            widget.onActivityPerformed();
                            _showMessage("Dye Job Complete", "You dyed your hair platinum blonde! You look glamorous. (-\$75)");
                          },
                          child: const Text("Platinum Blonde", style: TextStyle(color: Colors.orange)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -75, looksChange: 8, happinessChange: 10);
                            character.addLog("I dyed my hair ginger red.");
                            widget.onActivityPerformed();
                            _showMessage("Dye Job Complete", "You dyed your hair ginger red! (-\$75)");
                          },
                          child: const Text("Ginger Red", style: TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Massage Therapist",
                emoji: "💆",
                subtitle: "Cost: \$80 | +Health, +Happiness",
                onTap: () {
                  if (character.cash < 80) {
                    _showMessage("Insufficient Funds", "You need \$80 for a massage.");
                    return;
                  }
                  character.changeStats(cashChange: -80, healthChange: 5, happinessChange: 15);
                  character.addLog("I received a relaxing full-body massage.");
                  widget.onActivityPerformed();
                  _showMessage("Spa Therapy", "You feel fully relaxed. All your muscle knots have been massaged out! (-\$80)");
                },
              ),
              _buildSubActivityTile(
                title: "Nail Salon",
                emoji: "💅",
                subtitle: "Cost: \$40 | +Looks, +Happiness",
                onTap: () {
                  if (character.cash < 40) {
                    _showMessage("Insufficient Funds", "You need \$40 for the nail salon.");
                    return;
                  }
                  character.changeStats(cashChange: -40, looksChange: 5, happinessChange: 8);
                  character.addLog("I got a manicure and pedicure at the nail salon.");
                  widget.onActivityPerformed();
                  _showMessage("Nail Grooming", "You got a complete manicure and pedicure. Your nails look sparkling clean! (-\$40)");
                },
              ),
              _buildSubActivityTile(
                title: "Professional Shave",
                emoji: "🪒",
                subtitle: "Cost: \$15 | +Looks",
                onTap: () {
                  if (character.cash < 15) {
                    _showMessage("Insufficient Funds", "A shave costs \$15.");
                    return;
                  }
                  character.changeStats(cashChange: -15, looksChange: 4, happinessChange: 2);
                  character.addLog("I got a professional hot-towel shave.");
                  widget.onActivityPerformed();
                  _showMessage("Hot Towel Shave", "You got a close, smooth shave with hot towels. Your skin is fully refreshed! (-\$15)");
                },
              ),
              _buildSubActivityTile(
                title: "Tanning Salon",
                subtitle: "Cost: \$60 | +Looks, +Happiness (Risky)",
                onTap: () {
                  if (character.cash < 60) {
                    _showMessage("Insufficient Funds", "You need \$60 for a tan session.");
                    return;
                  }
                  final random = Random();
                  final gotSunburned = random.nextInt(100) < 10; // 10% chance

                  if (gotSunburned) {
                    character.changeStats(cashChange: -60, healthChange: -10, happinessChange: -15);
                    character.addLog("I went to the tanning salon and got severely sunburned.");
                    widget.onActivityPerformed();
                    _showMessage("Sunburned!", "Oh no! The tanning bed was set too high. You got a painful red sunburn across your back! (-Health, -\$60)");
                  } else {
                    character.changeStats(cashChange: -60, looksChange: 8, happinessChange: 6);
                    character.addLog("I went to the tanning salon and got a golden bronze tan.");
                    widget.onActivityPerformed();
                    _showMessage("Tanned", "You got a smooth, golden bronze tan. You look radiant! (-\$60)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Waxing Salon",
                subtitle: "Cost: \$50 | +Looks, -Happiness",
                onTap: () {
                  if (character.cash < 50) {
                    _showMessage("Insufficient Funds", "You need \$50 for waxing.");
                    return;
                  }
                  character.changeStats(cashChange: -50, looksChange: 8, happinessChange: -2);
                  character.addLog("I got waxed at the spa.");
                  widget.onActivityPerformed();
                  _showMessage("Waxing Complete", "Ouch! It stung, but your skin is smooth as silk. (+Looks, -\$50)");
                },
              ),
            ]),
          ),

          // 4.3 Plastic Surgery
          _buildCategoryCard(
            title: "Plastic Surgery",
            emoji: "💉",
            subtitle: "Botox, face lifts, tummy tucks, and nose jobs",
            icon: Icons.face,
            color: Colors.pink,
            isLocked: age < 18,
            onTap: () {
              if (age < 18) {
                _showMessage("Locked", "You must be at least 18 to seek plastic surgery.");
                return;
              }
              final isMale = character.gender == "Male";
              _showActivityCategory("Plastic Surgery Clinic", "💉", Colors.pink, [
                _buildSubActivityTile(
                  title: "Botox Injections",
                  emoji: "💉",
                  subtitle: "Cost: \$300 | Minor looks boost",
                  onTap: () {
                    if (character.cash < 300) {
                      _showMessage("Insufficient Funds", "Botox costs \$300.");
                      return;
                    }
                    final random = Random();
                    final success = random.nextInt(100) < 80;
                    if (success) {
                      character.changeStats(cashChange: -300, looksChange: 10, happinessChange: 5);
                      character.addLog("I received Botox injections.");
                      widget.onActivityPerformed();
                      _showMessage("Botox Success", "Your skin looks smooth and wrinkle-free! (+Looks, -\$300)");
                    } else {
                      character.changeStats(cashChange: -300, looksChange: -20, happinessChange: -15);
                      character.addLog("I got a botched Botox injection.");
                      widget.onActivityPerformed();
                      _showMessage("Botox Botched!", "Oh no! Your face is completely frozen and asymmetrical! (-Looks, -\$300)");
                    }
                  },
                ),
                _buildSubActivityTile(
                  title: "Eyelid Surgery (Blepharoplasty)",
                  emoji: "👁️",
                  subtitle: "Cost: \$2,500 | Medium looks boost",
                  onTap: () {
                    if (character.cash < 2500) {
                      _showMessage("Insufficient Funds", "Eyelid surgery costs \$2,500.");
                      return;
                    }
                    final random = Random();
                    final success = random.nextInt(100) < 75;
                    if (success) {
                      character.changeStats(cashChange: -2500, looksChange: 18, happinessChange: 10);
                      character.addLog("I underwent eyelid surgery.");
                      widget.onActivityPerformed();
                      _showMessage("Surgery Success", "Your eyes look bright and youthful! (+Looks, -\$2,500)");
                    } else {
                      character.changeStats(cashChange: -2500, looksChange: -30, happinessChange: -20);
                      character.addLog("I got a botched eyelid surgery.");
                      widget.onActivityPerformed();
                      _showMessage("Surgery Botched!", "The doctor made a mistake, leaving you with permanent dry eyes and scar tissue. (-Looks, -\$2,500)");
                    }
                  },
                ),
                _buildSubActivityTile(
                  title: "Face Lift",
                  emoji: "✨",
                  subtitle: "Cost: \$6,000 | Large looks boost",
                  onTap: () {
                    if (character.cash < 6000) {
                      _showMessage("Insufficient Funds", "A face lift costs \$6,000.");
                      return;
                    }
                    final random = Random();
                    final success = random.nextInt(100) < 70;
                    if (success) {
                      character.changeStats(cashChange: -6000, looksChange: 28, happinessChange: 15);
                      character.addLog("I got a surgical face lift.");
                      widget.onActivityPerformed();
                      _showMessage("Lift Success", "You look decades younger! (+Looks, -\$6,000)");
                    } else {
                      character.changeStats(cashChange: -6000, looksChange: -40, happinessChange: -25);
                      character.addLog("I had a botched face lift.");
                      widget.onActivityPerformed();
                      _showMessage("Lift Botched!", "The surgeon pulled too hard! You look permanently windswept. (-Looks, -\$6,000)");
                    }
                  },
                ),
                _buildSubActivityTile(
                  title: "Gender Reassignment",
                  subtitle: "Cost: \$15,000 | Undergo transitioning surgery",
                  onTap: () {
                    if (character.cash < 15000) {
                      _showMessage("Insufficient Funds", "Gender reassignment costs \$15,000.");
                      return;
                    }
                    final random = Random();
                    final success = random.nextInt(100) < 85;
                    if (success) {
                      final oldGender = character.gender;
                      final nextGender = oldGender == "Male" ? "Female" : "Male";
                      setState(() {
                        character.gender = nextGender;
                      });
                      character.changeStats(cashChange: -15000, happinessChange: 35, looksChange: 5);
                      character.addLog("I underwent gender reassignment surgery from $oldGender to $nextGender.");
                      widget.onActivityPerformed();
                      _showMessage("Surgery Success", "The transition procedure was fully successful! You are now legally and physically $nextGender! (-\$15,000)");
                    } else {
                      character.changeStats(cashChange: -15000, healthChange: -20, happinessChange: -15);
                      character.addLog("I suffered complications during gender reassignment surgery.");
                      widget.onActivityPerformed();
                      _showMessage("Complications!", "The surgery was completed, but you suffered post-op infections and require extensive recovery. (-Health, -\$15000)");
                    }
                  },
                ),
                _buildSubActivityTile(
                  title: "Liposuction",
                  emoji: "🔬",
                  subtitle: "Cost: \$5,000 | Boost Looks and Health",
                  onTap: () {
                    if (character.cash < 5000) {
                      _showMessage("Insufficient Funds", "Liposuction costs \$5,000.");
                      return;
                    }
                    final random = Random();
                    final success = random.nextInt(100) < 75;
                    if (success) {
                      character.changeStats(cashChange: -5000, looksChange: 25, happinessChange: 15, healthChange: 5);
                      character.addLog("I underwent liposuction surgery.");
                      widget.onActivityPerformed();
                      _showMessage("Lipo Success", "They extracted excess body fat. You feel lean and attractive! (+Looks, -\$5,000)");
                    } else {
                      character.changeStats(cashChange: -5000, looksChange: -15, healthChange: -15);
                      character.addLog("I had a botched liposuction procedure.");
                      widget.onActivityPerformed();
                      _showMessage("Lipo Botched!", "The doctor unevenly hollowed out fat pockets, leaving skin contours dimpled. (-Looks, -Health, -\$5,000)");
                    }
                  },
                ),
                _buildSubActivityTile(
                  title: "Nose Job (Rhinoplasty)",
                  emoji: "👃",
                  subtitle: "Cost: \$4,000 | Correct nose structure",
                  onTap: () {
                    if (character.cash < 4000) {
                      _showMessage("Insufficient Funds", "A nose job costs \$4,000.");
                      return;
                    }
                    final random = Random();
                    final success = random.nextInt(100) < 75;
                    if (success) {
                      character.changeStats(cashChange: -4000, looksChange: 22, happinessChange: 15);
                      character.addLog("I got a nose job.");
                      widget.onActivityPerformed();
                      _showMessage("Rhinoplasty Success", "Your new nose shape fits your face perfectly! (+Looks, -\$4,000)");
                    } else {
                      character.changeStats(cashChange: -4000, looksChange: -30, happinessChange: -20);
                      character.addLog("I got a botched nose job.");
                      widget.onActivityPerformed();
                      _showMessage("Rhinoplasty Botched!", "The nose bridge collapsed! You look like a pug. (-Looks, -\$4,000)");
                    }
                  },
                ),
                if (isMale)
                  _buildSubActivityTile(
                    title: "Penis Enlargement Surgery",
                    subtitle: "Cost: \$8,000 | High-risk male enhancement",
                    onTap: () {
                      if (character.cash < 8000) {
                        _showMessage("Insufficient Funds", "Surgery costs \$8,000.");
                        return;
                      }
                      final random = Random();
                      final success = random.nextInt(100) < 60;
                      if (success) {
                        character.changeStats(cashChange: -8000, happinessChange: 35, looksChange: 5);
                        character.addLog("I underwent successful male enhancement surgery.");
                        widget.onActivityPerformed();
                        _showMessage("Surgery Success", "The procedure went smoothly. You feel exceptionally confident! (-\$8,000)");
                      } else {
                        character.changeStats(cashChange: -8000, healthChange: -30, happinessChange: -25);
                        character.addLog("I suffered complications from male enhancement surgery.");
                        widget.onActivityPerformed();
                        _showMessage("Surgery Botched!", "Severe tissue inflammation occurred post-op! You require emergency urology care. (-Health, -\$8,000)");
                      }
                    },
                  ),
                _buildSubActivityTile(
                  title: "Tummy Tuck (Abdominoplasty)",
                  emoji: "🏃",
                  subtitle: "Cost: \$7,000 | Flat stomach",
                  onTap: () {
                    if (character.cash < 7000) {
                      _showMessage("Insufficient Funds", "A tummy tuck costs \$7,000.");
                      return;
                    }
                    final random = Random();
                    final success = random.nextInt(100) < 75;
                    if (success) {
                      character.changeStats(cashChange: -7000, looksChange: 25, happinessChange: 15);
                      character.addLog("I underwent tummy tuck surgery.");
                      widget.onActivityPerformed();
                      _showMessage("Tuck Success", "You have a beautifully flat stomach now! (+Looks, -\$7,000)");
                    } else {
                      character.changeStats(cashChange: -7000, healthChange: -15, looksChange: -15);
                      character.addLog("I had a botched tummy tuck surgery.");
                      widget.onActivityPerformed();
                      _showMessage("Tuck Botched!", "The surgical stitches burst open, causing scarring and infection. (-Health, -Looks, -\$7,000)");
                    }
                  },
                ),
              ]);
            },
          ),

          // 4.5 Outdoor Options
          _buildCategoryCard(
            title: "Outdoor Options",
            emoji: "🌿",
            subtitle: "Hike, fish, camp, and discover wildlife",
            icon: Icons.forest,
            color: Colors.greenAccent,
            onTap: () => _showActivityCategory("Outdoor Options", "🌿", Colors.greenAccent, [
              _buildSubActivityTile(
                title: "Birdwatch",
                emoji: "🦅",
                subtitle: "Cost: Free | Search for birds",
                onTap: () {
                  final random = Random();
                  final birds = ["Bald Eagle", "Peregrine Falcon", "Golden Pheasant", "Blue Jay", "Barn Owl"];
                  final found = random.nextInt(100) < 30; // 30% find rate
                  if (found) {
                    final bird = birds[random.nextInt(birds.length)];
                    if (!character.wildlifeDiscoveries.contains(bird)) {
                      character.wildlifeDiscoveries.add(bird);
                    }
                    character.changeStats(happinessChange: 15);
                    character.addLog("I went birdwatching and discovered a rare $bird!");
                    widget.onActivityPerformed();
                    _showMessage("Rare Bird Spotted!", "Incredible! You spotted a majestic $bird and added it to your Wildlife Handbook. (+Happiness)");
                  } else {
                    character.changeStats(happinessChange: 5);
                    character.addLog("I went birdwatching but didn't see anything unusual.");
                    widget.onActivityPerformed();
                    _showMessage("Birdwatching", "You watched some pigeons and sparrows. It was peaceful. (+Happiness)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Camp",
                subtitle: "Cost: \$50 | Camp in the wilderness",
                onTap: () {
                  if (character.cash < 50) {
                    _showMessage("Insufficient Funds", "Camping gear rental is \$50.");
                    return;
                  }
                  character.changeStats(cashChange: -50, healthChange: 10, happinessChange: 15);
                  character.addLog("I went camping in the mountains.");
                  widget.onActivityPerformed();
                  _showMessage("Camping Trip", "You spent the night sleeping under the stars. (+Health, +Happiness, -\$50)");
                },
              ),
              _buildSubActivityTile(
                title: "Fish",
                subtitle: "Cost: Free | Go fishing at the lake",
                onTap: () {
                  final random = Random();
                  final fishList = ["Rainbow Trout", "Largemouth Bass", "Giant Tuna", "Salmon", "Goldfish"];
                  final caught = random.nextInt(100) < 35; // 35% catch rate
                  if (caught) {
                    final fish = fishList[random.nextInt(fishList.length)];
                    if (!character.wildlifeDiscoveries.contains(fish)) {
                      character.wildlifeDiscoveries.add(fish);
                    }
                    character.changeStats(happinessChange: 12);
                    character.addLog("I went fishing and caught a $fish.");
                    widget.onActivityPerformed();
                    _showMessage("Nice Catch!", "Awesome! You reeled in a massive $fish and added it to your Wildlife Handbook!");
                  } else {
                    character.changeStats(happinessChange: 4);
                    character.addLog("I went fishing but didn't catch anything.");
                    widget.onActivityPerformed();
                    _showMessage("Fishing", "You spent hours staring at the bobber, but got no bites. (+Happiness)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Hike",
                subtitle: "Cost: Free | Stroll through the trails",
                onTap: () {
                  character.changeStats(healthChange: 10, happinessChange: 5);
                  character.addLog("I hiked along the local nature trails.");
                  widget.onActivityPerformed();
                  _showMessage("Hiking", "You walked a scenic trail. You feel highly energized! (+Health)");
                },
              ),
              _buildSubActivityTile(
                title: "Off-Roading",
                subtitle: "Cost: Free | Requires vehicle",
                onTap: () {
                  final hasVehicle = character.assets.any((a) => a.contains("Sedan") || a.contains("Car") || a.contains("SUV"));
                  if (!hasVehicle) {
                    _showMessage("No Vehicle", "You must own a vehicle to go off-roading! Buy one from the store first.");
                    return;
                  }

                  final random = Random();
                  final hasCrashed = random.nextInt(100) < 12; // 12% crash rate

                  if (hasCrashed) {
                    // Destroy a vehicle asset
                    final vehicle = character.assets.firstWhere((a) => a.contains("Sedan") || a.contains("Car") || a.contains("SUV"));
                    setState(() {
                      character.assets.remove(vehicle);
                    });
                    character.changeStats(healthChange: -20, happinessChange: -30);
                    character.addLog("I totaled my $vehicle off-roading!");
                    widget.onActivityPerformed();
                    _showMessage("CRASH!", "Oh no! You flipped your $vehicle while climbing a steep mud hill. The car is completely totaled and you suffered bruises! (-Health, -Car)");
                  } else {
                    character.changeStats(happinessChange: 20);
                    character.addLog("I had an exciting off-road session in the mud.");
                    widget.onActivityPerformed();
                    _showMessage("Mud Run", "You drifted through mud and conquered rough trails. Pure adrenaline! (+Happiness)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Snorkel",
                subtitle: "Cost: \$100 | Swim with marine life",
                onTap: () {
                  if (character.cash < 100) {
                    _showMessage("Insufficient Funds", "Snorkeling costs \$100.");
                    return;
                  }
                  final random = Random();
                  final seaCreatures = ["Clownfish", "Sea Turtle", "Great White Shark", "Stingray", "Jellyfish"];
                  final spotted = random.nextInt(100) < 40;
                  if (spotted) {
                    final creature = seaCreatures[random.nextInt(seaCreatures.length)];
                    if (!character.wildlifeDiscoveries.contains(creature)) {
                      character.wildlifeDiscoveries.add(creature);
                    }
                    character.changeStats(cashChange: -100, happinessChange: 20);
                    character.addLog("I went snorkeling and swam with a $creature.");
                    widget.onActivityPerformed();
                    _showMessage("Snorkel Sighting!", "Wow! You swam next to a beautiful $creature and added it to your Wildlife Handbook. (-\$100)");
                  } else {
                    character.changeStats(cashChange: -100, happinessChange: 10);
                    character.addLog("I went snorkeling.");
                    widget.onActivityPerformed();
                    _showMessage("Snorkeling", "You swam around the coral reef. The water was crystal clear. (-\$100)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Spelunk",
                subtitle: "Cost: Free | Explore deep caves (Risky)",
                onTap: () {
                  final random = Random();
                  final gotInjured = random.nextInt(100) < 15; // 15% injury

                  if (gotInjured) {
                    character.changeStats(healthChange: -25, happinessChange: -15);
                    character.addLog("I fell into a fissure while spelunking and hurt my ankle.");
                    widget.onActivityPerformed();
                    _showMessage("Cave Accident", "You slipped in the dark and fell down a wet ledge, bruising your ribs! (-Health)");
                  } else {
                    final caveCreatures = ["Bat Colony", "Glow-worm Cave", "Blind Cavefish", "Giant Stalactite"];
                    final find = caveCreatures[random.nextInt(caveCreatures.length)];
                    if (!character.wildlifeDiscoveries.contains(find)) {
                      character.wildlifeDiscoveries.add(find);
                    }
                    character.changeStats(happinessChange: 25);
                    character.addLog("I went spelunking and discovered a $find.");
                    widget.onActivityPerformed();
                    _showMessage("Discovery!", "Amazing! You explored deep chambers, saw a $find, and logged it in your handbook! (+Happiness)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Off-Road Superstore",
                subtitle: "Buy a high-performance Off-road SUV (\$30,000)",
                onTap: () {
                  if (character.cash < 30000) {
                    _showMessage("Insufficient Funds", "You need \$30,000 for the Off-road SUV.");
                    return;
                  }
                  character.assets.add("Off-road SUV");
                  character.changeStats(cashChange: -30000, happinessChange: 35);
                  character.addLog("I purchased an Off-road SUV.");
                  widget.onActivityPerformed();
                  _showMessage("Vehicle Purchased", "You are now the owner of a rugged Off-road SUV! (-\$30,000)");
                },
              ),
              _buildSubActivityTile(
                title: "Wildlife Handbook",
                subtitle: "Cost: Free | View your record of discoveries",
                onTap: () {
                  final list = character.wildlifeDiscoveries;
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Wildlife Handbook", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 250,
                        child: list.isEmpty
                            ? const Center(child: Text("No discoveries made yet. Go birdwatching, fishing, snorkeling, or spelunking!", style: TextStyle(color: Colors.white30), textAlign: TextAlign.center))
                            : ListView(
                                children: list.map((item) {
                                  return ListTile(
                                    leading: const Icon(Icons.check_circle, color: Colors.greenAccent),
                                    title: Text(item, style: const TextStyle(color: Colors.white70)),
                                  );
                                }).toList(),
                              ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Close", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ]),
          ),

          // 5. Crime & Law
          _buildCategoryCard(
            title: "Crime & Law",
            emoji: "⚔️",
            subtitle: "Thefts, bank robberies, and filing lawsuits",
            icon: Icons.gavel,
            color: Colors.redAccent,
            onTap: () => _showActivityCategory("Crime & Law", "⚔️", Colors.redAccent, [
              _buildSubActivityTile(
                title: "Mischief",
                subtitle: "Vandle/egg a neighbor's house (Easy)",
                onTap: () {
                  final random = Random();
                  final isCaught = random.nextInt(100) < 15; // 15% caught

                  if (isCaught) {
                    character.changeStats(cashChange: -50, happinessChange: -15);
                    character.addLog("I was caught committing mischief and fined \$50.");
                    widget.onActivityPerformed();
                    _showMessage("Busted", "A neighbor caught you egging their car! You were fined \$50.");
                  } else {
                    character.changeStats(happinessChange: 8);
                    character.addLog("I committed mischief by egging a neighbor's house.");
                    widget.onActivityPerformed();
                    _showMessage("Mischief Managed", "You successfully egged the house and got away! (+Happiness)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Pickpocket",
                emoji: "🤏",
                subtitle: "Steal cash from a stranger (Easy)",
                onTap: () {
                  final random = Random();
                  final isCaught = random.nextInt(100) < 30; // 30% caught

                  if (isCaught) {
                    character.changeStats(cashChange: -200, happinessChange: -20);
                    character.addLog("I was caught pickpocketing a stranger and fined \$200.");
                    widget.onActivityPerformed();
                    _showMessage("Caught!", "A pedestrian grabbed your arm and called the cops! You paid a \$200 fine.");
                  } else {
                    final loot = 30 + random.nextInt(71); // $30 - $100
                    character.changeStats(cashChange: loot, happinessChange: 12);
                    character.addLog("I pickpocketed a tourist and stole \$$loot.");
                    widget.onActivityPerformed();
                    _showMessage("Got Away!", "You successfully swiped a wallet containing \$$loot!");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Shoplifting",
                subtitle: "Steal petty items from a convenience store",
                onTap: () {
                  final random = Random();
                  final isCaught = random.nextInt(100) < 35; // 35% caught

                  if (isCaught) {
                    character.changeStats(cashChange: -200, happinessChange: -20);
                    character.addLog("I was caught shoplifting and paid a \$200 fine.");
                    widget.onActivityPerformed();
                    _showMessage("Arrested", "The guard stopped you at the door! You were fined \$200.");
                  } else {
                    final loot = 50 + random.nextInt(81);
                    character.changeStats(cashChange: loot, happinessChange: 10);
                    character.addLog("I successfully shoplifted goods worth \$$loot.");
                    widget.onActivityPerformed();
                    _showMessage("Loot Stolen", "You successfully slipped out with goods worth \$$loot!");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Porch Pirate",
                subtitle: "Swipe delivered packages from doorsteps",
                onTap: () {
                  final random = Random();
                  final isCaught = random.nextInt(100) < 35;

                  if (isCaught) {
                    character.changeStats(cashChange: -300, happinessChange: -25);
                    character.addLog("I was caught swiping a porch package and fined \$30,00.");
                    widget.onActivityPerformed();
                    _showMessage("Caught on Ring!", "A home security camera caught your face! You were fined \$300.");
                  } else {
                    final items = ["Designer Shoes (Worth \$500)", "Espresso Machine (Worth \$300)", "Box of Socks (Worth \$15)"];
                    final item = items[random.nextInt(items.length)];
                    final value = item.contains("500") ? 500 : (item.contains("300") ? 300 : 15);
                    character.changeStats(cashChange: value, happinessChange: 15);
                    character.addLog("I stole a package containing $item.");
                    widget.onActivityPerformed();
                    _showMessage("Stolen Package", "You snatched a box containing: $item!");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Burglary",
                subtitle: "Break into a local home (Medium)",
                onTap: () {
                  final random = Random();
                  final isCaught = random.nextInt(100) < 50; // 50% caught

                  if (isCaught) {
                    character.changeStats(cashChange: -1000, happinessChange: -30);
                    character.addLog("I failed a house burglary and paid a \$1,000 fine.");
                    widget.onActivityPerformed();
                    _showMessage("Bust!", "The silent alarm triggered! You fled but police caught you, resulting in a \$1,000 fine.");
                  } else {
                    final loot = 1500 + random.nextInt(1501); // $1500 - $3000
                    character.changeStats(cashChange: loot, happinessChange: 20);
                    character.addLog("I burglarized a house and stole items worth \$$loot.");
                    widget.onActivityPerformed();
                    _showMessage("Burglary Success!", "You bypassed the window lock and made off with luxury goods worth \$$loot!");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Grand Theft Auto",
                emoji: "🚗",
                subtitle: "Steal a parked vehicle (Medium)",
                onTap: () {
                  if (!character.hasDriversLicense) {
                    _showMessage("No License", "You don't even know how to drive! Get a driver's license first.");
                    return;
                  }
                  final random = Random();
                  final isCaught = random.nextInt(100) < 55; // 55% caught

                  if (isCaught) {
                    character.changeStats(cashChange: -2500, happinessChange: -30);
                    character.addLog("I was arrested for grand theft auto and fined \$2,500.");
                    widget.onActivityPerformed();
                    _showMessage("Arrested!", "The car tracker was active! High-speed chase resulted in your arrest and a \$2,500 fine.");
                  } else {
                    final cars = ["Stolen Sedan", "Stolen SUV", "Stolen Sports Car"];
                    final car = cars[random.nextInt(cars.length)];
                    character.assets.add(car);
                    character.changeStats(happinessChange: 25);
                    character.addLog("I successfully hotwired and stole a $car.");
                    widget.onActivityPerformed();
                    _showMessage("Car Stolen!", "You hotwired and successfully made off with a $car! It has been added to your garage.");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Hack",
                subtitle: "Hack a crypto wallet (Medium)",
                onTap: () {
                  final random = Random();
                  final isCaught = random.nextInt(100) < 50;

                  if (isCaught) {
                    character.changeStats(cashChange: -2000, happinessChange: -20);
                    character.addLog("I was traced during a cyber hack and fined \$2,000.");
                    widget.onActivityPerformed();
                    _showMessage("Traced IP", "The cyber security firm traced your VPN. You were arrested and fined \$2,000.");
                  } else {
                    final loot = 800 + random.nextInt(3201); // $800 - $4000
                    character.changeStats(cashChange: loot, happinessChange: 20, smartsChange: 5);
                    character.addLog("I hacked a crypto server and stole \$$loot worth of Bitcoin.");
                    widget.onActivityPerformed();
                    _showMessage("Server Breached", "Access granted! You drained a hot wallet for \$$loot! (+Smarts)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Embezzle",
                subtitle: "Skim corporate funds (Requires Job)",
                onTap: () {
                  if (character.job == null) {
                    _showMessage("No Job", "You must have a job to embezzle corporate cash!");
                    return;
                  }
                  final random = Random();
                  final isCaught = random.nextInt(100) < 60; // 60% caught

                  if (isCaught) {
                    setState(() {
                      character.job = null; // Fired
                    });
                    character.changeStats(cashChange: -15000, happinessChange: -40);
                    character.addLog("I was caught embezzling funds, got fired, and fined \$15,000.");
                    widget.onActivityPerformed();
                    _showMessage("Fired & Sued", "Internal audit caught you transferring money! You are fired and fined \$15,000.");
                  } else {
                    final loot = 15000 + random.nextInt(25001); // $15000 - $40000
                    character.changeStats(cashChange: loot, happinessChange: 35);
                    character.addLog("I successfully embezzled \$$loot from my employer.");
                    widget.onActivityPerformed();
                    _showMessage("Corporate Theft", "You successfully altered the accounting ledgers and pocketed \$$loot!");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Rob a Bank",
                subtitle: "High risk, high payout (\$100,000)",
                onTap: () {
                  final random = Random();
                  final isSuccess = random.nextInt(100) < 15; // 15% success rate

                  if (isSuccess) {
                    character.changeStats(cashChange: 100000, happinessChange: 40);
                    character.addLog("I successfully robbed a bank and escaped with \$100,000 cash.");
                    widget.onActivityPerformed();
                    _showMessage("Success!", "Unbelievable! You bypassed security, grabbed the cash drawer, and escaped via a getaway car! (+\$100,000)");
                  } else {
                    character.changeStats(cashChange: -20000, happinessChange: -30, healthChange: -20);
                    character.addLog("I failed a bank robbery, got tased, and fined \$20,000.");
                    widget.onActivityPerformed();
                    _showMessage("Robbery Botched!", "The alarm triggered immediately! SWAT cornered you, tased you, and you paid \$20,000 in lawyer bail fees. (-Health, -Happiness)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Train Robbery",
                subtitle: "Extreme risk, massive payout (\$250,000)",
                onTap: () {
                  final random = Random();
                  final isSuccess = random.nextInt(100) < 10; // 10% success

                  if (isSuccess) {
                    character.changeStats(cashChange: 250000, happinessChange: 60);
                    character.addLog("I successfully robbed a freight train for \$250,000.");
                    widget.onActivityPerformed();
                    _showMessage("Wild West Legend!", "You boarded the freight train and looted the armored car, making off with \$250,000! (+\$250,000)");
                  } else {
                    character.changeStats(cashChange: -50000, happinessChange: -45, healthChange: -40);
                    character.addLog("I failed a train robbery, fell off the car, and was fined \$50,000.");
                    widget.onActivityPerformed();
                    _showMessage("Train Crash!", "You slipped off the train roof, broke several bones, and were fined \$50,000 in damages! (-Health)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Murder",
                subtitle: "Attempt to assassinate a target (Danger)",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Select Target", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      actionsAlignment: MainAxisAlignment.center,
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            final isSuccess = Random().nextInt(100) < 25; // 25%
                            if (isSuccess) {
                              character.changeStats(happinessChange: 20);
                              character.addLog("I murdered my archnemesis and got away with it.");
                              widget.onActivityPerformed();
                              _showMessage("Assassination Successful", "You pushed them off a ledge. No witnesses! (+Happiness)");
                            } else {
                              character.changeStats(cashChange: -100000, healthChange: -30, happinessChange: -40);
                              character.addLog("I failed to murder my archnemesis, got busted, and fined \$100,000.");
                              widget.onActivityPerformed();
                              _showMessage("Caught!", "They fought back and called the police! You were beaten, arrested, and fined \$100,000.");
                            }
                          },
                          child: const Text("Archnemesis", style: TextStyle(color: Colors.redAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            final isSuccess = Random().nextInt(100) < 25;
                            if (isSuccess) {
                              character.changeStats(happinessChange: 15);
                              character.addLog("I murdered a random stranger and escaped.");
                              widget.onActivityPerformed();
                              _showMessage("Stranger Slain", "You poisoned their drink. You vanished into the night.");
                            } else {
                              character.changeStats(cashChange: -100000, healthChange: -35, happinessChange: -40);
                              character.addLog("I was arrested for a botched murder and fined \$100,000.");
                              widget.onActivityPerformed();
                              _showMessage("Caught!", "Security cameras tracked you! You were fined \$100,000 and arrested. (-Health)");
                            }
                          },
                          child: const Text("Random Stranger", style: TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Hire a Hitman",
                emoji: "🔫",
                subtitle: "Cost: \$50,000 | Contract murder",
                onTap: () {
                  if (character.cash < 50000) {
                    _showMessage("Insufficient Funds", "Contracting a hitman costs \$50,000.");
                    return;
                  }
                  final random = Random();
                  final isSuccess = random.nextBool(); // 50% success

                  if (isSuccess) {
                    character.changeStats(cashChange: -50000, happinessChange: 20);
                    character.addLog("I hired a hitman who successfully eliminated my target.");
                    widget.onActivityPerformed();
                    _showMessage("Contract Completed", "The hitman confirmed the target was eliminated. (-\$50,000)");
                  } else {
                    character.changeStats(cashChange: -100000, happinessChange: -30);
                    character.addLog("My hitman turned out to be an undercover cop; I was fined \$50,000.");
                    widget.onActivityPerformed();
                    _showMessage("Undercover Sting!", "The 'hitman' was an FBI agent! You lost your \$50,000 deposit and were fined \$50,000 in court bail. (-\$100,000 total)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "File a Lawsuit",
                subtitle: "Sue a neighbor for \$10,000",
                onTap: () {
                  if (age < 18) {
                    _showMessage("Locked", "You must be 18 to file legal actions.");
                    return;
                  }
                  final random = Random();
                  final isSuccess = random.nextBool();

                  if (isSuccess) {
                    character.changeStats(cashChange: 10000, happinessChange: 20);
                    character.addLog("I sued my neighbor and won \$10,000.");
                    widget.onActivityPerformed();
                    _showMessage("Court Verdict: Win!", "The judge ruled in your favor! You were awarded \$10,000 in damages.");
                  } else {
                    character.changeStats(cashChange: -2000, happinessChange: -15);
                    character.addLog("I lost a lawsuit and paid \$2,000 in fees.");
                    widget.onActivityPerformed();
                    _showMessage("Court Verdict: Loss", "You lost the case! You were ordered to pay \$2,000 in legal expenses.");
                  }
                },
              ),
            ]),
          ),

          // 6. Licenses & Travel
          _buildCategoryCard(
            title: "Licenses & Travel",
            emoji: "🪪",
            subtitle: "Drivers license test, vacations, and emigration",
            icon: Icons.flight,
            color: Colors.cyan,
            onTap: () => _showActivityCategory("Licenses & Travel", "🪪", Colors.purpleAccent, [
              _buildSubActivityTile(
                title: "Licenses & School",
                subtitle: "Driving, Boating, Flight School, and Pilot Exams (Varies)",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Licensing & Certification", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 250,
                        child: ListView(
                          children: [
                            ListTile(
                              title: const Text("Driver's License Test", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: Free | Driving certification", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (age < 16) {
                                  _showMessage("Locked", "You must be at least 16 to take your driving test.");
                                  return;
                                }
                                if (character.hasDriversLicense) {
                                  _showMessage("Already Licensed", "You already hold a valid driver's license.");
                                  return;
                                }
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF0F0F13),
                                    title: const Text("Driver's Exam", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    content: const Text("Question: What does a flashing red traffic light mean?\n\n"
                                        "A) Speed up and cross quickly\n"
                                        "B) Stop completely, then proceed when safe\n"
                                        "C) Wait for it to turn green"),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          _showMessage("Result: Failed", "Incorrect answer. The instructor failed you.");
                                        },
                                        child: const Text("A", style: TextStyle(color: Colors.purpleAccent)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          setState(() {
                                            character.hasDriversLicense = true;
                                          });
                                          character.addLog("I passed my driver's exam and earned my license!");
                                          widget.onActivityPerformed();
                                          _showMessage("Result: Passed!", "Correct! You completed the course and earned your driver's license!");
                                        },
                                        child: const Text("B", style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          _showMessage("Result: Failed", "Incorrect answer. Failed!");
                                        },
                                        child: const Text("C", style: TextStyle(color: Colors.purpleAccent)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: const Text("Boating License Exam", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$250 | Maritime certification", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (age < 18) {
                                  _showMessage("Locked", "You must be 18 to apply for a boating license.");
                                  return;
                                }
                                if (character.assets.contains("Boating License")) {
                                  _showMessage("Already Licensed", "You already hold a boating license.");
                                  return;
                                }
                                if (character.cash < 250) {
                                  _showMessage("Insufficient Funds", "Boating exam fee is \$250.");
                                  return;
                                }
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF0F0F13),
                                    title: const Text("Boating License Exam", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    content: const Text("Question: What color is a vessel's port side running light?\n\n"
                                        "A) Green\n"
                                        "B) Red\n"
                                        "C) White"),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          character.changeStats(cashChange: -250);
                                          _showMessage("Result: Failed", "Incorrect. Port light is Red. You failed the exam!");
                                        },
                                        child: const Text("A", style: TextStyle(color: Colors.purpleAccent)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          character.assets.add("Boating License");
                                          character.changeStats(cashChange: -250, happinessChange: 20);
                                          character.addLog("I passed my boating exam and earned my Boating License.");
                                          widget.onActivityPerformed();
                                          _showMessage("Result: Passed!", "Correct! You successfully earned your Boating License. (-\$250)");
                                        },
                                        child: const Text("B", style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          character.changeStats(cashChange: -250);
                                          _showMessage("Result: Failed", "Incorrect. Failed the exam!");
                                        },
                                        child: const Text("C", style: TextStyle(color: Colors.purpleAccent)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: const Text("Flight School", style: TextStyle(color: Colors.white)),
                              subtitle: Text("Cost: \$1,000 | Log flight hours (Current: ${character.flightHours}/40h)", style: const TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (age < 18) {
                                  _showMessage("Locked", "You must be 18 to attend flight school.");
                                  return;
                                }
                                if (character.flightHours >= 40) {
                                  _showMessage("Hours Completed", "You have already logged the maximum 40 hours of flight school required.");
                                  return;
                                }
                                if (character.cash < 1000) {
                                  _showMessage("Insufficient Funds", "Flight school lessons cost \$1,000.");
                                  return;
                                }
                                setState(() {
                                  character.flightHours += 10;
                                });
                                character.changeStats(cashChange: -1000, smartsChange: 5, happinessChange: 10);
                                character.addLog("I completed 10 hours of flight instruction (Total: ${character.flightHours}h).");
                                widget.onActivityPerformed();
                                _showMessage("Lessons Logged", "You successfully completed a 10-hour flight session! (Current: ${character.flightHours}/40h, -\$1,000)");
                              },
                            ),
                            ListTile(
                              title: const Text("Pilot's License Exam", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$500 | Requires 40 hours of flight school", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (age < 18) {
                                  _showMessage("Locked", "You must be 18 to apply for a pilot's license.");
                                  return;
                                }
                                if (character.assets.contains("Pilot's License")) {
                                  _showMessage("Already Licensed", "You already hold a pilot's license.");
                                  return;
                                }
                                if (character.flightHours < 40) {
                                  _showMessage("Need More Hours", "You must log at least 40 hours of Flight School before applying (Logged: ${character.flightHours}h).");
                                  return;
                                }
                                if (character.cash < 500) {
                                  _showMessage("Insufficient Funds", "Pilot exam fee is \$500.");
                                  return;
                                }
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF0F0F13),
                                    title: const Text("Pilot's License Exam", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    content: const Text("Question: What control surface determines an airplane's pitch?\n\n"
                                        "A) Rudder\n"
                                        "B) Ailerons\n"
                                        "C) Elevator"),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          character.changeStats(cashChange: -500);
                                          _showMessage("Result: Failed", "Incorrect. Rudder controls yaw. You failed the exam!");
                                        },
                                        child: const Text("A", style: TextStyle(color: Colors.purpleAccent)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          character.changeStats(cashChange: -500);
                                          _showMessage("Result: Failed", "Incorrect. Ailerons control roll. You failed the exam!");
                                        },
                                        child: const Text("B", style: TextStyle(color: Colors.purpleAccent)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          character.assets.add("Pilot's License");
                                          character.changeStats(cashChange: -500, happinessChange: 40, smartsChange: 5);
                                          character.addLog("I passed my pilot's exam and earned my Pilot's License!");
                                          widget.onActivityPerformed();
                                          _showMessage("Result: Passed!", "Correct! You successfully passed your flight test and earned your Pilot's License! (-\$500)");
                                        },
                                        child: const Text("C", style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Vacation Options",
                subtitle: "Select Cruise, Regular Vacation, or Fantasy Getaway (Varies)",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Plan a Vacation", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 220,
                        child: ListView(
                          children: [
                            ListTile(
                              title: const Text("Regular Vacation", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$1,500 | +Happiness, +Health", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.cyan, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 1500) {
                                  _showMessage("Insufficient Funds", "Regular vacations cost \$1,500.");
                                  return;
                                }
                                character.changeStats(cashChange: -1500, happinessChange: 25, healthChange: 5);
                                character.addLog("I went on a relaxing regular vacation to a tropical beach resort.");
                                widget.onActivityPerformed();
                                _showMessage("Bon Voyage!", "You spent a week relaxing under the sun. (+Happiness, +Health, -\$1,500)");
                              },
                            ),
                            ListTile(
                              title: const Text("Cruise Ship Vacation", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$3,000 | +Happiness, +Health (Norovirus risk)", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.cyan, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 300) {
                                  _showMessage("Insufficient Funds", "Cruises cost \$3,000.");
                                  return;
                                }
                                final random = Random();
                                final gotSick = random.nextInt(100) < 8; // 8% chance to catch norovirus
                                if (gotSick) {
                                  character.changeStats(cashChange: -3000, healthChange: -20, happinessChange: -15);
                                  character.addLog("I caught norovirus on a cruise ship and spent the vacation quarantined.");
                                  widget.onActivityPerformed();
                                  _showMessage("Seasick / Norovirus!", "Oh no! Norovirus broke out on the ship. You spent the entire cruise quarantined in your cabin! (-Health, -Happiness, -\$3,000)");
                                } else {
                                  character.changeStats(cashChange: -3000, happinessChange: 40, healthChange: 10);
                                  character.addLog("I went on a luxurious ocean cruise vacation.");
                                  widget.onActivityPerformed();
                                  _showMessage("Ocean Cruise", "You cruised the open seas, enjoyed endless buffets, and visited beautiful ports! (+Happiness, +Health, -\$3,000)");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Fantasy Vacation", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$8,000 | Ultimate happiness boost", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.cyan, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 8000) {
                                  _showMessage("Insufficient Funds", "A fantasy vacation costs \$8,000.");
                                  return;
                                }
                                character.changeStats(cashChange: -8000, happinessChange: 60, healthChange: 15);
                                character.addLog("I went on an ultimate fantasy vacation package.");
                                widget.onActivityPerformed();
                                _showMessage("Dream Getaway", "You stayed at a 5-star overwater bungalow in Bora Bora, flying first-class! (+Happiness, +Health, -\$8,000)");
                              },
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel", style: TextStyle(color: Colors.cyan)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Emigrate",
                subtitle: "Cost: \$2,000 | Relocate to another country",
                onTap: () {
                  if (age < 18) {
                    _showMessage("Locked", "You must be 18 to emigrate.");
                    return;
                  }
                  if (character.cash < 2000) {
                    _showMessage("Insufficient Funds", "You need \$2,000 to cover immigration fees.");
                    return;
                  }
                  final countries = ["Japan", "Canada", "Germany", "Brazil", "Australia", "United Kingdom", "Switzerland"];
                  final selected = countries[Random().nextInt(countries.length)];

                  setState(() {
                    character.country = selected;
                  });
                  character.changeStats(cashChange: -2000, happinessChange: 15);
                  character.addLog("I emigrated to $selected.");
                  widget.onActivityPerformed();
                  _showMessage("New Life", "Your request was approved! You pack your bags and move to $selected. (-\$2,000)");
                },
              ),
            ]),
          ),

          // 7. Shopping & Assets
          _buildCategoryCard(
            title: "Shopping & Assets",
            emoji: "🛒",
            subtitle: "Purchase cars and real estate",
            icon: Icons.shopping_bag,
            color: Colors.amber,
            onTap: () => _showActivityCategory("Shopping & Assets", "🛒", Colors.amber, [
              _buildSubActivityTile(
                title: "Buy Second-hand Sedan",
                subtitle: "Cost: \$3,000 | Requires license",
                onTap: () {
                  if (!character.hasDriversLicense) {
                    _showMessage("No License", "You must have a driver's license to buy a car!");
                    return;
                  }
                  if (character.cash < 3000) {
                    _showMessage("Insufficient Funds", "You need \$3,000.");
                    return;
                  }
                  character.assets.add("Second-hand Sedan");
                  character.changeStats(cashChange: -3000, happinessChange: 15);
                  character.addLog("I bought a second-hand Sedan.");
                  widget.onActivityPerformed();
                  _showMessage("Car Purchased", "You are now the proud owner of a second-hand sedan! (-\$3,000)");
                },
              ),
              _buildSubActivityTile(
                title: "Buy Sports Car",
                subtitle: "Cost: \$25,000 | Requires license",
                onTap: () {
                  if (!character.hasDriversLicense) {
                    _showMessage("No License", "You must have a driver's license to buy a car!");
                    return;
                  }
                  if (character.cash < 25000) {
                    _showMessage("Insufficient Funds", "You need \$25,000.");
                    return;
                  }
                  character.assets.add("Sports Car");
                  character.changeStats(cashChange: -25000, happinessChange: 30, looksChange: 10);
                  character.addLog("I bought a flashy sports car.");
                  widget.onActivityPerformed();
                  _showMessage("Car Purchased", "You purchased a sleek, loud sports car! (+Looks, -\$25,000)");
                },
              ),
              _buildSubActivityTile(
                title: "Buy Cozy Apartment",
                subtitle: "Cost: \$50,000 | Real estate",
                onTap: () {
                  if (character.cash < 50000) {
                    _showMessage("Insufficient Funds", "You need \$50,000.");
                    return;
                  }
                  character.assets.add("Cozy Apartment");
                  character.changeStats(cashChange: -50000, happinessChange: 20);
                  character.addLog("I bought a cozy apartment.");
                  widget.onActivityPerformed();
                  _showMessage("Real Estate Purchased", "You bought a cozy downtown apartment! (-\$50,000)");
                },
              ),
              _buildSubActivityTile(
                title: "Buy Luxury Mansion",
                subtitle: "Cost: \$250,000 | Real estate",
                onTap: () {
                  if (character.cash < 250000) {
                    _showMessage("Insufficient Funds", "You need \$250,000.");
                    return;
                  }
                  character.assets.add("Luxury Mansion");
                  character.changeStats(cashChange: -250000, happinessChange: 40);
                  character.addLog("I bought a luxury mansion.");
                  widget.onActivityPerformed();
                  _showMessage("Real Estate Purchased", "You bought an elite luxury mansion! (-\$250,000)");
                },
              ),
            ]),
          ),

          // 7.5 Luxury Options
          _buildCategoryCard(
            title: "Luxury",
            emoji: "💎",
            subtitle: "Supercars, yachts, private islands, and secret societies",
            icon: Icons.diamond,
            color: Colors.amber,
            onTap: () => _showActivityCategory("Luxury", "💎", Colors.purpleAccent, [
              _buildSubActivityTile(
                title: "Charity Donation",
                subtitle: "Donate money to improve your public image",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Make a Donation", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      actionsAlignment: MainAxisAlignment.center,
                      actions: [
                        TextButton(
                          onPressed: () {
                            if (character.cash < 1000) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$1,000.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -1000, happinessChange: 12);
                            character.addLog("I donated \$1,000 to charity.");
                            widget.onActivityPerformed();
                            _showMessage("Donation Made", "You made a generous \$1,000 donation. You feel great! (-\$1,000)");
                          },
                          child: const Text("\$1,000", style: TextStyle(color: Colors.amber)),
                        ),
                        TextButton(
                          onPressed: () {
                            if (character.cash < 10000) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$10,000.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -10000, happinessChange: 30);
                            character.addLog("I donated \$10,000 to charity.");
                            widget.onActivityPerformed();
                            _showMessage("Donation Made", "You made a huge \$10,000 donation! The local press covered it. (-\$10,000)");
                          },
                          child: const Text("\$10,000", style: TextStyle(color: Colors.amber)),
                        ),
                        TextButton(
                          onPressed: () {
                            if (character.cash < 100000) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$100,000.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -100000, happinessChange: 65);
                            character.addLog("I donated \$100,000 to charity.");
                            widget.onActivityPerformed();
                            _showMessage("Philanthropist", "You donated \$100,000! You are now recognized as a major philanthropist. (-\$100,000)");
                          },
                          child: const Text("\$100,000", style: TextStyle(color: Colors.amber)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Luxury Spa Resort",
                subtitle: "Cost: \$1,500 | +Health, +Happiness, +Looks",
                onTap: () {
                  if (character.cash < 1500) {
                    _showMessage("Insufficient Funds", "A luxury spa package costs \$1,500.");
                    return;
                  }
                  character.changeStats(cashChange: -1500, healthChange: 20, happinessChange: 35, looksChange: 10);
                  character.addLog("I spent a week at a luxury spa resort.");
                  widget.onActivityPerformed();
                  _showMessage("Luxury Pampering", "You spent the week receiving organic treatments, sauna sessions, and mineral baths! (-\$1,500)");
                },
              ),
              _buildSubActivityTile(
                title: "Secret Societies",
                subtitle: "Cost: \$100,000 (Dues) | Attempt initiation",
                onTap: () {
                  if (character.cash < 100000) {
                    _showMessage("Insufficient Funds", "Dues require \$100,000 cash.");
                    return;
                  }
                  final random = Random();
                  final isSuccess = random.nextInt(100) < 35; // 35% success
                  if (isSuccess) {
                    character.changeStats(cashChange: -100000, smartsChange: 20, happinessChange: 30);
                    character.addLog("I paid my dues and was initiated into a secret society.");
                    widget.onActivityPerformed();
                    _showMessage("Initiated!", "You successfully answered their riddles and were initiated into the Order of the Golden Eye! (-\$100,000)");
                  } else {
                    character.changeStats(happinessChange: -15);
                    character.addLog("I was blackballed by a secret society.");
                    widget.onActivityPerformed();
                    _showMessage("Rejected", "Your entry application was blackballed. They threw you out of the mansion lodge! (-Happiness)");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "VIP Gala Event",
                subtitle: "Cost: \$5,000 | +Happiness, +Looks",
                onTap: () {
                  if (character.cash < 5000) {
                    _showMessage("Insufficient Funds", "Ticket entry is \$5,000.");
                    return;
                  }
                  character.changeStats(cashChange: -5000, happinessChange: 25, looksChange: 10);
                  character.addLog("I attended an exclusive VIP red carpet gala.");
                  widget.onActivityPerformed();
                  _showMessage("VIP Event", "You walked the red carpet and mingled with high-society elites! (-\$5,000)");
                },
              ),
              _buildSubActivityTile(
                title: "Curiosity Antique Shop",
                subtitle: "Buy rare, antique curiosities",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1E1E),
                      title: const Text("Curiosity Antique Shop", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      actionsAlignment: MainAxisAlignment.center,
                      actions: [
                        TextButton(
                          onPressed: () {
                            if (character.cash < 2000) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$2,000.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.assets.add("Ancient Greek Coin");
                            character.changeStats(cashChange: -2000, happinessChange: 15);
                            character.addLog("I bought an Ancient Greek Coin at the curiosity shop.");
                            widget.onActivityPerformed();
                            _showMessage("Item Acquired", "You bought a genuine silver Ancient Greek Coin from 400 BC! (-\$2,000)");
                          },
                          child: const Text("Greek Coin (\$2,000)", style: TextStyle(color: Colors.amberAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            if (character.cash < 8000) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$8000.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.assets.add("Fossilized Dinosaur Egg");
                            character.changeStats(cashChange: -8000, happinessChange: 25);
                            character.addLog("I bought a Fossilized Dinosaur Egg.");
                            widget.onActivityPerformed();
                            _showMessage("Item Acquired", "You bought a fossilized Hadrosaur egg from the Cretaceous era! (-\$8,000)");
                          },
                          child: const Text("Dino Egg (\$8,000)", style: TextStyle(color: Colors.amberAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            if (character.cash < 15000) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$15,000.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.assets.add("Medieval Claymore Sword");
                            character.changeStats(cashChange: -15000, happinessChange: 30);
                            character.addLog("I bought a Medieval Claymore Sword.");
                            widget.onActivityPerformed();
                            _showMessage("Item Acquired", "You bought a heavy steel Medieval Claymore sword! (-\$15,000)");
                          },
                          child: const Text("Claymore (\$15,000)", style: TextStyle(color: Colors.amberAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Island Realtor",
                subtitle: "Buy a Private Tropical Island (\$2,000,000)",
                onTap: () {
                  if (character.cash < 2000000) {
                    _showMessage("Insufficient Funds", "You need \$2,000,000 for a private island.");
                    return;
                  }
                  character.assets.add("Private Island");
                  character.changeStats(cashChange: -2000000, happinessChange: 75);
                  character.addLog("I bought a private tropical island.");
                  widget.onActivityPerformed();
                  _showMessage("Island Acquired", "Spectacular! You are now the sovereign owner of a private tropical island! (-\$2,000,000)");
                },
              ),
              _buildSubActivityTile(
                title: "Luxury Aircraft Brokerage",
                subtitle: "Buy a Private Gulfstream Jet (\$5,000,000)",
                onTap: () {
                  if (character.cash < 5000000) {
                    _showMessage("Insufficient Funds", "A private jet costs \$5,000,000.");
                    return;
                  }
                  character.assets.add("Private Jet");
                  character.changeStats(cashChange: -5000000, happinessChange: 90);
                  character.addLog("I purchased a Private Gulfstream Jet.");
                  widget.onActivityPerformed();
                  _showMessage("Jet Acquired", "Sensational! You bought a private luxury aircraft. Sky's the limit! (-\$5,000,000)");
                },
              ),
              _buildSubActivityTile(
                title: "Luxury Boat Dealership",
                subtitle: "Buy a Luxury Superyacht (\$1,200,000)",
                onTap: () {
                  if (character.cash < 1200000) {
                    _showMessage("Insufficient Funds", "A superyacht costs \$1,200,000.");
                    return;
                  }
                  character.assets.add("Superyacht");
                  character.changeStats(cashChange: -1200000, happinessChange: 55);
                  character.addLog("I purchased a luxury Superyacht.");
                  widget.onActivityPerformed();
                  _showMessage("Yacht Acquired", "Incredible! You bought a 150-foot luxury superyacht! (-\$1,200,000)");
                },
              ),
              _buildSubActivityTile(
                title: "Luxury Car Dealership",
                subtitle: "Buy an Exotic Italian Supercar (\$350,000)",
                onTap: () {
                  if (character.cash < 350000) {
                    _showMessage("Insufficient Funds", "An exotic supercar costs \$350,000.");
                    return;
                  }
                  character.assets.add("Exotic Supercar");
                  character.changeStats(cashChange: -350000, happinessChange: 45, looksChange: 20);
                  character.addLog("I bought an exotic Italian Supercar.");
                  widget.onActivityPerformed();
                  _showMessage("Supercar Acquired", "Stunning! You purchased an exotic Italian supercar! (+Looks, -\$350,000)");
                },
              ),
              _buildSubActivityTile(
                title: "Upscale Jewelers",
                subtitle: "Buy luxury gold and diamond jewelry",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1E1E),
                      title: const Text("Upscale Jewelers", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      actionsAlignment: MainAxisAlignment.center,
                      actions: [
                        TextButton(
                          onPressed: () {
                            if (character.cash < 5000) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$5,000.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.assets.add("Gold Diamond Ring");
                            character.changeStats(cashChange: -5000, looksChange: 8, happinessChange: 15);
                            character.addLog("I bought a Gold Diamond Ring from upscale jewelers.");
                            widget.onActivityPerformed();
                            _showMessage("Diamond Ring", "You bought a flawless 2-carat Gold Diamond Ring! (-\$5,000)");
                          },
                          child: const Text("Ring (\$5,000)", style: TextStyle(color: Colors.amberAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            if (character.cash < 25000) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$25,000.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.assets.add("Emerald Necklace");
                            character.changeStats(cashChange: -25000, looksChange: 12, happinessChange: 25);
                            character.addLog("I bought an Emerald Necklace.");
                            widget.onActivityPerformed();
                            _showMessage("Emerald Necklace", "You bought a sparkling solid gold Emerald Necklace! (-\$25,000)");
                          },
                          child: const Text("Necklace (\$25,000)", style: TextStyle(color: Colors.amberAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            if (character.cash < 70000) {
                              Navigator.pop(ctx);
                              _showMessage("Insufficient Funds", "You need \$70,000.");
                              return;
                            }
                            Navigator.pop(ctx);
                            character.assets.add("Luxury Swiss Watch");
                            character.changeStats(cashChange: -70000, looksChange: 15, happinessChange: 35);
                            character.addLog("I bought a Luxury Swiss Watch.");
                            widget.onActivityPerformed();
                            _showMessage("Swiss Watch", "You bought a hand-crafted Luxury Swiss Watch! (-\$70,000)");
                          },
                          child: const Text("Swiss Watch (\$70,000)", style: TextStyle(color: Colors.amberAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ]),
          ),

          // 8. Nightlife & Gamble
          _buildCategoryCard(
            title: "Nightlife & Gamble",
            emoji: "🎰",
            subtitle: "Lottery, casino blackjack, horse betting, and clubs",
            icon: Icons.casino,
            color: Colors.purpleAccent,
            isLocked: age < 18,
            onTap: () {
              if (age < 18) {
                _showMessage("Locked", "You must be 18 to gamble or visit clubs.");
                return;
              }
              _showActivityCategory("Nightlife & Gamble", "🎰", Colors.purpleAccent, [
                _buildSubActivityTile(
                  title: "Buy Lottery Ticket",
                  emoji: "🎟️",
                  subtitle: "Cost: \$5 | Win jackpot of \$250,000",
                  onTap: () {
                    if (character.cash < 5) {
                      _showMessage("Insufficient Funds", "You need \$5.");
                      return;
                    }
                    final random = Random();
                    final isWin = random.nextInt(100) < 5; // 5% win
                    if (isWin) {
                      character.changeStats(cashChange: 250000 - 5, happinessChange: 100);
                      character.addLog("I won the \$250,000 lottery jackpot!");
                      widget.onActivityPerformed();
                      _showMessage("JACKPOT!", "Congratulations! You matched the numbers and won the \$250,000 Powerball!");
                    } else {
                      character.changeStats(cashChange: -5, happinessChange: -3);
                      character.addLog("I bought a lottery ticket but lost.");
                      widget.onActivityPerformed();
                      _showMessage("No Match", "You checked the ticket... none of the numbers matched.");
                    }
                  },
                ),
              _buildSubActivityTile(
                title: "Enter Casino",
                subtitle: "Select Blackjack, Craps, Slots, and more (Varies)",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF0F0F13),
                      title: const Text("Casino Gaming Floor", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 300,
                        child: ListView(
                          children: [
                            ListTile(
                              title: const Text("Blackjack", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$500 | 50% chance to double payout", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 500) {
                                  _showMessage("Insufficient Funds", "Blackjack table minimum is \$500.");
                                  return;
                                }
                                final win = Random().nextBool();
                                if (win) {
                                  character.changeStats(cashChange: 500, happinessChange: 20);
                                  character.addLog("I won \$500 playing blackjack at the Casino.");
                                  widget.onActivityPerformed();
                                  _showMessage("Win!", "The dealer busted! You won \$500!");
                                } else {
                                  character.changeStats(cashChange: -500, happinessChange: -20);
                                  character.addLog("I lost \$500 playing blackjack at the Casino.");
                                  widget.onActivityPerformed();
                                  _showMessage("Lose", "You bust with 22. You lose your \$500 bet.");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Craps", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$200 | Roll dice: 7/11 wins double", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 200) {
                                  _showMessage("Insufficient Funds", "Craps table minimum is \$200.");
                                  return;
                                }
                                final random = Random();
                                final dice1 = random.nextInt(6) + 1;
                                final dice2 = random.nextInt(6) + 1;
                                final sum = dice1 + dice2;

                                if (sum == 7 || sum == 11) {
                                  character.changeStats(cashChange: 200, happinessChange: 25);
                                  character.addLog("I rolled a $sum in Craps and won \$200.");
                                  widget.onActivityPerformed();
                                  _showMessage("WIN!", "You rolled a $dice1 and $dice2 (Sum: $sum)! Winner winner! (+\$200)");
                                } else {
                                  character.changeStats(cashChange: -200, happinessChange: -15);
                                  character.addLog("I rolled a $sum in Craps and lost \$200.");
                                  widget.onActivityPerformed();
                                  _showMessage("Seven Out!", "You rolled a $dice1 and $dice2 (Sum: $sum). Better luck next time!");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("High Low", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$100 | Guess if card is higher/lower than 7", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 100) {
                                  _showMessage("Insufficient Funds", "You need \$100.");
                                  return;
                                }
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF0F0F13),
                                    title: const Text("High Low Card Game", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    content: const Text("The base card is a 7.\n\nWill the drawn card be higher or lower?"),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          final card = Random().nextInt(13) + 1; // 1 to 13 (except 7)
                                          final finalCard = card == 7 ? 8 : card;
                                          if (finalCard > 7) {
                                            character.changeStats(cashChange: 100, happinessChange: 15);
                                            character.addLog("I won High-Low guessing higher on card $finalCard.");
                                            widget.onActivityPerformed();
                                            _showMessage("Win!", "The card was a $finalCard! That is higher! (+\$100)");
                                          } else {
                                            character.changeStats(cashChange: -100, happinessChange: -10);
                                            character.addLog("I lost High-Low guessing higher on card $finalCard.");
                                            widget.onActivityPerformed();
                                            _showMessage("Lose", "The card was a $finalCard! That is lower. (-\$100)");
                                          }
                                        },
                                        child: const Text("Higher", style: TextStyle(color: Colors.greenAccent)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          final card = Random().nextInt(13) + 1;
                                          final finalCard = card == 7 ? 6 : card;
                                          if (finalCard < 7) {
                                            character.changeStats(cashChange: 100, happinessChange: 15);
                                            character.addLog("I won High-Low guessing lower on card $finalCard.");
                                            widget.onActivityPerformed();
                                            _showMessage("Win!", "The card was a $finalCard! That is lower! (+\$100)");
                                          } else {
                                            character.changeStats(cashChange: -100, happinessChange: -10);
                                            character.addLog("I lost High-Low guessing lower on card $finalCard.");
                                            widget.onActivityPerformed();
                                            _showMessage("Lose", "The card was a $finalCard! That is higher. (-\$100)");
                                          }
                                        },
                                        child: const Text("Lower", style: TextStyle(color: Colors.redAccent)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: const Text("Keno", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$50 | Match numbers to win big", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 50) {
                                  _showMessage("Insufficient Funds", "Keno card costs \$50.");
                                  return;
                                }
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF0F0F13),
                                    title: const Text("Select Keno Number", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    content: const Text("Select your lucky number from 1 to 10:"),
                                    actions: [3, 7, 9].map((val) {
                                      return TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          final random = Random();
                                          final drawn = [random.nextInt(10)+1, random.nextInt(10)+1, random.nextInt(10)+1];
                                          final isMatch = drawn.contains(val);

                                          if (isMatch) {
                                            character.changeStats(cashChange: 200, happinessChange: 35);
                                            character.addLog("I matched Keno number $val and won \$200.");
                                            widget.onActivityPerformed();
                                            _showMessage("Match!", "Keno draw: $drawn. Your number $val matched! You won \$200!");
                                          } else {
                                            character.changeStats(cashChange: -50, happinessChange: -5);
                                            character.addLog("I matched no Keno numbers.");
                                            widget.onActivityPerformed();
                                            _showMessage("No Match", "Keno draw: $drawn. Better luck next time!");
                                          }
                                        },
                                        child: Text("Number $val", style: const TextStyle(color: Colors.purpleAccent)),
                                      );
                                    }).toList(),
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: const Text("Roulette", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$500 | Bet color or single numbers", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 500) {
                                  _showMessage("Insufficient Funds", "Roulette table minimum is \$500.");
                                  return;
                                }
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF0F0F13),
                                    title: const Text("Place Roulette Bet", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    actionsAlignment: MainAxisAlignment.center,
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          final isRed = Random().nextInt(100) < 48; // 48% Red
                                          if (isRed) {
                                            character.changeStats(cashChange: 500, happinessChange: 20);
                                            character.addLog("I won \$500 betting Red on Roulette.");
                                            widget.onActivityPerformed();
                                            _showMessage("Win!", "The ball landed on Red 14! You won \$500!");
                                          } else {
                                            character.changeStats(cashChange: -500, happinessChange: -15);
                                            character.addLog("I lost \$500 betting Red on Roulette.");
                                            widget.onActivityPerformed();
                                            _showMessage("Lose", "The ball landed on Black 22. (-\$500)");
                                          }
                                        },
                                        child: const Text("Bet Red (1:1 Payout)", style: TextStyle(color: Colors.redAccent)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          final isMatch = Random().nextInt(37) == 7; // 1 in 37 chance
                                          if (isMatch) {
                                            character.changeStats(cashChange: 17500, happinessChange: 80);
                                            character.addLog("I hit single number 7 on Roulette and won \$17,500!");
                                            widget.onActivityPerformed();
                                            _showMessage("JACKPOT!", "Incredible! The ball landed exactly on Lucky 7! You won \$17,500! (35:1 Payout)");
                                          } else {
                                            character.changeStats(cashChange: -500, happinessChange: -20);
                                            character.addLog("I missed single number 7 on Roulette.");
                                            widget.onActivityPerformed();
                                            _showMessage("Missed", "The ball landed on 29. You lost your \$500 bet.");
                                          }
                                        },
                                        child: const Text("Bet Lucky 7 (35:1 Payout)", style: TextStyle(color: Colors.amber)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: const Text("Slots", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$20 | Match emojis for a jackpot", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 20) {
                                  _showMessage("Insufficient Funds", "You need \$20.");
                                  return;
                                }
                                final random = Random();
                                final emojis = ["🍒", "🍋", "🔔", "⭐"];
                                final e1 = emojis[random.nextInt(emojis.length)];
                                final e2 = emojis[random.nextInt(emojis.length)];
                                final e3 = emojis[random.nextInt(emojis.length)];

                                if (e1 == e2 && e2 == e3) {
                                  character.changeStats(cashChange: 1000, happinessChange: 75);
                                  character.addLog("I hit the slots jackpot [$e1 $e2 $e3] and won \$1,000.");
                                  widget.onActivityPerformed();
                                  _showMessage("JACKPOT!", "The slots aligned: [$e1 - $e2 - $e3]! You won \$1,000! (+\$1,000)");
                                } else if (e1 == e2 || e2 == e3 || e1 == e3) {
                                  character.changeStats(cashChange: 50, happinessChange: 15);
                                  character.addLog("I matched 2 symbols in slots.");
                                  widget.onActivityPerformed();
                                  _showMessage("Minor Win", "The slots aligned: [$e1 - $e2 - $e3]! You won \$50!");
                                } else {
                                  character.changeStats(cashChange: -20, happinessChange: -5);
                                  character.addLog("I lost at slots.");
                                  widget.onActivityPerformed();
                                  _showMessage("Spin Results", "The slots aligned: [$e1 - $e2 - $e3]. No win.");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Sports Betting", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$300 | Bet Favorite or Underdog", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 300) {
                                  _showMessage("Insufficient Funds", "Bet is \$300.");
                                  return;
                                }
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF0F0F13),
                                    title: const Text("Select Team", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          final isWin = Random().nextInt(100) < 70; // 70% win
                                          if (isWin) {
                                            character.changeStats(cashChange: 150, happinessChange: 15);
                                            character.addLog("I won \$150 betting on the Favorite team.");
                                            widget.onActivityPerformed();
                                            _showMessage("Win!", "The favorite team won! You earned \$150 profit. (+\$150)");
                                          } else {
                                            character.changeStats(cashChange: -300, happinessChange: -15);
                                            character.addLog("I lost \$300 betting on the Favorite team.");
                                            widget.onActivityPerformed();
                                            _showMessage("Loss", "The favorite team was upset and lost! (-\$300)");
                                          }
                                        },
                                        child: const Text("Favorite (1.5x Return)", style: TextStyle(color: Colors.greenAccent)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          final isWin = Random().nextInt(100) < 30; // 30% win
                                          if (isWin) {
                                            character.changeStats(cashChange: 600, happinessChange: 45);
                                            character.addLog("I won \$600 betting on the Underdog team!");
                                            widget.onActivityPerformed();
                                            _showMessage("Upset Win!", "Unbelievable! The underdog secured a dramatic win! You earned \$600 profit. (+\$600)");
                                          } else {
                                            character.changeStats(cashChange: -300, happinessChange: -15);
                                            character.addLog("I lost \$300 betting on the Underdog team.");
                                            widget.onActivityPerformed();
                                            _showMessage("Loss", "The underdog was crushed. (-\$300)");
                                          }
                                        },
                                        child: const Text("Underdog (3.0x Return)", style: TextStyle(color: Colors.orange)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: const Text("Texas Hold'em", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$1,000 Buy-in | Win pot of \$3,000", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 1000) {
                                  _showMessage("Insufficient Funds", "Texas Hold'em buy-in is \$1,000.");
                                  return;
                                }
                                final winChance = 35 + (character.smarts / 10); // Wins scale by smarts
                                final isWin = Random().nextInt(100) < winChance;

                                if (isWin) {
                                  character.changeStats(cashChange: 2000, happinessChange: 40);
                                  character.addLog("I won a Texas Hold'em poker tournament and earned \$2,000 profit.");
                                  widget.onActivityPerformed();
                                  _showMessage("Royal Flush! Win", "Your intelligence guided you to a master bluff! You won the pot of \$3,000 (+\$2,000 profit).");
                                } else {
                                  character.changeStats(cashChange: -1000, happinessChange: -25);
                                  character.addLog("I lost my \$1,000 buy-in in Texas Hold'em.");
                                  widget.onActivityPerformed();
                                  _showMessage("Folded / Busted", "A rival player hit a Full House on the river. You busted out. (-\$1,000)");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Three Card Shuffle", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$100 | Find the ball to win triple", style: TextStyle(color: Colors.white38, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 100) {
                                  _showMessage("Insufficient Funds", "Shuffle bet is \$100.");
                                  return;
                                }
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF0F0F13),
                                    title: const Text("Find the Ball", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    content: const Text("Choose which cup the dealer hid the ball under:"),
                                    actions: [1, 2, 3].map((cup) {
                                      return TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          final correctCup = Random().nextInt(3) + 1;
                                          if (cup == correctCup) {
                                            character.changeStats(cashChange: 200, happinessChange: 25);
                                            character.addLog("I won the Three Card Shuffle betting Cup $cup.");
                                            widget.onActivityPerformed();
                                            _showMessage("Victory!", "The ball was exactly under Cup $cup! You won triple! (+\$200 profit)");
                                          } else {
                                            character.changeStats(cashChange: -100, happinessChange: -10);
                                            character.addLog("I lost the Three Card Shuffle betting Cup $cup.");
                                            widget.onActivityPerformed();
                                            _showMessage("Empty Cup", "The ball was actually under Cup $correctCup. (-\$100)");
                                          }
                                        },
                                        child: Text("Cup $cup", style: const TextStyle(color: Colors.purpleAccent)),
                                      );
                                    }).toList(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Leave Floor", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
                _buildSubActivityTile(
                  title: "Bet on Horse Races",
                  subtitle: "Cost: \$100 | Win \$500",
                  onTap: () {
                    if (character.cash < 100) {
                      _showMessage("Insufficient Funds", "You need \$100 to place a bet.");
                      return;
                    }
                    final random = Random();
                    final win = random.nextInt(100) < 20; // 20% win rate
                    if (win) {
                      character.changeStats(cashChange: 400, happinessChange: 25);
                      character.addLog("My horse won the derby! Earned \$400 profit.");
                      widget.onActivityPerformed();
                      _showMessage("Victory!", "Your horse, 'Thunderbolt', crossed the finish line first! You won \$500 (+\$400 profit)");
                    } else {
                      character.changeStats(cashChange: -100, happinessChange: -10);
                      character.addLog("My horse lost the race.");
                      widget.onActivityPerformed();
                      _showMessage("Lost", "Your horse finished last. You lose \$100.");
                    }
                  },
                ),
                _buildSubActivityTile(
                  title: "Visit Nightclub",
                  subtitle: "Cost: \$50 | Dance and drink",
                  onTap: () {
                    if (character.cash < 50) {
                      _showMessage("Insufficient Funds", "You need \$50.");
                      return;
                    }
                    final random = Random();
                    final roll = random.nextInt(100);
                    if (roll < 15) {
                      character.changeStats(cashChange: -50, healthChange: -15, happinessChange: -10);
                      character.addLog("I went clubbing and got into a bar fight.");
                      widget.onActivityPerformed();
                      _showMessage("Bar Fight!", "Some guy bumped into you and threw a punch! You got a black eye. (-Health)");
                    } else {
                      character.changeStats(cashChange: -50, happinessChange: 20);
                      character.addLog("I spent the night dancing at a nightclub.");
                      widget.onActivityPerformed();
                      _showMessage("Night Out", "You danced all night and had a blast! (+Happiness, -\$50)");
                    }
                  },
                ),
                _buildSubActivityTile(
                  title: "Go to Movie Theater",
                  subtitle: "Cost: \$15+ | Watch a movie genre of your choice",
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E1E),
                        title: const Text("Select Movie Genre", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: SizedBox(
                          width: double.maxFinite,
                          height: 250,
                          child: ListView(
                            children: [
                              ListTile(
                                title: const Text("Comedy", style: TextStyle(color: Colors.white)),
                                subtitle: const Text("Cost: \$15 | +Happiness", style: TextStyle(color: Colors.white54, fontSize: 11)),
                                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  if (character.cash < 15) {
                                    _showMessage("Insufficient Funds", "Ticket costs \$15.");
                                    return;
                                  }
                                  character.changeStats(cashChange: -15, happinessChange: 20);
                                  character.addLog("I watched a hilarious comedy movie at the theater.");
                                  widget.onActivityPerformed();
                                  _showMessage("Cinema Comedy", "You laughed so hard your sides hurt! (+Happiness, -\$15)");
                                },
                              ),
                              ListTile(
                                title: const Text("Documentary", style: TextStyle(color: Colors.white)),
                                subtitle: const Text("Cost: \$15 | +Smarts, +Happiness", style: TextStyle(color: Colors.white54, fontSize: 11)),
                                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  if (character.cash < 15) {
                                    _showMessage("Insufficient Funds", "Ticket costs \$15.");
                                    return;
                                  }
                                  character.changeStats(cashChange: -15, smartsChange: 5, happinessChange: 15);
                                  character.addLog("I watched an educational documentary at the theater.");
                                  widget.onActivityPerformed();
                                  _showMessage("Cinema Documentary", "You learned a lot about nature and technology. (+Smarts, +Happiness, -\$15)");
                                },
                              ),
                              ListTile(
                                title: const Text("Horror", style: TextStyle(color: Colors.white)),
                                subtitle: const Text("Cost: \$15 | +Happiness, -Health", style: TextStyle(color: Colors.white54, fontSize: 11)),
                                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  if (character.cash < 15) {
                                    _showMessage("Insufficient Funds", "Ticket costs \$15.");
                                    return;
                                  }
                                  character.changeStats(cashChange: -15, healthChange: -5, happinessChange: 15);
                                  character.addLog("I watched a scary horror movie at the theater.");
                                  widget.onActivityPerformed();
                                  _showMessage("Cinema Horror", "A series of jump scares made your heart beat fast! (-Health, +Happiness, -\$15)");
                                },
                              ),
                              ListTile(
                                title: const Text("Action", style: TextStyle(color: Colors.white)),
                                subtitle: const Text("Cost: \$15 | +Happiness, +Health", style: TextStyle(color: Colors.white54, fontSize: 11)),
                                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  if (character.cash < 15) {
                                    _showMessage("Insufficient Funds", "Ticket costs \$15.");
                                    return;
                                  }
                                  character.changeStats(cashChange: -15, healthChange: 3, happinessChange: 15);
                                  character.addLog("I watched an action thriller movie at the theater.");
                                  widget.onActivityPerformed();
                                  _showMessage("Cinema Action", "All the car chases and stunts got your adrenaline pumping! (+Health, +Happiness, -\$15)");
                                },
                              ),
                              ListTile(
                                title: const Text("Romance", style: TextStyle(color: Colors.white)),
                                subtitle: const Text("Cost: \$15 | +Looks, +Happiness", style: TextStyle(color: Colors.white54, fontSize: 11)),
                                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  if (character.cash < 15) {
                                    _showMessage("Insufficient Funds", "Ticket costs \$15.");
                                    return;
                                  }
                                  character.changeStats(cashChange: -15, looksChange: 2, happinessChange: 20);
                                  character.addLog("I watched a romance film at the theater.");
                                  widget.onActivityPerformed();
                                  _showMessage("Cinema Romance", "A heartwarming love story that made you smile. (+Happiness, -\$15)");
                                },
                              ),
                              ListTile(
                                title: const Text("Mystery", style: TextStyle(color: Colors.white)),
                                subtitle: const Text("Cost: \$15 | +Smarts, +Happiness", style: TextStyle(color: Colors.white54, fontSize: 11)),
                                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  if (character.cash < 15) {
                                    _showMessage("Insufficient Funds", "Ticket costs \$15.");
                                    return;
                                  }
                                  character.changeStats(cashChange: -15, smartsChange: 3, happinessChange: 15);
                                  character.addLog("I watched a mystery whodunit movie at the theater.");
                                  widget.onActivityPerformed();
                                  _showMessage("Cinema Mystery", "You spent the whole movie trying to guess who the culprit was! (+Smarts, -\$15)");
                                },
                              ),
                              ListTile(
                                title: const Text("Adult", style: TextStyle(color: Colors.white)),
                                subtitle: const Text("Cost: \$20 | +Happiness (18+)", style: TextStyle(color: Colors.white54, fontSize: 11)),
                                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  if (age < 18) {
                                    _showMessage("Locked", "You must be 18+ to buy a ticket for this movie.");
                                    return;
                                  }
                                  if (character.cash < 20) {
                                    _showMessage("Insufficient Funds", "Ticket costs \$20.");
                                    return;
                                  }
                                  character.changeStats(cashChange: -20, happinessChange: 25);
                                  character.addLog("I watched an adult movie at the theater.");
                                  widget.onActivityPerformed();
                                  _showMessage("Cinema Adult", "You watched an adult film. (+Happiness, -\$20)");
                                },
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text("Cancel", style: TextStyle(color: Colors.purpleAccent)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ]);
            },
          ),

          // 8.5 Social Media
          _buildCategoryCard(
            title: "Social Media",
            emoji: "📱",
            subtitle: "Post on YouTube, TikTok, Instagram, and OnlyFans",
            icon: Icons.share,
            color: Colors.purpleAccent,
            isLocked: age < 13,
            onTap: () {
              if (age < 13) {
                _showMessage("Locked", "You must be at least 13 to use social media.");
                return;
              }
              _showActivityCategory("Social Media Platforms", "📱", Colors.cyan, [
                _buildSocialMediaTile(
                  name: "YouTube",
                  icon: Icons.play_arrow,
                  color: Colors.redAccent,
                  onPost: () {
                    final random = Random();
                    final viral = random.nextInt(100) < 5;
                    final troll = random.nextInt(100) < 5;
                    if (viral) {
                      final gained = 50000 + random.nextInt(50001);
                      character.followers += gained;
                      character.changeStats(happinessChange: 40);
                      character.addLog("My YouTube video went viral! Gained $gained subscribers.");
                      _showMessage("VIRAL!", "Sensational! Your latest YouTube video hit the algorithm and went viral! You gained $gained subscribers! (+Happiness)");
                    } else if (troll) {
                      final lost = 1000 + random.nextInt(2001);
                      character.followers = max(0, character.followers - lost);
                      character.changeStats(happinessChange: -15);
                      character.addLog("I was cancel-mobbed on YouTube and lost $lost subscribers.");
                      _showMessage("Comment Drama", "Ugh! Trolls brigaded your video comment section with hate, causing you to lose $lost subscribers. (-Happiness)");
                    } else {
                      final gained = 1000 + random.nextInt(4001);
                      character.followers += gained;
                      character.changeStats(happinessChange: 15);
                      character.addLog("I posted a video on YouTube.");
                      _showMessage("Video Posted", "You uploaded a vlog. It received positive feedback! Gained $gained subscribers. (+Happiness)");
                    }
                  },
                ),
                _buildSocialMediaTile(
                  name: "TikTok",
                  icon: Icons.music_note,
                  color: Colors.white,
                  onPost: () {
                    final random = Random();
                    final viral = random.nextInt(100) < 5;
                    final troll = random.nextInt(100) < 5;
                    if (viral) {
                      final gained = 80000 + random.nextInt(80001);
                      character.followers += gained;
                      character.changeStats(happinessChange: 45);
                      character.addLog("My TikTok dance video went viral! Gained $gained followers.");
                      _showMessage("VIRAL!", "Incredible! Your short dance went viral on the FYP page! You gained $gained followers! (+Happiness)");
                    } else if (troll) {
                      final lost = 2000 + random.nextInt(3001);
                      character.followers = max(0, character.followers - lost);
                      character.changeStats(happinessChange: -10);
                      character.addLog("I posted a controversial TikTok and lost $lost followers.");
                      _showMessage("Backlash", "Your recent post received backlash. You lost $lost followers. (-Happiness)");
                    } else {
                      final gained = 1500 + random.nextInt(5001);
                      character.followers += gained;
                      character.changeStats(happinessChange: 12);
                      character.addLog("I posted a short video on TikTok.");
                      _showMessage("TikTok Uploaded", "You uploaded a short comedy clip. Gained $gained followers! (+Happiness)");
                    }
                  },
                ),
                _buildSocialMediaTile(
                  name: "Instagram",
                  icon: Icons.camera_alt,
                  color: Colors.pink,
                  onPost: () {
                    final random = Random();
                    final viral = random.nextInt(100) < 5;
                    final troll = random.nextInt(100) < 5;
                    if (viral) {
                      final gained = 30000 + random.nextInt(30001);
                      character.followers += gained;
                      character.changeStats(happinessChange: 35, looksChange: 2);
                      character.addLog("My Instagram aesthetic photo went viral! Gained $gained followers.");
                      _showMessage("VIRAL!", "Awesome! Your aesthetic travel photo was featured on the explore page! You gained $gained followers!");
                    } else if (troll) {
                      final lost = 500 + random.nextInt(1001);
                      character.followers = max(0, character.followers - lost);
                      character.changeStats(happinessChange: -10);
                      character.addLog("I was roasted in Instagram comments and lost $lost followers.");
                      _showMessage("Mean Comments", "Some users roasted your outfit in the comments. You lost $lost followers. (-Happiness)");
                    } else {
                      final gained = 800 + random.nextInt(3001);
                      character.followers += gained;
                      character.changeStats(happinessChange: 15, looksChange: 1);
                      character.addLog("I posted a selfie on Instagram.");
                      _showMessage("Photo Posted", "You shared a nice selfie. Gained $gained followers! (+Happiness, +Looks)");
                    }
                  },
                ),
                _buildSocialMediaTile(
                  name: "Facebook",
                  icon: Icons.facebook,
                  color: Colors.purpleAccent,
                  onPost: () {
                    final random = Random();
                    final gained = 200 + random.nextInt(801);
                    character.followers += gained;
                    character.changeStats(happinessChange: 10);
                    character.addLog("I updated my Facebook status.");
                    widget.onActivityPerformed();
                    _showMessage("Status Updated", "You posted a status update for friends and family. Gained $gained followers. (+Happiness)");
                  },
                ),
                _buildSocialMediaTile(
                  name: "Twitter",
                  icon: Icons.alternate_email,
                  color: Colors.lightBlue,
                  onPost: () {
                    final random = Random();
                    final viral = random.nextInt(100) < 5;
                    final troll = random.nextInt(100) < 10; // More trolls on Twitter!
                    if (viral) {
                      final gained = 15000 + random.nextInt(15001);
                      character.followers += gained;
                      character.changeStats(happinessChange: 30);
                      character.addLog("My tweet went viral! Gained $gained followers.");
                      _showMessage("VIRAL!", "Boom! Your clever joke got retweeted by a major account! Gained $gained followers!");
                    } else if (troll) {
                      final lost = 1000 + random.nextInt(1501);
                      character.followers = max(0, character.followers - lost);
                      character.changeStats(happinessChange: -15);
                      character.addLog("I got into a Twitter argument and lost $lost followers.");
                      _showMessage("Twitter Beef", "You got dragged into a toxic political debate and lost $lost followers. (-Happiness)");
                    } else {
                      final gained = 300 + random.nextInt(1201);
                      character.followers += gained;
                      character.changeStats(happinessChange: 10);
                      character.addLog("I posted a tweet.");
                      _showMessage("Tweeted", "You shared your thoughts in a tweet. Gained $gained followers.");
                    }
                  },
                ),
                _buildSocialMediaTile(
                  name: "Twitch",
                  icon: Icons.videogame_asset,
                  color: Colors.purple,
                  onPost: () {
                    final random = Random();
                    final viral = random.nextInt(100) < 5;
                    if (viral) {
                      final gained = 10000 + random.nextInt(10001);
                      character.followers += gained;
                      character.changeStats(happinessChange: 35);
                      character.addLog("My Twitch stream clip was trending! Gained $gained followers.");
                      _showMessage("Trending Clip!", "A clip of your epic gaming clutch trended on Reddit! Gained $gained followers!");
                    } else {
                      final gained = 500 + random.nextInt(2001);
                      character.followers += gained;
                      character.changeStats(happinessChange: 15, smartsChange: 2);
                      character.addLog("I streamed gameplay on Twitch.");
                      _showMessage("Live Stream", "You streamed for 3 hours. Chat was highly engaging! Gained $gained followers. (+Smarts)");
                    }
                  },
                ),
                _buildSocialMediaTile(
                  name: "SoundCloud",
                  icon: Icons.cloud,
                  color: Colors.orange,
                  onPost: () {
                    final random = Random();
                    final gained = 100 + random.nextInt(901);
                    character.followers += gained;
                    character.changeStats(happinessChange: 12, smartsChange: 1);
                    character.addLog("I uploaded a track to SoundCloud.");
                    widget.onActivityPerformed();
                    _showMessage("Track Uploaded", "You uploaded a fresh beat. Gained $gained plays and followers! (+Happiness)");
                  },
                ),
                _buildSocialMediaTile(
                  name: "Podcast",
                  icon: Icons.mic,
                  color: Colors.deepOrange,
                  onPost: () {
                    final random = Random();
                    final gained = 1000 + random.nextInt(3001);
                    character.followers += gained;
                    character.changeStats(happinessChange: 15, smartsChange: 3);
                    character.addLog("I released a new podcast episode.");
                    widget.onActivityPerformed();
                    _showMessage("Episode Released", "You discussed trending news topics. Gained $gained regular listeners! (+Smarts)");
                  },
                ),
                _buildSocialMediaTile(
                  name: "OnlyFans",
                  icon: Icons.lock,
                  color: Colors.lightBlueAccent,
                  onPost: () {
                    if (age < 18) {
                      _showMessage("Locked", "You must be 18+ to register an OnlyFans account.");
                      return;
                    }
                    final random = Random();
                    final earned = 500 + (character.looks * 30) + (character.followers ~/ 100);
                    final gained = 200 + random.nextInt(801);
                    character.followers += gained;
                    character.changeStats(cashChange: earned, happinessChange: 20, looksChange: 2);
                    character.addLog("I posted exclusive content on OnlyFans and earned \$$earned.");
                    widget.onActivityPerformed();
                    _showMessage("Content Posted", "You uploaded exclusive premium photos. Subscriptions surged, earning you \$$earned cash! (+\$$earned, +Looks)");
                  },
                ),
              ]);
            },
          ),

          // 9. Special & Sci-Fi
          _buildCategoryCard(
            title: "Special & Sci-Fi",
            emoji: "✨",
            subtitle: "Vampire mode, time machine, secret agent missions, commune",
            icon: Icons.blur_on,
            color: Colors.deepPurple,
            onTap: () => _showActivityCategory("Special Modes", "✨", Colors.deepPurple, [
              _buildSubActivityTile(
                title: character.isVampire ? "Cure Vampirism" : "Vampire Mode",
                subtitle: character.isVampire ? "Return to human status" : "Become an immortal vampire",
                onTap: () {
                  setState(() {
                    character.isVampire = !character.isVampire;
                  });
                  if (character.isVampire) {
                    character.changeStats(happinessChange: 10, looksChange: 15);
                    character.addLog("I was bitten by a bat and became a vampire! My health is locked to 100.");
                    widget.onActivityPerformed();
                    _showMessage("Vampire Mode Active", "You are now a vampire! You are immortal: your Health is locked to 100% and you cannot die of old age.");
                  } else {
                    character.changeStats(happinessChange: 5, healthChange: -10);
                    character.addLog("I drank a holy cure and returned to human form.");
                    widget.onActivityPerformed();
                    _showMessage("Cured", "You took a holy cure. You are human once again.");
                  }
                },
              ),
              _buildSubActivityTile(
                title: character.inCommune ? "Leave Commune" : "Join Hippie Commune",
                subtitle: character.inCommune ? "Return to capitalistic society" : "Live for free, lock Happiness at 100%, salary becomes \$0",
                onTap: () {
                  if (age < 18) {
                    _showMessage("Locked", "You must be 18 to join a commune.");
                    return;
                  }
                  setState(() {
                    character.inCommune = !character.inCommune;
                  });
                  if (character.inCommune) {
                    if (character.cash > 100) {
                      character.cash = 100; // donate all cash
                    }
                    character.changeStats();
                    character.addLog("I joined the Sunny Fields Commune, donating all my private property.");
                    widget.onActivityPerformed();
                    _showMessage("Joined Commune", "You joined the commune! Your happiness is locked to 100%, but your job salary is now \$0 and you donated excess cash.");
                  } else {
                    character.addLog("I left the commune to rejoin society.");
                    widget.onActivityPerformed();
                    _showMessage("Left Commune", "You left the commune and returned to the real world. You must find a job to earn cash again.");
                  }
                },
              ),
              _buildSubActivityTile(
                title: "Secret Agent Mission",
                subtitle: "Cost: Free | Spy operations (Unlocks at 21)",
                onTap: () {
                  if (age < 21) {
                    _showMessage("Locked", "You must be at least 21 to join the secret service.");
                    return;
                  }
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1E1E),
                      title: const Text("Spy Mission", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: const Text("An evil syndicate has activated a missile. What is your plan?\n\n"
                          "Option A) Infiltrate their mainframe server\n"
                          "Option B) Sneak into the command silo and cut the wire"),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            final success = Random().nextBool();
                            if (success) {
                              character.changeStats(cashChange: 50000, happinessChange: 30);
                              character.addLog("Secret Mission successful! Saved the world and got \$50,000.");
                              widget.onActivityPerformed();
                              _showMessage("Mission Complete!", "Hacking successful! You disabled the launch and the agency awarded you a \$50,000 bonus!");
                            } else {
                              character.changeStats(cashChange: -5000, happinessChange: -30, healthChange: -15);
                              character.addLog("Secret Mission failed. Detained by enemy.");
                              widget.onActivityPerformed();
                              _showMessage("Mission Failed!", "Counter-spy software detected you! You were captured, tased, and spent \$5,000 in escape gear.");
                            }
                          },
                          child: const Text("Option A", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            final success = Random().nextInt(100) < 30; // 30% success
                            if (success) {
                              character.changeStats(cashChange: 100000, happinessChange: 40);
                              character.addLog("Daring silo mission successful! Earned \$100,000.");
                              widget.onActivityPerformed();
                              _showMessage("Absolute Legend!", "You cut the correct wire! You received a massive \$100,000 prize!");
                            } else {
                              character.changeStats(healthChange: -40, cashChange: -10000, happinessChange: -40);
                              character.addLog("Silo infiltration failed. Triggered alarms.");
                              widget.onActivityPerformed();
                              _showMessage("Explosive Failure!", "The alarms rang! Guards shot at you as you leaped from the silo. You suffered critical injuries and lost \$10,000 in recovery gear.");
                            }
                          },
                          child: const Text("Option B", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Enter Black Market",
                subtitle: "Cost: Varies | Illegal items, weapons, and exotic pets (Risky)",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1E1E),
                      title: const Text("Black Market Dealers", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 300,
                        child: ListView(
                          children: [
                            ListTile(
                              title: const Text("Antique Peddler", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Smuggled historic artifacts", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.redAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 12000) {
                                  _showMessage("Insufficient Funds", "You need \$12,000 for a historic artifact.");
                                  return;
                                }
                                final random = Random();
                                final isCaught = random.nextInt(100) < 15; // 15% bust

                                if (isCaught) {
                                  character.changeStats(cashChange: -5000, happinessChange: -20);
                                  character.addLog("I was busted by customs trying to buy black market antiques and fined \$5,000.");
                                  widget.onActivityPerformed();
                                  _showMessage("Busted!", "Customs police raided the exchange! You were fined \$5,000 and the antiques were seized.");
                                } else {
                                  character.assets.add("Smuggled Faberge Egg");
                                  character.changeStats(cashChange: -12000, happinessChange: 30);
                                  character.addLog("I bought a smuggled Faberge Egg from a black market peddler.");
                                  widget.onActivityPerformed();
                                  _showMessage("Deal Success!", "You acquired a smuggled Faberge Egg! It has been added to your assets. (-\$12,000)");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Arms Dealer", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Unlicensed military grade weapons", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.redAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 8000) {
                                  _showMessage("Insufficient Funds", "An assault rifle costs \$8,000.");
                                  return;
                                }
                                final random = Random();
                                final isCaught = random.nextInt(100) < 20; // 20% bust

                                if (isCaught) {
                                  character.changeStats(cashChange: -3000, happinessChange: -25);
                                  character.addLog("I was arrested buying weapons from an arms dealer and fined \$3,000.");
                                  widget.onActivityPerformed();
                                  _showMessage("Police Raid!", "The arms dealer was a police informant! You were arrested and fined \$3,000.");
                                } else {
                                  character.assets.add("Black Market Assault Rifle");
                                  character.changeStats(cashChange: -8000, happinessChange: 25);
                                  character.addLog("I bought an assault rifle from an arms dealer.");
                                  widget.onActivityPerformed();
                                  _showMessage("Deal Success!", "You bought a fully automatic assault rifle! Added to assets. (-\$8,000)");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Art Thief", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Stolen masterpiece museum paintings", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.redAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 80000) {
                                  _showMessage("Insufficient Funds", "Stolen masterpieces require \$80,000.");
                                  return;
                                }
                                final random = Random();
                                final isCaught = random.nextInt(100) < 25; // 25% bust

                                if (isCaught) {
                                  character.changeStats(cashChange: -15000, happinessChange: -30);
                                  character.addLog("I was busted buying a stolen painting and fined \$15,000.");
                                  widget.onActivityPerformed();
                                  _showMessage("FBI Bust!", "The FBI tracked the painting coordinates! You were arrested and fined \$15,000.");
                                } else {
                                  character.assets.add("Stolen Monet Painting");
                                  character.changeStats(cashChange: -80000, happinessChange: 50);
                                  character.addLog("I bought a stolen Monet painting from an art thief.");
                                  widget.onActivityPerformed();
                                  _showMessage("Deal Success!", "You acquired a stolen Monet masterpiece for your gallery! (-\$80,000)");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Jewel Fencer", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Fenced diamond jewelry at 70% off", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.redAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 18000) {
                                  _showMessage("Insufficient Funds", "Fenced ruby tiaras cost \$18,000.");
                                  return;
                                }
                                final random = Random();
                                final isCaught = random.nextInt(100) < 15;

                                if (isCaught) {
                                  character.changeStats(cashChange: -2000, happinessChange: -15);
                                  character.addLog("I was swindled by a jewel fencer and lost \$2,000.");
                                  widget.onActivityPerformed();
                                  _showMessage("Police Sting!", "Feds seized the jewelry block. You escaped but lost your deposit and were fined \$2,000.");
                                } else {
                                  character.assets.add("Fenced Ruby Tiara (Hot)");
                                  character.changeStats(cashChange: -18000, happinessChange: 40);
                                  character.addLog("I bought a fenced Ruby Tiara from a black market broker.");
                                  widget.onActivityPerformed();
                                  _showMessage("Deal Success!", "You bought a stunning, fenced ruby tiara! Added to assets. (-\$18,000)");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Street Chemist", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Performance enhancers and narcotics", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.redAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF1E1E1E),
                                    title: const Text("Street Chemist Deals", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    actionsAlignment: MainAxisAlignment.center,
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          if (character.cash < 500) {
                                            Navigator.pop(subCtx);
                                            _showMessage("Insufficient Funds", "Enhancers cost \$500.");
                                            return;
                                          }
                                          Navigator.pop(subCtx);
                                          character.changeStats(cashChange: -500, healthChange: 25, looksChange: 15);
                                          character.addLog("I consumed illegal chemical performance enhancers.");
                                          widget.onActivityPerformed();
                                          _showMessage("Substance Consumed", "You drank the performance solution. You feel like a superhero! (+Health, +Looks, -\$500)");
                                        },
                                        child: const Text("Enhancers (\$500)", style: TextStyle(color: Colors.greenAccent)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          if (character.cash < 100) {
                                            Navigator.pop(subCtx);
                                            _showMessage("Insufficient Funds", "Narcotics cost \$100.");
                                            return;
                                          }
                                          Navigator.pop(subCtx);
                                          final overdose = Random().nextInt(100) < 20;
                                          if (overdose) {
                                            character.changeStats(cashChange: -100, healthChange: -40, happinessChange: -25);
                                            character.addLog("I took illegal narcotics and overdosed.");
                                            widget.onActivityPerformed();
                                            _showMessage("Overdose!", "You suffered a severe chemical overdose! You had to be rushed to the clinic. (-Health, -Happiness)");
                                          } else {
                                            character.changeStats(cashChange: -100, happinessChange: 45, healthChange: -5);
                                            character.addLog("I consumed street narcotics.");
                                            widget.onActivityPerformed();
                                            _showMessage("Euphoria!", "You experienced an intense chemical trip! (+Happiness, -\$100)");
                                          }
                                        },
                                        child: const Text("Street Drug (\$100)", style: TextStyle(color: Colors.redAccent)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: const Text("Wildlife Smuggler", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Illegal and highly dangerous exotic animals", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.redAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 25000) {
                                  _showMessage("Insufficient Funds", "Illegal cats cost \$25,000.");
                                  return;
                                }
                                final random = Random();
                                final isCaught = random.nextInt(100) < 30; // 30% bust

                                if (isCaught) {
                                  character.changeStats(cashChange: -10000, happinessChange: -30);
                                  character.addLog("I was arrested attempting to smuggle a black panther and fined \$10,000.");
                                  widget.onActivityPerformed();
                                  _showMessage("Police Arrest!", "Wildlife protection rangers busted the warehouse! You were fined \$10,000.");
                                } else {
                                  character.pets.add("Smuggled Black Panther");
                                  character.changeStats(cashChange: -25000, happinessChange: 60);
                                  character.addLog("I bought a smuggled Black Panther from a wildlife dealer.");
                                  widget.onActivityPerformed();
                                  _showMessage("Deal Success!", "Incredible! You acquired a wild Black Panther as your pet. Keep it secret! (-\$25,000)");
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Leave", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Time Machine",
                subtitle: "Cost: \$10,000 | Revert life by 1 year!",
                onTap: () {
                  if (character.cash < 10000) {
                    _showMessage("Insufficient Funds", "Rewinding time is expensive! You need \$10,000.");
                    return;
                  }
                  if (widget.onTimeMachineUsed == null) {
                    _showMessage("Error", "Time Machine is unavailable in this state.");
                    return;
                  }
                  character.changeStats(cashChange: -10000);
                  Navigator.pop(context); // close modal sheet
                  Navigator.pop(context); // close ActivitiesScreen
                  widget.onTimeMachineUsed!();
                },
              ),
            ]),
          ),

          // 10. Emergency & Identity
          _buildCategoryCard(
            title: "Emergency & Identity",
            emoji: "🆘",
            subtitle: "Doctor, Rehab, Will, Surrogacy, and Surrender",
            icon: Icons.badge,
            color: Colors.purpleAccent,
            onTap: () => _showActivityCategory("Emergency & Identity", "🆘", Colors.redAccent, [
              _buildSubActivityTile(
                title: "Visit Doctor",
                subtitle: "Select General, Psychiatrist, or Witch Doctor (Varies)",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1E1E),
                      title: const Text("Medical Services", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 300,
                        child: ListView(
                          children: [
                            ListTile(
                              title: const Text("General Practitioner", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$100 | Cures illnesses, +Health", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 100) {
                                  _showMessage("Insufficient Funds", "General practitioner costs \$100.");
                                  return;
                                }
                                character.changeStats(cashChange: -100, healthChange: 30, happinessChange: 10);
                                character.addLog("I visited a general practitioner doctor for a checkup.");
                                widget.onActivityPerformed();
                                _showMessage("Doctor Visit", "The doctor treated your ailments! (+Health, -\$100)");
                              },
                            ),
                            ListTile(
                              title: const Text("Alternative Doctor", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$150 | Herbal & acupuncture checkup", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 150) {
                                  _showMessage("Insufficient Funds", "Alternative treatment costs \$150.");
                                  return;
                                }
                                character.changeStats(cashChange: -150, healthChange: 15, happinessChange: 15);
                                character.addLog("I visited an alternative medicine doctor.");
                                widget.onActivityPerformed();
                                _showMessage("Alternative Treatment", "You had a relaxing acupuncture session. (+Health, +Happiness, -\$150)");
                              },
                            ),
                            ListTile(
                              title: const Text("Donate Blood", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: Free | +Happiness, -Health", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                character.changeStats(healthChange: -5, happinessChange: 10);
                                character.addLog("I donated blood at the local clinic.");
                                widget.onActivityPerformed();
                                _showMessage("Blood Donated", "You donated a pint of blood. Thanks for saving lives! (+Happiness)");
                              },
                            ),
                            ListTile(
                              title: const Text("Donate Plasma", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: Free | Earn \$200 | -Health, +Happiness", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                character.changeStats(cashChange: 200, healthChange: -10, happinessChange: 5);
                                character.addLog("I donated blood plasma for cash.");
                                widget.onActivityPerformed();
                                _showMessage("Plasma Donated", "You donated blood plasma. They handed you \$200 cash! (+\$200)");
                              },
                            ),
                            ListTile(
                              title: const Text("Emergency Room", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$500 | Critical damage cure, ++Health", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 500) {
                                  _showMessage("Insufficient Funds", "Emergency treatment costs \$500.");
                                  return;
                                }
                                character.changeStats(cashChange: -500, healthChange: 50, happinessChange: 10);
                                character.addLog("I rushed to the emergency room for urgent treatment.");
                                widget.onActivityPerformed();
                                _showMessage("ER Treatment", "Emergency room staff stabilized you and bandaged your wounds! (++Health, -\$500)");
                              },
                            ),
                            ListTile(
                              title: const Text("Optometrist", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$120 | Check eye health", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 120) {
                                  _showMessage("Insufficient Funds", "Optometrist visit costs \$120.");
                                  return;
                                }
                                character.changeStats(cashChange: -120, smartsChange: 3, looksChange: 3);
                                character.addLog("I visited the optometrist and got my vision checked.");
                                widget.onActivityPerformed();
                                _showMessage("Optometrist", "The doctor prescribed cool glasses. Your vision is 20/20! (-\$120)");
                              },
                            ),
                            ListTile(
                              title: const Text("Psychiatrist", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$250 | Mental health checkup, +Happiness", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 250) {
                                  _showMessage("Insufficient Funds", "Psychiatrist costs \$250.");
                                  return;
                                }
                                character.changeStats(cashChange: -250, happinessChange: 25, smartsChange: 5);
                                character.addLog("I visited a psychiatrist for therapy.");
                                widget.onActivityPerformed();
                                _showMessage("Psychotherapy Session", "You discussed your feelings and stress. You feel much lighter! (+Happiness, -\$250)");
                              },
                            ),
                            ListTile(
                              title: const Text("Witch Doctor", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$20 | High-risk voodoo healing", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 20) {
                                  _showMessage("Insufficient Funds", "Witch doctor fee is \$20.");
                                  return;
                                }
                                final random = Random();
                                final isCured = random.nextBool(); // 50/50

                                if (isCured) {
                                  character.changeStats(cashChange: -20, healthChange: 50, happinessChange: 30);
                                  character.addLog("I was cured by a voodoo witch doctor.");
                                  widget.onActivityPerformed();
                                  _showMessage("Healed!", "The witch doctor cast a healing spell and fed you a swamp concoction. You feel amazing! (-\$20)");
                                } else {
                                  character.changeStats(cashChange: -20, healthChange: -60, happinessChange: -30);
                                  character.addLog("I was cursed by a voodoo witch doctor and fell critically ill.");
                                  widget.onActivityPerformed();
                                  _showMessage("Cursed!", "The witch doctor chanted a curse! You broke out in painful green hives. Health slashed! (-Health, -\$20)");
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Addiction Rehab",
                subtitle: "Select Alcoholics Anonymous, Hypnotherapy, or Rehab (Varies)",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1E1E),
                      title: const Text("Addiction Recovery Services", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 220,
                        child: ListView(
                          children: [
                            ListTile(
                              title: const Text("Alcoholics Anonymous (AA)", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: Free | Support group meetings", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                final success = Random().nextInt(100) < 60;
                                if (success) {
                                  character.changeStats(happinessChange: 15, healthChange: 5);
                                  character.addLog("I attended an AA meeting and felt encouraged in my sobriety.");
                                  widget.onActivityPerformed();
                                  _showMessage("AA Meeting", "You attended a local support group. Hearing others share gave you hope! (+Happiness, +Health)");
                                } else {
                                  character.changeStats(happinessChange: 2);
                                  character.addLog("I attended an AA meeting but didn't find it helpful.");
                                  widget.onActivityPerformed();
                                  _showMessage("AA Meeting", "You sat in the back of the meeting. You didn't connect with the shares today.");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Hypnotherapy", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$200 | Behavior modification therapy", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 200) {
                                  _showMessage("Insufficient Funds", "Hypnotherapy costs \$200.");
                                  return;
                                }
                                final success = Random().nextInt(100) < 70;
                                if (success) {
                                  character.changeStats(cashChange: -200, happinessChange: 20, healthChange: 10);
                                  character.addLog("I underwent a hypnotherapy session to cure my addiction.");
                                  widget.onActivityPerformed();
                                  _showMessage("Therapy Success", "The therapist successfully guided you into a trance, calming your cravings. (+Happiness, +Health, -\$200)");
                                } else {
                                  character.changeStats(cashChange: -200, happinessChange: -10);
                                  character.addLog("I underwent hypnotherapy but was unable to be hypnotized.");
                                  widget.onActivityPerformed();
                                  _showMessage("Therapy Failed", "You were unable to enter a suggestible state. You feel frustrated. (-\$200)");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Rehab Center", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$1,000 | Inpatient clinical treatment", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 1000) {
                                  _showMessage("Insufficient Funds", "Rehab costs \$1,000.");
                                  return;
                                }
                                final success = Random().nextInt(100) < 90;
                                if (success) {
                                  character.changeStats(cashChange: -1000, happinessChange: 25, healthChange: 25);
                                  character.addLog("I spent a month at a professional inpatient rehab center.");
                                  widget.onActivityPerformed();
                                  _showMessage("Rehab Graduated", "You completed a month-long inpatient program! You feel fully detoxed and healthy! (+Happiness, +Health, -\$1,000)");
                                } else {
                                  character.changeStats(cashChange: -1000, happinessChange: -15, healthChange: 5);
                                  character.addLog("I attended a rehab center but checked out early.");
                                  widget.onActivityPerformed();
                                  _showMessage("Rehab Failed", "You checked out of the clinic early after getting into an argument with a nurse. (-\$1,000)");
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Identity Options",
                subtitle: "Declare Gender, change Name, or declare Sexuality (Varies)",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1E1E),
                      title: const Text("Identity Settings", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 220,
                        child: ListView(
                          children: [
                            ListTile(
                              title: const Text("Declare Gender", style: TextStyle(color: Colors.white)),
                              subtitle: Text("Current: ${character.gender}", style: const TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF1E1E1E),
                                    title: const Text("Declare Gender Identity", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    actions: ["Male", "Female", "Non-binary"].map((g) {
                                      return TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          setState(() {
                                            character.gender = g;
                                          });
                                          character.addLog("I declared my gender identity as $g.");
                                          widget.onActivityPerformed();
                                          _showMessage("Gender Identity", "You declared your gender identity as $g.");
                                        },
                                        child: Text(g, style: const TextStyle(color: Colors.purpleAccent)),
                                      );
                                    }).toList(),
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: const Text("Legal Name Change", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$500 | Legally change your name", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 500) {
                                  _showMessage("Insufficient Funds", "Name change costs \$500.");
                                  return;
                                }
                                final nameController = TextEditingController(text: character.name);
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF1E1E1E),
                                    title: const Text("Enter New Name", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    content: TextField(
                                      controller: nameController,
                                      style: const TextStyle(color: Colors.white),
                                      decoration: const InputDecoration(
                                        hintText: "First Last",
                                        hintStyle: TextStyle(color: Colors.white30),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(subCtx),
                                        child: const Text("Cancel", style: TextStyle(color: Colors.redAccent)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          if (nameController.text.trim().isEmpty) return;
                                          Navigator.pop(subCtx);
                                          setState(() {
                                            character.name = nameController.text.trim();
                                          });
                                          character.changeStats(cashChange: -500);
                                          character.addLog("I officially changed my name to ${character.name}.");
                                          widget.onActivityPerformed();
                                          _showMessage("Name Changed", "Your name is legally changed to ${character.name}!");
                                        },
                                        child: const Text("Save", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: const Text("Declare Sexuality", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Declare your sexual orientation", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFF1E1E1E),
                                    title: const Text("Declare Sexual Orientation", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    actions: ["Straight", "Gay", "Bisexual"].map((s) {
                                      return TextButton(
                                        onPressed: () {
                                          Navigator.pop(subCtx);
                                          character.changeStats(happinessChange: 10);
                                          character.addLog("I declared my sexual orientation as $s.");
                                          widget.onActivityPerformed();
                                          _showMessage("Orientation", "You declared your sexual orientation as $s.");
                                        },
                                        child: Text(s, style: const TextStyle(color: Colors.purpleAccent)),
                                      );
                                    }).toList(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Fertility Clinic",
                subtitle: "Select IVF, Surrogacy, Donation, or Sterilization (Varies)",
                onTap: () {
                  if (age < 18) {
                    _showMessage("Locked", "You must be 18 to pursue fertility procedures.");
                    return;
                  }
                  final isMale = character.gender == "Male";
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1E1E),
                      title: const Text("Fertility Clinic", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: SizedBox(
                        width: double.maxFinite,
                        height: 250,
                        child: ListView(
                          children: [
                            ListTile(
                              title: Text(isMale ? "Donate Sperm" : "Donate Eggs", style: const TextStyle(color: Colors.white)),
                              subtitle: Text(isMale ? "Cost: Free | Earn \$150" : "Cost: Free | Earn \$500", style: const TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (isMale) {
                                  character.changeStats(cashChange: 150, healthChange: -2, happinessChange: 5);
                                  character.addLog("I donated sperm at the fertility clinic.");
                                  widget.onActivityPerformed();
                                  _showMessage("Sperm Donated", "You donated sperm and were compensated \$150! (+\$150)");
                                } else {
                                  character.changeStats(cashChange: 500, healthChange: -8, happinessChange: 5);
                                  character.addLog("I donated eggs at the fertility clinic.");
                                  widget.onActivityPerformed();
                                  _showMessage("Eggs Donated", "You completed an egg donation cycle and were compensated \$500! (+\$500)");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("IVF Treatment", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$15,000 | 50% success rate", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 15000) {
                                  _showMessage("Insufficient Funds", "IVF costs \$15,000.");
                                  return;
                                }
                                final success = Random().nextBool();
                                if (success) {
                                  final names = ["Leo", "Mia", "Ruby", "Toby", "Zoe", "Sam"];
                                  final baby = names[Random().nextInt(names.length)];
                                  character.pets.add("$baby (Child)");
                                  character.changeStats(cashChange: -15000, happinessChange: 40);
                                  character.addLog("I welcomed a baby named $baby via IVF.");
                                  widget.onActivityPerformed();
                                  _showMessage("Congratulations!", "The IVF procedure was successful! You welcomed a beautiful baby named $baby! (-\$15,000)");
                                } else {
                                  character.changeStats(cashChange: -15000, happinessChange: -15);
                                  character.addLog("I underwent IVF treatments but they failed.");
                                  widget.onActivityPerformed();
                                  _showMessage("Failed Treatment", "Unfortunately, the IVF cycle did not result in a pregnancy. (-\$15,000)");
                                }
                              },
                            ),
                            ListTile(
                              title: const Text("Hire a Surrogate", style: TextStyle(color: Colors.white)),
                              subtitle: const Text("Cost: \$35,000 | 80% success rate", style: TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (character.cash < 35000) {
                                  _showMessage("Insufficient Funds", "Surrogacy costs \$35,000.");
                                  return;
                                }
                                final success = Random().nextInt(100) < 80;
                                if (success) {
                                  final names = ["Oliver", "Amelia", "Lucas", "Lily", "Ethan", "Emma"];
                                  final baby = names[Random().nextInt(names.length)];
                                  character.pets.add("$baby (Child)");
                                  character.changeStats(cashChange: -35000, happinessChange: 45);
                                  character.addLog("I welcomed a baby named $baby via surrogacy.");
                                  widget.onActivityPerformed();
                                  _showMessage("Congratulations!", "The surrogate carrier successfully gave birth to a beautiful baby named $baby! (-\$35,000)");
                                } else {
                                  character.changeStats(cashChange: -35000, happinessChange: -20);
                                  character.addLog("My surrogacy contract failed to yield a pregnancy.");
                                  widget.onActivityPerformed();
                                  _showMessage("Failed Contract", "Unfortunately, the embryo transfer was unsuccessful. (-\$35,000)");
                                }
                              },
                            ),
                            ListTile(
                              title: Text(isMale ? "Vasectomy" : "Tubal Ligation", style: const TextStyle(color: Colors.white)),
                              subtitle: Text(isMale ? "Cost: \$500 | Sterilization" : "Cost: \$800 | Sterilization", style: const TextStyle(color: Colors.white54, fontSize: 11)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                              onTap: () {
                                Navigator.pop(ctx);
                                if (isMale) {
                                  if (character.cash < 500) {
                                    _showMessage("Insufficient Funds", "Vasectomy costs \$500.");
                                    return;
                                  }
                                  character.changeStats(cashChange: -500, happinessChange: 10);
                                  character.addLog("I underwent a sterilization procedure (vasectomy).");
                                  widget.onActivityPerformed();
                                  _showMessage("Procedure Complete", "You successfully underwent a vasectomy. (-\$500)");
                                } else {
                                  if (character.cash < 800) {
                                    _showMessage("Insufficient Funds", "Tubal ligation costs \$800.");
                                    return;
                                  }
                                  character.changeStats(cashChange: -800, happinessChange: 10);
                                  character.addLog("I underwent a sterilization procedure (tubal ligation).");
                                  widget.onActivityPerformed();
                                  _showMessage("Procedure Complete", "You successfully underwent a tubal ligation procedure. (-\$800)");
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Draft Will & Testament",
                subtitle: "Cost: \$100 | Choose who inherits your wealth",
                onTap: () {
                  if (character.cash < 100) {
                    _showMessage("Insufficient Funds", "You need \$100.");
                    return;
                  }
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1E1E),
                      title: const Text("Select Heir", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: const Text("Who will receive your assets upon your death?"),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -100);
                            character.addLog("I updated my will to leave everything to Charity.");
                            widget.onActivityPerformed();
                            _showMessage("Will Updated", "Your heir is set to: Charity.");
                          },
                          child: const Text("Charity", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            character.changeStats(cashChange: -100);
                            character.addLog("I updated my will to leave everything to my Spouse.");
                            widget.onActivityPerformed();
                            _showMessage("Will Updated", "Your heir is set to: Spouse.");
                          },
                          child: const Text("Spouse", style: TextStyle(color: Colors.purpleAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _buildSubActivityTile(
                title: "Surrender",
                emoji: "🏳️",
                subtitle: "Cost: Free | End this life immediately",
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF1E1E1E),
                      title: const Text("Surrender?", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      content: const Text("Are you absolutely sure you want to end this life? This action is permanent (unless you use the Time Machine afterwards)."),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx); // close dialog
                            Navigator.pop(context); // close ActivitiesScreen
                            character.die("surrender");
                            widget.onActivityPerformed();
                          },
                          child: const Text("Yes, Surrender", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard({
    required String title,
    String emoji = "🎯",
    required String subtitle,
    required IconData icon,
    required Color color,
    bool isLocked = false,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF1E1E26),
      margin: const EdgeInsets.only(bottom: 12.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.0),
        side: BorderSide(color: isLocked ? Colors.white10 : color.withValues(alpha: 0.15), width: 1.0),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isLocked ? Colors.white10 : color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: isLocked
                ? const Icon(Icons.lock, color: Colors.white30, size: 20)
                : Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isLocked ? Colors.white30 : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: isLocked ? Colors.white24 : Colors.white60,
            fontSize: 11.5,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: isLocked ? Colors.white24 : color.withValues(alpha: 0.6),
          size: 13.0,
        ),
        onTap: isLocked ? null : onTap,
      ),
    );
  }

  Widget _buildSubActivityTile({
    required String title,
    String emoji = "▸",
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF1E1E26),
      margin: const EdgeInsets.only(bottom: 9.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
        side: const BorderSide(color: Colors.white10, width: 0.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.purpleAccent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 19))),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 11.5)),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 12),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSocialMediaTile({
    required String name,
    required IconData icon,
    required Color color,
    required VoidCallback onPost,
  }) {
    return Card(
      color: const Color(0xFF1E1E26),
      margin: const EdgeInsets.only(bottom: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
        side: const BorderSide(color: Colors.white10, width: 0.5),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(name, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: const Text("Post / Stream to gain followers", style: TextStyle(color: Colors.white60, fontSize: 11)),
        trailing: Icon(Icons.arrow_forward_ios, color: color.withValues(alpha: 0.6), size: 12),
        onTap: onPost,
      ),
    );
  }
}
