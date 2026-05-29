import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/shop_owner_auth_wrapper.dart';
import '../core/theme_utils.dart';

class ShopOwnerLoginScreen extends StatefulWidget {
  const ShopOwnerLoginScreen({super.key});

  @override
  State<ShopOwnerLoginScreen> createState() => _ShopOwnerLoginScreenState();
}

class _ShopOwnerLoginScreenState extends State<ShopOwnerLoginScreen> {
  bool _isLogin = true;
  final AuthService _authService = AuthService();

  // Login fields
  late TextEditingController _loginEmailController;
  late TextEditingController _loginPasswordController;

  // Registration fields
  late TextEditingController _registerEmailController;
  late TextEditingController _registerPasswordController;
  late TextEditingController _registerConfirmPasswordController;
  late TextEditingController _displayNameController;
  late TextEditingController _shopNameController;
  late TextEditingController _shopAddressController;
  late TextEditingController _phoneNumberController;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loginEmailController = TextEditingController();
    _loginPasswordController = TextEditingController();
    _registerEmailController = TextEditingController();
    _registerPasswordController = TextEditingController();
    _registerConfirmPasswordController = TextEditingController();
    _displayNameController = TextEditingController();
    _shopNameController = TextEditingController();
    _shopAddressController = TextEditingController();
    _phoneNumberController = TextEditingController();
  }

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();
    _displayNameController.dispose();
    _shopNameController.dispose();
    _shopAddressController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    try {
      await _authService.signInWithEmailAndPassword(
        _loginEmailController.text.trim(),
        _loginPasswordController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const ShopOwnerAuthWrapper()),
          (route) => false,
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = _getErrorMessage(e.toString());
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleRegister() async {
    if (_registerPasswordController.text != _registerConfirmPasswordController.text) {
      setState(() {
        _errorMessage = 'Passwords do not match';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    try {
      await _authService.createShopOwnerAccount(
        email: _registerEmailController.text.trim(),
        password: _registerPasswordController.text.trim(),
        displayName: _displayNameController.text.trim(),
        shopName: _shopNameController.text.trim(),
        shopAddress: _shopAddressController.text.trim(),
        phoneNumber: _phoneNumberController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const ShopOwnerAuthWrapper()),
          (route) => false,
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = _getErrorMessage(e.toString());
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getErrorMessage(String error) {
    if (error.contains('user-not-found')) {
      return 'User not found. Please register first.';
    } else if (error.contains('wrong-password')) {
      return 'Incorrect password.';
    } else if (error.contains('email-already-in-use')) {
      return 'Email already in use.';
    } else if (error.contains('weak-password')) {
      return 'Password is too weak.';
    } else if (error.contains('invalid-email')) {
      return 'Invalid email address.';
    }
    return 'An error occurred. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.appBackground()),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header with Icon
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppTheme.paddingXL),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient(),
                          borderRadius: AppTheme.radiusLarge,
                          boxShadow: [AppTheme.colorGlow(AppTheme.primaryPurple)],
                        ),
                        child: const Icon(
                          Icons.store_rounded,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Shop Owner Portal',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textLight,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isLogin ? 'Welcome back' : 'Create your account',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.paddingL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Toggle Buttons
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.accentCyan.withOpacity(0.2),
                          ),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            _buildTabButton('Login', _isLogin, () {
                              setState(() {
                                _isLogin = true;
                                _errorMessage = null;
                              });
                            }),
                            _buildTabButton('Register', !_isLogin, () {
                              setState(() {
                                _isLogin = false;
                                _errorMessage = null;
                              });
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Error Message
                      if (_errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.errorRed.withOpacity(0.15),
                                AppTheme.errorRed.withOpacity(0.05),
                              ],
                            ),
                            borderRadius: AppTheme.radiusSmall,
                            border: Border.all(
                              color: AppTheme.errorRed.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: AppTheme.errorRed, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: TextStyle(
                                    color: AppTheme.errorRed,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_errorMessage != null) const SizedBox(height: 20),

                      // Login Form
                      if (_isLogin) ...[
                        AppTextField(
                          label: 'Email',
                          controller: _loginEmailController,
                          hint: 'your@email.com',
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          label: 'Password',
                          controller: _loginPasswordController,
                          hint: 'Enter your password',
                          obscureText: true,
                        ),
                      ] else ...[
                        // Registration Form
                        AppTextField(
                          label: 'Full Name',
                          controller: _displayNameController,
                          hint: 'Your name',
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Shop Name',
                          controller: _shopNameController,
                          hint: 'Your shop name',
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Phone Number',
                          controller: _phoneNumberController,
                          hint: '+91-XXXXX-XXXXX',
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Shop Address',
                          controller: _shopAddressController,
                          hint: 'Full shop address',
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Email',
                          controller: _registerEmailController,
                          hint: 'your@email.com',
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Password',
                          controller: _registerPasswordController,
                          hint: 'Create a strong password',
                          obscureText: true,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Confirm Password',
                          controller: _registerConfirmPasswordController,
                          hint: 'Re-enter password',
                          obscureText: true,
                        ),
                      ],
                      const SizedBox(height: 32),

                      // Submit Button
                      AppButton(
                        label: _isLogin ? 'Login' : 'Create Account',
                        onPressed: _isLoading
                            ? () {}
                            : (_isLogin ? _handleLogin : _handleRegister),
                        isLoading: _isLoading,
                        color: AppTheme.primaryPurple,
                      ),
                      const SizedBox(height: 12),

                      // Back Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: AppTheme.accentCyan.withOpacity(0.5),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppTheme.radiusSmall,
                            ),
                          ),
                          child: const Text(
                            'Back',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.accentCyan,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.paddingXL),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, bool isActive, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: isActive ? AppTheme.primaryGradient() : null,
            borderRadius: BorderRadius.circular(10),
            border: !isActive
                ? Border.all(color: AppTheme.accentCyan.withOpacity(0.2))
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: isActive ? Colors.white : AppTheme.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
