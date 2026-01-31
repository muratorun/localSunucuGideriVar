import 'api_service.dart';

class AnalyticsService {
  AnalyticsService({
    required ApiService apiService,
  }) : _apiService = apiService;

  final ApiService _apiService;

  Future<
    void
  >
  track(
    String eventName, {
    Map<
      String,
      dynamic
    >?
    payload,
  }) async {
    await _apiService.sendAnalyticsEvent(
      eventName: eventName,
      payload: payload,
    );
  }
}
