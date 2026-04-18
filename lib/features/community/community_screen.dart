import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final users = state.users;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Forest Background
          Positioned.fill(
            child: Image.asset(
              'img/baodom.png', // Using a forest-like image as placeholder
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.2),
                    Colors.black.withValues(alpha: 0.8),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                   // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _CircleIconButton(Icons.arrow_back_ios_new, () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/home');
                          }
                        }),
                        _CircleIconButton(Icons.person_search, () {}),
                      ],
                    ),
                  ),

                  // Top Section: Member List
                  const Text(
                    'THÀNH VIÊN THAM GIA BẢO VỆ\nĐỘNG VẬT',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.neonYellow,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Avatar Gallery
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: (users.length > 5 ? 5 : users.length),
                      itemBuilder: (context, i) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: Column(
                            children: [
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: ClipOval(
                                  child: AppImage(
                                    imagePath: users[i].avatarPath.isNotEmpty ? users[i].avatarPath : 'img/logo.jpg',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                users[i].name.split(' ').last,
                                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Bottom Section: Podium
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.4),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(40),
                        topRight: Radius.circular(40),
                      ),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'BẢNG XẾP HẠNG THÀNH VIÊN TÍCH CỰC',
                          style: TextStyle(color: AppColors.neonYellow, fontSize: 13, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 24),

                        // Podium View (2, 1, 3)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (users.length > 1) _PodiumItem(user: users[1], rank: 2, points: 700),
                            const SizedBox(width: 20),
                            if (users.isNotEmpty) _PodiumItem(user: users[0], rank: 1, points: 1000, isMain: true),
                            const SizedBox(width: 20),
                            if (users.length > 2) _PodiumItem(user: users[2], rank: 3, points: 500),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // Action Buttons - Lime Green Pills
                        _ActionPill('Tham gia nhóm', () {}),
                        const SizedBox(height: 12),
                        _ActionPill('Đặt câu hỏi', () {}),
                        const SizedBox(height: 12),
                        _ActionPill('Mục tiêu thực hiện nhóm', () => context.push('/achievements')),

                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ActionPill(String text, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFBEDE61),
          foregroundColor: Colors.black,
          minimumSize: const Size(double.infinity, 38),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleIconButton(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final AppUser user;
  final int rank;
  final int points;
  final bool isMain;

  const _PodiumItem({required this.user, required this.rank, required this.points, this.isMain = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: isMain ? 90 : 70,
              height: isMain ? 90 : 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1),
              ),
              child: ClipOval(
                child: AppImage(
                  imagePath: user.avatarPath.isNotEmpty ? user.avatarPath : 'img/logo.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isMain ? const Color(0xFFBEDE61) : Colors.white.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    '$rank',
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 10),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          '$points điểm',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
        ),
      ],
    );
  }
}
