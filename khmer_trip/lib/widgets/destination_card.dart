import 'package:flutter/material.dart';

import '../data/destination_media.dart';
import '../models/destination.dart';
import '../theme/app_theme.dart';
import 'destination_image.dart';

enum DestinationCardStyle { compact, wide }

class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
    this.style = DestinationCardStyle.compact,
    this.width,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.isSelected = false,
    this.onToggleSelected,
    this.description,
    this.metaLabel,
  });

  final Destination destination;
  final DestinationCardStyle style;
  final double? width;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final bool isSelected;
  final VoidCallback? onToggleSelected;
  final String? description;
  final String? metaLabel;

  @override
  Widget build(BuildContext context) {
    return style == DestinationCardStyle.compact
        ? _CompactDestinationCard(
            destination: destination,
            width: width,
            onTap: onTap,
            isFavorite: isFavorite,
            onFavoriteTap: onFavoriteTap,
            isSelected: isSelected,
            onToggleSelected: onToggleSelected,
            metaLabel: metaLabel,
          )
        : _WideDestinationCard(
            destination: destination,
            onTap: onTap,
            isFavorite: isFavorite,
            onFavoriteTap: onFavoriteTap,
            isSelected: isSelected,
            onToggleSelected: onToggleSelected,
            description: description ?? destination.description,
          );
  }
}

class _CompactDestinationCard extends StatelessWidget {
  const _CompactDestinationCard({
    required this.destination,
    required this.width,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.isSelected,
    required this.onToggleSelected,
    required this.metaLabel,
  });

  final Destination destination;
  final double? width;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final bool isSelected;
  final VoidCallback? onToggleSelected;
  final String? metaLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? 178,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                children: <Widget>[
                  DestinationImage(
                    imagePath: DestinationMedia.imageFor(destination),
                    height: 112,
                    width: double.infinity,
                    borderRadius: BorderRadius.zero,
                    semanticLabel: destination.name,
                    overlay: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            Colors.transparent,
                            Color(0x99000000),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.sm,
                    bottom: AppSpacing.sm,
                    child: _RatingBadge(
                      rating: DestinationMedia.ratingFor(destination),
                    ),
                  ),
                  if (onFavoriteTap != null)
                    Positioned(
                      right: AppSpacing.sm,
                      top: AppSpacing.sm,
                      child: _CircleAction(
                        icon: isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        filled: isFavorite,
                        onTap: onFavoriteTap!,
                        semanticLabel: isFavorite
                            ? 'Remove ${destination.name} from favorites'
                            : 'Save ${destination.name} to favorites',
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.place_outlined,
                          size: 13,
                          color: AppColors.secondaryText,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            destination.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            metaLabel ??
                                '\$${destination.dailyCost.toStringAsFixed(0)} / day',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        if (onToggleSelected != null)
                          _SmallSelectButton(
                            selected: isSelected,
                            onTap: onToggleSelected!,
                            destinationName: destination.name,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WideDestinationCard extends StatelessWidget {
  const _WideDestinationCard({
    required this.destination,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.isSelected,
    required this.onToggleSelected,
    required this.description,
  });

  final Destination destination;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final bool isSelected;
  final VoidCallback? onToggleSelected;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              DestinationImage(
                imagePath: DestinationMedia.imageFor(destination),
                width: 104,
                height: 104,
                semanticLabel: destination.name,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: SizedBox(
                  height: 104,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              destination.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.label.copyWith(fontSize: 14),
                            ),
                          ),
                          if (onFavoriteTap != null)
                            InkWell(
                              onTap: onFavoriteTap,
                              borderRadius: BorderRadius.circular(20),
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: Icon(
                                  isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 18,
                                  color: isFavorite
                                      ? AppColors.primary
                                      : AppColors.secondaryText,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.place_outlined,
                            size: 12,
                            color: AppColors.secondaryText,
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              destination.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall,
                      ),
                      const Spacer(),
                      Row(
                        children: <Widget>[
                          _RatingBadge(
                            rating: DestinationMedia.ratingFor(destination),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              '\$${destination.dailyCost.toStringAsFixed(0)}/day',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          if (onToggleSelected != null)
                            _SmallSelectButton(
                              selected: isSelected,
                              onTap: onToggleSelected!,
                              destinationName: destination.name,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: const Color(0xD9FFFFFF),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.star_rounded, size: 12, color: AppColors.amber),
          const SizedBox(width: 2),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.filled,
    required this.onTap,
    required this.semanticLabel,
  });

  final IconData icon;
  final bool filled;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: filled ? AppColors.primary : const Color(0x8A38291F),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      ),
    );
  }
}

class _SmallSelectButton extends StatelessWidget {
  const _SmallSelectButton({
    required this.selected,
    required this.onTap,
    required this.destinationName,
  });

  final bool selected;
  final VoidCallback onTap;
  final String destinationName;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: selected
          ? 'Remove $destinationName from itinerary'
          : 'Add $destinationName to itinerary',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: selected ? AppColors.natureGreen : AppColors.primaryLight,
            shape: BoxShape.circle,
          ),
          child: Icon(
            selected ? Icons.check : Icons.add,
            size: 16,
            color: selected ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }
}
