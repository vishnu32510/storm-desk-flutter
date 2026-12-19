import 'package:flutter/material.dart';

import '../../../core/theme/storm_desk_theme.dart';
import '../models/storm_models.dart';

/// Port of web `buildHighlightedSegments` — highlights exact verbatim quotes in raw text.
List<({String text, bool highlighted})> buildHighlightedSegments(
  String rawText,
  List<String> quotes,
) {
  final validQuotes = quotes
      .map((q) => q.trim())
      .where((q) => q.isNotEmpty)
      .toSet()
      .toList();
  if (validQuotes.isEmpty || rawText.isEmpty) {
    return [(text: rawText, highlighted: false)];
  }

  final intervals = <(int, int)>[];
  for (final q in validQuotes) {
    var startIdx = 0;
    while (startIdx < rawText.length) {
      final idx = rawText.indexOf(q, startIdx);
      if (idx == -1) break;
      intervals.add((idx, idx + q.length));
      startIdx = idx + q.length;
    }
  }
  if (intervals.isEmpty) {
    return [(text: rawText, highlighted: false)];
  }

  intervals.sort((a, b) {
    final cmp = a.$1.compareTo(b.$1);
    return cmp != 0 ? cmp : b.$2.compareTo(a.$2);
  });

  final merged = <(int, int)>[intervals.first];
  for (var i = 1; i < intervals.length; i++) {
    final cur = intervals[i];
    final last = merged.last;
    if (cur.$1 <= last.$2) {
      merged[merged.length - 1] = (
        last.$1,
        cur.$2 > last.$2 ? cur.$2 : last.$2,
      );
    } else {
      merged.add(cur);
    }
  }

  final segments = <({String text, bool highlighted})>[];
  var cursor = 0;
  for (final (start, end) in merged) {
    if (start > cursor) {
      segments.add((
        text: rawText.substring(cursor, start),
        highlighted: false,
      ));
    }
    segments.add((text: rawText.substring(start, end), highlighted: true));
    cursor = end;
  }
  if (cursor < rawText.length) {
    segments.add((text: rawText.substring(cursor), highlighted: false));
  }
  return segments;
}

Future<void> showReportDetailSheet(BuildContext context, StormReport report) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ReportDetailSheet(report: report),
  );
}

class _ReportDetailSheet extends StatelessWidget {
  final StormReport report;

  const _ReportDetailSheet({required this.report});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final eventColor = StormDeskColors.eventColor(report.eventType);
    final segments = buildHighlightedSegments(report.rawText, report.allQuotes);

    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 10),
                child: Row(
                  children: [
                    Text(
                      report.id,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: eventColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        report.eventType ?? 'Unspecified',
                        style: TextStyle(
                          color: eventColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Metadata row
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        _MetaTag(
                          icon: Icons.location_on_outlined,
                          text: report.locationLabel,
                        ),
                        _MetaTag(
                          icon: Icons.calendar_today_outlined,
                          text: '${report.date} · ${report.time}',
                        ),
                        _MetaTag(
                          icon: Icons.my_location_outlined,
                          text: report.hasCoordinates
                              ? '${report.lat!.toStringAsFixed(4)}, ${report.lon!.toStringAsFixed(4)}'
                              : 'No coordinates',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // One-line summary
                    if (report.summary != null &&
                        report.summary!.trim().isNotEmpty) ...[
                      Text(
                        'One-Line Summary',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          report.summary!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Original NOAA text with highlighted verbatim quotes
                    Text(
                      'Original NOAA Report Text (verbatim quotes highlighted)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: 0.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: SelectableText.rich(
                        TextSpan(
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                          children: segments
                              .map(
                                (s) => TextSpan(
                                  text: s.text,
                                  style: s.highlighted
                                      ? const TextStyle(
                                          backgroundColor:
                                              StormDeskColors.quoteHighlightBg,
                                          color: StormDeskColors
                                              .quoteHighlightText,
                                          fontWeight: FontWeight.w600,
                                        )
                                      : null,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Fixed-order 8 structured fields (exact parity with web ReportDrawer)
                    Text(
                      'Extracted Structured Fields & Verbatim Quotes',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _FieldRow(
                      label: 'Event Type',
                      value: report.eventType ?? 'Not stated (null)',
                      quote: report.eventTypeQuote,
                      isMissing: report.eventType == null,
                    ),
                    _FieldRow(
                      label: 'Deaths',
                      value: report.deaths?.toString() ?? 'Not stated (null)',
                      quote: report.deathsQuote,
                      isMissing: report.deaths == null,
                    ),
                    _FieldRow(
                      label: 'Injuries',
                      value: report.injuries?.toString() ?? 'Not stated (null)',
                      quote: report.injuriesQuote,
                      isMissing: report.injuries == null,
                    ),
                    _FieldRow(
                      label: 'Property Damage',
                      value: formatExactUsd(report.propertyDamageUsd),
                      quote: report.propertyDamageUsdQuote,
                      isMissing: report.propertyDamageUsd == null,
                    ),
                    _FieldRow(
                      label: 'Peak Wind Speed',
                      value: report.windSpeedMph != null
                          ? formatCompactNumber(report.windSpeedMph, ' mph')
                          : 'Not stated (null)',
                      quote: report.windSpeedMphQuote,
                      isMissing: report.windSpeedMph == null,
                    ),
                    _FieldRow(
                      label: 'Max Hail Size',
                      value: report.hailSizeIn != null
                          ? formatCompactNumber(report.hailSizeIn, '"')
                          : 'Not stated (null)',
                      quote: report.hailSizeInQuote,
                      isMissing: report.hailSizeIn == null,
                    ),
                    _FieldRow(
                      label: 'Tornado Rating',
                      value: report.tornadoRating ?? 'Not stated (null)',
                      quote: report.tornadoRatingQuote,
                      isMissing: report.tornadoRating == null,
                    ),
                    _DamagedFieldRow(damaged: report.damaged),
                    const SizedBox(height: 16),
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

class _MetaTag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colors.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final String value;
  final String? quote;
  final bool isMissing;

  const _FieldRow({
    required this.label,
    required this.value,
    required this.quote,
    required this.isMissing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isMissing ? FontWeight.w400 : FontWeight.w700,
                  color: isMissing ? colors.onSurfaceVariant : colors.onSurface,
                ),
              ),
            ],
          ),
          if (quote != null && quote!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '“$quote”',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.primary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DamagedFieldRow extends StatelessWidget {
  final List<DamagedItem> damaged;

  const _DamagedFieldRow({required this.damaged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Damaged Categories',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (damaged.isEmpty)
                Text(
                  'None stated ([])',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          if (damaged.isNotEmpty) ...[
            const SizedBox(height: 6),
            ...damaged.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.value,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '“${item.quote}”',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.primary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
