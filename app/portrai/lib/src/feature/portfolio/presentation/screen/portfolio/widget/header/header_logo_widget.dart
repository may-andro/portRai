import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:portrai/src/feature/job_opening/job_opening.dart';
import 'package:portrai/src/feature/portfolio/presentation/screen/portfolio/bloc/_bloc.dart';
import 'package:portrai/src/route/route.dart';

/// The header logo. Tapping it [requiredTapCount] times opens the job
/// openings, which ask for sign-in first when nobody is signed in.
class HeaderLogoWidget extends StatefulWidget {
  const HeaderLogoWidget({required this.width, super.key});

  static const int requiredTapCount = 7;

  /// A longer pause between two taps starts the count again.
  static const Duration tapTimeout = Duration(seconds: 2);

  final double width;

  @override
  State<HeaderLogoWidget> createState() => _HeaderLogoWidgetState();
}

class _HeaderLogoWidgetState extends State<HeaderLogoWidget> {
  int _tapCount = 0;
  Timer? _resetTimer;

  void _onTap() {
    _resetTimer?.cancel();
    _tapCount++;
    if (_tapCount < HeaderLogoWidget.requiredTapCount) {
      _resetTimer = Timer(HeaderLogoWidget.tapTimeout, () => _tapCount = 0);
      return;
    }
    _tapCount = 0;
    context.bloc.add(const LogoUnlockClickEvent('header_logo'));
    context.pushScreen(JobOpeningModuleRoute.jobOpenings);
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _onTap,
      child: DSLottieIllustrationWidget(
        illustration: DSLottieIllustration.logo,
        width: widget.width,
      ),
    );
  }
}
