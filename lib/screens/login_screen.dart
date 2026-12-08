import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/app_routes.dart';
import 'barber_own_profile_screen.dart';
import 'home_screen.dart';
import 'register_screen.dart';

enum LoginRole { pelanggan, mitraBarber }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const Color _header = Color(0xFF1C1917);
  static const Color _surface = Color(0xFFFAFAF7);
  static const Color _track = Color(0xFFF0ECE5);
  static const Color _label = Color(0xFF6E665E);
  static const Color _secondary = Color(0xFF78716C);
  static const Color _placeholder = Color(0xFFA8A099);
  static const Color _border = Color(0xFFD8D0C4);
  static const Color _divider = Color(0xFFE0D9CE);
  static const Color _dividerText = Color(0xFFA1988E);
  static const Color _primaryButton = Color(0xFF6B6B6B);

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  LoginRole _selectedRole = LoginRole.pelanggan;
  bool _obscurePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan kata sandi wajib diisi')),
      );
      return;
    }
    setState(() => _loading = true);
    final error = await AppState.instance.login(email: email, password: password);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    final isBarber = AppState.instance.isBarber;
    final wantsBarber = _selectedRole == LoginRole.mitraBarber;
    if (wantsBarber && !isBarber) {
      await AppState.instance.logout();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Akun ini bukan akun mitra barber.')),
      );
      return;
    }
    if (!wantsBarber && isBarber) {
      // barber logged in from customer tab - still allow, route to barber
      Navigator.of(context).pushReplacement(
        AppRoutes.pushSmooth(const BarberOwnProfileScreen()),
      );
      return;
    }
    if (isBarber) {
      Navigator.of(context).pushReplacement(
        AppRoutes.pushSmooth(const BarberOwnProfileScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        AppRoutes.pushSmooth(const HomeScreen()),
      );
    }
  }

  void _handleGoogleLogin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Login Google akan segera hadir')),
    );
  }

  void _handleForgotPassword() {}

  void _handleRegister() {
    Navigator.of(context).push(
      AppRoutes.pushSmooth(const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String primaryLabel = _selectedRole == LoginRole.pelanggan
        ? 'Masuk sebagai Pelanggan'
        : 'Masuk sebagai Mitra Barber';

    return Scaffold(
      backgroundColor: _surface,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                decoration: const BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildRoleSelector(),
                    const SizedBox(height: 20),
                    _buildFieldLabel('Email'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _emailController,
                      hint: 'nama@email.com',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    _buildFieldLabel('Kata sandi'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _passwordController,
                      hint: 'Masukkan kata sandi',
                      obscureText: _obscurePassword,
                      trailing: _buildPasswordToggle(),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: _handleForgotPassword,
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            'Lupa kata sandi?',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _label,
                              height: 16 / 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildPrimaryButton(primaryLabel),
                    const SizedBox(height: 28),
                    _buildDivider(),
                    const SizedBox(height: 20),
                    _buildGoogleButton(),
                    const SizedBox(height: 48),
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      color: _header,
      child: Stack(
        children: [
          Positioned(
            top: -48,
            right: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.10),
                  width: 1.3,
                ),
              ),
            ),
          ),
          Positioned(
            top: 20,
            right: -40,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.10),
                  width: 1.3,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 52),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 160),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const SizedBox(height: 24),
                    const Text(
                      'Kembali tampil\nlebih percaya diri.',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 36,
                        height: 1.08,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Masuk untuk mengelola booking dan jadwal grooming Anda.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 22.75 / 14,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      height: 60,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _track,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _RoleTab(
              label: 'Pelanggan',
              selected: _selectedRole == LoginRole.pelanggan,
              onTap: () => setState(() => _selectedRole = LoginRole.pelanggan),
            ),
          ),
          Expanded(
            child: _RoleTab(
              label: 'Mitra Barber',
              selected: _selectedRole == LoginRole.mitraBarber,
              onTap: () => setState(() => _selectedRole = LoginRole.mitraBarber),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        color: _label,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? trailing,
  }) {
    return SizedBox(
      height: 56,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: const TextStyle(
          fontSize: 14,
          height: 20 / 14,
          color: _header,
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: _placeholder,
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          suffixIcon: trailing == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: trailing,
                ),
          suffixIconConstraints: const BoxConstraints(minHeight: 56, minWidth: 0),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _border, width: 1.3),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _label, width: 1.3),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordToggle() {
    return GestureDetector(
      onTap: () => setState(() => _obscurePassword = !_obscurePassword),
      behavior: HitTestBehavior.opaque,
      child: Center(
        widthFactor: 1,
        child: Text(
          _obscurePassword ? 'Lihat' : 'Sembunyikan',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _label,
            height: 16 / 12,
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton(String label) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.10),
              blurRadius: 15,
              offset: Offset(0, 10),
              spreadRadius: -3,
            ),
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.10),
              blurRadius: 6,
              offset: Offset(0, 4),
              spreadRadius: -4,
            ),
          ],
        ),
        child: Material(
          color: _primaryButton,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: _loading ? null : _handleLogin,
            borderRadius: BorderRadius.circular(16),
            child: Center(
              child: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: _divider, height: 1, thickness: 1)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'atau',
            style: TextStyle(
              fontSize: 10,
              height: 15 / 10,
              fontWeight: FontWeight.w600,
              color: _dividerText,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const Expanded(child: Divider(color: _divider, height: 1, thickness: 1)),
      ],
    );
  }

  Widget _buildGoogleButton() {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _border, width: 1.3),
        ),
        child: InkWell(
          onTap: _handleGoogleLogin,
          borderRadius: BorderRadius.circular(16),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'G',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 18,
                  height: 28 / 18,
                  fontWeight: FontWeight.w400,
                  color: _header,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Lanjutkan dengan Google',
                style: TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w600,
                  color: _header,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'Belum punya akun? ',
            style: TextStyle(
              fontSize: 14,
              height: 20 / 14,
              fontWeight: FontWeight.w400,
              color: _secondary,
            ),
          ),
          GestureDetector(
            onTap: _handleRegister,
            behavior: HitTestBehavior.opaque,
            child: const Text(
              'Daftar sekarang',
              style: TextStyle(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w600,
                color: _header,
                decoration: TextDecoration.underline,
                decorationColor: _header,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleTab extends StatelessWidget {
  const _RoleTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.10),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.10),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                    spreadRadius: -1,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w600,
            color: selected ? const Color(0xFF1C1917) : const Color(0xFF78716C),
          ),
        ),
      ),
    );
  }
}
