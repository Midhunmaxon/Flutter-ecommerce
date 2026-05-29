import 'package:flutter/material.dart';
import '../../core/theme_utils.dart';
import '../../services/firebase_auth_service.dart';

class ShopOwnerAuthScreen extends StatefulWidget {
  const ShopOwnerAuthScreen({super.key});

  @override
  State<ShopOwnerAuthScreen> createState() => _ShopOwnerAuthScreenState();
}

class _ShopOwnerAuthScreenState extends State<ShopOwnerAuthScreen> {
  final AuthService _authService = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _shopNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isSignUp = false;
  bool _isLoading = false;
  String? _error;

  Future<void> _login() async {
    setState(() => _error = null);

    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _error = 'Please fill all fields');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.shopOwnerLogin(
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

    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _shopNameController.text.isEmpty ||
        _addressController.text.isEmpty ||
        _phoneController.text.isEmpty) {
      setState(() => _error = 'Please fill all fields');
      return;
    }

    if (_passwordController.text.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.createShopOwnerAccount(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        displayName: _nameController.text.trim(),
        shopName: _shopNameController.text.trim(),
        shopAddress: _addressController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created! Please login.')),
        );
        _clearFields();
        setState(() => _isSignUp = false);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearFields() {
    _emailController.clear();
    _passwordController.clear();
    _nameController.clear();
    _shopNameController.clear();
    _addressController.clear();
    _phoneController.clear();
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
          'Shop Owner',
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
                  _isSignUp ? 'Register Your Shop' : 'Shop Owner Login',
                  style: TextStyle(
                    color: AppTheme.deepNavy,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _isSignUp
                      ? 'Create your seller account quickly.'
                      : 'Login to browse wholesale products.',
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
                if (_isSignUp) ...[
                  const SizedBox(height: 18),
                  AppTextField(
                    label: 'Owner Name',
                    hint: 'Your full name',
                    controller: _nameController,
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    label: 'Shop Name',
                    hint: 'Your shop name',
                    controller: _shopNameController,
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    label: 'Shop Address',
                    hint: 'Shop location',
                    controller: _addressController,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    label: 'Phone',
                    hint: '+91 12345 67890',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                  ),
                ],
                const SizedBox(height: 24),
                AppButton(
                  label: _isSignUp ? 'Register' : 'Login',
                  onPressed: _isLoading ? () {} : (_isSignUp ? _signup : _login),
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 18),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _isSignUp = !_isSignUp),
                    child: Text(
                      _isSignUp ? 'Already have an account? Login' : 'Create new account',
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
    _shopNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
