import 'dart:convert';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../constants/aura_colors.dart';

/// Displays network URLs (cached), Base64 persistent photos, local files, or placeholder.
class AuraImage extends StatelessWidget {
  const AuraImage({
    super.key,
    this.imageUrl,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.archTop = false,
    this.placeholderIcon = Icons.checkroom_outlined,
  });

  final String? imageUrl;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final bool archTop;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) {
    final radius = archTop
        ? const BorderRadius.vertical(
            top: Radius.circular(999),
            bottom: Radius.circular(AuraRadii.card),
          )
        : borderRadius;

    return ClipRRect(
      borderRadius: radius,
      child: _buildImage(),
    );
  }

  Widget _buildImage() {
    final src = imageUrl?.trim() ?? '';
    if (src.isEmpty) {
      return _PlaceholderBox(icon: placeholderIcon);
    }

    // 1. Base64 Persistent Image saved in Firestore (works everywhere forever!)
    if (src.startsWith('data:image')) {
      try {
        final commaIdx = src.indexOf(',');
        if (commaIdx != -1) {
          final bytes = base64Decode(src.substring(commaIdx + 1));
          return Image.memory(
            bytes,
            fit: fit,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => _PlaceholderBox(icon: placeholderIcon),
          );
        }
      } catch (_) {
        return _PlaceholderBox(icon: placeholderIcon);
      }
    }

    // 2. Network Image URL
    if (src.startsWith('http://') || src.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: src,
        fit: fit,
        placeholder: (_, __) => _ShimmerBox(),
        errorWidget: (_, __, ___) => _PlaceholderBox(icon: placeholderIcon),
      );
    }

    // 3. Local File Path
    if (!kIsWeb && File(src).existsSync()) {
      return Image.file(
        File(src),
        fit: fit,
        errorBuilder: (_, __, ___) => _PlaceholderBox(icon: placeholderIcon),
      );
    }

    return _PlaceholderBox(icon: placeholderIcon);
  }
}

class _ShimmerBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AuraColors.champagneBeige,
            AuraColors.surfaceContainerLow,
            AuraColors.champagneBeige,
          ],
        ),
      ),
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AuraColors.mutedTaupe,
          ),
        ),
      ),
    );
  }
}

class _PlaceholderBox extends StatelessWidget {
  const _PlaceholderBox({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AuraColors.champagneBeige,
            AuraColors.surfaceContainerHigh,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 40,
          color: AuraColors.deepBurgundy.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}
