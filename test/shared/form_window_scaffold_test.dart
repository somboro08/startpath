import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/result/result.dart';
import '../../lib/shared/scaffolds/form_window_scaffold.dart';

void main() {
  testWidgets('successful form submission returns its typed result and closes',
      (tester) async {
    Result<void>? result;

    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              result = await showDialog<Result<void>>(
                context: context,
                builder: (_) => const Dialog(
                  child: FormWindowScaffold(
                    title: 'Formulaire de test',
                    submitLabel: 'Enregistrer',
                    child: SizedBox(height: 24),
                    onSubmit: _success,
                  ),
                ),
              );
            },
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    expect(find.text('Formulaire de test'), findsOneWidget);

    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(result, isA<Success<void>>());
    expect(find.text('Formulaire de test'), findsNothing);
  });

  testWidgets('failed form submission keeps the form open and shows the error',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () {
              showDialog<Result<void>>(
                context: context,
                builder: (_) => Dialog(
                  child: FormWindowScaffold(
                    title: 'Formulaire de test',
                    submitLabel: 'Enregistrer',
                    child: const SizedBox(height: 24),
                    onSubmit: () async =>
                        const Failure<void>('Échec de sauvegarde'),
                  ),
                ),
              );
            },
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Formulaire de test'), findsOneWidget);
    expect(find.text('Échec de sauvegarde'), findsOneWidget);
    expect(find.text('Enregistrer'), findsOneWidget);
  });
}

Future<Result<void>> _success() async => const Success<void>(null);
