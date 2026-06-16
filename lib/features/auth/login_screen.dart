import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/navigation/app_page_routes.dart';
import '../../core/services/google_auth_service.dart';
import '../../core/theme/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/scale_on_press.dart';

/// Shown after [SplashScreen] when no Firebase user is signed in.
///
/// Supports Google Sign-In and email/password ([FirebaseAuth]).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;
  bool _registerMode = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _goToMain() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      AppPageRoutes.fade<void>(
        const MainShell(),
        duration: const Duration(milliseconds: 520),
      ),
    );
  }

  Future<void> _onGoogleSignIn() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final cred = await GoogleAuthService.instance.signInWithGoogle();
      if (!mounted) return;

      if (cred == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.authCancelled)),
        );
        return;
      }

      _goToMain();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final msg = e.message?.isNotEmpty == true ? e.message! : e.code;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authSignInFailed(msg))),
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      final isNetwork = e.code == 'network_error';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isNetwork
                ? l10n.authNetworkError
                : l10n.authSignInFailed(e.message ?? e.code),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authSignInFailed(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onEmailAuth() async {
    final l10n = AppLocalizations.of(context)!;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    try {
      if (_registerMode) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
      if (!mounted) return;
      _goToMain();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final msg = e.message?.isNotEmpty == true ? e.message! : e.code;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authSignInFailed(msg))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authSignInFailed(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.brandMint.withValues(alpha: 0.75),
              AppColors.splashSkyTop,
              theme.colorScheme.surface,
            ],
            stops: const [0.0, 0.35, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg + 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xl),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface
                                  .withValues(alpha: 0.92),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.18),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.local_drink_rounded,
                              size: 56,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          l10n.loginTitle,
                          textAlign: TextAlign.center,
                          style:
                              theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.loginSubtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                decoration: InputDecoration(
                                  labelText: l10n.authEmailHint,
                                  filled: true,
                                ),
                                validator: (v) {
                                  final s = v?.trim() ?? '';
                                  if (s.isEmpty) return 'Required';
                                  if (!s.contains('@')) return 'Enter a valid email';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: true,
                                autofillHints: _registerMode
                                    ? const [AutofillHints.newPassword]
                                    : const [AutofillHints.password],
                                decoration: InputDecoration(
                                  labelText: l10n.authPasswordHint,
                                  filled: true,
                                ),
                                validator: (v) {
                                  final s = v ?? '';
                                  if (s.isEmpty) return 'Required';
                                  if (s.length < 6) {
                                    return 'At least 6 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              ScaleOnPress(
                                child: FilledButton(
                                  onPressed: _busy ? null : _onEmailAuth,
                                  child: _busy
                                      ? SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color:
                                                theme.colorScheme.onPrimary,
                                          ),
                                        )
                                      : Text(
                                          _registerMode
                                              ? l10n.authCreateAccount
                                              : l10n.authSignInWithEmail,
                                        ),
                                ),
                              ),
                              TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => setState(
                                          () => _registerMode = !_registerMode,
                                        ),
                                child: Text(
                                  _registerMode
                                      ? l10n.authHaveAccount
                                      : l10n.authNeedAccount,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(child: Divider(color: theme.dividerColor)),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'OR',
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                            Expanded(child: Divider(color: theme.dividerColor)),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ScaleOnPress(
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _onGoogleSignIn,
                            icon: _busy
                                ? SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: theme.colorScheme.onPrimary,
                                    ),
                                  )
                                : const Icon(Icons.login_rounded),
                            label: Text(l10n.signInWithGoogle),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              backgroundColor: theme.colorScheme.secondary,
                              foregroundColor:
                                  theme.colorScheme.onSecondary,
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.sm,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                      ],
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
}
