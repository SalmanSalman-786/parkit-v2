import 'package:flutter/material.dart';

class ScanResult {
  final String imagePath;

  final Rect guideRect;

  final Size previewSize;

  const ScanResult({
    required this.imagePath,
    required this.guideRect,
    required this.previewSize,
  });
}