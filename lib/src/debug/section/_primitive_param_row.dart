part of '../../../flutter_artist_dio.dart';

class _PrimitiveParamRow extends StatefulWidget {
  final _AnalyzedParamEntry entry;

  const _PrimitiveParamRow({required this.entry});

  @override
  State<_PrimitiveParamRow> createState() => _PrimitiveParamRowState();
}

class _PrimitiveParamRowState extends State<_PrimitiveParamRow> {
  bool _hovering = false;

  Color _resolveValueColor(BuildContext context) {
    final ColorScheme colorScheme = Theme
        .of(context)
        .colorScheme;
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
              ? Theme
              .of(context)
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
