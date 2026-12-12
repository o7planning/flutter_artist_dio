part of '../../../flutter_artist_dio.dart';

enum _ParamValueKind {
  nullValue,
  boolValue,
  numValue,
  plainShort,
  json,
  multilineOrLongText,
}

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

/// Renders request query parameters or structured map bodies using a clean
/// theme-aware key-value layout with automatic JSON detection, multiline
/// formatting, size-based collapsing, and full-screen inspection dialogs.
class _KeyValueParamsView extends StatelessWidget {
  final Map<String, dynamic> params;
  final String emptyMessage;
  final IconData emptyIcon;
  final bool autoExpandSingleCompound;

  const _KeyValueParamsView({
    required this.params,
    this.emptyMessage = 'No Parameters',
    this.emptyIcon = Icons.manage_search_outlined,
    this.autoExpandSingleCompound = true,
  });

  @override
  Widget build(BuildContext context) {
    if (params.isEmpty) {
      return _buildEmptyState(context);
    }

    final List<_AnalyzedParamEntry> entries =
        params.entries.map(_AnalyzedParamEntry.fromEntry).toList();
    final bool expandSingle = autoExpandSingleCompound && entries.length == 1;

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      itemCount: entries.length,
      separatorBuilder: (context, _) => Divider(
        height: 12,
        thickness: 0.5,
        color: context.faColors.divider.subtle,
      ),
      itemBuilder: (context, index) {
        final _AnalyzedParamEntry entry = entries[index];
        if (!entry.isCompound) {
          return _PrimitiveParamRow(entry: entry);
        }
        return _CompoundParamBlock(
          key: ValueKey('compound_param_${entry.key}_$index'),
          entry: entry,
          forceInitialExpanded: expandSingle,
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            emptyIcon,
            size: 44,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.25),
          ),
          const SizedBox(height: 10),
          Text(
            emptyMessage,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimitiveParamRow extends StatefulWidget {
  final _AnalyzedParamEntry entry;

  const _PrimitiveParamRow({required this.entry});

  @override
  State<_PrimitiveParamRow> createState() => _PrimitiveParamRowState();
}

class _PrimitiveParamRowState extends State<_PrimitiveParamRow> {
  bool _hovering = false;

  Color _resolveValueColor(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return switch (widget.entry.kind) {
      _ParamValueKind.nullValue => colorScheme.error,
      _ParamValueKind.boolValue => colorScheme.tertiary,
      _ParamValueKind.numValue => context.faColors.ink.highlight,
      _ => context.faColors.ink.secondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final bool isNull = widget.entry.kind == _ParamValueKind.nullValue;
    final bool isBoldValue = widget.entry.kind == _ParamValueKind.boolValue ||
        widget.entry.kind == _ParamValueKind.numValue ||
        isNull;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: _hovering
              ? Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest
                  .withValues(alpha: 0.25)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(
              '${widget.entry.key}: ',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: context.faColors.ink.primary,
              ),
            ),
            Expanded(
              child: SelectableText(
                widget.entry.singleLineText,
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: 'Courier',
                  fontWeight: isBoldValue ? FontWeight.bold : FontWeight.normal,
                  fontStyle: isNull ? FontStyle.italic : FontStyle.normal,
                  color: _resolveValueColor(context),
                ),
              ),
            ),
            if (_hovering) ...[
              const SizedBox(width: 6),
              SimpleSmallIconButton(
                iconData: Icons.copy_rounded,
                iconSize: 14,
                iconColor: context.faColors.ink.tertiary,
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: widget.entry.singleLineText),
                  );
                  _closeAllSnackBars(context);
                  _showSnackBar(context, 'Copied');
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CompoundParamBlock extends StatefulWidget {
  final _AnalyzedParamEntry entry;
  final bool forceInitialExpanded;

  const _CompoundParamBlock({
    super.key,
    required this.entry,
    required this.forceInitialExpanded,
  });

  @override
  State<_CompoundParamBlock> createState() => _CompoundParamBlockState();
}

class _CompoundParamBlockState extends State<_CompoundParamBlock> {
  static const int _largeCharThreshold = 260;
  static const int _largeLineThreshold = 5;
  static const double _expandedMaxHeight = 240;

  late bool _isPretty;
  late bool _isExpanded;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _isPretty = widget.entry.kind == _ParamValueKind.json;
    _isExpanded = widget.forceInitialExpanded || !_isLargeContent(_activeText);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String get _activeText =>
      _isPretty ? widget.entry.prettyText : widget.entry.rawText;

  bool _isLargeContent(String text) {
    final int lineCount = '\n'.allMatches(text).length + 1;
    return text.length > _largeCharThreshold || lineCount > _largeLineThreshold;
  }

  String _formatByteSize(int byteLength) {
    if (byteLength < 1024) {
      return '$byteLength B';
    }
    final double kb = byteLength / 1024.0;
    return '${kb.toStringAsFixed(1)} KB';
  }

  String _buildPreviewText(String text) {
    final List<String> lines = text.split('\n');
    final List<String> previewLines = lines.take(3).toList();
    String joined = previewLines.join('\n');
    if (joined.length > 200) {
      joined = joined.substring(0, 200);
    }
    return '$joined...';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isJson = widget.entry.kind == _ParamValueKind.json;
    final String text = _activeText;
    final int lineCount = '\n'.allMatches(text).length + 1;
    final int byteLength = utf8.encode(text).length;
    final bool isLarge = _isLargeContent(text);

    final Color badgeColor =
        isJson ? colorScheme.primary : colorScheme.secondary;
    final String badgeText = isJson
        ? 'JSON · ${_formatByteSize(byteLength)}'
        : 'TEXT · $lineCount lines · ${_formatByteSize(byteLength)}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Key + Type/Size Badge + Action Controls
          Row(
            children: [
              SelectableText(
                widget.entry.key,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: context.faColors.ink.primary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: badgeColor.withValues(alpha: 0.35),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Courier',
                    color: badgeColor,
                  ),
                ),
              ),
              const Spacer(),
              if (isJson) ...[
                _buildPrettyRawToggle(context),
                const SizedBox(width: 6),
              ],
              if (isLarge) ...[
                _buildExpandCollapseButton(context, lineCount: lineCount),
                const SizedBox(width: 4),
              ],
              Tooltip(
                message: 'Copy full value',
                child: SimpleSmallIconButton(
                  iconData: Icons.copy_rounded,
                  iconSize: 15,
                  iconColor: context.faColors.ink.secondary,
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: text));
                    _closeAllSnackBars(context);
                    _showSnackBar(context, 'Copied');
                  },
                ),
              ),
              const SizedBox(width: 2),
              Tooltip(
                message: 'Open in full dialog',
                child: SimpleSmallIconButton(
                  iconData: Icons.open_in_full_rounded,
                  iconSize: 15,
                  iconColor: context.faColors.ink.secondary,
                  onPressed: () => _openFullValueDialog(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Indented Code / Text Container
          Container(
            width: double.maxFinite,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: context.faColors.surface.standard,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: context.faColors.divider.subtle,
                width: 0.8,
              ),
            ),
            child: _isExpanded
                ? ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: _expandedMaxHeight,
                    ),
                    child: Scrollbar(
                      controller: _scrollController,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
                        child: SizedBox(
                          width: double.infinity,
                          child: SelectableText(
                            text,
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'Courier',
                              color: context.faColors.ink.code,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : InkWell(
                    onTap: () => setState(() => _isExpanded = true),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _buildPreviewText(text),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'Courier',
                              color: context.faColors.ink.code,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.unfold_more_rounded,
                                size: 14,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Click to expand ($lineCount lines)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrettyRawToggle(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        setState(() {
          _isPretty = !_isPretty;
        });
      },
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: _isPretty
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: _isPretty
                ? colorScheme.primary.withValues(alpha: 0.5)
                : colorScheme.outlineVariant,
            width: 0.8,
          ),
        ),
        child: Text(
          _isPretty ? 'Pretty' : 'Raw',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: _isPretty
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildExpandCollapseButton(
    BuildContext context, {
    required int lineCount,
  }) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: colorScheme.outlineVariant,
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isExpanded ? 'Collapse' : 'Expand ($lineCount)',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              _isExpanded
                  ? Icons.expand_less_rounded
                  : Icons.expand_more_rounded,
              size: 13,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openFullValueDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return _FullParamValueDialog(entry: widget.entry);
      },
    );
  }
}

class _FullParamValueDialog extends StatefulWidget {
  final _AnalyzedParamEntry entry;

  const _FullParamValueDialog({required this.entry});

  @override
  State<_FullParamValueDialog> createState() => _FullParamValueDialogState();
}

class _FullParamValueDialogState extends State<_FullParamValueDialog> {
  late bool _isPretty;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _isPretty = widget.entry.kind == _ParamValueKind.json;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String get _activeText =>
      _isPretty ? widget.entry.prettyText : widget.entry.rawText;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isJson = widget.entry.kind == _ParamValueKind.json;

    return FaDialog(
      iconData: isJson ? Icons.data_object : Icons.notes_rounded,
      titleText: 'Parameter: ${widget.entry.key}',
      contentPadding: const EdgeInsets.all(8),
      allowFullScreen: true,
      preferredContentWidth: 820,
      preferredContentHeight: 540,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isJson ? 'Formatted JSON Payload' : 'Full Parameter Value',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: context.faColors.ink.label,
                ),
              ),
              const Spacer(),
              if (isJson) ...[
                InkWell(
                  onTap: () => setState(() => _isPretty = !_isPretty),
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _isPretty
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: _isPretty
                            ? colorScheme.primary
                            : colorScheme.outlineVariant,
                      ),
                    ),
                    child: Text(
                      _isPretty ? 'Pretty JSON' : 'Raw String',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _isPretty
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              ElevatedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _activeText));
                  _closeAllSnackBars(context);
                  _showSnackBar(context, 'Copied');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.faColors.action.fill.highlight,
                  foregroundColor: context.faColors.action.ink.highlight,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.copy_rounded, size: 14),
                label: const Text(
                  'Copy',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              width: double.maxFinite,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: context.faColors.surface.standard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: context.faColors.divider.subtle,
                  width: 0.8,
                ),
              ),
              child: Scrollbar(
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: SelectableText(
                      _activeText,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Courier',
                        color: context.faColors.ink.code,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
