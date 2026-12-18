import 'dart:async';

import 'package:flutter/material.dart';

import '../data/destination_media.dart';
import '../models/destination.dart';
import '../state/trip_app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/category_chip.dart';
import '../widgets/destination_card.dart';
import '../widgets/search_bar.dart';
import '../widgets/section_header.dart';
import 'destination_detail_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  static const List<String> _categories = <String>[
    'All',
    'Temples',
    'Mountains',
    'Beaches',
    'Islands',
    'Forests',
  ];

  static const List<String> _sortOptions = <String>[
    'Recommended',
    'Price: low to high',
    'Price: high to low',
    'Name A-Z',
  ];

  late final TextEditingController _searchController;
  late final TextEditingController _locationController;
  Timer? _searchDebounce;
  Timer? _locationDebounce;
  String _selectedCategory = 'All';
  String _sortOption = _sortOptions.first;
  double _maxDailyCost = 60;

  @override
  void initState() {
    super.initState();
    final TripAppState app = TripAppScope.read(context);
    _searchController = TextEditingController(text: app.searchQuery);
    _locationController = TextEditingController(text: app.locationQuery);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _locationDebounce?.cancel();
    _searchController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TripAppState app = TripAppScope.of(context);
    final Size size = MediaQuery.sizeOf(context);
    final double cardWidth =
        (size.width * 0.47).clamp(156.0, 190.0).toDouble();
    final List<Destination> recommendations = _recommendations(app);
    final List<Destination> results = _results(app);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Discover', style: AppTextStyles.display),
                    Text(
                      'Find your next unforgettable place',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: Column(
                  children: <Widget>[
                    AppSearchBar(
                      controller: _searchController,
                      onChanged: (String value) =>
                          _scheduleSearch(app, value),
                      onSubmitted: (String value) {
                        _searchDebounce?.cancel();
                        app.setSearchQuery(value);
                      },
                      onClear: () {
                        _searchDebounce?.cancel();
                        _searchController.clear();
                        app.setSearchQuery('');
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppSearchBar(
                      controller: _locationController,
                      prefixIcon: Icons.place_outlined,
                      hint: 'Location — try Siem Reap or Kampot',
                      onChanged: (String value) =>
                          _scheduleLocation(app, value),
                      onSubmitted: (String value) {
                        _locationDebounce?.cancel();
                        app.setLocationQuery(value);
                      },
                      onClear: () {
                        _locationDebounce?.cancel();
                        _locationController.clear();
                        app.setLocationQuery('');
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final String category = _categories[index];
                    return CategoryChip(
                      label: category,
                      icon: category == 'All'
                          ? Icons.grid_view_rounded
                          : DestinationMedia.iconFor(category),
                      selected: _selectedCategory == category,
                      onTap: () => setState(() {
                        _selectedCategory = category;
                      }),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: DropdownButton<String>(
                          value: _sortOption,
                          isDense: true,
                          isExpanded: true,
                          underline: const SizedBox.shrink(),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                          ),
                          style: AppTextStyles.label,
                          items: _sortOptions
                              .map(
                                (String option) => DropdownMenuItem<String>(
                                  value: option,
                                  child: Text(
                                    option,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (String? value) {
                            if (value != null) {
                              setState(() => _sortOption = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    InkWell(
                      onTap: () => _openFilterSheet(context),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Container(
                        width: 46,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _maxDailyCost < 60
                              ? AppColors.primary
                              : AppColors.card,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(
                            color: _maxDailyCost < 60
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          size: 19,
                          color: _maxDailyCost < 60
                              ? Colors.white
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: 'Recommended for You',
                subtitle: 'Based on the interest you selected',
                actionLabel: 'Refresh',
                onAction: () => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.sm),
              recommendations.isEmpty
                  ? const _EmptyState(
                      message: 'Choose another interest for recommendations.',
                    )
                  : SizedBox(
                      height: 214,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: recommendations.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.md),
                        itemBuilder: (BuildContext context, int index) {
                          final Destination destination = recommendations[index];
                          return DestinationCard(
                            destination: destination,
                            width: cardWidth,
                            isFavorite: app.isFavorite(destination.id),
                            onFavoriteTap: () =>
                                app.toggleFavorite(destination),
                            isSelected: app.isSelected(destination.id),
                            onToggleSelected: () =>
                                app.toggleDestination(destination),
                            onTap: () =>
                                openDestinationDetails(context, destination),
                          );
                        },
                      ),
                    ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: 'Search results',
                subtitle: '${results.length} places match your filters',
                actionLabel: _maxDailyCost < 60
                    ? 'Clear filter'
                    : null,
                onAction: _maxDailyCost < 60
                    ? () => setState(() => _maxDailyCost = 60)
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              results.isEmpty
                  ? const _EmptyState(
                      message:
                          'No destinations found. Try another name, location, or filter.',
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                      ),
                      child: Column(
                        children: results
                            .map(
                              (Destination destination) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: DestinationCard(
                                  destination: destination,
                                  style: DestinationCardStyle.wide,
                                  isFavorite: app.isFavorite(destination.id),
                                  onFavoriteTap: () =>
                                      app.toggleFavorite(destination),
                                  isSelected: app.isSelected(destination.id),
                                  onToggleSelected: () =>
                                      app.toggleDestination(destination),
                                  onTap: () => openDestinationDetails(
                                    context,
                                    destination,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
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

  List<Destination> _recommendations(TripAppState app) {
    final List<String> interests = _selectedCategory == 'All'
        ? const <String>['Temples', 'Beaches', 'Islands', 'Mountains']
        : <String>[_selectedCategory];
    return app.recommendationService
        .recommend(app.destinationService.getAllDestinations(), interests)
        .take(6)
        .toList();
  }

  List<Destination> _results(TripAppState app) {
    List<Destination> results =
        app.destinationService.searchDestinations(app.searchQuery);

    if (_selectedCategory != 'All') {
      final Set<String> categoryIds = app.destinationService
          .filterByCategory(_selectedCategory)
          .map((Destination destination) => destination.id)
          .toSet();
      results = results
          .where(
            (Destination destination) =>
                categoryIds.contains(destination.id),
          )
          .toList();
    }

    if (app.locationQuery.trim().isNotEmpty) {
      results = results
          .where(
            (Destination destination) =>
                app.destinationService.matchesLocation(
                  destination,
                  app.locationQuery,
                ),
          )
          .toList();
    }

    results = results
        .where(
          (Destination destination) =>
              destination.dailyCost <= _maxDailyCost,
        )
        .toList();

    switch (_sortOption) {
      case 'Price: low to high':
        results.sort((a, b) => a.dailyCost.compareTo(b.dailyCost));
        break;
      case 'Price: high to low':
        results.sort((a, b) => b.dailyCost.compareTo(a.dailyCost));
        break;
      case 'Name A-Z':
        results.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return results;
  }

  void _scheduleSearch(TripAppState app, String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      app.setSearchQuery(value);
    });
  }

  void _scheduleLocation(TripAppState app, String value) {
    _locationDebounce?.cancel();
    _locationDebounce = Timer(const Duration(milliseconds: 300), () {
      app.setLocationQuery(value);
    });
  }

  void _openFilterSheet(BuildContext context) {
    double draftMax = _maxDailyCost;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.lg),
        ),
      ),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text('Filter by daily cost', style: AppTextStyles.heading),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Maximum \$${draftMax.toStringAsFixed(0)} per day',
                      style: AppTextStyles.bodySmall,
                    ),
                    Slider(
                      value: draftMax,
                      min: 20,
                      max: 60,
                      divisions: 8,
                      label: '\$${draftMax.toStringAsFixed(0)}',
                      onChanged: (double value) {
                        setSheetState(() => draftMax = value);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setSheetState(() => draftMax = 60);
                            },
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              setState(() => _maxDailyCost = draftMax);
                              Navigator.of(sheetContext).pop();
                            },
                            child: const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.search_off_outlined,
            color: AppColors.secondaryText,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(message, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}
