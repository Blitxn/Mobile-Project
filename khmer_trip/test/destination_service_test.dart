import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_trip/models/destination.dart';
import 'package:khmer_trip/services/destination_service.dart';

void main() {
  group('DestinationService', () {
    late DestinationService service;

    setUp(() {
      service = DestinationService();
    });

    test('get all destinations', () {
      expect(service.getAllDestinations(), isNotEmpty);
    });

    test('search destination by name', () {
      final result = service.searchDestinations('Angkor');

      expect(result, isNotEmpty);
      expect(
        result.any(
          (destination) => destination.name == 'Angkor Wat',
        ),
        isTrue,
      );
    });

    test('search is case-insensitive', () {
      final List<String> lowercase =
          service
              .searchDestinations('angkor')
              .map((destination) => destination.id)
              .toList();
      final List<String> uppercase =
          service
              .searchDestinations('ANGKOR')
              .map((destination) => destination.id)
              .toList();
      final List<String> mixed =
          service
              .searchDestinations('aNgKoR')
              .map((destination) => destination.id)
              .toList();

      expect(lowercase, equals(uppercase));
      expect(lowercase, equals(mixed));
    });

    test('search supports partial keywords', () {
      final result = service.searchDestinations('Ang');

      expect(result, isNotEmpty);
      expect(
        result.any((destination) => destination.name == 'Angkor Wat'),
        isTrue,
      );
    });

    test('search supports minor spelling mistakes', () {
      final result = service.searchDestinations('Angkor Wta');

      expect(result, isNotEmpty);
      expect(
        result.any((destination) => destination.name == 'Angkor Wat'),
        isTrue,
      );
    });

    test('search destination without matching name', () {
      expect(service.searchDestinations('Unknown Place'), isEmpty);
    });

    test('search destination by category', () {
      final result = service.searchDestinations('Temples');

      expect(result, isNotEmpty);
      expect(
        result.any(
          (destination) => destination.categories.contains('Temples'),
        ),
        isTrue,
      );
    });

    test('search destination by location', () {
      final result = service.searchDestinations('Siem Reap');

      expect(result, isNotEmpty);
      expect(
        result.any(
          (destination) =>
              destination.location.toLowerCase().contains('siem reap'),
        ),
        isTrue,
      );
    });

    test('location search supports minor spelling mistakes', () {
      final Destination destination = service.getAllDestinations().first;

      expect(service.matchesLocation(destination, 'Kampott'), isTrue);
      expect(service.matchesLocation(destination, 'Kampot'), isTrue);
    });

    test('location typo does not match unrelated Kampong locations', () {
      final List<Destination> kampongDestinations = service
          .getAllDestinations()
          .where(
            (Destination destination) =>
                destination.location.startsWith('Kampong'),
          )
          .toList();

      expect(kampongDestinations, isNotEmpty);
      for (final Destination destination in kampongDestinations) {
        expect(service.matchesLocation(destination, 'kamport'), isFalse);
      }
    });

    test('Kampot typo returns only Kampot destinations', () {
      final List<Destination> result =
          service.searchDestinations('kamport');

      expect(result, isNotEmpty);
      expect(
        result.every(
          (Destination destination) => destination.location == 'Kampot',
        ),
        isTrue,
      );
    });

    test('empty search returns all destinations', () {
      expect(
        service.searchDestinations(''),
        equals(service.getAllDestinations()),
      );
    });

    test('filter destinations by category', () {
      final result = service.filterByCategory('Beaches');

      expect(result, isNotEmpty);
      expect(
        result.every(
          (destination) => destination.categories.contains('Beaches'),
        ),
        isTrue,
      );
    });
  });
}