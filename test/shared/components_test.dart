import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/shared/shared.dart';
import 'package:pilotage/domain/enums/enums.dart';

void main() {
  testWidgets('AppButton renders and reacts', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(
            label: 'Valider',
            variant: AppButtonVariant.primary,
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );
    expect(find.text('Valider'), findsOneWidget);
    await tester.tap(find.text('Valider'));
    expect(tapped, true);
  });

  testWidgets('AppButton disabled', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppButton(label: 'Off', onPressed: null),
        ),
      ),
    );
    expect(find.text('Off'), findsOneWidget);
  });

  testWidgets('AppTextField shows label and error', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppTextField(
            label: 'Nom',
            errorText: 'Obligatoire',
          ),
        ),
      ),
    );
    expect(find.text('Nom'), findsOneWidget);
    expect(find.text('Obligatoire'), findsOneWidget);
  });

  testWidgets('AppCheckbox toggles', (tester) async {
    var value = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return AppCheckbox(
                value: value,
                label: 'OK',
                onChanged: (v) => setState(() => value = v ?? false),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('OK'));
    await tester.pump();
    expect(value, true);
  });

  testWidgets('StatusPill.task', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatusPill.task(TaskStatus.blocked),
        ),
      ),
    );
    expect(find.text('Bloquée'), findsOneWidget);
  });

  testWidgets('AppAvatar initials', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppAvatar(name: 'Léa Ndiaye'),
        ),
      ),
    );
    expect(find.text('LN'), findsOneWidget);
  });

  testWidgets('AppProgressBar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppProgressBar(value: 0.5),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppProgressBar), findsOneWidget);
  });
}

  testWidgets('AppCard renders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppCard(child: Text('Card body')),
        ),
      ),
    );
    expect(find.text('Card body'), findsOneWidget);
  });

  testWidgets('AppTabs switches', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return AppTabs(
                tabs: const ['A', 'B'],
                index: index,
                onChanged: (i) => setState(() => index = i),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('B'));
    await tester.pump();
    expect(index, 1);
  });

  testWidgets('EmptyState', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            title: 'Vide',
            message: 'Rien ici',
            actionLabel: 'Ajouter',
            onAction: () {},
          ),
        ),
      ),
    );
    expect(find.text('Vide'), findsOneWidget);
    expect(find.text('Ajouter'), findsOneWidget);
  });

  testWidgets('MarkdownLite bold', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MarkdownLite(source: 'Hello **world**'),
        ),
      ),
    );
    expect(find.textContaining('world'), findsOneWidget);
  });

  testWidgets('AppTimeline', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppTimeline(
            entries: const [
              TimelineEntry(
                id: '1',
                dateLabel: 'Aujourd\'hui',
                title: 'Événement',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Événement'), findsOneWidget);
  });
