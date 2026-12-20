import 'dart:io';
import 'package:path/path.dart' as p;

Future<void> main() async {
  final currentDirectoryPath = p.current;
  final currentDirectory = Directory(currentDirectoryPath);

  print('--- Listing contents of: $currentDirectoryPath ---');

  try {
    final entities = await currentDirectory.list().toList();

    final filenames = entities
        .map((entity) => p.basename(entity.path))
        .toList()
      ..sort();

    for (final name in filenames) {
      print(name);
    }
  } on FileSystemException catch (e) {
    print('ERROR: Failed to read directory.');
    print('Reason: ${e.message}');
  } catch (e) {
    print('An unexpected error occurred: $e');
  }

  print('------------------------------------');
}