import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

/// Result of reading a TXT file.
class DecodedNovelText {
  const DecodedNovelText({
    required this.text,
    required this.encoding,
  });

  final String text;

  /// Stored in Isar and reused the next time the book is opened.
  final String encoding;
}

/// Decodes local TXT files without any network access.
///
/// UTF-8 is handled by Dart. GB18030 / UTF-16 are delegated to Android's
/// built-in JVM charset decoder through a very small method channel.
class TextCodecService {
  const TextCodecService();

  static const MethodChannel _channel =
      MethodChannel('com.moonlit.hikari/text_codec');

  Future<DecodedNovelText> decodeFile(
    File file, {
    String? preferredEncoding,
  }) async {
    final bytes = await file.readAsBytes();
    if (preferredEncoding != null && preferredEncoding.trim().isNotEmpty) {
      final text = await decodeBytes(bytes, preferredEncoding);
      return DecodedNovelText(
        text: _normalize(text),
        encoding: preferredEncoding,
      );
    }
    return decodeAuto(bytes);
  }

  Future<DecodedNovelText> decodeAuto(Uint8List bytes) async {
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      return DecodedNovelText(
        text: _normalize(utf8.decode(bytes.sublist(3), allowMalformed: true)),
        encoding: 'utf8',
      );
    }

    if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) {
      final text = await _platformDecode(bytes.sublist(2), 'UTF-16LE');
      return DecodedNovelText(text: _normalize(text), encoding: 'utf16le');
    }

    if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
      final text = await _platformDecode(bytes.sublist(2), 'UTF-16BE');
      return DecodedNovelText(text: _normalize(text), encoding: 'utf16be');
    }

    try {
      final text = utf8.decode(bytes);
      return DecodedNovelText(text: _normalize(text), encoding: 'utf8');
    } on FormatException {
      final text = await _platformDecode(bytes, 'GB18030');
      return DecodedNovelText(text: _normalize(text), encoding: 'gb18030');
    }
  }

  Future<String> decodeBytes(Uint8List bytes, String encoding) async {
    final normalized = encoding.trim().toLowerCase();
    if (normalized.startsWith('utf16')) {
      final isBigEndian = normalized.endsWith('be');
      var body = bytes;
      if (body.length >= 2) {
        if (body[0] == 0xFF && body[1] == 0xFE && !isBigEndian) {
          body = body.sublist(2);
        } else if (body[0] == 0xFE && body[1] == 0xFF && isBigEndian) {
          body = body.sublist(2);
        }
      }
      return _platformDecode(body, isBigEndian ? 'UTF-16BE' : 'UTF-16LE');
    }
    if (normalized == 'gb18030' || normalized == 'gbk') {
      return _platformDecode(bytes, 'GB18030');
    }
    if (normalized == 'utf8' || normalized == 'utf-8') {
      if (bytes.length >= 3 &&
          bytes[0] == 0xEF &&
          bytes[1] == 0xBB &&
          bytes[2] == 0xBF) {
        return utf8.decode(bytes.sublist(3), allowMalformed: true);
      }
      return utf8.decode(bytes, allowMalformed: true);
    }
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return _platformDecode(bytes, 'GB18030');
    }
  }

  Future<String> _platformDecode(Uint8List bytes, String charset) async {
    if (!Platform.isAndroid) {
      // Desktop/web development fallback. The generated app targets Android,
      // where the JVM handles GB18030 correctly.
      return latin1.decode(bytes);
    }
    try {
      final text = await _channel.invokeMethod<String>('decode', {
        'bytes': bytes,
        'charset': charset,
      });
      return text ?? '';
    } on PlatformException {
      return utf8.decode(bytes, allowMalformed: true);
    } on MissingPluginException {
      return utf8.decode(bytes, allowMalformed: true);
    }
  }

  String _normalize(String text) {
    var value = text;
    if (value.startsWith('\uFEFF')) {
      value = value.substring(1);
    }
    return value
        .replaceAll('\u0000', '')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
  }
}
