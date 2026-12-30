import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:portrai/src/feature/job_opening/job_opening.dart';
import 'package:portrai/src/feature/portfolio/presentation/screen/portfolio/bloc/_bloc.dart';
import 'package:portrai/src/feature/portfolio/presentation/screen/portfolio/widget/header/secret_reveal_widget.dart';
import 'package:portrai/src/route/route.dart';

/// The header logo. Tapping it [requiredTapCount] times opens the job
/// openings, which ask for sign-in first when nobody is signed in.
class SecretLogoWidget extends StatefulWidget {
  const SecretLogoWidget({required this.width, super.key});

  static const int requiredTapCount = 7;

  /// A longer pause between two taps starts the count again.
  static const Duration tapTimeout = Duration(seconds: 2);

  final double width;

  @override
  State<SecretLogoWidget> createState() => _SecretLogoWidgetState();
}

class _SecretLogoWidgetState extends State<SecretLogoWidget> {
  int _tapCount = 0;
  Timer? _resetTimer;
  OverlayEntry? _revealEntry;

  void _onTap() {
    if (_revealEntry != null) return;
    _resetTimer?.cancel();
    _tapCount++;
    if (_tapCount < SecretLogoWidget.requiredTapCount) {
      _resetTimer = Timer(SecretLogoWidget.tapTimeout, () => _tapCount = 0);
      return;
    }
    _tapCount = 0;
    context.bloc.add(const LogoUnlockClickEvent('header_logo'));
    if (MediaQuery.disableAnimationsOf(context)) {
      _openJobOpenings();
      return;
    }
    _revealJobOpenings();
  }

  void _openJobOpenings() =>
      context.pushScreen(JobOpeningModuleRoute.jobOpenings);

  // The circle lives in the root overlay, so it stays on top while the next
  // screen opens.
  void _revealJobOpenings() {
    final overlay = Overlay.of(context, rootOverlay: true);
    final logo = context.findRenderObject()! as RenderBox;
    final origin = logo.localToGlobal(
      logo.size.center(Offset.zero),
      ancestor: overlay.context.findRenderObject(),
    );
    final color = context.colorPalette.surface.surface.color;
    final revealEntry = OverlayEntry(
      builder: (_) => SecretRevealWidget(
        origin: origin,
        color: color,
        onCovered: _openJobOpenings,
        onFinished: _removeReveal,
      ),
    );
    _revealEntry = revealEntry;
    overlay.insert(revealEntry);
  }

  void _removeReveal() {
    _revealEntry
      ?..remove()
      ..dispose();
    _revealEntry = null;
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _removeReveal();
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
