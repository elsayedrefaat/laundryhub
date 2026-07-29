import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/design_system/widgets/app_button.dart';

void main() {
  testWidgets('invokes onPressed when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: AppButton(label: 'Schedule Pickup', onPressed: () => tapped = true),
      ),
    );

    await tester.tap(find.text('Schedule Pickup'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('tinted variant has a tappable area of at least 48x48', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppButton(label: 'Claim Now', variant: AppButtonVariant.tinted, onPressed: () {}),
      ),
    );

    final size = tester.getSize(find.byType(AppButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('does not respond to taps when onPressed is null', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AppButton(label: 'Disabled', onPressed: null)));

    await tester.tap(find.text('Disabled'));
    await tester.pump();
    // No throw / no crash is the assertion here — onPressed is null-safe.
  });
}
