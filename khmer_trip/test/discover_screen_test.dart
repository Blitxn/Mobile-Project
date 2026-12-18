import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khmer_trip/screens/discover_screen.dart';
import 'package:khmer_trip/state/trip_app_state.dart';

void main() {
  testWidgets('destination and location searches update results', (
    WidgetTester tester,
  ) async {
    final TripAppState app = TripAppState();

    await tester.pumpWidget(
      TripAppScope(
        state: app,
        child: const MaterialApp(home: DiscoverScreen()),
      ),
    );

    final Finder textFields = find.byType(TextField);
    expect(textFields, findsNWidgets(2));

    await tester.enterText(textFields.at(0), 'Banteay Srei');
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('1 places match your filters'), findsOneWidget);

    await tester.enterText(textFields.at(0), '');
    await tester.enterText(textFields.at(1), 'Kampot');
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('1 places match your filters'), findsOneWidget);
  });

  testWidgets('category and keyword filters work together', (
    WidgetTester tester,
  ) async {
    final TripAppState app = TripAppState();

    await tester.pumpWidget(
      TripAppScope(
        state: app,
        child: const MaterialApp(home: DiscoverScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'Beaches');
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.text('Mountains').first);
    await tester.pump();

    expect(find.text('0 places match your filters'), findsOneWidget);

    await tester.tap(find.text('All').first);
    await tester.pump();

    expect(find.text('0 places match your filters'), findsNothing);
  });

  testWidgets('clear search restores the full destination list', (
    WidgetTester tester,
  ) async {
    final TripAppState app = TripAppState();

    await tester.pumpWidget(
      TripAppScope(
        state: app,
        child: const MaterialApp(home: DiscoverScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'Angkor');
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('1 places match your filters'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();

    expect(
      find.text('30 places match your filters'),
      findsOneWidget,
    );
  });
}
