import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'widgets/favorite_dialog.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class NewsDetailScreen extends StatelessWidget {
  final String newsId;
  const NewsDetailScreen({super.key, required this.newsId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final news = state.news.firstWhere((n) => n.id == newsId, orElse: () => state.news.first);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Blurred Background Image
          Positioned.fill(
            child: AppImage(imagePath: news.imagePath, fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ),

          // 2. Main Content
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // Custom Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/home');
                            }
                          },
                          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 24),
                        ),
                        IconButton(
                          onPressed: () async {
                             final confirm = await showFavoriteDialog(context, news.title);
                             if (confirm == true) {
                               state.toggleFavorite(news.id);
                             }
                          },
                          icon: Icon(
                            news.isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: news.isFavorite ? const Color(0xFFBEDE61) : Colors.white,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Article Body
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        // Animal Title
                        Text(
                          news.title.toUpperCase(),
                          style: TextStyle(
                            color: const Color(0xFFBEDE61),
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Montserrat',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Ngày ${news.publishedAt.day} tháng ${news.publishedAt.month} năm ${news.publishedAt.year}',
                            style: TextStyle(color: const Color(0xFFBEDE61), fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Structured Text
                        _buildBulletedText(news.content),
                        
                        const SizedBox(height: 48),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Tác giả: Văn Long',
                            style: TextStyle(color: Color(0xFFBEDE61), fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 48),

                        // Suggestions
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'ĐỀ XUẤT BÀI VIẾT NỔI BẬT:',
                            style: TextStyle(color: Color(0xFFBEDE61), fontSize: 14, fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildSuggestion('1. Phát hiện quần thể gấu nâu mới tại Nepal.'),
                        _buildSuggestion('2. Phê duyệt chương trình bảo tồn động vật hoang dã nguy cấp.'),
                        _buildSuggestion('3. Nghi vấn buôn bán khỉ đuôi dài từ Campuchia sang Việt Nam.'),
                        _buildSuggestion('4. Tái thả 12 cá thể tề tề Java về tự nhiên.'),
                        _buildSuggestion('5. Phát động cảnh báo tuyệt chủng của hổ amur.'),
                        
                        const SizedBox(height: 100),
                      ],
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

  Widget _buildBulletedText(String content) {
    // Matching the specific structure from Tin tức 2
    final points = [
      {'key': 'Màu sắc', 'value': 'Toàn thân bao phủ bởi lớp lông màu trắng tinh hoặc kem nhạt.'},
      {'key': 'Đặc điểm khuôn mặt', 'value': 'Tai dựng hướng về phía trước, mặt thẳng và đặc biệt là có chùm râu cằm dài trông rất "đạo mạo".'},
      {'key': 'Vóc dáng', 'value': 'Thân hình cân đối, hiền lành. Trong ảnh, chú dê đang nằm nghỉ ngơi thư giãn trên mặt đất.'},
      {'key': 'Chi tiết thú vị', 'value': 'Chú dê này có đeo một chiếc thẻ tên ghi chữ "LEGOLAS" – tên của chàng cung thủ tiên tộc nổi tiếng trong Chúa tể những chiếc nhẫn. Có lẽ chủ nhân đặt tên này vì bộ lông trắng mướt và vẻ ngoài thanh thoát của nó.'},
    ];

    return Column(
      children: points.map((p) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('• ', style: TextStyle(color: Colors.white, fontSize: 14)),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.6, fontFamily: 'Montserrat'),
                  children: [
                    TextSpan(
                      text: '${p['key']}: ',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                    TextSpan(text: p['value']),
                  ],
                ),
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildSuggestion(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(color: Colors.white60, fontSize: 12),
        ),
      ),
    );
  }
}
