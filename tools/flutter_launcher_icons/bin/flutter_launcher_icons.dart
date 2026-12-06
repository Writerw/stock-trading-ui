import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as im;

// Launcher icon densities: [launcherSizePx, adaptiveForegroundCanvasPx].
const Map<String, List<int>> _densities = {
  'mdpi': [48, 108],
  'hdpi': [72, 162],
  'xhdpi': [96, 216],
  'xxhdpi': [144, 324],
  'xxxhdpi': [192, 432],
};

const String _adaptiveXml = '<?xml version="1.0" encoding="utf-8"?>\n'
    '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '    <background android:drawable="@color/ic_launcher_background"/>\n'
    '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
    '</adaptive-icon>\n';

const String _colorsXml = '<?xml version="1.0" encoding="utf-8"?>\n'
    '<resources>\n'
    '    <color name="ic_launcher_background">#FFFFFF</color>\n'
    '</resources>\n';

void main(List<String> args) {
  stdout.writeln('kite_launcher_icons: decoding committed image sources...');
  final decoded = <String, im.Image?>{};
  var failed = false;

  // 1) Plain base64 twins: `<target>.png.b64` -> `<target>.png`.
  for (final dir in [Directory('assets/brand'), Directory('assets/launcher')]) {
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync()) {
      if (entity is File && entity.path.endsWith('.png.b64')) {
        final pngPath = entity.path.substring(0, entity.path.length - '.b64'.length);
        stdout.writeln('kite_launcher_icons: decoding ${entity.path} -> $pngPath');
        final image = _decodeToPng(entity.path, pngPath);
        decoded[pngPath] = image;
        if (image == null) failed = true;
      }
    }
  }

  // 2) zlib+base64 chunk groups: `<target>.z64.01`, `.z64.02`, ... Chunks are
  //    concatenated in numeric order, base64-decoded, then zlib-decoded to
  //    recover the exact PNG bytes. Chunking keeps every committed transport
  //    file small enough to be pushed reliably through the contents API.
  final groups = <String, Map<int, String>>{};
  for (final dir in [Directory('assets/brand'), Directory('assets/launcher')]) {
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync()) {
      if (entity is! File) continue;
      final m = RegExp(r'^(.*)\.z64\.(\d+)$').firstMatch(entity.path);
      if (m == null) continue;
      groups
          .putIfAbsent(m.group(1)!, () => <int, String>{})
          [int.parse(m.group(2)!)] = entity.readAsStringSync();
    }
  }
  for (final entry in groups.entries) {
    try {
      final indices = entry.value.keys.toList()..sort();
      final buffer = <int>[];
      for (var i = 0; i < indices.length; i++) {
        if (indices[i] != i + 1) {
          throw StateError('missing chunk index ${i + 1}');
        }
        buffer.addAll(base64Decode(entry.value[indices[i]]!.replaceAll(RegExp(r'\s'), '')));
      }
      // zlib.decode returns List<int>; package:image 4.x requires Uint8List.
      final png = Uint8List.fromList(zlib.decode(buffer));
      File(entry.key).writeAsBytesSync(png);
      decoded[entry.key] = im.decodePng(png);
      stdout.writeln('kite_launcher_icons: decoded ${entry.key} (${png.length} bytes)');
    } catch (e) {
      stderr.writeln('kite_launcher_icons: chunk decode failed for ${entry.key}: $e');
      failed = true;
    }
  }

  final icon = decoded['assets/launcher/icon.png'];
  final foreground = decoded['assets/launcher/foreground.png'];
  if (failed || icon == null || foreground == null) {
    stderr.writeln('kite_launcher_icons: icon source decoding failed');
    exitCode = 1;
    return;
  }

  _patchManifestLabel();

  stdout.writeln('kite_launcher_icons: generating Android launcher icons...');
  const resDir = 'android/app/src/main/res';
  _densities.forEach((dpi, sizes) {
    final launcherSize = sizes[0];
    final foregroundSize = sizes[1];
    final dir = '$resDir/mipmap-$dpi';
    Directory(dir).createSync(recursive: true);

    final launcher = im.copyResize(icon,
        width: launcherSize, height: launcherSize, interpolation: im.Interpolation.cubic);
    File('$dir/ic_launcher.png').writeAsBytesSync(im.encodePng(launcher));
    File('$dir/ic_launcher_round.png').writeAsBytesSync(im.encodePng(launcher));

    final fg = im.copyResize(foreground,
        width: foregroundSize, height: foregroundSize, interpolation: im.Interpolation.cubic);
    File('$dir/ic_launcher_foreground.png').writeAsBytesSync(im.encodePng(fg));
    stdout.writeln('  mipmap-$dpi: ic_launcher ${launcherSize}px, foreground ${foregroundSize}px');
  });

  // Adaptive icon definition for Android 8.0+ (API 26+). Older devices fall
  // back to the raster ic_launcher.png files generated above.
  final anyDpiDir = '$resDir/mipmap-anydpi-v26';
  Directory(anyDpiDir).createSync(recursive: true);
  File('$anyDpiDir/ic_launcher.xml').writeAsStringSync(_adaptiveXml);
  File('$anyDpiDir/ic_launcher_round.xml').writeAsStringSync(_adaptiveXml);

  Directory('$resDir/values').createSync(recursive: true);
  File('$resDir/values/colors.xml').writeAsStringSync(_colorsXml);

  stdout.writeln('kite_launcher_icons: done.');
}

/// Decodes a committed base64 (.b64) icon source into its binary PNG, refreshes
/// the binary copy in the workspace, and returns the decoded image.
im.Image? _decodeToPng(String b64Path, String pngPath) {
  final source = File(b64Path);
  if (!source.existsSync()) {
    stderr.writeln('kite_launcher_icons: missing $b64Path');
    return null;
  }
  final raw = source.readAsStringSync().replaceAll(RegExp(r'\s'), '');
  final bytes = base64Decode(raw); // throws FormatException on invalid input
  final image = im.decodePng(bytes);
  if (image == null) {
    stderr.writeln('kite_launcher_icons: could not decode PNG from $b64Path');
    return null;
  }
  File(pngPath).writeAsBytesSync(bytes);
  return image;
}

/// The CI workflow renames the generated app label to "Stock App"; patch it to
/// "Kite" before the APK is built.
void _patchManifestLabel() {
  final manifest = File('android/app/src/main/AndroidManifest.xml');
  if (!manifest.existsSync()) {
    stderr.writeln('kite_launcher_icons: AndroidManifest.xml not found; label not patched');
    return;
  }
  final original = manifest.readAsStringSync();
  final patched = original
      .replaceAll('android:label="stock_app"', 'android:label="Kite"')
      .replaceAll('android:label="Stock App"', 'android:label="Kite"');
  if (patched != original) {
    manifest.writeAsStringSync(patched);
    stdout.writeln('kite_launcher_icons: Android label patched to "Kite"');
  }
}
