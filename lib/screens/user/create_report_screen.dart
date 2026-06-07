import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/report_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/image_service.dart';
import '../../services/location_service.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  String _kategori = AppConstants.categories.first;
  final _deskripsiController = TextEditingController();
  XFile? _imageFile;
  bool _isLoading = false;
  double? _latitude;
  double? _longitude;

  Future<void> _pickPhoto() async {
    final imageService = ImageService();
    final image = await imageService.pickImageFromCamera();
    if (image != null) {
      setState(() {
        _imageFile = image;
      });
    }
  }

  Future<void> _submitReport() async {
    if (_deskripsiController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi deskripsi laporan terlebih dahulu.')),
      );
      return;
    }

    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ambil foto bukti kejadian terlebih dahulu.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final position = await LocationService.getCurrentLocation();
      _latitude = position.latitude;
      _longitude = position.longitude;

      final imageService = ImageService();
      final imageUrl = await imageService.uploadReportImage(_imageFile!);

      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.currentUser;
      if (currentUser == null) {
        throw Exception('Pengguna belum login');
      }

      final report = ReportModel(
        userId: currentUser.uid,
        kategori: _kategori,
        deskripsi: _deskripsiController.text.trim(),
        foto: imageUrl ?? '',
        latitude: _latitude ?? 0,
        longitude: _longitude ?? 0,
        status: 'Menunggu',
        createdAt: DateTime.now(),
      );

      final firestore = Provider.of<FirestoreService>(context, listen: false);
      await firestore.createReport(report);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan berhasil dikirim.')),
      );
      _deskripsiController.clear();
      setState(() {
        _imageFile = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim laporan: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Pilih kategori kejadian:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _kategori,
            items: AppConstants.categories
                .map(
                  (kategori) => DropdownMenuItem(
                    value: kategori,
                    child: Text(kategori),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _kategori = value;
                });
              }
            },
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _deskripsiController,
            label: 'Deskripsi kejadian',
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          _imageFile != null
              ? Image.file(
                  File(_imageFile!.path),
                  height: 220,
                  fit: BoxFit.cover,
                )
              : Container(
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Center(
                    child: Text('Belum ada foto. Tekan tombol kamera.'),
                  ),
                ),
          const SizedBox(height: 16),
          CustomButton(
            label: 'Ambil Foto',
            onPressed: _pickPhoto,
          ),
          const SizedBox(height: 16),
          CustomButton(
            label: _isLoading ? 'Mengirim...' : 'Kirim Laporan',
            onPressed: _isLoading ? null : _submitReport,
          ),
        ],
      ),
    );
  }
}
