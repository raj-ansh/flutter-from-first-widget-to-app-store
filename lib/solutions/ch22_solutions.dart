import '../ch22/app_config.dart';

// #docregion staging
/// Chapter 22's checks, plus one for staging. In your app, add the rule
/// to `AppConfig.problems()` itself; it is an extension here so that the
/// class stays as the chapter shows it.
extension StagingRules on AppConfig {
  List<String> allProblems() => [
    ...problems(),
    if (environment == AppEnvironment.staging && apiUrl.host == 'localhost')
      'staging cannot use localhost: testers run it on their own phones',
  ];
}
// #enddocregion staging
