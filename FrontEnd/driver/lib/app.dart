import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'features/driver/state/driver_app_controller.dart';
import 'features/driver/state/driver_scope.dart';
import 'core/theme/app_theme.dart';

class DriverApp extends StatefulWidget {
  const DriverApp({
    super.key,
    this.initialLocation,
    this.controller,
    this.startAuthenticated = false,
  });

  final String? initialLocation;
  final DriverAppController? controller;
  final bool startAuthenticated;

  @override
  State<DriverApp> createState() => _DriverAppState();
}

class _DriverAppState extends State<DriverApp> {
  late final bool _ownsController = widget.controller == null;
  late final DriverAppController _controller =
      widget.controller ?? DriverAppController();
  late final GoRouter _router = widget.initialLocation != null
      ? createDriverRouter(
          controller: _controller,
          initialLocation: widget.initialLocation!,
        )
      : createDriverRouter(controller: _controller);

  @override
  void initState() {
    super.initState();
    if (widget.startAuthenticated && !_controller.isAuthenticated) {
      _controller.loginDemo(name: DriverAppController.demoName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DriverScope(
      notifier: _controller,
      child: MaterialApp.router(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }
}
