import '../../ch16/api_exception.dart';
import '../domain/inspection.dart';
import 'sample_data.dart';
import 'sitecheck_api.dart';

// #docregion fake
/// A [SiteCheckApi] in memory, for the demo and the tests. Set [online]
/// to false to see how the app behaves without a network.
class FakeSiteCheckApi implements SiteCheckApi {
  FakeSiteCheckApi({this.delay = Duration.zero, List<Inspection>? inspections})
    : _inspections = {
        for (final i in inspections ?? sampleInspections()) i.id: i,
      };

  final Duration delay;
  final Map<String, Inspection> _inspections;
  bool online = true;

  /// Set to false to answer 401, as when a token has expired.
  bool sessionValid = true;

  /// The reports the "server" received, in order.
  final received = <Inspection>[];

  static const password = 'inspect';

  @override
  Future<String> signIn(String email, String password) async {
    await _wait();
    if (password != FakeSiteCheckApi.password) {
      throw const HttpStatusException(401);
    }
    return 'token-for-$email';
  }

  @override
  Future<List<Inspection>> fetchInspections() async {
    await _wait();
    if (!sessionValid) throw const HttpStatusException(401);
    return [..._inspections.values];
  }

  @override
  Future<void> submit(Inspection inspection) async {
    await _wait();
    final report = inspection.copyWith(status: InspectionStatus.submitted);
    _inspections[inspection.id] = report;
    received.add(report);
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (!online) throw const NetworkException('offline (fake)');
  }
}
// #enddocregion fake
