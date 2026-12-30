import 'package:flutter_test/flutter_test.dart';

import 'package:media_player/app.dart';

void main() {
  testWidgets('App opens the temporary screen', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Мой музыкальный плеер'), findsOneWidget);
  });
}