import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class NewsSearchScreen extends StatefulWidget {
  const NewsSearchScreen({super.key});

  @override
  State<NewsSearchScreen> createState() => _NewsSearchScreenState();
}

class _NewsSearchScreenState extends State<NewsSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedTabIndex = 0;
  final List<String> _tabs = ['Tất cả', 'Mới nhất', 'Chưa xem', 'Đã xem'];
  bool _showResults = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    
    final results = state.news.where((n) {
      final matchesQuery = n.title.toLowerCase().contains(_searchController.text.toLowerCase()) || 
                           n.summary.toLowerCase().contains(_searchController.text.toLowerCase());
      return matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // --- SEARCH HEADER ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                children: [
                  _circleIconBtn(Icons.arrow_back_ios_new, () => context.pop()),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onSubmitted: (v) {
                          if (v.isNotEmpty) {
                            state.addNewsSearch(v);
                            setState(() => _showResults = true);
                          }
                        },
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: const InputDecoration(
                          hintText: 'Nhập nội dung cần tìm kiếm',
                          hintStyle: TextStyle(color: Colors.white24, fontSize: 13),
                          border: InputBorder.none,
                          icon: Icon(Icons.search, color: Colors.white24, size: 18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _showResults 
                  ? _buildResultsView(results)
                  : _buildInitialSearchView(state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleIconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _buildInitialSearchView(AppState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // History
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Text('Lịch sử tìm kiếm', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          ...state.newsSearchHistory.map((s) => _historyItem(s, () => state.removeNewsSearch(s))),
          
          const SizedBox(height: 16),
          Center(
            child: TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white38, size: 16),
              label: const Text('Xem thêm', style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),

          const SizedBox(height: 32),
          
          // Recommendations
          const Text('Bạn có thể thích', style: TextStyle(color: AppColors.neonYellow, fontWeight: FontWeight.w900, fontSize: 14)),
          const SizedBox(height: 16),
          _recItem('Sao La có nguy cơ biến mất'),
          _recItem('Phát hiện vật thể lạ'),
          _recItem('WWF thông báo khẩn cấp'),
          _recItem('Hổ amur có khả năng tuyệt chủng'),
        ],
      ),
    );
  }

  Widget _historyItem(String text, VoidCallback onRemove) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.history, color: Colors.white10, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                _searchController.text = text;
                setState(() => _showResults = true);
              },
              child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white10, size: 16),
            onPressed: onRemove,
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _recItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(width: 4, height: 4, decoration: const BoxDecoration(color: AppColors.neonYellow, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildResultsView(List<NewsItem> results) {
    return Column(
      children: [
        // Tabs
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_tabs.length, (i) {
              final selected = i == _selectedTabIndex;
              return GestureDetector(
                onTap: () => setState(() => _selectedTabIndex = i),
                child: Column(
                  children: [
                    Text(
                      _tabs[i],
                      style: TextStyle(
                        color: selected ? AppColors.neonYellow : Colors.white38,
                        fontWeight: selected ? FontWeight.w900 : FontWeight.w500,
                        fontSize: 11,
                      ),
                    ),
                    if (selected)
                      Container(margin: const EdgeInsets.only(top: 4), width: 12, height: 2, color: AppColors.neonYellow),
                  ],
                ),
              );
            }),
          ),
        ),

        const SizedBox(height: 24),
        
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hiển thị kết quả cho "${_searchController.text}"',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Text(
                'Thay vào đó tìm kiếm "Gấu trúc"',
                style: TextStyle(color: Colors.white24, fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.82,
            ),
            itemCount: results.length,
            itemBuilder: (context, i) {
              final item = results[i];
              return _buildNewsResultCard(item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNewsResultCard(NewsItem item) {
    return GestureDetector(
      onTap: () => context.push('/news/detail/${item.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: AppImage(imagePath: item.imagePath, fit: BoxFit.cover),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.menu, color: AppColors.neonYellow, size: 10),
                          SizedBox(width: 4),
                          Text('READ', style: TextStyle(color: Colors.white24, fontSize: 8, fontWeight: FontWeight.w900)),
                        ],
                      ),
                      Icon(Icons.favorite_border, color: Colors.white.withOpacity(0.2), size: 12),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
