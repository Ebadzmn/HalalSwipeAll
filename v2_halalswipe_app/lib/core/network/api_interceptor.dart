import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../app.dart';
import '../../routes/app_routes.dart';
import '../services/storage_service.dart';

/// ANSI Color Codes for Rich Terminal Styling
class _LogColors {
  static const String reset = '\x1B[0m';
  static const String bold = '\x1B[1m';
  static const String dim = '\x1B[2m';

  // Foreground colors
  static const String black = '\x1B[30m';
  static const String red = '\x1B[31m';
  static const String green = '\x1B[32m';
  static const String yellow = '\x1B[33m';
  static const String blue = '\x1B[34m';
  static const String magenta = '\x1B[35m';
  static const String cyan = '\x1B[36m';
  static const String white = '\x1B[37m';

  // Bright / Highlights
  static const String brightGreen = '\x1B[92m';
  static const String brightYellow = '\x1B[93m';
  static const String brightRed = '\x1B[91m';
  static const String brightCyan = '\x1B[96m';
  static const String brightMagenta = '\x1B[95m';

  // Background
  static const String bgCyan = '\x1B[46m';
  static const String bgGreen = '\x1B[42m';
  static const String bgRed = '\x1B[41m';
}

class ApiInterceptor extends Interceptor {
  final StorageService _storageService;

  ApiInterceptor(this._storageService);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // 1. Attach Auth Token if available
    final token = _storageService.getToken();
    if (token != null && token.isNotEmpty && !options.headers.containsKey('Authorization')) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // 2. Default Headers
    options.headers['Accept'] = 'application/json';
    if (!options.headers.containsKey('Content-Type')) {
      options.headers['Content-Type'] = 'application/json';
    }

    // 3. Request Logging in debug mode
    if (kDebugMode) {
      _logRequest(options);
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      _logResponse(response);
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      _logError(err);
    }

    // Auto-logout if unauthorized (e.g. token expired, invalid token, or user deleted from database)
    if (err.response?.statusCode == 401) {
      _handleUnauthorized();
    }

    super.onError(err, handler);
  }

  void _handleUnauthorized() {
    _storageService.clear();
    final context = appNavigatorKey.currentContext;
    if (context != null) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    }
  }

  // ================= PREMIUM FORMATTED LOGGERS =================

  void _logRequest(RequestOptions options) {
    final method = options.method.toUpperCase();
    final uri = options.uri.toString();
    final sanitizedHeaders = Map<String, dynamic>.from(options.headers);
    if (sanitizedHeaders.containsKey('Authorization')) {
      sanitizedHeaders['Authorization'] = 'Bearer ***';
    }
    final sanitizedData = _sanitizeData(options.data);

    final buffer = StringBuffer();
    buffer.writeln('\n${_LogColors.brightCyan}┌─────────────────────────────────────────────────────────────┐${_LogColors.reset}');
    buffer.writeln('${_LogColors.brightCyan}│ 🚀 [API REQUEST]  ${_LogColors.bold}$method${_LogColors.reset} ${_LogColors.cyan}$uri${_LogColors.reset}');
    buffer.writeln('${_LogColors.brightCyan}├─────────────────────────────────────────────────────────────┤${_LogColors.reset}');

    // Headers
    buffer.writeln('${_LogColors.brightCyan}│${_LogColors.reset} ${_LogColors.yellow}🔑 Headers:${_LogColors.reset}');
    sanitizedHeaders.forEach((k, v) {
      buffer.writeln('${_LogColors.brightCyan}│${_LogColors.reset}   ${_LogColors.dim}$k:${_LogColors.reset} $v');
    });

    // Query Params
    if (options.queryParameters.isNotEmpty) {
      buffer.writeln('${_LogColors.brightCyan}│${_LogColors.reset} ${_LogColors.yellow}🔍 Query Parameters:${_LogColors.reset}');
      options.queryParameters.forEach((k, v) {
        buffer.writeln('${_LogColors.brightCyan}│${_LogColors.reset}   ${_LogColors.dim}$k:${_LogColors.reset} $v');
      });
    }

    // Body
    if (sanitizedData != null) {
      buffer.writeln('${_LogColors.brightCyan}│${_LogColors.reset} ${_LogColors.yellow}📦 Request Body (JSON):${_LogColors.reset}');
      final prettyBody = _prettyPrintJson(sanitizedData);
      for (final line in prettyBody.split('\n')) {
        buffer.writeln('${_LogColors.brightCyan}│${_LogColors.reset}   $line');
      }
    } else {
      buffer.writeln('${_LogColors.brightCyan}│${_LogColors.reset} ${_LogColors.dim}📦 Request Body: (Empty)${_LogColors.reset}');
    }

    buffer.writeln('${_LogColors.brightCyan}└─────────────────────────────────────────────────────────────┘${_LogColors.reset}\n');

    debugPrint(buffer.toString());
  }

  void _logResponse(Response response) {
    final method = response.requestOptions.method.toUpperCase();
    final uri = response.requestOptions.uri.toString();
    final status = response.statusCode ?? 200;
    final isSuccess = status >= 200 && status < 300;

    final color = isSuccess ? _LogColors.brightGreen : _LogColors.brightYellow;
    final icon = isSuccess ? '✅' : '⚠️';

    final buffer = StringBuffer();
    buffer.writeln('\n$color┌─────────────────────────────────────────────────────────────┐${_LogColors.reset}');
    buffer.writeln('$color│ $icon [API RESPONSE] ${_LogColors.bold}$status $method${_LogColors.reset} $color$uri${_LogColors.reset}');
    buffer.writeln('$color├─────────────────────────────────────────────────────────────┤${_LogColors.reset}');

    // Response Data
    buffer.writeln('$color│${_LogColors.reset} ${_LogColors.yellow}📄 Response Body:${_LogColors.reset}');
    final prettyBody = _prettyPrintJson(response.data);
    for (final line in prettyBody.split('\n')) {
      buffer.writeln('$color│${_LogColors.reset}   $line');
    }

    buffer.writeln('$color└─────────────────────────────────────────────────────────────┘${_LogColors.reset}\n');

    debugPrint(buffer.toString());
  }

  void _logError(DioException err) {
    final method = err.requestOptions.method.toUpperCase();
    final uri = err.requestOptions.uri.toString();
    final status = err.response?.statusCode ?? 'NO_STATUS';

    final buffer = StringBuffer();
    buffer.writeln('\n${_LogColors.brightRed}┌─────────────────────────────────────────────────────────────┐${_LogColors.reset}');
    buffer.writeln('${_LogColors.brightRed}│ ❌ [API ERROR] ${_LogColors.bold}$status $method${_LogColors.reset} ${_LogColors.red}$uri${_LogColors.reset}');
    buffer.writeln('${_LogColors.brightRed}├─────────────────────────────────────────────────────────────┤${_LogColors.reset}');

    buffer.writeln('${_LogColors.brightRed}│${_LogColors.reset} ${_LogColors.yellow}⚠️ Type:${_LogColors.reset} ${err.type}');
    buffer.writeln('${_LogColors.brightRed}│${_LogColors.reset} ${_LogColors.yellow}💬 Message:${_LogColors.reset} ${err.message}');

    if (err.response?.data != null) {
      buffer.writeln('${_LogColors.brightRed}│${_LogColors.reset} ${_LogColors.yellow}🛑 Server Error Body:${_LogColors.reset}');
      final prettyBody = _prettyPrintJson(err.response?.data);
      for (final line in prettyBody.split('\n')) {
        buffer.writeln('${_LogColors.brightRed}│${_LogColors.reset}   $line');
      }
    }

    buffer.writeln('${_LogColors.brightRed}└─────────────────────────────────────────────────────────────┘${_LogColors.reset}\n');

    debugPrint(buffer.toString());
  }

  // ================= SANITIZE & PRETTY HELPERS =================

  dynamic _sanitizeData(dynamic data) {
    if (data is Map<String, dynamic>) {
      final copy = Map<String, dynamic>.from(data);
      const sensitiveKeys = ['password', 'refreshToken', 'token', 'otp', 'credit_card', 'cvv', 'secret'];
      for (final key in copy.keys.toList()) {
        if (sensitiveKeys.any((s) => key.toLowerCase().contains(s))) {
          copy[key] = '***';
        }
      }
      return copy;
    }
    return data;
  }

  String _prettyPrintJson(dynamic jsonObject) {
    try {
      if (jsonObject is Map || jsonObject is List) {
        return const JsonEncoder.withIndent('  ').convert(jsonObject);
      }
      return jsonObject.toString();
    } catch (_) {
      return jsonObject.toString();
    }
  }
}
