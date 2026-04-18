import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

// ==================== ADMIN SHELL ====================
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _selectedIndex = 0;

  final List<_SidebarItem> _items = [
    _SidebarItem(icon: Icons.dashboard, label: 'Tổng quan'),
    _SidebarItem(icon: Icons.bar_chart, label: 'Thống kê'),
    _SidebarItem(icon: Icons.inbox, label: 'Hộp thư báo cáo'),
    _SidebarItem(icon: Icons.view_kanban, label: 'Kanban'),
    _SidebarItem(icon: Icons.archive_outlined, label: 'Kho lưu trữ'),
    _SidebarItem(icon: Icons.pets, label: 'Quản lý động vật'),
    _SidebarItem(icon: Icons.people, label: 'Người dùng'),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;
    final Widget content = _buildContent();

    if (isWide) {
      return Scaffold(
        backgroundColor: AppColors.adminBg,
        body: Row(
          children: [
            // Sidebar
            Container(
              width: 220,
              color: const Color(0xFF0D0F0D),
              child: Column(
                children: [
                  // Logo
                  Container(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(Icons.pets, color: AppColors.primary, size: 28),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('PAWTECH',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                )),
                            Text('Admin Panel',
                                style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: AppColors.divider),
                  // Nav items
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _items.length,
                      itemBuilder: (context, i) {
                        final selected = _selectedIndex == i;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedIndex = i),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary.withOpacity(0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: selected
                                  ? Border.all(color: AppColors.primary.withOpacity(0.3))
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Icon(_items[i].icon,
                                    color: selected ? AppColors.primary : AppColors.textMuted,
                                    size: 20),
                                const SizedBox(width: 12),
                                Text(_items[i].label,
                                    style: TextStyle(
                                      color: selected ? AppColors.primary : AppColors.textSecondary,
                                      fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                      fontSize: 14,
                                    )),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Logout
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextButton.icon(
                      onPressed: () {
                        context.read<AppState>().logout();
                        context.go('/login');
                      },
                      icon: const Icon(Icons.logout, color: AppColors.textMuted, size: 18),
                      label: const Text('Đăng xuất', style: TextStyle(color: AppColors.textMuted)),
                    ),
                  ),
                ],
              ),
            ),
            // Main content
            Expanded(child: content),
          ],
        ),
      );
    } else {
      return Scaffold(
        backgroundColor: AppColors.adminBg,
        // Remove the AppBar here to avoid duplicate menu bars
        body: content,
      );
    }
  }

  void _showDrawer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D0F0D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.pets, color: AppColors.primary),
                const SizedBox(width: 10),
                const Text('Menu Quản trị', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
          ),
          const Divider(color: AppColors.divider),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _items.length,
              itemBuilder: (context, i) => ListTile(
                leading: Icon(_items[i].icon, color: _selectedIndex == i ? AppColors.primary : AppColors.textMuted),
                title: Text(_items[i].label, style: TextStyle(color: _selectedIndex == i ? AppColors.primary : Colors.white)),
                selected: _selectedIndex == i,
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _selectedIndex = i);
                },
              ),
            ),
          ),
          const Divider(color: AppColors.divider),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Đăng xuất', style: TextStyle(color: Colors.redAccent)),
            onTap: () {
              Navigator.pop(ctx);
              context.read<AppState>().logout();
              context.go('/login');
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0: return _AdminOverview(onSeeStats: () => setState(() => _selectedIndex = 1));
      case 1: return const _AdminStats();
      case 2: return const _AdminReportInbox();
      case 3: return const _AdminKanban();
      case 4: return const _AdminArchive();
      case 5: return const _AdminAnimals();
      case 6: return const _AdminUsers();
      default: return _AdminOverview(onSeeStats: () => setState(() => _selectedIndex = 1));
    }
  }
}

class _SidebarItem {
  final IconData icon;
  final String label;
  const _SidebarItem({required this.icon, required this.label});
}

// ==================== TOP BAR ====================
class _AdminTopBar extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _AdminTopBar({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width <= 800;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF0D0F0D),
        border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (isMobile)
              IconButton(
                icon: const Icon(Icons.menu, color: AppColors.primary),
                onPressed: () {
                  final state = context.findAncestorStateOfType<_AdminShellState>();
                  state?._showDrawer(context);
                },
              )
            else
              const Icon(Icons.menu, color: AppColors.textMuted),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.textMuted, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        onChanged: (v) {
                          if (title == 'Quản lý Thư viện Động vật') {
                            context.read<AppState>().setAdminAnimalSearch(v);
                          } else if (title == 'Hộp thư báo cáo' || title == 'Kanban - Báo cáo vi phạm') {
                            context.read<AppState>().setAdminReportSearch(v);
                          }
                        },
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: const InputDecoration(
                          hintText: 'Tìm...',
                          hintStyle: TextStyle(color: AppColors.textMuted),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Stack(
                children: [
                  const Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.statusNew,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Bạn có 3 báo cáo mới chưa xử lý.')),
                );
              },
            ),
            IconButton(
              icon: const CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.surface,
                child: Icon(Icons.person, color: AppColors.textSecondary, size: 18),
              ),
              onPressed: () {
                final user = context.read<AppState>().currentUser;
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.surface,
                    title: const Text('Admin Profile', style: TextStyle(color: Colors.white)),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.account_circle, size: 64, color: AppColors.primary),
                        const SizedBox(height: 16),
                        Text(user?.name ?? 'Admin', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        Text(user?.email ?? '', style: const TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng')),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== OVERVIEW ====================
class _AdminOverview extends StatelessWidget {
  final VoidCallback onSeeStats;
  const _AdminOverview({required this.onSeeStats});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(
      children: [
        const _AdminTopBar(title: 'Tổng quan hệ thống'),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    const Text(
                      'Tổng quan hệ thống',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Thứ Sáu, 10 Tháng 4, 2026',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 20),
                // Stats grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth > 600 ? 4 : 2;
                    return GridView.count(
                      crossAxisCount: cols,
                      childAspectRatio: cols == 4 ? 1.4 : 1.3, // Reduced ratio to give more height for content
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _StatCard(
                          icon: Icons.people,
                          value: '${state.users.length}',
                          label: 'Tổng Người dùng',
                          trend: '+',
                          iconColor: const Color(0xFF4FC3F7),
                        ),
                        _StatCard(
                          icon: Icons.article,
                          value: '${state.news.length}',
                          label: 'Bài báo đã đăng',
                          trend: '+',
                          iconColor: const Color(0xFF81C784),
                        ),
                        _StatCard(
                          icon: Icons.warning,
                          value: '${state.reports.length}',
                          label: 'Báo cáo vi phạm',
                          trend: state.reports.where((r) => r.status == 'Mới').isNotEmpty ? '+' : '-',
                          iconColor: AppColors.statusNew,
                        ),
                        _StatCard(
                          icon: Icons.pets,
                          value: '${state.animals.length}',
                          label: 'Loài động vật',
                          trend: '+',
                          iconColor: const Color(0xFFBA68C8),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                // Chart
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Lượt truy cập',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          TextButton(
                            onPressed: onSeeStats,
                            child: const Text('Xem chi tiết →',
                                style: TextStyle(color: AppColors.primary, fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 160,
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (value) => FlLine(
                                color: AppColors.divider,
                                strokeWidth: 0.5,
                              ),
                            ),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, _) {
                                    const labels = ['T11', 'T12', 'T1', 'T2', 'T3', 'T4'];
                                    if (value.toInt() < labels.length) {
                                      return Text(labels[value.toInt()],
                                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11));
                                    }
                                    return const SizedBox();
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: const [
                                  FlSpot(0, 20),
                                  FlSpot(1, 40),
                                  FlSpot(2, 30),
                                  FlSpot(3, 55),
                                  FlSpot(4, 48),
                                  FlSpot(5, 80),
                                ],
                                isCurved: true,
                                color: AppColors.primary,
                                barWidth: 2,
                                isStrokeCapRound: true,
                                belowBarData: BarAreaData(
                                  show: true,
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      AppColors.primary.withOpacity(0.3),
                                      AppColors.primary.withOpacity(0),
                                    ],
                                  ),
                                ),
                                dotData: const FlDotData(show: false),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Today's status
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Trạng thái hôm nay',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 16),
                      _StatusBar(label: 'User hiện có', value: state.users.length, total: state.users.length + 5, color: Colors.blue),
                      const SizedBox(height: 12),
                      _StatusBar(label: 'Báo cáo mới', value: state.reports.where((r) => r.status == 'Mới').length, total: state.reports.length + 1, color: AppColors.statusNew),
                      const SizedBox(height: 12),
                      _StatusBar(label: 'Động vật', value: state.animals.length, total: state.animals.length + 10, color: AppColors.primary),
                    ],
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

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final String trend;
  final Color iconColor;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.trend,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 24),
              Icon(
                trend == '+' ? Icons.trending_up : Icons.trending_down,
                color: trend == '+' ? AppColors.statusSolved : AppColors.statusNew,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 8), // Replaced Spacer with fixed spacing for stability
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  final String label;
  final int value;
  final int total;
  final Color color;

  const _StatusBar({
    required this.label,
    required this.value,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
            Text('$value', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value / total,
            backgroundColor: AppColors.cardDark,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

// ==================== STATS ====================
class _AdminStats extends StatelessWidget {
  const _AdminStats();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _AdminTopBar(title: 'Thống kê & Biểu đồ'),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text('Dashboard Thống kê & Biểu đồ',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                // Pie chart
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Phân loại báo cáo',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 200,
                        child: PieChart(
                          PieChartData(
                            sections: [
                              PieChartSectionData(
                                color: AppColors.statusNew,
                                value: 35,
                                title: 'Săn bắt\n35%',
                                radius: 80,
                                titleStyle: const TextStyle(
                                    color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              PieChartSectionData(
                                color: AppColors.criticalTag,
                                value: 25,
                                title: 'Buôn bán\n25%',
                                radius: 80,
                                titleStyle: const TextStyle(
                                    color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              PieChartSectionData(
                                color: AppColors.primary,
                                value: 20,
                                title: 'Phá rừng\n20%',
                                radius: 80,
                                titleStyle: const TextStyle(
                                    color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              PieChartSectionData(
                                color: AppColors.statusTransferred,
                                value: 20,
                                title: 'Khác\n20%',
                                radius: 80,
                                titleStyle: const TextStyle(
                                    color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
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
      ],
    );
  }
}

// ==================== REPORT INBOX ====================
class _AdminReportInbox extends StatefulWidget {
  const _AdminReportInbox();

  @override
  State<_AdminReportInbox> createState() => _AdminReportInboxState();
}

class _AdminReportInboxState extends State<_AdminReportInbox> {
  String _filter = 'Tất cả';

  @override
  Widget build(BuildContext context) {
    final reports = context.watch<AppState>().reports.where((r) {
      final query = context.read<AppState>().adminReportSearch.toLowerCase();
      return r.title.toLowerCase().contains(query) || r.code.toLowerCase().contains(query);
    }).toList();
    final filtered = _filter == 'Tất cả'
        ? reports
        : _filter == 'Đã xử lý'
            ? reports.where((r) => r.status == 'Đã giải quyết' || r.status == 'Không xác nhận').toList()
            : reports.where((r) => r.status == _filter).toList();

    return Column(
      children: [
        const _AdminTopBar(title: 'Hộp thư Báo cáo vi phạm'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Hộp thư Báo cáo vi phạm',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              Text('${reports.where((r) => r.status == 'Mới').length} báo cáo mới cần xem xét',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['Tất cả', 'Mới', 'Đang xử lý', 'Đã xử lý'].map((f) {
                    final count = f == 'Tất cả'
                        ? reports.length
                        : f == 'Đã xử lý'
                            ? reports.where((r) => r.status == 'Đã giải quyết' || r.status == 'Không xác nhận').length
                            : reports.where((r) => r.status == f).length;
                    final selected = _filter == f;
                    return GestureDetector(
                      onTap: () => setState(() => _filter = f),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$f $count',
                          style: TextStyle(
                            color: selected ? Colors.black : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filtered.length,
            itemBuilder: (context, i) {
              final r = filtered[i];
              Color statusColor;
              switch (r.status) {
                case 'Mới': statusColor = AppColors.statusNew; break;
                case 'Đang xử lý': statusColor = AppColors.statusProcessing; break;
                case 'Đã giải quyết': statusColor = AppColors.statusSolved; break;
                default: statusColor = AppColors.statusRejected;
              }
              return GestureDetector(
                onTap: () => context.push('/reports/detail/${r.id}'),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.warning_outlined, color: statusColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(r.code, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                _AdminTag(r.severity, r.severity == 'Nghiêm trọng' ? AppColors.statusNew : AppColors.criticalTag),
                                _AdminTag(r.status, statusColor),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(r.title, 
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                maxLines: 1, 
                                overflow: TextOverflow.ellipsis),
                            Text('${r.type} • ${r.location}', 
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                       Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.visibility_outlined, color: AppColors.textMuted, size: 18),
                            onPressed: () => context.push('/reports/detail/${r.id}'),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Xác nhận xóa'),
                                  content: Text('Xóa báo cáo ${r.code}?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
                                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xóa', style: TextStyle(color: Colors.red))),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                context.read<AppState>().deleteReport(r.id);
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AdminTag extends StatelessWidget {
  final String label;
  final Color color;
  const _AdminTag(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

// ==================== KANBAN ====================
class _AdminKanban extends StatelessWidget {
  const _AdminKanban();

  @override
  Widget build(BuildContext context) {
    final reports = context.watch<AppState>().reports;
    final columns = {
      'Mới': reports.where((r) => r.status == 'Mới').toList(),
      'Đang xử lý': reports.where((r) => r.status == 'Đang xử lý').toList(),
      'Đã giải quyết': reports.where((r) => r.status == 'Đã giải quyết' || r.status == 'Đã chuyển cơ quan').toList(),
      'Không xác nhận': reports.where((r) => r.status == 'Không xác nhận').toList(),
    };

    return Column(
      children: [
        const _AdminTopBar(title: 'Kanban - Báo cáo vi phạm'),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Kanban - Báo cáo vi phạm',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: columns.entries.map((e) {
                Color headerColor;
                switch (e.key) {
                  case 'Mới': headerColor = AppColors.statusNew; break;
                  case 'Đang xử lý': headerColor = AppColors.statusProcessing; break;
                  case 'Đã giải quyết': headerColor = AppColors.statusSolved; break;
                  default: headerColor = AppColors.statusRejected;
                }
                return Container(
                  width: 280,
                  margin: const EdgeInsets.only(right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: headerColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: headerColor.withOpacity(0.4)),
                        ),
                        child: Row(
                          children: [
                            Text(e.key, style: TextStyle(color: headerColor, fontWeight: FontWeight.bold)),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: headerColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text('${e.value.length}',
                                  style: TextStyle(color: headerColor, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...e.value.map((r) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.code, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                            const SizedBox(height: 4),
                            Text(r.title,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                maxLines: 2),
                            const SizedBox(height: 6),
                            Row(children: [
                              const Icon(Icons.location_on_outlined, color: AppColors.textMuted, size: 12),
                              const SizedBox(width: 4),
                              Text(r.location, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                            ]),
                          ],
                        ),
                      )),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

// ==================== ARCHIVE ====================
class _AdminArchive extends StatelessWidget {
  const _AdminArchive();

  @override
  Widget build(BuildContext context) {
    final resolved = context.watch<AppState>().reports.where(
        (r) => r.status == 'Đã giải quyết' || r.status == 'Không xác nhận' || r.status == 'Đã chuyển cơ quan').toList();

    return Column(
      children: [
        const _AdminTopBar(title: 'Kho lưu trữ báo cáo'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Kho lưu trữ báo cáo',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...resolved.map((r) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.archive_outlined, color: AppColors.textMuted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.title,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          Text('${r.code} • ${r.location}',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.statusSolved.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(r.status,
                          style: const TextStyle(
                              color: AppColors.statusSolved, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              )),
            ],
          ),
        ),
      ],
    );
  }
}

// ==================== ANIMALS ====================
class _AdminAnimals extends StatelessWidget {
  const _AdminAnimals();

  @override
  Widget build(BuildContext context) {
    final allAnimals = context.watch<AppState>().animals;
    final animals = allAnimals.where((a) {
      final query = context.read<AppState>().adminAnimalSearch.toLowerCase();
      return a.name.toLowerCase().contains(query) || a.scientificName.toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        const _AdminTopBar(title: 'Quản lý Thư viện Động vật'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              const Text('Quản lý Thư viện Động vật',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => context.push('/animals/add'),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Thêm mới', style: TextStyle(fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 800 ? 4 : constraints.maxWidth > 500 ? 3 : 2;
              return GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: animals.length,
                itemBuilder: (context, i) {
                  final a = animals[i];
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                            child: AppImage(imagePath: a.imagePath),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.name,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              Text(a.status,
                                  style: const TextStyle(color: AppColors.statusNew, fontSize: 11)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, color: AppColors.textMuted, size: 16),
                                    onPressed: () => context.push('/animals/add', extra: a),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                  const SizedBox(width: 8),
                                   IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppColors.statusNew, size: 16),
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text('Xác nhận xóa'),
                                          content: Text('Bạn có chắc muốn xóa loài ${a.name}?'),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
                                            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xóa', style: TextStyle(color: Colors.red))),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        context.read<AppState>().deleteAnimal(a.id);
                                      }
                                    },
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ==================== USERS ====================
class _AdminUsers extends StatelessWidget {
  const _AdminUsers();

  @override
  Widget build(BuildContext context) {
    final users = context.watch<AppState>().users;

    return Column(
      children: [
        const _AdminTopBar(title: 'Quản lý Người dùng'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Danh sách Người dùng',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.person_add_alt_1, color: AppColors.primary),
                onPressed: () => _showAddUserDialog(context),
              ),
              const Spacer(),
              Text('Tổng: ${users.length}',
                  style: const TextStyle(color: AppColors.textMuted)),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: users.length,
            itemBuilder: (context, i) {
              final u = users[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary.withOpacity(0.2),
                      child: Text(u.name.split(' ').last[0],
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.name,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          Text(u.email,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${u.points} điểm',
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Text(u.role,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: AppColors.textMuted),
                      color: AppColors.surface,
                      onSelected: (val) async {
                        if (val == 'role') {
                          final newRole = u.role == 'admin' ? 'user' : 'admin';
                          await context.read<AppState>().changeUserRole(u.id, newRole);
                        } else if (val == 'ban') {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Xác nhận xóa'),
                              content: Text('Xóa tài khoản ${u.name}?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
                                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xóa', style: TextStyle(color: Colors.red))),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await context.read<AppState>().deleteUser(u.id);
                          }
                        }
                      },
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          value: 'role',
                          child: Text(u.role == 'admin' ? 'Hạ quyền xuống User' : 'Nâng quyền lên Admin', style: const TextStyle(color: Colors.white)),
                        ),
                        const PopupMenuItem(
                          value: 'ban',
                          child: Text('Xóa tài khoản',
                              style: TextStyle(color: AppColors.statusNew)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  void _showAddUserDialog(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Thêm người dùng mới', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Tên')),
            TextField(controller: emailController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: passController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Mật khẩu'), obscureText: true),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              final user = AppUser(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameController.text,
                email: emailController.text,
                address: '',
                avatarPath: '',
                points: 0,
                rank: 1,
                role: 'user',
                mainRegion: 'Chưa có',
                reportCount: 0,
                photoCount: 0,
                articleCount: 0,
              );
              await context.read<AppState>().addUser(user, passController.text);
              Navigator.pop(ctx);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }
}
