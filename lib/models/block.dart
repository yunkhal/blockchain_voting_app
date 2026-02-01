class Block {
   int index;
     final String timestamp; 
     final String voterHash; 
     final String candidate; 
     final  String previousHash; 
     final String currentHash; 
    
    Block({ 
      required this.index, 
     required this.timestamp, 
     required this.voterHash, 
     required this.candidate, 
     required this.previousHash, 
     required this.currentHash, });

     Map<String, dynamic> toMap() {
        return {
        'index': index,
        'timestamp': timestamp,
        'voterHash': voterHash,
        'candidate': candidate, 
        'previousHash': previousHash, 'currentHash': currentHash, }; } }