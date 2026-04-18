import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class AnimalDetailScreen extends StatefulWidget {
  final String animalId;
  const AnimalDetailScreen({super.key, required this.animalId});

  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final animal = state.animals.firstWhere(
      (a) => a.id == widget.animalId,
      orElse: () => state.animals.first,
    );

    // Determine status color and label
    final bool isCrit = animal.status.contains('Cực kỳ') || animal.status.contains('nghiêm trọng') || animal.id == '1';
    final bool isEnd = animal.status.contains('Nguy cấp') && !isCrit;
    final Color statusColor = isCrit || isEnd ? const Color(0xFFFF5252) : const Color(0xFFF4C41A);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0B),
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // --- 1. HERO IMAGE HEADER ---
              SliverAppBar(
                expandedHeight: 480,
                pinned: true,
                stretch: true,
                backgroundColor: const Color(0xFF0D0D0B),
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      RepaintBoundary(
                        child: AppImage(imagePath: animal.imagePath, fit: BoxFit.cover),
                      ),
                      // Dark Overlay for text readability
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.2),
                              Colors.transparent,
                              const Color(0xFF0D0D0B).withOpacity(0.8),
                              const Color(0xFF0D0D0B),
                            ],
                            stops: const [0.0, 0.4, 0.8, 1.0],
                          ),
                        ),
                      ),
                      // Info Overlay on Image
                      Positioned(
                        bottom: 40,
                        left: 24,
                        right: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              animal.name.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Montserrat',
                                letterSpacing: 1.5,
                              ),
                            ),
                            Text(
                              '(${animal.scientificName})',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Divider(color: Colors.white12, thickness: 1),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: statusColor.withOpacity(0.35)),
                              ),
                              child: Text(
                                animal.status.toUpperCase(),
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- 2. STICKY TAB BAR ---
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverAppBarDelegate(
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1C),
                      border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TabBar(
                      controller: _tabController,
                      indicatorColor: AppColors.neonYellow,
                      indicatorWeight: 3,
                      indicatorPadding: const EdgeInsets.symmetric(horizontal: 30),
                      labelColor: AppColors.neonYellow,
                      unselectedLabelColor: Colors.white.withOpacity(0.6),
                      labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(text: 'ĐẶC ĐIỂM'),
                        Tab(text: 'ẢNH NHẬN DẠNG'),
                      ],
                    ),
                  ),
                ),
              ),

              // --- 3. TAB CONTENT ---
              SliverFillRemaining(
                child: Container(
                  color: const Color(0xFF0D0D0B),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(animal),
                      _buildGalleryTab(animal),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // --- TOP BAR BUTTONS ---
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _circleActionBtn(Icons.arrow_back_ios_new, () => context.pop()),
                _circleActionBtn(Icons.ios_share, () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleActionBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black38,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white10),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildOverviewTab(Animal animal) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoSection(Icons.map_outlined, 'Khu vực:', animal.habitat),
          const SizedBox(height: 32),
          _infoSection(Icons.description_outlined, 'Đặc điểm:', animal.characteristics),
          const SizedBox(height: 32),
          _infoSection(Icons.warning_amber_rounded, 'Mối đe dọa:', animal.threats, highlight: true),
        ],
      ),
    );
  }

  Widget _infoSection(IconData icon, String title, String content, {bool highlight = false}) {
    final color = highlight ? const Color(0xFFFF5252) : AppColors.neonYellow;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Text(
              title.toUpperCase(),
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08), // Increased from 0.03 for better visibility
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Text(
            content,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
              height: 1.7,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGalleryTab(Animal animal) {
    final images = animal.extraImages.isNotEmpty 
        ? animal.extraImages 
        : [animal.imagePath, animal.imagePath, animal.imagePath];

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: images.length,
      itemBuilder: (context, i) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: AppImage(imagePath: images[i], fit: BoxFit.cover),
          ),
        );
      },
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final Widget _tabBar;

  @override
  double get minExtent => 60;
  @override
  double get maxExtent => 60;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return _tabBar;
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
