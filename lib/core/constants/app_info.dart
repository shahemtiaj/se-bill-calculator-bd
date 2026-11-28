/// Single place for the version shown inside the app.
///
/// Keep [version] equal to the part before "+" in pubspec.yaml `version:`.
/// A unit test (test/app_info_test.dart) fails if the two drift apart.
class AppInfo {
  AppInfo._();

  static const String version = '1.3.0';
}
