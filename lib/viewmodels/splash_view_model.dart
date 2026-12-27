import 'package:flutter/foundation.dart';

/// ViewModel for the splash screen.
///
/// Owns the startup delay and hands navigation back through [onFinished].
class SplashViewModel extends ChangeNotifier {
  SplashViewModel({
    this.onFinished,
    this.duration = const Duration(seconds: 2),
  });

  final VoidCallback? onFinished;
  final Duration duration;

  bool _started = false;
  bool _disposed = false;

  void start() {
    if (_started || _disposed) return;
    _started = true;
    Future<void>.delayed(duration, () {
      if (_disposed) return;
      onFinished?.call();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
