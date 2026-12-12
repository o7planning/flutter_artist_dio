part of '../../../flutter_artist_dio.dart';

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
    final int lineCount = '\n'
        .allMatches(text)
        .length + 1;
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
    final ColorScheme colorScheme = Theme
        .of(context)
        .colorScheme;
    final bool isJson = widget.entry.kind == _ParamValueKind.json;
    final String text = _activeText;
    final int lineCount = '\n'
        .allMatches(text)
        .length + 1;
    final int byteLength = utf8
        .encode(text)
        .length;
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
    final ColorScheme colorScheme = Theme
        .of(context)
        .colorScheme;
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
              ? context.faColors.action.fill.primary
              : context.faColors.action.fill.primaryTonal,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: _isPretty
                ? context.faColors.action.fill.primary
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
                ? context.faColors.action.ink.onPrimaryFill
                : context.faColors.action.ink.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildExpandCollapseButton(BuildContext context, {
    required int lineCount,
  }) {
    final ColorScheme colorScheme = Theme
        .of(context)
        .colorScheme;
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
