// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TodoApp());
    expect(find.byType(TodoApp), findsOneWidget);
  });
}
