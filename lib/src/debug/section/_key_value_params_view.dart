part of '../../../flutter_artist_dio.dart';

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
