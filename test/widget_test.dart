import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:near/app/near_app.dart';

void main() {
  testWidgets('discovery home renders without login or backend credentials',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NearApp()));
    await tester.pump();

    expect(find.text('NEAR'), findsOneWidget);
    expect(find.text('Your local world,\nin one place.'), findsOneWidget);
    expect(find.text('Use my location'), findsOneWidget);
  });
}
