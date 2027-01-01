import 'package:carpets_tasks/core/constants/app_radius.dart';
import 'package:carpets_tasks/core/constants/app_spacing.dart';
import 'package:carpets_tasks/core/theme/app_color_scheme.dart';
import 'package:carpets_tasks/core/theme/app_semantic_colors.dart';
import 'package:carpets_tasks/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final themes = [
    (name: 'light', theme: AppTheme.lightTheme, colors: AppColorScheme.light),
    (name: 'dark', theme: AppTheme.darkTheme, colors: AppColorScheme.dark),
  ];

  for (final variant in themes) {
    group('${variant.name} theme', () {
      test('uses accessible shared component colors and dimensions', () {
        final theme = variant.theme;
        final colors = variant.colors;

        expect(theme.appBarTheme.backgroundColor, colors.surface);
        expect(theme.appBarTheme.iconTheme?.color, colors.onSurface);
        expect(theme.cardTheme.color, colors.surfaceContainerLow);
        expect(
          (theme.cardTheme.shape! as RoundedRectangleBorder).side.color,
          colors.outline,
        );

        final input = theme.inputDecorationTheme;
        expect(input.contentPadding, Spacing.inputFieldContentPadding);
        expect(input.constraints?.minHeight, Spacing.inputFieldMinHeight);
        for (final border in [
          input.border,
          input.enabledBorder,
          input.focusedBorder,
          input.errorBorder,
          input.disabledBorder,
          input.focusedErrorBorder,
        ]) {
          expect(border, isA<OutlineInputBorder>());
          expect(
            (border! as OutlineInputBorder).borderRadius,
            AppRadius.borderRadiusSmall,
          );
        }

        expect(
          theme.elevatedButtonTheme.style?.backgroundColor?.resolve({}),
          colors.primary,
        );
        expect(
          theme.elevatedButtonTheme.style?.foregroundColor?.resolve({}),
          colors.onPrimary,
        );
        expect(
          theme.textButtonTheme.style?.foregroundColor?.resolve({}),
          colors.primary,
        );
        expect(
          theme.textButtonTheme.style?.foregroundColor?.resolve({
            WidgetState.disabled,
          }),
          colors.onSurfaceVariant,
        );
        expect(
          theme.iconButtonTheme.style?.foregroundColor?.resolve({}),
          colors.onSurfaceVariant,
        );
        expect(
          theme.iconButtonTheme.style?.foregroundColor?.resolve({
            WidgetState.disabled,
          }),
          colors.onSurfaceVariant,
        );
        expect(
          theme.iconButtonTheme.style?.foregroundColor?.resolve({
            WidgetState.selected,
          }),
          colors.onPrimaryContainer,
        );
        expect(
          theme.iconButtonTheme.style?.backgroundColor?.resolve({
            WidgetState.selected,
          }),
          colors.primaryContainer,
        );
        expect(
          theme.textButtonTheme.style?.minimumSize?.resolve({}),
          const Size(Spacing.touchTargetMin, Spacing.touchTargetMin),
        );
        expect(
          theme.iconButtonTheme.style?.minimumSize?.resolve({}),
          const Size(Spacing.touchTargetMin, Spacing.touchTargetMin),
        );
        expect(theme.navigationBarTheme.backgroundColor, colors.surface);
        expect(
          theme.navigationBarTheme.iconTheme?.resolve({
            WidgetState.selected,
          })?.color,
          colors.onPrimaryContainer,
        );
        expect(
          theme.navigationBarTheme.labelTextStyle?.resolve({
            WidgetState.selected,
          })?.color,
          colors.onPrimaryContainer,
        );
        expect(
          theme.navigationBarTheme.labelTextStyle
              ?.resolve(<WidgetState>{})
              ?.color,
          colors.onSurfaceVariant,
        );
        expect(theme.extension<AppSemanticColors>(), isNotNull);

        final semanticColors = theme.extension<AppSemanticColors>()!;
        expect(
          _contrastRatio(colors.onSurface, colors.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(colors.onSurfaceVariant, colors.surfaceContainerLow),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(colors.primary, colors.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(colors.onPrimary, colors.primary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(colors.onPrimaryContainer, colors.primaryContainer),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(colors.onSurface, colors.surfaceContainerLow),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(colors.outline, colors.surfaceContainerLow),
          greaterThanOrEqualTo(3),
        );
        expect(
          _contrastRatio(colors.secondary, colors.surfaceContainerLow),
          greaterThanOrEqualTo(3),
        );
        expect(
          _contrastRatio(colors.error, colors.surfaceContainerLow),
          greaterThanOrEqualTo(3),
        );
        expect(
          _contrastRatio(colors.onSurfaceVariant, colors.surfaceContainerHigh),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(colors.primary, colors.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(colors.onSurfaceVariant, colors.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(semanticColors.success, colors.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(semanticColors.warning, colors.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(semanticColors.info, colors.surface),
          greaterThanOrEqualTo(4.5),
        );
      });

      testWidgets('renders text fields at the shared minimum height', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: variant.theme,
            home: const Scaffold(
              body: Center(
                child: SizedBox(
                  width: 280,
                  child: TextField(
                    decoration: InputDecoration(labelText: 'Field'),
                  ),
                ),
              ),
            ),
          ),
        );

        expect(
          tester.getSize(find.byType(TextField)).height,
          greaterThanOrEqualTo(Spacing.inputFieldMinHeight),
        );
      });

      testWidgets('renders shared components with the theme in place', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: variant.theme,
            home: Scaffold(
              appBar: AppBar(
                leading: const BackButton(),
                title: const Text('Theme sample'),
              ),
              body: Padding(
                padding: Spacing.mediumPadding,
                child: Column(
                  children: [
                    Card(
                      child: Padding(
                        padding: Spacing.smallPadding,
                        child: const Text('Card'),
                      ),
                    ),
                    const TextField(
                      decoration: InputDecoration(labelText: 'Field'),
                    ),
                    FilledButton(onPressed: () {}, child: const Text('Filled')),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Outlined'),
                    ),
                    TextButton(onPressed: () {}, child: const Text('Text')),
                    IconButton(onPressed: () {}, icon: const Icon(Icons.home)),
                    const TextButton(
                      onPressed: null,
                      child: Text('Disabled text'),
                    ),
                    const IconButton(
                      onPressed: null,
                      icon: Icon(Icons.settings),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: 0,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.settings_outlined),
                    label: 'Settings',
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.byType(AppBar), findsOneWidget);
        expect(find.byType(BackButton), findsOneWidget);
        expect(find.byType(Card), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
        expect(find.byType(FilledButton), findsOneWidget);
        expect(find.byType(OutlinedButton), findsOneWidget);
        expect(find.byType(TextButton), findsNWidgets(2));
        expect(find.byType(IconButton), findsNWidgets(3));
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }
}

double _contrastRatio(Color foreground, Color background) {
  final luminances = [
    foreground.computeLuminance(),
    background.computeLuminance(),
  ]..sort();

  return (luminances.last + 0.05) / (luminances.first + 0.05);
}
