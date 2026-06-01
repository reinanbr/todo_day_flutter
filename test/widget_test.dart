import 'package:flutter_test/flutter_test.dart';
import 'package:todo_day/main.dart';
import 'package:provider/provider.dart';
import 'package:todo_day/providers/task_provider.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TaskProvider(),
        child: const TodoDayApp(),
      ),
    );
    expect(find.byType(TodoDayApp), findsOneWidget);
  });
}
