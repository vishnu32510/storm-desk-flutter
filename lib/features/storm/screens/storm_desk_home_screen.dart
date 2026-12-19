import 'package:code_store_theme/code_store_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/storm_desk_theme.dart';
import '../cubit/storm_desk_cubit.dart';
import '../cubit/storm_desk_state.dart';
import '../models/storm_models.dart';
import '../widgets/biometric_settings_sheet.dart';
import '../widgets/chat_tab.dart';
import '../widgets/model_selector_bar.dart';
import '../widgets/report_detail_sheet.dart';
import '../widgets/reports_table_tab.dart';
import '../widgets/storm_map_tab.dart';

class StormDeskHomeScreen extends StatefulWidget {
  const StormDeskHomeScreen({super.key});

  @override
  State<StormDeskHomeScreen> createState() => _StormDeskHomeScreenState();
}

class _StormDeskHomeScreenState extends State<StormDeskHomeScreen> {
  int _mobileTab = 0; // 0 = Chat, 1 = Map, 2 = Table
  int _wideEvidenceTab = 0; // 0 = Map, 1 = Table

  Future<void> _openReportById(String reportId) async {
    final cubit = context.read<StormDeskCubit>();
    final report = await cubit.loadReportDetail(reportId);
    if (!mounted || report == null) return;
    await showReportDetailSheet(context, report);
  }

  void _openReport(StormReport report) {
    showReportDetailSheet(context, report);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return BlocBuilder<StormDeskCubit, StormDeskState>(
      builder: (context, state) {
        final cubit = context.read<StormDeskCubit>();

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 14,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Storm Desk',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (state.health != null)
                      Text(
                        '${state.health!.extractedReports}/${state.health!.totalReports} · '
                        '${state.health!.dataSource.toUpperCase()}',
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            actions: [
              // Theme switcher from code_store_theme
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: ThemeHeaderButton(),
              ),
              const SizedBox(width: 4),
              // Biometric App Lock & Theme Settings sheet
              IconButton(
                tooltip: 'Biometric Lock & Settings',
                onPressed: () =>
                    showSecurityAndThemeSheet(context, health: state.health),
                icon: Icon(Icons.fingerprint_rounded, color: colors.primary),
              ),
              const SizedBox(width: 6),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: colors.outlineVariant),
            ),
          ),
          body: state.isInitializing
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Connecting to Storm Desk Cloud Run API...'),
                    ],
                  ),
                )
              : state.initError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 42,
                          color: StormDeskColors.statusRed,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Could not reach Storm Desk API',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.initError!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: cubit.initialize,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    const ModelSelectorBar(),
                    Expanded(
                      child: isWide
                          ? _buildWideLayout(context, state, cubit)
                          : IndexedStack(
                              index: _mobileTab,
                              children: [
                                ChatTab(
                                  onViewTurnOnMap: (idx) {
                                    cubit.selectTurn(idx);
                                    setState(() => _mobileTab = 1);
                                  },
                                  onViewTurnOnTable: (idx) {
                                    cubit.selectTurn(idx);
                                    setState(() => _mobileTab = 2);
                                  },
                                  onOpenReportId: _openReportById,
                                ),
                                StormMapTab(onOpenReport: _openReport),
                                ReportsTableTab(onOpenReport: _openReport),
                              ],
                            ),
                    ),
                  ],
                ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _mobileTab,
                  onDestinationSelected: (idx) =>
                      setState(() => _mobileTab = idx),
                  destinations: [
                    const NavigationDestination(
                      icon: Icon(Icons.chat_bubble_outline_rounded),
                      selectedIcon: Icon(Icons.chat_bubble_rounded),
                      label: 'Chat',
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.map_outlined),
                      selectedIcon: const Icon(Icons.map_rounded),
                      label: 'Map (${state.activeMapStats.mappedCount})',
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.table_rows_outlined),
                      selectedIcon: const Icon(Icons.table_rows_rounded),
                      label: 'Table (${state.activeReports.length})',
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildWideLayout(
    BuildContext context,
    StormDeskState state,
    StormDeskCubit cubit,
  ) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: ChatTab(
            onViewTurnOnMap: (idx) {
              cubit.selectTurn(idx);
              setState(() => _wideEvidenceTab = 0);
            },
            onViewTurnOnTable: (idx) {
              cubit.selectTurn(idx);
              setState(() => _wideEvidenceTab = 1);
            },
            onOpenReportId: _openReportById,
          ),
        ),
        VerticalDivider(width: 1, color: colors.outlineVariant),
        Expanded(
          flex: 6,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment(
                      value: 0,
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: Text('Map (${state.activeMapStats.mappedCount})'),
                    ),
                    ButtonSegment(
                      value: 1,
                      icon: const Icon(Icons.table_rows_outlined, size: 16),
                      label: Text('Table (${state.activeReports.length})'),
                    ),
                  ],
                  selected: {_wideEvidenceTab},
                  onSelectionChanged: (sel) =>
                      setState(() => _wideEvidenceTab = sel.first),
                ),
              ),
              Expanded(
                child: _wideEvidenceTab == 0
                    ? StormMapTab(onOpenReport: _openReport)
                    : ReportsTableTab(onOpenReport: _openReport),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
