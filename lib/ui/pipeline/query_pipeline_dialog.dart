import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../core/pipeline_models.dart';
import '../../state/query_pipeline_controller.dart';
import '../../theme/app_theme.dart';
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
    final mm = d.inMinutes.toString().padLeft(2, '0');
    final ss = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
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
            ? scheme.secondary
            : scheme.primary;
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

        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Dialog(
            backgroundColor: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedContainer(
                          duration: AppMotion.medium,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Icon(
                            failed
                                ? Icons.error_outline_rounded
                                : done
                                ? Icons.verified_rounded
                                : Icons.route_rounded,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                failed
                                    ? 'Pipeline interrupted'
                                    : done
                                    ? 'Answer ready'
                                    : 'Live RAG query pipeline',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.4,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                failed
                                    ? 'The query could not be completed.'
                                    : done
                                    ? 'Retrieved evidence was synthesized into a grounded response.'
                                    : 'Transparent view from question to grounded answer.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      height: 1.45,
                                    ),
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
                              alpha: 0.55,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _elapsedLabel(c.elapsed),
                            style: TextStyle(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest.withValues(
                          alpha: 0.35,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.format_quote_rounded,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              widget.question,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: done ? 1 : (c.currentIndex + 1) / steps.length,
                        minHeight: 5,
                        backgroundColor: statusColor.withValues(alpha: 0.12),
                        color: statusColor,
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
                          borderRadius: BorderRadius.circular(14),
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
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: done || failed
                          ? () => Navigator.of(context).pop()
                          : null,
                      child: Text(
                        done
                            ? 'View answer'
                            : failed
                            ? 'Close'
                            : 'Generating grounded answer…',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
