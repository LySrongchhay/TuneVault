import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Extracts a bundled Flutter asset to a cached temporary file and returns its
/// local path so native audio players (e.g. ExoPlayer on Android) can open
/// assets whose original filenames contain spaces or non-ASCII characters.
Future<String> extractAssetToTempFile(String assetPath) async {
  final tempRoot = await getTemporaryDirectory();
  final cacheDir = Directory(p.join(tempRoot.path, 'tune_vault_audio'));
  if (!await cacheDir.exists()) {
    await cacheDir.create(recursive: true);
  }

  final ext = p.extension(assetPath);
  final fileName = '${_fnv1aHex(assetPath)}$ext';
  final targetFile = File(p.join(cacheDir.path, fileName));

  if (await targetFile.exists() && await targetFile.length() > 0) {
    return targetFile.path;
  }

  final data = await rootBundle.load(assetPath);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  final partialFile = File('${targetFile.path}.part');
  await partialFile.writeAsBytes(bytes, flush: true);
  if (await targetFile.exists()) {
    await targetFile.delete();
  }
  await partialFile.rename(targetFile.path);
  return targetFile.path;
}

String _fnv1aHex(String input) {
  var hash = 0x811c9dc5;
  for (final codeUnit in input.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
