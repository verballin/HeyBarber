import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:barber_app/screens/home_screen.dart';

void main() {
  testWidgets('Home screen renders at mobile width', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('Halo, User!'), findsOneWidget);
    expect(find.text('1.500 Pts'), findsOneWidget);
    expect(find.text('PROMO AKTIF'), findsOneWidget);
    expect(find.text('LAYANAN'), findsOneWidget);
    expect(find.text('Barber Terbaik'), findsOneWidget);
    expect(find.text('Barber Rizky'), findsOneWidget);
  });
}
