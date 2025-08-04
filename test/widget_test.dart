// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:sfx_player/main.dart';
import 'package:sfx_player/services/theme_service.dart';

void main() {
  testWidgets('SFX Player app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    final themeService = ThemeService();
    await tester.pumpWidget(SfxPlayerApp(themeService: themeService));

    // Verify that the app loads
    expect(find.text('SFX Player'), findsOneWidget);
  });
}
