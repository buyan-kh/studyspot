import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:study_spot/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo flows fit an iphone 14', (tester) async {
    await _pumpPhone(tester, width: 390, height: 844, top: 47, bottom: 34);
    await _walkDemo(tester);
  });

  testWidgets('demo flows fit an iphone se', (tester) async {
    await _pumpPhone(tester, width: 375, height: 667, top: 20, bottom: 0);
    await _walkDemo(tester);
  });
}

Future<void> _pumpPhone(
  WidgetTester tester, {
  required double width,
  required double height,
  required double top,
  required double bottom,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  tester.view.padding = FakeViewPadding(top: top, bottom: bottom);
  tester.view.viewPadding = FakeViewPadding(top: top, bottom: bottom);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const StudySpotApp());
  await tester.pump();
}

Future<void> _walkDemo(WidgetTester tester) async {
  expect(find.text('Find a spot. Feel at home.'), findsOneWidget);
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  expect(find.text('Nearby Study Spots'), findsOneWidget);
  expect(tester.takeException(), isNull);

  await tester.tap(find.text('Cafes').hitTestable());
  await tester.pump();
  expect(find.text('Voyager Craft Coffee').hitTestable(), findsOneWidget);
  await tester.enterText(
    _hint('Search for a library, cafe, or study spot...'),
    'zzzz',
  );
  await tester.pump();
  expect(find.text('No spots match that search.'), findsOneWidget);
  await tester.enterText(
    _hint('Search for a library, cafe, or study spot...'),
    '',
  );
  await tester.pump();
  await tester.tap(find.text('Cafes').hitTestable());
  await tester.pump();

  await tester.tap(find.byTooltip('Filters').hitTestable());
  await tester.pumpAndSettle();
  expect(find.text('Amenities'), findsOneWidget);
  await tester.tap(find.text('Apply').hitTestable());
  await tester.pumpAndSettle();

  await tester.tap(
    find.text('Dr. Martin Luther King Jr. Library').hitTestable(),
  );
  await tester.pumpAndSettle();
  expect(find.text('Get Directions'), findsWidgets);
  await tester.tap(find.byTooltip('Remove from favorites').hitTestable());
  await tester.pump();
  await tester.tap(find.byTooltip('Save to favorites').hitTestable());
  await tester.pump();
  await tester.tap(find.byIcon(Icons.arrow_back_rounded).hitTestable());
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);

  for (final key in const [
    'nav-map',
    'nav-add',
    'nav-favorites',
    'nav-profile',
  ]) {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await _revealPage(tester);
    expect(tester.takeException(), isNull);
  }

  await tester.tap(find.byKey(const Key('nav-add')));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Add Spot').hitTestable());
  await tester.pump();
  await _scrollToStart(tester);
  expect(find.text('Add a spot name.'), findsOneWidget);
  expect(find.text('Add a location or drop a pin.'), findsOneWidget);

  await tester.tap(find.byKey(const Key('nav-profile')));
  await tester.pumpAndSettle();
  await _scrollToStart(tester);
  expect(find.text('Buyan'), findsOneWidget);
  await tester.tap(find.text('Edit Profile').hitTestable());
  await tester.pumpAndSettle();
  await tester.enterText(_hint('Your name'), 'Ava');
  await tester.tap(find.widgetWithText(FilledButton, 'Save'));
  await tester.pumpAndSettle();
  expect(find.text('Ava'), findsOneWidget);

  await _revealPage(tester);
  await tester.tap(find.text('Sign Out').hitTestable());
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(TextButton, 'Sign Out').last);
  await tester.pumpAndSettle();
  expect(find.text('See you next study session.'), findsOneWidget);

  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  expect(find.text('Nearby Study Spots'), findsOneWidget);
  expect(tester.takeException(), isNull);
}

Finder _pageScrollable() {
  return find
      .byWidgetPredicate(
        (widget) =>
            widget is Scrollable &&
            widget.axisDirection == AxisDirection.down &&
            widget.restorationId != 'editable',
      )
      .hitTestable();
}

Future<void> _revealPage(WidgetTester tester) async {
  final scrollable = _pageScrollable();
  if (scrollable.evaluate().length != 1) return;
  final state = tester.state<ScrollableState>(scrollable);
  state.position.jumpTo(state.position.maxScrollExtent);
  await tester.pump();
  expect(tester.takeException(), isNull);
}

Future<void> _scrollToStart(WidgetTester tester) async {
  final scrollable = _pageScrollable();
  if (scrollable.evaluate().length != 1) return;
  tester.state<ScrollableState>(scrollable).position.jumpTo(0);
  await tester.pump();
}

Finder _hint(String text) {
  return find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.hintText == text,
  );
}
