import 'dart:convert';
import 'dart:io';

final users = <Map<String, Object?>>[
  {
    'id': 1,
    'name': 'Nguyen Van An',
    'email': 'an@example.com',
    'password': '123456',
    'role': 'Admin',
  },
  {
    'id': 2,
    'name': 'Tran Thi Binh',
    'email': 'binh@example.com',
    'password': '123456',
    'role': 'User',
  },
];

var nextId = 3;

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 7154);
  print('Mock API running at http://0.0.0.0:7154');
  print('Computer access: http://127.0.0.1:7154/api/users');
  print('Phone access: use http://<your-computer-ip>:7154/api/users');
  print('Try: http://127.0.0.1:7154/api/users');

  await for (final request in server) {
    await handleRequest(request);
  }
}

Future<void> handleRequest(HttpRequest request) async {
  addCorsHeaders(request.response);

  if (request.method == 'OPTIONS') {
    request.response.statusCode = HttpStatus.noContent;
    await request.response.close();
    return;
  }

  final segments = request.uri.pathSegments;
  if (segments.length < 2 || segments[0] != 'api' || segments[1] != 'users') {
    await sendJson(request.response, {
      'message': 'Not found',
    }, statusCode: HttpStatus.notFound);
    return;
  }

  final id = segments.length >= 3 ? int.tryParse(segments[2]) : null;

  switch (request.method) {
    case 'GET':
      await handleGet(request.response, id);
      return;
    case 'POST':
      await handlePost(request);
      return;
    case 'PUT':
      await handlePut(request, id);
      return;
    case 'DELETE':
      await handleDelete(request.response, id);
      return;
    default:
      await sendJson(request.response, {
        'message': 'Method not allowed',
      }, statusCode: HttpStatus.methodNotAllowed);
  }
}

Future<void> handleGet(HttpResponse response, int? id) async {
  if (id == null) {
    await sendJson(response, users);
    return;
  }

  final user = users.where((item) => item['id'] == id).firstOrNull;
  if (user == null) {
    await sendJson(response, {
      'message': 'User not found',
    }, statusCode: HttpStatus.notFound);
    return;
  }

  await sendJson(response, user);
}

Future<void> handlePost(HttpRequest request) async {
  final body = await readBody(request);
  final user = {
    'id': nextId++,
    'name': body['name'] ?? '',
    'email': body['email'] ?? '',
    'password': body['password'] ?? '',
    'role': body['role'] ?? 'User',
  };
  users.add(user);
  await sendJson(request.response, user, statusCode: HttpStatus.created);
}

Future<void> handlePut(HttpRequest request, int? id) async {
  if (id == null) {
    await sendJson(request.response, {
      'message': 'User id is required',
    }, statusCode: HttpStatus.badRequest);
    return;
  }

  final index = users.indexWhere((item) => item['id'] == id);
  if (index == -1) {
    await sendJson(request.response, {
      'message': 'User not found',
    }, statusCode: HttpStatus.notFound);
    return;
  }

  final body = await readBody(request);
  users[index] = {
    'id': id,
    'name': body['name'] ?? '',
    'email': body['email'] ?? '',
    'password': body['password'] ?? '',
    'role': body['role'] ?? 'User',
  };
  request.response.statusCode = HttpStatus.noContent;
  await request.response.close();
}

Future<void> handleDelete(HttpResponse response, int? id) async {
  if (id == null) {
    await sendJson(response, {
      'message': 'User id is required',
    }, statusCode: HttpStatus.badRequest);
    return;
  }

  final index = users.indexWhere((item) => item['id'] == id);
  if (index == -1) {
    await sendJson(response, {
      'message': 'User not found',
    }, statusCode: HttpStatus.notFound);
    return;
  }

  users.removeAt(index);
  response.statusCode = HttpStatus.noContent;
  await response.close();
}

Future<Map<String, dynamic>> readBody(HttpRequest request) async {
  final text = await utf8.decoder.bind(request).join();
  if (text.trim().isEmpty) {
    return {};
  }
  return jsonDecode(text) as Map<String, dynamic>;
}

Future<void> sendJson(
  HttpResponse response,
  Object data, {
  int statusCode = HttpStatus.ok,
}) async {
  response.statusCode = statusCode;
  response.headers.contentType = ContentType.json;
  response.write(jsonEncode(data));
  await response.close();
}

void addCorsHeaders(HttpResponse response) {
  response.headers.add('Access-Control-Allow-Origin', '*');
  response.headers.add(
    'Access-Control-Allow-Methods',
    'GET,POST,PUT,DELETE,OPTIONS',
  );
  response.headers.add('Access-Control-Allow-Headers', 'Content-Type');
}
