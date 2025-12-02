import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import 'api_service.dart';
import 'models/user.dart';

class AuthScreen extends StatefulWidget {
  final void Function(AppUser user) onLogin;

  const AuthScreen({super.key, required this.onLogin});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // first page: welcome, second page: login/signup
  bool _showWelcome = true;

  // which auth page
  bool _isLogin = true;

  // login
  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();
  bool _loginObscure = true;

  // sign up
  final _regUsername = TextEditingController();
  final _regEmail = TextEditingController();
  final _regPassword = TextEditingController();
  final _regConfirm = TextEditingController();
  bool _regObscure = true;
  bool _regConfirmObscure = true;
  bool _agreeTerms = false;

  bool _loading = false;

  static const Color accentOrange = Color(0xFFF28A2E);
  static const Color lightText = Color(0xFF7B7B7B);

  @override
  void dispose() {
    _loginEmail.dispose();
    _loginPassword.dispose();
    _regUsername.dispose();
    _regEmail.dispose();
    _regPassword.dispose();
    _regConfirm.dispose();
    super.dispose();
  }

  // ---------- API calls ----------

  Future<void> _doLogin() async {
    if (_loginEmail.text.trim().isEmpty || _loginPassword.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final user = await ApiService.login(
        _loginEmail.text.trim(),
        _loginPassword.text,
      );
      widget.onLogin(user);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Login failed: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _doRegister() async {
    if (_regUsername.text.trim().isEmpty ||
        _regEmail.text.trim().isEmpty ||
        _regPassword.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    if (_regPassword.text.trim().length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 6 characters.'),
        ),
      );
      return;
    }

    if (_regPassword.text != _regConfirm.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match.')));
      return;
    }

    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must agree to the Terms and Conditions.'),
        ),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final user = await ApiService.register(
        _regUsername.text.trim(),
        _regEmail.text.trim(),
        _regPassword.text,
      );
      widget.onLogin(user);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Register failed: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ---------- MAIN BUILD ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FF), // light blue like screenshot
      body: Stack(
        children: [
          SafeArea(
            child: _showWelcome ? _buildWelcomePage() : _buildAuthPage(),
          ),
          if (_loading)
            Container(
              color: const Color(0x26000000),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  // ---------- PAGE 1: WELCOME (hamster + PetPal + Next) ----------

  Widget _buildWelcomePage() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          children: [
            // big image on top
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        fit: BoxFit.cover,
                        image: AssetImage('assets/images/pet_login.jpg'),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // white bottom panel
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // small paw circle
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Color(0xFFE6F0FF),
                    child: Icon(Icons.pets, size: 30, color: accentOrange),
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'PetPal',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: accentOrange,
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Hey! Welcome',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),

                  const Text(
                    'Your little buddy is ready to brighten your day.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: lightText),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        // go to auth page, show Sign Up first like your screenshot
                        setState(() {
                          _showWelcome = false;
                          _isLogin = false;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Next',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- PAGE 2: AUTH (logo + login / signup) ----------

  Widget _buildAuthPage() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 30),

              const CircleAvatar(
                radius: 32,
                backgroundColor: Color(0xFFFFE2C4),
                child: Icon(Icons.pets, size: 36, color: accentOrange),
              ),
              const SizedBox(height: 12),
              const Text(
                'PetPal',
                style: TextStyle(
                  color: accentOrange,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isLogin ? 'Welcome back!' : 'Create your account',
                style: const TextStyle(color: lightText, fontSize: 15),
              ),

              const SizedBox(height: 30),

              Expanded(
                child: SingleChildScrollView(
                  child: _isLogin ? _buildLoginUI() : _buildSignUpUI(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- LOGIN UI ----------

  Widget _buildLoginUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildInput(
          controller: _loginEmail,
          hint: 'Email',
          icon: Icons.email_outlined,
        ),
        const SizedBox(height: 14),
        _buildInput(
          controller: _loginPassword,
          hint: 'Password',
          icon: Icons.lock_outline,
          obscure: _loginObscure,
          suffix: IconButton(
            icon: Icon(
              _loginObscure ? Icons.visibility : Icons.visibility_off,
              color: lightText,
            ),
            onPressed: () => setState(() => _loginObscure = !_loginObscure),
          ),
        ),
        const SizedBox(height: 24),
        _buildButton(text: 'Login', onPressed: _doLogin, enabled: true),
        const SizedBox(height: 20),
        _bottomText(
          normal: "Don't have an account? ",
          link: 'Sign Up',
          onTap: () => setState(() => _isLogin = false),
        ),
      ],
    );
  }

  // ---------- SIGN UP UI ----------

  Widget _buildSignUpUI() {
    final bool passwordTooShort =
        _regPassword.text.isNotEmpty && _regPassword.text.length < 6;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildInput(
          controller: _regUsername,
          hint: 'Username',
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 12),
        _buildInput(
          controller: _regEmail,
          hint: 'Email',
          icon: Icons.email_outlined,
        ),
        const SizedBox(height: 12),
        _buildInput(
          controller: _regPassword,
          hint: 'Password',
          icon: Icons.lock_outline,
          obscure: _regObscure,
          onChanged: (_) => setState(() {}),
          suffix: IconButton(
            icon: Icon(
              _regObscure ? Icons.visibility : Icons.visibility_off,
              color: lightText,
            ),
            onPressed: () => setState(() => _regObscure = !_regObscure),
          ),
        ),
        if (passwordTooShort)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Password must be at least 6 characters.',
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          ),
        const SizedBox(height: 12),
        _buildInput(
          controller: _regConfirm,
          hint: 'Confirm Password',
          icon: Icons.lock_outline,
          obscure: _regConfirmObscure,
          suffix: IconButton(
            icon: Icon(
              _regConfirmObscure ? Icons.visibility : Icons.visibility_off,
              color: lightText,
            ),
            onPressed: () =>
                setState(() => _regConfirmObscure = !_regConfirmObscure),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Checkbox(
              value: _agreeTerms,
              onChanged: (v) => setState(() => _agreeTerms = v ?? false),
              activeColor: accentOrange,
            ),
            const Expanded(
              child: Text(
                'I agree to the Terms and Conditions',
                style: TextStyle(fontSize: 13, color: lightText),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildButton(
          text: 'Sign Up',
          onPressed: _doRegister,
          enabled: _agreeTerms,
        ),
        const SizedBox(height: 20),
        _bottomText(
          normal: 'Already have an account? ',
          link: 'Login',
          onTap: () => setState(() => _isLogin = true),
        ),
      ],
    );
  }

  // ---------- Reusable text field ----------

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    void Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon, color: lightText),
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ---------- Reusable button ----------

  Widget _buildButton({
    required String text,
    required VoidCallback onPressed,
    required bool enabled,
  }) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? accentOrange : Colors.grey.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: enabled ? Colors.white : Colors.white70,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ---------- Bottom text with clickable link ----------

  Widget _bottomText({
    required String normal,
    required String link,
    required VoidCallback onTap,
  }) {
    return Center(
      child: RichText(
        text: TextSpan(
          text: normal,
          style: const TextStyle(color: lightText, fontSize: 14),
          children: [
            TextSpan(
              text: link,
              style: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
              recognizer: TapGestureRecognizer()..onTap = onTap,
            ),
          ],
        ),
      ),
    );
  }
}
