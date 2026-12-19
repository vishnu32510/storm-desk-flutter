import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/storm_desk_theme.dart';
import '../cubit/storm_desk_cubit.dart';
import '../cubit/storm_desk_state.dart';
import '../models/storm_models.dart';

class ReportsTableTab extends StatelessWidget {
  final ValueChanged<StormReport> onOpenReport;

  const ReportsTableTab({super.key, required this.onOpenReport});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<StormDeskCubit, StormDeskState>(
      builder: (context, state) {
        final cubit = context.read<StormDeskCubit>();
        final reports = state.activeReports;

        return Column(
          children: [
            // Table header bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  bottom: BorderSide(color: colors.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.table_rows_outlined,
                    size: 18,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      state.isShowingFilteredTurn
                          ? 'Matching Reports (${reports.length}) · tap any row'
                          : 'All Storm Reports (${reports.length}) · tap any row',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (state.isShowingFilteredTurn)
                    TextButton(
                      onPressed: cubit.showAllReports,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Show All'),
                    ),
                ],
              ),
            ),

            if (reports.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    'No matching reports for this turn.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      showCheckboxColumn: false,
                      columnSpacing: 16,
                      horizontalMargin: 12,
                      headingRowHeight: 40,
                      dataRowMinHeight: 46,
                      dataRowMaxHeight: 54,
                      headingRowColor: WidgetStatePropertyAll(
                        colors.surfaceContainerHighest.withValues(alpha: 0.6),
                      ),
                      columns: const [
                        DataColumn(label: Text('ID')),
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Location')),
                        DataColumn(label: Text('Event')),
                        DataColumn(label: Text('Damage'), numeric: true),
                        DataColumn(label: Text('Wind'), numeric: true),
                        DataColumn(label: Text('Hail'), numeric: true),
                        DataColumn(label: Text('D / I')),
                      ],
                      rows: reports.map((r) {
                        final badgeColor = StormDeskColors.eventColor(
                          r.eventType,
                        );
                        final eventLabel = r.tornadoRating != null
                            ? '${r.eventType ?? 'Tornado'} (${r.tornadoRating})'
                            : (r.eventType ?? 'Unspecified');

                        return DataRow(
                          onSelectChanged: (_) => onOpenReport(r),
                          cells: [
                            DataCell(
                              Text(
                                r.id,
                                style: TextStyle(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            DataCell(Text(r.date)),
                            DataCell(Text(r.locationLabel)),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  eventLabel,
                                  style: TextStyle(
                                    color: badgeColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(Text(formatUsd(r.propertyDamageUsd))),
                            DataCell(
                              Text(formatCompactNumber(r.windSpeedMph, ' mph')),
                            ),
                            DataCell(
                              Text(formatCompactNumber(r.hailSizeIn, '"')),
                            ),
                            DataCell(
                              Text('${r.deaths ?? '—'} / ${r.injuries ?? '—'}'),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
