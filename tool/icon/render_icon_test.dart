// Renders the app icon PNGs. Run: flutter test tool/icon/render_icon_test.dart
// Output: assets/icon/app_icon.png (full icon) and app_icon_foreground.png
// (transparent, for Android adaptive icons).
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

const navy = Color(0xFF1F3A5F);
const saffron = Color(0xFFE8A33D);
const cream = Color(0xFFFFF8EC);

/// Draws the shop inside [box] (a square).
void drawShop(Canvas c, Rect box) {
  final w = box.width;
  Offset p(double x, double y) => Offset(box.left + x * w, box.top + y * w);
  Rect r(double l, double t, double rr, double b) => Rect.fromPoints(p(l, t), p(rr, b));

  // Shop body
  c.drawRRect(RRect.fromRectAndRadius(r(0.14, 0.47, 0.86, 0.90), Radius.circular(w * 0.05)), Paint()..color = cream);
  // Door
  c.drawRRect(
    RRect.fromRectAndCorners(r(0.40, 0.60, 0.60, 0.90), topLeft: Radius.circular(w * 0.04), topRight: Radius.circular(w * 0.04)),
    Paint()..color = navy,
  );
  // Windows
  final win = Paint()..color = saffron;
  c.drawRRect(RRect.fromRectAndRadius(r(0.20, 0.58, 0.34, 0.72), Radius.circular(w * 0.02)), win);
  c.drawRRect(RRect.fromRectAndRadius(r(0.66, 0.58, 0.80, 0.72), Radius.circular(w * 0.02)), win);

  // Awning: solid striped band with a scalloped edge, separated from the wall.
  const stripes = 5;
  const left = 0.08, right = 0.92, top = 0.14, bottom = 0.32;
  const sw = (right - left) / stripes;
  // Rounded top bar
  c.drawRRect(
    RRect.fromRectAndCorners(r(left, top, right, top + 0.05),
        topLeft: Radius.circular(w * 0.05), topRight: Radius.circular(w * 0.05)),
    Paint()..color = saffron,
  );
  for (var i = 0; i < stripes; i++) {
    final x0 = left + i * sw;
    final paint = Paint()..color = i.isEven ? saffron : cream;
    c.drawRect(r(x0, top + 0.05, x0 + sw, bottom), paint);
    c.drawArc(Rect.fromCircle(center: p(x0 + sw / 2, bottom), radius: sw * w / 2), 0, math.pi, true, paint);
  }
}

Future<void> _write(String path, int size, void Function(Canvas) paint) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec, Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()));
  paint(canvas);
  final img = await rec.endRecording().toImage(size, size);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(data!.buffer.asUint8List());
}

void main() {
  test('render app icon', () async {
    const size = 1024;
    await _write('assets/icon/app_icon.png', size, (c) {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 1024, 1024), const Radius.circular(220)),
          Paint()..color = navy);
      drawShop(c, const Rect.fromLTWH(112, 100, 800, 800));
    });
    // Adaptive icon foreground: keep the art inside the central safe zone (~60%).
    await _write('assets/icon/app_icon_foreground.png', size, (c) {
      drawShop(c, const Rect.fromLTWH(232, 212, 560, 560));
    });
  });
}
