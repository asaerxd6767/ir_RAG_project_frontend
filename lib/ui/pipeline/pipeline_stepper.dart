import 'package:material_ui/material_ui.dart';

import '../../core/pipeline_models.dart';

class PipelineStepper extends StatelessWidget {
  const PipelineStepper({
    super.key,
    required this.steps,
    required this.currentIndex,
    required this.completed,
    this.compact = false,
  });

  final List<PipelineStep> steps;
  final int currentIndex;
  final bool completed;
  final bool compact;

  PipelineStepState _stateFor(int index) {
    if (completed || index < currentIndex) return PipelineStepState.completed;
    if (index == currentIndex) return PipelineStepState.active;
    return PipelineStepState.pending;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _StepTile(
            step: steps[i],
            state: _stateFor(i),
            isLast: i == steps.length - 1,
            compact: compact,
          ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.step,
    required this.state,
    required this.isLast,
    required this.compact,
  });

  final PipelineStep step;
  final PipelineStepState state;
  final bool isLast;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = state == PipelineStepState.active;
    final done = state == PipelineStepState.completed;
    final color = done
        ? scheme.primary
        : active
        ? scheme.secondary
        : scheme.outlineVariant;
    final labelColor = done || active
        ? scheme.onSurface
        : scheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 36,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? color
                      : active
                      ? color.withValues(alpha: 0.14)
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  border: Border.all(color: color, width: active ? 2 : 1.5),
                ),
                child: Icon(
                  done ? Icons.check_rounded : step.icon,
                  size: 16,
                  color: done ? scheme.onPrimary : color,
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: compact ? 24 : 32,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: done
                      ? color.withValues(alpha: 0.55)
                      : scheme.outlineVariant.withValues(alpha: 0.4),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 4, bottom: isLast ? 0 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        step.title,
                        style: TextStyle(
                          fontWeight: active || done
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 13.5,
                          color: labelColor,
                        ),
                      ),
                    ),
                    if (step.metric != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          step.metric!,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  active ? (step.detail ?? step.subtitle) : step.subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
