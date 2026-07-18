// ignore_for_file: deprecated_member_use

import 'dart:html' as html;

Future<String?> readValue(String key) async => html.window.localStorage[key];

Future<void> writeValue(String key, String value) async {
  html.window.localStorage[key] = value;
}
