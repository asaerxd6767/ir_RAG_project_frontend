import 'package:material_ui/material_ui.dart';

class RefusalCard extends StatelessWidget {
  const RefusalCard({super.key, required this.onSuggestionTap});
  final ValueChanged<String> onSuggestionTap;

  static const _suggestions = <String>[
    'What topics are in the indexed documents?',
    'Summarize the main concepts in the corpus',
    'What sources are currently available?',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.tertiaryContainer.withValues(alpha: 0.25),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.tertiary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.policy_outlined, color: scheme.tertiary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Not enough grounded evidence',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              "I couldn't find enough relevant context in the indexed documents to answer that confidently. Try rephrasing, or ask about a topic covered by the corpus.",
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.6),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in _suggestions)
                  ActionChip(
                    label: Text(s),
                    onPressed: () => onSuggestionTap(s),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
