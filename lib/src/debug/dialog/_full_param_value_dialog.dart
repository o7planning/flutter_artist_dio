part of '../../../flutter_artist_dio.dart';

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
                _buildDialogActionButton(
                  context,
                  label: _isPretty ? 'Pretty JSON' : 'Raw String',
                  icon: _isPretty
                      ? Icons.data_object_rounded
                      : Icons.short_text_rounded,
                  isPrimaryFilled: _isPretty,
                  onTap: () => setState(() => _isPretty = !_isPretty),
                ),
                const SizedBox(width: 8),
              ],
              _buildDialogActionButton(
                context,
                label: 'Copy',
                icon: Icons.copy_rounded,
                isPrimaryFilled: false,
                onTap: () {
                  Clipboard.setData(ClipboardData(text: _activeText));
                  _closeAllSnackBars(context);
                  _showSnackBar(context, 'Copied');
                },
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

  Widget _buildDialogActionButton(BuildContext context, {
    required String label,
    required IconData icon,
    required bool isPrimaryFilled,
    required VoidCallback onTap,
  }) {
    final Color backgroundColor = isPrimaryFilled
        ? context.faColors.action.fill.primary
        : context.faColors.action.fill.primaryTonal;
    final Color foregroundColor = isPrimaryFilled
        ? context.faColors.action.ink.onPrimaryFill
        : context.faColors.action.ink.primary;
    final Color borderColor = isPrimaryFilled
        ? context.faColors.action.fill.primary
        : context.faColors.action.stroke.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: borderColor, width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: foregroundColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: foregroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
