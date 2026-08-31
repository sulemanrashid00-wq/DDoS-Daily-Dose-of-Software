import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../services/auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/glow_button.dart';
import '../../models/user.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _loginAsGuest() async {
    setState(() => _isLoading = true);
    await AuthService.saveToken('guest_token_12345');
    await AuthService.saveUser(const User(
      id: 'guest',
      name: 'Guest Hacker',
      email: 'guest@ddos.app',
      role: 'GUEST',
    ));
    if (mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await AuthService.login(
          _emailController.text.trim(),
          _passwordController.text,
        );
        if (mounted) Navigator.pushReplacementNamed(context, '/home');
      } on DioException catch (e) {
        debugPrint('LOGIN ERROR DETAILS: ${e.toString()}');
        debugPrint('Status Code: ${e.response?.statusCode}');
        debugPrint('Response Data: ${e.response?.data}');
        if (mounted) _showErrorSnackBar(_extractDioError(e), isConnectionError: e.type == DioExceptionType.connectionError);
      } catch (e) {
        debugPrint('LOGIN ERROR DETAILS: ${e.toString()}');
        if (mounted) _showErrorSnackBar(e.toString());
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  String _extractDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'Connection timed out. Please check your network.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Cannot reach the server. Check your network or server status.';
    }
    
    String errorMessage = 'Login failed. Please check details.';
    if (e.response?.data is Map && e.response?.data['message'] != null) {
      errorMessage = e.response?.data['message'];
    } else if (e.response?.data is Map && e.response?.data['error'] != null) {
      errorMessage = e.response?.data['error'];
    } else if (e.message != null && e.message!.isNotEmpty) {
      errorMessage = e.message!;
    }
    return errorMessage;
  }

  void _showErrorSnackBar(String message, {bool isConnectionError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppTextStyles.body.copyWith(color: Colors.white)),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        action: isConnectionError
            ? SnackBarAction(
                label: 'DEMO MODE',
                textColor: Colors.white,
                onPressed: _loginAsGuest,
              )
            : null,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary.withValues(alpha: 0.5)),
      filled: true,
      fillColor: Colors.black.withValues(alpha: 0.3),
      prefixIcon: Icon(icon, color: AppColors.electricCyan),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.neonAmber, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Ambient Glow
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.cyberViolet.withValues(alpha: 0.15),
                boxShadow: [
                  BoxShadow(color: AppColors.cyberViolet.withValues(alpha: 0.15), blurRadius: 100, spreadRadius: 50)
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.neonAmber.withValues(alpha: 0.1),
                boxShadow: [
                  BoxShadow(color: AppColors.neonAmber.withValues(alpha: 0.1), blurRadius: 100, spreadRadius: 50)
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: GlassCard(
                    padding: const EdgeInsets.all(32.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Image.asset(
                              'assets/logo.png',
                              height: 80,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'SYSTEM LOGIN',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.heading1.copyWith(
                              color: AppColors.textPrimary,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Authenticate to access your learning modules.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body,
                          ),
                          const SizedBox(height: 32),
                          
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            enabled: !_isLoading,
                            style: AppTextStyles.bodyStrong,
                            decoration: _buildInputDecoration('Email Address', Icons.email_outlined),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Required';
                              if (!value.contains('@') || !value.contains('.')) return 'Invalid email format';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            enabled: !_isLoading,
                            style: AppTextStyles.bodyStrong,
                            decoration: _buildInputDecoration(
                              'Password',
                              Icons.lock_outline,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Required';
                              if (value.length < 8) return 'Min 8 characters';
                              return null;
                            },
                          ),
                          
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _isLoading ? null : () {},
                              child: Text(
                                'Forgot Password?',
                                style: AppTextStyles.caption.copyWith(color: AppColors.electricCyan),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          GlowButton(
                            text: 'INITIALIZE',
                            isLoading: _isLoading,
                            onPressed: _login,
                          ),
                          const SizedBox(height: 16),
                          
                          OutlinedButton(
                            onPressed: _isLoading ? null : _loginAsGuest,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.electricCyan,
                              side: const BorderSide(color: AppColors.electricCyan, width: 1.5),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Text(
                              'GUEST MODE / DEMO',
                              style: AppTextStyles.bodyStrong.copyWith(letterSpacing: 1.5),
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Unregistered? ", style: AppTextStyles.body),
                              TextButton(
                                onPressed: _isLoading ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())),
                                child: Text(
                                  'CREATE ACCOUNT',
                                  style: AppTextStyles.bodyStrong.copyWith(
                                    color: AppColors.neonAmber,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
