import 'package:flutter/material.dart';
import 'package:blockchain_voting/database/db_helper.dart';
import 'package:blockchain_voting/security/pin_service.dart'; // if you hash pins

class Registers extends StatefulWidget {
  const Registers({super.key});

  @override
  State<Registers> createState() => _RegistersState();
}

class _RegistersState extends State<Registers> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _voterIdController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();

  Future<void> registerVoter() async {
    final name = _nameController.text.trim();
    final voterId = _voterIdController.text.trim();
    final pin = _pinController.text.trim();

    if (name.isEmpty || voterId.isEmpty || pin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All fields are required')),
      );
      return;
    }

    final db = await DBHelper.database;

    // Check if voterId already exists
    final existing = await db.query(
      'voters',
      where: 'voterId = ?',
      whereArgs: [voterId],
    );
    if (existing.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Voter ID already exists')),
      );
      return;
    }

    // Hash PIN before saving
    final pinHash = PinService.hash(pin);

    // Create a simple voter hash
    final voterHash = voterId + DateTime.now().millisecondsSinceEpoch.toString();

    await db.insert('voters', {
      'name': name,
      'voterId': voterId,
      'pinHash': pinHash,
      'voterHash': voterHash,
      'hasVoted': 0,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voter registered successfully ✅')),
    );

    // Clear fields
    _nameController.clear();
    _voterIdController.clear();
    _pinController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Voter')),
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
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 10),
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
            ElevatedButton(
              onPressed: registerVoter,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Register Voter', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
