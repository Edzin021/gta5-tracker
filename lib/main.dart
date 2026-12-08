import 'package:flutter/material.dart';
import 'screens.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(App(await Store.load()));
}

class App extends StatelessWidget {
  final Store s;
  const App(this.s, {super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'GTA V Enhanced — Platinum Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0E0E0E),
          colorScheme: ColorScheme.fromSeed(
              seedColor: kGold, brightness: Brightness.dark, secondary: kGreen),
        ),
        home: Shell(s),
      );
}
