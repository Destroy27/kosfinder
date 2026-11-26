import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/pages/about_page.dart';

void main() {
  testWidgets('Halaman About menampilkan NIM dan Nama', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutPage()));
    expect(
      find.text('2415051074 - Gede Pasek Ary Sugiantara'),
      findsOneWidget,
    );
  });
}
