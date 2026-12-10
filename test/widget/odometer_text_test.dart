import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/theme/app_theme.dart';
import 'package:trading_app/core/widgets/odometer_text.dart';

void main() {
  group('OdometerText vertical digit spinner', () {
    testWidgets(
      'rolls up/down on value change, preserves find.text, and handles length changes smoothly',
      (tester) async {
        var price = '₹999.95';
        var rollUp = true;

        late StateSetter setHostState;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  setHostState = setState;
                  return Center(
                    child: OdometerText(
                      text: price,
                      style: AppTheme.numericStyle(context, fontSize: 20),
                      rollUp: rollUp,
                    ),
                  );
                },
              ),
            ),
          ),
        );

        expect(find.text('₹999.95'), findsOneWidget);
        expect(find.byType(ClipRect), findsNothing);

        // Move upward across 4->5 digits boundary: ₹999.95 -> ₹1,000.00
        setHostState(() {
          price = '₹1,000.00';
          rollUp = true;
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('₹1,000.00'), findsOneWidget);
        expect(find.byType(ClipRect), findsWidgets);

        // Verify upward roll geometry: incoming FractionalTranslation starts positive Y and fades in
        final translationsUp = tester.widgetList<FractionalTranslation>(
          find.byType(FractionalTranslation),
        );
        expect(translationsUp.any((ft) => ft.translation.dy > 0), isTrue);

        // Settle roll cleanly
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.byType(ClipRect), findsNothing);
        expect(find.text('₹1,000.00'), findsOneWidget);

        // Move downward quickly: ₹1,000.00 -> ₹998.50 -> ₹998.10 mid-flight
        setHostState(() {
          price = '₹998.50';
          rollUp = false;
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));

        final translationsDown = tester.widgetList<FractionalTranslation>(
          find.byType(FractionalTranslation),
        );
        expect(translationsDown.any((ft) => ft.translation.dy < 0), isTrue);

        // Retarget mid-roll without restarting glitch
        setHostState(() {
          price = '₹998.10';
          rollUp = false;
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('₹998.10'), findsOneWidget);
        expect(find.byType(ClipRect), findsNothing);
      },
    );

    testWidgets(
      'disabled odometer updates text immediately with zero rolling reels',
      (tester) async {
        var price = '₹1,200.00';
        late StateSetter setHostState;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(odometerEnabled: false),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  setHostState = setState;
                  return Center(
                    child: OdometerText(
                      text: price,
                      style: AppTheme.numericStyle(context, fontSize: 18),
                      enabled: false,
                    ),
                  );
                },
              ),
            ),
          ),
        );

        setHostState(() => price = '₹1,250.45');
        await tester.pump();
        expect(find.text('₹1,250.45'), findsOneWidget);
        expect(find.byType(ClipRect), findsNothing);
      },
    );
  });
}
