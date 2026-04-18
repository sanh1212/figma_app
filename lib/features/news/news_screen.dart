import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  int _selectedTabIndex = 1; // Default to 'Tin tức'
  final List<String> _tabs = ['Khảo sát', 'Tin tức', 'Hoạt động', 'Mục tiêu'];
  final CarouselSliderController _heroController = CarouselSliderController();
  int _heroIndex = 0;
  bool _isSearchFocused = false;
  List<String> _searchHistory = ['Voi Tây Nguyên', 'Sao La tại Quảng Nam'];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header (Always same)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white60, size: 20),
                    onPressed: () => context.go('/home'),
                  ),
                  Text(
                    'HÀNH ĐỘNG VÌ ĐỘNG VẬT',
                    style: const TextStyle(
                      color: Color(0xFFBEDE61),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.search, color: Colors.white60, size: 24),
                    onPressed: () => context.pushNamed('news_search'),
                  ),
                ],
              ),
            ),

            // Tab Bar Pills (Always same)
            _buildTabs(),

            const SizedBox(height: 24),

            // Main Content Area
            Expanded(
              child: Stack(
                children: [
                  // Actual category view
                  _buildCategoryContent(state),

                  // Search overlay if focused
                  if (_isSearchFocused)
                    Positioned.fill(
                      child: Container(
                        color: AppColors.background.withOpacity(0.95),
                        child: _buildSearchSuggestions(),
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

  Widget _buildCategoryContent(AppState state) {
    // Both News and Activities use the same grid style from Image 18-2
    switch (_selectedTabIndex) {
      case 0: return _buildSurveyView(state);
      case 1: return _buildActionGridTab(state, state.news.where((n) => n.category == 'Tin tức').toList());
      case 2: return _buildActionGridTab(state, state.news.where((n) => n.category == 'Hoạt động').toList(), isActivity: true);
      case 3: return _buildGoalsView(state);
      default: return _buildActionGridTab(state, state.news);
    }
  }

  Widget _buildActionGridTab(AppState state, List<NewsItem> items, {bool isActivity = false}) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero News Carousel (HỔ AMUR style)
          if (items.isNotEmpty)
            _buildActionHeroCarousel(items),

          const SizedBox(height: 32),

          // Main Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              return _buildLargeActionCard(items[i], isActivity: isActivity);
            },
          ),

          const SizedBox(height: 24),

          // "THÊM TIN MỚI" Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: GestureDetector(
              onTap: () => context.push('/news/add'), // Assuming we have or will have this
              child: Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: const DecorationImage(
                    image: AssetImage('img/pexels-rinoadamo-34958235.jpg'), // Mocking a rhino background
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.black.withValues(alpha: 0.3),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'THÊM TIN MỚI',
                        style: TextStyle(
                          color: Color(0xFFF4C41A), // Orange/Yellow
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildLargeActionCard(NewsItem item, {bool isActivity = false}) {
    return GestureDetector(
      onTap: () {
        if (isActivity) {
          context.pushNamed('activity_checklist');
        } else {
          context.push('/news/detail/${item.id}');
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xFF1E1E1B),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AppImage(imagePath: item.imagePath, fit: BoxFit.cover),
            ),
            // Bottom Overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            // Heart Icon
            Positioned(
              bottom: 8,
              right: 8,
              child: Icon(
                item.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: item.isFavorite ? AppColors.neonYellow : Colors.white38,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurveyView(AppState state) {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: state.quizQuestions.length,
      itemBuilder: (context, i) {
        final q = state.quizQuestions[i];
        return GestureDetector(
          onTap: () => context.push('/quiz'),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('KHẢO SÁT #${i + 1}', style: const TextStyle(color: AppColors.neonYellow, fontWeight: FontWeight.w900, fontSize: 10)),
                      const SizedBox(height: 4),
                      Text(q.question, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                ),
                const Icon(Icons.quiz_outlined, color: Colors.white10, size: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGoalsView(AppState state) {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: state.weeklyGoals.length,
      itemBuilder: (context, i) {
        final goal = state.weeklyGoals[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1B),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(
                goal['checked'] ? Icons.check_circle : Icons.circle_outlined,
                color: goal['checked'] ? AppColors.neonYellow : Colors.white10,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  goal['text'],
                  style: TextStyle(
                    color: goal['checked'] ? Colors.white70 : Colors.white38,
                    fontSize: 13,
                    decoration: goal['checked'] ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionHeroCarousel(List<NewsItem> news) {
    return Column(
      children: [
        CarouselSlider(
          carouselController: _heroController,
          options: CarouselOptions(
            height: 220,
            viewportFraction: 0.9,
            enlargeCenterPage: true,
            onPageChanged: (index, _) => setState(() => _heroIndex = index),
          ),
          items: news.take(3).map((item) {
            return GestureDetector(
              onTap: () => context.push('/news/detail/${item.id}'),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  image: const DecorationImage(
                    image: AssetImage('img/logo.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 40,
                      left: 24,
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 30,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4C41A),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title.split(' ').first.toUpperCase(),
                                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, fontFamily: 'Montserrat'),
                              ),
                              Text(
                                item.title,
                                style: const TextStyle(color: Colors.white60, fontSize: 10),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(news.take(3).length, (i) {
            return Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _heroIndex == i ? const Color(0xFFBEDE61) : Colors.white24,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildHeroCarousel(List<NewsItem> news) {
    return Column(
      children: [
        CarouselSlider(
          carouselController: _heroController,
          options: CarouselOptions(
            height: 200,
            viewportFraction: 0.85,
            enlargeCenterPage: true,
            onPageChanged: (index, _) => setState(() => _heroIndex = index),
          ),
          items: news.take(3).map((item) {
            return GestureDetector(
              onTap: () => context.push('/news/detail/${item.id}'),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  image: const DecorationImage(
                    image: AssetImage('img/logo.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                     Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.black.withValues(alpha: 0.1), Colors.black.withValues(alpha: 0.6)],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 24,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title.split(' ').first.toUpperCase(), // Mocking animal name title
                            style: const TextStyle(color: Color(0xFFBEDE61), fontSize: 20, fontWeight: FontWeight.w900),
                          ),
                          Text(
                            item.title,
                            style: const TextStyle(color: Colors.white70, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(news.take(3).length, (i) {
            return Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _heroIndex == i ? const Color(0xFFBEDE61) : Colors.white24,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: List.generate(_tabs.length, (i) {
          final selected = i == _selectedTabIndex;
          return GestureDetector(
            onTap: () => setState(() => _selectedTabIndex = i),
            child: Container(
              margin: const EdgeInsets.only(right: 24),
              child: Column(
                children: [
                  Text(
                    _tabs[i],
                    style: TextStyle(
                      color: selected ? const Color(0xFFF4C41A) : Colors.white60,
                      fontWeight: selected ? FontWeight.w900 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  if (selected)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      height: 2,
                      width: 30,
                      color: const Color(0xFFF4C41A),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildFeaturedGrid(List<Animal> animals) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(child: _buildSmallFeaturedCard(animals[0])),
          const SizedBox(width: 16),
          Expanded(child: _buildSmallFeaturedCard(animals[1])),
        ],
      ),
    );
  }

  Widget _buildSmallFeaturedCard(Animal animal) {
    return GestureDetector(
      onTap: () {
        // Find a news item related to this animal or just use the first news for demo
        context.push('/news/detail/detail_1'); 
      },
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white10),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AppImage(imagePath: animal.imagePath, fit: BoxFit.cover),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 12,
              child: Text(
                animal.name,
                style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewsList(List<NewsItem> news) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: news.length,
      itemBuilder: (context, i) {
        final item = news[i];
        return GestureDetector(
          onTap: () => context.push('/news/detail/${item.id}'),
          child: Container(
            margin: const EdgeInsets.only(bottom: 20),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 70,
                    height: 70,
                    child: AppImage(imagePath: item.imagePath, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.history, color: const Color(0xFFBEDE61), size: 14),
                          const SizedBox(width: 4),
                          Icon(Icons.bookmark_border, color: Colors.white70, size: 14),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchSuggestions() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Lịch sử tìm kiếm', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () => setState(() => _searchHistory.clear()), 
                child: const Text('Xóa tất cả', style: TextStyle(color: Colors.white24, fontSize: 11)),
              ),
            ],
          ),
          ..._searchHistory.map((s) => _suggestionItem(s)),
          const SizedBox(height: 32),
          const Text('Xu hướng tìm kiếm', style: TextStyle(color: AppColors.neonYellow, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.5)),
          const SizedBox(height: 16),
          _trendingItem('Chiến dịch bảo tồn Gấu 2024'),
          _trendingItem('Phát hiện các loài chim quý hiếm'),
          const Spacer(),
          Center(
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white38),
              onPressed: () => setState(() => _isSearchFocused = false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _suggestionItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.history, color: Colors.white10, size: 18),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white54, fontSize: 14))),
          const Icon(Icons.north_west, color: Colors.white10, size: 16),
        ],
      ),
    );
  }

  Widget _trendingItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.trending_up, color: AppColors.neonYellow, size: 16),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final NewsItem news;
  const _NewsCard({required this.news});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/news/detail/${news.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with Category Badge
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: AppImage(imagePath: news.imagePath, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.neonYellow,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        news.category.toUpperCase(),
                        style: const TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    news.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${news.publishedAt.day}/${news.publishedAt.month}',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                      Icon(
                        news.isFavorite ? Icons.bookmark : Icons.bookmark_border,
                        color: news.isFavorite ? AppColors.neonYellow : Colors.white10,
                        size: 16,
                      ),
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
