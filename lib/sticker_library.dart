import 'dart:ui';

class StickerLibrary {
  static const List<String> stickers = [
    'assets/images/sticker1.png',
    'assets/images/sticker2.png',
    'assets/images/sticker3.png',
     'assets/images/sticker4.png',
    'assets/images/sticker5.png',
    'assets/images/sticker6.png',
     'assets/images/sticker7.png',
    'assets/images/sticker8.png',
    'assets/images/sticker9.png',
     'assets/images/sticker10.png',
    'assets/images/sticker11.png',
    'assets/images/sticker12.png',
     'assets/images/sticker13.png',
    'assets/images/sticker14.png',
    'assets/images/sticker15.png',
     'assets/images/sticker16.png',
    'assets/images/sticker17.png',
    'assets/images/sticker18.png',
    // Add all stickers downloaded from the Figma link here
  ];
}

class StickerData {
  String assetPath;
  Offset position;
  StickerData({required this.assetPath, required this.position});
}

class DrawnLine {
  List<Offset> points;
  Color color;
  double width;
  DrawnLine(this.points, this.color, this.width);
}
