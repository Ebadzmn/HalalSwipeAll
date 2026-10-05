import 'dart:io';
import 'package:flutter/material.dart';
import '../constants/api_endpoints.dart';

class SafeImage {
  static String normalizeUrl(String urlOrPath) {
    final trimmed = urlOrPath.trim();
    if (trimmed.isEmpty) return trimmed;

    final baseUri = Uri.parse(ApiEndpoints.baseUrl);
    final portStr = baseUri.hasPort ? ':${baseUri.port}' : '';
    final baseOrigin = '${baseUri.scheme}://${baseUri.host}$portStr';

    // 1. Relative /uploads/ path
    if (trimmed.startsWith('/uploads/')) {
      return '$baseOrigin$trimmed';
    }

    // 2. Absolute URL with /uploads/ (replace origin with current baseOrigin)
    if (trimmed.contains('/uploads/')) {
      final idx = trimmed.indexOf('/uploads/');
      return '$baseOrigin${trimmed.substring(idx)}';
    }

    // 3. Fallback host replacements for localhost/127.0.0.1
    if (trimmed.contains('localhost') || trimmed.contains('127.0.0.1')) {
      return trimmed
          .replaceAll('localhost:5000', '${baseUri.host}$portStr')
          .replaceAll('127.0.0.1:5000', '${baseUri.host}$portStr')
          .replaceAll('localhost', baseUri.host)
          .replaceAll('127.0.0.1', baseUri.host);
    }
    return trimmed;
  }

  static ImageProvider provider(String? urlOrPath, {String? fallbackUrl}) {
    final String fallback = fallbackUrl ??
        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500';

    if (urlOrPath == null || urlOrPath.trim().isEmpty) {
      return NetworkImage(fallback);
    }

    final trimmed = urlOrPath.trim();

    if (trimmed.startsWith('file://')) {
      final cleanPath = trimmed.replaceFirst('file://', '');
      final file = File(cleanPath);
      if (file.existsSync()) {
        return FileImage(file);
      }
      return NetworkImage(fallback);
    }

    if (trimmed.startsWith('/') && !trimmed.startsWith('/uploads/')) {
      final file = File(trimmed);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }

    if (trimmed.startsWith('c:') ||
        trimmed.startsWith('C:') ||
        trimmed.contains(r'\') ||
        trimmed.startsWith('/data/')) {
      final file = File(trimmed);
      if (file.existsSync()) {
        return FileImage(file);
      }
      return NetworkImage(fallback);
    }

    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('/uploads/')) {
      final normalized = normalizeUrl(trimmed);
      return NetworkImage(normalized);
    }

    return NetworkImage(fallback);
  }

  static Widget networkOrFile(
    String? urlOrPath, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
    Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
    Widget Function(BuildContext, Widget, ImageChunkEvent?)? loadingBuilder,
    Widget? fallbackWidget,
  }) {
    final Widget defaultFallback = fallbackWidget ??
        Container(
          width: width,
          height: height,
          color: const Color(0xFFFDE8EF),
          child: const Center(
            child: Icon(Icons.person_rounded, color: Color(0xFF8C1436), size: 36),
          ),
        );

    if (urlOrPath == null || urlOrPath.trim().isEmpty) {
      return defaultFallback;
    }

    final trimmed = urlOrPath.trim();

    // 1. Check if local file URL (e.g. file:///data/user/0/... or /data/user/0/...)
    if (trimmed.startsWith('file://')) {
      final cleanPath = trimmed.replaceFirst('file://', '');
      final file = File(cleanPath);
      return Image.file(
        file,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: errorBuilder ?? (_, __, ___) => defaultFallback,
      );
    }

    if (trimmed.startsWith('/') && !trimmed.startsWith('/uploads/')) {
      final file = File(trimmed);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: errorBuilder ?? (_, __, ___) => defaultFallback,
        );
      }
    }

    if (trimmed.startsWith('c:') ||
        trimmed.startsWith('C:') ||
        trimmed.contains(r'\') ||
        trimmed.startsWith('/data/')) {
      final file = File(trimmed);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: errorBuilder ?? (_, __, ___) => defaultFallback,
        );
      }
      return defaultFallback;
    }

    // 2. Network HTTP/HTTPS image
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://') || trimmed.startsWith('/uploads/')) {
      final String fullUrl = normalizeUrl(trimmed);

      return Image.network(
        fullUrl,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: const Color(0xFFFDE8EF),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                  color: const Color(0xFF6E0D2A),
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('❌ [SafeImage] Failed to load network image: $fullUrl (error: $error)');
          // Fallback if local file exists
          if (trimmed.startsWith('/') || trimmed.contains(r'\')) {
            final file = File(trimmed);
            if (file.existsSync()) {
              return Image.file(file, width: width, height: height, fit: fit);
            }
          }
          return defaultFallback;
        },
      );
    }

    return defaultFallback;
  }
}
