import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class AnimalSearchScreen extends StatefulWidget {
  const AnimalSearchScreen({super.key});

  @override
  State<AnimalSearchScreen> createState() => _AnimalSearchScreenState();
}

class _AnimalSearchScreenState extends State<AnimalSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedKhuVuc = 'Tất cả';
  String _selectedChungLoai = '';
  
  final List<String> _khuVucOptions = ['Tất cả', 'Miền Bắc', 'Miền Trung', 'Miền Nam', 'Tây Nguyên'];
  final List<String> _chungLoaiOptions = ['Chim', 'Thú có vú', 'Côn trùng quý hiếm', 'Lưỡng cư', 'Bò sát'];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    
    // Filter logic
    final results = state.animals.where((a) {
      final matchesSearch = _searchController.text.isEmpty || 
          a.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          a.scientificName.toLowerCase().contains(_searchController.text.toLowerCase());
      
      final matchesKhuVuc = _selectedKhuVuc == 'Tất cả' || a.habitat.contains(_selectedKhuVuc);
      final matchesChungLoai = _selectedChungLoai.isEmpty || a.genus.contains(_selectedChungLoai);
      
      return matchesSearch && matchesKhuVuc && matchesChungLoai;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  _circleIconBtn(Icons.arrow_back_ios_new, () => context.pop()),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'TÌM KIẾM ĐỘNG VẬT',
                        style: TextStyle(
                          color: AppColors.neonYellow,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 44), // Spacer for balance
                ],
              ),
            ),

            // --- SEARCH BAR ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() {}),
                        style: const TextStyle(color: Colors.black),
                        decoration: const InputDecoration(
                          hintText: 'Nhập tên loài động vật',
                          hintStyle: TextStyle(color: Colors.black26),
                          border: InputBorder.none,
                          icon: Icon(Icons.search, color: Colors.black45),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _filterButton(),
                ],
              ),
            ),

            // --- SUGGESTIONS ---
            if (_searchController.text.isEmpty)
              _buildSuggestions(state),

            const SizedBox(height: 24),

            // --- RESULTS ---
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: results.isEmpty 
                  ? _buildNoResults()
                  : ListView.separated(
                      padding: const EdgeInsets.all(24),
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const Divider(height: 32, color: Colors.black12),
                      itemBuilder: (context, index) {
                        final animal = results[index];
                        return _buildSearchResultItem(animal);
                      },
                    ),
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _filterButton() {
    return GestureDetector(
      onTap: _showFilterSheet,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.tune, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildSuggestions(AppState state) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gợi ý tìm kiếm',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: state.animalSearchHistory.map((s) => _suggestionChip(s)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _suggestionChip(String label) {
    return GestureDetector(
      onTap: () {
        _searchController.text = label;
        setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.neonYellow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildSearchResultItem(Animal animal) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: () => context.push('/animals/detail/${animal.id}'),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          color: Colors.transparent, // Improve tap target and performance
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 70,
                  height: 70,
                  child: AppImage(imagePath: animal.imagePath, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      animal.name,
                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        animal.status,
                        style: const TextStyle(color: Colors.black54, fontSize: 10, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.black12, size: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoResults() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.black12),
          SizedBox(height: 16),
          Text('Không tìm thấy kết quả', style: TextStyle(color: Colors.black38)),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Bộ lọc',
                            style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Khu vực:', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButton<String>(
                      value: _selectedKhuVuc,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: _khuVucOptions.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                      onChanged: (v) {
                        setState(() => _selectedKhuVuc = v!);
                        setModalState(() {});
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Chủng loài:', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _chungLoaiOptions.map((v) {
                      final isSelected = _selectedChungLoai == v;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedChungLoai = isSelected ? '' : v);
                          setModalState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            v,
                            style: TextStyle(
                              color: isSelected ? Colors.black : Colors.black54,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Áp dụng', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _selectedKhuVuc = 'Tất cả';
                              _selectedChungLoai = '';
                            });
                            setModalState(() {});
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black,
                            side: const BorderSide(color: Colors.black12),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Đặt lại'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
        );
      },
    );
  }
}
