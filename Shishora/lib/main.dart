import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';
import 'package:shishora/ui/features/shell/shishora_shell.dart';
import 'package:shishora/ui/view_models/shishora_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShishoraApp());
}

/// Root widget for the Shishora missing-child reunion application.
class ShishoraApp extends StatefulWidget {
  const ShishoraApp({super.key, this.controller});

  final ShishoraController? controller;

  @override
  State<ShishoraApp> createState() => _ShishoraAppState();
}

class _ShishoraAppState extends State<ShishoraApp> {
  late final ShishoraController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ShishoraController();
    unawaited(_controller.initialize());
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shishora — Safe Reunion Network',
      debugShowCheckedModeBanner: false,
      theme: ShishoraTheme.buildDarkTheme(),
      home: ShishoraShell(controller: _controller),
    );
  }
}
