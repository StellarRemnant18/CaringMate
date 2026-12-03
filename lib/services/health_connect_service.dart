
import 'package:flutter/services.dart';

class HealthConnectService {
  static const MethodChannel _channel = MethodChannel(
    'caringmate/health_connect',
  );

  /// Checks whether Health Connect is available on this device.
  Future<String> checkAvailability() async {
    final result = await _channel.invokeMethod<String>(
      'checkAvailability',
    );

    return result ?? 'unknown';
  }

  /// Requests permission to read supported health records.
  Future<Map<String, bool>> requestPermissions() async {
    final result = await _channel.invokeMapMethod<String, bool>(
      'requestPermissions',
    );

    return result ?? {};
  }

  /// Returns the permissions currently granted by the user.
  Future<Map<String, bool>> getGrantedPermissions() async {
    final result = await _channel.invokeMapMethod<String, bool>(
      'getGrantedPermissions',
    );

    return result ?? {};
  }

  /// Reads health records from Health Connect.
  ///
  /// If no date range is supplied, the native Android implementation
  /// uses the current day's date range.
  Future<Map<String, dynamic>> readHealthData({
    DateTime? startTime,
    DateTime? endTime,
  }) async {
    final arguments = <String, dynamic>{};

    if (startTime != null) {
      arguments['startTimeMillis'] =
          startTime.millisecondsSinceEpoch;
    }

    if (endTime != null) {
      arguments['endTimeMillis'] =
          endTime.millisecondsSinceEpoch;
    }

    final result = await _channel.invokeMapMethod<String, dynamic>(
      'readHealthData',
      arguments,
    );

    return result ?? {};
  }
}
