import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portrai/src/widget/circular_reveal_painter.dart';

void main() {
  Future<void> pumpPainter(WidgetTester tester, {Offset? origin}) {
    return tester.pumpWidget(
      Center(
        child: SizedBox(
          width: 300,
          height: 400,
          child: CustomPaint(
            painter: CircularRevealPainter(
              color: Colors.black,
              progress: 1,
              origin: origin,
            ),
          ),
        ),
      ),
    );
  }

  group('CircularRevealPainter', () {
    testWidgets('should cover the canvas from its center when no origin is '
        'given', (tester) async {
      await pumpPainter(tester);

      expect(
        find.byType(CustomPaint),
        paints..circle(x: 150, y: 200, radius: 250),
      );
    });

    testWidgets('should reach the farthest corner when the origin is off '
        'center', (tester) async {
      await pumpPainter(tester, origin: Offset.zero);

      expect(find.byType(CustomPaint), paints..circle(x: 0, y: 0, radius: 500));
    });
  });
}
