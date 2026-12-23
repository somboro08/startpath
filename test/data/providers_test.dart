import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pilotage/data/local/local_database.dart';
import 'package:pilotage/data/providers.dart';

void main() {
  test('publishes the database only after it has been opened and validated',
      () async {
    expect(appDatabaseOrNull, isNull);

    LocalDatabase? created;
    await initLocalDatabase(databaseFactory: () {
      created = LocalDatabase.forTesting();
      return created!;
    });

    expect(appDatabaseOrNull, same(created));

    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(appDatabaseProvider), same(created));
  });
}
