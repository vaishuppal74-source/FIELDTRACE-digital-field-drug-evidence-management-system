
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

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
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();

    final success = await auth.login(
      badgeNumber: _badgeController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushReplacement(
        SlideFadeRoute(page: const DashboardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;

            if (isDesktop) {
              return Row(
                children: [
                  Expanded(
                    flex: 43,
                    child: _BrandPanel(),
                  ),
                  Expanded(
                    flex: 57,
                    child: _LoginPanel(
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
                    ),
                  ),
                ],
              );
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  _MobileBrandHeader(),
                  _LoginPanel(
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
                    mobile: true,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// DESKTOP BRAND PANEL
// ---------------------------------------------------------

class _BrandPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0B2545),
      child: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: _DecorationCircle(size: 320),
          ),
          Positioned(
            bottom: -130,
            left: -100,
            child: _DecorationCircle(size: 360),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 48,
                vertical: 30,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BrandLogo(size: 100),
                  const SizedBox(height: 22),
                  const Text(
                    'FIELDTRACE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'DIGITAL FIELD DRUG TESTING\nCOMPANION',
                    style: TextStyle(
                      color: Color(0xFFE0B84F),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.7,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    width: 65,
                    height: 3,
                    color: const Color(0xFFDEB247),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'A unified digital workspace for\nfield evidence documentation.',
                    style: TextStyle(
                      color: Color(0xFFD5DFEA),
                      fontSize: 16,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const _SecurityFeature(
                    icon: Icons.verified_user_outlined,
                    title: 'Secure Evidence Records',
                    subtitle: 'Structured digital evidence management',
                  ),
                  const SizedBox(height: 20),
                  const _SecurityFeature(
                    icon: Icons.fingerprint_rounded,
                    title: 'Evidence Integrity',
                    subtitle: 'SHA-256 integrity verification',
                  ),
                  const SizedBox(height: 20),
                  const _SecurityFeature(
                    icon: Icons.cloud_sync_outlined,
                    title: 'Digital Record Access',
                    subtitle: 'Organized and accessible case records',
                  ),
                  const SizedBox(height: 28),
                  const Divider(color: Color(0xFF34506E)),
                  const SizedBox(height: 15),
                  const Row(
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        color: Color(0xFFDEB247),
                        size: 15,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'SECURE DEPARTMENT ACCESS',
                        style: TextStyle(
                          color: Color(0xFFB8C7D8),
                          fontSize: 10,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// MOBILE BRAND HEADER
// ---------------------------------------------------------

class _MobileBrandHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF0B2545),
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 25,
      ),
      child: Column(
        children: [
          _BrandLogo(size: 78),
          const SizedBox(height: 12),
          const Text(
            'FIELDTRACE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'DIGITAL FIELD DRUG EVIDENCE MANAGEMENT SYSTEM',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFE0B84F),
              fontSize: 10,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------
// LOGO
// ---------------------------------------------------------

class _BrandLogo extends StatelessWidget {
  final double size;

  const _BrandLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFDEB247),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/fieldtrace-logo.png',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.shield_rounded,
            color: Color(0xFF0B2545),
            size: 55,
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------
// LOGIN PANEL
// ---------------------------------------------------------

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
    this.mobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: mobile ? 24 : 55,
          vertical: 35,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'OFFICER PORTAL',
                style: TextStyle(
                  color: Color(0xFFB68A2D),
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 13),
              const Text(
                'Officer Sign In',
                style: TextStyle(
                  color: Color(0xFF102A49),
                  fontSize: 31,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Welcome back. Sign in with your registered department credentials to access the evidence management workspace.',
                style: TextStyle(
                  color: Color(0xFF68778A),
                  fontSize: 13,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 35),
              Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _FieldLabel('BADGE / KGID NUMBER'),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: badgeController,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        hint: 'Enter your registered badge / KGID',
                        icon: Icons.badge_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Badge / KGID number is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 23),
                    const _FieldLabel('PASSWORD'),
                    const SizedBox(height: 9),
                    TextFormField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => onSubmit(),
                      decoration: _inputDecoration(
                        hint: 'Enter your registered password',
                        icon: Icons.lock_outline_rounded,
                        suffix: IconButton(
                          onPressed: onTogglePassword,
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: const Color(0xFF718096),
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
                    if (auth.errorMessage != null) ...[
                      const SizedBox(height: 16),
                      _ErrorBanner(message: auth.errorMessage!),
                    ],
                    const SizedBox(height: 30),
                    SizedBox(
                      height: 54,
                      child: PrimaryButton(
                        label: 'Sign In to Portal',
                        icon: Icons.arrow_forward_rounded,
                        isLoading: auth.status == AuthStatus.loading,
                        onPressed: onSubmit,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              const Row(
                children: [
                  Expanded(
                    child: Divider(color: Color(0xFFE2E7ED)),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'AUTHORIZED ACCESS ONLY',
                      style: TextStyle(
                        color: Color(0xFF8995A5),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(color: Color(0xFFE2E7ED)),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              const Center(
                child: Text(
                  'FIELDTRACE  •  EVIDENCE MANAGEMENT SYSTEM',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF8995A5),
                    fontSize: 9.5,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// COMMON COMPONENTS
// ---------------------------------------------------------

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF34445A),
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.9,
      ),
    );
  }
}

InputDecoration _inputDecoration({
  required String hint,
  required IconData icon,
  Widget? suffix,
}) {
  return InputDecoration(
    hintText: hint,
    prefixIcon: Icon(
      icon,
      color: const Color(0xFF75869A),
      size: 20,
    ),
    suffixIcon: suffix,
    filled: true,
    fillColor: const Color(0xFFF9FAFC),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 17,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Color(0xFFDCE2E9)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Color(0xFFDCE2E9)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(
        color: Color(0xFFB68A2D),
        width: 1.5,
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
  );
}

class _SecurityFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SecurityFeature({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: const Color(0xFF173B62),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFF345577),
            ),
          ),
          child: Icon(
            icon,
            color: const Color(0xFFE0B84F),
            size: 21,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFFB8C7D8),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DecorationCircle extends StatelessWidget {
  final double size;

  const _DecorationCircle({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.045),
          width: 1.5,
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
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
            color: Color(0xFFB3261E),
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF9D2923),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
