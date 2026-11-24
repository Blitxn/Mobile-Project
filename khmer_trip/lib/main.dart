import 'package:flutter/material.dart';

import 'screens/discover_screen.dart';
import 'screens/home_screen.dart';
import 'screens/plan_trip_screen.dart';
import 'screens/saved_places_screen.dart';
import 'state/trip_app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final TripAppState _appState = TripAppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TripAppScope(
      state: _appState,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Khmer Trip',
        theme: AppTheme.light,
        home: const AppShell(),
      ),
    );
  }
}

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final TripAppState app = TripAppScope.of(context);

    return IndexedStack(
      index: app.currentTab,
      children: const <Widget>[
        HomeScreen(),
        DiscoverScreen(),
        SavedPlacesScreen(),
        PlanTripScreen(),
      ],
    );
  }
}
