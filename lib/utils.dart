import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'package:url_launcher/url_launcher.dart';

class Utils {
  // Capture widget as image
  static Future<File?> captureWidgetAsImage(GlobalKey key) async {
    try {
      final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final bytes = byteData.buffer.asUint8List();
      final directory = await getTemporaryDirectory();
      final filePath = join(directory.path, '${DateTime.now().millisecondsSinceEpoch}.png');
      final file = File(filePath);
      await file.writeAsBytes(bytes);
      return file;
    } catch (e) {
      print("Error capturing widget: $e");
      return null;
    }
  }

  // Share to Instagram Stories
  static Future<void> shareToInstagram(String imagePath, String caption) async {
    final file = File(imagePath);
    if (!await file.exists()) return;

    final instagramUri = Uri.parse("instagram://story-camera");
    if (await canLaunchUrl(instagramUri)) {
      await launchUrl(instagramUri);
    } else {
      final fallback = Uri.parse("https://www.instagram.com/");
      await launchUrl(fallback);
    }
  }
}
