import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ch15/data/result.dart';
import '../../ch16/api_exception.dart';
import '../data/auth_controller.dart';
import '../data/inspection_repository.dart';
import '../l10n/sitecheck_localizations.dart';

/// Email and password. On success the router, which listens to
/// [AuthController], moves to the inspections on its own.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  // #docregion sign-in
  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) return;
    final t = SiteCheckLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await context.read<AuthController>().signIn(
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = switch (result) {
        Ok() => null,
        Err(error: HttpStatusException(statusCode: 401)) => t.wrongPassword,
        Err(error: final ApiException e) when isOffline(e) => t.offlineError,
        Err() => t.loadFailed,
      };
    });
  }
  // #enddocregion sign-in

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = SiteCheckLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _form,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.fact_check_outlined,
                        size: 56,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        t.signInTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _email,
                        decoration: InputDecoration(labelText: t.email),
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                        validator: (v) => v != null && v.contains('@')
                            ? null
                            : t.emailInvalid,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        decoration: InputDecoration(labelText: t.password),
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => _signIn(),
                        validator: (v) =>
                            v == null || v.isEmpty ? t.passwordEmpty : null,
                      ),
                      if (_error case final error?)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            error,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _busy ? null : _signIn,
                        child: Text(t.signIn),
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
