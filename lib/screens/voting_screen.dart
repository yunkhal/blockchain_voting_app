import 'package:flutter/material.dart';
import 'package:blockchain_voting/database/db_helper.dart';
import 'package:blockchain_voting/security/pin_service.dart';
import 'package:blockchain_voting/utils/hash_util.dart';
import 'package:sqflite/sqflite.dart';

class VoteScreen extends StatefulWidget {
  const VoteScreen({super.key});

  @override
  State<VoteScreen> createState() => _VoteScreenState();
}

class _VoteScreenState extends State<VoteScreen> {
  final TextEditingController _voterIdController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();

  String? selectedOption;

  // Map blind options to real candidates
  final Map<String, String> candidateMap = {
    'Option 1': 'Alice',
    'Option 2': 'Bob',
    'Option 3': 'Charlie',
  };

  Future<void> castVote() async {
    final db = await DBHelper.database;
    String voterId = _voterIdController.text.trim();
    String pin = _pinController.text.trim();

    if (voterId.isEmpty || pin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Voter ID and PIN are required')),
      );
      return;
    }

    final voters = await db.query(
      'voters',
      where: 'voterId = ?',
      whereArgs: [voterId],
    );

    if (voters.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Voter not found')),
      );
      return;
    }

    final voter = voters.first;

    final pinHash = voter['pinHash'] as String? ?? '';
    if (!PinService.verify(pin, pinHash)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect PIN')),
      );
      return;
    }

    final hasVoted = voter['hasVoted'] as int? ?? 0;
    if (hasVoted == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Voter has already voted')),
      );
      return;
    }

    if (selectedOption == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an option')),
      );
      return;
    }

    final candidate = candidateMap[selectedOption] ?? 'Unknown';

    final previousBlock = await db.query(
      'blockchain',
      orderBy: 'id DESC',
      limit: 1,
    );
    final previousHash = previousBlock.isNotEmpty
        ? previousBlock.first['currentHash'] as String? ?? '0'
        : '0';
    final timestamp = DateTime.now().toIso8601String();
    final voterHash = voter['voterHash'] as String? ?? '';
    final blockIndex = (previousBlock.isNotEmpty
            ? previousBlock.first['blockIndex'] as int? ?? 0
            : 0) +
        1;

    final dataToHash = '$blockIndex$timestamp$voterHash$candidate$previousHash';
    final currentHash = HashUtil.generateHash(dataToHash);

    // Insert vote
    await db.insert('blockchain', {
      'blockIndex': blockIndex,
      'timestamp': timestamp,
      'voterHash': voterHash,
      'candidate': candidate,
      'previousHash': previousHash,
      'currentHash': currentHash,
    });

    // Update voter as voted
    await db.update(
      'voters',
      {'hasVoted': 1},
      where: 'voterId = ?',
      whereArgs: [voterId],
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Vote recorded successfully ✅')),
    );

    _voterIdController.clear();
    _pinController.clear();
    setState(() {
      selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cast Vote')),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          children: [
            TextField(
              controller: _voterIdController,
              decoration: const InputDecoration(labelText: 'Voter ID'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _pinController,
              decoration: const InputDecoration(labelText: 'Voter PIN'),
              obscureText: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            const Text('Select an Option (Blind):'),
            Column(
              children: candidateMap.keys
                  .map(
                    (opt) => RadioListTile<String>(
                      title: Text(opt),
                      value: opt,
                      groupValue: selectedOption,
                      onChanged: (val) {
                        setState(() {
                          selectedOption = val;
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: castVote,
              child: const Text('Cast Vote'),
            ),
          ],
        ),
      ),
    );
  }
}
