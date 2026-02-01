import 'package:flutter/material.dart';
import 'package:blockchain_voting/database/db_helper.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  Future<Map<String, int>> getResults() async {
    final db = await DBHelper.database;
    final votes = await db.query('blockchain');
    Map<String, int> results = {};
    for (var v in votes) {
      String candidate = v['candidate'] as String;
      results[candidate] = (results[candidate] ?? 0) + 1;
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Results')),
      body: FutureBuilder<Map<String, int>>(
        future: getResults(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.isEmpty) return const Center(child: Text('No votes cast yet.'));
          
          return ListView(
            padding: const EdgeInsets.all(20),
            children: snapshot.data!.entries.map((e) => Card(
              child: ListTile(title: Text(e.key), trailing: Text(e.value.toString())),
            )).toList(),
          );
        },
      ),
    );
  }
}