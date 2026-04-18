import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock notifications list
    final notifications = [
      {
        'title': 'Báo cáo vi phạm RPT-001 đang được xử lý',
        'desc': 'Chúng tôi đã nhận được thông tin về bẫy thú tại Yên Tử và đang cử đội phản ứng nhanh đến kiểm tra. Cảm ơn đóng góp của bạn!',
        'time': '2 giờ trước',
        'isRead': false,
        'icon': Icons.security,
        'color': AppColors.primary,
      },
      {
        'title': 'Sự kiện tình nguyện sắp diễn ra',
        'desc': 'Chương trình bảo tồn tại Vườn quốc gia Côn Đảo sẽ bắt đầu vào ngày 25/08. Đừng bỏ lỡ nhé!',
        'time': '1 ngày trước',
        'isRead': false,
        'icon': Icons.event_available,
        'color': AppColors.safeTag,
      },
      {
        'title': 'Chúc mừng! Bạn đã đạt danh hiệu "Người Bảo Vệ"',
        'desc': 'Với 12 báo cáo vi phạm chính xác trong tháng này, bạn đã thăng cấp và nhận được 1.000 điểm thưởng.',
        'time': '3 ngày trước',
        'isRead': true,
        'icon': Icons.military_tech,
        'color': AppColors.criticalTag,
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).maybePop().then((value) {
            if (!value) context.go('/home');
          }),
        ),
        title: const Text('THÔNG BÁO',
            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tất cả thông báo đã được đánh dấu là đã đọc.')),
              );
            },
            child: const Text('Đánh dấu đã đọc', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, i) {
          final n = notifications[i];
          final isRead = n['isRead'] as bool;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isRead ? AppColors.surface : AppColors.cardDark.withOpacity(0.8),
              borderRadius: BorderRadius.circular(16),
              border: isRead ? Border.all(color: AppColors.divider) : Border.all(color: AppColors.primary.withOpacity(0.5)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: (n['color'] as Color).withOpacity(0.2),
                  child: Icon(n['icon'] as IconData, color: n['color'] as Color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              n['title'] as String,
                              style: TextStyle(
                                color: isRead ? Colors.white70 : Colors.white,
                                fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (!isRead)
                            Container(
                              margin: const EdgeInsets.only(left: 8, top: 4),
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.statusNew,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        n['desc'] as String,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        n['time'] as String,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
