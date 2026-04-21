import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/dio_client.dart';

class AnalyticsState {
  final Map<String, dynamic>? overview;
  final List<dynamic>? engagementSeries;
  final bool isLoading;
  final String? error;

  AnalyticsState({this.overview, this.engagementSeries, this.isLoading = false, this.error});

  AnalyticsState copyWith({Map<String, dynamic>? overview, List<dynamic>? engagementSeries, bool? isLoading, String? error}) {
    return AnalyticsState(
      overview: overview ?? this.overview,
      engagementSeries: engagementSeries ?? this.engagementSeries,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AnalyticsNotifier extends Notifier<AnalyticsState> {
  @override
  AnalyticsState build() {
    fetchOverview();
    fetchEngagement();
    return AnalyticsState();
  }

  Future<void> fetchOverview() async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await dioClient.dio.get('/analytics/overview');
      state = state.copyWith(overview: response.data, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to fetch overview');
    }
  }

  Future<void> fetchEngagement({int days = 30}) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await dioClient.dio.get('/analytics/engagement', queryParameters: {'days': days});
      state = state.copyWith(engagementSeries: response.data['series'], isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to fetch engagement map');
    }
  }
}

final analyticsProvider = NotifierProvider<AnalyticsNotifier, AnalyticsState>(() {
  return AnalyticsNotifier();
});
