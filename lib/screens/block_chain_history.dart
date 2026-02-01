import 'package:flutter/material.dart';
import 'package:blockchain_voting/database/db_helper.dart';
import '../utils/blockchain_helper.dart';
import '../utils/export_helper.dart';

class BlockchainHistoryScreen extends StatefulWidget {
  const BlockchainHistoryScreen({super.key});

  @override
  State<BlockchainHistoryScreen> createState() => _BlockchainHistoryScreenState();
}

class _BlockchainHistoryScreenState extends State<BlockchainHistoryScreen> {
  List<Block> blocks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBlockchain();
  }

  Future<void> fetchBlockchain() async {
    setState(() => isLoading = true);

    final db = await DBHelper.database;
    final blockRecords = await db.query('blockchain', orderBy: 'blockIndex ASC');

    final chain = blockRecords.map((b) {
      return Block(
        index: b['blockIndex'] as int,
        timestamp: b['timestamp'] as String,
        voterHash: b['voterHash'] as String,
        candidate: b['candidate'] as String,
        previousHash: b['previousHash'] as String,
        currentHash: b['currentHash'] as String,
      );
    }).toList();

    setState(() {
      blocks = chain;
      isLoading = false;
    });
  }

  Future<void> exportBlockchain() async {
    final db = await DBHelper.database;
    final blockRecords = await db.query('blockchain', orderBy: 'blockIndex ASC');

    await exportToCSV(blockRecords);
    await exportToJSON(blockRecords);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Blockchain exported successfully! ✅')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blockchain History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export Blockchain',
            onPressed: exportBlockchain,
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : blocks.isEmpty
              ? const Center(child: Text('Blockchain is empty'))
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: blocks.length,
                  itemBuilder: (context, index) {
                    final block = blocks[index];
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ExpansionTile(
                        title: Text(
                          'Block #${block.index} - ${block.candidate}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          block.timestamp,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Voter Hash: ${block.voterHash}'),
                                const SizedBox(height: 4),
                                Text('Previous Hash: ${block.previousHash}'),
                                const SizedBox(height: 4),
                                Text('Current Hash: ${block.currentHash}'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: fetchBlockchain,
        child: const Icon(Icons.refresh),
        tooltip: 'Refresh Blockchain',
      ),
    );
  }
}
