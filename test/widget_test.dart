import 'package:flutter_test/flutter_test.dart';
import 'package:numeris/core/app_state.dart';
import 'package:numeris/main.dart';

void main() {
  testWidgets('home shows today with the daily workout', (tester) async {
    await tester.pumpWidget(NumerisApp(state: AppState()));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily Workout'), findsOneWidget);
    expect(find.text('60-Second Sprint'), findsOneWidget);
  });
}
