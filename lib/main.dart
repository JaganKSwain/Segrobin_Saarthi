import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/bins_screen.dart';
import 'screens/logs_screen.dart';
import 'screens/incentives_screen.dart';
import 'screens/manual_segregation_screen.dart';
import 'controllers/bin_controller.dart';
import 'controllers/log_controller.dart';
import 'controllers/incentive_controller.dart';
import 'controllers/manual_segregation_controller.dart';
import 'services/mqtt_service.dart';
import 'services/firestore_service.dart';
import 'services/auth_service.dart';
import 'services/waste_data_service.dart';
import 'screens/auth/auth_wrapper.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(const SegroBinApp());
  } catch (e) {
    debugPrint('Error initializing app: $e');
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Error initializing app:\n$e',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ),
      ),
    ));
  }
}

class SegroBinApp extends StatelessWidget {
  final FirestoreService? firestoreService;
  final MqttService? mqttService;

  const SegroBinApp({
    super.key,
    this.firestoreService,
    this.mqttService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FirestoreService>(
          create: (_) => firestoreService ?? FirestoreService(),
        ),
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        Provider<WasteDataService>(
          create: (_) => WasteDataService(),
        ),
        if (mqttService != null)
          Provider<MqttService>.value(value: mqttService!)
        else
          ProxyProvider<FirestoreService, MqttService>(
            update: (_, firestoreService, __) => MqttService(firestoreService),
          ),
        ChangeNotifierProvider(
          create: (context) => BinController(context.read<FirestoreService>()),
        ),
        ChangeNotifierProvider(
          create: (context) => LogController(context.read<FirestoreService>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              IncentiveController(context.read<FirestoreService>()),
        ),
        ChangeNotifierProvider(create: (_) => ManualSegregationController()),
      ],
      child: Consumer<ManualSegregationController>(
        builder: (context, manualController, child) {
          // Connect MQTT listener to Controller
          final mqttService = context.read<MqttService>();
          mqttService.onManualSegregationRequest = (request) {
            manualController.setRequest(request);
          };

          return MaterialApp(
            title: 'SegroBin',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2E7D32), // Green for eco-friendly
                brightness: Brightness.light,
              ),
              textTheme: GoogleFonts.outfitTextTheme(),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2E7D32),
                brightness: Brightness.dark,
              ),
              textTheme:
                  GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
            ),
            themeMode: ThemeMode.system,
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    BinsScreen(),
    LogsScreen(),
    IncentivesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Initialize MQTT on startup
    // In a real app, this might be done in a splash screen or controller
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MqttService>().connect();
    });

    return Scaffold(
      body: Stack(
        children: [
          _screens[_currentIndex],
          // Global listener for manual segregation requests could go here
          // or be handled by the ManualSegregationController showing a dialog
          const ManualSegregationListener(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.delete_outline),
            selectedIcon: Icon(Icons.delete),
            label: 'Bins',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Logs',
          ),
          NavigationDestination(
            icon: Icon(Icons.monetization_on_outlined),
            selectedIcon: Icon(Icons.monetization_on),
            label: 'Incentives',
          ),
        ],
      ),
    );
  }
}

class ManualSegregationListener extends StatelessWidget {
  const ManualSegregationListener({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ManualSegregationController>(
      builder: (context, controller, child) {
        if (controller.currentRequest != null) {
          // Show the manual segregation screen as an overlay or navigate to it
          // For now, we'll assume it pushes a new route or shows a dialog.
          // Since we are in the build method, we should schedule the navigation.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const ManualSegregationScreen()));
          });
        }
        return const SizedBox.shrink();
      },
    );
  }
}
