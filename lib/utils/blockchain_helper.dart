// blockchain_helper.dart

import 'dart:convert';
import 'package:crypto/crypto.dart';

class Block {
  final int index;
  final String timestamp;
  final String voterHash;
  final String candidate;
  final String previousHash;
  final String currentHash;

  Block({
    required this.index,
    required this.timestamp,
    required this.voterHash,
    required this.candidate,
    required this.previousHash,
    required this.currentHash,
  });
}

class BlockchainHelper {
  final List<Block> _chain = [];

  // Example: add a block (you probably already have this)
  Block addBlock(String voterHash, String candidate) {
    final prevHash = _chain.isEmpty ? '0' : _chain.last.currentHash;
    final index = _chain.length;
    final timestamp = DateTime.now().toIso8601String();
    final hash = _generateHash(index, timestamp, voterHash, candidate, prevHash);

    final block = Block(
      index: index,
      timestamp: timestamp,
      voterHash: voterHash,
      candidate: candidate,
      previousHash: prevHash,
      currentHash: hash,
    );
    _chain.add(block);
    return block;
  }

  // Compute SHA256 hash
  String _generateHash(int index, String timestamp, String voterHash, String candidate, String prevHash) {
    final bytes = utf8.encode('$index$timestamp$voterHash$candidate$prevHash');
    return sha256.convert(bytes).toString();
  }

  // Verify blockchain integrity
  bool verifyChain(List<Block> chain) {
    for (int i = 1; i < chain.length; i++) {
      final prev = chain[i - 1];
      final curr = chain[i];
      // check previous hash matches
      if (curr.previousHash != prev.currentHash) return false;
      // check current hash is correct
      final hash = _generateHash(
        curr.index,
        curr.timestamp,
        curr.voterHash,
        curr.candidate,
        curr.previousHash,
      );
      if (curr.currentHash != hash) return false;
    }
    return true;
  }
}
