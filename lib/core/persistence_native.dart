import 'package:flutter/services.dart';

const _storage = MethodChannel('com.personal.numeris/storage');

Future<String?> readValue(String key) async {
  try {
    return await _storage.invokeMethod<String>('read', key);
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}

Future<void> writeValue(String key, String value) async {
  try {
    await _storage.invokeMethod<void>('write', {'key': key, 'value': value});
  } on PlatformException {
    // Tests and unsupported native hosts can run without persistence.
  } on MissingPluginException {
    // Tests and unsupported native hosts can run without persistence.
  }
}
