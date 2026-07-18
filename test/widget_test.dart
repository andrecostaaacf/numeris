import 'package:flutter_test/flutter_test.dart';
import 'package:numeris/core/app_state.dart';
import 'package:numeris/main.dart';

void main() {
  testWidgets('home exposes the main training modes', (tester) async {
    await tester.pumpWidget(NumerisApp(state: AppState()));

    expect(find.text('NUMERIS'), findsOneWidget);
    expect(find.text('60-second boost'), findsOneWidget);
    expect(find.text('Daily challenge'), findsOneWidget);
    expect(find.text('Math tables'), findsOneWidget);
    expect(find.text('Personal training'), findsOneWidget);
  });
}
