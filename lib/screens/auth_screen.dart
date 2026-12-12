import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/app_settings.dart';
import '../services/auth_service.dart';
import '../state/finance_controller.dart';
import '../widgets/ocean_glass_backdrop.dart';
import '../widgets/taka_logo.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.controller,
  });

  final FinanceController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  bool _isSignUp = true;
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _ctaPressed = false;
  bool _isLoading = false;

  String? _nameError;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    final savedEmail = widget.controller.settings.userEmail;
    if (savedEmail.isNotEmpty) {
      _emailCtrl.text = savedEmail;
    }
    final savedName = widget.controller.settings.userName;
    if (savedName.isNotEmpty && savedName != 'Guest User') {
      _nameCtrl.text = savedName;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _showNotice(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? AppColors.expense : null,
          content: Text(message),
        ),
      );
  }

  Future<void> _submit(AppStrings strings) async {
    if (_isLoading) return;
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    String? nameErr;
    String? emailErr;
    String? passErr;

    if (_isSignUp && name.isEmpty) {
      nameErr = strings.isBn ? 'আপনার নাম লিখুন' : 'Please enter your full name';
    }
    if (email.isEmpty || !email.contains('@')) {
      emailErr = strings.isBn
          ? 'সঠিক ইমেইল লিখুন'
          : 'Please enter a valid email address';
    }
    if (password.length < 6) {
      passErr = strings.isBn
          ? 'কমপক্ষে ৬ অক্ষরের পাসওয়ার্ড দিন'
          : 'Password must be at least 6 characters';
    }

    if (nameErr != null || emailErr != null || passErr != null) {
      setState(() {
        _nameError = nameErr;
        _emailError = emailErr;
        _passwordError = passErr;
      });
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);
    try {
      if (_isSignUp) {
        await widget.controller.signUpWithEmail(
          name: name,
          email: email,
          password: password,
          rememberMe: _rememberMe,
        );
      } else {
        await widget.controller.signInWithEmail(
          email: email,
          password: password,
          rememberMe: _rememberMe,
        );
      }
    } on AuthFailure catch (e) {
      _showNotice(e.message, isError: true);
    } catch (e) {
      _showNotice('Sign in failed: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _sendResetEmail(bool isBn) async {
    if (_isLoading) return;
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _emailError = isBn
            ? 'রিসেট লিংক পেতে আগে ইমেইল লিখুন'
            : 'Enter your email address above first';
      });
      return;
    }

    setState(() => _isLoading = true);
    try {
      await widget.controller.sendPasswordReset(email);
      _showNotice(
        isBn
            ? '$email ঠিকানায় পাসওয়ার্ড রিসেট ইমেইল পাঠানো হয়েছে।'
            : 'Password reset link sent to $email.',
      );
    } on AuthFailure catch (e) {
      _showNotice(e.message, isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isLoading) return;
    HapticFeedback.selectionClick();
    setState(() => _isLoading = true);
    try {
      await widget.controller.signInWithGoogle(rememberMe: _rememberMe);
    } on AuthFailure catch (e) {
      if (e.code != 'canceled') {
        _showNotice(e.message, isError: true);
      }
    } catch (e) {
      _showNotice('Google Sign-In failed: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _signInAsGuest() async {
    if (_isLoading) return;
    HapticFeedback.selectionClick();
    setState(() => _isLoading = true);
    try {
      await widget.controller.signInAsGuest(rememberMe: _rememberMe);
    } on AuthFailure catch (e) {
      _showNotice(e.message, isError: true);
    } catch (e) {
      _showNotice('Guest sign-in failed: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _toggleMode() {
    HapticFeedback.selectionClick();
    setState(() {
      _isSignUp = !_isSignUp;
      _nameError = null;
      _emailError = null;
      _passwordError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
    final isBn = settings.isBengali;
    final strings = AppStrings(isBn);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: OceanGlassBackdrop(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Glossy 3D orb accent on right edge (mirrors reference backdrop)
            Positioned(
              right: -46,
              top: 170,
              child: IgnorePointer(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              AppColors.sageAqua.withAlpha(75),
                              AppColors.midnightTop.withAlpha(35),
                            ]
                          : [
                              Colors.white.withAlpha(205),
                              AppColors.sageAqua.withAlpha(115),
                            ],
                    ),
                    border: Border.all(
                      color: Colors.white.withAlpha(isDark ? 35 : 170),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.slateTeal.withAlpha(isDark ? 35 : 40),
                        blurRadius: 24,
                        offset: const Offset(-6, 10),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 36).clamp(0.0, double.infinity),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                            // Top Row: Language Switcher + Top-Right Theme Toggle
                            Row(
                              children: [
                                GlassIconButtonBox(
                                  borderRadius: 12,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      widget.controller.setLanguage(
                                        isBn
                                            ? AppLanguage.en
                                            : AppLanguage.bn,
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.translate_rounded,
                                            size: 15,
                                            color: scheme.primary,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            isBn ? 'EN' : 'বাং',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: scheme.onSurface,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                GlassIconButtonBox(
                                  borderRadius: 14,
                                  child: IconButton(
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      widget.controller.setThemeChoice(
                                        isDark
                                            ? AppThemeChoice.light
                                            : AppThemeChoice.dark,
                                      );
                                    },
                                    padding: const EdgeInsets.all(8),
                                    constraints: const BoxConstraints(
                                      minWidth: 40,
                                      minHeight: 40,
                                    ),
                                    tooltip: strings.themeMode,
                                    icon: Icon(
                                      isDark
                                          ? Icons.light_mode_rounded
                                          : Icons.dark_mode_rounded,
                                      size: 20,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // Centered Frosted Squircle App Emblem
                            Center(
                              child: Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(26),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: isDark
                                        ? [
                                            Colors.white.withAlpha(26),
                                            Colors.white.withAlpha(10),
                                          ]
                                        : [
                                            Colors.white.withAlpha(240),
                                            const Color(0xFFE7F2F6)
                                                .withAlpha(210),
                                          ],
                                  ),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withAlpha(42)
                                        : Colors.white,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    if (!isDark)
                                      BoxShadow(
                                        color: Colors.white.withAlpha(210),
                                        blurRadius: 16,
                                        offset: const Offset(-6, -6),
                                      ),
                                    BoxShadow(
                                      color: isDark
                                          ? Colors.black.withAlpha(110)
                                          : AppColors.midnightTop.withAlpha(36),
                                      blurRadius: 24,
                                      offset: const Offset(4, 12),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: TakaWalletLogo(size: 54),
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Heading + Subtitle
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: Column(
                                key: ValueKey(_isSignUp),
                                children: [
                                  Text(
                                    _isSignUp
                                        ? strings.createAccountTitle
                                        : strings.welcomeBackTitle,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.6,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _isSignUp
                                        ? strings.createAccountSubtitle
                                        : strings.welcomeBackSubtitle,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      color: scheme.onSurface.withAlpha(145),
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 22),

                            // Full Name field (smoothly shown in Sign Up mode)
                            AnimatedSize(
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOutCubic,
                              child: _isSignUp
                                  ? Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 13),
                                      child: _AuthGlassField(
                                        controller: _nameCtrl,
                                        hintText: strings.fullNameHint,
                                        prefixIcon:
                                            Icons.badge_outlined,
                                        errorText: _nameError,
                                        textInputAction: TextInputAction.next,
                                        onChanged: (_) {
                                          if (_nameError != null) {
                                            setState(() => _nameError = null);
                                          }
                                        },
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),

                            // Username or Email field
                            _AuthGlassField(
                              controller: _emailCtrl,
                              hintText: strings.usernameOrEmailHint,
                              prefixIcon: Icons.person_outline_rounded,
                              errorText: _emailError,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) {
                                if (_emailError != null) {
                                  setState(() => _emailError = null);
                                }
                              },
                            ),
                            const SizedBox(height: 13),

                            // Password field
                            _AuthGlassField(
                              controller: _passwordCtrl,
                              hintText: strings.passwordHint,
                              prefixIcon: Icons.lock_outline_rounded,
                              obscureText: _obscurePassword,
                              errorText: _passwordError,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _submit(strings),
                              onChanged: (_) {
                                if (_passwordError != null) {
                                  setState(() => _passwordError = null);
                                }
                              },
                              suffix: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                  color: scheme.onSurface.withAlpha(140),
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Remember Me + Forgot Password / Switch Mode
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _rememberMe = !_rememberMe);
                                  },
                                  behavior: HitTestBehavior.opaque,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 160),
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          gradient: _rememberMe
                                              ? const LinearGradient(
                                                  colors: [
                                                    AppColors.sageAqua,
                                                    AppColors.slateTeal,
                                                  ],
                                                )
                                              : null,
                                          color: _rememberMe
                                              ? null
                                              : Colors.white.withAlpha(
                                                  isDark ? 18 : 190),
                                          border: Border.all(
                                            color: _rememberMe
                                                ? AppColors.slateTeal
                                                : scheme.onSurface
                                                    .withAlpha(80),
                                            width: 1.2,
                                          ),
                                        ),
                                        child: _rememberMe
                                            ? const Icon(
                                                Icons.check_rounded,
                                                size: 14,
                                                color: Colors.white,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        strings.rememberMeLabel,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color:
                                              scheme.onSurface.withAlpha(185),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                if (!_isSignUp)
                                  GestureDetector(
                                    onTap: () => _sendResetEmail(isBn),
                                    child: Text(
                                      strings.forgotPasswordLabel,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: scheme.primary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Glowing Gradient Pill CTA (Sign Up / Login ->)
                            GestureDetector(
                              onTapDown: (_) =>
                                  setState(() => _ctaPressed = true),
                              onTapUp: (_) =>
                                  setState(() => _ctaPressed = false),
                              onTapCancel: () =>
                                  setState(() => _ctaPressed = false),
                              onTap: () => _submit(strings),
                              child: AnimatedScale(
                                scale: _ctaPressed ? 0.97 : 1.0,
                                duration: const Duration(milliseconds: 110),
                                curve: Curves.easeOutCubic,
                                child: Container(
                                  height: 54,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.sageAqua,
                                        AppColors.slateTeal,
                                        AppColors.midnightBottom,
                                      ],
                                    ),
                                    border: Border.all(
                                      color: Colors.white.withAlpha(90),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            AppColors.slateTeal.withAlpha(115),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      if (_isLoading)
                                        const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      else
                                        Text(
                                          _isSignUp
                                              ? strings.signUpButton
                                              : strings.loginButton,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white.withAlpha(42),
                                          ),
                                          child: const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Toggle Sign Up <-> Sign In
                            Center(
                              child: TextButton(
                                onPressed: _toggleMode,
                                child: Text(
                                  _isSignUp
                                      ? strings.alreadyHaveAccount
                                      : strings.needAccount,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 6),

                            // OR CONTINUE WITH Divider
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: scheme.onSurface.withAlpha(36),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  child: Text(
                                    strings.orContinueWith,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.3,
                                      color: scheme.onSurface.withAlpha(125),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: scheme.onSurface.withAlpha(36),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // 3 Frosted Squircle Quick-Continue Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _SocialGlassButton(
                                  tooltip: 'Google',
                                  onTap: _signInWithGoogle,
                                  child: const CustomPaint(
                                    size: Size(22, 22),
                                    painter: _GoogleMarkPainter(),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                _SocialGlassButton(
                                  tooltip: 'Guest',
                                  onTap: _signInAsGuest,
                                  child: Icon(
                                    Icons.person_outline_rounded,
                                    size: 24,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                _SocialGlassButton(
                                  tooltip: 'Facebook',
                                  onTap: () => _showNotice(
                                    isBn
                                        ? 'ফেসবুক লগইন এখনো কনফিগার করা হয়নি — Google, Email বা Guest ব্যবহার করুন।'
                                        : 'Facebook login needs a Meta App ID — use Google, Email, or Guest for now.',
                                  ),
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF1877F2),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'f',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ],
                          ),

                          // Bottom Tagline
                          Padding(
                            padding: const EdgeInsets.only(top: 18),
                            child: Text(
                              strings.authTagline,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.4,
                                color: scheme.onSurface.withAlpha(115),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthGlassField extends StatelessWidget {
  const _AuthGlassField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.errorText,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final String? errorText;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      Colors.white.withAlpha(22),
                      Colors.white.withAlpha(10),
                    ]
                  : [
                      Colors.white.withAlpha(232),
                      Colors.white.withAlpha(175),
                    ],
            ),
            border: Border.all(
              color: hasError
                  ? AppColors.expense
                  : (isDark
                      ? Colors.white.withAlpha(36)
                      : Colors.white),
              width: hasError ? 1.4 : 1.2,
            ),
            boxShadow: isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(75),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.white.withAlpha(200),
                      blurRadius: 12,
                      offset: const Offset(-4, -4),
                    ),
                    BoxShadow(
                      color: AppColors.midnightTop.withAlpha(28),
                      blurRadius: 16,
                      offset: const Offset(4, 8),
                    ),
                  ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              Icon(
                prefixIcon,
                size: 20,
                color: scheme.onSurface.withAlpha(155),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscureText,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: scheme.onSurface.withAlpha(135),
                    ),
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                  ),
                ),
              ),
              if (suffix != null) suffix! else const SizedBox(width: 14),
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 5),
            child: Text(
              errorText!,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.expenseOnDark : AppColors.expense,
              ),
            ),
          ),
      ],
    );
  }
}

class _SocialGlassButton extends StatefulWidget {
  const _SocialGlassButton({
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_SocialGlassButton> createState() => _SocialGlassButtonState();
}

class _SocialGlassButtonState extends State<_SocialGlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutCubic,
          child: Container(
            width: 58,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        Colors.white.withAlpha(24),
                        Colors.white.withAlpha(10),
                      ]
                    : [
                        Colors.white.withAlpha(235),
                        Colors.white.withAlpha(175),
                      ],
              ),
              border: Border.all(
                color: isDark
                    ? Colors.white.withAlpha(36)
                    : Colors.white,
                width: 1.2,
              ),
              boxShadow: isDark
                  ? [
                      BoxShadow(
                        color: Colors.black.withAlpha(85),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.white.withAlpha(200),
                        blurRadius: 10,
                        offset: const Offset(-4, -4),
                      ),
                      BoxShadow(
                        color: AppColors.midnightTop.withAlpha(30),
                        blurRadius: 16,
                        offset: const Offset(4, 8),
                      ),
                    ],
            ),
            child: Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.2;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Red top arc
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.85, false, paint);
    // Yellow left arc
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.35, 1.38, false, paint);
    // Green bottom arc
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.72, 1.65, false, paint);
    // Blue right arc + crossbar
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.05, 0.85, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final cy = size.height / 2;
    canvas.drawLine(
      Offset(size.width * 0.52, cy),
      Offset(size.width * 0.9, cy),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
