import 'package:material_ui/material_ui.dart';

import '../../core/pipeline_models.dart';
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
        title: 'Document source',
        subtitle: 'Raw page/document text',
        icon: Icons.description_outlined,
        detail: 'The crawler or upload provides raw content.',
      ),
      inputLabel: 'Source',
      outputLabel: 'Extracted text',
      input:
          'URL: https://docs.python.org/3/tutorial/\nContent-Type: text/html',
      output: _sample,
      counts: ['1 document', '153 chars'],
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'chunk',
        title: 'Chunking',
        subtitle: 'Split into searchable units',
        icon: Icons.view_module_outlined,
        detail: 'Large documents are split into overlapping/section chunks.',
      ),
      inputLabel: 'Full text',
      outputLabel: 'Chunks',
      input: _sample,
      output:
          '[chunk c001] Python is an easy to learn, powerful programming language.\n\n'
          '[chunk c002] It has efficient high-level data structures and a simple but effective approach to object-oriented programming!',
      counts: ['2 chunks', '~20 words/chunk'],
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'tokenize',
        title: 'Tokenization',
        subtitle: 'Break text into tokens',
        icon: Icons.text_fields_rounded,
        detail: 'Punctuation and boundaries are handled to produce tokens.',
      ),
      inputLabel: 'Chunk text',
      outputLabel: 'Tokens',
      input: 'Python is an easy to learn, powerful programming language.',
      output:
          '[python, is, an, easy, to, learn, powerful, programming, language]',
      counts: ['9 tokens', 'lowercase-ready'],
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'stopwords',
        title: 'Stop-word removal',
        subtitle: 'Drop low-information words',
        icon: Icons.filter_alt_outlined,
        detail: 'Common words like “is”, “an”, “to” are removed.',
      ),
      inputLabel: 'Tokens',
      outputLabel: 'Filtered tokens',
      input:
          '[python, is, an, easy, to, learn, powerful, programming, language]',
      output: '[python, easy, learn, powerful, programming, language]',
      counts: ['6 tokens', '-3 stop words'],
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'stem',
        title: 'Stemming / lemmatization',
        subtitle: 'Normalize word forms',
        icon: Icons.account_tree_outlined,
        detail: 'Related forms map to a common root/stem for matching.',
      ),
      inputLabel: 'Filtered tokens',
      outputLabel: 'Stemmed terms',
      input: '[python, easy, learn, powerful, programming, language]',
      output: '[python, easi, learn, power, program, languag]',
      counts: ['6 stems', 'same meaning group'],
    ),
    _StageInfo(
      step: PipelineStep(
        id: 'vector',
        title: 'Embeddings & vector store',
        subtitle: 'Create searchable representation',
        icon: Icons.storage_rounded,
        detail: 'Terms are weighted (TF-IDF) and stored in the index for retrieval.',
      ),
      inputLabel: 'Stemmed terms',
      outputLabel: 'Index/vector summary',
      input: '[python, easi, learn, power, program, languag]',
      output:
          'chunk_id: c001\n'
          'tfidf: {python:0.42, learn:0.31, program:0.38, ...}\n'
          'norm: 1.00\n'
          'stored in: data/index/index.json',
      counts: ['TF-IDF vector', 'searchable'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        final selected = _stages[_selected];
        final detail = _StageDetail(stage: selected);

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 24 : 16,
          ).copyWith(top: 16, bottom: BottomPadding.of(context, minimum: 96)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schema_rounded,
                        color: scheme.primary,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Document-to-vector dataflow',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                  ),
                            ),
                            Text(
                              'Inspect how raw documents become searchable knowledge before retrieval.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 320, child: _stageList(scheme)),
                        const SizedBox(width: 16),
                        Expanded(child: detail),
                      ],
                    )
                  else ...[
                    _stageList(scheme),
                    const SizedBox(height: 16),
                    detail,
                  ],
                ],
              ),
            ),
          ),
        );
      },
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
  });

  final PipelineStep step;
  final String inputLabel;
  final String outputLabel;
  final String input;
  final String output;
  final List<String> counts;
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
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    stage.step.icon,
                    size: 17,
                    color: selected
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 22,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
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
                        color: selected ? scheme.onSurface : color,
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(stage.step.icon, color: scheme.primary),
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
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final count in stage.counts)
                  Chip(
                    label: Text(count, style: const TextStyle(fontSize: 11.5)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 700;
                final before = _TextPanel(
                  label: stage.inputLabel,
                  text: stage.input,
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                );
                final after = _TextPanel(
                  label: stage.outputLabel,
                  text: stage.output,
                  color: scheme.primary.withValues(alpha: 0.06),
                );
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: before),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 40,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: scheme.primary,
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
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Icon(
                        Icons.arrow_downward_rounded,
                        color: scheme.primary,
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

class _TextPanel extends StatelessWidget {
  const _TextPanel({
    required this.label,
    required this.text,
    required this.color,
  });

  final String label;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          SelectableText(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              height: 1.5,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
