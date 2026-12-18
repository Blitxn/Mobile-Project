import 'package:flutter/material.dart';

import '../data/destination_media.dart';
import '../models/destination.dart';
import '../state/trip_app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/category_chip.dart';
import '../widgets/destination_card.dart';
import '../widgets/destination_image.dart';
import '../widgets/search_bar.dart';
import '../widgets/section_header.dart';
import 'destination_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _categories = <String>[
    'All',
    'Temples',
    'Mountains',
    'Beaches',
    'Islands',
    'Forests',
  ];

  late final TextEditingController _searchController;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: TripAppScope.read(context).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TripAppState app = TripAppScope.of(context);
    final Size size = MediaQuery.sizeOf(context);
    final List<Destination> all = app.destinationService.getAllDestinations();
    final Destination featured =
        app.destinationService.getDestinationById('7') ?? all.first;
    final double heroHeight =
        (size.height * 0.24).clamp(158.0, 196.0).toDouble();
    final double cardWidth =
        (size.width * 0.46).clamp(154.0, 186.0).toDouble();

    final List<Destination> interestDestinations =
        _selectedCategory == 'All'
            ? all.take(10).toList()
            : app.destinationService.filterByCategory(_selectedCategory);

    final List<String> recommendationInterests = _selectedCategory == 'All'
        ? const <String>['Temples', 'Beaches', 'Islands']
        : <String>[_selectedCategory];
    final List<Destination> recommended = app.recommendationService
        .recommend(all, recommendationInterests)
        .take(4)
        .toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _HomeHeader(onAvatarTap: () => app.setCurrentTab(3)),
              const SizedBox(height: AppSpacing.lg),
              // Padding(
              //   padding: const EdgeInsets.symmetric(
              //     horizontal: AppSpacing.xl,
              //   ),
              //   child: AppSearchBar(
              //     controller: _searchController,
              //     onChanged: app.setSearchQuery,
              //     onTap: () => app.setCurrentTab(1),
              //     onSubmitted: (String value) {
              //       app.setSearchQuery(value);
              //       app.setCurrentTab(1);
              //     },
              //   ),
              // ),
              const SizedBox(height: AppSpacing.lg),
              _FeaturedBanner(
                destination: featured,
                height: heroHeight,
                onTap: () => openDestinationDetails(context, featured),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: 'Explore by interest',
                subtitle: 'Find the journey that feels like you',
                actionLabel: 'See all',
                onAction: () => app.setCurrentTab(1),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 42,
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
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: _selectedCategory == 'All'
                    ? 'Destinations by interest'
                    : '$_selectedCategory escapes',
                subtitle: '${interestDestinations.length} places to discover',
                actionLabel: 'Filter',
                onAction: () => app.setCurrentTab(1),
              ),
              const SizedBox(height: AppSpacing.md),
              interestDestinations.isEmpty
                  ? const _EmptySection()
                  : SizedBox(
                      height: 218,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: interestDestinations.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.md),
                        itemBuilder: (BuildContext context, int index) {
                          final Destination destination =
                              interestDestinations[index];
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
                title: 'Popular destinations',
                subtitle: 'Loved by travelers across Cambodia',
                actionLabel: 'See all',
                onAction: () => app.setCurrentTab(1),
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: Column(
                  children: recommended.isEmpty
                      ? const <Widget>[_EmptySection()]
                      : recommended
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
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onAvatarTap});

  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        0,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Image.asset(
              'assets/8e7615d2-6128-4d00-8c15-3523ab8eb7d0.png',
              width: 22,
              height: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Khmer Trip', style: AppTextStyles.subheading),
                Text(
                  'Discover the soul of Cambodia',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onAvatarTap,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.person_outline,
                color: AppColors.primary,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedBanner extends StatelessWidget {
  const _FeaturedBanner({
    required this.destination,
    required this.height,
    required this.onTap,
  });

  final Destination destination;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                DestinationImage(
                  imagePath: DestinationMedia.imageFor(destination),
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.zero,
                  semanticLabel: destination.name,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        Color(0x1A000000),
                        Color(0xCC1C120C),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(
                            AppRadius.pill,
                          ),
                        ),
                        child: const Text(
                          'FEATURED DESTINATION',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        destination.name,
                        style: AppTextStyles.display.copyWith(
                          fontSize: 26,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '${destination.location}, Cambodia',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFF4E8DD),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  '\$${destination.dailyCost.toStringAsFixed(0)}/day',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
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
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: Text(
          'No destinations in this category yet.',
          style: AppTextStyles.bodySmall,
        ),
      ),
    );
  }
}
