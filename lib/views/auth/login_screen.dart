import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../models/user_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final AuthenticationViewModel viewModel = context
        .read<AuthenticationViewModel>();
    final UserModel? user = await viewModel.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) {
      return;
    }

    if (user != null) {
      Navigator.of(
        context,
      ).pushReplacementNamed(AppRoutes.dashboardFor(user.role));
      return;
    }

    final String? message = viewModel.errorMessage;
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _showForgotPasswordMessage() {
    final String email = _emailController.text.trim();
    final String message = email.isEmpty
        ? 'Enter your email address first, then we will help you reset your password.'
        : 'Password reset instructions would be sent to $email when authentication is connected.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isWide = MediaQuery.sizeOf(context).width >= 720;

    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                colors.primary.withValues(alpha: 0.13),
                colors.surface,
                const Color(0xFFF3F0FF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Card(
                  elevation: 8,
                  shadowColor: colors.primary.withValues(alpha: 0.14),
                  child: Padding(
                    padding: EdgeInsets.all(isWide ? 40 : 28),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Align(
                            alignment: Alignment.center,
                            child: Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: <Color>[
                                    colors.primary,
                                    const Color(0xFF6C5CE7),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: colors.primary.withValues(
                                      alpha: 0.24,
                                    ),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.school_rounded,
                                color: colors.onPrimary,
                                size: 42,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'College Management System',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Sign in to access your campus workspace.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 32),
                          AppTextField(
                            controller: _emailController,
                            label: 'Email',
                            hint: 'name@college.edu',
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icons.email_outlined,
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            controller: _passwordController,
                            label: 'Password',
                            hint: 'Enter your password',
                            keyboardType: TextInputType.visiblePassword,
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: !_isPasswordVisible,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _signIn(),
                            suffixIcon: IconButton(
                              tooltip: _isPasswordVisible
                                  ? 'Hide password'
                                  : 'Show password',
                              onPressed: () {
                                setState(
                                  () =>
                                      _isPasswordVisible = !_isPasswordVisible,
                                );
                              },
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Consumer<AuthenticationViewModel>(
                            builder:
                                (
                                  BuildContext context,
                                  AuthenticationViewModel viewModel,
                                  _,
                                ) {
                                  return DropdownButtonFormField<UserRole>(
                                    initialValue: viewModel.selectedRole,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Sign in as',
                                      prefixIcon: Icon(Icons.badge_outlined),
                                    ),
                                    items: UserRole.values
                                        .map(
                                          (UserRole role) =>
                                              DropdownMenuItem<UserRole>(
                                                value: role,
                                                child: Text(role.label),
                                              ),
                                        )
                                        .toList(),
                                    onChanged: viewModel.isLoading
                                        ? null
                                        : viewModel.selectRole,
                                  );
                                },
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _showForgotPasswordMessage,
                              child: const Text('Forgot password?'),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Consumer<AuthenticationViewModel>(
                            builder:
                                (
                                  BuildContext context,
                                  AuthenticationViewModel viewModel,
                                  _,
                                ) {
                                  return AppButton(
                                    label: 'Log in',
                                    isLoading: viewModel.isLoading,
                                    onPressed: _signIn,
                                  );
                                },
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Demo mode: use any valid email and a password of at least 6 characters.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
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
