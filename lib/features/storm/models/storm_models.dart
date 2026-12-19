import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class StormHealth extends Equatable {
  final String status;
  final String dataSource;
  final String llmProvider;
  final String qaModel;
  final bool adkAvailable;
  final int totalReports;
  final int extractedReports;
  final int mappedReports;
  final int unmappedReports;
  final int statesCount;

  const StormHealth({
    required this.status,
    required this.dataSource,
    required this.llmProvider,
    required this.qaModel,
    required this.adkAvailable,
    required this.totalReports,
    required this.extractedReports,
    required this.mappedReports,
    required this.unmappedReports,
    required this.statesCount,
  });

  factory StormHealth.fromJson(Map<String, dynamic> json) {
    return StormHealth(
      status: (json['status'] ?? 'ok').toString(),
      dataSource: (json['data_source'] ?? 'local').toString(),
      llmProvider: (json['llm_provider'] ?? 'gemini').toString(),
      qaModel: (json['qa_model'] ?? 'gemini-3.1-flash-lite').toString(),
      adkAvailable: json['adk_available'] == true,
      totalReports: (json['total_reports'] as num?)?.toInt() ?? 0,
      extractedReports: (json['extracted_reports'] as num?)?.toInt() ?? 0,
      mappedReports: (json['mapped_reports'] as num?)?.toInt() ?? 0,
      unmappedReports: (json['unmapped_reports'] as num?)?.toInt() ?? 0,
      statesCount: (json['states_count'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    status,
    dataSource,
    llmProvider,
    qaModel,
    adkAvailable,
    totalReports,
    extractedReports,
    mappedReports,
    unmappedReports,
    statesCount,
  ];
}

class ModelOption extends Equatable {
  final String id;
  final String label;

  const ModelOption({required this.id, required this.label});

  factory ModelOption.fromJson(Map<String, dynamic> json) {
    return ModelOption(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? json['id'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [id, label];
}

class ProviderCatalogItem extends Equatable {
  final String id;
  final String label;
  final String defaultModel;
  final List<ModelOption> models;

  const ProviderCatalogItem({
    required this.id,
    required this.label,
    required this.defaultModel,
    required this.models,
  });

  factory ProviderCatalogItem.fromJson(Map<String, dynamic> json) {
    final rawModels = (json['models'] as List?) ?? const [];
    final models = rawModels
        .whereType<Map<String, dynamic>>()
        .map(ModelOption.fromJson)
        .toList();
    return ProviderCatalogItem(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? json['id'] ?? '').toString(),
      defaultModel:
          (json['default_model'] ?? (models.isNotEmpty ? models.first.id : ''))
              .toString(),
      models: models,
    );
  }

  @override
  List<Object?> get props => [id, label, defaultModel, models];
}

class ModelsCatalog extends Equatable {
  final String defaultProvider;
  final String defaultModel;
  final List<ProviderCatalogItem> providers;

  const ModelsCatalog({
    required this.defaultProvider,
    required this.defaultModel,
    required this.providers,
  });

  @override
  List<Object?> get props => [defaultProvider, defaultModel, providers];
}

class DamagedItem extends Equatable {
  final String value;
  final String quote;

  const DamagedItem({required this.value, required this.quote});

  factory DamagedItem.fromJson(Map<String, dynamic> json) {
    return DamagedItem(
      value: (json['value'] ?? '').toString(),
      quote: (json['quote'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [value, quote];
}

class StormReport extends Equatable {
  final String id;
  final String state;
  final String county;
  final String date;
  final String time;
  final double? lat;
  final double? lon;
  final bool hasExtracted;
  final String? eventType;
  final String? eventTypeQuote;
  final int? deaths;
  final String? deathsQuote;
  final int? injuries;
  final String? injuriesQuote;
  final double? propertyDamageUsd;
  final String? propertyDamageUsdQuote;
  final double? hailSizeIn;
  final String? hailSizeInQuote;
  final double? windSpeedMph;
  final String? windSpeedMphQuote;
  final String? tornadoRating;
  final String? tornadoRatingQuote;
  final List<DamagedItem> damaged;
  final String? summary;
  final String rawText;
  final List<String> matchedQuotes;

  const StormReport({
    required this.id,
    required this.state,
    required this.county,
    required this.date,
    required this.time,
    required this.lat,
    required this.lon,
    required this.hasExtracted,
    required this.eventType,
    required this.eventTypeQuote,
    required this.deaths,
    required this.deathsQuote,
    required this.injuries,
    required this.injuriesQuote,
    required this.propertyDamageUsd,
    required this.propertyDamageUsdQuote,
    required this.hailSizeIn,
    required this.hailSizeInQuote,
    required this.windSpeedMph,
    required this.windSpeedMphQuote,
    required this.tornadoRating,
    required this.tornadoRatingQuote,
    required this.damaged,
    required this.summary,
    required this.rawText,
    required this.matchedQuotes,
  });

  bool get hasCoordinates =>
      lat != null && lon != null && lat!.isFinite && lon!.isFinite;

  String get locationLabel => '$county, $state';

  List<String> get allQuotes {
    final quotes = <String>[
      ...matchedQuotes,
      ?eventTypeQuote,
      ?deathsQuote,
      ?injuriesQuote,
      ?propertyDamageUsdQuote,
      ?hailSizeInQuote,
      ?windSpeedMphQuote,
      ?tornadoRatingQuote,
      ...damaged.map((d) => d.quote),
    ];
    return quotes.where((q) => q.trim().isNotEmpty).toSet().toList();
  }

  factory StormReport.fromJson(Map<String, dynamic> json) {
    final rawDamaged = (json['damaged'] as List?) ?? const [];
    final rawMatched = (json['matched_quotes'] as List?) ?? const [];
    return StormReport(
      id: (json['id'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      county: (json['county'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      time: (json['time'] ?? '').toString(),
      lat: (json['lat'] as num?)?.toDouble(),
      lon: (json['lon'] as num?)?.toDouble(),
      hasExtracted: json['has_extracted'] == true || json['has_extracted'] == 1,
      eventType: json['event_type']?.toString(),
      eventTypeQuote: json['event_type_quote']?.toString(),
      deaths: (json['deaths'] as num?)?.toInt(),
      deathsQuote: json['deaths_quote']?.toString(),
      injuries: (json['injuries'] as num?)?.toInt(),
      injuriesQuote: json['injuries_quote']?.toString(),
      propertyDamageUsd: (json['property_damage_usd'] as num?)?.toDouble(),
      propertyDamageUsdQuote: json['property_damage_usd_quote']?.toString(),
      hailSizeIn: (json['hail_size_in'] as num?)?.toDouble(),
      hailSizeInQuote: json['hail_size_in_quote']?.toString(),
      windSpeedMph: (json['wind_speed_mph'] as num?)?.toDouble(),
      windSpeedMphQuote: json['wind_speed_mph_quote']?.toString(),
      tornadoRating: json['tornado_rating']?.toString(),
      tornadoRatingQuote: json['tornado_rating_quote']?.toString(),
      damaged: rawDamaged
          .whereType<Map<String, dynamic>>()
          .map(DamagedItem.fromJson)
          .toList(),
      summary: json['summary']?.toString(),
      rawText: (json['raw_text'] ?? '').toString(),
      matchedQuotes: rawMatched.map((e) => e.toString()).toList(),
    );
  }

  @override
  List<Object?> get props => [id, date, eventType, propertyDamageUsd, deaths];
}

class MapStats extends Equatable {
  final int totalMatching;
  final int mappedCount;
  final int unmappedCount;

  const MapStats({
    required this.totalMatching,
    required this.mappedCount,
    required this.unmappedCount,
  });

  static const empty = MapStats(
    totalMatching: 0,
    mappedCount: 0,
    unmappedCount: 0,
  );

  factory MapStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return empty;
    return MapStats(
      totalMatching: (json['total_matching'] as num?)?.toInt() ?? 0,
      mappedCount: (json['mapped_count'] as num?)?.toInt() ?? 0,
      unmappedCount: (json['unmapped_count'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [totalMatching, mappedCount, unmappedCount];
}

class Citation extends Equatable {
  final String reportId;
  final String field;
  final String quote;
  final String state;
  final String county;
  final String date;

  const Citation({
    required this.reportId,
    required this.field,
    required this.quote,
    required this.state,
    required this.county,
    required this.date,
  });

  factory Citation.fromJson(Map<String, dynamic> json) {
    return Citation(
      reportId: (json['report_id'] ?? json['id'] ?? '').toString(),
      field: (json['field'] ?? '').toString(),
      quote: (json['quote'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      county: (json['county'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [reportId, field, quote];
}

class AskResponse extends Equatable {
  final String question;
  final String mode;
  final String plannerUsed;
  final String? sessionId;
  final String answer;
  final bool notInData;
  final List<Citation> sources;
  final List<StormReport> reports;
  final MapStats mapStats;
  final List<String> sqlQueries;
  final double? latencySeconds;

  const AskResponse({
    required this.question,
    required this.mode,
    required this.plannerUsed,
    required this.sessionId,
    required this.answer,
    required this.notInData,
    required this.sources,
    required this.reports,
    required this.mapStats,
    required this.sqlQueries,
    required this.latencySeconds,
  });

  factory AskResponse.fromJson(Map<String, dynamic> json) {
    final rawSources = (json['sources'] as List?) ?? const [];
    final rawReports = (json['reports'] as List?) ?? const [];
    final stats = (json['stats'] as Map<String, dynamic>?) ?? const {};
    final rawSql = (stats['sql_queries'] as List?) ?? const [];

    return AskResponse(
      question: (json['question'] ?? '').toString(),
      mode: (json['mode'] ?? 'retrieval').toString(),
      plannerUsed: (json['planner_used'] ?? '').toString(),
      sessionId: json['session_id']?.toString(),
      answer: (json['answer'] ?? '').toString(),
      notInData: json['not_in_data'] == true,
      sources: rawSources
          .whereType<Map<String, dynamic>>()
          .map(Citation.fromJson)
          .toList(),
      reports: rawReports
          .whereType<Map<String, dynamic>>()
          .map(StormReport.fromJson)
          .toList(),
      mapStats: MapStats.fromJson(json['map_stats'] as Map<String, dynamic>?),
      sqlQueries: rawSql.map((e) => e.toString()).toList(),
      latencySeconds: (stats['latency_s'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props => [question, answer, plannerUsed, reports.length];
}

class ChatTurn extends Equatable {
  final String id;
  final String question;
  final AskResponse? response;
  final String? error;
  final bool isPending;

  const ChatTurn({
    required this.id,
    required this.question,
    this.response,
    this.error,
    this.isPending = false,
  });

  @override
  List<Object?> get props => [id, question, response, error, isPending];
}

String formatUsd(double? val) {
  if (val == null) return '—';
  if (val >= 1000000) {
    final m = val / 1000000;
    return '\$${m == m.roundToDouble() ? m.toStringAsFixed(0) : m.toStringAsFixed(2)}M';
  }
  final fmt = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: val == val.roundToDouble() ? 0 : 2,
  );
  return fmt.format(val);
}

String formatExactUsd(double? val) {
  if (val == null) return 'Not stated (null)';
  final fmt = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: val == val.roundToDouble() ? 0 : 2,
  );
  return fmt.format(val);
}

String formatCompactNumber(double? val, String suffix) {
  if (val == null) return '—';
  final numStr = val == val.roundToDouble()
      ? val.toInt().toString()
      : val
            .toStringAsFixed(2)
            .replaceFirst(RegExp(r'0+$'), '')
            .replaceFirst(RegExp(r'\.$'), '');
  return '$numStr$suffix';
}
