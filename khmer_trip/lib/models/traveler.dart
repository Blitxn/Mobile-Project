
import 'destination.dart';
import 'interest.dart';
import 'tripplan.dart';

class Traveler {
  final String id;
  final String name;
  final List<Destination> favorites;
  final List<Interest> interests;
  final List<TripPlan> tripPlans;

  Traveler({
    required this.id,
    required this.name,
    List<Destination>? favorites,
    List<Interest>? interests,
    List<TripPlan>? tripPlans,
  })  : favorites = favorites ?? [],
        interests = interests ?? [],
        tripPlans = tripPlans ?? [];

  void addFavorite(Destination destination) {
    if (!favorites.any((item) => item.id == destination.id)) {
      favorites.add(destination);
    }
  }

  void removeFavorite(String destinationId) {
    favorites.removeWhere(
      (destination) => destination.id == destinationId,
    );
  }

  void addInterest(Interest interest) {
    if (!interests.any((item) => item.id == interest.id)) {
      interests.add(interest);
    }
  }

  void removeInterest(String interestId) {
    interests.removeWhere((interest) => interest.id == interestId);
  }

  void addTripPlan(TripPlan tripPlan) {
    if (!tripPlans.any((plan) => plan.id == tripPlan.id)) {
      tripPlans.add(tripPlan);
    }
  }
}

