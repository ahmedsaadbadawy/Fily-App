import 'package:fily/core/theme/fily_colors.dart';
import 'package:fily/core/theme/fily_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Replace the scaffold counter smoke test: the Fily root widget comes in
/// Phase 0 step "app wiring". This smoke test pins the shipped theme tokens
/// (palette, M3 color scheme, typography) so the design system stays stable.
void main() {
  testWidgets('Fily theme builds with the design tokens', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, child) => MaterialApp(
          theme: FilyTheme.light(),
          darkTheme: FilyTheme.dark(),
          home: Scaffold(body: const Text('fily')),
        ),
      ),
    );

    final light = FilyTheme.light();
    final dark = FilyTheme.dark();

    expect(light.useMaterial3, isTrue);
    expect(light.colorScheme.surface, const Color(0xFFFFFFFF));
    expect(dark.colorScheme.surface, const Color(0xFF0B0F17));
    expect(light.colorScheme.primary, const Color(0xFF1E293B));
    // Accent (web --color-accent) drives the secondary role.
    expect(light.colorScheme.secondary, FilyColors.accent);
    expect(find.text('fily'), findsOneWidget);
  });
}
