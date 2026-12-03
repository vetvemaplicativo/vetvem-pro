import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/vv2/vv2_tokens.dart';
import '../theme/vv2/vv_icons.dart';

/// Foto do pet salva no pedido (`petPhotoBase64`, gravada pelo app do Tutor).
/// Sem foto, ou com dado inválido, mostra a patinha.
class PetAvatar extends StatelessWidget {
  final String? photo;
  final double size;
  const PetAvatar({super.key, required this.photo, this.size = 40});

  // Evita decodificar de novo (e piscar) a cada atualização da lista.
  static final _cache = <String, Uint8List?>{};

  static Uint8List? bytesOf(String? photo) {
    if (photo == null || photo.isEmpty) return null;
    return _cache.putIfAbsent(photo, () {
      try {
        final bytes = base64Decode(photo.split(',').last.trim());
        return bytes.isEmpty ? null : bytes;
      } catch (_) {
        return null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bytes = bytesOf(photo);
    final fallback = Center(
      child: VvIcon(VvFn.petFallback, size: size * 0.55, color: Vv2.primary),
    );
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
          color: Vv2.primaryContainer, shape: BoxShape.circle),
      child: bytes == null
          ? fallback
          : Image.memory(
              bytes,
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: px * 2,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}
