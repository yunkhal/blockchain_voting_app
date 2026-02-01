import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockchain_voting/database/db_helper.dart';
import 'package:blockchain_voting/screens/register_screen.dart';
import 'package:blockchain_voting/screens/voting_screen.dart';
import 'package:blockchain_voting/screens/result_screen.dart';
import 'package:blockchain_voting/screens/theme_screen.dart'; 
import 'package:blockchain_voting/theme/theme_provider.dart';  

void main() {
  WidgetsFlutterBinding.ensureInitialized(); 
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const BlockchainVotingApp(),
    ),
  );
}

class BlockchainVotingApp extends StatelessWidget {
  const BlockchainVotingApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Blockchain Voting',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int totalVoters = 0;
  int votesCast = 0;
  bool isLoading = true;

  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _progressAnimation = Tween<double>(begin: 0, end: 0).animate(_controller);
    fetchStats();
  }

  Future<void> fetchStats() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final db = await DBHelper.database;
      final voters = await db.query('voters');
      final votes = await db.query('voters', where: 'hasVoted = ?', whereArgs: [1]);

      totalVoters = voters.length;
      votesCast = votes.length;

      final percent = totalVoters == 0 ? 0.0 : votesCast / totalVoters;
      
      _progressAnimation = Tween<double>(begin: 0, end: percent).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
    } catch (e) {
      debugPrint('Error: $e');
    }

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> navigateAndRefresh(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    fetchStats(); // Refresh stats after returning
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blockchain Voting'),
        actions: [
          IconButton(
            icon: const Icon(Icons.color_lens),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ThemeScreen())),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background
          Container(color: Colors.black87), 
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Dashboard', style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _statCard('Voters', totalVoters, Colors.blue),
                            _statCard('Votes', votesCast, Colors.green),
                          ],
                        ),
                        const SizedBox(height: 30),
                        AnimatedBuilder(
                          animation: _progressAnimation,
                          builder: (context, child) {
                            return Column(
                              children: [
                                LinearProgressIndicator(
                                  value: _progressAnimation.value,
                                  minHeight: 15,
                                  backgroundColor: Colors.white24,
                                  color: Colors.amber,
                                ),
                                const SizedBox(height: 8),
                                Text('Progress: ${(_progressAnimation.value * 100).toStringAsFixed(1)}%', style: const TextStyle(color: Colors.white)),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 40),
                        // Navigation buttons
                        _actionButton('Register Voter', Colors.blue, () => navigateAndRefresh(Registers())),
                        const SizedBox(height: 15),
                        _actionButton('Cast Vote', Colors.green, () => navigateAndRefresh(const VoteScreen())),
                        const SizedBox(height: 15),
                        _actionButton('View Results', Colors.amber, () => navigateAndRefresh(const ResultScreen())),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, int value, Color color) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withOpacity(0.8), borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.white)),
          Text(value.toString(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _actionButton(String label, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 18, color: Colors.white)),
    );
  }
}
