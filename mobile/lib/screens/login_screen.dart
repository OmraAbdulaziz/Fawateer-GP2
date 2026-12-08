import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../l10n/app_localizations.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../utils/error_messages.dart';
import '../utils/validators.dart';
import '../widgets/app_logo.dart';
import '../widgets/language_button.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final appState = context.read<AppState>();

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await appState.login(_emailController.text.trim(), _passwordController.text);
      // Success: StartScreen moves to the next screen by itself.
    } catch (e) {
      if (!mounted) return;
      setState(() {
        // On the login screen, 401 means a wrong email or password.
        _error = (e is ApiException && e.statusCode == 401) ? t.errorWrongLogin : errorMessage(e, t);
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    // Light status-bar icons, so the clock and battery show on the navy.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.navy,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(8, 8, 8, 0),
                          child: LanguageButton(color: AppColors.mint),
                        ),
                      ),
                      Expanded(child: _Brand(tagline: t.tagline)),
                      Container(
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    TextFormField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      decoration: InputDecoration(
                                        labelText: t.email,
                                        prefixIcon: const Icon(Icons.mail_outline),
                                      ),
                                      validator: (value) => validateEmail(value, t),
                                    ),
                                    const SizedBox(height: 14),
                                    TextFormField(
                                      controller: _passwordController,
                                      obscureText: _hidePassword,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _login(),
                                      decoration: InputDecoration(
                                        labelText: t.password,
                                        prefixIcon: const Icon(Icons.lock_outline),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                          ),
                                          onPressed: () => setState(() => _hidePassword = !_hidePassword),
                                        ),
                                      ),
                                      validator: (value) => validateRequired(value, t),
                                    ),
                                  ],
                                ),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 14),
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: AppColors.error),
                                ),
                              ],
                              const SizedBox(height: 22),
                              FilledButton(
                                onPressed: _loading ? null : _login,
                                child: _loading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                      )
                                    : Text(t.login),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(t.noAccount, style: const TextStyle(color: AppColors.textMuted)),
                                  TextButton(
                                    onPressed: () => Navigator.of(
                                      context,
                                    ).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                                    child: Text(t.createAccount),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.tagline});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const LogoMark(size: 132, withTile: false),
          const SizedBox(height: 4),
          const Text(
            'فواتير',
            textDirection: TextDirection.rtl,
            style: TextStyle(fontSize: 46, height: 1.15, fontWeight: FontWeight.w700, color: AppColors.mint),
          ),
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(4)),
            child: const Text(
              'FAWATEER',
              textDirection: TextDirection.ltr,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: AppColors.navy),
            ),
          ),
          const SizedBox(height: 18),
          Text(tagline, style: const TextStyle(fontSize: 16, color: AppColors.mintOnNavy)),
        ],
      ),
    );
  }
}
