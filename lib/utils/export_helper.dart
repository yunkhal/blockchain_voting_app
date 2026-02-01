import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

Future<void> exportToCSV(List<Map<String, dynamic>> data) async {
  String csvData = '';
  for (var row in data) {
    csvData += row.values.join(',') + '\n';
  }
  final directory = await getApplicationDocumentsDirectory();
  final path = '${directory.path}/voting_results.csv';
  final file = File(path);
  await file.writeAsString(csvData);
  print("CSV saved to $path");
}

Future<void> exportToJSON(List<Map<String, dynamic>> data) async {
  final jsonData = json.encode(data);
  final directory = await getApplicationDocumentsDirectory();
  final path = '${directory.path}/voting_results.json';
  final file = File(path);
  await file.writeAsString(jsonData);
  print("JSON saved to $path");
}
