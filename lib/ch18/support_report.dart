import 'device_api.g.dart';

// #docregion format
/// 1536 -> "1.5 KB", 3221225472 -> "3.0 GB".
String formatBytes(int bytes) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  if (unit == 0) return '$bytes B';
  return '${value.toStringAsFixed(1)} ${units[unit]}';
}
// #enddocregion format

// #docregion report
/// Everything support asks for, gathered before the user writes a word.
class SupportReport {
  const SupportReport({required this.device, this.freeBytes, this.powerSave});

  final DeviceInfo device;
  final int? freeBytes;
  final bool? powerSave;

  String get details => [
    'App version: ${device.appVersion}',
    'Device: ${device.manufacturer} ${device.model}',
    'System: ${device.osName} ${device.osVersion}',
    'Free space: ${freeBytes == null ? 'unknown' : formatBytes(freeBytes!)}',
    'Power saving: ${switch (powerSave) {
      true => 'on',
      false => 'off',
      null => 'unknown',
    }}',
  ].join('\n');

  /// A mailto: link with the subject and body filled in.
  Uri email(String to, {String subject = 'Help with my order'}) => Uri(
    scheme: 'mailto',
    path: to,
    // Not queryParameters: that turns spaces into "+" in mail apps.
    query: _encode({
      'subject': subject,
      'body': 'Describe the problem here:\n\n\n---\n$details',
    }),
  );

  static String _encode(Map<String, String> params) => [
    for (final MapEntry(:key, :value) in params.entries)
      '${Uri.encodeComponent(key)}=${Uri.encodeComponent(value)}',
  ].join('&');
}
// #enddocregion report
