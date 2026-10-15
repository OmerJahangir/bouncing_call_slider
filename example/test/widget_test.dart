import 'package:bouncing_call_slider/bouncing_call_slider.dart';
import 'package:bouncing_call_slider_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the demo slider', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.byType(BouncingCallSlider), findsOneWidget);
    expect(find.text('Swipe up to answer'), findsOneWidget);
  });
}
