import 'package:flutter/material.dart';
import 'dart:ui';

/// PROFESSIONAL ECOMMERCE THEME - Premium, polished, and conversion-focused.
class AppTheme {
  // Light, premium surface palette with a soft faded tint for warmth.
  static const Color bgDark = Color(0xFFF6F4EF);
  static const Color bgSurface = Color(0xFFFFFCFA);
  static const Color bgBorder = Color(0xFFD8D0C6);
  static const Color bgElevated = Color(0xFFF1ECE6);

  // Brand accents tuned for commerce.
  static const Color primaryTeal = Color(0xFF0F9D8F);
  static const Color primaryTealDeep = Color(0xFF0A847A);
  static const Color accentGold = Color(0xFFF3B049);
  static const Color accentBlue = Color(0xFF2F6BFF);
  static const Color accentCoral = Color(0xFFFF7A68);

  // Text colors optimized for readability on light surfaces.
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textLight = textPrimary;
  static const Color textSecondary = Color(0xFF5B6780);
  static const Color textMuted = Color(0xFF708094);
  static const Color textHint = Color(0xFF94A3B8);

  // Status colors.
  static const Color warmBlue = accentBlue;
  static const Color softPeach = accentCoral;
  static const Color sageGreen = primaryTeal;
  static const Color deepNavy = Color(0xFF0F172A);
  static const Color errorRed = Color(0xFFE53935);
  static const Color successGreen = primaryTeal;
  static const Color warningAmber = accentGold;

  // Legacy palette aliases for compatibility.
  static const Color bgSoft = bgDark;
  static const Color bgDarker = Color(0xFF030913);
  static const Color bgDeep = bgSurface;
  static const Color primaryPurple = accentBlue;
  static const Color accentCyan = primaryTeal;
  static const Color primaryColor = primaryTeal;

  // Premium gradients.
  static LinearGradient appBackground() => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgDark, bgElevated],
  );

  static LinearGradient primaryGradient() => const LinearGradient(
    colors: [primaryTeal, primaryTealDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient accentGradient() => const LinearGradient(
    colors: [accentGold, accentCoral],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient successGradient() => const LinearGradient(
    colors: [primaryTeal, accentBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Consistent spacing.
  static const double paddingXS = 8.0;
  static const double paddingS = 12.0;
  static const double paddingM = 16.0;
  static const double paddingL = 20.0;
  static const double paddingXL = 24.0;
  static const double navBarHeight = 80.0;

  // Border radius.
  static const BorderRadius radiusSmall = BorderRadius.all(Radius.circular(8));
  static const BorderRadius radiusMedium = BorderRadius.all(Radius.circular(12));
  static const BorderRadius radiusLarge = BorderRadius.all(Radius.circular(16));

  // Soft shadow used for elevated commerce cards.
  static BoxShadow softGlow(Color color) => BoxShadow(
    color: color.withOpacity(0.16),
    blurRadius: 14,
    offset: const Offset(0, 8),
  );

  static BoxShadow strongGlow(Color color) => BoxShadow(
    color: color.withOpacity(0.22),
    blurRadius: 18,
    offset: const Offset(0, 10),
  );

  static List<BoxShadow> layeredGlow(Color color) => [
    BoxShadow(
      color: color.withOpacity(0.16),
      blurRadius: 12,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.24),
      blurRadius: 24,
      offset: const Offset(0, 16),
    ),
  ];

  static const BoxShadow subtleShadow = BoxShadow(
    color: Color(0x26000000),
    blurRadius: 12,
    offset: Offset(0, 6),
  );

  static BoxShadow colorGlow(Color color) => softGlow(color);
  static BoxShadow neonGlow(Color color) => softGlow(color);
}

// DEPRECATED - Keep for backward compatibility.
class FuturisticTheme {
  static LinearGradient get backgroundGradient => AppTheme.appBackground();
  static LinearGradient get primaryGradient => AppTheme.primaryGradient();
  static LinearGradient get purpleGradient => AppTheme.accentGradient();
  static Color get primaryColor => AppTheme.primaryTeal;
  static Color get accentColor => AppTheme.accentGold;
  static Color get purpleAccent => AppTheme.accentBlue;
  static Color get successColor => AppTheme.successGreen;
  static Color get warningColor => AppTheme.warningAmber;
  static Color get errorColor => AppTheme.errorRed;
  static BoxShadow get glowShadow => AppTheme.subtleShadow;
  static BoxShadow primaryGlowShadow(Color color) => AppTheme.softGlow(color);
  static BorderRadius get largeRadius => AppTheme.radiusLarge;
  static BorderRadius get mediumRadius => AppTheme.radiusMedium;
  static BorderRadius get smallRadius => AppTheme.radiusSmall;
}


// ============================================================================
// SIMPLIFIED CARD COMPONENTS - Clean, Readable, Consistent
// ============================================================================

/// Premium product card with refined shadows and a polished ecommerce feel.
class AppCard extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final Color borderColor;
  final EdgeInsets padding;
  final double borderRadius;
  final bool enableNeonGlow;

  const AppCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.borderColor = AppTheme.primaryTeal,
    this.padding = const EdgeInsets.all(AppTheme.paddingL),
    this.borderRadius = 16,
    this.enableNeonGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppTheme.bgSurface,
        border: Border.all(
          color: borderColor.withOpacity(0.24),
          width: 1.0,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: enableNeonGlow ? AppTheme.layeredGlow(borderColor) : [AppTheme.subtleShadow],
      ),
      child: child,
    );
  }
}

/// Reusable Glass Effect Card (light blur, top bar area)
class FuturisticGlassCard extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final double borderWidth;
  final BoxShadow? shadow;
  final EdgeInsets padding;

  const FuturisticGlassCard({
    super.key,
    required this.child,
    this.borderColor = Colors.white,
    this.borderWidth = 1.5,
    this.shadow,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppTheme.radiusLarge,
        boxShadow: shadow != null ? [shadow!] : null,
      ),
      child: ClipRRect(
        borderRadius: AppTheme.radiusLarge,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.08),
                  Colors.white.withOpacity(0.02),
                ],
              ),
              border: Border.all(
                color: borderColor.withOpacity(0.2),
                width: borderWidth,
              ),
              borderRadius: AppTheme.radiusLarge,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Simple action button with polished ecommerce styling.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final Color color;
  final double width;
  final double height;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.color = AppTheme.primaryTeal,
    this.width = double.infinity,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient(),
          borderRadius: AppTheme.radiusMedium,
          boxShadow: [AppTheme.softGlow(color)],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isLoading ? null : onPressed,
            borderRadius: AppTheme.radiusMedium,
            splashColor: Colors.white.withOpacity(0.16),
            highlightColor: Colors.white.withOpacity(0.08),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    )
                  : Text(
                      label,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Legacy button component - redirects to AppButton
class FuturisticButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final Color color;
  final double width;

  const FuturisticButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.color = Colors.cyan,
    this.width = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      color: color,
      width: width,
    );
  }
}

/// Simple loading indicator
class AppLoadingSpinner extends StatelessWidget {
  final Color color;

  const AppLoadingSpinner({
    super.key,
    this.color = AppTheme.accentCyan,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(color),
        strokeWidth: 2.5,
      ),
    );
  }
}

/// Legacy loading indicator - redirects to AppLoadingSpinner
class FuturisticLoadingIndicator extends StatelessWidget {
  const FuturisticLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppLoadingSpinner();
  }
}

/// Empty state display - simple and readable
class AppEmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color iconColor;

  const AppEmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.iconColor = AppTheme.accentCyan,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 56,
            color: iconColor.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textLight,
              letterSpacing: 0.5,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                subtitle!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textMuted,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Legacy empty state - redirects to AppEmptyState
class FuturisticEmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color iconColor;

  const FuturisticEmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.iconColor = Colors.cyan,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      title: title,
      subtitle: subtitle,
      icon: icon,
      iconColor: iconColor,
    );
  }
}

// ============================================================================
// LAYOUT HELPERS - Prevent content overlap with bottom navigation
// ============================================================================

/// Wraps content with background gradient and ensures proper bottom padding
class AppScreenContainer extends StatelessWidget {
  final Widget child;
  final bool withBottomNav;
  final Color backgroundColor;

  const AppScreenContainer({
    super.key,
    required this.child,
    this.withBottomNav = false,
    this.backgroundColor = AppTheme.bgDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: AppTheme.appBackground()),
      child: SafeArea(
        child: withBottomNav
            ? Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.navBarHeight),
                child: child,
              )
            : child,
      ),
    );
  }
}

/// Simple input field with consistent styling across all forms
class AppTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final int maxLines;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.validator,
    this.suffixIcon,
    this.maxLines = 1,
  });

  @override
  _AppTextFieldState createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _showPassword;

  @override
  void initState() {
    super.initState();
    _showPassword = !widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textLight,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: widget.obscureText && !_showPassword,
          maxLines: widget.maxLines,
          minLines: widget.maxLines == 1 ? 1 : null,
          validator: widget.validator,
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.textLight,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(color: AppTheme.textMuted),
            filled: true,
            fillColor: AppTheme.bgSurface,
            border: OutlineInputBorder(
              borderRadius: AppTheme.radiusSmall,
              borderSide: BorderSide(
                color: AppTheme.bgBorder,
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppTheme.radiusSmall,
              borderSide: BorderSide(
                color: AppTheme.bgBorder,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppTheme.radiusSmall,
              borderSide: BorderSide(
                color: AppTheme.warmBlue,
                width: 1.5,
              ),
            ),
            suffixIcon: widget.obscureText
                ? IconButton(
                    icon: Icon(
                      _showPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppTheme.accentCyan,
                    ),
                    onPressed: () {
                      setState(() => _showPassword = !_showPassword);
                    },
                  )
                : widget.suffixIcon,
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }
}

