import 'dart:io';

import 'package:image/image.dart' as img;

import '../models/scan_result.dart';

import 'package:guard_app/utils/app_logger.dart';

class ImageCropService {
  static Future<String> cropImage(ScanResult result) async {
    final bytes = await File(result.imagePath).readAsBytes();

    final original = img.decodeImage(bytes);

    if (original == null) {
      throw Exception("Unable to decode image");
    }

    final imageWidth = original.width.toDouble();
    final imageHeight = original.height.toDouble();

    final previewWidth = result.previewSize.width;
    final previewHeight = result.previewSize.height;

    // Scale from preview → captured image
    final scaleX = imageWidth / previewWidth;
    final scaleY = imageHeight / previewHeight;

    int cropX = (result.guideRect.left * scaleX).round();
    int cropY = (result.guideRect.top * scaleY).round();
    int cropWidth = (result.guideRect.width * scaleX).round();
    int cropHeight = (result.guideRect.height * scaleY).round();

    // Keep crop inside image bounds
    if (cropX < 0) cropX = 0;
    if (cropY < 0) cropY = 0;

    if (cropX + cropWidth > original.width) {
      cropWidth = original.width - cropX;
    }

    if (cropY + cropHeight > original.height) {
      cropHeight = original.height - cropY;
    }

    if (cropWidth <= 0 || cropHeight <= 0) {
      throw Exception("Invalid crop area");
    }

    final cropped = img.copyCrop(
      original,
      x: cropX,
      y: cropY,
      width: cropWidth,
      height: cropHeight,
    );

    final outputPath = "${result.imagePath}_cropped.jpg";

    await File(outputPath).writeAsBytes(img.encodeJpg(cropped, quality: 100));

    AppLogger.info("Image cropped successfully");

    return outputPath;
  }
}
