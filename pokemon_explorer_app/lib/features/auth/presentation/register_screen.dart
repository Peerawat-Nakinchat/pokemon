import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_controller.dart';
// login_screen.dart exports _IllustrationPanel, _AuthTextField, _AuthButton, AuthColors
// but since they are private (_), we duplicate the shared widgets here.
// In production, extract shared widgets to auth_widgets.dart

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _passwordVisible = false;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _onRegister() {
    FocusScope.of(context).unfocus();
    ref.read(authControllerProvider.notifier).register(
          _emailController.text.trim(),
          _usernameController.text.trim(),
          _passwordController.text,
        );
  }

  void _goToLogin() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    ref.listen<AsyncValue<void>>(authControllerProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    next.error.toString().replaceAll('Exception: ', ''),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: _AuthColors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      } else if (next.hasValue && !next.isLoading && previous?.isLoading == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Account created! Please sign in.', style: TextStyle(color: Colors.white)),
              ],
            ),
            backgroundColor: const Color(0xFF22C55E),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
        Navigator.pop(context);
      }
    });

    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: _AuthColors.midnight,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: isDesktop
              ? _buildDesktopLayout(authState)
              : _buildMobileLayout(authState),
        ),
      ),
    );
  }

  // ─── DESKTOP: Form LEFT, Illustration RIGHT ───────────────────────────────
  Widget _buildDesktopLayout(AsyncValue<void> authState) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 960, maxHeight: 660),
        margin: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 60,
              spreadRadius: 10,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ─── Left: Form Panel ────────────────────────────────────
              Expanded(
                flex: 4,
                child: Container(
                  color: _AuthColors.cardDark,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 52),
                    child: _buildFormContent(authState, compact: true),
                  ),
                ),
              ),
              // ─── Right: Illustration Panel ───────────────────────────
              Expanded(
                flex: 5,
                child: _IllustrationPanel(
                  isLogin: false,
                  onSwitch: _goToLogin,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── MOBILE ───────────────────────────────────────────────────────────────
  Widget _buildMobileLayout(AsyncValue<void> authState) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            _buildMobileHeader(),
            const SizedBox(height: 40),
            _buildFormContent(authState, compact: false),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileHeader() {
    return Column(
      children: [
        // Back button row
        Row(
          children: [
            GestureDetector(
              onTap: _goToLogin,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _AuthColors.inputBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _AuthColors.inputBorder, width: 1),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: _AuthColors.softWhite, size: 16),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _AuthColors.gold.withOpacity(0.12),
            border: Border.all(color: _AuthColors.gold.withOpacity(0.3), width: 1.5),
          ),
          child: const Icon(Icons.catching_pokemon, size: 38, color: _AuthColors.gold),
        ),
        const SizedBox(height: 20),
        const Text(
          'Create Account',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: _AuthColors.softWhite,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Join and start your Pokémon journey',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: _AuthColors.mutedText),
        ),
      ],
    );
  }

  Widget _buildFormContent(AsyncValue<void> authState, {required bool compact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (compact) ...[
          const Text(
            'Create Account',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: _AuthColors.softWhite,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Join and start your journey!',
            style: TextStyle(fontSize: 14, color: _AuthColors.mutedText),
          ),
          const SizedBox(height: 36),
        ],

        _AuthTextField(
          controller: _emailController,
          label: 'Email',
          hint: 'trainer@pokemon.com',
          icon: Icons.alternate_email_rounded,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),

        _AuthTextField(
          controller: _usernameController,
          label: 'Username',
          hint: 'PikachuTrainer99',
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 14),

        _AuthTextField(
          controller: _passwordController,
          label: 'Password',
          hint: '••••••••',
          icon: Icons.lock_outline_rounded,
          obscureText: !_passwordVisible,
          suffixIcon: IconButton(
            icon: Icon(
              _passwordVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: _AuthColors.mutedText,
              size: 20,
            ),
            onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
          ),
        ),
        const SizedBox(height: 28),

        _AuthButton(
          label: 'Create Account',
          isLoading: authState.isLoading,
          onPressed: _onRegister,
        ),
        const SizedBox(height: 28),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Already have an account? ',
              style: TextStyle(color: _AuthColors.mutedText, fontSize: 14),
            ),
            GestureDetector(
              onTap: _goToLogin,
              child: const Text(
                'Sign In',
                style: TextStyle(
                  color: _AuthColors.gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  DESIGN TOKENS (duplicated here — extract to auth_tokens.dart in prod)
// ═══════════════════════════════════════════════════════════════════════════
class _AuthColors {
  static const midnight = Color(0xFF0F1923);
  static const cardDark = Color(0xFF1A2A3A);
  static const gold = Color(0xFFF5C518);
  static const red = Color(0xFFEF4444);
  static const softWhite = Color(0xFFE8EDF2);
  static const mutedText = Color(0xFF8B9BB4);
  static const inputBg = Color(0xFF1E3145);
  static const inputBorder = Color(0xFF2A4060);
  static const inputBorderFocus = Color(0xFFF5C518);
}

// ─── Illustration Panel ────────────────────────────────────────────────────
class _IllustrationPanel extends StatelessWidget {
  final bool isLogin;
  final VoidCallback onSwitch;

  const _IllustrationPanel({required this.isLogin, required this.onSwitch});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A3A5C), Color(0xFF0F2035), Color(0xFF1A1A2E)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -60,
            child: _Circle(size: 220, color: _AuthColors.gold.withOpacity(0.06)),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: _Circle(size: 300, color: _AuthColors.red.withOpacity(0.07)),
          ),
          Positioned(
            top: 100,
            left: -30,
            child: _Circle(size: 120, color: _AuthColors.gold.withOpacity(0.04)),
          ),
          Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _AuthColors.gold.withOpacity(0.15),
                        border: Border.all(color: _AuthColors.gold.withOpacity(0.4), width: 1.5),
                      ),
                      child: const Icon(Icons.catching_pokemon, size: 22, color: _AuthColors.gold),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'PokéExplorer',
                      style: TextStyle(
                        color: _AuthColors.softWhite,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  isLogin ? 'Explore the\nPokémon\nWorld' : 'Start Your\nPokémon\nJourney',
                  style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    color: _AuthColors.softWhite,
                    height: 1.1,
                    letterSpacing: -1.0,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isLogin
                      ? 'Discover, collect and battle\nwith hundreds of Pokémon.'
                      : 'Create an account and begin\nyour adventure today.',
                  style: const TextStyle(
                    fontSize: 15,
                    color: _AuthColors.mutedText,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 40),
                OutlinedButton.icon(
                  onPressed: onSwitch,
                  icon: Icon(
                    isLogin ? Icons.person_add_outlined : Icons.login_rounded,
                    size: 18,
                    color: _AuthColors.gold,
                  ),
                  label: Text(
                    isLogin ? 'Create Account' : 'Back to Sign In',
                    style: const TextStyle(
                      color: _AuthColors.gold,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _AuthColors.gold, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final Color color;
  const _Circle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

// ─── Shared TextField ──────────────────────────────────────────────────────
class _AuthTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  const _AuthTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
  });

  @override
  State<_AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<_AuthTextField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: _AuthColors.mutedText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Focus(
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: _AuthColors.inputBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _focused ? _AuthColors.inputBorderFocus : _AuthColors.inputBorder,
                width: _focused ? 1.5 : 1.0,
              ),
              boxShadow: _focused
                  ? [BoxShadow(color: _AuthColors.gold.withOpacity(0.1), blurRadius: 8)]
                  : [],
            ),
            child: TextField(
              controller: widget.controller,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              style: const TextStyle(color: _AuthColors.softWhite, fontSize: 15),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TextStyle(color: _AuthColors.mutedText.withOpacity(0.5), fontSize: 15),
                prefixIcon: Icon(widget.icon,
                    color: _focused ? _AuthColors.gold : _AuthColors.mutedText, size: 20),
                suffixIcon: widget.suffixIcon,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Shared CTA Button ─────────────────────────────────────────────────────
class _AuthButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const _AuthButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _AuthColors.gold,
          foregroundColor: _AuthColors.midnight,
          disabledBackgroundColor: _AuthColors.gold.withOpacity(0.4),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: _AuthColors.midnight,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
      ),
    );
  }
}