// lib/features/receipt/presentation/scan_receipt_screen.dart

import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart'; 
import 'receipt_controller.dart';
import '../../auth/data/auth_repository.dart';
import '../../../theme/app_colors.dart';

class ScanReceiptScreen extends ConsumerStatefulWidget {
  const ScanReceiptScreen({super.key});

  @override
  ConsumerState<ScanReceiptScreen> createState() => _ScanReceiptScreenState();
}

class _ScanReceiptScreenState extends ConsumerState<ScanReceiptScreen> {
  final ImagePicker _picker = ImagePicker();
  
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  bool _isFlashOn = false;

  final List<String> _capturedPages = [];
  final List<String> _ocrResults = [];
  Map<String, dynamic>? _parsedData;

  @override
  void initState() {
    super.initState();
    _initializeLiveCamera();
  }

  Future<void> _initializeLiveCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras!.first,
          ResolutionPreset.high,
          enableAudio: false);

        await _cameraController!.initialize();
        if (mounted) {
          setState(() => _isCameraInitialized = true);
        }
      }
    } catch (e) {
      debugPrint('Live camera initialization failed: $e');
    }
  }

  Future<void> _captureLiveViewfinderPage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized || _isProcessing) return;

    try {
      setState(() => _isProcessing = true);

      final XFile capturedFile = await _cameraController!.takePicture();
      final file = File(capturedFile.path);
      final isFirebase = ref.read(firebaseAvailableProvider);
      final parsedData = await ref.read(receiptControllerProvider.notifier).processReceiptImage(file, isFirebase);

      if (!mounted) return;
      
      setState(() {
        _capturedPages.add(file.path);
        _ocrResults.add(parsedData['ocrText'] ?? 'Page ${_capturedPages.length} OCR');
        _parsedData ??= parsedData;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to capture receipt: $e'), backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _importFromGallery() async {
    if (_isProcessing) return;
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile == null) return;

      setState(() => _isProcessing = true);
      final file = File(pickedFile.path);
      final isFirebase = ref.read(firebaseAvailableProvider);
      final parsedData = await ref.read(receiptControllerProvider.notifier).processReceiptImage(file, isFirebase);

      if (!mounted) return;
      
      setState(() {
        _capturedPages.add(file.path);
        _ocrResults.add(parsedData['ocrText'] ?? 'Gallery Page OCR');
        _parsedData ??= parsedData;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to analyze gallery asset: $e'), backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _toggleFlash() async {
    if (_cameraController == null || !_isCameraInitialized) return;
    try {
      if (_isFlashOn) {
        await _cameraController!.setFlashMode(FlashMode.off);
      } else {
        await _cameraController!.setFlashMode(FlashMode.torch);
      }
      setState(() => _isFlashOn = !_isFlashOn);
    } catch (e) {
      debugPrint('Flash controller error: $e');
    }
  }

  void _finishAndGoToPreview() {
    if (_capturedPages.isEmpty) return;
    context.pushReplacement(
      '/preview',
      extra: {
        'imagePath': _capturedPages.first,
        'imagePaths': _capturedPages,
        'ocrText': _ocrResults.join('\n\n--- Next Page ---\n\n'),
        'parsedData': _parsedData,
      });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Edge-to-Edge Live Camera Preview Viewfinder ──
          _isCameraInitialized && _cameraController != null
              ? SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _cameraController!.value.previewSize!.height,
                      height: _cameraController!.value.previewSize!.width,
                      child: CameraPreview(_cameraController!))))
              : Container(color: Colors.black),

          // ── Top Bar Action Controls ──
          Positioned(
            top: topPadding + 16,
            left: 16,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white24)),
                child: const Icon(Icons.close_rounded, color: Colors.white, size: 22)))),

          Positioned(
            top: topPadding + 16,
            right: 16,
            child: GestureDetector(
              onTap: _toggleFlash,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _isFlashOn ? AppColors.warningBorder.withValues(alpha: 0.3) : Colors.black54,
                  borderRadius: BorderRadius.circular(10),
                  border: _isFlashOn ? Border.all(color: AppColors.warningBorder, width: 1.5) : Border.all(color: Colors.white24)),
                child: Icon(
                  _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  color: _isFlashOn ? AppColors.warningBorder : Colors.white,
                  size: 22)))),

          // ── Floating Multi-page Roll Preview Tray ──
          if (_capturedPages.isNotEmpty)
            Positioned(
              bottom: bottomPadding + 130,
              left: 24,
              right: 24,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1B18).withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaryMid, width: 1.5)),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(_capturedPages.last),
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${_capturedPages.length} ${_capturedPages.length == 1 ? 'Page' : 'Pages'} Captured',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                          Text(
                            'Tap shutter for next page section',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white70)),
                        ])),
                    GestureDetector(
                      onTap: _finishAndGoToPreview,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10)),
                        child: const Text(
                          'Review →',
                          style: TextStyle(fontFamily: 'Roboto', color: Colors.black,  fontWeight: FontWeight.w800)))),
                  ]))),

          // ── Bottom Action Control Deck ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: const Color(0xFF1A1A1A),
              padding: EdgeInsets.only(
                left: 40, right: 40, top: 24,
                bottom: bottomPadding + 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _importFromGallery,
                    child: const _ControlBtn(icon: Icons.photo_library_outlined, label: 'Gallery')),
                  GestureDetector(
                    onTap: _captureLiveViewfinderPage,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4)),
                      padding: const EdgeInsets.all(4),
                      child: Container(
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)))),
                  GestureDetector(
                    onTap: () {
                      if (_capturedPages.isNotEmpty) {
                        _finishAndGoToPreview();
                      } else {
                        context.pushReplacement('/preview');
                      }
                    },
                    child: const _ControlBtn(icon: Icons.edit_note_rounded, label: 'Manual')),
                ]))),

          // Processing Pipeline Overlay
          if (_isProcessing)
            Container(
              color: Colors.black54,
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
                    const SizedBox(height: 18),
                    Text(
                      'Analyzing Layout…',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimaryLight)),
                  ]))),
        ]));
  }
}

class _ControlBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ControlBtn({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 26),
        const SizedBox(height: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70, fontWeight: FontWeight.w500)),
      ]);
  }
}
