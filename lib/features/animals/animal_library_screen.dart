import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class AnimalLibraryScreen extends StatefulWidget {
  const AnimalLibraryScreen({super.key});

  @override
  State<AnimalLibraryScreen> createState() => _AnimalLibraryScreenState();
}

class _AnimalLibraryScreenState extends State<AnimalLibraryScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final filtered = state.animals.where((a) {
      return _searchQuery.isEmpty || a.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header: Back, Title, Search
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    onPressed: () {
                      print('DEBUG: Nút Quay lại được nhấn');
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    },
                  ),
                  const Text(
                    'THƯ VIỆN ĐỘNG VẬT',
                    style: TextStyle(
                      color: AppColors.neonYellow,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.search, color: Colors.white, size: 22),
                    onPressed: () {
                      print('DEBUG: Nút Tìm kiếm được nhấn');
                      context.push('/animal-search');
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.1),
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ),
            ),

            // Filter Icon
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.tune, color: Colors.black, size: 24),
                  onPressed: () {
                    print('DEBUG: Nút Bộ lọc được nhấn');
                    context.push('/animal-search');
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Animals Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 24,
                  childAspectRatio: 0.72,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final animal = filtered[i];
                  return _buildAnimalCard(animal);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimalCard(Animal animal) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: () => context.push('/animals/detail/${animal.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Square Image
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AppImage(imagePath: animal.imagePath, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 12),
            // Title
            Text(
              animal.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                animal.status,
                style: const TextStyle(
                  color: AppColors.neonYellow,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
