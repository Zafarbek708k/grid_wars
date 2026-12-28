import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/feature/settings/domain/entities/version_info_entity.dart';
import 'package:grid_wars/feature/settings/domain/services/app_update_policy.dart';
import 'package:grid_wars/feature/settings/domain/services/app_package_version.dart';
import 'package:grid_wars/feature/settings/presentation/blocs/app_config_bloc/app_config_bloc.dart';
import 'package:grid_wars/feature/settings/presentation/widgets/app_update_sheet.dart';

class AppUpdateGate extends StatefulWidget {
  static bool requiredUpdateVisible = false;

  const AppUpdateGate({
    super.key,
    required this.child,
    required this.navigatorKey,
  });

  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  State<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends State<AppUpdateGate> {
  String? _currentVersion;
  VersionInfoEntity? _requiredVersion;
  String? _dismissedOptionalVersion;
  bool _sheetShowing = false;
  int _navigatorRetries = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCurrentVersion());
  }

  Future<void> _loadCurrentVersion() async {
    try {
      final version = await AppPackageVersion.get();
      if (!mounted) return;
      _currentVersion = version;
      if (kDebugMode) debugPrint('[AppUpdate] Installed app version: $version');
      final config = context.read<AppConfigBloc>().state.appVersion;
      final platformVersion = _forCurrentPlatform(config.android, config.ios);
      if (platformVersion != null) _consider(platformVersion);
    } catch (_) {
      // If native package metadata is unavailable, keep the app usable.
    }
  }

  VersionInfoEntity? _forCurrentPlatform(
    VersionInfoEntity android,
    VersionInfoEntity ios,
  ) {
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => null,
    };
  }

  void _onConfigChanged(AppConfigState state) {
    final platformVersion = _forCurrentPlatform(
      state.appVersion.android,
      state.appVersion.ios,
    );
    if (platformVersion != null) _consider(platformVersion);
  }

  void _consider(VersionInfoEntity remoteVersion) {
    final currentVersion = _currentVersion;
    if (!mounted || currentVersion == null) return;

    final requirement = AppUpdatePolicy.evaluate(
      currentVersion: currentVersion,
      remoteVersion: remoteVersion,
    );
    if (kDebugMode) {
      debugPrint(
        '[AppUpdate] current=$currentVersion, latest=${remoteVersion.lastVersion}, '
        'minimum=${remoteVersion.minRequiredVersion}, result=$requirement',
      );
    }
    if (requirement == AppUpdateRequirement.required) {
      AppUpdateGate.requiredUpdateVisible = true;
      if (_requiredVersion != remoteVersion) {
        setState(() => _requiredVersion = remoteVersion);
      }
      return;
    }
    AppUpdateGate.requiredUpdateVisible = false;
    if (_requiredVersion != null) {
      setState(() => _requiredVersion = null);
    }
    if (requirement == AppUpdateRequirement.none) return;
    if (_sheetShowing) return;
    if (requirement == AppUpdateRequirement.optional &&
        _dismissedOptionalVersion == remoteVersion.lastVersion) {
      return;
    }

    _sheetShowing = true;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_showSheet(remoteVersion, requirement)),
    );
  }

  Future<void> _showSheet(
    VersionInfoEntity version,
    AppUpdateRequirement requirement,
  ) async {
    final navigator = widget.navigatorKey.currentState;
    final context = widget.navigatorKey.currentContext;
    if (!mounted || navigator == null || context == null) {
      _sheetShowing = false;
      if (mounted && _navigatorRetries < 5) {
        _navigatorRetries++;
        Future<void>.delayed(const Duration(milliseconds: 150), () {
          if (mounted) _consider(version);
        });
      }
      return;
    }
    _navigatorRetries = 0;

    try {
      await showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        isDismissible: requirement != AppUpdateRequirement.required,
        enableDrag: requirement != AppUpdateRequirement.required,
        backgroundColor: Colors.transparent,
        builder: (_) =>
            AppUpdateSheet(version: version, requirement: requirement),
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[AppUpdate] Could not show update sheet: $error');
      }
    } finally {
      if (mounted) {
        if (requirement == AppUpdateRequirement.optional) {
          _dismissedOptionalVersion = version.lastVersion;
        }
        _sheetShowing = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final requiredVersion = _requiredVersion;
    return PopScope(
      canPop: requiredVersion == null,
      child: BlocListener<AppConfigBloc, AppConfigState>(
        listenWhen: (previous, current) =>
            previous.appVersion != current.appVersion,
        listener: (_, state) => _onConfigChanged(state),
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            if (requiredVersion != null) ...[
              const ModalBarrier(dismissible: false, color: Color(0xFF080F1F)),
              Align(
                alignment: Alignment.bottomCenter,
                child: AppUpdateSheet(
                  version: requiredVersion,
                  requirement: AppUpdateRequirement.required,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
