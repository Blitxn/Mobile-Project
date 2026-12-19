import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../state/trip_app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/destination_card.dart';
import '../widgets/section_header.dart';
import 'destination_detail_screen.dart';

class SavedPlacesScreen extends StatelessWidget {
  const SavedPlacesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TripAppState app = TripAppScope.of(context);
    final List<Destination> favorites = app.favoriteService.getFavorites();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Saved Places',
                            style: AppTextStyles.display,
                          ),
                          Text(
                            '${favorites.length} wishlist places',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.favorite_outline,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _WishlistTab(app: app, favorites: favorites),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: app.currentTab,
        onTap: app.setCurrentTab,
      ),
    );
  }
}

class _WishlistTab extends StatelessWidget {
  const _WishlistTab({
    required this.app,
    required this.favorites,
  });

  final TripAppState app;
  final List<Destination> favorites;

  @override
  Widget build(BuildContext context) {
    if (favorites.isEmpty) {
      return _EmptyState(
        icon: Icons.favorite_border,
        message: 'Your wishlist is still empty. Save places you would love to visit.',
        actionLabel: 'Explore destinations',
        onAction: () => app.setCurrentTab(0),
      );
    }

    return Column(
      children: <Widget>[
        SectionHeader(
          title: 'Your wishlist',
          subtitle: 'Tap the heart again to remove a place',
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            children: favorites
                .map(
                  (Destination destination) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: DestinationCard(
                      destination: destination,
                      style: DestinationCardStyle.wide,
                      isFavorite: true,
                      onFavoriteTap: () =>
                          app.toggleFavorite(destination),
                      isSelected: app.isSelected(destination.id),
                      onToggleSelected: () =>
                          app.toggleDestination(destination),
                      onTap: () =>
                          openDestinationDetails(context, destination),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 32, color: AppColors.secondaryText),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
              ),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
