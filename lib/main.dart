import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/screens/intro_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
 // Ensures the Flutter engine's binding between the Dart runtime and the underlying native platform (Android/iOS)
 // is fully initialized before any asynchronous or platform services (such as SQLite native calls, sensor channels, or asset loading) run.
  
  runApp(const ProviderScope(child: BeforeIftarApp()));//runApp(...) mounts the root widget to the device screen.
                                                      // ProviderScope is Riverpod's root container. It creates and stores the state of
                                                      // all providers in your application (like gameProvider).
                                                      // Any widget tree using Riverpod must be wrapped inside ProviderScope.
                                                      // child: BeforeIftarApp() passes your root application widget into this scope.
}
// Root Application Widget
class BeforeIftarApp extends StatelessWidget {
  const BeforeIftarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Before Iftar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const IntroScreen(), // Sets the initial screen of the app to IntroScreen when the app launches.
    );
  }
}