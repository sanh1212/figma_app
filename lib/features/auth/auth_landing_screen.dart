import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class AuthLandingScreen extends StatelessWidget {
  final bool showLogout;
  const AuthLandingScreen({super.key, this.showLogout = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Image
          Positioned.fill(
            child: Image.asset(
              'img/pexels-rinoadamo-34958235.jpg',
              fit: BoxFit.cover,
            ),
          ),
          
          // 2. Dark Overlay for readability
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.3),
            ),
          ),

          // 3. Main Content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Logout Notification Bar
                if (showLogout)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4DAD0).withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'bạn đã đăng xuất',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),

                const Spacer(flex: 2),

                // Logo
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'img/logo.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.eco, size: 80, color: Colors.white),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Welcome Text
                Stack(
                  children: [
                    // Outline/Shadow effect for the red text
                    Text(
                      'Welcom to Pawtech!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 3
                          ..color = Colors.white,
                      ),
                    ),
                    const Text(
                      'Welcom to Pawtech!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
                
                const Text(
                  'Login In App',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 40),

                // Login Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    children: [
                      _buildSocialButton(
                        context: context,
                        text: 'Đăng nhập với Mail',
                        onPressed: () => context.push('/login'),
                        textColor: Colors.black,
                      ),
                      
                      const SizedBox(height: 16),
                      
                      const Row(
                        children: [
                          Expanded(child: Divider(color: Colors.white54, thickness: 1)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'Hoặc',
                              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.white54, thickness: 1)),
                        ],
                      ),
                      
                      const SizedBox(height: 16),

                      _buildSocialButton(
                        context: context,
                        text: 'Đăng nhập với Google',
                        icon: Icons.g_mobiledata,
                        iconColor: Colors.red,
                        onPressed: () {}, // Social login logic
                      ),
                      
                      const SizedBox(height: 12),

                      _buildSocialButton(
                        context: context,
                        text: 'Đăng nhập với Facebook',
                        icon: Icons.facebook,
                        iconColor: Colors.blue,
                        onPressed: () {}, // Social login logic
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 3),

                if (showLogout)
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/auth');
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required BuildContext context,
    required String text,
    required VoidCallback onPressed,
    IconData? icon,
    Color? iconColor,
    Color textColor = Colors.black,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(width: 12),
            ],
            Text(
              text,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
