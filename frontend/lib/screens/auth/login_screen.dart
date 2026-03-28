import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _showRegister = false;

  // Register fields
  final _nameCtrl      = TextEditingController();
  final _regEmailCtrl  = TextEditingController();
  final _regPassCtrl   = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose(); _passwordCtrl.dispose();
    _nameCtrl.dispose(); _regEmailCtrl.dispose(); _regPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 48),
              _buildLogo(),
              const SizedBox(height: 40),
              _showRegister ? _buildRegisterForm() : _buildLoginForm(),
              const SizedBox(height: 20),
              _buildToggle(),
              const SizedBox(height: 32),
              _buildDivider(),
              const SizedBox(height: 20),
              _buildOAuthButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() => Column(children: [
    Container(
      width: 88, height: 88,
      decoration: BoxDecoration(
        gradient: AppColors.orangeGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [BoxShadow(color: AppColors.orange.withOpacity(.3),
          blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: const Center(child: Text('🐾', style: TextStyle(fontSize: 42))),
    ),
    const SizedBox(height: 14),
    Text('PawCare', style: GoogleFonts.nunito(
      fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.textDark)),
    const SizedBox(height: 4),
    Text('Your pet\'s health companion', style: GoogleFonts.nunito(
      fontSize: 13, color: AppColors.textLight)),
  ]);

  Widget _buildLoginForm() {
    return Consumer<AuthProvider>(builder: (ctx, auth, _) => Form(
      key: _formKey,
      child: Column(children: [
        Text('Welcome back 👋', style: GoogleFonts.nunito(
          fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textDark)),
        const SizedBox(height: 20),
        if (auth.error != null) _buildErrorBanner(auth.error!),
        _buildField(controller: _emailCtrl, label: 'Email',
          icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 12),
        _buildField(controller: _passwordCtrl, label: 'Password',
          icon: Icons.lock_outline, obscure: _obscure,
          suffixIcon: IconButton(
            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: AppColors.textLight, size: 20),
            onPressed: () => setState(() => _obscure = !_obscure),
          )),
        const SizedBox(height: 20),
        _buildSubmitButton(
          label: auth.loading ? 'Signing in…' : 'Sign In',
          loading: auth.loading,
          onTap: () async {
            if (!_formKey.currentState!.validate()) return;
            auth.clearError();
            await auth.login(_emailCtrl.text.trim(), _passwordCtrl.text);
          },
        ),
      ]),
    ));
  }

  Widget _buildRegisterForm() {
    return Consumer<AuthProvider>(builder: (ctx, auth, _) => Column(children: [
      Text('Create account 🐾', style: GoogleFonts.nunito(
        fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textDark)),
      const SizedBox(height: 20),
      if (auth.error != null) _buildErrorBanner(auth.error!),
      _buildField(controller: _nameCtrl, label: 'Full Name',
        icon: Icons.person_outline),
      const SizedBox(height: 12),
      _buildField(controller: _regEmailCtrl, label: 'Email',
        icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
      const SizedBox(height: 12),
      _buildField(controller: _regPassCtrl, label: 'Password (min 8 chars)',
        icon: Icons.lock_outline, obscure: true),
      const SizedBox(height: 20),
      _buildSubmitButton(
        label: auth.loading ? 'Creating account…' : 'Create Account',
        loading: auth.loading,
        onTap: () async {
          auth.clearError();
          await auth.register(
            _nameCtrl.text.trim(),
            _regEmailCtrl.text.trim(),
            _regPassCtrl.text,
          );
        },
      ),
    ]));
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
  }) => TextFormField(
    controller: controller,
    obscureText: obscure,
    keyboardType: keyboardType,
    style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textDark),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.nunito(color: AppColors.textLight, fontSize: 13),
      prefixIcon: Icon(icon, color: AppColors.textLight, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.navBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.navBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.orange, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
  );

  Widget _buildSubmitButton({required String label, required bool loading, required VoidCallback onTap}) =>
    SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: loading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: loading ? null : AppColors.orangeGradient,
            color: loading ? AppColors.navBorder : null,
            borderRadius: BorderRadius.circular(16),
            boxShadow: loading ? null : [BoxShadow(color: AppColors.orange.withOpacity(.3),
              blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: Center(child: loading
            ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(label, style: GoogleFonts.nunito(fontSize: 15,
                fontWeight: FontWeight.w800, color: Colors.white))),
        ),
      ),
    );

  Widget _buildErrorBanner(String msg) => Container(
    width: double.infinity, margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(color: Colors.red.shade50,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.red.shade200)),
    child: Row(children: [
      Icon(Icons.error_outline, color: Colors.red.shade400, size: 16),
      const SizedBox(width: 8),
      Expanded(child: Text(msg, style: GoogleFonts.nunito(
        fontSize: 12, color: Colors.red.shade700))),
    ]),
  );

  Widget _buildToggle() => GestureDetector(
    onTap: () => setState(() {
      _showRegister = !_showRegister;
      context.read<AuthProvider>().clearError();
    }),
    child: RichText(text: TextSpan(
      style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textLight),
      children: [
        TextSpan(text: _showRegister ? 'Already have an account? ' : 'No account yet? '),
        TextSpan(text: _showRegister ? 'Sign in' : 'Register',
          style: GoogleFonts.nunito(fontSize: 13, color: AppColors.orange,
            fontWeight: FontWeight.w700)),
      ],
    )),
  );

  Widget _buildDivider() => Row(children: [
    const Expanded(child: Divider(color: AppColors.navBorder)),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text('or continue with', style: GoogleFonts.nunito(
        fontSize: 12, color: AppColors.textLight))),
    const Expanded(child: Divider(color: AppColors.navBorder)),
  ]);

  Widget _buildOAuthButtons() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _oauthBtn('Google', '🟥', 'google'),
      const SizedBox(width: 12),
      _oauthBtn('GitHub', '⬛', 'github'),
      const SizedBox(width: 12),
      _oauthBtn('Facebook', '🟦', 'facebook'),
    ],
  );

  Widget _oauthBtn(String label, String icon, String provider) =>
    GestureDetector(
      onTap: () => _startOAuth2(provider),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.navBorder),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.04),
            blurRadius: 8, offset: const Offset(0, 2))]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text(label, style: GoogleFonts.nunito(
            fontSize: 12, fontWeight: FontWeight.w700,
            color: AppColors.textDark)),
        ]),
      ),
    );

  Future<void> _startOAuth2(String provider) async {
    // Uses flutter_web_auth_2 to open browser and capture deep-link callback
    // Implementation requires platform-specific setup (iOS Info.plist / Android intent-filter)
    // See: https://pub.dev/packages/flutter_web_auth_2
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('OAuth2 with $provider — configure redirect URI in app settings',
        style: GoogleFonts.nunito()),
      backgroundColor: AppColors.orange,
    ));
  }
}
