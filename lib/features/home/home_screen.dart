import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  final List<String> _tabs = ['Thư viện', 'Tin tức', 'Hoạt động', 'Báo cáo'];
  final CarouselSliderController _animalCarouselController =
      CarouselSliderController();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (!state.isInitialized) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.neonYellow),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Hero Section
            const _HeroSection(),

            // 2. Category Tabs
            _buildCategoryTabs(),

            const SizedBox(height: 16),

            // 3. Featured News Carousel
            if (state.news.isNotEmpty) _NewsCarousel(newsItems: state.news),

            const SizedBox(height: 32),

            // 4. Volunteer Events Section
            if (state.events.isNotEmpty)
              _VolunteerEventsSection(events: state.events),

            const SizedBox(height: 32),

            // 5. Featured Library Carousel
            if (state.animals.isNotEmpty)
              _AnimalLibraryCarousel(
                animals: state.animals,
                controller: _animalCarouselController,
              ),

            const SizedBox(height: 32),

            // 6. Report CTA
            const _ReportCTA(),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_tabs.length, (i) {
          final selected = i == _selectedTab;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedTab = i);
              if (i == 0) context.go('/animals');
              if (i == 1 || i == 2) context.push('/news');
              if (i == 3) context.push('/reports/add');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                _tabs[i],
                style: TextStyle(
                  color: selected ? Colors.white : Colors.white38,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    return Stack(
      children: [
        // Lion Background
        SizedBox(
          height: 540,
          width: double.infinity,
          child: AppImage(imagePath: 'img/sutu.png', fit: BoxFit.cover),
        ),

        // Gradient Vignet - Premium dark fade
        Container(
          height: 540,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.4, 0.7, 1.0],
              colors: [
                Colors.black.withValues(alpha: 0.2),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.5),
                AppColors.background,
              ],
            ),
          ),
        ),

        // Content
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar at top left
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: ClipOval(
                    child: AppImage(
                      imagePath: user?.avatarPath ?? 'img/logo.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(height: 180),

                // Main Title
                const Text(
                  'HÀNH ĐỘNG VÌ\nSỰ SỐNG HOANG DÃ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    letterSpacing: -0.5,
                    fontFamily: 'Montserrat',
                  ),
                ),
                const SizedBox(height: 20),

                // Explorer Button
                ElevatedButton(
                  onPressed: () => context.go('/animals'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neonYellow,
                    foregroundColor: Colors.black,
                    elevation: 12,
                    shadowColor: AppColors.neonYellow.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    'KHÁM PHÁ NGAY!',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _NewsCarousel extends StatelessWidget {
  final List<NewsItem> newsItems;
  const _NewsCarousel({required this.newsItems});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'TIN TỨC NỔI BẬT',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 16),
        CarouselSlider(
          options: CarouselOptions(
            height: 180,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            enlargeCenterPage: true,
            viewportFraction: 0.85,
            enableInfiniteScroll: true,
          ),
          items: newsItems.map((news) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                image: const DecorationImage(
                  image: AssetImage('img/chayrung.jpg'), // Firefighter image
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black.withValues(alpha: 0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                news.title,
                                style: const TextStyle(
                                  color: Color(0xFFBEDE61),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Các vùng ven biển gia tăng tần suất các cơn bão mạnh gây lo ngại cho cư dân tại đây và bảo vệ môi trường...',
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 10,
                                ),
                                maxLines: 2,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.menu_book,
                                    color: Color(0xFFBEDE61),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  const Text(
                                    'READ',
                                    style: TextStyle(
                                      color: Color(0xFFBEDE61),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(
                                    Icons.favorite_border,
                                    color: Colors.white70,
                                    size: 14,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Spacer(flex: 2),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _VolunteerEventsSection extends StatelessWidget {
  final List<VolunteerEvent> events;
  const _VolunteerEventsSection({required this.events});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFBEDE61),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'SỰ KIỆN TÌNH NGUYỆN',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          _buildEventRow(
            'Chương trình bảo tồn tại Vườn quốc gia Côn Đảo - Mùa hè 2025',
            '25/08/2025 - 30/08/2025',
          ),
          const SizedBox(height: 16),
          _buildEventRow(
            'Hoạt động tình nguyện tại Vườn quốc gia Bù Gia Mập và Cát Tiên',
            '25/08/2025 - 30/08/2025',
          ),
          const SizedBox(height: 24),
          Center(
            child: ElevatedButton(
              onPressed: () => context.push('/news'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A552C),
                foregroundColor: const Color(0xFFBEDE61),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                minimumSize: const Size(200, 40),
                elevation: 0,
              ),
              child: const Text(
                'XEM THÊM',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventRow(String title, String date) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: const DecorationImage(
              image: AssetImage('img/vuon.png'), // Volunteer/Forest image
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                date,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFEBFE1C),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'ĐĂNG KÝ',
            style: TextStyle(
              color: Colors.black,
              fontSize: 8,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _AnimalLibraryCarousel extends StatelessWidget {
  final List<Animal> animals;
  final CarouselSliderController controller;
  const _AnimalLibraryCarousel({
    required this.animals,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'THƯ VIỆN NỔI BẬT!',
          style: TextStyle(
            color: Color(0xFFBEDE61),
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: Color(0xFFBEDE61)),
              onPressed: () => controller.previousPage(),
            ),
            Expanded(
              child: CarouselSlider(
                carouselController: controller,
                options: CarouselOptions(
                  height: 200,
                  viewportFraction: 0.5,
                  enlargeCenterPage: true,
                  enableInfiniteScroll: true,
                ),
                items: animals.map((animal) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFFBEDE61),
                        width: 2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AppImage(
                            imagePath: animal.imagePath,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              color: Colors.black54,
                              child: Text(
                                animal.name.toUpperCase(),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: Color(0xFFBEDE61)),
              onPressed: () => controller.nextPage(),
            ),
          ],
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => context.go('/animals'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFBEDE61),
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            elevation: 0,
          ),
          child: const Text(
            'XEM TẤT CẢ',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
        ),
      ],
    );
  }
}

class _ReportCTA extends StatelessWidget {
  const _ReportCTA();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 220,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        image: const DecorationImage(
          image: AssetImage('img/turtle_bg.png'),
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
                colors: [
                  Colors.black.withValues(alpha: 0.4),
                  Colors.black.withValues(alpha: 0.7),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'ĐỘNG VẬT QUÝ HIẾM NGÀY CÀNG BỊ ĐE DỌA VÀ CÓ NGUY CƠ TUYỆT CHỦNG',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Hành động ngay bây giờ!',
                  style: TextStyle(
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => context.push('/reports/add'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF0000),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 14,
                    ),
                  ),
                  child: const Text(
                    'BÁO CÁO VI PHẠM',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      letterSpacing: 1,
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
}
