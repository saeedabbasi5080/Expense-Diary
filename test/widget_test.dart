import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kharjam/main.dart';

void main() {
  testWidgets('Kharjam app smoke test', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: KharjamApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('خرجم'), findsWidgets);
  });
}
