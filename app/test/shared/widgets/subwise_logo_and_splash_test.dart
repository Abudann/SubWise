import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subwise/core/theme/app_theme.dart';
import 'package:subwise/features/dashboard/domain/models/dashboard_view_state.dart';
import 'package:subwise/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:subwise/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:subwise/shared/widgets/subwise_logo.dart';
import 'package:subwise/shared/widgets/subwise_splash_overlay.dart';

void main() {
  testWidgets(
    'SubWiseLogo renders at multiple sizes and drawProgress values',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SubWiseLogo(size: 24, drawProgress: 0),
                  SizedBox(width: 8),
                  SubWiseLogo(drawProgress: 0.5),
                  SizedBox(width: 8),
                  SubWiseLogo(size: 88, showBackground: false),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byType(SubWiseLogo), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'SubWiseSplashOverlay shows Kinetic Loop S intro then settles cleanly',
    (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: SubWiseSplashOverlay(
            child: Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => tapped = true,
                  child: const Text('Aksi Utama'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(SubWiseLogo), findsOneWidget);
      expect(find.text('SubWise'), findsOneWidget);
      expect(find.text('Private Subscription Ledger'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(SubWiseLogo), findsNothing);
      expect(find.text('SubWise'), findsNothing);

      await tester.tap(find.text('Aksi Utama'));
      expect(tapped, isTrue);
    },
  );

  testWidgets(
    'SubWiseSplashOverlay bypasses animation when disableAnimations is true',
    (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.light,
            home: const SubWiseSplashOverlay(
              child: Scaffold(
                body: Text('Siap Pakai'),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(SubWiseLogo), findsNothing);
      expect(find.text('Siap Pakai'), findsOneWidget);
    },
  );

  testWidgets(
    'DashboardScreen header displays SubWiseLogo left of SubWise title '
    'without overflow at 360x800 and 1.3x text scale',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            dashboardViewStateProvider.overrideWithValue(
              const AsyncValue<DashboardViewState>.data(
                DashboardViewState.empty(),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.3),
                ),
                child: child!,
              );
            },
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SubWiseLogo), findsOneWidget);
      expect(find.text('SubWise'), findsOneWidget);

      final logoRect = tester.getRect(find.byType(SubWiseLogo));
      final titleRect = tester.getRect(find.text('SubWise'));
      expect(logoRect.right, lessThan(titleRect.left));
      expect(tester.takeException(), isNull);
    },
  );
}
