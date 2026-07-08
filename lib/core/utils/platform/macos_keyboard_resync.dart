import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Re-sincroniza [HardwareKeyboard] en macOS al iniciar y al recuperar foco.
///
/// Mitiga desincronización del framework en escritorio (p. ej. flutter#125975).
class MacosKeyboardResyncScope extends StatefulWidget {
  const MacosKeyboardResyncScope({super.key, required this.child});

  final Widget child;

  @override
  State<MacosKeyboardResyncScope> createState() => _MacosKeyboardResyncScopeState();
}

class _MacosKeyboardResyncScopeState extends State<MacosKeyboardResyncScope>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_resync());
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_resync()));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_resync());
    }
  }

  Future<void> _resync() async {
    await HardwareKeyboard.instance.syncKeyboardState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
