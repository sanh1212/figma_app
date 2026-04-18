import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../data/services/database_service.dart';

class AddReportScreen extends StatefulWidget {
  const AddReportScreen({super.key});

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Form controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _locationController = TextEditingController();
  final _timeController = TextEditingController();
  final _descController = TextEditingController();
  
  bool _termsAccepted = false;
  XFile? _pickedImage;
  final ImagePicker _picker = ImagePicker();

  final List<String> _selectedBehaviors = [];
  final List<String> _behaviorOptions = [
    'Săn bắt', 'Giam giữ trái phép', 'Ngược đãi', 'Mua'
  ];

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() => _pickedImage = image);
      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  void _nextStep() {
    if (_currentStep < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    }
  }

  Future<void> _submit() async {
    if (_descController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập mô tả chi tiết')),
      );
      return;
    }

    final user = context.read<AppState>().currentUser;
    final report = ViolationReport(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: user?.id,
      code: 'RPT-${(context.read<AppState>().reports.length + 1).toString().padLeft(3, '0')}',
      title: 'Báo cáo từ ${_nameController.text.isEmpty ? "Người dùng" : _nameController.text}',
      description: _descController.text,
      location: _locationController.text,
      type: _selectedBehaviors.isNotEmpty ? _selectedBehaviors.join(', ') : 'Vi phạm chung',
      severity: 'Cao',
      status: 'Mới',
      evidenceCount: _pickedImage != null ? 1 : 0,
      reportedAt: DateTime.now(),
      imagePath: _pickedImage?.path,
    );

    final state = context.read<AppState>();
    final success = await state.addReport(report);

    if (success) {
      if (context.mounted) {
        _nextStep(); // Go to success page
      }
    } else {
      if (context.mounted) {
        final dbError = DatabaseService().lastError ?? 'Unknown database error';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi Database: $dbError'),
            backgroundColor: Colors.redAccent,
            duration: const Duration(seconds: 5),
          ),
        );
        // Fallback for UI flow
        _nextStep();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _currentStep == 0 ? Colors.white : AppColors.background,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildIntroStep(),
          _buildTermsStep(),
          _buildFormStep(),
          _buildSuccessStep(),
        ],
      ),
    );
  }

  // --- STEP 1: INTRO ---
  Widget _buildIntroStep() {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
                  onPressed: () => context.pop(),
                ),
                const Expanded(
                  child: Text(
                    'BÁO CÁO TỘI PHẠM\nXÂM HẠI ĐỘNG VẬT HOANG DÃ',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'img/gautruc.png', 
                height: 250, 
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 250, 
                  color: Colors.grey[200], 
                  child: const Icon(Icons.image, size: 80, color: Colors.grey)
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              children: [
                Text(
                  'BÁO VỆ ĐỘNG VẬT HOANG DÃ\nLÀ BẢO VỆ HỆ SINH THÁI',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 18),
                ),
                SizedBox(height: 24),
                Text(
                  'ĐỪNG IM LẶNG TRƯỚC\nTỘI ÁC!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 24),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF34B600),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('BÁO CÁO NGAY', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- STEP 2: TERMS ---
  Widget _buildTermsStep() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                  onPressed: _prevStep,
                ),
                const Expanded(
                  child: Text(
                    'ĐỒNG Ý ĐIỀU KHOẢN',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 48),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Người gửi báo cáo chịu trách nhiệm về tính xác thực của thông tin.\nKhông gửi thông tin sai sự thật, vu khống hoặc bịa đặt.\nHệ thống có quyền từ chối những báo cáo vi phạm điều khoản.',
                style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.6),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'CAM KẾT BẢO MẬT',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(height: 16),
            const Text(
              'Chúng tôi cam kết bảo mật thông tin cá nhân của bạn.\nThông tin chỉ được sử dụng để xử lý báo cáo và không chia sẻ cho bên thứ ba.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.5),
            ),
            const Spacer(),
            Row(
              children: [
                Checkbox(
                  value: _termsAccepted,
                  onChanged: (v) => setState(() => _termsAccepted = v!),
                  activeColor: AppColors.success,
                  side: const BorderSide(color: Colors.white24, width: 2),
                ),
                const Expanded(
                  child: Text(
                    'Tôi đã đọc và đồng ý với các điều khoản sử dụng',
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _termsAccepted ? _nextStep : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF34B600),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('Đồng Ý', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('VỀ TRANG CHỦ', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- STEP 3: FORM ---
  Widget _buildFormStep() {
    return Column(
      children: [
        Stack(
          children: [
            Image.asset(
              'img/pexels-rinoadamo-34958235.jpg', // Dùng ảnh Rhino làm banner
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 180, color: Colors.grey[900]),
            ),
            Positioned(
              top: 40,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                onPressed: _prevStep,
              ),
            ),
            const Positioned.fill(
              child: Center(
                child: Text(
                  'BÁO CÁO VI PHẠM',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20),
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildFormField('Họ và tên', _nameController)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildFormField('Số điện thoại', _phoneController)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildFormField('Email', _emailController),
                const SizedBox(height: 16),
                _buildFormField('Vị Trí Vi Phạm', _locationController),
                const SizedBox(height: 16),
                _buildFormField('Thời gian vi phạm', _timeController),
                const SizedBox(height: 16),
                _buildFormField('Mô tả', _descController, maxLines: 4),
                const SizedBox(height: 16),
                
                // Image upload
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.file_upload_outlined, color: Colors.white54, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _pickedImage == null ? 'Tải ảnh hoặc video lên' : 'Đã chọn 1 tệp',
                          style: const TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Loại hành vi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 4,
                  children: _behaviorOptions.map((b) => Row(
                    children: [
                      Checkbox(
                        value: _selectedBehaviors.contains(b),
                        onChanged: (v) {
                          setState(() {
                            if (v!) {
                              _selectedBehaviors.add(b);
                            } else {
                              _selectedBehaviors.remove(b);
                            }
                          });
                        },
                        side: const BorderSide(color: Colors.white54),
                        activeColor: AppColors.success,
                      ),
                      Text(b, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  )).toList(),
                ),

                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF34B600),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text('Gửi báo cáo', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- STEP 4: SUCCESS ---
  Widget _buildSuccessStep() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check, color: Colors.white, size: 150),
            const SizedBox(height: 48),
            const Text(
              'Báo cáo của bạn đã được gửi thành công',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/reports'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0000AA),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('Theo dõi báo cáo', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF34B600),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('Về Trang Chủ', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
        ),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            fillColor: Colors.white.withOpacity(0.05),
            filled: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.white12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.white12),
            ),
          ),
        ),
      ],
    );
  }
}
