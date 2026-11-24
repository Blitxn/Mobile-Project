import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/destination_media.dart';
import '../models/destination.dart';
import '../state/trip_app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/category_chip.dart';
import '../widgets/destination_image.dart';
import '../widgets/section_header.dart';
import 'destination_detail_screen.dart';

const List<int> _durationChoices = <int>[1, 3, 5, 7];

class PlanTripScreen extends StatefulWidget {
  const PlanTripScreen({super.key});

  @override
  State<PlanTripScreen> createState() => _PlanTripScreenState();
}

class _PlanTripScreenState extends State<PlanTripScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _budgetController;

  @override
  void initState() {
    super.initState();
    final TripAppState app = TripAppScope.read(context);
    _titleController = TextEditingController(text: app.tripTitle);
    _budgetController = TextEditingController(
      text: app.budget.toStringAsFixed(0),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final TripAppState app = TripAppScope.of(context);
    if (_titleController.text != app.tripTitle) {
      _titleController.text = app.tripTitle;
    }
    final double? budget =
        double.tryParse(_budgetController.text.replaceAll(',', '').trim());
    if (budget == null || budget != app.budget) {
      _budgetController.text = app.budget.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TripAppState app = TripAppScope.of(context);
    final double daily = app.dailyCost;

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
                    Text('Plan Your Trip', style: AppTextStyles.display),
                    Text(
                      'Shape a journey that fits your time and budget',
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _FieldLabel(label: 'Trip title'),
                    TextField(
                      controller: _titleController,
                      onChanged: app.setTripTitle,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.edit_outlined,
                          color: AppColors.primary,
                        ),
                        hintText: 'e.g. Cambodia highlights',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _FieldLabel(label: 'Trip duration'),
                    _DurationSelector(app: app),
                    const SizedBox(height: AppSpacing.lg),
                    _FieldLabel(label: 'Budget (USD)'),
                    TextField(
                      controller: _budgetController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}$'),
                        ),
                      ],
                      onChanged: (String value) {
                        final double? parsed =
                            double.tryParse(value.replaceAll(',', '').trim());
                        if (parsed != null) app.setBudget(parsed);
                      },
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.currency_exchange_outlined,
                          color: AppColors.primary,
                        ),
                        hintText: '300',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: _CostSummary(app: app),
              ),
              if (app.exceedsBudget)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.md,
                    AppSpacing.xl,
                    0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBE3DE),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: const Color(0xFFE7B9AD)),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFB23B2E),
                          size: 19,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'This plan is \$${app.remainingBudget.abs().toStringAsFixed(0)} '
                            'over your budget. Adjust the duration, budget, or stops.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF8E3327),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: 'Selected destinations',
                subtitle: app.selectedDestinations.isEmpty
                    ? 'Add places to build your itinerary'
                    : '${app.selectedDestinations.length} stops • 1 day each',
                actionLabel: 'Add destination',
                onAction: () => app.setCurrentTab(1),
              ),
              const SizedBox(height: AppSpacing.sm),
              app.selectedDestinations.isEmpty
                  ? const _EmptyItinerary()
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                      ),
                      child: Column(
                        children: app.selectedDestinations
                            .map(
                              (Destination destination) => _StopTile(
                                destination: destination,
                                onRemove: () =>
                                    app.toggleDestination(destination),
                                onTap: () => openDestinationDetails(
                                  context,
                                  destination,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: OutlinedButton.icon(
                  onPressed: () => app.setCurrentTab(1),
                  icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                  label: const Text('Add Destination'),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: 'Budget Allocation',
                subtitle: 'Share of the estimated daily spend',
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: app.selectedDestinations.isEmpty
                    ? const _EmptyAllocation()
                    : Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            children: app.selectedDestinations
                                .map(
                                  (Destination destination) =>
                                      _AllocationRow(
                                        destination: destination,
                                        share: daily == 0
                                            ? 0
                                            : destination.dailyCost / daily,
                                      ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: Column(
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: app.selectedDestinations.isEmpty
                          ? null
                          : () => _export(context, app),
                      icon: const Icon(Icons.ios_share_outlined, size: 18),
                      label: const Text('Export'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FilledButton.icon(
                      onPressed: app.selectedDestinations.isEmpty
                          ? null
                          : () => _saveAndOptimize(context, app),
                      icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                      label: const Text('Save & Optimize Trip'),
                    ),
                  ],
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

  Future<void> _export(BuildContext context, TripAppState app) async {
    await Clipboard.setData(
      ClipboardData(text: app.exportPlan(app.buildCurrentTripPlan())),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Trip export copied to clipboard')),
    );
  }

  void _saveAndOptimize(BuildContext context, TripAppState app) {
    app.optimizeSelectedDestinations();
    app.saveTripPlan();
    app.setCurrentTab(2);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Trip optimized by cost and saved to your itineraries'),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(label, style: AppTextStyles.label),
    );
  }
}

class _DurationSelector extends StatelessWidget {
  const _DurationSelector({required this.app});

  final TripAppState app;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              IconButton(
                onPressed: app.tripDuration <= 1
                    ? null
                    : () => app.setTripDuration(app.tripDuration - 1),
                icon: const Icon(Icons.remove_circle_outline),
                color: AppColors.primary,
              ),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Text(
                      '${app.tripDuration}',
                      style: AppTextStyles.heading.copyWith(fontSize: 24),
                    ),
                    Text('days', style: AppTextStyles.caption),
                  ],
                ),
              ),
              IconButton(
                onPressed: app.tripDuration >= 30
                    ? null
                    : () => app.setTripDuration(app.tripDuration + 1),
                icon: const Icon(Icons.add_circle_outline),
                color: AppColors.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: _durationChoices
              .map(
                (int days) => CategoryChip(
                  label: days == 1 ? '1 day' : '$days days',
                  selected: app.tripDuration == days,
                  onTap: () => app.setTripDuration(days),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _CostSummary extends StatelessWidget {
  const _CostSummary({required this.app});

  final TripAppState app;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: _CostValue(
                    label: 'Total estimated',
                    value: '\$${app.totalCost.toStringAsFixed(0)}',
                  ),
                ),
                Container(width: 1, height: 38, color: AppColors.border),
                Expanded(
                  child: _CostValue(
                    label: 'Daily average',
                    value: '\$${app.dailyCost.toStringAsFixed(0)}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    app.remainingBudget >= 0 ? 'Budget left' : 'Over budget',
                    style: AppTextStyles.bodySmall,
                  ),
                ),
                Text(
                  '\$${app.remainingBudget.abs().toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: app.exceedsBudget
                        ? const Color(0xFFB23B2E)
                        : AppColors.natureGreen,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CostValue extends StatelessWidget {
  const _CostValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(value, style: AppTextStyles.heading.copyWith(fontSize: 22)),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

class _StopTile extends StatelessWidget {
  const _StopTile({
    required this.destination,
    required this.onRemove,
    required this.onTap,
  });

  final Destination destination;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: <Widget>[
            DestinationImage(
              imagePath: DestinationMedia.imageFor(destination),
              width: 72,
              height: 72,
              semanticLabel: destination.name,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: InkWell(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(fontSize: 13),
                    ),
                    Text(
                      destination.location,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.schedule_outlined,
                          size: 12,
                          color: AppColors.secondaryText,
                        ),
                        const SizedBox(width: 3),
                        const Text('1 day', style: AppTextStyles.caption),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '\$${destination.dailyCost.toStringAsFixed(0)}/day',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(
                Icons.close_outlined,
                size: 18,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({
    required this.destination,
    required this.share,
  });

  final Destination destination;
  final double share;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  destination.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label,
                ),
              ),
              Text(
                '\$${destination.dailyCost.toStringAsFixed(0)} • '
                '${(share * 100).toStringAsFixed(0)}%',
                style: AppTextStyles.caption,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          LinearProgressIndicator(
            value: share.clamp(0, 1).toDouble(),
            minHeight: 6,
            backgroundColor: AppColors.primaryLight,
            color: AppColors.natureGreen,
          ),
        ],
      ),
    );
  }
}

class _EmptyItinerary extends StatelessWidget {
  const _EmptyItinerary();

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
            const Icon(
              Icons.add_location_alt_outlined,
              size: 30,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'No destinations selected yet. Discover places and add them to '
              'your trip.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyAllocation extends StatelessWidget {
  const _EmptyAllocation();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: const Text(
        'Add destinations to see how your budget is allocated.',
        style: AppTextStyles.bodySmall,
      ),
    );
  }
}
