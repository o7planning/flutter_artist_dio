part of '../../../flutter_artist_dio.dart';

class _RequestBodySection extends StatelessWidget {
  final ApiLogData apiLogData;

  const _RequestBodySection({
    required this.apiLogData,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> mapData = apiLogData.requestLogData.mapData;
    final dynamic rawData = apiLogData.requestLogData.data;

    return _CustomAppContainer.transparent(
      width: double.infinity,
      padding: const EdgeInsets.all(6),
      child: _buildBodyContent(context, mapData, rawData),
    );
  }

  Widget _buildBodyContent(
    BuildContext context,
    Map<String, dynamic> mapData,
    dynamic rawData,
  ) {
    if (mapData.isNotEmpty) {
      return _KeyValueParamsView(
        params: mapData,
        emptyMessage: 'Request Body is Empty',
        emptyIcon: Icons.data_object_outlined,
      );
    }

    if (rawData != null) {
      final String displayBody =
          rawData is String ? rawData : rawData.toString();
      if (displayBody.trim().isNotEmpty) {
        return _KeyValueParamsView(
          params: {'rawBody': displayBody},
          emptyMessage: 'Request Body is Empty',
          emptyIcon: Icons.data_object_outlined,
        );
      }
    }

    return _buildEmptyState(
      context,
      'Request Body is Empty',
      Icons.data_object_outlined,
    );
  }

  Widget _buildEmptyState(BuildContext context, String message, IconData icon) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 40,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message.toUpperCase(),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
