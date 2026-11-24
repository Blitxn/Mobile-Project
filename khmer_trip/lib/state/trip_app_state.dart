import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../models/traveler.dart';
import '../models/tripplan.dart';
import '../services/destination_service.dart';
import '../services/favorite.dart';
import '../services/recommendation_service.dart';
import '../services/trip_plan_service.dart';

class TripAppState extends ChangeNotifier {
  TripAppState()
      : traveler = Traveler(id: 'default', name: 'Khmer Trip Explorer') {
    favoriteService = FavoriteService(traveler: traveler);
  }

  final Traveler traveler;
  late final FavoriteService favoriteService;
  final DestinationService destinationService = DestinationService();
  final RecommendationService recommendationService = RecommendationService();
  final TripPlanService tripPlanService = TripPlanService();

  final List<Destination> selectedDestinations = <Destination>[];
  final Map<String, String> _tripPlanTitles = <String, String>{};

  String tripTitle = 'My Cambodia Escape';
  int tripDuration = 3;
  double budget = 300;
  int currentTab = 0;
  String searchQuery = '';
  String locationQuery = '';

  List<TripPlan> get savedTripPlans =>
      List<TripPlan>.unmodifiable(traveler.tripPlans);

  double get dailyCost => selectedDestinations.isEmpty
      ? 0
      : tripPlanService.calculateDailyCost(selectedDestinations);

  double get totalCost => selectedDestinations.isEmpty || tripDuration < 1
      ? 0
      : tripPlanService.calculateTotalCost(selectedDestinations, tripDuration);

  double get remainingBudget =>
      tripPlanService.calculateRemainingBudget(budget, totalCost);

  bool get exceedsBudget => tripPlanService.exceedsBudget(totalCost, budget);

  double get budgetProgress {
    if (budget <= 0) return 0;
    return (totalCost / budget).clamp(0, 1).toDouble();
  }

  bool isFavorite(String destinationId) =>
      favoriteService.isFavorite(destinationId);

  bool isSelected(String destinationId) => selectedDestinations.any(
        (destination) => destination.id == destinationId,
      );

  void toggleFavorite(Destination destination) {
    if (isFavorite(destination.id)) {
      favoriteService.removeFavorite(destination.id);
    } else {
      favoriteService.addFavorite(destination);
    }
    notifyListeners();
  }

  void toggleDestination(Destination destination) {
    if (isSelected(destination.id)) {
      removeDestination(destination.id);
      return;
    }
    selectedDestinations.add(destination);
    notifyListeners();
  }

  void addDestination(Destination destination) {
    if (!isSelected(destination.id)) {
      selectedDestinations.add(destination);
      notifyListeners();
    }
  }

  void removeDestination(String destinationId) {
    selectedDestinations.removeWhere(
      (destination) => destination.id == destinationId,
    );
    notifyListeners();
  }

  void setTripTitle(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == tripTitle) return;
    tripTitle = trimmed;
    notifyListeners();
  }

  void setTripDuration(int days) {
    if (days < 1 || days == tripDuration) return;
    tripDuration = days;
    notifyListeners();
  }

  void setBudget(double value) {
    if (value.isNaN || value.isInfinite || value < 0 || value == budget) return;
    budget = value;
    notifyListeners();
  }

  void setCurrentTab(int index) {
    if (index < 0 || index > 3 || index == currentTab) return;
    currentTab = index;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    if (value == searchQuery) return;
    searchQuery = value;
    notifyListeners();
  }

  void setLocationQuery(String value) {
    if (value == locationQuery) return;
    locationQuery = value;
    notifyListeners();
  }

  void optimizeSelectedDestinations() {
    if (selectedDestinations.length < 2) return;
    selectedDestinations.sort(
      (a, b) => a.dailyCost.compareTo(b.dailyCost),
    );
    notifyListeners();
  }

  TripPlan buildCurrentTripPlan() {
    return TripPlan(
      id: 'plan-${DateTime.now().microsecondsSinceEpoch}',
      destinations: List<Destination>.from(selectedDestinations),
      duration: tripDuration,
      budget: budget,
    );
  }

  String titleForPlan(TripPlan plan) =>
      _tripPlanTitles[plan.id] ?? 'Untitled itinerary';

  TripPlan saveTripPlan() {
    final TripPlan plan = buildCurrentTripPlan();
    _tripPlanTitles[plan.id] = tripTitle;
    traveler.addTripPlan(plan);
    notifyListeners();
    return plan;
  }

  String exportPlan(TripPlan plan) {
    final double daily =
        plan.destinations.isEmpty ? 0 : tripPlanService.calculateDailyCost(
              plan.destinations,
            );
    final double total = plan.destinations.isEmpty || plan.duration < 1
        ? 0
        : tripPlanService.calculateTotalCost(
            plan.destinations,
            plan.duration,
          );
    final double remaining =
        tripPlanService.calculateRemainingBudget(plan.budget, total);
    final StringBuffer buffer = StringBuffer()
      ..writeln(titleForPlan(plan))
      ..writeln('${plan.duration} days • ${plan.destinations.length} stops')
      ..writeln('');

    for (int index = 0; index < plan.destinations.length; index++) {
      final Destination destination = plan.destinations[index];
      buffer.writeln(
        '${index + 1}. ${destination.name} — ${destination.location} '
        '(\$${destination.dailyCost.toStringAsFixed(0)}/day)',
      );
    }

    buffer
      ..writeln('')
      ..writeln('Daily average: \$${daily.toStringAsFixed(0)}')
      ..writeln('Estimated total: \$${total.toStringAsFixed(0)}')
      ..writeln('Budget: \$${plan.budget.toStringAsFixed(0)}')
      ..writeln(
        remaining >= 0
            ? 'Remaining: \$${remaining.toStringAsFixed(0)}'
            : 'Over budget: \$${remaining.abs().toStringAsFixed(0)}',
      );

    return buffer.toString();
  }
}

class TripAppScope extends InheritedNotifier<TripAppState> {
  const TripAppScope({
    super.key,
    required TripAppState state,
    required super.child,
  }) : super(notifier: state);

  static TripAppState of(BuildContext context) {
    final TripAppScope? scope =
        context.dependOnInheritedWidgetOfExactType<TripAppScope>();
    assert(scope != null, 'No TripAppScope found in context.');
    return scope!.notifier!;
  }

  static TripAppState read(BuildContext context) {
    final TripAppScope? scope =
        context.getInheritedWidgetOfExactType<TripAppScope>();
    assert(scope != null, 'No TripAppScope found in context.');
    return scope!.notifier!;
  }
}
