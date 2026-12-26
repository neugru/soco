import 'package:material_ui/material_ui.dart';

/// Entry point for the Soco application.
void main() {
  runApp(const SocoBootstrapApp());
}

/// Minimal bootstrap root widget replaced in Phase 2 with the router shell.
class SocoBootstrapApp extends StatelessWidget {
  /// Creates the bootstrap application widget.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Soco',
      home: Scaffold(body: Center(child: Text('Soco'))),
    );
  }
}
