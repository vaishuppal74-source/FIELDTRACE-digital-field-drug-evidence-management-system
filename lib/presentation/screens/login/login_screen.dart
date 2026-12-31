
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/routes/page_transitions.dart';
import '../../providers/auth_provider.dart';
import '../dashboard/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _badgeController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _badgeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();

    if (auth.status == AuthStatus.loading) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final success = await auth.login(
      badgeNumber: _badgeController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushReplacement(
        SlideFadeRoute(
          page: const DashboardScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final desktop = constraints.maxWidth >= 850;

            final loginPanel = _LoginPanel(
              formKey: _formKey,
              badgeController: _badgeController,
              passwordController: _passwordController,
              obscurePassword: _obscurePassword,
              onTogglePassword: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              onSubmit: _submit,
              auth: auth,
              mobile: !desktop,
            );

            if (desktop) {
              return Row(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  const Expanded(
                    flex: 42,
                    child: _BrandPanel(),
                  ),
                  Expanded(
                    flex: 58,
                    child: loginPanel,
                  ),
                ],
              );
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  const _MobileBrandHeader(),
                  loginPanel,
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ======================================================
// DESKTOP BRAND PANEL
// ======================================================

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryDark,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 42,
              vertical: 32,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight > 64
                    ? constraints.maxHeight - 64
                    : 0,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            color: AppColors.accent,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'FIELD EVIDENCE MANAGEMENT',
                              style: TextStyle(
                                color:
                                    AppColors.textMutedOnDark,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 42),

                      const _BrandLogo(size: 94),

                      const SizedBox(height: 22),

                      const Text(
                        'FIELDTRACE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Digital Field Drug Testing Companion',
                        style: TextStyle(
                          color: AppColors.accentLight,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 24),

                      Container(
                        width: 40,
                        height: 2,
                        color: AppColors.accent,
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Document evidence.\nPreserve integrity.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 14),

                      const Text(
                        'A digital workspace for field officers '
                        'to document, organize and verify '
                        'evidence records.',
                        style: TextStyle(
                          color: AppColors.textMutedOnDark,
                          fontSize: 13,
                          height: 1.8,
                        ),
                      ),

                      const SizedBox(height: 32),

                      const _Feature(
                        icon: Icons.folder_outlined,
                        title: 'Evidence Documentation',
                        subtitle:
                            'Structured field evidence records',
                      ),

                      const SizedBox(height: 22),

                      const _Feature(
                        icon: Icons.fingerprint,
                        title: 'Evidence Integrity',
                        subtitle:
                            'SHA-256 image integrity verification',
                      ),

                      const SizedBox(height: 22),

                      const _Feature(
                        icon: Icons.confirmation_number_outlined,
                        title: 'Case Identification',
                        subtitle:
                            'Barcode-based case identification',
                      ),
                    ],
                  ),

                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Column(
                      children: [
                        Divider(
                          color: AppColors.glassBorder,
                        ),
                        SizedBox(height: 14),
                        Row(
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 15,
                              color: AppColors.textMutedOnDark,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'AUTHORIZED PERSONNEL ONLY',
                                style: TextStyle(
                                  color:
                                      AppColors.textMutedOnDark,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ======================================================
// MOBILE BRAND HEADER
// ======================================================

class _MobileBrandHeader extends StatelessWidget {
  const _MobileBrandHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primaryDark,
      padding: const EdgeInsets.fromLTRB(
        24, 28, 24, 28,
      ),
      child: const Column(
        children: [
          _BrandLogo(size: 76),

          SizedBox(height: 14),

          Text(
            'FIELDTRACE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Digital Field Drug Testing Companion',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.accentLight,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'Evidence Management System',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textMutedOnDark,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// EXISTING BRAND LOGO
// ======================================================

class _BrandLogo extends StatelessWidget {
  final double size;

  const _BrandLogo({
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Image.asset(
        'assets/images/fieldtrace-logo.png',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.shield_rounded,
            color: AppColors.primary,
            size: size * 0.55,
          );
        },
      ),
    );
  }
}

// ======================================================
// LOGIN PANEL
// ======================================================

class _LoginPanel extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController badgeController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;
  final AuthProvider auth;
  final bool mobile;

  const _LoginPanel({
    required this.formKey,
    required this.badgeController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePassword,
    required this.onSubmit,
    required this.auth,
    required this.mobile,
  });

  @override
  Widget build(BuildContext context) {
    final loading = auth.status == AuthStatus.loading;

    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 22 : 48,
        vertical: mobile ? 28 : 40,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 460,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [

              // PORTAL LABEL

              const Row(
                children: [
                  Icon(
                    Icons.badge_outlined,
                    color: AppColors.primary,
                    size: 17,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'OFFICER PORTAL',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // LOGIN CARD

              Container(
                padding: EdgeInsets.all(
                  mobile ? 20 : 28,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x080B2545),
                      blurRadius: 18,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Officer Sign In',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Sign in with your registered credentials '
                      'to access your evidence workspace.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 26),

                    Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.stretch,
                        children: [

                          // BADGE NUMBER

                          const _FieldLabel(
                            'Badge / KGID Number',
                          ),

                          const SizedBox(height: 8),

                          TextFormField(
                            controller: badgeController,
                            enabled: !loading,
                            textInputAction:
                                TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.username,
                            ],
                            decoration: _inputDecoration(
                              hint: 'Enter badge / KGID',
                              icon: Icons.badge_outlined,
                            ),
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return 'Badge / KGID number is required';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 22),

                          // PASSWORD

                          const _FieldLabel('Password'),

                          const SizedBox(height: 8),

                          TextFormField(
                            controller: passwordController,
                            enabled: !loading,
                            obscureText: obscurePassword,
                            textInputAction:
                                TextInputAction.done,
                            autofillHints: const [
                              AutofillHints.password,
                            ],
                            onFieldSubmitted: (_) {
                              if (!loading) {
                                onSubmit();
                              }
                            },
                            decoration: _inputDecoration(
                              hint: 'Enter your password',
                              icon: Icons.lock_outline_rounded,
                              suffix: IconButton(
                                tooltip: obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: onTogglePassword,
                                icon: Icon(
                                  obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color:
                                      AppColors.textSecondary,
                                  size: 20,
                                ),
                              ),
                            ),
                            validator: (value) {
                              final password = value ?? '';

                              if (password.isEmpty) {
                                return 'Password is required';
                              }

                              if (password.length < 8) {
                                return 'Password must contain at least 8 characters';
                              }

                              return null;
                            },
                          ),

                          // AUTHENTICATION ERROR

                          if (auth.errorMessage != null) ...[
                            const SizedBox(height: 16),
                            _ErrorBanner(
                              message: auth.errorMessage!,
                            ),
                          ],

                          const SizedBox(height: 26),

                          // SIGN IN BUTTON

                          SizedBox(
                            height: 52,
                            child: PrimaryButton(
                              label: 'Sign In to Portal',
                              icon: Icons.arrow_forward_rounded,
                              isLoading: loading,
                              onPressed:
                                  loading ? null : onSubmit,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Divider(
                      color: AppColors.divider,
                    ),

                    const SizedBox(height: 12),

                    const Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.textSecondary,
                          size: 17,
                        ),

                        SizedBox(width: 9),

                        Expanded(
                          child: Text(
                            'Access is intended for registered '
                            'officers and authorized personnel.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // FOOTER

              const Center(
                child: Text(
                  'FIELDTRACE',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Digital Field Evidence Management System',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (mobile) {
      return content;
    }

    return Center(
      child: SingleChildScrollView(
        child: content,
      ),
    );
  }
}

// ======================================================
// FIELD LABEL
// ======================================================

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// ======================================================
// INPUT DECORATION
// ======================================================

InputDecoration _inputDecoration({
  required String hint,
  required IconData icon,
  Widget? suffix,
}) {
  return InputDecoration(
    hintText: hint,

    hintStyle: const TextStyle(
      color: AppColors.textDisabled,
      fontSize: 12,
    ),

    prefixIcon: Icon(
      icon,
      color: AppColors.textSecondary,
      size: 20,
    ),

    suffixIcon: suffix,

    filled: true,
    fillColor: const Color(0xFFF8F9FB),

    contentPadding: const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 16,
    ),

    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(
        color: AppColors.border,
      ),
    ),

    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(
        color: AppColors.border,
      ),
    ),

    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(
        color: AppColors.primary,
        width: 1.5,
      ),
    ),

    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(
        color: AppColors.positive,
      ),
    ),

    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(
        color: AppColors.positive,
        width: 1.5,
      ),
    ),
  );
}

// ======================================================
// BRAND FEATURE
// ======================================================

class _Feature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _Feature({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.navySoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppColors.textOnDark,
            size: 20,
          ),
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textMutedOnDark,
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ======================================================
// ERROR BANNER
// ======================================================

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0EF),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: const Color(0xFFE9B8B4),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.positive,
            size: 19,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.positive,
                fontSize: 12,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
