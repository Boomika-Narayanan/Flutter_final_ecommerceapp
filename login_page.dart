import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_language.dart';
import '../admin/admin_data.dart';

enum _AuthMode { login, signup }

enum _UserRole { user, admin }

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  _AuthMode _authMode = _AuthMode.login;
  _UserRole _role = _UserRole.user;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final language = ref.read(appLanguageProvider);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final email = _emailController.text.trim();
    final name = (_authMode == _AuthMode.signup
            ? _nameController.text.trim()
            : _emailController.text.split('@').first)
        .trim();
    final role =
        _role == _UserRole.admin ? AppUserRole.admin : AppUserRole.user;
    final user = ref.read(usersProvider.notifier).upsertFromLogin(
          name: name.isEmpty ? 'Customer' : name,
          email: email,
          role: role,
        );
    ref.read(currentUserProvider.notifier).state = user;

    if (_authMode == _AuthMode.signup) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppTranslations.t(language, 'signup_success'))),
      );
    }

    if (_role == _UserRole.admin) {
      context.go('/admin');
      return;
    }

    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSignup = _authMode == _AuthMode.signup;
    final language = ref.watch(appLanguageProvider);
    final languageController = ref.read(appLanguageProvider.notifier);
    String tr(String key) => AppTranslations.t(language, key);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFDEBD0), Color(0xFFE8F8F5), Color(0xFFD6EAF8)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Card(
                  elevation: 10,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _BrandLogosRow(),
                          const SizedBox(height: 16),
                          Text(
                            'ShopSphere',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr('discover_products'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<AppLanguage>(
                            initialValue: language,
                            decoration: InputDecoration(
                              labelText: tr('language'),
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.language),
                            ),
                            items: AppLanguage.values
                                .map(
                                  (lang) => DropdownMenuItem<AppLanguage>(
                                    value: lang,
                                    child: Text(lang.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                languageController.setLanguage(value);
                              }
                            },
                          ),
                          const SizedBox(height: 20),
                          SegmentedButton<_AuthMode>(
                            segments: [
                              ButtonSegment(
                                value: _AuthMode.login,
                                label: Text(tr('login')),
                                icon: Icon(Icons.login),
                              ),
                              ButtonSegment(
                                value: _AuthMode.signup,
                                label: Text(tr('sign_up')),
                                icon: Icon(Icons.person_add),
                              ),
                            ],
                            selected: {_authMode},
                            onSelectionChanged: (selection) {
                              setState(() => _authMode = selection.first);
                            },
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: [
                              ChoiceChip(
                                label: Text(tr('user')),
                                avatar: const Icon(Icons.person_outline),
                                selected: _role == _UserRole.user,
                                onSelected: (_) {
                                  setState(() => _role = _UserRole.user);
                                },
                              ),
                              ChoiceChip(
                                label: Text(tr('admin')),
                                avatar: const Icon(Icons.admin_panel_settings),
                                selected: _role == _UserRole.admin,
                                onSelected: (_) {
                                  setState(() => _role = _UserRole.admin);
                                },
                              ),
                            ],
                          ),
                          if (isSignup) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                labelText: tr('full_name'),
                                prefixIcon: Icon(Icons.badge_outlined),
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return tr('enter_name');
                                }
                                return null;
                              },
                            ),
                          ],
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: tr('email'),
                              prefixIcon: Icon(Icons.email_outlined),
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              if (email.isEmpty || !email.contains('@')) {
                                return tr('valid_email');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: tr('password'),
                              prefixIcon: Icon(Icons.lock_outline),
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if ((value ?? '').length < 6) {
                                return tr('password_min');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: _submit,
                            icon: Icon(
                              isSignup ? Icons.person_add_alt_1 : Icons.login,
                            ),
                            label: Text(
                              isSignup ? tr('create_account') : tr('login'),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isSignup
                                ? tr('already_have_account')
                                : tr('new_here'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.black54,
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
        ),
      ),
    );
  }
}

class _BrandLogosRow extends StatelessWidget {
  const _BrandLogosRow();

  static const _logoUrls = [
    'https://img.icons8.com/color/96/shopping-bag.png',
    'https://img.icons8.com/color/96/online-store.png',
    'https://img.icons8.com/color/96/shipped.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _logoUrls
          .map(
            (url) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.storefront,
                          color: Colors.blueGrey);
                    },
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
