import 'package:flutter/material.dart';
import 'package:login_signup/services/auth_service.dart';
import 'package:login_signup/widgets/custom_text_field.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _isLoading = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _showEmailConfirmationDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          title: const Text(
            'Check your email',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Please confirm your email to get logged in. We sent a confirmation link to your inbox.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFF7C5CBF)),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isLoading = true);
    try {
      final String email = _emailController.text.trim();
      final String password = _passwordController.text;
      if (_isLogin) {
        await _authService.signIn(email, password);
        if (!mounted) return;
        Navigator.pushReplacementNamed(
          context,
          '/home',
        );
      } else {
        final SignUpResult result =
            await _authService.signUp(email, password);
        if (!mounted) return;
        if (result == SignUpResult.emailConfirmationRequired) {
          _passwordController.clear();
          setState(() => _isLogin = true);
          await _showEmailConfirmationDialog();
          return;
        }
        Navigator.pushReplacementNamed(
          context,
          '/home',
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red.shade800,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              const Text(
                'My First Flutter App',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() => _isLogin = true);
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(
                        color: _isLogin
                            ? const Color(0xFF7C5CBF)
                            : Colors.white54,
                        fontWeight:
                            _isLogin ? FontWeight.bold : FontWeight.normal,
                        decoration: _isLogin
                            ? TextDecoration.underline
                            : TextDecoration.none,
                        decorationColor: const Color(0xFF7C5CBF),
                      ),
                    ),
                  ),
                  const Text(
                    '|',
                    style: TextStyle(color: Colors.white38),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _isLogin = false);
                    },
                    child: Text(
                      'Sign Up',
                      style: TextStyle(
                        color: !_isLogin
                            ? const Color(0xFF7C5CBF)
                            : Colors.white54,
                        fontWeight:
                            !_isLogin ? FontWeight.bold : FontWeight.normal,
                        decoration: !_isLogin
                            ? TextDecoration.underline
                            : TextDecoration.none,
                        decorationColor: const Color(0xFF7C5CBF),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    CustomTextField(
                      label: 'Email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Password',
                      controller: _passwordController,
                      isPassword: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C5CBF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(_isLogin ? 'Login' : 'Sign Up'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
