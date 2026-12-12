part of '../../../flutter_artist_dio.dart';

class _AnalyzedParamEntry {
  final String key;
  final dynamic rawValue;
  final _ParamValueKind kind;
  final String singleLineText;
  final String prettyText;
  final String rawText;

  const _AnalyzedParamEntry({
    required this.key,
    required this.rawValue,
    required this.kind,
    required this.singleLineText,
    required this.prettyText,
    required this.rawText,
  });

  bool get isCompound =>
      kind == _ParamValueKind.json ||
      kind == _ParamValueKind.multilineOrLongText;

  static const int _shortTextLengthThreshold = 120;

  factory _AnalyzedParamEntry.fromEntry(MapEntry<String, dynamic> entry) {
    final String key = entry.key;
    final dynamic value = entry.value;

    if (value == null) {
      return _AnalyzedParamEntry(
        key: key,
        rawValue: null,
        kind: _ParamValueKind.nullValue,
        singleLineText: 'null',
        prettyText: 'null',
        rawText: 'null',
      );
    }

    if (value is bool) {
      final String text = value.toString();
      return _AnalyzedParamEntry(
        key: key,
        rawValue: value,
        kind: _ParamValueKind.boolValue,
        singleLineText: text,
        prettyText: text,
        rawText: text,
      );
    }

    if (value is num) {
      final String text = value.toString();
      return _AnalyzedParamEntry(
        key: key,
        rawValue: value,
        kind: _ParamValueKind.numValue,
        singleLineText: text,
        prettyText: text,
        rawText: text,
      );
    }

    if (value is Map || value is List) {
      const JsonEncoder prettyEncoder = JsonEncoder.withIndent('  ');
      final String pretty = prettyEncoder.convert(value);
      final String raw = jsonEncode(value);
      return _AnalyzedParamEntry(
        key: key,
        rawValue: value,
        kind: _ParamValueKind.json,
        singleLineText: raw,
        prettyText: pretty,
        rawText: raw,
      );
    }

    final String str = value.toString();
    final String trimmed = str.trim();

    // Keep synthetic telemetry placeholders (e.g., <MultipartFile>) inline.
    if (trimmed.startsWith('<') &&
        trimmed.endsWith('>') &&
        !trimmed.contains('\n')) {
      return _AnalyzedParamEntry(
        key: key,
        rawValue: value,
        kind: _ParamValueKind.plainShort,
        singleLineText: str,
        prettyText: str,
        rawText: str,
      );
    }

    // Detect valid JSON object or array encoded as a String.
    if ((trimmed.startsWith('{') && trimmed.endsWith('}')) ||
        (trimmed.startsWith('[') && trimmed.endsWith(']'))) {
      try {
        final dynamic decoded = jsonDecode(trimmed);
        if (decoded is Map || decoded is List) {
          const JsonEncoder prettyEncoder = JsonEncoder.withIndent('  ');
          final String pretty = prettyEncoder.convert(decoded);
          return _AnalyzedParamEntry(
            key: key,
            rawValue: value,
            kind: _ParamValueKind.json,
            singleLineText: trimmed,
            prettyText: pretty,
            rawText: str,
          );
        }
      } catch (_) {
        // Fallback to plain/multiline text handling if JSON decoding fails.
      }
    }

    final bool hasNewline = str.contains('\n') || str.contains('\r');
    final bool isLong = str.length > _shortTextLengthThreshold;

    if (hasNewline || isLong) {
      return _AnalyzedParamEntry(
        key: key,
        rawValue: value,
        kind: _ParamValueKind.multilineOrLongText,
        singleLineText: str,
        prettyText: str,
        rawText: str,
      );
    }

    return _AnalyzedParamEntry(
      key: key,
      rawValue: value,
      kind: _ParamValueKind.plainShort,
      singleLineText: str,
      prettyText: str,
      rawText: str,
    );
  }
}
