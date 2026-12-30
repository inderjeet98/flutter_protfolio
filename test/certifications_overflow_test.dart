import 'package:flutter/material.dart';
import 'package:flutter_portfolio/view/certifications/components/certificates_details.dart';
import 'package:flutter_portfolio/view/certifications/components/certification_grid.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The columns and card shape the Certifications page asks for at each kind of width.
  const layouts = <({double width, int columns, double ratio})>[
    (width: 360, columns: 1, ratio: 1.4),
    (width: 600, columns: 1, ratio: 1.8),
    (width: 720, columns: 2, ratio: 1.7),
    (width: 1100, columns: 3, ratio: 1.5),
    (width: 1401, columns: 4, ratio: 1.6),
    (width: 1540, columns: 4, ratio: 1.6),
  ];

  for (final layout in layouts) {
    testWidgets('certificate cards have room for their text at ${layout.width} px wide', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(layout.width, 900);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: CertificateGrid(crossAxisCount: layout.columns, ratio: layout.ratio)),
      ));
      await tester.pumpAndSettle();

      // A card that is too short for its text reports "A RenderFlex overflowed by N pixels".
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('cards in one row are the same height', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1540, 900);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: CertificateGrid(crossAxisCount: 4, ratio: 1.6))));
    await tester.pumpAndSettle();

    final cards = find.byType(CertificateStack);
    expect(cards, findsWidgets);
    expect(cards.evaluate().map((card) => card.size!.height).toSet(), hasLength(1));
  });
}
