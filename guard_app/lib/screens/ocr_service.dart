import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:guard_app/utils/app_logger.dart';

class OCRService {
  static Future<String?> readVehicleNumber(String imagePath) async {
    final inputImage = InputImage.fromFile(File(imagePath));

    final recognizer = TextRecognizer();

    try {
      final recognized = await recognizer.processImage(inputImage);

      AppLogger.info("OCR started");

      String allText = "";

      for (final block in recognized.blocks) {
        AppLogger.info("OCR Block: ${block.text}");

        for (final line in block.lines) {
          AppLogger.info("OCR Line: ${line.text}");
          allText += "${line.text} ";
        }
      }

      allText = allText.toUpperCase();

      allText = allText
          .replaceAll("IND", "")
          .replaceAll("INDIA", "")
          .replaceAll("-", "")
          .replaceAll(".", "")
          .replaceAll(" ", "")
          .replaceAll("\n", "");

      AppLogger.info("OCR Cleaned Text: $allText");

      final patterns = [
        // Example: KL24Q5214
        RegExp(r'[A-Z]{2}[0-9]{1,2}[A-Z]{1,3}[0-9]{1,4}'),

        // Example: BH12AB1234
        RegExp(r'BH[0-9]{2}[A-Z]{1,2}[0-9]{4}'),
      ];

      for (final pattern in patterns) {
        final match = pattern.firstMatch(allText);

        if (match != null) {
          AppLogger.info(
            "Vehicle number detected: ${match.group(0)}",
          );

          return match.group(0);
        }
      }

      AppLogger.info("No vehicle number detected");

      return null;
    } catch (e, stackTrace) {
      AppLogger.error(
        "OCR failed",
        e,
        stackTrace,
      );

      return null;
    } finally {
      await recognizer.close();
    }
  }
}