import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro_neon/config.dart';
import 'package:pomodoro_neon/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> abrir(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const PomodoroApp());
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('abre em Foco com 25:00', (tester) async {
    await abrir(tester);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('FOCO'), findsOneWidget);
  });

  testWidgets('iniciar e pausar troca o ícone', (tester) async {
    await abrir(tester);
    await tester.tap(find.byKey(const Key('play')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    await tester.tap(find.byKey(const Key('play')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  testWidgets('pular vai para a pausa curta (05:00)', (tester) async {
    await abrir(tester);
    await tester.tap(find.byKey(const Key('pular')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('05:00'), findsOneWidget);
    expect(find.text('PAUSA CURTA'), findsOneWidget);
  });

  testWidgets('trocar modo pelo seletor', (tester) async {
    await abrir(tester);
    await tester.tap(find.text('Pausa longa'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('15:00'), findsOneWidget);
  });

  test('config calcula segundos e copia', () {
    const c = Config();
    expect(c.segundos(Modo.foco), 1500);
    expect(c.copia(foco: 50).segundos(Modo.foco), 3000);
    expect(c.copia(curta: 10).curta, 10);
  });
}
