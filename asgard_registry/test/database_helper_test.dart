import 'package:asgard_registry/core/database/database_helper.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.tekartik.sqflite');

  test(
    'a failed open can retry, then the connection can be closed and reopened',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final helper = DatabaseHelper(factory: databaseFactorySqflitePlugin);
      final opens = <String>[];
      var closes = 0;

      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'getDatabasesPath':
            return 'test_databases';
          case 'openDatabase':
            final arguments = call.arguments as Map;
            opens.add(arguments['path'] as String);
            if (opens.length == 1) {
              throw PlatformException(code: 'sqlite_error');
            }
            return {'id': opens.length};
          case 'query':
            return {
              'columns': ['user_version'],
              'rows': [
                [1],
              ],
            };
          case 'execute':
            return <String, Object?>{'transactionId': 1};
          case 'closeDatabase':
            closes++;
            return null;
          default:
            throw MissingPluginException(call.method);
        }
      });

      addTearDown(() async {
        await helper.close();
        messenger.setMockMethodCallHandler(channel, null);
      });

      await expectLater(helper.database, throwsA(isA<Exception>()));
      final first = await helper.database;
      expect(await helper.database, same(first));
      expect(opens, hasLength(2));
      expect(opens.last, endsWith('asgard.db'));

      await helper.close();
      expect(closes, 1);
      expect(await helper.database, isNot(same(first)));
      expect(opens, hasLength(3));
    },
  );
}
