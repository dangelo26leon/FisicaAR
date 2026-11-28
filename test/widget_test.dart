import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fisica_ar/features/splash/splash_screen.dart';
import 'package:fisica_ar/main.dart';

void main() {
  testWidgets('Splash navega al Login tras la animación',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FisicaArApp()));

    // Calentamiento (6 frames) antes de arrancar la animación
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    // Splash visible (marca aparece a los ~2350 ms del ciclo)
    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.byType(SplashScreen), findsOneWidget);

    // Fin del ciclo (3400 ms) + pausa final (1600 ms) → Login
    await tester.pump(const Duration(milliseconds: 3400));
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    // Header de pestañas
    expect(find.text('Iniciar Sesión'), findsOneWidget);
    expect(find.text('Crear Cuenta'), findsOneWidget);
    // Formulario de login
    expect(find.text('Correo escolar o usuario'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
    expect(find.text('¿Olvidaste tu clave?'), findsOneWidget);
    expect(find.text('Recordar en este dispositivo'), findsOneWidget);
    expect(find.text('Ingresar al Laboratorio'), findsOneWidget);
  });

  testWidgets('Toque en el splash salta al Login',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FisicaArApp()));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byType(SplashScreen));
    await tester.pumpAndSettle();

    expect(find.text('Correo escolar o usuario'), findsOneWidget);
  });
}
