import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_container.dart';

class EditCVScreen extends StatefulWidget {
  final Map<String, dynamic> cv;
  const EditCVScreen({super.key, required this.cv});

  @override
  State<EditCVScreen> createState() => _EditCVScreenState();
}

class _EditCVScreenState extends State<EditCVScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  late TextEditingController _nameController;
  late TextEditingController _titleController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _summaryController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.cv['full_name']?.toString() ?? '');
    _titleController = TextEditingController(text: widget.cv['title']?.toString() ?? '');
    _emailController = TextEditingController(text: widget.cv['email']?.toString() ?? '');
    _phoneController = TextEditingController(text: widget.cv['phone']?.toString() ?? '');
    _locationController = TextEditingController(text: widget.cv['location']?.toString() ?? '');
    _summaryController = TextEditingController(text: widget.cv['summary']?.toString() ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final updatedData = {
      'full_name': _nameController.text,
      'title': _titleController.text,
      'email': _emailController.text,
      'phone': _phoneController.text,
      'location': _locationController.text,
      'summary': _summaryController.text,
      'language': widget.cv['language'],
      // Note: We could also pass nested lists back if we allowed editing them
    };

    try {
      final success = await _apiService.updateCV(widget.cv['id'], updatedData);
      if (success) {
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Başarıyla güncellendi')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Güncelleme başarısız oldu')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('CV Düzenle', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)))
          else
            IconButton(
              icon: const Icon(Icons.check, color: Colors.greenAccent),
              onPressed: _saveChanges,
            ),
        ],
      ),
      body: GlassBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: kToolbarHeight + 40, left: 20.0, right: 20.0, bottom: 40.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassContainer(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        _buildTextField('Ad Soyad', _nameController, isRequired: true),
                        _buildTextField('Ünvan', _titleController),
                        _buildTextField('E-posta', _emailController, keyboardType: TextInputType.emailAddress),
                        _buildTextField('Telefon', _phoneController, keyboardType: TextInputType.phone),
                        _buildTextField('Konum', _locationController),
                        _buildTextField('Özet / Hakkında', _summaryController, maxLines: 5),
                      ]
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Değişiklikleri Kaydet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isRequired = false, TextInputType? keyboardType, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9))),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.1),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            validator: (value) {
              if (isRequired && (value == null || value.isEmpty)) {
                return '$label alanı boş bırakılamaz';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}
