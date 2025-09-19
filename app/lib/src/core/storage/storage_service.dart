import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class StorageService {
  StorageService._(this._directory);

  final Directory _directory;

  static Future<StorageService> create({String? overridePath}) async {
    Directory directory;
    if (overridePath != null) {
      directory = Directory(overridePath);
    } else {
      directory = await _resolveAppDirectory();
    }

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    return StorageService._(directory);
  }

  Future<Map<String, dynamic>> readMap(String fileName) async {
    final dynamic data = await _readJson(fileName);
    if (data is Map<String, dynamic>) {
      return data;
    }
    return <String, dynamic>{};
  }

  Future<List<dynamic>> readList(String fileName) async {
    final dynamic data = await _readJson(fileName);
    if (data is List<dynamic>) {
      return data;
    }
    return <dynamic>[];
  }

  Future<void> write(String fileName, Object value) async {
    final File file = await _ensureFile(fileName);
    final String encoded = jsonEncode(value);
    await file.writeAsString(encoded, flush: true);
  }

  Future<dynamic> _readJson(String fileName) async {
    final File file = File(p.join(_directory.path, fileName));
    if (!await file.exists()) {
      return null;
    }

    final String contents = await file.readAsString();
    if (contents.trim().isEmpty) {
      return null;
    }

    return jsonDecode(contents);
  }

  Future<File> _ensureFile(String fileName) async {
    final File file = File(p.join(_directory.path, fileName));
    if (!await file.parent.exists()) {
      await file.parent.create(recursive: true);
    }
    if (!await file.exists()) {
      await file.create(recursive: true);
    }
    return file;
  }

  static Future<Directory> _resolveAppDirectory() async {
    try {
      return await getApplicationSupportDirectory();
    } catch (_) {
      return Directory.systemTemp.createTemp('notegther_');
    }
  }
}
