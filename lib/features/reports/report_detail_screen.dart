import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class ReportDetailScreen extends StatefulWidget {
  final String reportId;
  const ReportDetailScreen({super.key, required this.reportId});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  bool _showStatusUpdate = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final report = state.reports.firstWhere(
      (r) => r.id == widget.reportId,
      orElse: () => state.reports.first,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Text(
                report.code,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(width: 8),
              _StatusTag(label: report.status == 'Mới' ? 'Mới' : report.status),
              const SizedBox(width: 6),
              _SeverityTag(severity: report.severity),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search), 
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chức năng tìm kiếm vết báo cáo sẽ sớm ra mắt!')),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
              ),
              child: ClipOval(
                child: AppImage(
                  imagePath: state.currentUser?.avatarPath ?? 'img/logo.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              report.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                _ActionButton(
                  icon: Icons.map_outlined, 
                  label: 'Bản đồ',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đang mở bản đồ vị trí báo cáo...')),
                    );
                  },
                ),
                const SizedBox(width: 12),
                _ActionButton(
                  icon: Icons.update,
                  label: 'Cập nhật',
                  filled: true,
                  onTap: () => setState(() => _showStatusUpdate = true),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ActionButton(
              icon: Icons.send,
              label: 'Chuyển cơ quan',
              color: AppColors.primary,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã gửi yêu cầu chuyển hồ sơ sang cơ quan chức năng.')),
                );
              },
            ),
            const SizedBox(height: 20),

            // Evidence
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bằng chứng (${report.evidenceCount} file)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Evidence grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.5,
                    children: report.imagePath != null
                        ? [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: AppImage(imagePath: report.imagePath!),
                            ),
                          ]
                        : List.generate(
                            report.evidenceCount > 4 ? 4 : report.evidenceCount,
                            (i) => Container(
                              decoration: BoxDecoration(
                                color: AppColors.cardDark,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.image, color: AppColors.primary.withOpacity(0.5), size: 32),
                                  const SizedBox(height: 4),
                                  Text('${(i + 1) * 1.8}MB',
                                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                ],
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(
                    3,
                    (i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              [
                                'Bẫy kẹp phát hiện trên đường mòn',
                                'Khu vực rừng nơi phát hiện bẫy',
                                'Dấu hiệu bẫy đã được sử dụng',
                              ][i],
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Description
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning, color: AppColors.statusNew, size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        'Mô tả vi phạm',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    report.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            // Status update popup
            if (_showStatusUpdate) ...[
              const SizedBox(height: 20),
              _StatusUpdatePanel(
                report: report,
                onClose: () => setState(() => _showStatusUpdate = false),
              ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _StatusUpdatePanel extends StatefulWidget {
  final ViolationReport report;
  final VoidCallback onClose;

  const _StatusUpdatePanel({required this.report, required this.onClose});

  @override
  State<_StatusUpdatePanel> createState() => _StatusUpdatePanelState();
}

class _StatusUpdatePanelState extends State<_StatusUpdatePanel> {
  String _selectedStatus = 'Đang xử lý';

  final List<Map<String, dynamic>> _statuses = [
    {
      'label': 'Mới tiếp nhận',
      'desc': 'Báo cáo chưa được xem xét',
      'icon': Icons.warning_outlined,
      'color': AppColors.statusNew,
    },
    {
      'label': 'Đang xử lý',
      'desc': 'Đang điều tra và xác minh',
      'icon': Icons.sync,
      'color': AppColors.statusProcessing,
    },
    {
      'label': 'Đã chuyển cơ quan',
      'desc': 'Đã gửi cho kiểm lâm/cảnh sát MT',
      'icon': Icons.send,
      'color': AppColors.statusTransferred,
    },
    {
      'label': 'Đã giải quyết',
      'desc': 'Vụ việc đã được xử lý hoàn tất',
      'icon': Icons.check_circle_outline,
      'color': AppColors.statusSolved,
    },
    {
      'label': 'Không xác nhận',
      'desc': 'Báo cáo không có cơ sở xác thực',
      'icon': Icons.delete_outline,
      'color': AppColors.statusRejected,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Trạng thái xử lý',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.textMuted),
                onPressed: widget.onClose,
              ),
            ],
          ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1, // Increased from 1.3 to avoid text overflow
            children: _statuses.take(4).map((s) {
              final selected = _selectedStatus == s['label'];
              return GestureDetector(
                onTap: () => setState(() => _selectedStatus = s['label']),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selected
                        ? (s['color'] as Color).withOpacity(0.2)
                        : AppColors.cardDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? (s['color'] as Color)
                          : AppColors.divider,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(s['icon'] as IconData,
                          color: s['color'] as Color, size: 22),
                      const SizedBox(height: 6),
                      Text(
                        s['label'] as String,
                        style: TextStyle(
                          color: selected ? s['color'] as Color : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        s['desc'] as String,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          // 5th status (full width)
          GestureDetector(
            onTap: () => setState(() => _selectedStatus = 'Không xác nhận'),
            child: Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: _selectedStatus == 'Không xác nhận'
                    ? AppColors.statusRejected.withOpacity(0.15)
                    : AppColors.cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _selectedStatus == 'Không xác nhận'
                      ? AppColors.statusRejected
                      : AppColors.divider,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.delete_outline, color: AppColors.statusRejected, size: 22),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Không xác nhận',
                        style: TextStyle(
                          color: _selectedStatus == 'Không xác nhận'
                              ? AppColors.statusRejected
                              : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const Text(
                        'Báo cáo không có cơ sở xác thực',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                context.read<AppState>().updateReportStatus(widget.report.id, _selectedStatus);
                widget.onClose();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Đã cập nhật trạng thái: $_selectedStatus'),
                    backgroundColor: AppColors.primary,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Lưu trạng thái', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool filled;
  final Color? color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.filled = false,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: filled ? c.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: c, size: 16),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _StatusTag extends StatelessWidget {
  final String label;
  const _StatusTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.statusNew.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.statusNew.withOpacity(0.5)),
      ),
      child: Text(label,
          style: const TextStyle(color: AppColors.statusNew, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class _SeverityTag extends StatelessWidget {
  final String severity;
  const _SeverityTag({required this.severity});

  @override
  Widget build(BuildContext context) {
    final color = severity == 'Cao' ? AppColors.criticalTag : AppColors.statusNew;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text('Mức: $severity',
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}
