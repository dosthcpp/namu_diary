import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namu_diary/theme/namu_theme_tokens.dart';

void main() {
  test('dark theme uses dark surface and on-surface tokens', () {
    final theme = buildNamuTheme(Brightness.dark);

    expect(theme.scaffoldBackgroundColor, namuDarkColorTokens.surface);
    expect(theme.colorScheme.surface, namuDarkColorTokens.surface);
    expect(theme.colorScheme.surfaceContainerLowest,
        namuDarkColorTokens.surfaceContainerLowest);
    expect(theme.colorScheme.onSurface, namuDarkColorTokens.onSurface);
    expect(theme.colorScheme.onSurfaceVariant,
        namuDarkColorTokens.onSurfaceVariant);
  });

  testWidgets('context tokens follow MaterialApp dark theme',
      (WidgetTester tester) async {
    late NamuColorTokens colors;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildNamuTheme(Brightness.light),
        darkTheme: buildNamuTheme(Brightness.dark),
        themeMode: ThemeMode.dark,
        home: Builder(
          builder: (context) {
            colors = context.namuScheme;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(colors.surface, namuDarkColorTokens.surface);
    expect(colors.onSurface, namuDarkColorTokens.onSurface);
    expect(colors.onSurfaceVariant, namuDarkColorTokens.onSurfaceVariant);
  });
}
