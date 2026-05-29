import 'package:flutter/material.dart';
import '../../core/theme_utils.dart';
import '../../services/firebase_auth_service.dart';

class AdminAuthScreen extends StatefulWidget {
  const AdminAuthScreen({super.key});

  @override
  State<AdminAuthScreen> createState() => _AdminAuthScreenState();
}

class _AdminAuthScreenState extends State<AdminAuthScreen> {
  final AuthService _authService = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSignUp = false;
  bool _isLoading = false;
  bool _adminExists = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkAdminExists();
  }

  Future<void> _checkAdminExists() async {
    final exists = await _authService.adminExists();
    setState(() => _adminExists = exists);
  }

  Future<void> _login() async {
    setState(() => _error = null);

    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _error = 'Please fill all fields');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.adminLogin(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _signup() async {
    setState(() => _error = null);

    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _error = 'Please fill all fields');
      return;
    }

    if (_passwordController.text.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.createAdminAccount(
        _emailController.text.trim(),
        _passwordController.text,
        _nameController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Admin account created! Please login.')),
        );
        _emailController.clear();
        _passwordController.clear();
        _nameController.clear();
        setState(() {
          _isSignUp = false;
        });
        await _checkAdminExists();
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgSoft,
      appBar: AppBar(
        backgroundColor: AppTheme.bgSoft,
        elevation: 0,
        foregroundColor: AppTheme.deepNavy,
        title: Text(
          'Admin Portal',
          style: TextStyle(color: AppTheme.deepNavy, fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: AppCard(
            borderColor: AppTheme.bgBorder,
            backgroundColor: AppTheme.bgSurface,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isSignUp ? 'Create Admin Account' : 'Admin Login',
                  style: TextStyle(
                    color: AppTheme.deepNavy,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _isSignUp
                      ? 'Set up your secure admin profile.'
                      : 'Login to manage your wholesale products.',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 20),
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.errorRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.errorRed.withOpacity(0.25)),
                    ),
                    child: Text(_error!, style: TextStyle(color: AppTheme.errorRed)),
                  ),
                  const SizedBox(height: 18),
                ],
                if (_isSignUp) ...[
                  AppTextField(
                    label: 'Admin Name',
                    hint: 'John Doe',
                    controller: _nameController,
                  ),
                  const SizedBox(height: 18),
                ],
                AppTextField(
                  label: 'Email',
                  hint: 'name@example.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 18),
                AppTextField(
                  label: 'Password',
                  hint: 'Enter your password',
                  controller: _passwordController,
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: _isSignUp ? 'Create Account' : 'Login',
                  onPressed: _isLoading ? () {} : (_isSignUp ? _signup : _login),
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 18),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _isSignUp = !_isSignUp),
                    child: Text(
                      _isSignUp ? 'Back to login' : (_adminExists ? 'Create admin account' : 'Register first'),
                      style: TextStyle(color: AppTheme.warmBlue),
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

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}
