import 'dart:async' show TimeoutException;
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trip_planner/core/l10n/l10n.dart';
import 'package:trip_planner/features/auth/providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isLoading = false;
  bool _isCancelling = false;

  /// Only desktop signs in through a browser the user can walk away from, so
  /// only there does a cancel button have anything to stop.
  bool get _isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isLoading = true;
      _isCancelling = false;
    });

    try {
      // The logic layer will throw an exception if anything goes wrong.
      await ref.read(authControllerProvider.notifier).signInWithGoogle();

      // If we reach here, Firebase Auth has succeeded.
      // We DO NOT need to call Navigator or context.go() here!
      // Our app_router.dart is listening to authStateChangesProvider and
      // will automatically redirect the user to '/' instantly.
    } catch (e) {
      if (e is AuthCancelledException) {
        // User cancelled sign-in intentionally; do not show error snackbar
        return;
      }
      // Catch the thrown error and display it cleanly on the UI
      if (mounted) {
        final l10n = context.l10n;
        final message = e is AuthConfigurationException
            ? e.message
            : e is TimeoutException
                ? l10n.authSignInTimedOut
                : l10n.authSignInFailed(e.toString());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isCancelling = false;
        });
      }
    }
  }

  Future<void> _handleCancelSignIn() async {
    if (_isCancelling) return;
    setState(() => _isCancelling = true);

    try {
      await ref.read(authControllerProvider.notifier).cancelSignIn();
    } catch (_) {
      // Ignore cancellation errors
    } finally {
      if (mounted) {
        setState(() {
          _isCancelling = false;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4CA1AF), Color(0xFF2C3E50)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.travel_explore_rounded,
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      l10n.appTitle,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.authTagline,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(flex: 2),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleGoogleSignIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black87,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.blue,
                                  ),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.g_mobiledata,
                                    size: 36,
                                    color: Colors.blue,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      l10n.authSignInWithGoogle,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    if (_isLoading) ...[
                      const SizedBox(height: 16),
                      Text(
                        _isDesktop
                            ? l10n.authWaitingBrowserSignIn
                            : l10n.authSigningInDots,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                      if (_isDesktop) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: _isCancelling ? null : _handleCancelSignIn,
                          icon: _isCancelling
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white70,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Colors.white,
                                ),
                          label: Text(
                            _isCancelling
                                ? l10n.authCancelling
                                : l10n.authCancelSignIn,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ],
                    if (!_isLoading && _isDesktop && !isDesktopAuthAvailable) ...[
                      const SizedBox(height: 16),
                      Text(
                        l10n.authDesktopPreviewNotice,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
