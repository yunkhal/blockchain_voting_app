import 'dart:math';

class IDGenerator {
  static String generateVoterId() {
    final rand = Random();
    return "VOT-${DateTime.now().millisecondsSinceEpoch}-${rand.nextInt(9999)}";
  }
}
