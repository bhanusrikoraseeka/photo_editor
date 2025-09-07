import 'dart:io';
import 'package:flutter/material.dart';
import 'sticker_library.dart';
import 'utils.dart';

class CanvasScreen extends StatefulWidget {
  final String imagePath;
  const CanvasScreen({super.key, required this.imagePath});

  @override
  State<CanvasScreen> createState() => _CanvasScreenState();
}

class _CanvasScreenState extends State<CanvasScreen> {
  List<DrawnLine> lines = [];
  DrawnLine? currentLine;
  Color selectedColor = Colors.red; // default color
  double strokeWidth = 4.0;
  List<StickerData> addedStickers = [];
  final GlobalKey _canvasKey = GlobalKey();
  bool isEditing = false;
  bool showStickers = false;
  String caption = '';
  Offset captionPosition = const Offset(50, 50);
  bool isEditingCaption = false;
  final TextEditingController captionController = TextEditingController();
  bool showDeleteArea = false;
  final List<Color> availableColors = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.yellow,
    Colors.orange,
    Colors.purple,
    Colors.black,
    Colors.white,
  ];

  void startDrawing(Offset position) {
    if (!isEditing) return;
    currentLine = DrawnLine([position], selectedColor, strokeWidth);
  }

  void draw(Offset position) {
    if (!isEditing) return;
    setState(() {
      currentLine?.points.add(position);
    });
  }

  void endDrawing() {
    if (!isEditing) return;
    setState(() {
      if (currentLine != null) {
        lines.add(currentLine!);
        currentLine = null;
      }
    });
  }

  void addSticker(StickerData sticker) {
    if (!isEditing) return;
    setState(() {
      addedStickers.add(sticker);
    });
  }

  void checkStickerBounds(StickerData sticker, Size canvasSize) {
    final x = sticker.position.dx;
    final y = sticker.position.dy;
    if (x < 0 || y < 0 || x > canvasSize.width - 50 || y > canvasSize.height - 50) {
      setState(() {
        showDeleteArea = true;
      });
    } else {
      setState(() {
        showDeleteArea = false;
      });
    }
  }

  Future<void> shareToInstagram() async {
    final editedImage = await Utils.captureWidgetAsImage(_canvasKey);
    if (editedImage != null) {
      await Utils.shareToInstagram(editedImage.path, caption);
    }
  }

  Future<bool> _onWillPop() async {
    bool discard = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard Changes?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Do you want to discard your changes?'),
            const SizedBox(height: 10),
            SizedBox(
              height: 150,
              child: Image.file(
                File(widget.imagePath),
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (discard) {
      setState(() {
        lines.clear();
        addedStickers.clear();
        caption = '';
        captionController.text = '';
        captionPosition = const Offset(50, 50);
        isEditingCaption = false;
        showDeleteArea = false;
      });
      return false;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Edit Photo"),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => isEditing = !isEditing),
            ),
            IconButton(
              icon: const Icon(Icons.emoji_emotions),
              onPressed: () => setState(() => showStickers = !showStickers),
            ),
            IconButton(
              icon: const Icon(Icons.send),
              onPressed: shareToInstagram,
            ),
            IconButton(
  icon: const Icon(Icons.delete),
  onPressed: () async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Image?'),
        content: const Text('Do you want to delete the entire image? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (confirmDelete) {
      final file = File(widget.imagePath);
      if (await file.exists()) {
        await file.delete();
      }
      if (mounted) Navigator.of(context).pop();
    }
  },
),
          ],
        ),
        body: Column(
          children: [
            if (isEditing)
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: availableColors.map((color) {
                    return GestureDetector(
                      onTap: () => setState(() => selectedColor = color),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selectedColor == color ? Colors.white : Colors.grey,
                            width: 2,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: Image.file(
                          File(widget.imagePath),
                          fit: BoxFit.cover,
                        ),
                      ),
                      RepaintBoundary(
                        key: _canvasKey,
                        child: GestureDetector(
                          onPanStart: (details) => startDrawing(details.localPosition),
                          onPanUpdate: (details) => draw(details.localPosition),
                          onPanEnd: (_) => endDrawing(),
                          onTapDown: (details) {
                            setState(() {
                              isEditingCaption = true;
                              captionPosition = details.localPosition;
                              captionController.text = caption;
                            });
                            FocusScope.of(context).requestFocus(FocusNode());
                          },
                          child: Stack(
                            children: [
                              CustomPaint(
                                size: Size.infinite,
                                painter: CanvasPainter(lines, currentLine),
                              ),
                              if (showStickers)
                                ...addedStickers.map((sticker) {
                                  return Positioned(
                                    left: sticker.position.dx,
                                    top: sticker.position.dy,
                                    child: GestureDetector(
                                      onPanUpdate: (details) {
                                        if (!isEditing) return;
                                        setState(() {
                                          sticker.position += details.delta;
                                        });
                                        checkStickerBounds(sticker, canvasSize);
                                      },
                                      onPanEnd: (_) {
                                        if (showDeleteArea) {
                                          setState(() {
                                            addedStickers.remove(sticker);
                                            showDeleteArea = false;
                                          });
                                        }
                                      },
                                      child: Image.asset(
                                        sticker.assetPath,
                                        width: 100,
                                        height: 100,
                                      ),
                                    ),
                                  );
                                }),
                              if (isEditingCaption)
                                Positioned(
                                  left: captionPosition.dx,
                                  top: captionPosition.dy,
                                  child: SizedBox(
                                    width: 250,
                                    child: TextField(
                                      controller: captionController,
                                      autofocus: true,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        hintText: 'Enter caption',
                                        hintStyle: TextStyle(
                                            color: Colors.white54, fontSize: 24),
                                      ),
                                      onChanged: (val) {
                                        setState(() {
                                          caption = val;
                                        });
                                      },
                                      onSubmitted: (_) {
                                        setState(() {
                                          isEditingCaption = false;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              if (!isEditingCaption && caption.isNotEmpty)
                                Positioned(
                                  left: captionPosition.dx,
                                  top: captionPosition.dy,
                                  child: Text(
                                    caption,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (showDeleteArea)
                        Positioned(
                          bottom: 20,
                          left: canvasSize.width / 2 - 25,
                          child: const Icon(Icons.delete, size: 50, color: Colors.red),
                        ),
                    ],
                  );
                },
              ),
            ),
            if (showStickers)
              SizedBox(
                height: 80,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: StickerLibrary.stickers.map((sticker) {
                    return GestureDetector(
                      onTap: () => addSticker(
                          StickerData(assetPath: sticker, position: const Offset(50, 50))),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Image.asset(sticker, width: 60, height: 60),
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CanvasPainter extends CustomPainter {
  final List<DrawnLine> lines;
  final DrawnLine? currentLine;
  CanvasPainter(this.lines, this.currentLine);

  @override
  void paint(Canvas canvas, Size size) {
    for (var line in lines) {
      final paint = Paint()
        ..color = line.color
        ..strokeWidth = line.width
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < line.points.length - 1; i++) {
        canvas.drawLine(line.points[i], line.points[i + 1], paint);
      }
    }

    if (currentLine != null) {
      final paint = Paint()
        ..color = currentLine!.color
        ..strokeWidth = currentLine!.width
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < currentLine!.points.length - 1; i++) {
        canvas.drawLine(currentLine!.points[i], currentLine!.points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CanvasPainter oldDelegate) => true;
}
