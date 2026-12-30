import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:portrai/src/feature/job_opening/job_opening.dart';
import 'package:portrai/src/feature/portfolio/presentation/screen/portfolio/bloc/_bloc.dart';
import 'package:portrai/src/feature/portfolio/presentation/screen/portfolio/widget/header/secret_logo_widget.dart';
import 'package:portrai/src/feature/portfolio/presentation/screen/portfolio/widget/header/secret_reveal_widget.dart';

import '../../../../../../../../mock/feature/portfolio/presentation/screen/portfolio/bloc/mock_portfolio_bloc.dart';
import '../../../../../../../../util/test_wrapper_widget.dart';

void main() {
  const openedText = 'job openings';

  Future<void> pumpLogo(WidgetTester tester) async {
    final bloc = MockPortfolioBloc()..stubState(const LoadingState());
    addTearDown(bloc.close);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          // The logo loops, so its ticker is muted to let pumpAndSettle
          // finish.
          builder: (_, _) => BlocProvider<PortfolioBloc>.value(
            value: bloc,
            child: const Scaffold(
              body: TickerMode(
                enabled: false,
                child: SecretLogoWidget(width: 80),
              ),
            ),
          ),
        ),
        GoRoute(
          name: JobOpeningModuleRoute.jobOpenings.name,
          path: JobOpeningModuleRoute.jobOpenings.path,
          builder: (_, _) => const Text(openedText),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      TestWidgetWrapper(routerConfig: router, child: const SizedBox.shrink()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapLogo(WidgetTester tester, int times) async {
    for (var tapIndex = 0; tapIndex < times; tapIndex++) {
      await tester.tap(find.byType(SecretLogoWidget));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('SecretLogoWidget', () {
    testWidgets('should open the job openings only when the seventh tap '
        'arrives', (tester) async {
      await pumpLogo(tester);

      await tapLogo(tester, 6);
      await tester.pumpAndSettle();
      expect(find.text(openedText), findsNothing);

      await tapLogo(tester, 1);
      await tester.pumpAndSettle();
      expect(find.text(openedText), findsOneWidget);
    });

    testWidgets('should cover the screen before opening when the seventh tap '
        'arrives', (tester) async {
      await pumpLogo(tester);

      await tapLogo(tester, 7);
      expect(find.byType(SecretRevealWidget), findsOneWidget);
      expect(find.text(openedText), findsNothing);

      await tester.pumpAndSettle();
      expect(find.text(openedText), findsOneWidget);
      expect(find.byType(SecretRevealWidget), findsNothing);
    });

    testWidgets('should open without the reveal when animations are disabled', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpLogo(tester);

      await tapLogo(tester, 7);
      expect(find.byType(SecretRevealWidget), findsNothing);

      await tester.pumpAndSettle();
      expect(find.text(openedText), findsOneWidget);
    });

    testWidgets('should start counting again when the taps pause too long', (
      tester,
    ) async {
      await pumpLogo(tester);

      await tapLogo(tester, 6);
      await tester.pump(SecretLogoWidget.tapTimeout);
      await tapLogo(tester, 6);
      await tester.pumpAndSettle();
      expect(find.text(openedText), findsNothing);

      await tapLogo(tester, 1);
      await tester.pumpAndSettle();
      expect(find.text(openedText), findsOneWidget);
    });
  });
}
