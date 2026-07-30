import 'package:egrad_flutter/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the eGovPH MPIN login screen', (tester) async {
    await tester.pumpWidget(const EgradApp());

    expect(find.text('Welcome back, Juan'), findsOneWidget);
    expect(find.text('Enter your 6-digit MPIN'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
