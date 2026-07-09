import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'package:get_slip_mobile_application/core/utils/receipt_parser.dart';
import 'package:get_slip_mobile_application/models/models.dart';

class ReceiptOcrService {
  ReceiptOcrService({TextRecognizer? recognizer})
      : _recognizer = recognizer ?? TextRecognizer();

  final TextRecognizer _recognizer;

  Future<ParsedReceipt> parseReceiptImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizedText = await _recognizer.processImage(inputImage);
    return ReceiptParser.parse(recognizedText.text);
  }

  Future<ParsedReceipt> parseReceiptFile(File file) async {
    return parseReceiptImage(file.path);
  }

  Future<void> dispose() async {
    await _recognizer.close();
  }
}
