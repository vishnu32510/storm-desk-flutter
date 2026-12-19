import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storm_desk_flutter/core/config/app_constants.dart';
import 'package:storm_desk_flutter/core/theme/storm_desk_theme.dart';
import 'package:storm_desk_flutter/features/storm/models/storm_models.dart';
import 'package:storm_desk_flutter/features/storm/widgets/chat_tab.dart';
import 'package:storm_desk_flutter/features/storm/widgets/report_detail_sheet.dart';

void main() {
  group('Gemini model allowlist', () {
    test('keeps 3.1, 3.5, and helium models and excludes high-demand preview models', () {
      expect(
        AppConstants.isAllowedGeminiModel('gemini-3.1-flash-lite'),
        isTrue,
      );
      expect(
        AppConstants.isAllowedGeminiModel('gemini-3.5-flash-lite'),
        isTrue,
      );
      expect(AppConstants.isAllowedGeminiModel('gemini-helium'), isTrue);

      expect(
        AppConstants.isAllowedGeminiModel('gemini-3-flash-preview'),
        isFalse,
      );
      expect(AppConstants.isAllowedGeminiModel('gemini-3.6-flash'), isFalse);
      expect(AppConstants.isAllowedGeminiModel('gemini-3.8-flash'), isFalse);
      expect(AppConstants.isAllowedGeminiModel('gemini-4-hydrogen'), isFalse);
    });
  });

  group('StormReport parsing & coordinates', () {
    test('strictly marks missing lat/lon as unmapped', () {
      final unmapped = StormReport.fromJson(const {
        'id': 'SD-0091',
        'state': 'California',
        'county': 'Sonoma',
        'date': '2025-02-05',
        'time': '07:00',
        'lat': null,
        'lon': null,
        'has_extracted': true,
        'raw_text': 'A man was found dead.',
      });
      expect(unmapped.hasCoordinates, isFalse);

      final mapped = StormReport.fromJson(const {
        'id': 'SD-0023',
        'state': 'Mississippi',
        'county': 'Covington',
        'date': '2025-03-15',
        'time': '14:00',
        'lat': 31.63,
        'lon': -89.55,
        'has_extracted': true,
        'event_type': 'Tornado',
        'tornado_rating': 'EF4',
        'deaths': 3,
        'raw_text': 'Three fatalities were noted with this tornado.',
      });
      expect(mapped.hasCoordinates, isTrue);
      expect(
        StormDeskColors.eventColor(mapped.eventType),
        const Color(0xFFDC2626),
      );
    });
  });

  group('Verbatim quote highlighting', () {
    test('merges overlapping verbatim quotes accurately', () {
      final segs = buildHighlightedSegments(
        r'An EF4 tornado caused $105 million in damage.',
        ['EF4 tornado', 'tornado caused', r'$105 million'],
      );
      expect(segs.where((s) => s.highlighted).map((s) => s.text).toList(), [
        'EF4 tornado caused',
        r'$105 million',
      ]);
    });
  });

  group('Markdown answer rendering', () {
    test('strips ** and * bullets and formats bold + SD IDs cleanly', () {
      final span = buildMarkdownAnswerSpan(
        'Specifically, I can:\n* **Locate events:** Check SD-0023 and `hail_size_in`.',
        baseStyle: const TextStyle(fontSize: 14),
        accentColor: Colors.blue,
        codeBgColor: Colors.grey,
      );
      final plain = span.toPlainText();
      expect(plain, isNot(contains('**')));
      expect(plain, contains('•  Locate events:'));
      expect(plain, contains('SD-0023'));
      expect(plain, contains('hail_size_in'));
    });
  });
}
