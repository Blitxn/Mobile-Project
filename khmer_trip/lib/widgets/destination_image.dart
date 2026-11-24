import 'package:flutter/material.dart';

import '../data/destination_media.dart';
import '../theme/app_theme.dart';

class DestinationImage extends StatelessWidget {
  const DestinationImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.overlay,
    this.semanticLabel,
  });

  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? overlay;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius =
        borderRadius ?? const BorderRadius.all(Radius.circular(AppRadius.md));

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (imagePath.startsWith('http'))
              Image.network(
                imagePath,
                fit: fit,
                semanticLabel: semanticLabel,
                filterQuality: FilterQuality.medium,
                loadingBuilder: (
                  BuildContext context,
                  Widget child,
                  ImageChunkEvent? progress,
                ) {
                  if (progress == null) return child;
                  return const _ImagePlaceholder();
                },
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) {
                  return const _ImagePlaceholder();
                },
              )
            else
              Image.asset(
                imagePath.isEmpty ? DestinationMedia.angkorWat : imagePath,
                fit: fit,
                semanticLabel: semanticLabel,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) {
                  return const _ImagePlaceholder();
                },
              ),
            ?overlay,
          ],
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[AppColors.natureGreenLight, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.landscape_outlined,
          color: AppColors.natureGreen,
          size: 34,
        ),
      ),
    );
  }
}
