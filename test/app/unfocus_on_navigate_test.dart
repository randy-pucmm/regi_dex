import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/unfocus_on_navigate.dart';

class _Form extends StatelessWidget {
  const _Form({required this.focus});

  final FocusNode focus;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        TextField(
          focusNode: focus,
          decoration: const InputDecoration(labelText: 'Campo'),
        ),
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: Text('Otra vista')),
              ),
            ),
            child: const Text('Ir'),
          ),
        ),
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Ventana'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
            ),
            child: const Text('Abrir'),
          ),
        ),
      ],
    ),
  );
}

void main() {
  late FocusNode focus;

  setUp(() => focus = FocusNode());
  tearDown(() => focus.dispose());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      navigatorObservers: [UnfocusOnNavigate()],
      home: _Form(focus: focus),
    ),
  );

  testWidgets('un campo enfocado pierde el foco al entrar en otra vista', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focus.hasFocus, isTrue);

    await tester.tap(find.text('Ir'));
    await tester.pumpAndSettle();

    expect(find.text('Otra vista'), findsOneWidget);
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('al volver de una vista el campo no recupera el foco', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.tap(find.text('Ir'));
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();

    expect(find.text('Otra vista'), findsNothing);
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('al cerrar una ventana el foco no vuelve al campo', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();

    expect(find.text('Ventana'), findsNothing);
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('sin observador, el foco vuelve al campo al cerrar la ventana', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: _Form(focus: focus)));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();

    // Es el comportamiento que el observador evita.
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('el campo no se enfoca solo al montar la vista', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();

    expect(focus.hasFocus, isFalse);
  });
}
