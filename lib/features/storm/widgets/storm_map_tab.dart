import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/storm_desk_theme.dart';
import '../cubit/storm_desk_cubit.dart';
import '../cubit/storm_desk_state.dart';
import '../models/storm_models.dart';

class StormMapTab extends StatefulWidget {
  final ValueChanged<StormReport> onOpenReport;

  const StormMapTab({super.key, required this.onOpenReport});

  @override
  State<StormMapTab> createState() => _StormMapTabState();
}

class _StormMapTabState extends State<StormMapTab> {
  final MapController _mapController = MapController();
  StormReport? _selectedPin;
  String _lastReportsSignature = '';

  static const LatLng _usCenter = LatLng(39.5, -98.35);

  void _fitBounds(List<StormReport> mapped) {
    if (mapped.isEmpty) {
      _mapController.move(_usCenter, 3.6);
      return;
    }
    if (mapped.length == 1) {
      _mapController.move(LatLng(mapped.first.lat!, mapped.first.lon!), 7.0);
      return;
    }
    final points = mapped.map((r) => LatLng(r.lat!, r.lon!)).toList();
    final bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(42),
        maxZoom: 8.5,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<StormDeskCubit, StormDeskState>(
      builder: (context, state) {
        final cubit = context.read<StormDeskCubit>();
        // Strictly exclude null/missing lat/lon so zero pins are ever plotted at (0,0)
        final mappedReports = state.activeReports
            .where((r) => r.hasCoordinates)
            .toList();
        final mapStats = state.activeMapStats;
        final sig = mappedReports.map((r) => r.id).join(',');

        if (sig != _lastReportsSignature) {
          _lastReportsSignature = sig;
          if (_selectedPin != null &&
              !mappedReports.any((r) => r.id == _selectedPin!.id)) {
            _selectedPin = null;
          }
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              try {
                _fitBounds(mappedReports);
              } catch (_) {
                // Map controller not attached yet
              }
            }
          });
        }

        return Column(
          children: [
            // Map header bar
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
                  Icon(Icons.place_outlined, size: 18, color: colors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      mapStats.unmappedCount > 0
                          ? 'Showing ${mappedReports.length} of ${mapStats.totalMatching} '
                                '(${mapStats.unmappedCount} no coords)'
                          : 'Showing ${mappedReports.length} of ${mapStats.totalMatching} reports',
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

            // Interactive OpenStreetMap
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _usCenter,
                      initialZoom: 3.6,
                      onTap: (_, _) {
                        if (_selectedPin != null) {
                          setState(() => _selectedPin = null);
                        }
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'dev.vishnupriyan.stormdesk',
                      ),
                      MarkerLayer(
                        markers: mappedReports.map((report) {
                          final color = StormDeskColors.eventColor(
                            report.eventType,
                          );
                          final isSelected = _selectedPin?.id == report.id;
                          return Marker(
                            point: LatLng(report.lat!, report.lon!),
                            width: isSelected ? 26 : 18,
                            height: isSelected ? 26 : 18,
                            child: GestureDetector(
                              onTap: () {
                                setState(() => _selectedPin = report);
                                _mapController.move(
                                  LatLng(report.lat!, report.lon!),
                                  7.0,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color.withValues(alpha: 0.88),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: isSelected ? 2.8 : 1.8,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.25,
                                      ),
                                      blurRadius: isSelected ? 6 : 3,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),

                  // Selected pin floating card
                  if (_selectedPin != null)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: _PinPreviewCard(
                        report: _selectedPin!,
                        onClose: () => setState(() => _selectedPin = null),
                        onOpenDetail: () => widget.onOpenReport(_selectedPin!),
                      ),
                    ),
                ],
              ),
            ),

            // Compact hazard color legend
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.outlineVariant)),
              ),
              child: const SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _LegendDot(label: 'Tornado', color: Color(0xFFDC2626)),
                    _LegendDot(label: 'Hail', color: Color(0xFF7C3AED)),
                    _LegendDot(label: 'Flood/Rain', color: Color(0xFF2563EB)),
                    _LegendDot(label: 'Wind', color: Color(0xFFD97706)),
                    _LegendDot(label: 'Heat/Fire', color: Color(0xFFEA580C)),
                    _LegendDot(label: 'Winter/Ice', color: Color(0xFF0891B2)),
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

class _PinPreviewCard extends StatelessWidget {
  final StormReport report;
  final VoidCallback onClose;
  final VoidCallback onOpenDetail;

  const _PinPreviewCard({
    required this.report,
    required this.onClose,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final badgeColor = StormDeskColors.eventColor(report.eventType);

    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(14),
      color: colors.surface,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  report.id,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    report.eventType ?? 'Unspecified',
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            Text(
              '${report.locationLabel} · ${report.date}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (report.summary != null && report.summary!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                report.summary!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Dmg: ${formatUsd(report.propertyDamageUsd)} · '
                  'D/I: ${report.deaths ?? '—'}/${report.injuries ?? '—'}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                FilledButton.tonal(
                  onPressed: onOpenDetail,
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Inspect Quotes',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
