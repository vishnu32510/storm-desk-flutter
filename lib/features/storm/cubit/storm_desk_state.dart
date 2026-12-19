import 'package:equatable/equatable.dart';

import '../models/storm_models.dart';

class StormDeskState extends Equatable {
  final bool isInitializing;
  final bool isAsking;
  final String? initError;
  final StormHealth? health;
  final ModelsCatalog? catalog;
  final String engine; // 'adk' or 'planner'
  final String selectedProvider;
  final String selectedModel;
  final String? sessionId;
  final List<ChatTurn> turns;
  final int? activeTurnIndex;
  final List<StormReport> allReports;
  final MapStats allMapStats;
  final String? selectedReportId;

  const StormDeskState({
    this.isInitializing = true,
    this.isAsking = false,
    this.initError,
    this.health,
    this.catalog,
    this.engine = 'adk',
    this.selectedProvider = 'gemini',
    this.selectedModel = 'gemini-3.1-flash-lite',
    this.sessionId,
    this.turns = const [],
    this.activeTurnIndex,
    this.allReports = const [],
    this.allMapStats = MapStats.empty,
    this.selectedReportId,
  });

  ChatTurn? get activeTurn {
    if (activeTurnIndex == null) return null;
    if (activeTurnIndex! < 0 || activeTurnIndex! >= turns.length) return null;
    return turns[activeTurnIndex!];
  }

  List<StormReport> get activeReports =>
      activeTurn?.response?.reports ?? allReports;

  MapStats get activeMapStats => activeTurn?.response?.mapStats ?? allMapStats;

  bool get isShowingFilteredTurn => activeTurn?.response != null;

  ProviderCatalogItem? get currentProviderItem {
    final providers = catalog?.providers ?? const [];
    for (final p in providers) {
      if (p.id == selectedProvider) return p;
    }
    return providers.isNotEmpty ? providers.first : null;
  }

  StormDeskState copyWith({
    bool? isInitializing,
    bool? isAsking,
    String? initError,
    bool clearInitError = false,
    StormHealth? health,
    ModelsCatalog? catalog,
    String? engine,
    String? selectedProvider,
    String? selectedModel,
    String? sessionId,
    bool clearSessionId = false,
    List<ChatTurn>? turns,
    int? activeTurnIndex,
    bool clearActiveTurnIndex = false,
    List<StormReport>? allReports,
    MapStats? allMapStats,
    String? selectedReportId,
    bool clearSelectedReportId = false,
  }) {
    return StormDeskState(
      isInitializing: isInitializing ?? this.isInitializing,
      isAsking: isAsking ?? this.isAsking,
      initError: clearInitError ? null : (initError ?? this.initError),
      health: health ?? this.health,
      catalog: catalog ?? this.catalog,
      engine: engine ?? this.engine,
      selectedProvider: selectedProvider ?? this.selectedProvider,
      selectedModel: selectedModel ?? this.selectedModel,
      sessionId: clearSessionId ? null : (sessionId ?? this.sessionId),
      turns: turns ?? this.turns,
      activeTurnIndex: clearActiveTurnIndex
          ? null
          : (activeTurnIndex ?? this.activeTurnIndex),
      allReports: allReports ?? this.allReports,
      allMapStats: allMapStats ?? this.allMapStats,
      selectedReportId: clearSelectedReportId
          ? null
          : (selectedReportId ?? this.selectedReportId),
    );
  }

  @override
  List<Object?> get props => [
    isInitializing,
    isAsking,
    initError,
    health,
    catalog,
    engine,
    selectedProvider,
    selectedModel,
    sessionId,
    turns,
    activeTurnIndex,
    allReports.length,
    allMapStats,
    selectedReportId,
  ];
}
