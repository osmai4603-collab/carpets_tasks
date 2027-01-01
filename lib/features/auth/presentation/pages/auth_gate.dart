import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_prefs.dart';
import '../../../../core/utils/prefs_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/auth_local_service.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.child,
    this.idleTimeout,
    this.settingsListenable,
  });

  final Widget child;
  final Duration? idleTimeout;
  final Listenable? settingsListenable;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> with WidgetsBindingObserver {
  final _auth = const AuthLocalService();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _authenticated = false;
  bool _wasBackgrounded = false;
  Timer? _idleTimer;

  static const _settingsKey = 'app_settings';
  static const _defaultIdleTimeout = Duration(minutes: 5);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.settingsListenable?.addListener(_handleSettingsChanged);
  }

  @override
  void didUpdateWidget(covariant AuthGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settingsListenable != widget.settingsListenable) {
      oldWidget.settingsListenable?.removeListener(_handleSettingsChanged);
      widget.settingsListenable?.addListener(_handleSettingsChanged);
    }
  }

  @override
  void dispose() {
    widget.settingsListenable?.removeListener(_handleSettingsChanged);
    WidgetsBinding.instance.removeObserver(this);
    _idleTimer?.cancel();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _handleSettingsChanged() {
    if (_authenticated) {
      _scheduleIdleLock();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wasBackgrounded = true;
      _idleTimer?.cancel();
      return;
    }

    if (state != AppLifecycleState.resumed || !_wasBackgrounded) {
      return;
    }

    _wasBackgrounded = false;
    if (_authenticated && _isAutoLockEnabled) {
      _lock();
    } else {
      _scheduleIdleLock();
    }
  }

  bool get _isAutoLockEnabled {
    final settings = PrefsService.getString(_settingsKey);
    if (settings == null) {
      return false;
    }

    try {
      final decoded = jsonDecode(settings);
      if (decoded is! Map<String, dynamic>) {
        return true;
      }
      return decoded['isAutoLockEnabled'] as bool? ?? false;
    } on FormatException {
      return true;
    } on TypeError {
      return true;
    }
  }

  Duration get _effectiveIdleTimeout {
    if (widget.idleTimeout case final timeout?) {
      return timeout;
    }
    final configuredMinutes = PrefsService.getInt(AppPrefs.autoLockDuration);
    if (configuredMinutes == null || configuredMinutes <= 0) {
      return _defaultIdleTimeout;
    }
    return Duration(minutes: configuredMinutes);
  }

  void _scheduleIdleLock() {
    _idleTimer?.cancel();
    if (!_authenticated) {
      return;
    }
    _idleTimer = Timer(_effectiveIdleTimeout, _handleIdleTimeout);
  }

  void _handleIdleTimeout() {
    if (!_authenticated) {
      return;
    }
    if (_isAutoLockEnabled) {
      _lock();
    } else {
      _scheduleIdleLock();
    }
  }

  void _lock() {
    if (!_authenticated || !mounted) {
      return;
    }
    _idleTimer?.cancel();
    _passwordController.clear();
    _confirmController.clear();
    setState(() => _authenticated = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_authenticated) {
      return Focus(
        canRequestFocus: false,
        onKeyEvent: (_, _) {
          _scheduleIdleLock();
          return KeyEventResult.ignored;
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _scheduleIdleLock(),
          child: widget.child,
        ),
      );
    }

    final hasPassword = _auth.hasPassword;
    final localization = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          hasPassword
              ? localization.appLockTitle
              : localization.setAppPasswordTitle,
        ),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: hasPassword
                        ? localization.passwordLabel
                        : localization.newPassword,
                  ),
                  onSubmitted: (_) => hasPassword ? _login() : _setup(),
                ),
                if (!hasPassword) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _confirmController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: localization.confirmPassword,
                    ),
                    onSubmitted: (_) => _setup(),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: hasPassword ? _login : _setup,
                    child: Text(
                      hasPassword
                          ? localization.unlockButton
                          : localization.savePasswordButton,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _setup() async {
    final localization = AppLocalizations.of(context);
    if (_passwordController.text.isEmpty ||
        _passwordController.text != _confirmController.text) {
      _showMessage(localization.passwordsMustMatchError);
      return;
    }
    try {
      if (!await _auth.setupPassword(_passwordController.text)) {
        _showMessage(localization.appPasswordSaveError);
        return;
      }
      if (!mounted) {
        return;
      }
      _passwordController.clear();
      _confirmController.clear();
      setState(() => _authenticated = true);
      _scheduleIdleLock();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'app authentication',
          context: ErrorDescription('while setting the app password'),
        ),
      );
      _showMessage(localization.appPasswordSaveError);
    }
  }

  void _login() {
    try {
      final authenticated = _auth.verifyPassword(_passwordController.text);
      _passwordController.clear();
      if (!authenticated) {
        _showMessage(AppLocalizations.of(context).incorrectPasswordError);
        return;
      }
      setState(() => _authenticated = true);
      _scheduleIdleLock();
    } catch (error, stackTrace) {
      _passwordController.clear();
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'app authentication',
          context: ErrorDescription('while verifying the app password'),
        ),
      );
      _showMessage(AppLocalizations.of(context).appPasswordVerifyError);
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
