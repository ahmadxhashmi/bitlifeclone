import 'dart:math';
import 'package:flutter/material.dart';
import '../models/character.dart';
import '../models/relationship.dart';

class RelationshipsScreen extends StatefulWidget {
  final Character character;
  final VoidCallback onRelationshipAction;

  const RelationshipsScreen({
    super.key,
    required this.character,
    required this.onRelationshipAction,
  });

  @override
  State<RelationshipsScreen> createState() => _RelationshipsScreenState();
}

class _RelationshipsScreenState extends State<RelationshipsScreen> {
  void _showMessage(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E26),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(message, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK", style: TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _interact(Relationship rel) {
    final isLover = rel.type == "Lover" || rel.type == "Spouse";
    final isParent = rel.type == "Parent";
    final isFriend = rel.type == "Friend";
    final isEx = rel.type == "Ex";
    final isLate = rel.isDeceased;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E26),
        title: Column(
          children: [
            Text(rel.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              "${rel.gender} | Age ${rel.age} | ${rel.isDeceased ? 'Deceased' : rel.type}",
              style: TextStyle(color: rel.isDeceased ? Colors.red : Colors.black54, fontSize: 13),
            ),
            if (!rel.isDeceased) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text("Rel: ", style: TextStyle(color: Colors.white30, fontSize: 12)),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: rel.relationshipLevel / 100,
                        minHeight: 8,
                        backgroundColor: Colors.white10,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          rel.relationshipLevel > 50 ? Colors.green : Colors.redAccent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text("${rel.relationshipLevel}%", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              if (isLate) ...[
                ListTile(
                  leading: const Icon(Icons.church, color: Colors.white38),
                  title: const Text("Mourn", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Visit grave to pay respects", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.character.changeStats(happinessChange: 8);
                    widget.character.addLog("I visited the grave of my ${rel.type.toLowerCase()} ${rel.name} to pay my respects.");
                    widget.onRelationshipAction();
                    _showMessage("Mourned", "You placed flowers at the resting place of ${rel.name}. You feel at peace. (+Happiness)");
                  },
                ),
              ] else if (isEx) ...[
                ListTile(
                  leading: const Icon(Icons.message, color: Colors.cyan),
                  title: const Text("Send Text Message", style: TextStyle(color: Colors.black)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextBool();
                    if (success) {
                      rel.relationshipLevel = min(100, rel.relationshipLevel + 6);
                      widget.character.changeStats(happinessChange: 5);
                      widget.character.addLog("I texted my ex ${rel.name} and they responded warmly.");
                      widget.onRelationshipAction();
                      _showMessage("Response", "${rel.name} replied: 'Hey! Hope you are doing well.' (+Relationship)");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 8);
                      widget.character.changeStats(happinessChange: -5);
                      widget.character.addLog("I texted my ex ${rel.name} and they told me to leave them alone.");
                      widget.onRelationshipAction();
                      _showMessage("Rejected", "${rel.name} replied: 'Stop texting me. I've moved on.' (-Relationship)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.pink),
                  title: const Text("Get Back Together", style: TextStyle(color: Colors.black)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (widget.character.relationshipStatus != null) {
                      _showMessage("Error", "You are already dating someone! Break up first.");
                      return;
                    }
                    final success = rel.relationshipLevel > 60 && Random().nextInt(100) < 45;
                    if (success) {
                      rel.type = "Lover";
                      widget.character.relationshipStatus = "Dating ${rel.name}";
                      widget.character.changeStats(happinessChange: 35);
                      widget.character.addLog("I reconciled and got back together with my ex ${rel.name}.");
                      widget.onRelationshipAction();
                      _showMessage("Reconciled!", "${rel.name} agreed to give relationship another try! You are dating again!");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 15);
                      widget.character.changeStats(happinessChange: -10);
                      widget.character.addLog("I asked my ex ${rel.name} to get back together but they refused.");
                      widget.onRelationshipAction();
                      _showMessage("Refused", "${rel.name} laughed and declined your offer to get back together. (-Happiness)");
                    }
                  },
                ),
              ] else if (isParent) ...[
                ListTile(
                  leading: const Icon(Icons.edit, color: Colors.blue),
                  title: const Text("Edits", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Rename your parent", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final nameController = TextEditingController(text: rel.name);
                    showDialog(
                      context: context,
                      builder: (subCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E26),
                        title: const Text("Rename Parent", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: TextField(
                          controller: nameController,
                          style: const TextStyle(color: Colors.black),
                          decoration: const InputDecoration(
                            hintText: "Enter new name",
                            hintStyle: TextStyle(color: Colors.white30),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(subCtx),
                            child: const Text("Cancel", style: TextStyle(color: Colors.red)),
                          ),
                          TextButton(
                            onPressed: () {
                              if (nameController.text.trim().isEmpty) return;
                              Navigator.pop(subCtx);
                              final oldName = rel.name;
                              setState(() {
                                rel.name = nameController.text.trim();
                              });
                              widget.character.addLog("I legally renamed my parent $oldName to ${rel.name}.");
                              widget.onRelationshipAction();
                              _showMessage("Renamed", "Parent's name successfully changed to ${rel.name}!");
                            },
                            child: const Text("Save", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.monetization_on, color: Colors.green),
                  title: const Text("Ask for Money", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Request cash support", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < (rel.relationshipLevel - 10);
                    if (success) {
                      final amt = 20 + random.nextInt(81);
                      widget.character.changeStats(cashChange: amt);
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 2);
                      widget.character.addLog("I asked my parent ${rel.name} for money and received \$$amt.");
                      widget.onRelationshipAction();
                      _showMessage("Success!", "They handed you \$$amt cash. (+\$$amt)");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 6);
                      widget.character.addLog("I asked my parent ${rel.name} for money but they refused.");
                      widget.onRelationshipAction();
                      _showMessage("Refused", "They lectured you and refused to give you any money.");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.thumb_up, color: Colors.orange),
                  title: const Text("Compliments", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Say something nice", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < 90;
                    if (success) {
                      rel.relationshipLevel = min(100, rel.relationshipLevel + 8);
                      widget.character.changeStats(happinessChange: 5);
                      widget.character.addLog("I complimented my parent ${rel.name}.");
                      widget.onRelationshipAction();
                      _showMessage("Nice!", "You told them they look great. They appreciated the compliment! (+Relationship)");
                    } else {
                      widget.character.addLog("I complimented my parent ${rel.name} but they found it awkward.");
                      widget.onRelationshipAction();
                      _showMessage("Awkward", "They stared at you suspiciously and asked what favor you were about to ask for.");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.forum, color: Colors.blue),
                  title: const Text("Conversation", style: TextStyle(color: Colors.black)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < 80;
                    final topics = ["politics", "movies", "life choices", "aliens", "hobbies", "cryptocurrency", "family history"];
                    final topic = topics[random.nextInt(topics.length)];
                    
                    if (success) {
                      final inc = 4 + random.nextInt(6);
                      rel.relationshipLevel = min(100, rel.relationshipLevel + inc);
                      widget.character.changeStats(happinessChange: 5);
                      widget.character.addLog("I had a deep conversation with my parent ${rel.name} about $topic.");
                      widget.onRelationshipAction();
                      _showMessage("Good Talk", "You had a great conversation with ${rel.name} about $topic! (+Relationship)");
                    } else {
                      final dec = 6 + random.nextInt(7);
                      rel.relationshipLevel = max(0, rel.relationshipLevel - dec);
                      widget.character.changeStats(happinessChange: -5);
                      widget.character.addLog("I had a heated argument with my parent ${rel.name} about $topic.");
                      widget.onRelationshipAction();
                      _showMessage("Argument!", "You had a massive disagreement with ${rel.name} over $topic. (-Relationship)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.handshake, color: Colors.teal),
                  title: const Text("Deal", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Attempt to strike a deal", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < 70;
                    if (success) {
                      rel.relationshipLevel = min(100, rel.relationshipLevel + 10);
                      widget.character.changeStats(happinessChange: 5);
                      widget.character.addLog("I struck a deal with my parent ${rel.name}.");
                      widget.onRelationshipAction();
                      _showMessage("Deal Agreed!", "You proposed a deal to wash the dishes in exchange for extra tv time. They agreed! (+Relationship)");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 5);
                      widget.character.addLog("My parent ${rel.name} rejected my proposal for a deal.");
                      widget.onRelationshipAction();
                      _showMessage("Rejected", "They shut down your proposal immediately. (-Relationship)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.card_giftcard, color: Colors.amber),
                  title: const Text("Give a Gift", style: TextStyle(color: Colors.black)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (giftCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E26),
                        title: const Text("Select Gift Value", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        actionsAlignment: MainAxisAlignment.center,
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 20) {
                                _showMessage("Insufficient Funds", "You need \$20.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -20);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 6);
                              widget.character.addLog("I bought my parent ${rel.name} a small gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a cheap novelty mug. They smiled. (-\$20)");
                            },
                            child: const Text("Novelty Mug (\$20)", style: TextStyle(color: Colors.amber)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 200) {
                                _showMessage("Insufficient Funds", "You need \$200.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -200);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 16);
                              widget.character.addLog("I bought my parent ${rel.name} a fine gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a nice designer perfume. They loved it! (-\$200)");
                            },
                            child: const Text("Perfume (\$200)", style: TextStyle(color: Colors.amber)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 1000) {
                                _showMessage("Insufficient Funds", "You need \$1,000.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -1000);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 35);
                              widget.character.addLog("I bought my parent ${rel.name} an expensive gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a gold diamond necklace. They are absolutely thrilled! (-\$1,000)");
                            },
                            child: const Text("Gold Necklace (\$1,000)", style: TextStyle(color: Colors.amber)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.payments, color: Colors.lightGreen),
                  title: const Text("Give Money", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Gift cash to your parent", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (giftCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E26),
                        title: const Text("Select Cash Gift", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        actionsAlignment: MainAxisAlignment.center,
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 50) {
                                _showMessage("Insufficient Funds", "You need \$50.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -50);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 8);
                              widget.character.addLog("I gave my parent ${rel.name} \$50 cash.");
                              widget.onRelationshipAction();
                              _showMessage("Cash Gifted", "You gave them \$50. They thanked you warmly. (-\$50)");
                            },
                            child: const Text("\$50", style: TextStyle(color: Colors.green)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 500) {
                                _showMessage("Insufficient Funds", "You need \$500.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -500);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 20);
                              widget.character.addLog("I gave my parent ${rel.name} \$500 cash.");
                              widget.onRelationshipAction();
                              _showMessage("Cash Gifted", "You gave them \$500. They are deeply touched! (-\$500)");
                            },
                            child: const Text("\$500", style: TextStyle(color: Colors.green)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 5000) {
                                _showMessage("Insufficient Funds", "You need \$5,000.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -5000);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 45);
                              widget.character.addLog("I gave my parent ${rel.name} \$5,000 cash.");
                              widget.onRelationshipAction();
                              _showMessage("Cash Gifted", "Wow! You gifted them \$5,000. They shed tears of joy! (-\$5,000)");
                            },
                            child: const Text("\$5,000", style: TextStyle(color: Colors.green)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.mood_bad, color: Colors.red),
                  title: const Text("Insult", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Mock or verbally attack them", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final gotSlapped = random.nextInt(100) < 20; // 20% slap chance
                    rel.relationshipLevel = max(0, rel.relationshipLevel - 20);
                    widget.character.addLog("I insulted my parent ${rel.name}.");
                    
                    if (gotSlapped) {
                      widget.character.changeStats(healthChange: -5, happinessChange: -10);
                      widget.onRelationshipAction();
                      _showMessage("SLAPPED!", "You insulted them, and they immediately slapped you across the face! (-Health, -Happiness)");
                    } else {
                      widget.character.changeStats(happinessChange: 5);
                      widget.onRelationshipAction();
                      _showMessage("Rebellious Insult", "You yelled an insult at them. They look extremely hurt and angry. (+Happiness, -Relationship)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.movie, color: Colors.blue),
                  title: const Text("Movie Theater", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Take them to watch a movie (\$30)", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (widget.character.cash < 30) {
                      _showMessage("Insufficient Funds", "Tickets cost \$30.");
                      return;
                    }
                    widget.character.changeStats(cashChange: -30, happinessChange: 10);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + 15);
                    widget.character.addLog("I took my parent ${rel.name} to the movie theater.");
                    widget.onRelationshipAction();
                    _showMessage("Cinema Outing", "You watched a comedy movie together. You both had a great time! (+Relationship, +Happiness, -\$30)");
                  },
                ),
                ListTile(
                  enabled: false,
                  leading: const Icon(Icons.all_out, color: Colors.white38),
                  title: const Text("Recruit for Cult (Upcoming Feature)", style: TextStyle(color: Colors.white30)),
                  subtitle: const Text("Try to induct them into your commune (Locked)", style: TextStyle(color: Colors.white10, fontSize: 11)),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.people, color: Colors.green),
                  title: const Text("Spend Time", style: TextStyle(color: Colors.black)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final increase = 6 + Random().nextInt(11);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + increase);
                    widget.character.changeStats(happinessChange: 10);
                    widget.character.addLog("I spent time with my parent ${rel.name}.");
                    widget.onRelationshipAction();
                    _showMessage("Spent Time", "You spent quality time hanging out with ${rel.name}. (+Relationship, +Happiness)");
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.visibility, color: Colors.blue),
                  title: const Text("Spy", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Secretly track their activities", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < 60;
                    if (success) {
                      final secrets = [
                        "eating chocolate ice cream straight from the tub at 2 AM in the closet",
                        "singing and dancing to 80s disco music with a broomstick",
                        "practicing magic tricks in front of the mirror",
                        "scrolling through photos of tropical islands and sighing"
                      ];
                      final secret = secrets[random.nextInt(secrets.length)];
                      widget.character.changeStats(happinessChange: 10, smartsChange: 3);
                      widget.character.addLog("I spied on my parent ${rel.name} and found out they were $secret.");
                      widget.onRelationshipAction();
                      _showMessage("Secret Discovered!", "You successfully spied and caught them $secret! (+Smarts, +Happiness)");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 15);
                      widget.character.changeStats(happinessChange: -10);
                      widget.character.addLog("I was caught spying on my parent ${rel.name}.");
                      widget.onRelationshipAction();
                      _showMessage("CAUGHT SPYING!", "Your parent turned around and caught you hiding behind the curtains! They are furious! (-Relationship, -Happiness)");
                    }
                  },
                ),
              ] else if (isLover) ...[
                ListTile(
                  leading: const Icon(Icons.edit, color: Colors.blue),
                  title: const Text("Edit", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Rename your partner", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final nameController = TextEditingController(text: rel.name);
                    showDialog(
                      context: context,
                      builder: (subCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E26),
                        title: const Text("Rename Partner", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: TextField(
                          controller: nameController,
                          style: const TextStyle(color: Colors.black),
                          decoration: const InputDecoration(
                            hintText: "Enter new name",
                            hintStyle: TextStyle(color: Colors.white30),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(subCtx),
                            child: const Text("Cancel", style: TextStyle(color: Colors.red)),
                          ),
                          TextButton(
                            onPressed: () {
                              if (nameController.text.trim().isEmpty) return;
                              Navigator.pop(subCtx);
                              final oldName = rel.name;
                              setState(() {
                                rel.name = nameController.text.trim();
                              });
                              widget.character.addLog("I legally renamed my partner $oldName to ${rel.name}.");
                              widget.onRelationshipAction();
                              _showMessage("Renamed", "Partner's name successfully changed to ${rel.name}!");
                            },
                            child: const Text("Save", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.monetization_on, color: Colors.green),
                  title: const Text("Ask for Money", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Request cash support", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < (rel.relationshipLevel - 15);
                    if (success) {
                      final amt = 10 + random.nextInt(71);
                      widget.character.changeStats(cashChange: amt);
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 2);
                      widget.character.addLog("I asked my partner ${rel.name} for money and received \$$amt.");
                      widget.onRelationshipAction();
                      _showMessage("Success!", "They handed you \$$amt cash. (+\$$amt)");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 5);
                      widget.character.addLog("I asked my partner ${rel.name} for money but they refused.");
                      widget.onRelationshipAction();
                      _showMessage("Refused", "They told you to get a job or manage your cash better.");
                    }
                  },
                ),
                ListTile(
                  leading: Icon(
                    rel.isOnBirthControl ? Icons.shield : Icons.shield_outlined,
                    color: rel.isOnBirthControl ? Colors.green : Colors.black45,
                  ),
                  title: const Text("Birth Control", style: TextStyle(color: Colors.black)),
                  subtitle: Text(
                    "Status: ${rel.isOnBirthControl ? 'ON (0% pregnancy rate)' : 'OFF (15% pregnancy rate)'}",
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      rel.isOnBirthControl = !rel.isOnBirthControl;
                    });
                    widget.character.addLog("I talked with my partner ${rel.name} and birth control is now ${rel.isOnBirthControl ? 'active' : 'inactive'}.");
                    widget.onRelationshipAction();
                    _showMessage(
                      "Birth Control Toggled",
                      "Birth control is now toggled to ${rel.isOnBirthControl ? 'ON' : 'OFF'} for your relationship.",
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.heart_broken, color: Colors.red),
                  title: const Text("Break Up", style: TextStyle(color: Colors.red)),
                  subtitle: const Text("End the relationship", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (buCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E26),
                        title: const Text("Confirm Break Up", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: Text("Are you sure you want to end your relationship with ${rel.name}?", style: const TextStyle(color: Colors.white70)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(buCtx),
                            child: const Text("Cancel", style: TextStyle(color: Colors.black45)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(buCtx);
                              rel.type = "Ex";
                              widget.character.relationshipStatus = null;
                              widget.character.changeStats(happinessChange: -25);
                              widget.character.addLog("I broke up with my partner ${rel.name}.");
                              widget.onRelationshipAction();
                              _showMessage("Broken Up", "You officially ended things with ${rel.name}. (-Happiness)");
                            },
                            child: const Text("Break Up", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.star, color: Colors.amber),
                  title: const Text("Celebrate Anniversary", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Plan a special date (\$150)", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (widget.character.cash < 150) {
                      _showMessage("Insufficient Funds", "You need \$150 to celebrate.");
                      return;
                    }
                    widget.character.changeStats(cashChange: -150, happinessChange: 20);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + 20);
                    widget.character.addLog("I celebrated my anniversary with my partner ${rel.name}.");
                    widget.onRelationshipAction();
                    _showMessage("Happy Anniversary!", "You had a romantic dinner and toasted to your love! (+Relationship, +Happiness, -\$150)");
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.thumb_up, color: Colors.orange),
                  title: const Text("Compliment", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Say something sweet", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + 8);
                    widget.character.changeStats(happinessChange: 5);
                    widget.character.addLog("I complimented my partner ${rel.name}.");
                    widget.onRelationshipAction();
                    _showMessage("Complimented", "You told them they make your heart skip a beat. They blushed! (+Relationship)");
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.forum, color: Colors.blue),
                  title: const Text("Conversation", style: TextStyle(color: Colors.black)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < 80;
                    final topics = ["politics", "movies", "life choices", "aliens", "hobbies", "cryptocurrency"];
                    final topic = topics[random.nextInt(topics.length)];
                    
                    if (success) {
                      final inc = 4 + random.nextInt(6);
                      rel.relationshipLevel = min(100, rel.relationshipLevel + inc);
                      widget.character.changeStats(happinessChange: 5);
                      widget.character.addLog("I had a deep conversation with my partner ${rel.name} about $topic.");
                      widget.onRelationshipAction();
                      _showMessage("Good Talk", "You had a great conversation with ${rel.name} about $topic! (+Relationship)");
                    } else {
                      final dec = 6 + random.nextInt(7);
                      rel.relationshipLevel = max(0, rel.relationshipLevel - dec);
                      widget.character.changeStats(happinessChange: -5);
                      widget.character.addLog("I had a heated argument with my partner ${rel.name} about $topic.");
                      widget.onRelationshipAction();
                      _showMessage("Argument!", "You had a massive disagreement with ${rel.name} over $topic. (-Relationship)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.support_agent, color: Colors.teal),
                  title: const Text("Counseling", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Attend relationship therapy (\$250)", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (widget.character.cash < 250) {
                      _showMessage("Insufficient Funds", "Counseling costs \$250.");
                      return;
                    }
                    widget.character.changeStats(cashChange: -250);
                    final success = Random().nextInt(100) < 75;
                    if (success) {
                      rel.relationshipLevel = min(100, rel.relationshipLevel + 25);
                      widget.character.addLog("We attended relationship counseling with my partner ${rel.name}.");
                      widget.onRelationshipAction();
                      _showMessage("Counseling Success", "The counselor helped you resolve some lingering issues. (+Relationship)");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 15);
                      widget.character.changeStats(happinessChange: -10);
                      widget.character.addLog("Counseling session backfired with my partner ${rel.name}.");
                      widget.onRelationshipAction();
                      _showMessage("Backfired", "The session triggered a heated argument right in front of the therapist! (-Relationship, -Happiness)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.handshake, color: Colors.lightGreen),
                  title: const Text("Deal", style: TextStyle(color: Colors.black)),
                  subtitle: const Text("Make a compromise", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + 8);
                    widget.character.addLog("I made a chore sharing deal with my partner ${rel.name}.");
                    widget.onRelationshipAction();
                    _showMessage("Deal Struck", "You agreed to take care of laundry if they cook. A fair trade! (+Relationship)");
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.church, color: Colors.pink),
                  title: Text(rel.type == "Spouse" ? "Already Married" : "Elope", style: const TextStyle(color: Colors.black)),
                  subtitle: const Text("Get married immediately (\$500)", style: TextStyle(color: Colors.black45, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (rel.type == "Spouse") {
                      _showMessage("Status", "You are already married to ${rel.name}!");
                      return;
                    }
                    if (widget.character.cash < 500) {
                      _showMessage("Insufficient Funds", "Chapel fees cost \$500.");
                      return;
                    }
                    if (rel.relationshipLevel < 60) {
                      _showMessage("Rejected", "They refuse to elope with you because your relationship level is too low.");
                      return;
                    }
                    widget.character.changeStats(cashChange: -500, happinessChange: 40);
                    rel.type = "Spouse";
                    widget.character.relationshipStatus = "Married to ${rel.name}";
                    widget.character.addLog("I eloped and married my partner ${rel.name} in a quick ceremony.");
                    widget.onRelationshipAction();
                    _showMessage("JUST MARRIED!", "You ran away to a local chapel and got married! You are now officially spouses! (-\$500)");
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.card_giftcard, color: Colors.amberAccent),
                  title: const Text("Give a Gift", style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (giftCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E26),
                        title: const Text("Select Gift Value", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        actionsAlignment: MainAxisAlignment.center,
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 20) {
                                _showMessage("Insufficient Funds", "You need \$20.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -20);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 6);
                              widget.character.addLog("I bought my partner ${rel.name} a small gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a cheap novelty mug. They smiled. (-\$20)");
                            },
                            child: const Text("Novelty Mug (\$20)", style: TextStyle(color: Colors.amber)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 200) {
                                _showMessage("Insufficient Funds", "You need \$200.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -200);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 16);
                              widget.character.addLog("I bought my partner ${rel.name} a fine gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a nice designer perfume/cologne. They loved it! (-\$200)");
                            },
                            child: const Text("Perfume (\$200)", style: TextStyle(color: Colors.amber)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 1000) {
                                _showMessage("Insufficient Funds", "You need \$1,000.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -1000);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 35);
                              widget.character.addLog("I bought my partner ${rel.name} an expensive gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a gold diamond necklace. They are absolutely thrilled! (-\$1,000)");
                            },
                            child: const Text("Gold Necklace (\$1,000)", style: TextStyle(color: Colors.amber)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.payments, color: Colors.lightGreenAccent),
                  title: const Text("Give Money", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Gift cash to your partner", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (giftCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E1E),
                        title: const Text("Select Cash Gift", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        actionsAlignment: MainAxisAlignment.center,
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 100) {
                                _showMessage("Insufficient Funds", "You need \$100.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -100);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 8);
                              widget.character.addLog("I gave my partner ${rel.name} \$100 cash.");
                              widget.onRelationshipAction();
                              _showMessage("Cash Gifted", "You gave them \$100. They thanked you warmly. (-\$100)");
                            },
                            child: const Text("\$100", style: TextStyle(color: Colors.greenAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 1000) {
                                _showMessage("Insufficient Funds", "You need \$1,000.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -1000);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 20);
                              widget.character.addLog("I gave my partner ${rel.name} \$1,000 cash.");
                              widget.onRelationshipAction();
                              _showMessage("Cash Gifted", "You gave them \$1,000. They are deeply touched! (-\$1,000)");
                            },
                            child: const Text("\$1,000", style: TextStyle(color: Colors.greenAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 5000) {
                                _showMessage("Insufficient Funds", "You need \$5,000.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -5000);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 45);
                              widget.character.addLog("I gave my partner ${rel.name} \$5,000 cash.");
                              widget.onRelationshipAction();
                              _showMessage("Cash Gifted", "Wow! You gifted them \$5,000. They are extremely grateful! (-\$5,000)");
                            },
                            child: const Text("\$5,000", style: TextStyle(color: Colors.greenAccent)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.mood_bad, color: Colors.redAccent),
                  title: const Text("Insult", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Mock or verbally attack them", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    rel.relationshipLevel = max(0, rel.relationshipLevel - 20);
                    widget.character.addLog("I insulted my partner ${rel.name}.");
                    
                    if (rel.relationshipLevel == 0 && Random().nextBool()) {
                      rel.type = "Ex";
                      widget.character.relationshipStatus = null;
                      widget.character.changeStats(happinessChange: -30);
                      widget.character.addLog("My partner ${rel.name} broke up with me immediately after the insult.");
                      widget.onRelationshipAction();
                      _showMessage("DUMPED!", "You insulted them, and because your relationship was so bad, they packed their bags and broke up with you immediately!");
                    } else {
                      widget.character.changeStats(happinessChange: -10);
                      widget.onRelationshipAction();
                      _showMessage("Insult Yelled", "You threw a harsh comment at them. They look devastated and furious. (-Relationship, -Happiness)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.pinkAccent),
                  title: const Text("Make Love", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Share intimacy", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final success = rel.relationshipLevel > 40;
                    if (success) {
                      rel.relationshipLevel = min(100, rel.relationshipLevel + 10);
                      widget.character.changeStats(happinessChange: 15);
                      widget.character.addLog("I made love to my partner ${rel.name}.");
                      widget.onRelationshipAction();

                      final isPregnant = !rel.isOnBirthControl && Random().nextInt(100) < 15;
                      if (isPregnant) {
                        final names = ["Oliver", "Amelia", "Lucas", "Lily", "Ethan", "Emma", "Leo", "Mia"];
                        final baby = names[Random().nextInt(names.length)];
                        widget.character.pets.add("$baby (Child)");
                        widget.character.changeStats(happinessChange: 40);
                        widget.character.addLog("We welcomed a baby boy/girl named $baby into the world!");
                        widget.onRelationshipAction();
                        _showMessage("Pregnancy!", "Wow! The hook up resulted in a pregnancy! You welcomed a beautiful baby named $baby! (+Happiness)");
                      } else {
                        _showMessage("Intimacy", "You shared an intimate and romantic evening together. (+Relationship, +Happiness)");
                      }
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 10);
                      widget.character.addLog("I tried to get intimate with ${rel.name} but they turned me down.");
                      widget.onRelationshipAction();
                      _showMessage("Rejected", "They turned you down, claiming they aren't in the mood. (-Relationship)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.movie, color: Colors.blueAccent),
                  title: const Text("Movie Theater", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Take them on a movie date (\$30)", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (widget.character.cash < 30) {
                      _showMessage("Insufficient Funds", "Tickets cost \$30.");
                      return;
                    }
                    widget.character.changeStats(cashChange: -30, happinessChange: 12);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + 15);
                    widget.character.addLog("I took my partner ${rel.name} to the movies.");
                    widget.onRelationshipAction();
                    _showMessage("Cinema Date", "You watched an exciting action film together. It was a lovely date! (+Relationship, +Happiness, -\$30)");
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.ring_volume, color: Colors.purpleAccent),
                  title: Text(rel.type == "Spouse" ? "Already Married" : "Propose", style: const TextStyle(color: Colors.white)),
                  subtitle: const Text("Buy ring & propose marriage (\$5,000)", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (rel.type == "Spouse") {
                      _showMessage("Status", "You are already married to ${rel.name}!");
                      return;
                    }
                    showDialog(
                      context: context,
                      builder: (propCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E26),
                        title: const Text("Propose Marriage", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: const Text("Would you like to buy a flawless engagement ring for \$5,000 and propose?", style: TextStyle(color: Colors.white70)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(propCtx),
                            child: const Text("Cancel", style: TextStyle(color: Colors.red)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(propCtx);
                              if (widget.character.cash < 5000) {
                                _showMessage("Insufficient Funds", "An engagement ring costs \$5,000.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -5000);
                              final isSuccess = rel.relationshipLevel > 70 && Random().nextInt(100) < 65;
                              if (isSuccess) {
                                rel.type = "Spouse";
                                widget.character.relationshipStatus = "Married to ${rel.name}";
                                widget.character.changeStats(happinessChange: 45);
                                widget.character.addLog("I proposed to ${rel.name} and they accepted! We are now married.");
                                widget.onRelationshipAction();
                                _showMessage("SHE/HE SAID YES!", "Congratulations! You put the ring on their finger and they accepted! You are officially married! (-\$5,000)");
                              } else {
                                rel.relationshipLevel = max(0, rel.relationshipLevel - 30);
                                widget.character.addLog("I proposed to ${rel.name} but they rejected my proposal.");
                                widget.onRelationshipAction();
                                _showMessage("Proposal Rejected", "Oh no! They said they aren't ready for marriage yet and threw the box back at you. (-Relationship, -\$5,000)");
                              }
                            },
                            child: const Text("Buy & Propose", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  enabled: false,
                  leading: const Icon(Icons.all_out, color: Colors.white38),
                  title: const Text("Recruit for Cult (Upcoming Feature)", style: TextStyle(color: Colors.white30)),
                  subtitle: const Text("Try to induct them into your commune (Locked)", style: TextStyle(color: Colors.white24, fontSize: 11)),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.people, color: Colors.greenAccent),
                  title: const Text("Spend Time", style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final increase = 5 + Random().nextInt(11);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + increase);
                    widget.character.changeStats(happinessChange: 8);
                    widget.character.addLog("I spent time with my partner ${rel.name}.");
                    widget.onRelationshipAction();
                    _showMessage("Spent Time", "You spent quality time hanging out with ${rel.name}. (+Relationship, +Happiness)");
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.visibility, color: Colors.purpleAccent),
                  title: const Text("Spy", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Secretly track their activities", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < 60;
                    if (success) {
                      final secrets = [
                        "secretly watching trash reality TV shows they pretend to hate",
                        "researching online for a surprise birthday gift for you",
                        "eating midnight snacks under the blanket",
                        "googling funny meme videos to cheer you up"
                      ];
                      final secret = secrets[random.nextInt(secrets.length)];
                      widget.character.changeStats(happinessChange: 10, smartsChange: 3);
                      widget.character.addLog("I spied on my partner ${rel.name} and found out they were $secret.");
                      widget.onRelationshipAction();
                      _showMessage("Secret Discovered!", "You successfully spied and caught them $secret! (+Smarts, +Happiness)");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 25);
                      widget.character.changeStats(happinessChange: -10);
                      widget.character.addLog("I was caught spying on my partner ${rel.name}.");
                      widget.onRelationshipAction();
                      _showMessage("CAUGHT SPYING!", "Your partner caught you scrolling through their phone/following them! They are furious and feel betrayed! (-Relationship, -Happiness)");
                    }
                  },
                ),
              ] else if (isFriend) ...[
                ListTile(
                  leading: const Icon(Icons.people, color: Colors.greenAccent),
                  title: const Text("Spend Time", style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final increase = 5 + Random().nextInt(11);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + increase);
                    widget.character.changeStats(happinessChange: 8);
                    widget.character.addLog("I spent time with my friend ${rel.name}.");
                    widget.onRelationshipAction();
                    _showMessage("Spent Time", "You spent quality time hanging out with ${rel.name}. (+Relationship, +Happiness)");
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.forum, color: Colors.blueAccent),
                  title: const Text("Conversation", style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < 80;
                    final topics = ["politics", "movies", "life choices", "aliens", "hobbies", "cryptocurrency"];
                    final topic = topics[random.nextInt(topics.length)];
                    
                    if (success) {
                      final inc = 4 + random.nextInt(6);
                      rel.relationshipLevel = min(100, rel.relationshipLevel + inc);
                      widget.character.changeStats(happinessChange: 5);
                      widget.character.addLog("I had a deep conversation with my friend ${rel.name} about $topic.");
                      widget.onRelationshipAction();
                      _showMessage("Good Talk", "You had a great conversation with ${rel.name} about $topic! (+Relationship)");
                    } else {
                      final dec = 6 + random.nextInt(7);
                      rel.relationshipLevel = max(0, rel.relationshipLevel - dec);
                      widget.character.changeStats(happinessChange: -5);
                      widget.character.addLog("I had a heated argument with my friend ${rel.name} about $topic.");
                      widget.onRelationshipAction();
                      _showMessage("Argument!", "You had a massive disagreement with ${rel.name} over $topic. (-Relationship)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.card_giftcard, color: Colors.amberAccent),
                  title: const Text("Give a Gift", style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (giftCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E1E),
                        title: const Text("Select Gift Value", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        actionsAlignment: MainAxisAlignment.center,
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 20) {
                                _showMessage("Insufficient Funds", "You need \$20.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -20);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 6);
                              widget.character.addLog("I bought my friend ${rel.name} a small gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a cheap novelty mug. They smiled. (-\$20)");
                            },
                            child: const Text("Novelty Mug (\$20)", style: TextStyle(color: Colors.amberAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 200) {
                                _showMessage("Insufficient Funds", "You need \$200.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -200);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 16);
                              widget.character.addLog("I bought my friend ${rel.name} a fine gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a nice designer perfume/cologne. They loved it! (-\$200)");
                            },
                            child: const Text("Perfume (\$200)", style: TextStyle(color: Colors.amberAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 1000) {
                                _showMessage("Insufficient Funds", "You need \$1,000.");
                                return;
                              }
                              widget.character.changeStats(cashChange: -1000);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 35);
                              widget.character.addLog("I bought my friend ${rel.name} an expensive gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a gold diamond necklace. They are absolutely thrilled! (-\$1,000)");
                            },
                            child: const Text("Gold Necklace (\$1,000)", style: TextStyle(color: Colors.amberAccent)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.person_off, color: Colors.redAccent),
                  title: const Text("Unfriend", style: TextStyle(color: Colors.redAccent)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (ufCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E1E),
                        title: const Text("Confirm Unfriend", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: Text("Are you sure you want to remove ${rel.name} from your friends list?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ufCtx),
                            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ufCtx);
                              setState(() {
                                widget.character.relationships.remove(rel);
                              });
                              widget.character.addLog("I cut ties and unfriended ${rel.name}.");
                              widget.onRelationshipAction();
                              _showMessage("Unfriended", "You removed ${rel.name} from your life.");
                            },
                            child: const Text("Unfriend", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ] else ...[
                // Sibling options
                ListTile(
                  leading: const Icon(Icons.edit, color: Colors.blueAccent),
                  title: const Text("Edit", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Rename your sibling", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final nameController = TextEditingController(text: rel.name);
                    showDialog(
                      context: context,
                      builder: (subCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E1E),
                        title: const Text("Rename Sibling", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        content: TextField(
                          controller: nameController,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            hintText: "Enter new name",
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
                              final oldName = rel.name;
                              setState(() => rel.name = nameController.text.trim());
                              widget.character.addLog("I renamed my sibling $oldName to ${rel.name}.");
                              widget.onRelationshipAction();
                              _showMessage("Renamed", "Sibling's name changed to ${rel.name}!");
                            },
                            child: const Text("Save", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.monetization_on, color: Colors.greenAccent),
                  title: const Text("Ask for Money", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Ask your sibling for cash", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < (rel.relationshipLevel - 20);
                    if (success) {
                      final amt = 5 + random.nextInt(46);
                      widget.character.changeStats(cashChange: amt);
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 3);
                      widget.character.addLog("I asked my sibling ${rel.name} for money and got \$$amt.");
                      widget.onRelationshipAction();
                      _showMessage("Score!", "They rolled their eyes and handed you \$$amt. (+\$$amt)");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 5);
                      widget.character.addLog("I asked my sibling ${rel.name} for money but they refused.");
                      widget.onRelationshipAction();
                      _showMessage("Nope", "They laughed and told you to earn your own money. (-Relationship)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.thumb_up, color: Colors.orangeAccent),
                  title: const Text("Compliment", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Say something nice to them", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final awkward = random.nextInt(100) < 20; // siblings are suspicious of compliments
                    if (!awkward) {
                      rel.relationshipLevel = min(100, rel.relationshipLevel + 8);
                      widget.character.changeStats(happinessChange: 5);
                      widget.character.addLog("I complimented my sibling ${rel.name}.");
                      widget.onRelationshipAction();
                      _showMessage("Nice!", "You told them they are actually pretty cool. They looked surprised but pleased! (+Relationship)");
                    } else {
                      widget.character.addLog("I complimented my sibling ${rel.name} but they thought I wanted something.");
                      widget.onRelationshipAction();
                      _showMessage("Suspicious", "They squinted at you and said: 'What do you want?' Classic sibling response.");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.forum, color: Colors.blueAccent),
                  title: const Text("Conversation", style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < 80;
                    final topics = ["politics", "movies", "life choices", "aliens", "hobbies", "cryptocurrency", "childhood memories"];
                    final topic = topics[random.nextInt(topics.length)];
                    if (success) {
                      final inc = 4 + random.nextInt(6);
                      rel.relationshipLevel = min(100, rel.relationshipLevel + inc);
                      widget.character.changeStats(happinessChange: 5);
                      widget.character.addLog("I had a deep conversation with my sibling ${rel.name} about $topic.");
                      widget.onRelationshipAction();
                      _showMessage("Good Talk", "You had a great conversation with ${rel.name} about $topic! (+Relationship)");
                    } else {
                      final dec = 6 + random.nextInt(7);
                      rel.relationshipLevel = max(0, rel.relationshipLevel - dec);
                      widget.character.changeStats(happinessChange: -5);
                      widget.character.addLog("I had a heated argument with my sibling ${rel.name} about $topic.");
                      widget.onRelationshipAction();
                      _showMessage("Argument!", "You had a massive disagreement with ${rel.name} over $topic. (-Relationship)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.handshake, color: Colors.tealAccent),
                  title: const Text("Deal", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Strike a sibling bargain", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < 65;
                    if (success) {
                      rel.relationshipLevel = min(100, rel.relationshipLevel + 10);
                      widget.character.addLog("I made a deal with my sibling ${rel.name}.");
                      widget.onRelationshipAction();
                      _showMessage("Deal Struck!", "You agreed to cover for each other next time you both break curfew. Deal! (+Relationship)");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 5);
                      widget.character.addLog("My sibling ${rel.name} rejected my deal.");
                      widget.onRelationshipAction();
                      _showMessage("Rejected", "They laughed and walked out of the room. (-Relationship)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.card_giftcard, color: Colors.amberAccent),
                  title: const Text("Gift", style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (giftCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E1E),
                        title: const Text("Select Gift", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        actionsAlignment: MainAxisAlignment.center,
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 20) { _showMessage("Insufficient Funds", "You need \$20."); return; }
                              widget.character.changeStats(cashChange: -20);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 6);
                              widget.character.addLog("I bought my sibling ${rel.name} a small gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a novelty mug. They smiled. (-\$20)");
                            },
                            child: const Text("Novelty Mug (\$20)", style: TextStyle(color: Colors.amberAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 200) { _showMessage("Insufficient Funds", "You need \$200."); return; }
                              widget.character.changeStats(cashChange: -200);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 16);
                              widget.character.addLog("I bought my sibling ${rel.name} a fine gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them nice headphones. They love it! (-\$200)");
                            },
                            child: const Text("Headphones (\$200)", style: TextStyle(color: Colors.amberAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 500) { _showMessage("Insufficient Funds", "You need \$500."); return; }
                              widget.character.changeStats(cashChange: -500);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 30);
                              widget.character.addLog("I bought my sibling ${rel.name} an expensive gift.");
                              widget.onRelationshipAction();
                              _showMessage("Gift Given", "You bought them a gaming console. They are absolutely ecstatic! (-\$500)");
                            },
                            child: const Text("Gaming Console (\$500)", style: TextStyle(color: Colors.amberAccent)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.payments, color: Colors.lightGreenAccent),
                  title: const Text("Give Money", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Give your sibling cash", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    showDialog(
                      context: context,
                      builder: (giftCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E1E),
                        title: const Text("Select Amount", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        actionsAlignment: MainAxisAlignment.center,
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 20) { _showMessage("Insufficient Funds", "You need \$20."); return; }
                              widget.character.changeStats(cashChange: -20);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 5);
                              widget.character.addLog("I gave my sibling ${rel.name} \$20.");
                              widget.onRelationshipAction();
                              _showMessage("Cash Gifted", "You slipped them \$20. They nodded appreciatively. (-\$20)");
                            },
                            child: const Text("\$20", style: TextStyle(color: Colors.greenAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 100) { _showMessage("Insufficient Funds", "You need \$100."); return; }
                              widget.character.changeStats(cashChange: -100);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 15);
                              widget.character.addLog("I gave my sibling ${rel.name} \$100.");
                              widget.onRelationshipAction();
                              _showMessage("Cash Gifted", "You gave them \$100. They are genuinely grateful! (-\$100)");
                            },
                            child: const Text("\$100", style: TextStyle(color: Colors.greenAccent)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(giftCtx);
                              if (widget.character.cash < 500) { _showMessage("Insufficient Funds", "You need \$500."); return; }
                              widget.character.changeStats(cashChange: -500);
                              rel.relationshipLevel = min(100, rel.relationshipLevel + 35);
                              widget.character.addLog("I gave my sibling ${rel.name} \$500.");
                              widget.onRelationshipAction();
                              _showMessage("Cash Gifted", "You gave them \$500. They are absolutely stunned! (-\$500)");
                            },
                            child: const Text("\$500", style: TextStyle(color: Colors.greenAccent)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.mood_bad, color: Colors.redAccent),
                  title: const Text("Insult", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Taunt or mock your sibling", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    rel.relationshipLevel = max(0, rel.relationshipLevel - 15);
                    widget.character.addLog("I insulted my sibling ${rel.name}.");
                    widget.character.changeStats(happinessChange: 5);
                    widget.onRelationshipAction();
                    _showMessage("Insult Thrown", "You called them out mercilessly. They looked hurt but you couldn't help yourself. (+Happiness, -Relationship)");
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.movie, color: Colors.blueAccent),
                  title: const Text("Movie Theater", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Take them to see a movie (\$30)", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (widget.character.cash < 30) { _showMessage("Insufficient Funds", "Tickets cost \$30."); return; }
                    widget.character.changeStats(cashChange: -30, happinessChange: 10);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + 14);
                    widget.character.addLog("I took my sibling ${rel.name} to the movie theater.");
                    widget.onRelationshipAction();
                    _showMessage("Movie Night!", "You watched a comedy together and laughed the whole way through. (+Relationship, +Happiness, -\$30)");
                  },
                ),
                ListTile(
                  enabled: false,
                  leading: const Icon(Icons.all_out, color: Colors.white38),
                  title: const Text("Recruit for Cult (Upcoming Feature)", style: TextStyle(color: Colors.white30)),
                  subtitle: const Text("Try to induct them into your commune (Locked)", style: TextStyle(color: Colors.white24, fontSize: 11)),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.sports_kabaddi, color: Colors.deepOrangeAccent),
                  title: const Text("Rumble", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Engage in a physical brawl", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final youWin = random.nextBool();
                    rel.relationshipLevel = max(0, rel.relationshipLevel - 20);
                    widget.character.addLog("I got into a physical fight with my sibling ${rel.name}.");
                    if (youWin) {
                      widget.character.changeStats(happinessChange: 10, healthChange: -5);
                      widget.onRelationshipAction();
                      _showMessage("You Won!", "You threw the decisive punch and came out on top! (-5% Health, -Relationship, +Happiness)");
                    } else {
                      widget.character.changeStats(happinessChange: -10, healthChange: -15);
                      widget.onRelationshipAction();
                      _showMessage("You Lost!", "They threw you to the ground and you admitted defeat. (-15% Health, -Relationship, -Happiness)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.people, color: Colors.greenAccent),
                  title: const Text("Spend Time", style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final increase = 5 + Random().nextInt(11);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + increase);
                    widget.character.changeStats(happinessChange: 8);
                    widget.character.addLog("I spent time with my sibling ${rel.name}.");
                    widget.onRelationshipAction();
                    _showMessage("Spent Time", "You spent quality time hanging out with ${rel.name}. (+Relationship, +Happiness)");
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.visibility, color: Colors.purpleAccent),
                  title: const Text("Spy", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Snoop through their stuff", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final success = random.nextInt(100) < 55;
                    if (success) {
                      final secrets = [
                        "hiding a secret stash of candy under their mattress",
                        "keeping a journal full of embarrassing teenage crush entries",
                        "practicing TikTok dances when home alone",
                        "secretly rooting for the opposite sports team as you"
                      ];
                      final secret = secrets[random.nextInt(secrets.length)];
                      widget.character.changeStats(happinessChange: 12, smartsChange: 2);
                      widget.character.addLog("I snooped on my sibling ${rel.name} and found out they were $secret.");
                      widget.onRelationshipAction();
                      _showMessage("Secret Discovered!", "You caught them $secret. Priceless! (+Happiness, +Smarts)");
                    } else {
                      rel.relationshipLevel = max(0, rel.relationshipLevel - 20);
                      widget.character.changeStats(happinessChange: -10, healthChange: -5);
                      widget.character.addLog("I was caught snooping through my sibling ${rel.name}'s belongings.");
                      widget.onRelationshipAction();
                      _showMessage("BUSTED!", "They walked in and caught you red-handed going through their room! You got a punch on the arm for it. (-Relationship, -Health, -Happiness)");
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.record_voice_over, color: Colors.pinkAccent),
                  title: const Text("Squabble", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Pick a petty argument", style: TextStyle(color: Colors.white54, fontSize: 11)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final random = Random();
                    final squabbles = [
                      "who ate the last slice of pizza",
                      "who controls the TV remote tonight",
                      "who borrowed whose charger without asking",
                      "whose turn it is to take out the trash",
                    ];
                    final topic = squabbles[random.nextInt(squabbles.length)];
                    final youWin = random.nextBool();
                    rel.relationshipLevel = max(0, rel.relationshipLevel - 8);
                    widget.character.addLog("I had a petty squabble with my sibling ${rel.name} over $topic.");
                    if (youWin) {
                      widget.character.changeStats(happinessChange: 8);
                      widget.onRelationshipAction();
                      _showMessage("You Won The Squabble!", "You and ${rel.name} argued about $topic and you came out victorious! (+Happiness, -Relationship)");
                    } else {
                      widget.character.changeStats(happinessChange: -5);
                      widget.onRelationshipAction();
                      _showMessage("You Lost The Squabble!", "You and ${rel.name} argued about $topic and they had the last word. How embarrassing. (-Happiness, -Relationship)");
                    }
                  },
                ),
              ],
            ],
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
  }

  void _findFriend() {
    final random = Random();
    final firstNamesMale = ["Liam", "Noah", "Oliver", "Elijah", "James", "Benjamin", "Lucas", "Ahmad", "John", "Michael"];
    final firstNamesFemale = ["Olivia", "Emma", "Charlotte", "Amelia", "Sophia", "Isabella", "Ava", "Sarah", "Mary", "Emily"];
    final lastNames = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis", "Rodriguez", "Khan"];

    final isMale = random.nextBool();
    final fName = isMale
        ? firstNamesMale[random.nextInt(firstNamesMale.length)]
        : firstNamesFemale[random.nextInt(firstNamesFemale.length)];
    final lName = lastNames[random.nextInt(lastNames.length)];
    final ageDiff = -3 + random.nextInt(7);
    final fAge = max(6, widget.character.age + ageDiff);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("New Peer Met", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text("You met $fName $lName, Age $fAge at the park. They asked if you'd like to be friends!"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Decline", style: TextStyle(color: Colors.redAccent)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final newFriend = Relationship(
                name: "$fName $lName",
                type: "Friend",
                age: fAge,
                gender: isMale ? "Male" : "Female",
                relationshipLevel: 45 + random.nextInt(21),
              );
              setState(() {
                widget.character.relationships.add(newFriend);
              });
              widget.character.changeStats(happinessChange: 15);
              widget.character.addLog("I made friends with $fName $lName.");
              widget.onRelationshipAction();
              _showMessage("New Friend!", "You added $fName to your list of friends! (+Happiness)");
            },
            child: const Text("Accept", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _findLover() {
    if (widget.character.age < 18) {
      _showMessage("Locked", "You must be 18 to seek romance.");
      return;
    }
    if (widget.character.relationshipStatus != null) {
      _showMessage("Error", "You are already in a relationship! Break up first.");
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Romance Dating App", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text("Which dating pool would you like to search?"),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _matchLover(sameSex: false);
            },
            child: const Text("Opposite Sex Match", style: TextStyle(color: Colors.pinkAccent)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _matchLover(sameSex: true);
            },
            child: const Text("Same Sex Match", style: TextStyle(color: Colors.pinkAccent)),
          ),
        ],
      ),
    );
  }

  void _matchLover({required bool sameSex}) {
    final random = Random();
    final isMale = widget.character.gender == "Male";
    final matchIsMale = sameSex ? isMale : !isMale;

    final maleNames = ["John", "David", "James", "Lucas", "Liam", "Oliver", "Noah", "Michael", "Benjamin", "Ahmad"];
    final femaleNames = ["Emma", "Olivia", "Ava", "Sophia", "Sarah", "Mary", "Emily", "Charlotte", "Amelia", "Isabella"];
    final lastNames = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis", "Rodriguez", "Khan"];

    final matchedName = matchIsMale
        ? maleNames[random.nextInt(maleNames.length)]
        : femaleNames[random.nextInt(femaleNames.length)];
    final matchedLastName = lastNames[random.nextInt(lastNames.length)];
    final matchedAge = max(18, widget.character.age - 3 + random.nextInt(7));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Dating App Match!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text("We found a partner match! Meet $matchedName $matchedLastName, Age $matchedAge. Start dating them?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Reject", style: TextStyle(color: Colors.redAccent)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final newLover = Relationship(
                name: "$matchedName $matchedLastName",
                type: "Lover",
                age: matchedAge,
                gender: matchIsMale ? "Male" : "Female",
                relationshipLevel: 60 + random.nextInt(21),
              );
              setState(() {
                widget.character.relationships.add(newLover);
                widget.character.relationshipStatus = "Dating $matchedName (Age $matchedAge)";
              });
              widget.character.changeStats(happinessChange: 25);
              widget.character.addLog("I started dating $matchedName $matchedLastName.");
              widget.onRelationshipAction();
              _showMessage("New Couple!", "You are now officially dating $matchedName!");
            },
            child: const Text("Start Dating", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rels = widget.character.relationships;

    // Filter categories
    final lovers = rels.where((r) => (r.type == "Lover" || r.type == "Spouse") && !r.isDeceased).toList();
    final parents = rels.where((r) => r.type == "Parent" && !r.isDeceased).toList();
    final siblings = rels.where((r) => r.type == "Sibling" && !r.isDeceased).toList();
    final friends = rels.where((r) => r.type == "Friend" && !r.isDeceased).toList();
    final exes = rels.where((r) => r.type == "Ex" && !r.isDeceased).toList();
    final lateRels = rels.where((r) => r.isDeceased).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E26),
      appBar: AppBar(
        backgroundColor: Colors.purpleAccent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Relationships", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Actions bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E1E26),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.white10, width: 0.5),
                      ),
                    ),
                    onPressed: _findFriend,
                    icon: const Icon(Icons.person_add, color: Colors.greenAccent, size: 18),
                    label: const Text("Find Friends", style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E1E26),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.white10, width: 0.5),
                      ),
                    ),
                    onPressed: _findLover,
                    icon: const Icon(Icons.favorite, color: Colors.pink, size: 18),
                    label: const Text("Dating App", style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                if (lovers.isNotEmpty) ...[
                  _buildSectionHeader("LOVER / SPOUSE"),
                  ...lovers.map((r) => _buildRelationshipTile(r, Colors.pinkAccent)),
                ],
                if (parents.isNotEmpty) ...[
                  _buildSectionHeader("PARENTS"),
                  ...parents.map((r) => _buildRelationshipTile(r, Colors.purpleAccent)),
                ],
                if (siblings.isNotEmpty) ...[
                  _buildSectionHeader("SIBLINGS"),
                  ...siblings.map((r) => _buildRelationshipTile(r, Colors.greenAccent)),
                ],
                if (friends.isNotEmpty) ...[
                  _buildSectionHeader("FRIENDS"),
                  ...friends.map((r) => _buildRelationshipTile(r, Colors.orangeAccent)),
                ],
                if (exes.isNotEmpty) ...[
                  _buildSectionHeader("EXES"),
                  ...exes.map((r) => _buildRelationshipTile(r, Colors.blueGrey)),
                ],
                if (lateRels.isNotEmpty) ...[
                  _buildSectionHeader("LATE RELATIONSHIPS"),
                  ...lateRels.map((r) => _buildRelationshipTile(r, Colors.redAccent)),
                ],
                if (rels.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        "You have no relationships yet.",
                        style: TextStyle(color: Colors.white30),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white30,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }


  String _getRelationshipEmoji(Relationship rel) {
    if (rel.isDeceased) return "🪦";
    if (rel.type == "Parent") {
      return rel.gender == "Female" ? "👩" : "👨";
    }
    if (rel.type == "Sibling") {
      return rel.gender == "Female" ? "👧" : "👦";
    }
    if (rel.type == "Lover" || rel.type == "Spouse") {
      return "💖";
    }
    if (rel.type == "Friend") {
      return "🤝";
    }
    if (rel.type == "Ex") {
      return "💔";
    }
    return "🧑";
  }

  Widget _buildRelationshipTile(Relationship rel, Color accentColor) {
    final emoji = _getRelationshipEmoji(rel);
    return Card(
      color: const Color(0xFF1E1E26),
      margin: const EdgeInsets.only(bottom: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: accentColor.withValues(alpha: 0.15), width: 0.5),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: rel.isDeceased ? Colors.white10 : accentColor.withValues(alpha: 0.1),
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 18),
          ),
        ),
        title: Text(
          rel.name,
          style: TextStyle(
            color: rel.isDeceased ? Colors.white30 : Colors.white,
            fontWeight: FontWeight.w600,
            decoration: rel.isDeceased ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          rel.isDeceased
              ? "Deceased (Age ${rel.age})"
              : "Age ${rel.age} | ${rel.type} | Level: ${rel.relationshipLevel}%",
          style: TextStyle(color: rel.isDeceased ? Colors.white24 : Colors.white60, fontSize: 11),
        ),
        trailing: Icon(Icons.arrow_forward_ios, color: accentColor.withValues(alpha: 0.6), size: 12),
        onTap: () => _interact(rel),
      ),
    );
  }
}
