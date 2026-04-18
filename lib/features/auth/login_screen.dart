import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../data/services/database_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF30302C),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Proportion based on the source design (393x852)
          return Container(
            width: double.infinity,
            height: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(),
            child: Stack(
              children: [
                // Background Image
                Positioned.fill(
                  child: Image.asset(
                    'img/login.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF30302C),
                      child: const Center(
                        child: Icon(
                          Icons.forest,
                          color: Colors.white24,
                          size: 100,
                        ),
                      ),
                    ),
                  ),
                ),

                // Dark Translucent Overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                    ),
                  ),
                ),

                // Back Button
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 20,
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white70,
                      size: 20,
                    ),
                    onPressed: () => context.go('/auth'),
                  ),
                ),

                // Form Content
                Center(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Title
                          const Text(
                            'Login',
                            style: TextStyle(
                              color: Color(0xFFBEDE61),
                              fontSize: 32,
                              fontStyle: FontStyle.italic,
                              fontFamily: 'Montserrat',
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 48),

                          // Email Field
                          _buildPremiumField(
                            controller: _emailController,
                            hint: 'Enter your email',
                            icon: Icons.email_outlined,
                          ),
                          const SizedBox(height: 20),

                          // Password Field
                          _buildPremiumField(
                            controller: _passwordController,
                            hint: 'Enter Password',
                            icon: Icons.lock_outline,
                            isPassword: true,
                            obscureText: _obscurePassword,
                            togglePassword: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          const SizedBox(height: 48),

                          // Login Button
                          SizedBox(
                            width: 215,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _isLoading
                                  ? null
                                  : () => _doLogin(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.black,
                                      ),
                                    )
                                  : const Text(
                                      'Login',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontStyle: FontStyle.italic,
                                        fontFamily: 'Montserrat',
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Links
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Don’t have an account?',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  fontFamily: 'Montserrat',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => context.go('/register'),
                                child: const Text(
                                  'Register now',
                                  style: TextStyle(
                                    color: Color(0xFFEBFE1C),
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    fontFamily: 'Montserrat',
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),

                          // Admin Link
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () => context.go('/admin/login'),
                              child: const Text(
                                'Admin now',
                                style: TextStyle(
                                  color: Color(0xFFEBFE1C),
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  fontFamily: 'Montserrat',
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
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
        },
      ),
    );
  }

  Widget _buildPremiumField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? togglePassword,
  }) {
    return Container(
      width: 260,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0x3F857E7E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3F000000),
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword && obscureText,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Colors.white38,
            fontSize: 12,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(icon, color: Colors.white38, size: 18),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscureText ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white38,
                    size: 18,
                  ),
                  onPressed: togglePassword,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  // ─── Quên mật khẩu — 3 bước ──────────────────────────────────────────────
  void _showForgotPasswordDialog(BuildContext context) {
    final emailCtrl = TextEditingController();
    final otpCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();

    int step = 0;
    bool isLoading = false;
    String? verifiedEmail;
    final fakeOtp = (100000 + DateTime.now().millisecondsSinceEpoch % 900000)
        .toString()
        .substring(0, 6);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDS) {
          Widget dialogContent;

          // ─── Step 0: Nhập Email ─────────────────────────────────
          if (step == 0) {
            dialogContent = AlertDialog(
              backgroundColor: const Color(0xFF1A2B1A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: _forgotHeader(
                Icons.lock_reset,
                'Quên mật khẩu',
                'Nhập email tài khoản của bạn',
              ),
              content: _dialogField(
                emailCtrl,
                'email@example.com',
                keyboardType: TextInputType.emailAddress,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Hủy',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
                _primaryBtn(isLoading, 'Tiếp tục', () async {
                  final email = emailCtrl.text.trim();
                  if (!email.contains('@')) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Email không hợp lệ')),
                    );
                    return;
                  }
                  setDS(() => isLoading = true);
                  final exists = await DatabaseService().checkEmailExists(
                    email,
                  );
                  setDS(() => isLoading = false);
                  if (exists) {
                    verifiedEmail = email;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '📧 Mã OTP đã gửi đến $email  (Demo: $fakeOtp)',
                        ),
                        backgroundColor: AppColors.statusSolved,
                        duration: const Duration(seconds: 8),
                      ),
                    );
                    setDS(() => step = 1);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('❌ Email này chưa được đăng ký!'),
                        backgroundColor: AppColors.statusNew,
                      ),
                    );
                  }
                }),
              ],
            );
          }
          // ─── Step 1: Nhập OTP ───────────────────────────────────
          else if (step == 1) {
            dialogContent = AlertDialog(
              backgroundColor: const Color(0xFF1A2B1A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: _forgotHeader(
                Icons.verified_outlined,
                'Nhập mã OTP',
                'Mã 6 số đã gửi đến\n$verifiedEmail',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: otpCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    autofocus: true,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      letterSpacing: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '------',
                      hintStyle: const TextStyle(
                        color: Colors.white12,
                        letterSpacing: 10,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setDS(() => step = 0),
                    child: const Text(
                      '← Quay lại',
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Hủy',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
                _primaryBtn(false, 'Xác nhận', () {
                  if (otpCtrl.text.trim() == fakeOtp) {
                    setDS(() => step = 2);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('❌ Mã OTP không chính xác!'),
                        backgroundColor: AppColors.statusNew,
                      ),
                    );
                  }
                }),
              ],
            );
          }
          // ─── Step 2: Đặt mật khẩu mới ──────────────────────────
          else {
            dialogContent = AlertDialog(
              backgroundColor: const Color(0xFF1A2B1A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: _forgotHeader(
                Icons.lock_open,
                'Mật khẩu mới',
                'Tối thiểu 6 ký tự',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dialogField(newPassCtrl, 'Mật khẩu mới', isObscure: true),
                  const SizedBox(height: 12),
                  _dialogField(
                    confirmPassCtrl,
                    'Xác nhận mật khẩu',
                    isObscure: true,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Hủy',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
                _primaryBtn(isLoading, 'Lưu mật khẩu', () async {
                  final newPass = newPassCtrl.text;
                  if (newPass.length < 6) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Mật khẩu phải có ít nhất 6 ký tự!'),
                      ),
                    );
                    return;
                  }
                  if (newPass != confirmPassCtrl.text) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Mật khẩu xác nhận không khớp!'),
                      ),
                    );
                    return;
                  }
                  setDS(() => isLoading = true);
                  final ok = await DatabaseService().resetPassword(
                    verifiedEmail!,
                    newPass,
                  );
                  setDS(() => isLoading = false);
                  if (ok) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          '✅ Đặt lại mật khẩu thành công! Hãy đăng nhập lại.',
                        ),
                        backgroundColor: AppColors.statusSolved,
                        duration: Duration(seconds: 4),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Lỗi hệ thống, vui lòng thử lại.'),
                        backgroundColor: AppColors.statusNew,
                      ),
                    );
                  }
                }),
              ],
            );
          }
          return dialogContent;
        },
      ),
    );
  }

  Widget _forgotHeader(IconData icon, String title, String subtitle) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withValues(alpha: 0.15),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
          ),
          child: Icon(icon, color: AppColors.primary, size: 26),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _dialogField(
    TextEditingController ctrl,
    String hint, {
    bool isObscure = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: isObscure,
      keyboardType: keyboardType,
      autofocus: !isObscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
        prefixIcon: Icon(
          isObscure ? Icons.lock_outline : Icons.email_outlined,
          color: Colors.white38,
          size: 20,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }

  ElevatedButton _primaryBtn(
    bool loading,
    String label,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.black,
              ),
            )
          : Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
  // ─────────────────────────────────────────────────────────────────────────────

  Future<void> _doLogin(BuildContext context) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập Email và Mật khẩu')),
      );
      return;
    }

    final db = DatabaseService();
    final user = await db.login(email, password);

    if (user != null) {
      if (user.role == 'admin') {
        _showOtpDialog(context, user);
      } else {
        context.read<AppState>().login(user, false);
        context.go('/home');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tài khoản hoặc mật khẩu không chính xác!'),
          backgroundColor: AppColors.statusNew,
        ),
      );
    }
  }

  Future<void> _doSocialLogin(BuildContext context, String provider) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    await Future.delayed(const Duration(seconds: 2));

    if (context.mounted) {
      Navigator.pop(context); // Pop loading

      final mockUser = AppUser(
        id: 'social-${DateTime.now().millisecondsSinceEpoch}',
        name: 'Người dùng $provider',
        email: 'social@example.com',
        address: 'Vietnam',
        avatarPath: '',
        points: 0,
        rank: 1,
        role: 'user',
        mainRegion: 'VN',
        reportCount: 0,
        photoCount: 0,
        articleCount: 0,
      );

      context.read<AppState>().login(mockUser, false);
      context.go('/home');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đăng nhập thành công qua $provider!')),
      );
    }
  }

  void _showOtpDialog(BuildContext context, AppUser adminUser) {
    final otpController = TextEditingController();

    // Simulate sending OTP
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mã OTP 6 số đã được gửi về email của quản trị viên.'),
        backgroundColor: AppColors.statusSolved,
      ),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Xác thực bảo mật',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Vui lòng nhập mã OTP 6 số đã được gửi về email của bạn (Mã mặc định: 123456)',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Nhập mã 6 số...',
                filled: true,
                fillColor: AppColors.cardDark,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Hủy',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (otpController.text == '123456') {
                Navigator.pop(ctx);
                context.read<AppState>().login(adminUser, true);
                context.go('/admin');
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Mã OTP không chính xác!'),
                    backgroundColor: AppColors.statusNew,
                  ),
                );
              }
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }
}
