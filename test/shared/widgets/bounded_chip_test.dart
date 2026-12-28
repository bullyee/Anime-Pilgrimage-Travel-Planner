import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/shared/widgets/bounded_chip.dart';

void main() {
  testWidgets('BoundedChip gives ChoiceChip finite maxWidth inside horizontal scroll', (tester) async {
    BoxConstraints? seen;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                BoundedChip(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      seen = constraints;
                      return ChoiceChip(
                        label: const Text('全部'),
                        selected: true,
                        onSelected: (_) {},
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(seen, isNotNull);
    expect(seen!.maxWidth, 360);
    expect(seen!.maxWidth.isFinite, isTrue);

    final chipSize = tester.getSize(find.byType(ChoiceChip));
    expect(chipSize.width, lessThan(200));
    expect(find.text('全部'), findsOneWidget);
  });

  testWidgets('BoundedChip caps oversized labels without overflow', (tester) async {
    final longLabel = '超長標籤名稱' * 15;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                BoundedChip(
                  maxWidth: 240,
                  child: ChoiceChip(
                    label: Text(longLabel),
                    selected: false,
                    onSelected: (_) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ChoiceChip)).width, lessThanOrEqualTo(240));
  });
}
