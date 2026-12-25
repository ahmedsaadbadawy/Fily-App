import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/word_models.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import 'word_editor_cubit.dart';

/// Review comments panel with resolve toggle, deletion and a composer.
class WordComments extends StatefulWidget {
  const WordComments({super.key});

  @override
  State<WordComments> createState() => _WordCommentsState();
}

class _WordCommentsState extends State<WordComments> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<WordEditorCubit>().addComment(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<WordEditorCubit, WordEditorState>(
      builder: (context, state) {
        final cubit = context.read<WordEditorCubit>();
        final comments = state.wordData?.comments ?? const <WordComment>[];
        final openCount = comments.where((c) => !c.resolved).length;
        return Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(left: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.forum_outlined,
                      size: 16,
                      color: FilyColors.docWord,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Comments (${comments.length})',
                        style: FilyTypography.label(
                          context,
                          size: 12.5,
                          weight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: openCount > 0
                            ? FilyColors.warning.withValues(alpha: 0.14)
                            : FilyColors.success.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        openCount > 0 ? '$openCount open' : 'All resolved',
                        style: FilyTypography.label(
                          context,
                          size: 10,
                          weight: FontWeight.w700,
                          color: openCount > 0
                              ? FilyColors.warning
                              : FilyColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              Expanded(
                child: comments.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'No comments yet. Leave feedback for collaborators below.',
                            textAlign: TextAlign.center,
                            style: FilyTypography.body(
                              context,
                              size: 12,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(10),
                        itemCount: comments.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final c = comments[i];
                          return _CommentCard(
                            comment: c,
                            onToggleResolved: () => cubit.toggleComment(c.id),
                            onDelete: () => cubit.deleteComment(c.id),
                          );
                        },
                      ),
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 3,
                        onSubmitted: (_) => _submit(),
                        style: FilyTypography.body(context, size: 12),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Add a comment…',
                          hintStyle: FilyTypography.body(
                            context,
                            size: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                          filled: true,
                          fillColor: scheme.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                BorderSide(color: scheme.outlineVariant),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                BorderSide(color: scheme.outlineVariant),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filled(
                      tooltip: 'Post comment',
                      style: IconButton.styleFrom(
                        backgroundColor: FilyColors.docWord,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.send_rounded, size: 17),
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({
    required this.comment,
    required this.onToggleResolved,
    required this.onDelete,
  });

  final WordComment comment;
  final VoidCallback onToggleResolved;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final resolved = comment.resolved;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: resolved
              ? FilyColors.success.withValues(alpha: 0.35)
              : scheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 10,
                backgroundColor: FilyColors.docWordContainer,
                child: Text(
                  comment.author.isEmpty
                      ? '?'
                      : comment.author.characters.first.toUpperCase(),
                  style: FilyTypography.label(
                    context,
                    size: 9.5,
                    color: FilyColors.docWord,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  comment.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.label(
                    context,
                    size: 11.5,
                    weight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Tooltip(
                message: resolved ? 'Reopen comment' : 'Mark resolved',
                child: Checkbox(
                  value: resolved,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (_) => onToggleResolved(),
                ),
              ),
              IconButton(
                tooltip: 'Delete comment',
                visualDensity: VisualDensity.compact,
                iconSize: 15,
                icon: Icon(Icons.delete_outline_rounded, color: FilyColors.error),
                onPressed: onDelete,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 26, top: 2),
            child: Text(
              comment.text,
              style: FilyTypography.body(
                context,
                size: 12,
                color: resolved ? scheme.onSurfaceVariant : scheme.onSurface,
                weight: resolved ? FontWeight.w400 : FontWeight.w500,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 26, top: 4),
            child: Text(
              resolved ? 'Resolved · ${comment.timestamp}' : comment.timestamp,
              style: FilyTypography.body(
                context,
                size: 10,
                color: resolved ? FilyColors.success : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
