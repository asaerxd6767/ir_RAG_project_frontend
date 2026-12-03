import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/pipeline_models.dart';
import '../../state/query_pipeline_controller.dart';
import 'pipeline_stepper.dart';

class QueryPipelineDialog extends StatefulWidget {
  const QueryPipelineDialog({
    super.key,
    required this.controller,
    required this.question,
  });

  final QueryPipelineController controller;
  final String question;

  @override
  State<QueryPipelineDialog> createState() => _QueryPipelineDialogState();
}

class _QueryPipelineDialogState extends State<QueryPipelineDialog> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _elapsedLabel(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final done = c.completed;
        final failed = c.failed;
        final statusColor = failed
            ? scheme.error
            : done
            ? scheme.primary
            : scheme.secondary;

        final steps = QueryPipelineController.steps;
        final displaySteps = <PipelineStep>[
          for (var i = 0; i < steps.length; i++)
            PipelineStep(
              id: steps[i].id,
              title: steps[i].title,
              subtitle: steps[i].subtitle,
              icon: steps[i].icon,
              detail: steps[i].detail,
              metric: i == 2 && c.sourceCount != null
                  ? '${c.sourceCount} chunks'
                  : i == 2 && c.currentIndex >= 2
                  ? 'searching'
                  : i == 5 && c.topScore != null
                  ? '${(c.topScore! * 100).round()}%'
                  : null,
            ),
        ];

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          failed
                              ? Icons.error_outline_rounded
                              : done
                              ? Icons.check_circle_rounded
                              : Icons.route_rounded,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              failed
                                  ? 'Pipeline interrupted'
                                  : done
                                  ? 'Answer ready'
                                  : 'Tracing RAG pipeline',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                            ),
                            Text(
                              failed
                                  ? 'The query could not be completed.'
                                  : done
                                  ? 'Retrieved context was used to generate the response.'
                                  : 'Live view of how your question becomes a grounded answer.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.5,
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _elapsedLabel(c.elapsed),
                          style: TextStyle(
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.35,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.format_quote_rounded,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.question,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  PipelineStepper(
                    steps: displaySteps,
                    currentIndex: c.currentIndex,
                    completed: c.completed,
                  ),
                  if (failed && c.error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: scheme.error.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Text(
                        c.error!,
                        style: TextStyle(color: scheme.error, fontSize: 12),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: done || failed
                        ? () => Navigator.of(context).pop()
                        : null,
                    child: Text(
                      done
                          ? 'View answer'
                          : failed
                          ? 'Close'
                          : 'Generating answer…',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
