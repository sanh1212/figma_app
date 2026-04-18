import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../data/services/database_service.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final List<TextEditingController> _pinControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _pinFocusNodes = List.generate(6, (_) => FocusNode());
  
  bool _show2FA = false;
  bool _isLoading = false;
  AppUser? _adminUser;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    for (var c in _pinControllers) {
      c.dispose();
    }
    for (var f in _pinFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _onPinChange(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      _pinFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _pinFocusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _doLogin() async {
    setState(() => _isLoading = true);
    
    // Simulate initial login check
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập Email và Mật khẩu')),
      );
      setState(() => _isLoading = false);
      return;
    }

    final db = DatabaseService();
    final user = await db.login(email, password);

    if (user != null && user.role == 'admin') {
      setState(() {
        _adminUser = user;
        _show2FA = true;
        _isLoading = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tài khoản admin không chính xác!'),
          backgroundColor: AppColors.statusNew,
        ),
      );
      setState(() => _isLoading = false);
    }
  }

  void _verify2FA() {
    final pin = _pinControllers.map((c) => c.text).join();
    if (pin == '123456') { // Default mock PIN
      if (_adminUser != null) {
        context.read<AppState>().login(_adminUser!, true);
        context.go('/admin');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mã xác thực không chính xác! (Mặc định: 123456)'),
          backgroundColor: AppColors.statusNew,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Glow
          Positioned(
            top: -100,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.15),
                      AppColors.primary.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _show2FA ? _build2FAView() : _buildLoginView(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginView() {
    return Column(
      key: const ValueKey('login'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Shield Icon
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          ),
          child: const Icon(Icons.shield_outlined, color: AppColors.primary, size: 30),
        ),
        const SizedBox(height: 24),
        const Text(
          'PawTech',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w900,
          ),
        ),
        const Text(
          'Admin Console — Đăng nhập',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 48),
        _buildInputField(
          label: 'Email',
          controller: _emailController,
          icon: Icons.email_outlined,
        ),
        const SizedBox(height: 20),
        _buildInputField(
          label: 'Mật khẩu',
          controller: _passwordController,
          icon: Icons.lock_outline,
          isPassword: true,
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _doLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: _isLoading 
              ? const CircularProgressIndicator(color: Colors.black)
              : const Text('Đăng nhập', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 24),
        TextButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Yêu cầu cấp lại mật khẩu đã được gửi đến quản trị hệ thống.')),
            );
          },
          child: RichText(
            text: const TextSpan(
              text: 'Quên mật khẩu? ',
              style: TextStyle(color: Colors.white54, fontSize: 12),
              children: [
                TextSpan(
                  text: 'Liên hệ IT',
                  style: TextStyle(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 60),
        Text(
          '© 2025 PawTech Admin Console · Phiên bản 2.1.0',
          style: TextStyle(color: Colors.white10, fontSize: 10),
        ),
        TextButton(
          onPressed: () => context.go('/login'),
          child: const Text('Login page', style: TextStyle(color: AppColors.primary, fontSize: 12)),
        ),
      ],
    );
  }

  Widget _build2FAView() {
    return Column(
      key: const ValueKey('2fa'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          ),
          child: const Icon(Icons.shield_outlined, color: AppColors.primary, size: 30),
        ),
        const SizedBox(height: 24),
        const Text(
          'Xác thực 2 bước',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Nhập mã 6 chữ số từ ứng dụng\nGoogle Authenticator / Authy',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 48),
        
        // Target Email indicator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.smartphone, color: AppColors.primary, size: 16),
              const SizedBox(width: 8),
              Text(
                'Đang xác thực: ${_emailController.text}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        
        // PIN Fields
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (index) => _buildPinBox(index)),
        ),
        const SizedBox(height: 32),
        
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _verify2FA,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.1),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Xác nhận'),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.refresh, color: AppColors.primary, size: 14),
            SizedBox(width: 4),
            Text('Mã hết hạn sau ', style: TextStyle(color: Colors.white54, fontSize: 12)),
            Text('02:45', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
            Text(' · Gửi lại', style: TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 48),
        TextButton.icon(
          onPressed: () => setState(() => _show2FA = false),
          icon: const Icon(Icons.arrow_back, size: 16),
          label: const Text('Quay lại đăng nhập', style: TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            fillColor: const Color(0xFF151715),
            prefixIcon: Icon(icon, color: Colors.white38, size: 20),
            hintText: '••••••••',
            hintStyle: const TextStyle(color: Colors.white10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  Widget _buildPinBox(int index) {
    return Container(
      width: 45,
      height: 55,
      decoration: BoxDecoration(
        color: const Color(0xFF151715),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: TextField(
        controller: _pinControllers[index],
        focusNode: _pinFocusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
          fillColor: Colors.transparent,
        ),
        onChanged: (v) => _onPinChange(v, index),
      ),
    );
  }
}
