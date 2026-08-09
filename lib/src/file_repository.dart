import 'dart:convert';
import 'dart:io';

import 'repository.dart';

class FileRepository<T> implements Repository<T> {
  final File file;
  final JsonSerializer<T> serializer;
  final JsonDeserializer<T> deserializer;

  FileRepository({
    required this.file,
    required this.serializer,
    required this.deserializer,
  });

  @override
  Future<List<T>> loadAll() async {
    if (!await file.exists()) {
      return [];
    }

    final contents = await file.readAsString();
    if (contents.trim().isEmpty) {
      return [];
    }

    final decoded = jsonDecode(contents);
    if (decoded is! List) {
      throw RepositoryException('Invalid data format in JSON file.');
    }

    return decoded
        .map((item) => deserializer(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<void> saveAll(List<T> items) async {
    final encoded = jsonEncode(items.map(serializer).toList());
    await file.writeAsString(encoded);
  }
}

class RepositoryException implements Exception {
  final String message;
  RepositoryException(this.message);

  @override
  String toString() => 'RepositoryException: $message';
}
