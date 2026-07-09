import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:get_slip_mobile_application/core/constants/app_colors.dart';
import 'package:get_slip_mobile_application/models/models.dart';
import 'package:get_slip_mobile_application/services/camera_service.dart';
import 'package:get_slip_mobile_application/services/receipt_ocr_service.dart';

class ScanReceiptScreen extends StatefulWidget {
  const ScanReceiptScreen({super.key});

  @override
  State<ScanReceiptScreen> createState() => _ScanReceiptScreenState();
}

class _ScanReceiptScreenState extends State<ScanReceiptScreen> {
  final CameraService _cameraService = CameraService();
  final ReceiptOcrService _ocrService = ReceiptOcrService();

  bool _initializing = true;
  bool _processing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _setupCamera();
  }

  Future<void> _setupCamera() async {
    try {
      await _cameraService.requestPermissions();
      await _cameraService.initializeCamera();
    } catch (e) {
      _error = 'Camera unavailable. Use gallery to upload.';
    } finally {
      if (mounted) {
        setState(() => _initializing = false);
      }
    }
  }

  Future<void> _processImage(String path) async {
    setState(() => _processing = true);
    try {
      final parsed = await _ocrService.parseReceiptImage(path);
      if (!mounted) return;
      context.push('/review', extra: {'imagePath': path, 'parsed': parsed});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to read receipt: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _capture() async {
    final file = await _cameraService.takePicture();
    if (file != null) {
      await _processImage(file.path);
    }
  }

  Future<void> _pickGallery() async {
    final file = await _cameraService.pickFromGallery();
    if (file != null) {
      await _processImage(file.path);
    }
  }

  @override
  void dispose() {
    _cameraService.dispose();
    _ocrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _cameraService.controller;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_initializing)
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          else if (controller != null && controller.value.isInitialized)
            CameraPreview(controller)
          else
            Container(
              color: AppColors.scanOverlay,
              alignment: Alignment.center,
              child: Text(
                _error ?? 'Camera not available',
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          if (!_initializing) ...[
            Container(color: AppColors.scanOverlay),
            Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.78,
                height: MediaQuery.of(context).size.height * 0.55,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                      if (controller != null)
                        IconButton(
                          onPressed: () async {
                            await _cameraService.toggleFlash();
                            setState(() {});
                          },
                          icon: Icon(
                            controller.value.flashMode == FlashMode.torch
                                ? Icons.flash_on
                                : Icons.flash_off,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                if (_processing)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          onPressed: _pickGallery,
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        GestureDetector(
                          onTap: _capture,
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                            ),
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Export for router extra typing convenience
typedef ScanExtra = Map<String, dynamic>;
