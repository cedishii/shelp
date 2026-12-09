// Builds the Android adaptive-icon foreground from the app icon.
//
// The app icon is a white mark on an orange square. This lifts the white
// mark out onto a transparent canvas, sized to sit inside the adaptive
// icon's safe zone, so the launcher can mask it any shape it likes.
//
//   dart run tool/make_icon_foreground.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main() {
  final source = img.decodePng(
    File('assets/shelp-app-icon-1024.png').readAsBytesSync(),
  )!;

  // Each pixel is white blended over the orange (#E2703A). The green channel
  // separates them best: 0x70 is pure orange, 0xFF pure white.
  const orangeGreen = 0x70;
  final mark = img.Image(
    width: source.width,
    height: source.height,
    numChannels: 4,
  );
  var minX = source.width, minY = source.height, maxX = 0, maxY = 0;
  for (final p in source) {
    if (p.a < 250) continue; // outside the rounded square
    final alpha = ((p.g - orangeGreen) / (255 - orangeGreen)).clamp(0.0, 1.0);
    if (alpha < 0.02) continue;
    mark.setPixelRgba(p.x, p.y, 255, 255, 255, (alpha * 255).round());
    minX = math.min(minX, p.x);
    minY = math.min(minY, p.y);
    maxX = math.max(maxX, p.x);
    maxY = math.max(maxY, p.y);
  }

  final cropped = img.copyCrop(
    mark,
    x: minX,
    y: minY,
    width: maxX - minX + 1,
    height: maxY - minY + 1,
  );

  // flutter_launcher_icons insets the foreground by 16% on each side, so
  // 86% here ends up about 58% of the icon: inside the 66-of-108 safe zone.
  const size = 1024;
  final targetHeight = (size * 0.86).round();
  final scaled = img.copyResize(
    cropped,
    height: targetHeight,
    interpolation: img.Interpolation.cubic,
  );
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  img.compositeImage(
    canvas,
    scaled,
    dstX: (size - scaled.width) ~/ 2,
    dstY: (size - scaled.height) ~/ 2,
  );

  File('assets/icon/foreground.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(canvas));
  stdout.writeln('wrote assets/icon/foreground.png');
}
