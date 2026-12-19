import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_constants.dart';
import '../../../core/theme/storm_desk_theme.dart';
import '../cubit/storm_desk_cubit.dart';
import '../cubit/storm_desk_state.dart';
import '../models/storm_models.dart';

class ChatTab extends StatefulWidget {
  final ValueChanged<int> onViewTurnOnMap;
  final ValueChanged<int> onViewTurnOnTable;
  final ValueChanged<String> onOpenReportId;

  const ChatTab({
    super.key,
    required this.onViewTurnOnMap,
    required this.onViewTurnOnTable,
    required this.onOpenReportId,
  });

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _submit(StormDeskCubit cubit, [String? preset]) {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    if (preset == null) {
      _controller.clear();
    }
    cubit.askQuestion(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 240,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<StormDeskCubit, StormDeskState>(
      builder: (context, state) {
        final cubit = context.read<StormDeskCubit>();

        return Column(
          children: [
            Expanded(
              child: state.turns.isEmpty
                  ? _EmptyChatWelcome(
                      health: state.health,
                      onSelectStarter: (q) => _submit(cubit, q),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                      itemCount: state.turns.length,
                      itemBuilder: (context, index) {
                        final turn = state.turns[index];
                        final isSelected = state.activeTurnIndex == index;
                        return _TurnCard(
                          index: index,
                          turn: turn,
                          isSelected: isSelected,
                          onSelectTurn: () => cubit.selectTurn(index),
                          onViewMap: () => widget.onViewTurnOnMap(index),
                          onViewTable: () => widget.onViewTurnOnTable(index),
                          onOpenReportId: widget.onOpenReportId,
                        );
                      },
                    ),
            ),

            // Composer
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.outlineVariant)),
              ),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    if (state.turns.isNotEmpty) ...[
                      Tooltip(
                        message: 'New Chat',
                        child: IconButton(
                          onPressed: state.isAsking ? null : cubit.resetChat,
                          icon: const Icon(
                            Icons.add_comment_outlined,
                            size: 20,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: colors.surfaceContainerHighest,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        enabled: !state.isAsking,
                        textInputAction: TextInputAction.send,
                        minLines: 1,
                        maxLines: 3,
                        onSubmitted: (_) => _submit(cubit),
                        decoration: InputDecoration(
                          hintText: state.engine == 'adk'
                              ? 'Ask a storm question or follow-up...'
                              : 'Ask a single query (posts to Slack)...',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: state.isAsking ? null : () => _submit(cubit),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: state.isAsking
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.onPrimary,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyChatWelcome extends StatelessWidget {
  final StormHealth? health;
  final ValueChanged<String> onSelectStarter;

  const _EmptyChatWelcome({
    required this.health,
    required this.onSelectStarter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final countText = health != null
        ? '${health!.extractedReports} NOAA storm reports'
        : 'NOAA storm reports';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.bolt_rounded, color: colors.primary, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Source-Grounded Storm Q&A',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ask plain-English underwriting questions over $countText. '
                        'All math runs in SQLite; every claim links to verbatim NOAA quotes.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Try asking',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.starterQuestions
                .map(
                  (item) => ActionChip(
                    avatar: Icon(
                      Icons.auto_awesome_rounded,
                      size: 15,
                      color: colors.primary,
                    ),
                    label: Text(item.label),
                    onPressed: () => onSelectStarter(item.prompt),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _TurnCard extends StatefulWidget {
  final int index;
  final ChatTurn turn;
  final bool isSelected;
  final VoidCallback onSelectTurn;
  final VoidCallback onViewMap;
  final VoidCallback onViewTable;
  final ValueChanged<String> onOpenReportId;

  const _TurnCard({
    required this.index,
    required this.turn,
    required this.isSelected,
    required this.onSelectTurn,
    required this.onViewMap,
    required this.onViewTable,
    required this.onOpenReportId,
  });

  @override
  State<_TurnCard> createState() => _TurnCardState();
}

class _TurnCardState extends State<_TurnCard> {
  bool _showAllSources = false;
  bool _showSql = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final resp = widget.turn.response;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // User bubble (right-aligned Blue 600 like web)
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 320),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(4),
                ),
              ),
              child: Text(
                widget.turn.question,
                style: TextStyle(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Assistant bubble
          GestureDetector(
            onTap: widget.onSelectTurn,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.isSelected
                      ? colors.primary
                      : colors.outlineVariant,
                  width: widget.isSelected ? 1.5 : 1,
                ),
              ),
              child: widget.turn.isPending
                  ? Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Querying SQLite + verifying NOAA quotes...',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    )
                  : widget.turn.error != null
                  ? Text(
                      widget.turn.error!,
                      style: const TextStyle(color: StormDeskColors.statusRed),
                    )
                  : _buildResponseBody(context, resp!),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponseBody(BuildContext context, AskResponse resp) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final visibleSources = _showAllSources
        ? resp.sources
        : resp.sources.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Answer text (Markdown bold, bullets, inline code, and clickable SD-XXXX IDs)
        SelectableText.rich(
          buildMarkdownAnswerSpan(
            resp.answer,
            baseStyle:
                theme.textTheme.bodyMedium?.copyWith(height: 1.48) ??
                const TextStyle(height: 1.48),
            accentColor: colors.primary,
            codeBgColor: colors.surfaceContainerHighest,
            onTapReportId: widget.onOpenReportId,
          ),
        ),

        // Verbatim source chips
        if (resp.sources.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'Verbatim Sources (${resp.sources.length})',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: visibleSources.map((src) {
              return InkWell(
                onTap: () => widget.onOpenReportId(src.reportId),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Text(
                    src.quote.isNotEmpty
                        ? '${src.reportId} · “${_trimQuote(src.quote)}”'
                        : src.reportId,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (resp.sources.length > 4)
            TextButton(
              onPressed: () =>
                  setState(() => _showAllSources = !_showAllSources),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                _showAllSources
                    ? 'Show fewer citations'
                    : '+${resp.sources.length - 4} more verbatim citations',
                style: theme.textTheme.labelSmall,
              ),
            ),
        ],

        const SizedBox(height: 10),

        // Action pills: Map, Table, SQL trace
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (resp.reports.isNotEmpty) ...[
              OutlinedButton.icon(
                onPressed: widget.onViewMap,
                icon: const Icon(Icons.map_outlined, size: 15),
                label: Text('Map (${resp.mapStats.mappedCount})'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: widget.onViewTable,
                icon: const Icon(Icons.table_rows_outlined, size: 15),
                label: Text('Table (${resp.reports.length})'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            if (resp.sqlQueries.isNotEmpty)
              TextButton.icon(
                onPressed: () => setState(() => _showSql = !_showSql),
                icon: Icon(
                  _showSql ? Icons.code_off_rounded : Icons.data_object_rounded,
                  size: 14,
                ),
                label: Text('SQL (${resp.sqlQueries.length})'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
          ],
        ),

        if (_showSql && resp.sqlQueries.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              resp.sqlQueries.join('\n\n'),
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                fontSize: 11,
              ),
            ),
          ),
        ],

        // Footer metadata
        const SizedBox(height: 6),
        Text(
          [
            if (resp.plannerUsed.isNotEmpty) resp.plannerUsed,
            if (resp.latencySeconds != null)
              '${resp.latencySeconds!.toStringAsFixed(2)}s',
          ].join(' · '),
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  static String _trimQuote(String quote) {
    final q = quote.replaceAll('\n', ' ').trim();
    return q.length <= 48 ? q : '${q.substring(0, 47)}…';
  }
}

final RegExp _markdownTokenRe = RegExp(
  r'\*\*(.+?)\*\*|`([^`]+)`|\*(?!\s)(.+?)(?<!\s)\*|\b(SD-\d{3,})\b',
);

/// Renders lightweight Markdown (`**bold**`, `*italic*`, `` `code` ``, bullet lists,
/// headings) and clickable `SD-XXXX` report IDs as a styled [TextSpan].
TextSpan buildMarkdownAnswerSpan(
  String raw, {
  required TextStyle baseStyle,
  required Color accentColor,
  required Color codeBgColor,
  ValueChanged<String>? onTapReportId,
}) {
  final lines = raw.replaceAll('\r\n', '\n').split('\n');
  final children = <InlineSpan>[];

  for (var i = 0; i < lines.length; i++) {
    var line = lines[i];
    final bulletMatch = RegExp(r'^\s*[-*]\s+').firstMatch(line);
    final headingMatch = RegExp(r'^\s*#{1,4}\s+').firstMatch(line);
    var lineStyle = baseStyle;

    if (bulletMatch != null) {
      children.add(
        TextSpan(
          text: '•  ',
          style: baseStyle.copyWith(
            fontWeight: FontWeight.w700,
            color: accentColor,
          ),
        ),
      );
      line = line.substring(bulletMatch.end);
    } else if (headingMatch != null) {
      line = line.substring(headingMatch.end);
      lineStyle = baseStyle.copyWith(fontWeight: FontWeight.w700);
    }

    var cursor = 0;
    for (final match in _markdownTokenRe.allMatches(line)) {
      if (match.start > cursor) {
        children.add(
          TextSpan(text: line.substring(cursor, match.start), style: lineStyle),
        );
      }

      if (match.group(1) != null) {
        children.add(
          TextSpan(
            text: match.group(1),
            style: lineStyle.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      } else if (match.group(2) != null) {
        children.add(
          TextSpan(
            text: ' ${match.group(2)} ',
            style: lineStyle.copyWith(
              fontFamily: 'monospace',
              fontSize: (lineStyle.fontSize ?? 14) - 1,
              backgroundColor: codeBgColor,
            ),
          ),
        );
      } else if (match.group(3) != null) {
        children.add(
          TextSpan(
            text: match.group(3),
            style: lineStyle.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      } else if (match.group(4) != null) {
        final reportId = match.group(4)!;
        children.add(
          TextSpan(
            text: reportId,
            style: lineStyle.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
            recognizer: onTapReportId == null
                ? null
                : (TapGestureRecognizer()
                    ..onTap = () => onTapReportId(reportId)),
          ),
        );
      }
      cursor = match.end;
    }

    if (cursor < line.length) {
      children.add(TextSpan(text: line.substring(cursor), style: lineStyle));
    }
    if (i < lines.length - 1) {
      children.add(const TextSpan(text: '\n'));
    }
  }

  return TextSpan(style: baseStyle, children: children);
}
