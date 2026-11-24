import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/destination.dart';
import '../models/tripplan.dart';
import '../state/trip_app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/destination_card.dart';
import '../widgets/section_header.dart';
import 'destination_detail_screen.dart';

class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({super.key});

  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  int _tabIndex = 0;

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
                            '${favorites.length} wishlist places • '
                            '${app.savedTripPlans.length} itineraries',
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
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _TabButton(
                          label: 'Wishlist (${favorites.length})',
                          selected: _tabIndex == 0,
                          onTap: () => setState(() => _tabIndex = 0),
                        ),
                      ),
                      Expanded(
                        child: _TabButton(
                          label: 'Itineraries (${app.savedTripPlans.length})',
                          selected: _tabIndex == 1,
                          onTap: () => setState(() => _tabIndex = 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: OutlinedButton.icon(
                  onPressed: () {
                    final TripPlan plan = app.saveTripPlan();
                    setState(() => _tabIndex = 1);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${app.titleForPlan(plan)} created as a new list',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Create New List'),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _tabIndex == 0
                  ? _WishlistTab(app: app, favorites: favorites)
                  : _ItinerariesTab(app: app),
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

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.secondaryText,
            ),
          ),
        ),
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

class _ItinerariesTab extends StatelessWidget {
  const _ItinerariesTab({required this.app});

  final TripAppState app;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _ProgressCard(app: app),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(
          title: 'Planned destinations',
          subtitle: app.selectedDestinations.isEmpty
              ? 'No stops selected yet'
              : '${app.selectedDestinations.length} stops in this trip',
          actionLabel: 'Add destination',
          onAction: () => app.setCurrentTab(1),
        ),
        const SizedBox(height: AppSpacing.sm),
        app.selectedDestinations.isEmpty
            ? _EmptyState(
                icon: Icons.luggage_outlined,
                message: 'Build an itinerary from the places you discover.',
                actionLabel: 'Browse destinations',
                onAction: () => app.setCurrentTab(1),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: Column(
                  children: app.selectedDestinations
                      .map(
                        (Destination destination) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.sm,
                          ),
                          child: DestinationCard(
                            destination: destination,
                            style: DestinationCardStyle.wide,
                            isSelected: true,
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
        const SizedBox(height: AppSpacing.lg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: app.selectedDestinations.isEmpty
                      ? null
                      : () => _exportCurrent(context, app),
                  icon: const Icon(Icons.file_download_outlined, size: 17),
                  label: const Text('Export Itinerary'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton.icon(
                  onPressed: app.selectedDestinations.isEmpty
                      ? null
                      : () => _shareCurrent(context, app),
                  icon: const Icon(Icons.group_add_outlined, size: 17),
                  label: const Text('Share with Buddy'),
                ),
              ),
            ],
          ),
        ),
        if (app.savedTripPlans.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xl),
          SectionHeader(
            title: 'Saved lists',
            subtitle: 'Itineraries created from your plans',
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              children: app.savedTripPlans
                  .map(
                    (TripPlan plan) => _SavedPlanTile(
                      app: app,
                      plan: plan,
                      title: app.titleForPlan(plan),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _exportCurrent(BuildContext context, TripAppState app) async {
    await _copy(
      context,
      app.exportPlan(app.buildCurrentTripPlan()),
      'Itinerary copied to clipboard',
    );
  }

  Future<void> _shareCurrent(BuildContext context, TripAppState app) async {
    await _copy(
      context,
      app.exportPlan(app.buildCurrentTripPlan()),
      'Itinerary copied — paste it to share with your buddy',
    );
  }

  Future<void> _copy(
    BuildContext context,
    String text,
    String message,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.app});

  final TripAppState app;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(app.tripTitle, style: AppTextStyles.subheading),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: app.exceedsBudget
                          ? const Color(0xFFFBE3DE)
                          : AppColors.natureGreenLight,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      app.exceedsBudget ? 'Over budget' : 'On track',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: app.exceedsBudget
                            ? const Color(0xFFB23B2E)
                            : AppColors.natureGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _ProgressStat(
                      label: 'Duration',
                      value: '${app.tripDuration} days',
                    ),
                  ),
                  Expanded(
                    child: _ProgressStat(
                      label: 'Stops',
                      value: '${app.selectedDestinations.length}',
                    ),
                  ),
                  Expanded(
                    child: _ProgressStat(
                      label: 'Total',
                      value: '\$${app.totalCost.toStringAsFixed(0)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: app.budgetProgress,
                  minHeight: 7,
                  backgroundColor: AppColors.primaryLight,
                  color: app.exceedsBudget
                      ? const Color(0xFFB23B2E)
                      : AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '\$${app.totalCost.toStringAsFixed(0)} of '
                '\$${app.budget.toStringAsFixed(0)} budget used',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  const _ProgressStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(value, style: AppTextStyles.label.copyWith(fontSize: 15)),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

class _SavedPlanTile extends StatelessWidget {
  const _SavedPlanTile({
    required this.app,
    required this.plan,
    required this.title,
  });

  final TripAppState app;
  final TripPlan plan;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.natureGreenLight,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Icon(
                Icons.map_outlined,
                color: AppColors.natureGreen,
                size: 19,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(fontSize: 13),
                  ),
                  Text(
                    '${plan.duration} days • ${plan.destinations.length} stops '
                    '• \$${plan.budget.toStringAsFixed(0)} budget',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: app.exportPlan(plan)),
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Itinerary copied')),
                );
              },
              icon: const Icon(
                Icons.copy_outlined,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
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
