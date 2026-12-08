import 'package:flutter/material.dart';
import 'screens.dart';
import 'store.dart';
import 'theme.dart';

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
        theme: buildTheme(),
        home: Shell(s),
      );
}
