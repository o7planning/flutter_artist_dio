part of '../../../flutter_artist_dio.dart';

class _RequestQueryParamsSection extends StatelessWidget {
  final ApiLogData apiLogData;

  const _RequestQueryParamsSection({
    required this.apiLogData,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> queryParameters =
        apiLogData.requestLogData.queryParameters;

    return _CustomAppContainer.transparent(
      width: double.infinity,
      padding: const EdgeInsets.all(6),
      child: _KeyValueParamsView(
        params: queryParameters,
        emptyMessage: 'No Query Parameters',
        emptyIcon: Icons.manage_search_outlined,
      ),
    );
  }
}
