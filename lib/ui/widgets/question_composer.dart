import 'package:material_ui/material_ui.dart';

class QuestionComposer extends StatefulWidget {
  const QuestionComposer({
    super.key,
    required this.onSubmit,
    required this.isLoading,
    required this.recentQuestions,
    this.suggestions = const <String>[],
    this.pendingQuestion,
  });

  final Future<void> Function(String question) onSubmit;
  final bool isLoading;
  final List<String> recentQuestions;
  final List<String> suggestions;
  final String? pendingQuestion;

  @override
  State<QuestionComposer> createState() => _QuestionComposerState();
}

class _QuestionComposerState extends State<QuestionComposer> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    if (widget.pendingQuestion != null) {
      _controller.text = widget.pendingQuestion!;
    }
  }

  @override
  void didUpdateWidget(covariant QuestionComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pendingQuestion != null &&
        widget.pendingQuestion != oldWidget.pendingQuestion) {
      _controller.text = widget.pendingQuestion!;
      _hasError = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _hasError = true);
      _focusNode.requestFocus();
      return;
    }
    setState(() => _hasError = false);
    await widget.onSubmit(text);
  }

  void _fill(String question) {
    _controller.text = question;
    _controller.selection = TextSelection.collapsed(offset: question.length);
    _focusNode.requestFocus();
  }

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
                Icon(Icons.edit_note_rounded, color: scheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Ask a question',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              minLines: 2,
              maxLines: 5,
              textInputAction: TextInputAction.send,
              onSubmitted: widget.isLoading ? null : (_) => _submit(),
              onChanged: (_) {
                if (_hasError) setState(() => _hasError = false);
              },
              decoration: InputDecoration(
                hintText: 'What do you want to know from the indexed corpus?',
                errorText: _hasError ? 'Please enter a question.' : null,
              ),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: widget.isLoading ? null : _submit,
                icon: widget.isLoading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: scheme.onPrimary,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(
                  widget.isLoading ? 'Tracing pipeline…' : 'Ask question',
                ),
              ),
            ),
            if (widget.suggestions.isNotEmpty) ...[
              const SizedBox(height: 16),
              _chipGroup(context, 'Try an example', widget.suggestions, _fill),
            ],
            if (widget.recentQuestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              _chipGroup(
                context,
                'Recent',
                widget.recentQuestions,
                _fill,
                icon: Icons.history_rounded,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chipGroup(
    BuildContext context,
    String label,
    List<String> items,
    ValueChanged<String> onTap, {
    IconData icon = Icons.auto_awesome_outlined,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final q in items)
              ActionChip(
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(q, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                onPressed: widget.isLoading ? null : () => widget.onSubmit(q),
              ),
          ],
        ),
      ],
    );
  }
}
