import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load(fileName: ".env");
  final apiKey = dotenv.env['GEMINI_API_KEY'];
  if (apiKey == null) {
    print('No API key');
    exit(1);
  }
  
  // Actually older google_generative_ai doesn't have listModels on GenerativeModel, it's not present. 
  // Wait, wait, let's curl the REST API directly instead to see what models exist!
}
