import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admob_challenge/widgets/custom_primary_button.dart';

void main() {
  testWidgets('Özel buton tıklamayı iletir', (tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomPrimaryButton(
            label: 'Başla',
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Başla'));
    expect(tapped, isTrue);
  });
}
