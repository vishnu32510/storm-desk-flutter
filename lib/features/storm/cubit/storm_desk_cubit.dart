import 'package:bloc/bloc.dart';

import '../data/storm_desk_api_service.dart';
import '../models/storm_models.dart';
import 'storm_desk_state.dart';

class StormDeskCubit extends Cubit<StormDeskState> {
  final StormDeskApiService _api;

  StormDeskCubit(this._api) : super(const StormDeskState());

  Future<void> initialize() async {
    emit(state.copyWith(isInitializing: true, clearInitError: true));
    try {
      final results = await Future.wait([
        _api.getHealth(),
        _api.getModels(),
        _api.getReports(limit: 500),
      ]);

      final health = results[0] as StormHealth;
      final catalog = results[1] as ModelsCatalog;
      final reportBundle =
          results[2] as ({List<StormReport> reports, MapStats mapStats});

      emit(
        state.copyWith(
          isInitializing: false,
          health: health,
          catalog: catalog,
          selectedProvider: catalog.defaultProvider,
          selectedModel: catalog.defaultModel,
          allReports: reportBundle.reports,
          allMapStats: reportBundle.mapStats,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isInitializing: false,
          initError: e.toString(),
        ),
      );
    }
  }

  void setEngine(String engine) {
    if (engine != 'adk' && engine != 'planner') return;
    emit(state.copyWith(engine: engine));
  }

  void setProvider(String providerId) {
    final providers = state.catalog?.providers ?? const [];
    final match = providers.where((p) => p.id == providerId).firstOrNull;
    if (match == null) return;
    emit(
      state.copyWith(
        selectedProvider: match.id,
        selectedModel: match.defaultModel,
      ),
    );
  }

  void setModel(String modelId) {
    emit(state.copyWith(selectedModel: modelId));
  }

  void selectTurn(int index) {
    if (index < 0 || index >= state.turns.length) return;
    emit(state.copyWith(activeTurnIndex: index, clearSelectedReportId: true));
  }

  void showAllReports() {
    emit(state.copyWith(clearActiveTurnIndex: true, clearSelectedReportId: true));
  }

  void selectReport(String? reportId) {
    if (reportId == null) {
      emit(state.copyWith(clearSelectedReportId: true));
    } else {
      emit(state.copyWith(selectedReportId: reportId));
    }
  }

  Future<void> resetChat() async {
    final oldSession = state.sessionId;
    emit(
      state.copyWith(
        turns: const [],
        clearActiveTurnIndex: true,
        clearSessionId: true,
        clearSelectedReportId: true,
      ),
    );
    if (oldSession != null && oldSession.isNotEmpty) {
      try {
        await _api.clearSession(oldSession);
      } catch (_) {
        // Non-fatal cleanup
      }
    }
  }

  Future<void> askQuestion(String rawQuestion) async {
    final question = rawQuestion.trim();
    if (question.isEmpty || state.isAsking) return;

    final turnId = DateTime.now().microsecondsSinceEpoch.toString();
    final pendingTurn = ChatTurn(
      id: turnId,
      question: question,
      isPending: true,
    );
    final updatedTurns = [...state.turns, pendingTurn];
    final turnIdx = updatedTurns.length - 1;

    emit(
      state.copyWith(
        isAsking: true,
        turns: updatedTurns,
        activeTurnIndex: turnIdx,
      ),
    );

    try {
      final resp = await _api.ask(
        question: question,
        engine: state.engine,
        sessionId: state.engine == 'adk' ? state.sessionId : null,
        provider: state.selectedProvider,
        model: state.selectedModel,
      );

      final completedTurns = [...state.turns];
      completedTurns[turnIdx] = ChatTurn(
        id: turnId,
        question: question,
        response: resp,
        isPending: false,
      );

      emit(
        state.copyWith(
          isAsking: false,
          turns: completedTurns,
          activeTurnIndex: turnIdx,
          sessionId: state.engine == 'adk'
              ? (resp.sessionId ?? state.sessionId)
              : state.sessionId,
        ),
      );
    } catch (e) {
      final failedTurns = [...state.turns];
      failedTurns[turnIdx] = ChatTurn(
        id: turnId,
        question: question,
        error: e.toString(),
        isPending: false,
      );
      emit(state.copyWith(isAsking: false, turns: failedTurns));
    }
  }

  Future<StormReport?> loadReportDetail(String reportId) async {
    for (final r in state.activeReports) {
      if (r.id == reportId) return r;
    }
    for (final r in state.allReports) {
      if (r.id == reportId) return r;
    }
    try {
      return await _api.getReportById(reportId);
    } catch (_) {
      return null;
    }
  }
}
