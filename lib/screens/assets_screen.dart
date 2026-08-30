import 'dart:math';
import 'package:flutter/material.dart';
import '../models/character.dart';

class AssetsScreen extends StatefulWidget {
  final Character character;
  final VoidCallback onAssetAction;

  const AssetsScreen({
    super.key,
    required this.character,
    required this.onAssetAction,
  });

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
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

  void _pushScreen(String title, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    ).then((_) {
      setState(() {});
      widget.onAssetAction();
    });
  }

  @override
  Widget build(BuildContext context) {
    final netWorth = widget.character.cash +
        widget.character.bondsValue +
        (widget.character.stocks.entries.map((e) => (widget.character.stockPrices[e.key] ?? 0) * e.value).fold(0.0, (a, b) => a + b)).toInt() +
        (widget.character.cryptos.entries.map((e) => (widget.character.cryptoPrices[e.key] ?? 0) * e.value).fold(0.0, (a, b) => a + b)).toInt() -
        widget.character.loans;

    final formattedNetWorth = netWorth.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');

    final formattedCash = widget.character.cash.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161622),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text("Assets & Wealth", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Net Worth Summary Banner
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2C1B4D), Color(0xFF161622)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("ESTIMATED NET WORTH", style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                const SizedBox(height: 4),
                Text("\$$formattedNetWorth", style: const TextStyle(color: Colors.amberAccent, fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.wallet, color: Colors.greenAccent, size: 16),
                        const SizedBox(width: 6),
                        Text("Cash: \$$formattedCash", style: const TextStyle(color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                    if (widget.character.loans > 0)
                      Row(
                        children: [
                          const Icon(Icons.trending_down, color: Colors.redAccent, size: 16),
                          const SizedBox(width: 6),
                          Text("Debt: \$${widget.character.loans}", style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Assets Grid options
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildAssetOption(
                  emoji: "💵",
                  title: "Finances",
                  subtitle: "Debt loans, bank logs, balance statement",
                  color: Colors.greenAccent,
                  onTap: () => _pushScreen("Finances", FinancesScreen(character: widget.character, showMessage: _showMessage)),
                ),
                _buildAssetOption(
                  emoji: "📈",
                  title: "Investments",
                  subtitle: "Stocks market, cryptocurrencies, bonds",
                  color: Colors.blueAccent,
                  onTap: () => _pushScreen("Investments", InvestmentsScreen(character: widget.character, showMessage: _showMessage)),
                ),
                _buildAssetOption(
                  emoji: "💎",
                  title: "Luxury Assets",
                  subtitle: "Yachts, private jets, luxury villas, supercars",
                  color: Colors.amberAccent,
                  onTap: () => _pushScreen("Luxury Assets", LuxuryScreen(character: widget.character, showMessage: _showMessage)),
                ),
                _buildAssetOption(
                  emoji: "⚖️",
                  title: "Auction Houses",
                  subtitle: "Bid on rare masterpieces, gems, and relics",
                  color: Colors.tealAccent,
                  onTap: () => _pushScreen("Auction Houses", AuctionHouseScreen(character: widget.character, showMessage: _showMessage)),
                ),
                _buildAssetOption(
                  emoji: "🎰",
                  title: "Casino Royale",
                  subtitle: "Play Blackjack, Slot Machine, and Roulette",
                  color: Colors.deepOrangeAccent,
                  onTap: () => _pushScreen("Casino", CasinoScreen(character: widget.character, showMessage: _showMessage)),
                ),
                _buildAssetOption(
                  emoji: "🏛️",
                  title: "Personal Museum",
                  subtitle: "Ticket fares, open displays, collected relics",
                  color: Colors.purpleAccent,
                  onTap: () => _pushScreen("Museum", MuseumScreen(character: widget.character, showMessage: _showMessage)),
                ),
                _buildAssetOption(
                  emoji: "🏎️",
                  title: "Race Car Garage",
                  subtitle: "Collect racers, upgrade engines, challenge tournaments",
                  color: Colors.redAccent,
                  onTap: () => _pushScreen("Race Car Garage", RaceCarGarageScreen(character: widget.character, showMessage: _showMessage)),
                ),
                _buildAssetOption(
                  emoji: "🦁",
                  title: "Exotic Zoo",
                  subtitle: "Acquire beasts, veterinarian care, zoo tickets",
                  color: Colors.orangeAccent,
                  onTap: () => _pushScreen("Exotic Zoo", ZooScreen(character: widget.character, showMessage: _showMessage)),
                ),
                _buildAssetOption(
                  emoji: "💼",
                  title: "Belongings",
                  subtitle: "Wear gems, drive cars, gift or liquidate items",
                  color: Colors.pinkAccent,
                  onTap: () => _pushScreen("Belongings", BelongingsScreen(character: widget.character, showMessage: _showMessage)),
                ),
                _buildAssetOption(
                  emoji: "📱",
                  title: "Social Media Hub",
                  subtitle: "Facebook, YouTube, TikTok content monetizer",
                  color: Colors.cyanAccent,
                  onTap: () => _pushScreen("Social Media Hub", SocialMediaScreen(character: widget.character, showMessage: _showMessage)),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssetOption({
    required String emoji,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF1E1E26),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withValues(alpha: 0.15), width: 1),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        trailing: Icon(Icons.arrow_forward_ios, color: color.withValues(alpha: 0.6), size: 14),
        onTap: onTap,
      ),
    );
  }
}

// ==========================================
// 1. FINANCES SCREEN
// ==========================================
class FinancesScreen extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const FinancesScreen({super.key, required this.character, required this.showMessage});

  @override
  State<FinancesScreen> createState() => _FinancesScreenState();
}

class _FinancesScreenState extends State<FinancesScreen> {
  final _loanController = TextEditingController();

  void _takeLoan() {
    final amt = int.tryParse(_loanController.text) ?? 0;
    if (amt <= 0) {
      widget.showMessage("Invalid Amount", "Please enter a valid loan amount.");
      return;
    }
    final maxLoan = widget.character.smarts * 1000 + 50000;
    if (amt > maxLoan) {
      widget.showMessage("Loan Rejected", "Based on your credit profile and smarts, you are only approved for up to \$$maxLoan.");
      return;
    }
    setState(() {
      widget.character.cash += amt;
      widget.character.loans += amt;
      widget.character.addLog("I took out a personal financial loan of \$$amt.");
    });
    _loanController.clear();
    widget.showMessage("Loan Approved", "The bank has deposited \$$amt into your account.");
  }

  void _payDebt() {
    if (widget.character.loans <= 0) {
      widget.showMessage("No Debt", "You do not have any active loans to pay off!");
      return;
    }
    if (widget.character.cash <= 0) {
      widget.showMessage("Insufficient Cash", "You need cash to repay your debts.");
      return;
    }
    final payAmt = min(widget.character.cash, widget.character.loans);
    setState(() {
      widget.character.cash -= payAmt;
      widget.character.loans -= payAmt;
      widget.character.addLog("I paid off \$$payAmt of my outstanding loan debt.");
    });
    widget.showMessage("Repayment Complete", "Paid back \$$payAmt towards your bank loans.");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161622),
        title: const Text("💵 Bank & Finances", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E26),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("BALANCE STATEMENT", style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Liquid cash:", style: TextStyle(color: Colors.white70)),
                    Text("\$${widget.character.cash}", style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total Loans/Liabilities:", style: TextStyle(color: Colors.white70)),
                    Text("\$${widget.character.loans}", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text("CREDIT SERVICES", style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 10),
          Card(
            color: const Color(0xFF1E1E26),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text("Apply for a Personal Loan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _loanController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Enter amount (e.g. 10000)",
                      hintStyle: const TextStyle(color: Colors.white30),
                      fillColor: const Color(0xFF0F0F13),
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _takeLoan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent.shade700,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Request Loan Approval"),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _payDebt,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purpleAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.payment),
            label: const Text("Pay Off Existing Debt (Max Available Cash)", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 2. INVESTMENTS SCREEN
// ==========================================
class InvestmentsScreen extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const InvestmentsScreen({super.key, required this.character, required this.showMessage});

  @override
  State<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends State<InvestmentsScreen> {
  final _amountController = TextEditingController();

  void _buyStock(String ticker, int price) {
    final amt = double.tryParse(_amountController.text) ?? 0.0;
    if (amt <= 0) {
      widget.showMessage("Invalid Quantity", "Please specify a quantity to buy.");
      return;
    }
    final cost = (amt * price).toInt();
    if (widget.character.cash < cost) {
      widget.showMessage("Insufficient Cash", "You do not have \$$cost cash to complete this purchase.");
      return;
    }
    setState(() {
      widget.character.cash -= cost;
      final current = widget.character.stocks[ticker] ?? 0.0;
      widget.character.stocks[ticker] = current + amt;
      widget.character.addLog("I purchased $amt shares of $ticker stock at \$$price per share.");
    });
    _amountController.clear();
    widget.showMessage("Purchase Successful", "Bought $amt shares of $ticker for \$$cost.");
  }

  void _sellStock(String ticker, int price) {
    final amt = double.tryParse(_amountController.text) ?? 0.0;
    final owned = widget.character.stocks[ticker] ?? 0.0;
    if (amt <= 0 || amt > owned) {
      widget.showMessage("Invalid Quantity", "You only own $owned shares of $ticker.");
      return;
    }
    final payout = (amt * price).toInt();
    setState(() {
      widget.character.cash += payout;
      widget.character.stocks[ticker] = owned - amt;
      widget.character.addLog("I sold $amt shares of $ticker stock at \$$price per share.");
    });
    _amountController.clear();
    widget.showMessage("Sale Complete", "Sold $amt shares of $ticker for a payout of \$$payout.");
  }

  void _buyCrypto(String ticker, int price) {
    final amt = double.tryParse(_amountController.text) ?? 0.0;
    if (amt <= 0) {
      widget.showMessage("Invalid Amount", "Please specify coin amount.");
      return;
    }
    final cost = (amt * price).toInt();
    if (widget.character.cash < cost) {
      widget.showMessage("Insufficient Cash", "Requires \$$cost to buy.");
      return;
    }
    setState(() {
      widget.character.cash -= cost;
      final current = widget.character.cryptos[ticker] ?? 0.0;
      widget.character.cryptos[ticker] = current + amt;
      widget.character.addLog("I bought $amt coins of $ticker cryptocurrency.");
    });
    _amountController.clear();
    widget.showMessage("Purchase Successful", "Acquired $amt $ticker for \$$cost.");
  }

  void _sellCrypto(String ticker, int price) {
    final amt = double.tryParse(_amountController.text) ?? 0.0;
    final owned = widget.character.cryptos[ticker] ?? 0.0;
    if (amt <= 0 || amt > owned) {
      widget.showMessage("Invalid Quantity", "You only own $owned coins of $ticker.");
      return;
    }
    final payout = (amt * price).toInt();
    setState(() {
      widget.character.cash += payout;
      widget.character.cryptos[ticker] = owned - amt;
      widget.character.addLog("I liquidated $amt coins of $ticker at \$$price per coin.");
    });
    _amountController.clear();
    widget.showMessage("Liquidation Complete", "Liquidated $amt $ticker for \$$payout cash.");
  }

  void _buyGovBonds() {
    if (widget.character.cash < 5000) {
      widget.showMessage("Insufficient Funds", "Government bonds require a minimum purchase of \$5,000.");
      return;
    }
    setState(() {
      widget.character.cash -= 5000;
      widget.character.bondsValue += 5000;
      widget.character.addLog("I invested \$5,000 in Government Bonds at 5% annual interest yield.");
    });
    widget.showMessage("Bond Issued", "Purchased a \$5,000 Government Bond! You will receive \$250 interest every year.");
  }

  void _cashBonds() {
    if (widget.character.bondsValue <= 0) {
      widget.showMessage("No Bonds", "You do not own any government bonds.");
      return;
    }
    final val = widget.character.bondsValue;
    setState(() {
      widget.character.cash += val;
      widget.character.bondsValue = 0;
      widget.character.addLog("I cashed in all my government bonds.");
    });
    widget.showMessage("Bonds Redeemed", "Redeemed bonds for \$$val cash.");
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F0F13),
        appBar: AppBar(
          backgroundColor: const Color(0xFF161622),
          title: const Text("📈 Investment Markets", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          iconTheme: const IconThemeData(color: Colors.white),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Stocks"),
              Tab(text: "Cryptos"),
              Tab(text: "Bonds"),
            ],
            labelColor: Colors.purpleAccent,
            unselectedLabelColor: Colors.white60,
          ),
        ),
        body: TabBarView(
          children: [
            // STOCKS TAB
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildInvestmentInput(),
                const SizedBox(height: 10),
                ...widget.character.stockPrices.entries.map((e) {
                  final ticker = e.key;
                  final price = e.value;
                  final owned = widget.character.stocks[ticker] ?? 0.0;
                  return _buildTickerRow(ticker, price, owned, isCrypto: false);
                }),
              ],
            ),
            // CRYPTOS TAB
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildInvestmentInput(),
                const SizedBox(height: 10),
                ...widget.character.cryptoPrices.entries.map((e) {
                  final ticker = e.key;
                  final price = e.value;
                  final owned = widget.character.cryptos[ticker] ?? 0.0;
                  return _buildTickerRow(ticker, price, owned, isCrypto: true);
                }),
              ],
            ),
            // BONDS TAB
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.security, color: Colors.blueAccent, size: 48),
                      const SizedBox(height: 12),
                      const Text("Government Treasury Bonds", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                        "Low-risk bonds yielding 5% fixed annual interest payouts.",
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                      const Divider(color: Colors.white10, height: 30),
                      Text("Your Total Bond Holdings: \$${widget.character.bondsValue}", style: const TextStyle(color: Colors.amberAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _buyGovBonds,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text("Purchase Bond (\$5,000)"),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _cashBonds,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    foregroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text("Redeem All Bonds"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvestmentInput() {
    return Card(
      color: const Color(0xFF1E1E26),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Text("Quantity: ", style: TextStyle(color: Colors.white)),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Enter amount (e.g. 10.5)",
                  hintStyle: TextStyle(color: Colors.white30),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTickerRow(String ticker, int price, double owned, {required bool isCrypto}) {
    final rand = Random(ticker.hashCode + widget.character.age);
    final simulatedTrend = rand.nextBool();
    final trendPercent = (rand.nextDouble() * 12).toStringAsFixed(1);

    return Card(
      color: const Color(0xFF1E1E26),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(ticker, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(width: 8),
                      Text(
                        simulatedTrend ? "📈 +$trendPercent%" : "📉 -$trendPercent%",
                        style: TextStyle(color: simulatedTrend ? Colors.greenAccent : Colors.redAccent, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text("Price: \$$price", style: const TextStyle(color: Colors.white70)),
                  Text("Owned: ${owned.toStringAsFixed(3)}", style: const TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            Column(
              children: [
                ElevatedButton(
                  onPressed: () => isCrypto ? _buyCrypto(ticker, price) : _buyStock(ticker, price),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent.shade700, foregroundColor: Colors.white, minimumSize: const Size(80, 36)),
                  child: const Text("Buy"),
                ),
                const SizedBox(height: 6),
                OutlinedButton(
                  onPressed: () => isCrypto ? _sellCrypto(ticker, price) : _sellStock(ticker, price),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.redAccent), foregroundColor: Colors.redAccent, minimumSize: const Size(80, 36)),
                  child: const Text("Sell"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 3. LUXURY SCREEN
// ==========================================
class LuxuryScreen extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const LuxuryScreen({super.key, required this.character, required this.showMessage});

  @override
  State<LuxuryScreen> createState() => _LuxuryScreenState();
}

class _LuxuryScreenState extends State<LuxuryScreen> {
  void _buyLuxury(String name, int price, String type) {
    if (widget.character.cash < price) {
      widget.showMessage("Insufficient Funds", "You need \$$price to purchase this luxury item.");
      return;
    }
    setState(() {
      widget.character.cash -= price;
      widget.character.assets.add("$type: $name");
      widget.character.addLog("I acquired a high-status luxury asset: $name for \$$price.");
    });
    widget.showMessage("Purchase Success!", "You bought a $name. View it in your belongings.");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161622),
        title: const Text("💎 Luxury Assets Catalog", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildLuxuryCard("Lamborghini Aventador", 250000, "🏎️ Sports Car", "Yearly Maint: \$1,000"),
          _buildLuxuryCard("Cozy Modern Apartment", 150000, "🏠 Real Estate", "Yearly Maint: \$500 | Rent: +\$1,200/yr"),
          _buildLuxuryCard("Luxury Oceanfront Mansion", 500000, "🏠 Real Estate", "Yearly Maint: \$3,000 | Rent: +\$8,000/yr"),
          _buildLuxuryCard("Gulfstream Private Jet", 5000000, "✈️ Private Jet", "Yearly Maint: \$15,000"),
          _buildLuxuryCard("Superyacht Oasis", 1200000, "🛥️ Superyacht", "Yearly Maint: \$20,000"),
          _buildLuxuryCard("Private Caribbean Island", 15000000, "🏝️ Private Island", "Yearly Maint: \$5,000"),
        ],
      ),
    );
  }

  Widget _buildLuxuryCard(String name, int price, String type, String details) {
    final formattedPrice = price.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');

    return Card(
      color: const Color(0xFF1E1E26),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type, style: const TextStyle(color: Colors.purpleAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text(details, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                  const SizedBox(height: 4),
                  Text("\$$formattedPrice", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => _buyLuxury(name, price, type),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent),
              child: const Text("Buy"),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 4. AUCTION HOUSES
// ==========================================
class AuctionHouseScreen extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const AuctionHouseScreen({super.key, required this.character, required this.showMessage});

  @override
  State<AuctionHouseScreen> createState() => _AuctionHouseScreenState();
}

class _AuctionHouseScreenState extends State<AuctionHouseScreen> {
  final _random = Random();
  String? _itemName;
  int _estValue = 0;
  int _currentBid = 0;
  bool _biddingActive = false;
  List<String> _feed = [];

  void _generateItem() {
    final items = [
      {"name": "Original Claude Monet Painting", "val": 80000},
      {"name": "Fossilized T-Rex Fang", "val": 25000},
      {"name": "Ancient Roman Gladiator Helmet", "val": 40000},
      {"name": "120-Carat Diamond Imperial Tiara", "val": 150000},
      {"name": "Signed 1970 Vintage Electric Guitar", "val": 15000},
    ];
    final selected = items[_random.nextInt(items.length)];
    setState(() {
      _itemName = selected["name"] as String;
      _estValue = selected["val"] as int;
      _currentBid = (_estValue * 0.5).toInt();
      _biddingActive = true;
      _feed = ["Auction started for $_itemName. Opening bid: \$$_currentBid."];
    });
  }

  void _placeBid() {
    if (!_biddingActive) return;
    final nextBid = _currentBid + 5000;
    if (widget.character.cash < nextBid) {
      widget.showMessage("Insufficient Cash", "You do not have enough cash to bid \$$nextBid.");
      return;
    }
    setState(() {
      _currentBid = nextBid;
      _feed.insert(0, "You placed a bid of \$$_currentBid.");
    });

    // AI rival counter bid (70% chance)
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted || !_biddingActive) return;
      if (_random.nextInt(100) < 70) {
        final rivalBid = _currentBid + 5000;
        setState(() {
          _currentBid = rivalBid;
          final rivals = ["Lord Sterling", "Madame DuPont", "Auctioneer", "Billionaire Collector"];
          final rival = rivals[_random.nextInt(rivals.length)];
          _feed.insert(0, "$rival counters with a bid of \$$_currentBid.");
        });
      } else {
        setState(() {
          _feed.insert(0, "Going once... Going twice... Sold!");
          _biddingActive = false;
          widget.character.cash -= _currentBid;
          widget.character.assets.add("Artifact: $_itemName");
          widget.character.addLog("I won the bidding auction for the $_itemName at \$$_currentBid.");
        });
        widget.showMessage("Auction Won!", "Congratulations! You won the $_itemName! It is now in your belongings.");
      }
    });
  }

  void _fold() {
    setState(() {
      _biddingActive = false;
      _feed.insert(0, "You folded. Auction ended.");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161622),
        title: const Text("⚖️ Premium Auction House", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (!_biddingActive)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.gavel, color: Colors.amberAccent, size: 64),
                      const SizedBox(height: 16),
                      const Text("Auction Hall", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text("Bid against AI collectors on rare masterpieces and relics.", style: TextStyle(color: Colors.white60), textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _generateItem,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.amberAccent, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                        child: const Text("Enter Auction & See Lot Item", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Card(
                color: const Color(0xFF1E1E26),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(_itemName ?? "", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text("Est. Value: \$$_estValue", style: const TextStyle(color: Colors.white54)),
                      const Divider(color: Colors.white10, height: 20),
                      Text("Current Bid: \$$_currentBid", style: const TextStyle(color: Colors.amberAccent, fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _placeBid,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: Text("Bid +\$5,000 (Cost: \$${_currentBid + 5000})"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: _fold,
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.redAccent), foregroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: const Text("Fold/Leave"),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E26),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListView.builder(
                    itemCount: _feed.length,
                    itemBuilder: (ctx, i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(_feed[i], style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 5. CASINO SCREEN
// ==========================================
class CasinoScreen extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const CasinoScreen({super.key, required this.character, required this.showMessage});

  @override
  State<CasinoScreen> createState() => _CasinoScreenState();
}

class _CasinoScreenState extends State<CasinoScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F0F13),
        appBar: AppBar(
          backgroundColor: const Color(0xFF161622),
          title: const Text("🎰 Casino Games", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          iconTheme: const IconThemeData(color: Colors.white),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Blackjack"),
              Tab(text: "Slots"),
              Tab(text: "Roulette"),
            ],
            labelColor: Colors.deepOrangeAccent,
            unselectedLabelColor: Colors.white60,
          ),
        ),
        body: TabBarView(
          children: [
            _BlackjackGame(character: widget.character, showMessage: widget.showMessage),
            _SlotsGame(character: widget.character, showMessage: widget.showMessage),
            _RouletteGame(character: widget.character, showMessage: widget.showMessage),
          ],
        ),
      ),
    );
  }
}

class _BlackjackGame extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const _BlackjackGame({required this.character, required this.showMessage});

  @override
  State<_BlackjackGame> createState() => _BlackjackGameState();
}

class _BlackjackGameState extends State<_BlackjackGame> {
  final _random = Random();
  int _bet = 100;
  List<int> _playerHand = [];
  List<int> _dealerHand = [];
  bool _inGame = false;
  String _gameStatus = "Place a bet and deal cards.";

  int _calculateSum(List<int> hand) {
    int sum = 0;
    int aces = 0;
    for (final card in hand) {
      if (card == 1) {
        aces++;
        sum += 11;
      } else if (card >= 10) {
        sum += 10;
      } else {
        sum += card;
      }
    }
    while (sum > 21 && aces > 0) {
      sum -= 10;
      aces--;
    }
    return sum;
  }

  void _dealCards() {
    if (widget.character.cash < _bet) {
      widget.showMessage("Insufficient Cash", "You do not have enough cash to place a bet of \$$_bet.");
      return;
    }
    setState(() {
      widget.character.cash -= _bet;
      _playerHand = [ _drawCard(), _drawCard() ];
      _dealerHand = [ _drawCard(), _drawCard() ];
      _inGame = true;
      _gameStatus = "Cards Dealt. Hit or Stand?";
    });
    // Natural Blackjack check
    if (_calculateSum(_playerHand) == 21) {
      _stand();
    }
  }

  int _drawCard() {
    // Aces are 1
    return 1 + _random.nextInt(13);
  }

  void _hit() {
    if (!_inGame) return;
    setState(() {
      _playerHand.add(_drawCard());
      final sum = _calculateSum(_playerHand);
      if (sum > 21) {
        _inGame = false;
        _gameStatus = "Bust! You lost your \$$_bet bet.";
        widget.character.addLog("I lost \$$_bet playing Blackjack at the casino.");
      }
    });
  }

  void _stand() {
    if (!_inGame) return;
    setState(() {
      // Dealer hits until sum >= 17
      while (_calculateSum(_dealerHand) < 17) {
        _dealerHand.add(_drawCard());
      }
      _inGame = false;
      final playerSum = _calculateSum(_playerHand);
      final dealerSum = _calculateSum(_dealerHand);

      if (playerSum > 21) {
        _gameStatus = "Bust! You lost \$$_bet.";
        widget.character.addLog("I lost \$$_bet playing Blackjack at the casino.");
      } else if (dealerSum > 21 || playerSum > dealerSum) {
        final winnings = _bet * 2;
        widget.character.cash += winnings;
        _gameStatus = "You won! Earned \$$winnings.";
        widget.character.addLog("I won \$$_bet playing Blackjack at the casino.");
      } else if (playerSum == dealerSum) {
        widget.character.cash += _bet; // return bet
        _gameStatus = "Push/Tie! Bet returned.";
      } else {
        _gameStatus = "Dealer wins! You lost \$$_bet.";
        widget.character.addLog("I lost \$$_bet playing Blackjack at the casino.");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Select Bet Amount:", style: TextStyle(color: Colors.white70)),
              DropdownButton<int>(
                value: _bet,
                dropdownColor: const Color(0xFF1E1E26),
                style: const TextStyle(color: Colors.white),
                items: [100, 500, 1000, 5000].map((v) => DropdownMenuItem(value: v, child: Text("\$$v"))).toList(),
                onChanged: _inGame ? null : (v) => setState(() => _bet = v ?? 100),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(_gameStatus, style: const TextStyle(color: Colors.amberAccent, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _buildHandBox("Dealer's Hand", _dealerHand, hideFirstCard: _inGame),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildHandBox("Your Hand", _playerHand, hideFirstCard: false),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _inGame ? _hit : _dealCards,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: Text(_inGame ? "Hit" : "Deal Cards", style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              if (_inGame) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _stand,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.amberAccent, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: const Text("Stand", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHandBox(String title, List<int> hand, {required bool hideFirstCard}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1E1E26), borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: hand.length,
              itemBuilder: (ctx, i) {
                if (i == 0 && hideFirstCard) {
                  return const Card(
                    color: Colors.redAccent,
                    child: Padding(padding: EdgeInsets.all(8), child: Center(child: Text("🂠", style: TextStyle(fontSize: 24, color: Colors.white)))),
                  );
                }
                final val = hand[i];
                final suite = ["♠", "♥", "♦", "♣"][val % 4];
                final label = val == 1 ? "A" : (val > 10 ? ["J", "Q", "K"][val - 11] : "$val");
                return Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: Text(
                        "$label $suite",
                        style: TextStyle(color: (suite == "♥" || suite == "♦") ? Colors.red : Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          if (hand.isNotEmpty)
            Text(
              "Total: ${hideFirstCard ? '?' : _calculateSum(hand)}",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }
}

class _SlotsGame extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const _SlotsGame({required this.character, required this.showMessage});

  @override
  State<_SlotsGame> createState() => _SlotsGameState();
}

class _SlotsGameState extends State<_SlotsGame> {
  final _random = Random();
  final _reels = ["🍒", "🍊", "🍋", "💎", "🔔"];
  List<String> _currentReels = ["🍒", "🍒", "🍒"];
  int _bet = 10;
  bool _spinning = false;

  void _spin() {
    if (widget.character.cash < _bet) {
      widget.showMessage("Insufficient Cash", "You need \$$_bet to spin.");
      return;
    }
    setState(() {
      widget.character.cash -= _bet;
      _spinning = true;
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _currentReels = [
          _reels[_random.nextInt(_reels.length)],
          _reels[_random.nextInt(_reels.length)],
          _reels[_random.nextInt(_reels.length)],
        ];
        _spinning = false;

        // Payout evaluation
        if (_currentReels[0] == _currentReels[1] && _currentReels[1] == _currentReels[2]) {
          final multiplier = _currentReels[0] == "💎" ? 50 : 10;
          final payout = _bet * multiplier;
          widget.character.cash += payout;
          widget.character.addLog("I won a jackpot payout of \$$payout playing Slot Machines.");
          widget.showMessage("JACKPOT!", "Three of a kind! You won \$$payout! (${_currentReels.join(' ')})");
        } else if (_currentReels[0] == _currentReels[1] || _currentReels[1] == _currentReels[2] || _currentReels[0] == _currentReels[2]) {
          final payout = _bet * 2;
          widget.character.cash += payout;
          widget.showMessage("Winner", "Two of a kind! Won \$$payout. (${_currentReels.join(' ')})");
        } else {
          widget.character.addLog("I lost \$$_bet playing slots.");
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSlotReel(_currentReels[0]),
              const SizedBox(width: 12),
              _buildSlotReel(_currentReels[1]),
              const SizedBox(width: 12),
              _buildSlotReel(_currentReels[2]),
            ],
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Bet Size:", style: TextStyle(color: Colors.white70)),
              DropdownButton<int>(
                value: _bet,
                dropdownColor: const Color(0xFF1E1E26),
                style: const TextStyle(color: Colors.white),
                items: [10, 50, 100].map((v) => DropdownMenuItem(value: v, child: Text("\$$v"))).toList(),
                onChanged: _spinning ? null : (v) => setState(() => _bet = v ?? 10),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _spinning ? null : _spin,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrangeAccent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16)),
            child: Text(_spinning ? "Spinning..." : "SPIN REELS", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotReel(String symbol) {
    return Container(
      width: 70,
      height: 90,
      decoration: BoxDecoration(color: const Color(0xFF1E1E26), border: Border.all(color: Colors.amberAccent, width: 2), borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: Text(symbol, style: const TextStyle(fontSize: 40)),
      ),
    );
  }
}

class _RouletteGame extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const _RouletteGame({required this.character, required this.showMessage});

  @override
  State<_RouletteGame> createState() => _RouletteGameState();
}

class _RouletteGameState extends State<_RouletteGame> {
  final _random = Random();
  String _betType = "Red"; // "Red", "Black", "Number"
  int _numberBet = 0;
  int _bet = 50;
  bool _spinning = false;

  void _spinWheel() {
    if (widget.character.cash < _bet) {
      widget.showMessage("Insufficient Cash", "You need \$$_bet to place a bet.");
      return;
    }
    setState(() {
      widget.character.cash -= _bet;
      _spinning = true;
    });

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _spinning = false;
        final outcomeNum = _random.nextInt(37); // 0 to 36
        final isRed = outcomeNum != 0 && (outcomeNum % 2 == 1);
        final colorStr = outcomeNum == 0 ? "Green" : (isRed ? "Red" : "Black");

        bool won = false;
        int payout = 0;

        if (_betType == "Red" && isRed) {
          won = true;
          payout = _bet * 2;
        } else if (_betType == "Black" && !isRed && outcomeNum != 0) {
          won = true;
          payout = _bet * 2;
        } else if (_betType == "Number" && _numberBet == outcomeNum) {
          won = true;
          payout = _bet * 35;
        }

        if (won) {
          widget.character.cash += payout;
          widget.character.addLog("I won \$$payout on Roulette at the Casino.");
          widget.showMessage("Winner!", "Roulette landed on $colorStr $outcomeNum! You won \$$payout!");
        } else {
          widget.character.addLog("I lost my \$$_bet roulette bet.");
          widget.showMessage("Lost", "Roulette landed on $colorStr $outcomeNum. Better luck next time!");
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Bet on Outcome:", style: TextStyle(color: Colors.white70)),
              DropdownButton<String>(
                value: _betType,
                dropdownColor: const Color(0xFF1E1E26),
                style: const TextStyle(color: Colors.white),
                items: ["Red", "Black", "Number"].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                onChanged: (v) => setState(() => _betType = v ?? "Red"),
              ),
            ],
          ),
          if (_betType == "Number") ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Pick Number (0-36):", style: TextStyle(color: Colors.white70)),
                DropdownButton<int>(
                  value: _numberBet,
                  dropdownColor: const Color(0xFF1E1E26),
                  style: const TextStyle(color: Colors.white),
                  items: List.generate(37, (i) => i).map((i) => DropdownMenuItem(value: i, child: Text("$i"))).toList(),
                  onChanged: (v) => setState(() => _numberBet = v ?? 0),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Bet Amount:", style: TextStyle(color: Colors.white70)),
              DropdownButton<int>(
                value: _bet,
                dropdownColor: const Color(0xFF1E1E26),
                style: const TextStyle(color: Colors.white),
                items: [50, 200, 500].map((v) => DropdownMenuItem(value: v, child: Text("\$$v"))).toList(),
                onChanged: (v) => setState(() => _bet = v ?? 50),
              ),
            ],
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: _spinning ? null : _spinWheel,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16)),
            child: Text(_spinning ? "Spinning Wheel..." : "SPIN ROULETTE", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

// ==========================================
// 6. MUSEUM SCREEN
// ==========================================
class MuseumScreen extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const MuseumScreen({super.key, required this.character, required this.showMessage});

  @override
  State<MuseumScreen> createState() => _MuseumScreenState();
}

class _MuseumScreenState extends State<MuseumScreen> {
  void _toggleMuseum() {
    if (widget.character.museumCollection.isEmpty) {
      widget.showMessage("No Exhibits", "Your museum exhibits collection is empty! Add relics before opening it.");
      return;
    }
    setState(() {
      widget.character.museumOpen = !widget.character.museumOpen;
      widget.character.addLog("I toggled my personal museum status to ${widget.character.museumOpen ? 'Open' : 'Closed'}.");
    });
  }

  void _donateExhibit() {
    final collectibles = widget.character.assets.where((a) => a.contains("Artifact")).toList();
    if (collectibles.isEmpty) {
      widget.showMessage("No Relics", "You do not own any auction relics/artifacts. Bid on them in Auction Houses first!");
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E26),
        title: const Text("Donate Relic to Museum", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          height: 200,
          child: ListView(
            children: collectibles.map((c) {
              return ListTile(
                title: Text(c.replaceAll("Artifact: ", ""), style: const TextStyle(color: Colors.white70)),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 14),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    widget.character.assets.remove(c);
                    widget.character.museumCollection.add(c.replaceAll("Artifact: ", ""));
                    widget.character.addLog("I donated the relic '$c' to my personal museum.");
                  });
                  widget.showMessage("Exhibited", "Relic is now on display in your museum gallery!");
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161622),
        title: const Text("🏛️ Personal Collectibles Museum", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E26),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Museum Status:", style: TextStyle(color: Colors.white70, fontSize: 16)),
                    Switch(
                      value: widget.character.museumOpen,
                      activeThumbColor: Colors.purpleAccent,
                      onChanged: (v) => _toggleMuseum(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Ticket Entrance Fee:", style: TextStyle(color: Colors.white70)),
                    Row(
                      children: [
                        IconButton(onPressed: () => setState(() => widget.character.museumTicketPrice = max(5, widget.character.museumTicketPrice - 5)), icon: const Icon(Icons.remove, color: Colors.white)),
                        Text("\$${widget.character.museumTicketPrice}", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                        IconButton(onPressed: () => setState(() => widget.character.museumTicketPrice = min(100, widget.character.museumTicketPrice + 5)), icon: const Icon(Icons.add, color: Colors.white)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("CURRENT GALLERY EXHIBITS", style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
              TextButton.icon(
                onPressed: _donateExhibit,
                icon: const Icon(Icons.add, color: Colors.purpleAccent),
                label: const Text("Donate Relic", style: TextStyle(color: Colors.purpleAccent)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (widget.character.museumCollection.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Text("Museum exhibit displays are empty. Donate items to draw visitors!", style: TextStyle(color: Colors.white38), textAlign: TextAlign.center)),
            )
          else
            ...widget.character.museumCollection.map((exhibit) => Card(
              color: const Color(0xFF1E1E26),
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.collections, color: Colors.purpleAccent),
                title: Text(exhibit, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )),
        ],
      ),
    );
  }
}

// ==========================================
// 7. RACE CAR GARAGE SCREEN
// ==========================================
class RaceCarGarageScreen extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const RaceCarGarageScreen({super.key, required this.character, required this.showMessage});

  @override
  State<RaceCarGarageScreen> createState() => _RaceCarGarageScreenState();
}

class _RaceCarGarageScreenState extends State<RaceCarGarageScreen> {
  final _random = Random();

  void _buyRacecar(String name, int price) {
    if (widget.character.cash < price) {
      widget.showMessage("Insufficient Cash", "You need \$$price to purchase this racecar.");
      return;
    }
    setState(() {
      widget.character.cash -= price;
      widget.character.raceCars.add({
        "name": name,
        "engine": 1,
        "tires": 1,
        "aero": 1,
        "wins": 0,
      });
      widget.character.addLog("I acquired a custom track-ready racecar: $name.");
    });
    widget.showMessage("Car Added to Garage", "You bought a $name. Go upgrade and race!");
  }

  void _upgrade(Map<String, dynamic> car, String part, int upgradeCost) {
    if (widget.character.cash < upgradeCost) {
      widget.showMessage("Insufficient Cash", "Requires \$$upgradeCost to perform this upgrade.");
      return;
    }
    final currentLvl = car[part] as int;
    if (currentLvl >= 5) {
      widget.showMessage("Max Upgrade", "This parts level is already at maximum level 5!");
      return;
    }
    setState(() {
      widget.character.cash -= upgradeCost;
      car[part] = currentLvl + 1;
      widget.character.addLog("I upgraded the $part parts on my racecar ${car['name']} to Level ${car[part]}.");
    });
    widget.showMessage("Upgrade Complete", "Successfully installed Level ${car[part]} parts! (-\$$upgradeCost)");
  }

  void _race(Map<String, dynamic> car) {
    final engine = car["engine"] as int;
    final tires = car["tires"] as int;
    final aero = car["aero"] as int;
    final speedPower = engine * 3 + tires * 2 + aero * 2; // out of 35 max

    setState(() {
      _random.nextInt(100);
    });

    final oppPower = 5 + _random.nextInt(25);
    final isWin = speedPower >= oppPower;

    if (isWin) {
      setState(() {
        car["wins"] = (car["wins"] as int) + 1;
        widget.character.cash += 50000;
        widget.character.changeStats(happinessChange: 15);
        widget.character.addLog("I entered a professional drag racing tournament with my ${car['name']} and won first place!");
      });
      widget.showMessage("VICTORY!", "You out-accelerated the competition and won \$50,000 cash prizes!");
    } else {
      setState(() {
        widget.character.changeStats(happinessChange: -10);
        widget.character.addLog("I crashed out during a drag race in my ${car['name']}.");
      });
      widget.showMessage("Defeat", "You lost the race. Your opponent was faster. Upgrade your vehicle parts!");
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F0F13),
        appBar: AppBar(
          backgroundColor: const Color(0xFF161622),
          title: const Text("🏎️ Race Car Garage", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          iconTheme: const IconThemeData(color: Colors.white),
          bottom: const TabBar(
            tabs: [
              Tab(text: "My Garage"),
              Tab(text: "Dealership"),
            ],
            labelColor: Colors.redAccent,
            unselectedLabelColor: Colors.white60,
          ),
        ),
        body: TabBarView(
          children: [
            // MY GARAGE TAB
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.character.raceCars.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(child: Text("You do not own any race cars yet. Check Dealership!", style: TextStyle(color: Colors.white38))),
                  )
                else
                  ...widget.character.raceCars.map((car) => Card(
                    color: const Color(0xFF1E1E26),
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(car["name"] as String, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              Text("Wins: ${car['wins']}", style: const TextStyle(color: Colors.amberAccent)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text("Engine: Level ${car['engine']}/5", style: const TextStyle(color: Colors.white70)),
                          Text("Tires: Level ${car['tires']}/5", style: const TextStyle(color: Colors.white70)),
                          Text("Aero/Body: Level ${car['aero']}/5", style: const TextStyle(color: Colors.white70)),
                          const Divider(color: Colors.white10, height: 20),
                          Wrap(
                            spacing: 8,
                            children: [
                              ElevatedButton(onPressed: () => _upgrade(car, "engine", 10000), style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.shade700), child: const Text("Engine (\$10k)")),
                              ElevatedButton(onPressed: () => _upgrade(car, "tires", 5000), style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.shade700), child: const Text("Tires (\$5k)")),
                              ElevatedButton(onPressed: () => _upgrade(car, "aero", 8000), style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.shade700), child: const Text("Aero (\$8k)")),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () => _race(car),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent.shade700, minimumSize: const Size(double.infinity, 44)),
                            icon: const Icon(Icons.flag),
                            label: const Text("ENTER TOURNAMENT RACE"),
                          ),
                        ],
                      ),
                    ),
                  )),
              ],
            ),
            // DEALERSHIP TAB
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildDealershipRow("Formula One Speedster", 350000),
                _buildDealershipRow("GT Custom Track Racer", 80000),
                _buildDealershipRow("Superdrift Spec-1 Silvia", 120000),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDealershipRow(String name, int price) {
    return Card(
      color: const Color(0xFF1E1E26),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text("Price: \$$price", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
              ],
            ),
            ElevatedButton(
              onPressed: () => _buyRacecar(name, price),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text("Buy"),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 8. ZOO SCREEN
// ==========================================
class ZooScreen extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const ZooScreen({super.key, required this.character, required this.showMessage});

  @override
  State<ZooScreen> createState() => _ZooScreenState();
}

class _ZooScreenState extends State<ZooScreen> {
  void _toggleZoo() {
    if (widget.character.zooAnimals.isEmpty) {
      widget.showMessage("No Animals", "Purchase wild animals before opening your safari zoo!");
      return;
    }
    setState(() {
      widget.character.zooOpen = !widget.character.zooOpen;
      widget.character.addLog("I toggled my personal zoo status to ${widget.character.zooOpen ? 'Open' : 'Closed'}.");
    });
  }

  void _buyAnimal(String species, int price) {
    if (widget.character.cash < price) {
      widget.showMessage("Insufficient Cash", "You need \$$price to buy a $species.");
      return;
    }
    setState(() {
      widget.character.cash -= price;
      widget.character.zooAnimals.add({
        "species": species,
        "wellness": 100,
      });
      widget.character.addLog("I purchased a wild $species for my zoo safari.");
    });
    widget.showMessage("Animal Acquired", "You bought a wild $species! Go feed it to keep it healthy.");
  }

  void _careAnimal(Map<String, dynamic> animal, bool medical) {
    final cost = medical ? 2000 : 500;
    if (widget.character.cash < cost) {
      widget.showMessage("Insufficient Cash", "You do not have enough cash.");
      return;
    }
    setState(() {
      widget.character.cash -= cost;
      animal["wellness"] = min(100, (animal["wellness"] as int) + (medical ? 35 : 12));
    });
    widget.showMessage("Wellness Restored", "Your ${animal['species']} looks happier now.");
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F0F13),
        appBar: AppBar(
          backgroundColor: const Color(0xFF161622),
          title: const Text("🦁 Exotic Zoo Safari", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          iconTheme: const IconThemeData(color: Colors.white),
          bottom: const TabBar(
            tabs: [
              Tab(text: "My Animals"),
              Tab(text: "Buy Beasts"),
            ],
            labelColor: Colors.orangeAccent,
            unselectedLabelColor: Colors.white60,
          ),
        ),
        body: TabBarView(
          children: [
            // MY ANIMALS TAB
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Safaris Status:", style: TextStyle(color: Colors.white70, fontSize: 16)),
                          Switch(
                            value: widget.character.zooOpen,
                            activeThumbColor: Colors.orangeAccent,
                            onChanged: (v) => _toggleZoo(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Ticket Price:", style: TextStyle(color: Colors.white70)),
                          Row(
                            children: [
                              IconButton(onPressed: () => setState(() => widget.character.zooTicketPrice = max(5, widget.character.zooTicketPrice - 5)), icon: const Icon(Icons.remove, color: Colors.white)),
                              Text("\$${widget.character.zooTicketPrice}", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                              IconButton(onPressed: () => setState(() => widget.character.zooTicketPrice = min(100, widget.character.zooTicketPrice + 5)), icon: const Icon(Icons.add, color: Colors.white)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (widget.character.zooAnimals.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: Text("You do not own any zoo animals yet.", style: TextStyle(color: Colors.white38))),
                  )
                else
                  ...widget.character.zooAnimals.map((animal) => Card(
                    color: const Color(0xFF1E1E26),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(animal["species"] as String, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              Text("Wellness: ${animal['wellness']}%", style: TextStyle(color: (animal['wellness'] as int) > 50 ? Colors.greenAccent : Colors.redAccent)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              ElevatedButton(onPressed: () => _careAnimal(animal, false), style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent.shade700), child: const Text("Feed (\$500)")),
                              const SizedBox(width: 10),
                              ElevatedButton(onPressed: () => _careAnimal(animal, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent.shade700), child: const Text("Vet Care (\$2k)")),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
              ],
            ),
            // BUY BEASTS TAB
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildBeastRow("African Lion", 25000),
                _buildBeastRow("Giant Panda Bear", 80000),
                _buildBeastRow("Wild Nile Crocodile", 15000),
                _buildBeastRow("Silverback Gorilla", 45000),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBeastRow(String species, int price) {
    return Card(
      color: const Color(0xFF1E1E26),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(species, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text("Price: \$$price", style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
              ],
            ),
            ElevatedButton(
              onPressed: () => _buyAnimal(species, price),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
              child: const Text("Purchase"),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 9. BELONGINGS SCREEN
// ==========================================
class BelongingsScreen extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const BelongingsScreen({super.key, required this.character, required this.showMessage});

  @override
  State<BelongingsScreen> createState() => _BelongingsScreenState();
}

class _BelongingsScreenState extends State<BelongingsScreen> {
  void _interactAsset(String asset) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E26),
        title: Text(asset, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text("What would you like to do with this asset?"),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Wear or drive/enjoy asset
              setState(() {
                widget.character.changeStats(happinessChange: 15);
                widget.character.addLog("I used/enjoyed my $asset.");
              });
              widget.showMessage("Asset Used", "You went for a ride or wore it proudly. (+15% Happiness)");
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            child: const Text("Interact/Use"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Sell asset
              final rand = Random();
              final cashValue = 5000 + rand.nextInt(35000);
              setState(() {
                widget.character.assets.remove(asset);
                widget.character.cash += cashValue;
                widget.character.addLog("I liquidated/sold my $asset for \$$cashValue.");
              });
              widget.showMessage("Asset Sold", "Liquidated for \$$cashValue cash!");
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent.shade700),
            child: const Text("Liquidate/Sell"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _giftAsset(asset);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
            child: const Text("Gift Asset"),
          ),
        ],
      ),
    );
  }

  void _giftAsset(String asset) {
    if (widget.character.relationships.isEmpty) {
      widget.showMessage("No Contacts", "You do not have any active relationships to gift items to.");
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E26),
        title: const Text("Choose Recipient", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          height: 200,
          child: ListView(
            children: widget.character.relationships.map((rel) {
              return ListTile(
                title: Text(rel.name, style: const TextStyle(color: Colors.white70)),
                subtitle: Text(rel.type, style: const TextStyle(color: Colors.white30, fontSize: 11)),
                trailing: const Icon(Icons.card_giftcard, color: Colors.pinkAccent),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    widget.character.assets.remove(asset);
                    rel.relationshipLevel = min(100, rel.relationshipLevel + 25);
                    widget.character.addLog("I gifted my asset '$asset' to my ${rel.type.toLowerCase()} ${rel.name}.");
                  });
                  widget.showMessage("Gift Sent", "They absolutely loved the gift! (+Relationship level)");
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161622),
        title: const Text("💼 Belongings & Portfolio", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.character.assets.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Center(child: Text("You do not own any custom assets, houses, or collectibles.", style: TextStyle(color: Colors.white38), textAlign: TextAlign.center)),
            )
          else
            ...widget.character.assets.map((asset) => Card(
              color: const Color(0xFF1E1E26),
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.inventory, color: Colors.pinkAccent),
                title: Text(asset, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: const Text("Tap to interact, gift, or sell", style: TextStyle(color: Colors.white38, fontSize: 11)),
                trailing: const Icon(Icons.more_vert, color: Colors.white70),
                onTap: () => _interactAsset(asset),
              ),
            )),
        ],
      ),
    );
  }
}

// ==========================================
// 10. SOCIAL MEDIA SCREEN
// ==========================================
class SocialMediaScreen extends StatefulWidget {
  final Character character;
  final Function(String, String) showMessage;

  const SocialMediaScreen({super.key, required this.character, required this.showMessage});

  @override
  State<SocialMediaScreen> createState() => _SocialMediaScreenState();
}

class _SocialMediaScreenState extends State<SocialMediaScreen> {
  final _random = Random();

  void _signup(String platform) {
    setState(() {
      widget.character.socialAccounts[platform] = true;
      widget.character.socialFollowers[platform] = 100;
      widget.character.addLog("I created a new social media channel on $platform.");
    });
    widget.showMessage("Welcome to $platform", "Account created successfully with 100 starting followers!");
  }

  void _postContent(String platform) {
    final options = ["Vlog", "Dance cover", "Gaming stream", "Comedy sketch", "Q&A session"];
    final chosenType = options[_random.nextInt(options.length)];

    final followerGain = 500 + _random.nextInt(3500);
    setState(() {
      final current = widget.character.socialFollowers[platform] ?? 0;
      widget.character.socialFollowers[platform] = current + followerGain;
      widget.character.changeStats(happinessChange: 8);
      widget.character.addLog("I uploaded a new $chosenType video on $platform and gained $followerGain followers.");
    });
    widget.showMessage("Video Uploaded", "Your $chosenType video went viral! Gained $followerGain new subscribers.");
  }

  void _buyFollowers(String platform) {
    if (widget.character.cash < 1000) {
      widget.showMessage("Insufficient Cash", "Buying followers costs \$1,000.");
      return;
    }

    final caught = _random.nextInt(100) < 15; // 15% ban chance
    if (caught) {
      setState(() {
        widget.character.cash -= 1000;
        widget.character.socialAccounts[platform] = false;
        widget.character.socialFollowers[platform] = 0;
        widget.character.changeStats(happinessChange: -20);
        widget.character.addLog("I was caught purchasing fake bots on $platform and my account was permanently suspended.");
      });
      widget.showMessage("ACCOUNT BANNED", "Busted! The platform moderators detected bot activity and deleted your account.");
    } else {
      setState(() {
        widget.character.cash -= 1000;
        final current = widget.character.socialFollowers[platform] ?? 0;
        widget.character.socialFollowers[platform] = current + 10000;
        widget.character.addLog("I paid \$1,000 to purchase 10,000 bot followers on $platform.");
      });
      widget.showMessage("Delivery Complete", "Added 10,000 fake subscribers to your profile!");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161622),
        title: const Text("📱 Social Media Hub", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: widget.character.socialAccounts.keys.map((platform) {
          final active = widget.character.socialAccounts[platform] ?? false;
          final followers = widget.character.socialFollowers[platform] ?? 0;

          return Card(
            color: const Color(0xFF1E1E26),
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(platform, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(active ? "$followers Followers" : "Not Registered", style: TextStyle(color: active ? Colors.cyanAccent : Colors.white30, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (!active)
                    ElevatedButton(
                      onPressed: () => _signup(platform),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent.shade700, foregroundColor: Colors.white),
                      child: const Text("Register Account"),
                    )
                  else
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () => _postContent(platform),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent.shade700, foregroundColor: Colors.white),
                          child: const Text("Post Video/Vlog"),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => _buyFollowers(platform),
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.cyanAccent), foregroundColor: Colors.cyanAccent),
                          child: const Text("Buy Followers (\$1k)"),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
