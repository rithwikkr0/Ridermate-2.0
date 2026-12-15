import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ridermate/core/services/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  late Directory databases;
  setUpAll(() async {
    sqfliteFfiInit();
    databases = await Directory.systemTemp.createTemp('ridermate-flutter-test-');
    await databaseFactoryFfi.setDatabasesPath(databases.path);
  });
  tearDownAll(() async {
    await DatabaseService.instance.close();
    await databases.delete(recursive: true);
  });
  await testMain();
}
