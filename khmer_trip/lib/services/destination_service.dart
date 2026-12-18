import '../models/destination.dart';
import '../data/destinationdata.dart';

class DestinationService {
  // Get all destinations
  List<Destination> getAllDestinations() {
    return destinations;
  }

  // Search across destination details
  List<Destination> searchDestinations(String query) {
    final String normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return List.unmodifiable(destinations);
    }

    return destinations
        .where(
          (Destination destination) => _matchesQuery(
            normalizedQuery,
            <String>[
              destination.name,
              destination.location,
              destination.description,
              ...destination.categories,
              ...destination.activities,
            ],
          ),
        )
        .toList();
  }

  bool matchesLocation(Destination destination, String query) {
    final String normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return true;
    return _matchesQuery(normalizedQuery, <String>[destination.location]);
  }

  // Filter by category
  List<Destination> filterByCategory(String category) {
    return destinations.where((destination) {
      return destination.categories.contains(category);
    }).toList();
  }

  // Find destination by ID
  Destination? getDestinationById(String id) {
    for (var destination in destinations) {
      if (destination.id == id) {
        return destination;
      }
    }
    return null;
  }

  bool _matchesQuery(String query, List<String> fields) {
    final List<String> queryTokens = _tokens(query);
    if (queryTokens.isEmpty) return true;

    final List<String> fieldTokens = fields
        .expand((String field) => _tokens(field))
        .toList();

    return queryTokens.every(
      (String queryToken) => fieldTokens.any(
        (String fieldToken) => _matchesToken(queryToken, fieldToken),
      ),
    );
  }

  List<String> _tokens(String value) {
    return RegExp(r'[a-z0-9]+')
        .allMatches(value.toLowerCase())
        .map((RegExpMatch match) => match.group(0)!)
        .toList();
  }

  bool _matchesToken(String queryToken, String fieldToken) {
    if (fieldToken.startsWith(queryToken) ||
        queryToken.startsWith(fieldToken)) {
      return true;
    }
    if (queryToken.length < 3 || fieldToken.length < 3) return false;

    final int maxDistance = queryToken.length >= 7 || fieldToken.length >= 7
        ? 2
        : 1;
    return _distance(queryToken, fieldToken) <= maxDistance;
  }

  int _distance(String left, String right) {
    final List<List<int>> matrix = List<List<int>>.generate(
      left.length + 1,
      (_) => List<int>.filled(right.length + 1, 0),
    );

    for (int index = 0; index <= left.length; index++) {
      matrix[index][0] = index;
    }
    for (int index = 0; index <= right.length; index++) {
      matrix[0][index] = index;
    }

    for (int leftIndex = 1; leftIndex <= left.length; leftIndex++) {
      for (int rightIndex = 1; rightIndex <= right.length; rightIndex++) {
        final int substitutionCost =
            left[leftIndex - 1] == right[rightIndex - 1] ? 0 : 1;
        matrix[leftIndex][rightIndex] = <int>[
          matrix[leftIndex - 1][rightIndex] + 1,
          matrix[leftIndex][rightIndex - 1] + 1,
          matrix[leftIndex - 1][rightIndex - 1] + substitutionCost,
        ].reduce((int a, int b) => a < b ? a : b);

        if (leftIndex > 1 &&
            rightIndex > 1 &&
            left[leftIndex - 1] == right[rightIndex - 2] &&
            left[leftIndex - 2] == right[rightIndex - 1]) {
          matrix[leftIndex][rightIndex] = <int>[
            matrix[leftIndex][rightIndex],
            matrix[leftIndex - 2][rightIndex - 2] + 1,
          ].reduce((int a, int b) => a < b ? a : b);
        }
      }
    }

    return matrix[left.length][right.length];
  }
}
