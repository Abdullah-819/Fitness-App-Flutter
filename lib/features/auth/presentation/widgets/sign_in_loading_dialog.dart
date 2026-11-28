import 'package:flutter/material.dart';


import '../../../../core/widgets/pacman_loader.dart';

/// Modal loading dialog matching 18_Light_sign in loading.png.
class SignInLoadingDialog extends StatelessWidget {
  final String message;

  const SignInLoadingDialog({super.key, this.message = 'Signing in...'});

  /// Static helper to display the dialog
  static Future<void> show(
    BuildContext context, {
    String message = 'Signing in...',
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => SignInLoadingDialog(message: message),
    );
  }

  /// Static helper to dismiss the dialog
  static void hide(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Center(
        // No card: the loader floats over the dimmed screen.
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const PacmanLoader(size: 44),
              const SizedBox(height: 20),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  decoration: TextDecoration.none,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
