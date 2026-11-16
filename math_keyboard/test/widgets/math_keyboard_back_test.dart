import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_keyboard/math_keyboard.dart';

/// The cursor blinks forever while a field has focus, so pumpAndSettle never
/// settles; these fixed pumps outlast the keyboard slide.
Future<void> _pumpSlide(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _pushFields(WidgetTester tester, List<Widget> fields) async {
  final navigatorKey = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigatorKey,
      home: const Scaffold(body: Text('home')),
    ),
  );
  navigatorKey.currentState!.push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(body: Column(children: fields)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the second back pops once the first closed the keyboard', (
    tester,
  ) async {
    await _pushFields(tester, const [MathField()]);
    await tester.tap(find.byType(MathField));
    await _pumpSlide(tester);

    await tester.binding.handlePopRoute();
    await _pumpSlide(tester);
    expect(find.byType(MathKeyboard), findsNothing);
    expect(find.text('home'), findsNothing);

    await tester.binding.handlePopRoute();
    await _pumpSlide(tester);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a field whose keyboard closed on blur no longer blocks back', (
    tester,
  ) async {
    await _pushFields(tester, const [
      MathField(key: Key('first')),
      MathField(key: Key('second')),
    ]);
    await tester.tap(find.byKey(const Key('first')));
    await _pumpSlide(tester);
    await tester.tap(find.byKey(const Key('second')));
    await _pumpSlide(tester);

    await tester.binding.handlePopRoute();
    await _pumpSlide(tester);
    expect(find.byType(MathKeyboard), findsNothing);

    await tester.binding.handlePopRoute();
    await _pumpSlide(tester);
    expect(find.text('home'), findsOneWidget);
  });
}
