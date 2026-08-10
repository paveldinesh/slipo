import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'auth_controller.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../theme/app_colors.dart';

/// Login screen matching the reference — app icon, "Welcome back",
/// Google + Sign in with Email buttons, legal footer.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _showEmailForm = false;
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submitEmail() {
    if (_formKey.currentState?.validate() ?? false) {
      ref.read(authControllerProvider.notifier).signIn(
            _emailCtrl.text.trim(),
            _passCtrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    ref.listen<AsyncValue>(authControllerProvider, (_, next) {
      next.whenOrNull(
        data: (user) {
          if (user != null && mounted) context.go('/home');
        },
        error: (err, _) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$err'), backgroundColor: AppColors.error));
          }
        });
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 64),

              // ── App icon ────────────────────────────────────────────────────
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20)),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.primary,
                  size: 38)),
              const SizedBox(height: 36),

              // ── Headline ─────────────────────────────────────────────────────
              const Text(
                'Welcome back',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryLight,
                  letterSpacing: -0.3)),
              const SizedBox(height: 8),
              const Text(
                'Sign in to access your vault',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  
                  color: AppColors.textSecondaryLight)),
              const SizedBox(height: 40),

              // ── Buttons / Email form ──────────────────────────────────────────
              if (!_showEmailForm) ...[ 
                // Google
                _AuthButton(
                  onTap: () {
                    ref.read(authControllerProvider.notifier).signIn(
                          'sarah.kapur@gmail.com',
                          'password123');
                  },
                  outlined: true,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _GoogleIcon(),
                      const SizedBox(width: 10),
                      const Text(
                        'Continue with Google',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight)),
                    ])),
                const SizedBox(height: 12),

                // Sign in with Email
                _AuthButton(
                  onTap: () => setState(() => _showEmailForm = true),
                  outlined: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/images/Icons/Email.svg',
                        width: 20,
                        height: 20,
                        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn)),
                      const SizedBox(width: 10),
                      const Text(
                        'Sign in with Email',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                    ])),
              ] else ...[
                // ── Email + Password form ───────────────────────────────────────
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Email Address',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondaryLight)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimaryLight),
                        decoration: const InputDecoration(hintText: 'name@example.com'),
                        validator: (v) {
                          if (v == null || v.isEmpty || !v.contains('@')) return 'Enter a valid email';
                          return null;
                        }),
                      const SizedBox(height: 20),
                      Text(
                        'Password',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondaryLight)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submitEmail(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimaryLight),
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: AppColors.textMutedLight),
                            onPressed: () => setState(() => _obscure = !_obscure))),
                        validator: (v) {
                          if (v == null || v.length < 6) return 'At least 6 characters';
                          return null;
                        }),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                          onPressed: authState.isLoading ? null : _submitEmail,
                          child: authState.isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('Sign In', style: TextStyle(fontFamily: 'Roboto',  fontWeight: FontWeight.w600)))),
                      const SizedBox(height: 14),
                      Center(
                        child: TextButton(
                          onPressed: () => setState(() => _showEmailForm = false),
                          child: Text(
                            '← Back to options',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)))),
                    ])),
              ],

              // ── Register link ─────────────────────────────────────────────────
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondaryLight)),
                  GestureDetector(
                    onTap: () => context.go('/register'),
                    child: Text(
                      'Register',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700))),
                ]),

              // ── Push legal to bottom ──────────────────────────────────────────
              const Spacer(),

              // ── Legal footer ──────────────────────────────────────────────────
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: 'By continuing, you agree to our ',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondaryLight),
                  children: const [
                    TextSpan(
                      text: 'Terms of Service',
                      style: TextStyle(
                        color: AppColors.textPrimaryLight,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500)),
                    TextSpan(text: ' and\n'),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: TextStyle(
                        color: AppColors.textPrimaryLight,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500)),
                  ])),
              const SizedBox(height: 28),
            ]))));
  }
}

// ── Helper widgets ─────────────────────────────────────────────────────────────

class _AuthButton extends StatelessWidget {
  final Widget child;
  final bool outlined;
  final VoidCallback onTap;

  const _AuthButton({
    required this.child,
    required this.outlined,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: outlined
          ? OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.outlineLight, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: EdgeInsets.zero),
              child: child)
          : ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: EdgeInsets.zero),
              child: child));
  }
}

class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/images/Icons/google.svg',
      width: 24,
      height: 24);
  }
}
