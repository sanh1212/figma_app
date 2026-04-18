import 'package:flutter/material.dart';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';

class AppImage extends StatelessWidget {
  final String? imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData? placeholderIcon;
  final double? placeholderIconSize;
  final BorderRadius? borderRadius;

  const AppImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.pets,
    this.placeholderIconSize,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;

    if (imagePath == null || imagePath!.isEmpty) {
      imageWidget = _buildPlaceholder();
    } else if (imagePath!.startsWith('http') || imagePath!.startsWith('https')) {
      // Use CachedNetworkImage for high performance network image loading
      imageWidget = CachedNetworkImage(
        imageUrl: imagePath!,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => _buildLoadingPlaceholder(),
        errorWidget: (context, url, error) => _buildPlaceholder(),
        // Performance optimization: limit the cache size if dimensions are known
        maxWidthDiskCache: width != null ? (width! * 2).toInt() : 800,
        maxHeightDiskCache: height != null ? (height! * 2).toInt() : 800,
      );
    } else if (imagePath!.startsWith('assets/') || imagePath!.startsWith('img/') || imagePath!.contains('/assets/')) {
       imageWidget = Image.asset(
        imagePath!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (ctx, err, stack) => _buildPlaceholder(),
      );
    } else {
      // Check if it's a local file path
      imageWidget = Image.file(
        File(imagePath!),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (ctx, err, stack) => _buildPlaceholder(),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF1E1E1B),
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white12,
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF1E1E1B),
      child: Center(
        child: Icon(
          placeholderIcon,
          color: Colors.white10,
          size: placeholderIconSize ?? 30,
        ),
      ),
    );
  }
}
