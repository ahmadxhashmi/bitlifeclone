import 'package:flutter/material.dart';
import '../models/character.dart';
import '../models/game_event.dart';
import '../services/event_service.dart';
import 'activities_screen.dart';
import 'relationships_screen.dart';
import 'assets_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Character _character;
  final EventService _eventService = EventService();
  final ScrollController _logScrollController = ScrollController();
  final List<Character> _history = [];

  @override
  void initState() {
    super.initState();
    _startNewLife();
  }

  void _startNewLife() {
    setState(() {
      _character = Character.random();
      _history.clear();
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_logScrollController.hasClients) {
        _logScrollController.animateTo(
          _logScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _ageCharacter() {
    if (!_character.isAlive) return;

    // Save history before aging up
    _history.add(_character.clone());

    setState(() {
      _character.ageUp();
    });

    _scrollToBottom();

    // Check for random event
    final event = _eventService.getRandomEventForAge(_character.age);
    if (event != null) {
      // Delay slightly to let the age-up log render first
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted) {
          _showEventDialog(event);
        }
      });
    }
  }

  void _rollbackTime() {
    if (_history.isNotEmpty) {
      setState(() {
        _character = _history.removeLast();
      });
      _scrollToBottom();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⌛ Time Machine activated! Undid the last year."),
          backgroundColor: Colors.purpleAccent,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No temporal history to roll back!"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _showEventDialog(GameEvent event) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false, // Prevent dismissing by back button
        child: AlertDialog(
          backgroundColor: const Color(0xFF1E1E26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
            side: const BorderSide(color: Colors.purpleAccent, width: 1.5),
          ),
          title: Row(
            children: [
              const Text("✨ ", style: TextStyle(fontSize: 22)),
              Expanded(
                child: Text(
                  event.title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ],
          ),
          content: Text(
            event.description,
            style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.4),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: event.options.map((option) {
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF282836),
                  foregroundColor: Colors.purpleAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.0),
                    side: BorderSide(color: Colors.purpleAccent.withValues(alpha: 0.2)),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _eventService.applyOption(_character, option);
                  });
                  _scrollToBottom();
                },
                child: Text(
                  option.text,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_character.isAlive) {
      return _buildTombstoneScreen();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: Column(
          children: [
            // Character Summary Header Card
            _buildHeaderCard(),

            // Chronological Journal Logs
            Expanded(
              child: _buildJournalPanel(),
            ),

            // Stat bars at bottom
            _buildStatsPanel(),

            // Control Buttons
            _buildActionPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    final displaySchoolOrJob = _character.job != null
        ? "💼 Career: ${_character.job}"
        : (_character.school != null && _character.school != "None" ? "🎓 School: ${_character.school}" : "Status: Unemployed");

    final netWorth = _character.cash +
        _character.bondsValue +
        (_character.stocks.entries.map((e) => (_character.stockPrices[e.key] ?? 0) * e.value).fold(0.0, (a, b) => a + b)).toInt() +
        (_character.cryptos.entries.map((e) => (_character.cryptoPrices[e.key] ?? 0) * e.value).fold(0.0, (a, b) => a + b)).toInt() -
        _character.loans;

    final formattedNetWorth = netWorth.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');

    final formattedCash = _character.cash.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1C28), Color(0xFF13111C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.purpleAccent.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _character.name,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.purpleAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.3)),
                ),
                child: Text(
                  "Age ${_character.age}",
                  style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),
          const SizedBox(height: 4),
          Text(
            "${_character.gender} | Born in ${_character.country}",
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const Divider(color: Colors.white10, height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  displaySchoolOrJob,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Cash: \$$formattedCash",
                    style: const TextStyle(color: Colors.greenAccent, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Net Worth: \$$formattedNetWorth",
                    style: const TextStyle(color: Colors.amberAccent, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          // Badges Row
          if (_character.isVampire || _character.inCommune || _character.relationshipStatus != null || _character.hasDriversLicense) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (_character.isVampire)
                  _buildBadge("🧛 Vampire", Colors.redAccent),
                if (_character.inCommune)
                  _buildBadge("🕍 Commune", Colors.amberAccent),
                if (_character.relationshipStatus != null && _character.relationshipStatus!.contains("Married"))
                  _buildBadge("💍 Married", Colors.pinkAccent),
                if (_character.hasDriversLicense)
                  _buildBadge("🚘 Licensed", Colors.blueAccent),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildJournalPanel() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF14141E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "CHRONOLOGICAL JOURNAL logs",
            style: TextStyle(color: Colors.white30, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ShaderMask(
              shaderCallback: (Rect bounds) {
                return const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
                  stops: [0.0, 0.04, 0.96, 1.0],
                ).createShader(bounds);
              },
              blendMode: BlendMode.dstIn,
              child: ListView.builder(
                controller: _logScrollController,
                itemCount: _character.logs.length,
                itemBuilder: (context, index) {
                  final log = _character.logs[index];
                  final formattedLog = _formatLog(log);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(formattedLog.$1, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            log,
                            style: TextStyle(
                              color: formattedLog.$2,
                              fontSize: 13.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  (String, Color) _formatLog(String log) {
    final lower = log.toLowerCase();
    String emoji = "📝";
    Color color = Colors.white70;

    if (lower.contains("born") || lower.contains("birth")) {
      emoji = "👶";
      color = Colors.cyanAccent;
    } else if (lower.contains("graduated") || lower.contains("school") || lower.contains("degree") || lower.contains("primary") || lower.contains("high")) {
      emoji = "🎓";
      color = Colors.blueAccent;
    } else if (lower.contains("passed away") || lower.contains("died") || lower.contains("deceased")) {
      emoji = "💀";
      color = Colors.redAccent;
    } else if (lower.contains("vampire")) {
      emoji = "🧛";
      color = Colors.redAccent;
    } else if (lower.contains("relationship") || lower.contains("dating") || lower.contains("lover") || lower.contains("married") || lower.contains("couple") || lower.contains("reconciled")) {
      emoji = "💖";
      color = Colors.pinkAccent;
    } else if (lower.contains("won the bidding") || lower.contains("artifact") || lower.contains("relic") || lower.contains("museum")) {
      emoji = "🏺";
      color = Colors.amberAccent;
    } else if (lower.contains("drag racing") || lower.contains("racecar") || lower.contains("garage")) {
      emoji = "🏎️";
      color = Colors.redAccent;
    } else if (lower.contains("exotic zoo") || lower.contains("safari") || lower.contains("beast") || lower.contains("animal")) {
      emoji = "🦁";
      color = Colors.orangeAccent;
    } else if (lower.contains("social media") || lower.contains("followers") || lower.contains("channel")) {
      emoji = "📱";
      color = Colors.cyanAccent;
    } else if (lower.contains("jackpot") || lower.contains("lottery") || lower.contains("won") || lower.contains("blackjack") || lower.contains("casino")) {
      emoji = "🎰";
      color = Colors.yellowAccent;
    } else if (lower.contains("age")) {
      emoji = "🎂";
      color = Colors.amberAccent;
    }

    if (lower.contains("earned") || lower.contains("winnings") || lower.contains("revenue") || lower.contains("received") || lower.contains("won")) {
      color = Colors.greenAccent;
    } else if (lower.contains("lost") || lower.contains("paid") || lower.contains("taxes") || lower.contains("maintenance") || lower.contains("debt") || lower.contains("rejected") || lower.contains("refused")) {
      color = Colors.redAccent.withValues(alpha: 0.85);
    }

    return (emoji, color);
  }

  Widget _buildStatsPanel() {
    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF14141E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          _buildStatBar("😄 Happiness", _character.happiness, Colors.orangeAccent),
          const SizedBox(height: 10),
          _buildStatBar("❤️ Health", _character.health, Colors.greenAccent),
          const SizedBox(height: 10),
          _buildStatBar("🧠 Smarts", _character.smarts, Colors.blueAccent),
          const SizedBox(height: 10),
          _buildStatBar("✨ Looks", _character.looks, Colors.pinkAccent),
        ],
      ),
    );
  }

  Widget _buildStatBar(String title, int value, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 35,
          child: Text("$value%", style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold), textAlign: TextAlign.right),
        )
      ],
    );
  }

  Widget _buildActionPanel() {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Age Button
          Container(
            height: 52,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                colors: [Color(0xFF8B2CE2), Color(0xFFB5179E)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFB5179E).withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              ),
              onPressed: _ageCharacter,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.hourglass_empty, color: Colors.white),
                  SizedBox(width: 8),
                  Text("Age +1 Year", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Three action buttons: Assets, Relationships, Activities
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.account_balance_wallet,
                  label: "Assets",
                  color: Colors.greenAccent,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (ctx) => AssetsScreen(
                          character: _character,
                          onAssetAction: () {
                            setState(() {}); // Refresh state
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.people,
                  label: "Relationships",
                  color: Colors.pinkAccent,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (ctx) => RelationshipsScreen(
                          character: _character,
                          onRelationshipAction: () {
                            setState(() {}); // Refresh home screen state
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.accessibility_new,
                  label: "Activities",
                  color: Colors.blueAccent,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (ctx) => ActivitiesScreen(
                          character: _character,
                          onActivityPerformed: () {
                            setState(() {}); // Refresh state
                          },
                          onTimeMachineUsed: _rollbackTime,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E26),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildTombstoneScreen() {
    final finalCash = _character.cash.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
    
    // Evaluate legacy achievements
    final achievements = <String>[];
    if (_character.isVampire) achievements.add("🧛 Immortal Vampire Legacy");
    if (_character.inCommune) achievements.add("🕍 Commune Elder Status");
    if (_character.cash > 1000000) achievements.add("💰 Millionaire Milestone");
    if (_character.assets.any((a) => a.contains("Private Jet") || a.contains("Superyacht"))) achievements.add("✈️ Luxury Jetsetter Credentials");
    if (_character.raceCars.isNotEmpty) achievements.add("🏎️ Champion Track Racer");
    if (_character.zooAnimals.isNotEmpty) achievements.add("🦁 Exotic Beast Zookeeper");
    if (_character.museumCollection.isNotEmpty) achievements.add("🏛️ Museum Artifact Curator");
    
    final hasHighFollowers = _character.socialFollowers.values.any((f) => f > 100000);
    if (hasHighFollowers) achievements.add("📱 Social Media Influencer star");

    final hasBlackBelt = _character.martialArts.values.any((lvl) => lvl >= 5);
    if (hasBlackBelt) achievements.add("🥋 Sparring Grandmaster Title");

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                // Tombstone Visual Representation
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E26),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(80),
                      topRight: Radius.circular(80),
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.3), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.church, color: Colors.white30, size: 48),
                      const SizedBox(height: 12),
                      const Text(
                        "R. I. P.",
                        style: TextStyle(color: Colors.amberAccent, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 4),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _character.name,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Lived ${_character.age} Years\nFinal Liquid Assets: \$$finalCash",
                        style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                        textAlign: TextAlign.center,
                      ),
                      const Divider(color: Colors.white10, height: 30),
                      if (achievements.isNotEmpty) ...[
                        const Text("LIFETIME LEGACY ACHIEVEMENTS", style: TextStyle(color: Colors.amberAccent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: achievements.length,
                            itemBuilder: (ctx, i) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(achievements[i], style: const TextStyle(color: Colors.white60, fontSize: 12), textAlign: TextAlign.center),
                            ),
                          ),
                        ),
                        const Divider(color: Colors.white10, height: 20),
                      ],
                      Text(
                        "Died of ${_character.deathReason}",
                        style: const TextStyle(color: Colors.redAccent, fontSize: 14, fontStyle: FontStyle.italic),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Start over button
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF8B2CE2), Color(0xFFB5179E)],
                    ),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    onPressed: _startNewLife,
                    child: const Text("Start a New Life", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
