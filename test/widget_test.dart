import 'package:flutter/material.dart';
import 'package:blockchain_voting/screens/register_screen.dart';
import 'package:blockchain_voting/screens/voting_screen.dart';
import 'package:blockchain_voting/screens/result_screen.dart';

void main() {
  runApp(const BlockchainVotingApp());
}

// Root app widget
class BlockchainVotingApp extends StatelessWidget {
  const BlockchainVotingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blockchain Voting',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}

// Home screen with navigation to Register, Vote, Results
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Blockchain Voting')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Register Voter Button
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegisterScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              child: const Text('Register Voter', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 20),

            // Cast Vote Button
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    // Pass a default name or a value from input
                    builder: (_) => const VoteScreen()
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              child: const Text('Cast Vote', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 20),

            // View Results Button
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ResultScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              child: const Text('View Results', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
