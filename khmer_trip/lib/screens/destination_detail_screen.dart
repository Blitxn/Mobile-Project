import 'package:flutter/material.dart';

import '../data/destination_media.dart';
import '../models/destination.dart';
import '../state/trip_app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/destination_image.dart';

void openDestinationDetails(BuildContext context, Destination destination) {
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => DestinationDetailScreen(destination: destination),
    ),
  );
}

class DestinationDetailScreen extends StatelessWidget {
  const DestinationDetailScreen({
    super.key,
    required this.destination,
  });

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final TripAppState app = TripAppScope.of(context);
    final Size size = MediaQuery.sizeOf(context);
    final double heroHeight =
        (size.height * 0.38).clamp(250.0, 330.0).toDouble();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: <Widget>[
          SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 104),
            child: Column(
              children: <Widget>[
                _DetailHero(
                  destination: destination,
                  height: heroHeight,
                ),
                Transform.translate(
                  offset: const Offset(0, -26),
                  child: _DetailContent(
                    destination: destination,
                    onShowMap: () => _showMapInfo(context, destination),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _HeroCircleButton(
                      icon: Icons.arrow_back_rounded,
                      semanticLabel: 'Back',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    _HeroCircleButton(
                      icon: app.isFavorite(destination.id)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      semanticLabel: app.isFavorite(destination.id)
                          ? 'Remove from favorites'
                          : 'Add to favorites',
                      filled: app.isFavorite(destination.id),
                      onTap: () {
                        app.toggleFavorite(destination);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              app.isFavorite(destination.id)
                                  ? '${destination.name} saved to your wishlist'
                                  : '${destination.name} removed from your wishlist',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _ActionBar(
              destination: destination,
              isFavorite: app.isFavorite(destination.id),
              onSave: () {
                final bool wasFavorite = app.isFavorite(destination.id);
                app.toggleFavorite(destination);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      wasFavorite
                          ? '${destination.name} removed from your favourites'
                          : '${destination.name} added to your favourites',
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              onBook: () {
                app.addDestination(destination);
                app.setCurrentTab(3);
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailHero extends StatelessWidget {
  const _DetailHero({required this.destination, required this.height});

  final Destination destination;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        DestinationImage(
          imagePath: DestinationMedia.imageFor(destination),
          height: height,
          width: double.infinity,
          borderRadius: BorderRadius.zero,
          semanticLabel: destination.name,
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  const Color(0x33000000),
                  Colors.transparent,
                  const Color(0x33000000),
                ],
                stops: const <double>[0, 0.4, 1],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        Positioned(
          left: AppSpacing.xl,
          right: AppSpacing.xl,
          bottom: AppSpacing.xxl + 10,
          child: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xD9FFFFFF),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: AppColors.amber,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DestinationMedia.ratingFor(destination).toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xD9FFFFFF),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  destination.categories.first,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.destination,
    required this.onShowMap,
  });

  final Destination destination;
  final VoidCallback onShowMap;

  @override
  Widget build(BuildContext context) {
    final String overview =
        '${destination.description} Visitors come here for '
        '${destination.activities.take(2).join(' and ').toLowerCase()}, '
        'with the surrounding landscape adding to the experience.';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(destination.name, style: AppTextStyles.display.copyWith(fontSize: 26)),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              const Icon(
                Icons.place_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                '${destination.location}, Cambodia',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: _MetricCard(
                  icon: Icons.star_rounded,
                  label: 'Rating',
                  value:
                      DestinationMedia.ratingFor(destination).toStringAsFixed(1),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _MetricCard(
                  icon: Icons.currency_exchange_outlined,
                  label: 'Daily cost',
                  value: '\$${destination.dailyCost.toStringAsFixed(0)}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _MetricCard(
                  icon: Icons.category_outlined,
                  label: 'Type',
                  value: destination.categories.first,
                  compactValue: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Architectural Overview', style: AppTextStyles.heading),
          const SizedBox(height: AppSpacing.sm),
          Text(overview, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.xl),
          Text('Highlights & Experiences', style: AppTextStyles.heading),
          const SizedBox(height: AppSpacing.md),
          Column(
            children: destination.activities
                .map(
                  (String activity) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: AppColors.natureGreenLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: AppColors.natureGreen,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(activity, style: AppTextStyles.body),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Location & Access', style: AppTextStyles.heading),
          const SizedBox(height: AppSpacing.md),
          Container(
            height: 126,
            decoration: BoxDecoration(
              color: AppColors.natureGreenLight,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              children: <Widget>[
                const Positioned.fill(
                  child: Icon(
                    Icons.map_outlined,
                    size: 74,
                    color: Color(0x66315F50),
                  ),
                ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${destination.name}\n${destination.location}',
                          style: AppTextStyles.label,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: onShowMap,
                        icon: const Icon(Icons.info_outline, size: 15),
                        label: const Text('Details'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.natureGreen,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(82, 36),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.pill,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    this.compactValue = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool compactValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 17, color: AppColors.primary),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compactValue ? 10 : 14,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.destination,
    required this.isFavorite,
    required this.onSave,
    required this.onBook,
  });

  final Destination destination;
  final bool isFavorite;
  final VoidCallback onSave;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        MediaQuery.viewPaddingOf(context).bottom + AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onSave,
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                size: 17,
              ),
              label: Text(
                isFavorite ? 'Saved to Favourite' : 'Save to Favourite',
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: FilledButton.icon(
              onPressed: onBook,
              icon: const Icon(Icons.directions_outlined, size: 17),
              label: const Text('Book Tour'),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCircleButton extends StatelessWidget {
  const _HeroCircleButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: filled ? AppColors.primary : const Color(0x8AFFFFFF),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 20,
            color: filled ? Colors.white : AppColors.text,
          ),
        ),
      ),
    );
  }
}

void _showMapInfo(BuildContext context, Destination destination) {
  showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(destination.name, style: AppTextStyles.subheading),
        content: Text(
          'Map integration is not available in this local build. '
          'This destination is located in ${destination.location}, Cambodia.',
          style: AppTextStyles.body,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}
