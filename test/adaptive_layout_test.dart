import 'package:classi/shared/widgets/adaptive_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, double width, Widget child) {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
}

Widget _panes() => const SingleChildScrollView(
  child: AdaptivePanes(
    panes: [
      AdaptivePane(id: 'info', side: true, child: Text('info')),
      AdaptivePane(id: 'form', child: TextField()),
      AdaptivePane(id: 'table', priority: 1, child: Text('table')),
    ],
  ),
);

void main() {
  testWidgets('panes keep their order in one column', (tester) async {
    await _pump(tester, 400, _panes());
    final info = tester.getTopLeft(find.text('info'));
    final form = tester.getTopLeft(find.byType(TextField));
    final table = tester.getTopLeft(find.text('table'));
    expect(info.dy, lessThan(form.dy));
    expect(form.dy, lessThan(table.dy));
  });

  testWidgets('panes split by side and priority, keeping their state', (
    tester,
  ) async {
    await _pump(tester, 400, _panes());
    await tester.enterText(find.byType(TextField), 'draft');

    await _pump(tester, 1200, _panes());
    final info = tester.getTopLeft(find.text('info'));
    final form = tester.getTopLeft(find.byType(TextField));
    final table = tester.getTopLeft(find.text('table'));
    expect(info.dx, greaterThan(table.dx));
    expect(info.dy, table.dy);
    expect(table.dy, lessThan(form.dy));
    expect(find.text('draft'), findsOneWidget);
  });

  testWidgets('card list uses the columns that fit', (tester) async {
    Widget list() => AdaptiveCardList(
      itemCount: 5,
      minItemWidth: 300,
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, index) => SizedBox(height: 40, child: Text('$index')),
    );
    await _pump(tester, 400, list());
    expect(
      tester.getTopLeft(find.text('1')).dy,
      greaterThan(tester.getTopLeft(find.text('0')).dy),
    );

    await _pump(tester, 700, list());
    expect(
      tester.getTopLeft(find.text('1')).dy,
      tester.getTopLeft(find.text('0')).dy,
    );
    expect(find.text('4'), findsOneWidget);
  });
}
