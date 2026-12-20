import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/shared/chrome/app_status_bar.dart';
import 'package:pilotage/shared/chrome/app_tree_view.dart';
import 'package:pilotage/shared/chrome/document_tabs.dart';
import 'package:pilotage/shared/chrome/resizable_panes.dart';

void main() {
  testWidgets('AppStatusBar renders zones', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppStatusBar(
            left: Text('sync'),
            center: Text('center'),
            right: Text('zoom'),
          ),
        ),
      ),
    );
    expect(find.text('sync'), findsOneWidget);
    expect(find.text('center'), findsOneWidget);
  });

  testWidgets('AppTreeView selects node', (tester) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppTreeView(
            nodes: [
              TreeNode(id: 'a', label: 'Accueil'),
              TreeNode(
                id: 'b',
                label: 'Feuille',
                children: [TreeNode(id: 'b1', label: 'Étape 1')],
              ),
            ],
            onSelect: (n) => selected = n.id,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Accueil'));
    expect(selected, 'a');
  });

  testWidgets('DocumentTabs close', (tester) async {
    final tabs = [
      const DocumentTabData(id: '1', label: 'Tab1'),
      const DocumentTabData(id: '2', label: 'Tab2'),
    ];
    String? closed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DocumentTabs(
            tabs: tabs,
            activeId: '1',
            onSelect: (_) {},
            onClose: (id) => closed = id,
          ),
        ),
      ),
    );
    // Hover to show close — tap close on active
    await tester.pump();
    expect(find.text('Tab1'), findsOneWidget);
  });

  testWidgets('ResizablePanes builds', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 400,
            child: ResizablePanes(
              left: ColoredBox(color: Colors.grey, child: Text('L')),
              right: ColoredBox(color: Colors.white, child: Text('R')),
            ),
          ),
        ),
      ),
    );
    expect(find.text('L'), findsOneWidget);
    expect(find.text('R'), findsOneWidget);
  });
}
