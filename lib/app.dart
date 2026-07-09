import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:get_slip_mobile_application/core/constants/app_strings.dart';
import 'package:get_slip_mobile_application/core/theme/app_theme.dart';
import 'package:get_slip_mobile_application/providers/app_provider.dart';
import 'package:get_slip_mobile_application/router/app_router.dart';
import 'package:get_slip_mobile_application/services/local_storage_service.dart';

class GetSlipApp extends StatefulWidget {
  const GetSlipApp({super.key});

  @override
  State<GetSlipApp> createState() => _GetSlipAppState();
}

class _GetSlipAppState extends State<GetSlipApp> {
  late final AppProvider _appProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _appProvider = AppProvider(storage: LocalStorageService());
    _router = createRouter(_appProvider);
    _appProvider.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _appProvider,
      child: MaterialApp.router(
        title: AppStrings.appName,
        theme: AppTheme.light,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
