import 'package:flutter_test/flutter_test.dart';
import 'package:ir_rag_project/state/query_pipeline_controller.dart';
import 'package:ir_rag_project/ui/pipeline/query_pipeline_dialog.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('query pipeline dialog shows stages and completes', (
    tester,
  ) async {
    final controller = QueryPipelineController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QueryPipelineDialog(
            controller: controller,
            question: 'What is Python?',
          ),
        ),
      ),
    );

    controller.start();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Live RAG query pipeline'), findsOneWidget);
    expect(find.text('Query received'), findsOneWidget);
    expect(find.text('Vector similarity search'), findsOneWidget);
    expect(find.text('LLM synthesis'), findsOneWidget);
    expect(find.text('Generating grounded answer…'), findsOneWidget);

    controller.markCompleted(sourceCount: 3, topScore: 0.82);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Answer ready'), findsWidgets);
    expect(find.text('3 chunks'), findsOneWidget);
    expect(find.text('View answer'), findsOneWidget);
  });
}
