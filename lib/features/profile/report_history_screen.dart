import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';

class ReportHistoryScreen extends StatelessWidget {
  const ReportHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final reports = state.isAdmin 
        ? state.reports 
        : state.reports.where((r) => r.userId == state.currentUser?.id).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/profile');
            }
          },
        ),
        title: const Text(
          'LỊCH SỬ BÁO CÁO',
          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1.1),
        ),
        centerTitle: true,
      ),
      body: reports.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined, color: AppColors.primary.withOpacity(0.1), size: 100),
                  const SizedBox(height: 20),
                  const Text('Bạn chưa có báo cáo nào.', style: TextStyle(color: Colors.white38)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: reports.length,
              itemBuilder: (context, i) {
                final report = reports[i];
                Color statusColor;
                switch (report.status) {
                  case 'Mới':
                  case 'Chờ xử lý':
                    statusColor = AppColors.statusNew;
                    break;
                  case 'Đang xử lý':
                  case 'Đã tiếp nhận':
                    statusColor = AppColors.statusProcessing;
                    break;
                  case 'Đã giải quyết':
                  case 'Thành công':
                    statusColor = AppColors.statusSolved;
                    break;
                  default:
                    statusColor = AppColors.statusRejected;
                }
                
                return GestureDetector(
                  onTap: () => context.push('/reports/detail/${report.id}'),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4)),
                      ],
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          // Left color indicator
                          Container(width: 6, color: statusColor),
                          // Content
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Ngày: ${report.reportedAt.day}/${report.reportedAt.month}/${report.reportedAt.year}',
                                        style: const TextStyle(color: Colors.white38, fontSize: 11),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: statusColor.withOpacity(0.5)),
                                        ),
                                        child: Text(
                                          report.status.toUpperCase(),
                                          style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.w900),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    report.title.toUpperCase(),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    report.description,
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const Spacer(),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      const Text(
                                        'CHI TIẾT',
                                        style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(Icons.arrow_forward_ios, color: AppColors.primary, size: 10),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
