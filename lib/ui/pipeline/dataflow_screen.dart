import 'package:material_ui/material_ui.dart';

import '../../core/pipeline_models.dart';
import '../../theme/app_theme.dart';
import '../widgets/bottom_padding.dart';

class DataflowScreen extends StatefulWidget {
  const DataflowScreen({super.key});

  @override
  State<DataflowScreen> createState() => _DataflowScreenState();
}

class _DataflowScreenState extends State<DataflowScreen> {
  int _selected = 0;

  static const String _sample =
      'Python is an easy to learn, powerful programming language. '
      'It has efficient high-level data structures and a simple but effective approach to object-oriented programming!';

  static final List<_StageInfo> _stages = <_StageInfo>[
    _StageInfo(
      step: PipelineStep(
        id: 'source',
        title: 'Document Source',
        subtitle: 'Raw corpus input',
        icon: Icons.description_outlined,
        detail: 'Raw documents are collected from URLs/files and extracted as text.',
      ),
      inputLabel: 'Source',
      outputLabel: 'Extracted text',
      input: 'URL: https://docs.python.org/3/tutorial/\nContent-Type: text/html\nStatus: 200 OK',
      output: _sample,
      counts: ['1 document', '153 chars'],
      color: const Color(0xFF1A73B8),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'chunk',
        title: 'Chunking',
        subtitle: 'Split into retrieval units',
        icon: Icons.view_module_outlined,
        detail: 'Large documents are split into overlapping or section-aware chunks for precise retrieval.',
      ),
      inputLabel: 'Full text',
      outputLabel: 'Chunks',
      input: _sample,
      output: '[c001] Python is an easy to learn, powerful programming language.\n\n[c002] It has efficient high-level data structures and a simple but effective approach to object-oriented programming!',
      counts: ['2 chunks', '~20 words/chunk'],
      color: const Color(0xFF00897B),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'tokenize',
        title: 'Tokenization',
        subtitle: 'Break text into tokens',
        icon: Icons.text_fields_rounded,
        detail: 'Text is normalized and split into tokens while handling punctuation and case.',
      ),
      inputLabel: 'Chunk text',
      outputLabel: 'Tokens',
      input: 'Python is an easy to learn, powerful programming language.',
      output:
          '[python, is, an, easy, to, learn, powerful, programming, language]',
      counts: ['9 tokens', 'normalized'],
      color: const Color(0xFF5C6BC0),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'stopwords',
        title: 'Stop-Word Removal',
        subtitle: 'Drop low-information words',
        icon: Icons.filter_alt_outlined,
        detail:
            'Common function words with little retrieval value are removed.',
      ),
      inputLabel: 'Tokens',
      outputLabel: 'Filtered tokens',
      input:
          '[python, is, an, easy, to, learn, powerful, programming, language]',
      output: '[python, easy, learn, powerful, programming, language]',
      counts: ['6 tokens', '-3 stop words'],
      color: const Color(0xFFEF6C00),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'stem',
        title: 'Stemming / Lemmatization',
        subtitle: 'Normalize word forms',
        icon: Icons.auto_fix_high_rounded,
        detail: 'Word variants are reduced to a shared form so queries match related document terms.',
      ),
      inputLabel: 'Filtered tokens',
      outputLabel: 'Normalized terms',
      input: '[python, easy, learn, powerful, programming, language]',
      output: '[python, easi, learn, power, program, languag]',
      counts: ['6 stems', 'form-normalized'],
      color: const Color(0xFF8E24AA),
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'vector',
        title: 'Embeddings & Vector Store',
        subtitle: 'Index for similarity search',
        icon: Icons.storage_rounded,
        detail: 'Terms are weighted as TF-IDF vectors and stored in the index for fast cosine-similarity retrieval.',
      ),
      inputLabel: 'Normalized terms',
      outputLabel: 'Indexed vector',
      input: '[python, easi, learn, power, program, languag]',
      output: 'chunk_id: c001\nvector: {python:0.42, learn:0.31, program:0.38, ...}\nnorm: 1.00\nindex: data/index/index.json\nstatus: searchable',
      counts: ['TF-IDF vector', 'searchable'],
      color: const Color(0xFF039BE5),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1040;
        final selected = _stages[_selected];
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 24 : 16,
          ).copyWith(top: 16, bottom: BottomPadding.of(context, minimum: 96)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, scheme),
                  const SizedBox(height: 18),
                  _pipelineStrip(context, scheme),
                  const SizedBox(height: 18),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 340, child: _stageList(scheme)),
                        const SizedBox(width: 16),
                        Expanded(child: _StageDetail(stage: selected)),
                      ],
                    )
                  else ...[
                    _stageList(scheme),
                    const SizedBox(height: 14),
                    _StageDetail(stage: selected),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            scheme.primary.withValues(alpha: 0.14),
            scheme.secondary.withValues(alpha: 0.08),
            scheme.surfaceContainerLow,
          ],
        ),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.hub_rounded, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Document-to-Vector Dataflow',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Interactive view of how raw documents become searchable retrieval evidence.',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pipelineStrip(BuildContext context, ColorScheme scheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < _stages.length; i++) ...[
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _selected = i),
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    curve: AppMotion.ease,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: i == _selected
                          ? _stages[i].color.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: i == _selected
                            ? _stages[i].color.withValues(alpha: 0.3)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _stages[i].step.icon,
                          size: 16,
                          color: i == _selected
                              ? _stages[i].color
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _stages[i].step.title,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: i == _selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: i == _selected
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (i < _stages.length - 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: scheme.outlineVariant,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _stageList(ColorScheme scheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            for (var i = 0; i < _stages.length; i++)
              _StageListTile(
                stage: _stages[i],
                selected: i == _selected,
                isLast: i == _stages.length - 1,
                onTap: () => setState(() => _selected = i),
              ),
          ],
        ),
      ),
    );
  }
}

class _StageInfo {
  const _StageInfo({
    required this.step,
    required this.inputLabel,
    required this.outputLabel,
    required this.input,
    required this.output,
    required this.counts,
    required this.color,
  });
  final PipelineStep step;
  final String inputLabel;
  final String outputLabel;
  final String input;
  final String output;
  final List<String> counts;
  final Color color;
}

class _StageListTile extends StatelessWidget {
  const _StageListTile({
    required this.stage,
    required this.selected,
    required this.isLast,
    required this.onTap,
  });
  final _StageInfo stage;
  final bool selected;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? stage.color.withValues(alpha: 0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                AnimatedContainer(
                  duration: AppMotion.fast,
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selected
                        ? stage.color
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    stage.step.icon,
                    size: 17,
                    color: selected ? Colors.white : scheme.onSurfaceVariant,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 20,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: scheme.outlineVariant.withValues(alpha: 0.4),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stage.step.title,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      stage.step.subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageDetail extends StatelessWidget {
  const _StageDetail({required this.stage});
  final _StageInfo stage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: stage.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(stage.step.icon, color: stage.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stage.step.title,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        stage.step.detail ?? stage.step.subtitle,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in stage.counts)
                  Chip(
                    label: Text(
                      c,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 700;
                final before = _Panel(
                  label: stage.inputLabel,
                  text: stage.input,
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                );
                final after = _Panel(
                  label: stage.outputLabel,
                  text: stage.output,
                  color: stage.color.withValues(alpha: 0.06),
                  accent: stage.color,
                );
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: before),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 48,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: stage.color,
                        ),
                      ),
                      Expanded(child: after),
                    ],
                  );
                }
                return Column(
                  children: [
                    before,
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Icon(
                        Icons.arrow_downward_rounded,
                        color: stage.color,
                      ),
                    ),
                    after,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.label,
    required this.text,
    required this.color,
    this.accent,
  });
  final String label;
  final String text;
  final Color color;
  final Color? accent;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final a = accent ?? scheme.primary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: a, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: a,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SelectableText(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              height: 1.6,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
