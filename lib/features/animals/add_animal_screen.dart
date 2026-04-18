import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/theme/app_theme.dart';
import '../../data/providers/app_state.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_image.dart';

class AddAnimalScreen extends StatefulWidget {
  final Animal? animal;
  const AddAnimalScreen({super.key, this.animal});

  @override
  State<AddAnimalScreen> createState() => _AddAnimalScreenState();
}

class _AddAnimalScreenState extends State<AddAnimalScreen> {
  final _nameController = TextEditingController();
  final _genusController = TextEditingController();
  final _characteristicsController = TextEditingController();
  final _habitatController = TextEditingController();
  final _threatsController = TextEditingController();
  final _scientificNameController = TextEditingController();
  String _selectedStatus = 'Nguy cấp nghiêm trọng (CR)';
  XFile? _pickedImage;
  List<String> _extraImages = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.animal != null) {
      _nameController.text = widget.animal!.name;
      _scientificNameController.text = widget.animal!.scientificName;
      _genusController.text = widget.animal!.genus;
      _habitatController.text = widget.animal!.habitat;
      _characteristicsController.text = widget.animal!.characteristics;
      _threatsController.text = widget.animal!.threats;
      // Ensure the value exists in options to prevent Dropdown crash
      _selectedStatus = widget.animal!.status;
      if (!_statusOptions.contains(_selectedStatus)) {
        _statusOptions.add(_selectedStatus);
      }
      _extraImages = List.from(widget.animal!.extraImages);
      if (widget.animal!.imagePath.isNotEmpty && !widget.animal!.imagePath.startsWith('http') && !widget.animal!.imagePath.contains('assets')) {
         _pickedImage = XFile(widget.animal!.imagePath);
      }
    }
  }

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

  Future<void> _pickExtraImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _extraImages.addAll(images.map((e) => e.path));
        });
      }
    } catch (e) {
      print('Error picking multi-images: $e');
    }
  }

  final List<String> _statusOptions = [
    'Nguy cấp nghiêm trọng (CR)',
    'Nguy cấp (EN)',
    'Sắp nguy cấp (VU)',
    'Sắp bị đe dọa (NT)',
    'Ít lo ngại (LC)',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.animal != null ? 'Chỉnh sửa động vật' : 'Thêm mới động vật',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Image Picker
            _sectionLabel('Ảnh đại diện'),
            const SizedBox(height: 12),
            _buildMainImagePicker(),
            
            const SizedBox(height: 24),
            
            // Extra Images Picker
            _sectionLabel('Ảnh nhận dạng'),
            const SizedBox(height: 12),
            _buildExtraImagesGrid(),
            
            const SizedBox(height: 32),

            _FormField(label: 'Tên loài:', controller: _nameController, hint: 'Nhập tên loài...'),
            const SizedBox(height: 20),

            _DropdownField(
              label: 'Tình trạng:',
              value: _selectedStatus,
              options: _statusOptions,
              onChanged: (v) => setState(() => _selectedStatus = v!),
            ),
            const SizedBox(height: 20),

            _FormField(label: 'Tên khoa học:', controller: _scientificNameController, hint: 'Tên khoa học...'),
            const SizedBox(height: 20),

            _FormField(label: 'Chủng loài:', controller: _genusController, hint: 'Họ/Chủng loài...'),
            const SizedBox(height: 20),

            _FormField(
              label: 'Mô tả khu vực:', 
              controller: _habitatController, 
              hint: 'Nhập mô tả khu vực...',
            ),
            const SizedBox(height: 20),

            _FormField(
              label: 'Đặc điểm:',
              controller: _characteristicsController,
              hint: 'Nhập mô tả đặc điểm...',
              maxLines: 4,
            ),
            const SizedBox(height: 20),

            _FormField(
              label: 'Mối đe dọa:',
              controller: _threatsController,
              hint: 'Các mối đe dọa...',
              maxLines: 3,
            ),
            const SizedBox(height: 40),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                    ),
                    child: Text(widget.animal != null ? 'Cập nhật' : 'Thêm mới', 
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reset,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Đặt lại'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
    );
  }

  Widget _buildMainImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: _pickedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage(imagePath: _pickedImage!.path),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _circleBtn(Icons.close, () => setState(() => _pickedImage = null)),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_rounded, color: Colors.white.withOpacity(0.2), size: 48),
                  const SizedBox(height: 8),
                  const Text('Nhấn để chọn ảnh chính', style: TextStyle(color: Colors.white24, fontSize: 12)),
                ],
              ),
      ),
    );
  }

  Widget _buildExtraImagesGrid() {
    return Column(
      children: [
        if (_extraImages.isNotEmpty) ...[
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _extraImages.length,
            itemBuilder: (context, i) {
              return Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: AppImage(imagePath: _extraImages[i], fit: BoxFit.cover),
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () => setState(() => _extraImages.removeAt(i)),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                        child: const Icon(Icons.close, color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
        ],
        GestureDetector(
          onTap: _pickExtraImages,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_circle_outline, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text('Thêm ảnh nhận dạng', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }

  void _submit() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng nhập tên loài')));
      return;
    }

    final animalToSave = Animal(
      id: widget.animal?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      scientificName: _scientificNameController.text,
      status: _selectedStatus,
      genus: _genusController.text,
      habitat: _habitatController.text,
      characteristics: _characteristicsController.text,
      threats: _threatsController.text,
      imagePath: _pickedImage?.path ?? widget.animal?.imagePath ?? '',
      extraImages: _extraImages,
    );

    bool success;
    if (widget.animal != null) {
      success = await context.read<AppState>().updateAnimal(animalToSave);
    } else {
      success = await context.read<AppState>().addAnimal(animalToSave);
    }

    if (success) {
      _showSuccess();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Có lỗi xảy ra, vui lòng thử lại!')),
      );
    }
  }

  void _showSuccess() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 80),
            const SizedBox(height: 20),
            const Text('THÀNH CÔNG', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 24)),
            const SizedBox(height: 12),
            Text(
              widget.animal != null ? 'Cập nhật thông tin thành công!' : 'Đã thêm loài vật mới vào thư viện!',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  context.go('/admin');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('QUAY LẠI QUẢN TRỊ', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _reset() {
    setState(() {
      _nameController.clear();
      _genusController.clear();
      _characteristicsController.clear();
      _habitatController.clear();
      _threatsController.clear();
      _scientificNameController.clear();
      _selectedStatus = 'Nguy cấp nghiêm trọng';
      _pickedImage = null;
      _extraImages = [];
    });
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;

  const _FormField({
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white24),
            filled: true,
            fillColor: const Color(0xFF1E1E1B),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final Function(String?) onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            dropdownColor: const Color(0xFF1E1E1B),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            underline: const SizedBox(),
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white38),
            items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
