import 'package:pigeon/pigeon.dart';

// This file is where you define the interface between Dart code and host
// platform code. After editing this file, run
//   dart run pigeon --input pigeon/messages.dart
// to re-generate all of the output files.
//
// If you add new platforms to your plugin, add the corresponding output
// options in the PigeonOptions below.
//
// To learn more about Pigeon, see https://pub.dev/packages/pigeon.

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'web_view_master',
    dartOut: 'lib/src/messages.g.dart',
    cppHeaderOut: 'windows/messages.g.h',
    cppSourceOut: 'windows/messages.g.cpp',
    cppOptions: CppOptions(namespace: 'web_view_master'),
    gobjectHeaderOut: 'linux/messages.g.h',
    gobjectSourceOut: 'linux/messages.g.cc',
    kotlinOut:
        'android/src/main/kotlin/com/example/web_view_master/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.example.web_view_master'),
    swiftOut: [
      'ios/web_view_master/Sources/web_view_master/Messages.g.swift',
      'macos/web_view_master/Sources/web_view_master/Messages.g.swift',
    ],
  ),
)
@HostApi()
abstract class WebViewMasterPluginApi {
  /// Returns the system version of the host platform.
  String getPlatformVersion();
}
