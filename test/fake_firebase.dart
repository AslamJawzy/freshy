import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A tiny pretend Firebase server for tests (keeps data in a Map).
/// Set [online] = false to test offline mode.
class FakeFirebase {
  static const String url = 'https://fake-freshy.firebaseio.com';
  bool online = true;
  int _nextId = 1;
  final Map<String, dynamic> db = {
    'menu': <String, dynamic>{
      'j1': {
        'name': 'Orange Sunrise',
        'emoji': '🍊',
        'category': 'Fruit',
        'price': 450,
        'description': 'Fresh oranges',
        'available': true
      },
      'j2': {
        'name': 'Green Detox',
        'emoji': '🥒',
        'category': 'Detox',
        'price': 600,
        'description': 'Cucumber and lime',
        'available': true
      },
      'j3': {
        'name': 'Banana Shake',
        'emoji': '🍌',
        'category': 'Smoothie',
        'price': 500,
        'description': 'Banana and milk',
        'available': true
      },
    },
  };

  late final http.Client client = MockClient((request) async {
    if (!online) throw const SocketException('offline');

    // Authentication
    if (request.url.host == 'identitytoolkit.googleapis.com') {
      final body = jsonDecode(request.body);
      if (body['password'] == 'wrongpass') {
        return _json(
            jsonEncode({
              'error': {'message': 'INVALID_LOGIN_CREDENTIALS'}
            }),
            400);
      }
      return _json(
          jsonEncode(
              {'localId': 'user1', 'email': body['email'], 'idToken': 't'}),
          200);
    }

    // Realtime Database: /a/b/c.json
    final parts = request.url.path
        .replaceAll('.json', '')
        .split('/')
        .where((p) => p.isNotEmpty)
        .toList();
    switch (request.method) {
      case 'GET':
        return _json(jsonEncode(_read(parts)), 200);
      case 'POST':
        final id = 'o${_nextId++}';
        _write([...parts, id], jsonDecode(request.body));
        return _json(jsonEncode({'name': id}), 200);
      case 'PUT':
        _write(parts, jsonDecode(request.body));
        return _json(request.body, 200);
      case 'DELETE':
        _write(parts, null);
        return _json('null', 200);
    }
    return _json('bad', 400);
  });

  static http.Response _json(String body, int status) =>
      http.Response.bytes(utf8.encode(body), status,
          headers: {'content-type': 'application/json; charset=utf-8'});

  dynamic _read(List<String> parts) {
    dynamic node = db;
    for (final p in parts) {
      if (node is! Map) return null;
      node = node[p];
    }
    return node;
  }

  void _write(List<String> parts, dynamic value) {
    Map<String, dynamic> node = db;
    for (final p in parts.sublist(0, parts.length - 1)) {
      node = (node[p] ??= <String, dynamic>{}) as Map<String, dynamic>;
    }
    if (value == null) {
      node.remove(parts.last);
    } else {
      node[parts.last] = value;
    }
  }
}
