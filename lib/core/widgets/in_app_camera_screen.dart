import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// In-app camera screen that prevents lmkd kills.
/// When system camera is launched via intent, our app goes to background
/// and gets killed. This screen keeps our app as the foreground process.
class InAppCameraScreen extends StatefulWidget {
  const InAppCameraScreen({super.key});

  @override
  State<InAppCameraScreen> createState() => _InAppCameraScreenState();
}

class _InAppCameraScreenState extends State<InAppCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isCapturing = false;
  bool _isFrontCamera = false;
  FlashMode _flashMode = FlashMode.auto;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera(useFront: _isFrontCamera);
    }
  }

  Future<void> _initCamera({bool useFront = false}) async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        Get.back();
        Get.snackbar('Error', 'No camera found on this device');
        return;
      }

      final camera = _cameras!.firstWhere(
        (c) => c.lensDirection ==
            (useFront ? CameraLensDirection.front : CameraLensDirection.back),
        orElse: () => _cameras!.first,
      );

      _controller?.dispose();
      _controller = CameraController(
        camera,
        ResolutionPreset.high, // high = ~1280x960, avoids OOM
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      await _controller!.setFlashMode(_flashMode);

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isFrontCamera = useFront;
        });
      }
    } catch (e) {
      debugPrint('Camera init error: $e');
      if (mounted) {
        Get.back();
        Get.snackbar('Error', 'Could not initialize camera: $e');
      }
    }
  }

  Future<void> _capturePhoto() async {
    if (!_isInitialized || _isCapturing) return;
    setState(() => _isCapturing = true);

    try {
      final XFile photo = await _controller!.takePicture();

      // Save to app's temp directory (avoids scoped storage issues)
      final tempDir = await getTemporaryDirectory();
      final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = path.join(tempDir.path, fileName);
      await File(photo.path).copy(savedPath);

      if (mounted) {
        Get.back(result: savedPath);
      }
    } catch (e) {
      debugPrint('Capture error: $e');
      if (mounted) {
        Get.snackbar('Error', 'Failed to capture photo. Please try again.');
        setState(() => _isCapturing = false);
      }
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;
    FlashMode next;
    switch (_flashMode) {
      case FlashMode.auto:
        next = FlashMode.always;
        break;
      case FlashMode.always:
        next = FlashMode.off;
        break;
      default:
        next = FlashMode.auto;
    }
    await _controller!.setFlashMode(next);
    setState(() => _flashMode = next);
  }

  IconData get _flashIcon {
    switch (_flashMode) {
      case FlashMode.always:
        return Icons.flash_on;
      case FlashMode.off:
        return Icons.flash_off;
      default:
        return Icons.flash_auto;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isInitialized && _controller != null
          ? Stack(
              fit: StackFit.expand,
              children: [
                // Camera Preview
                Center(
                  child: CameraPreview(_controller!),
                ),

                // Top Controls
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Close button
                          _circleButton(
                            icon: Icons.close,
                            onTap: () => Get.back(result: null),
                          ),
                          // Flash button
                          _circleButton(
                            icon: _flashIcon,
                            onTap: _toggleFlash,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom Controls
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 32),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Flip camera
                          _circleButton(
                            icon: Icons.flip_camera_android,
                            size: 28,
                            onTap: () => _initCamera(useFront: !_isFrontCamera),
                          ),

                          // Capture button
                          GestureDetector(
                            onTap: _capturePhoto,
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white, width: 4),
                              ),
                              child: _isCapturing
                                  ? const Padding(
                                      padding: EdgeInsets.all(16),
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 3),
                                    )
                                  : const Icon(Icons.camera,
                                      color: Colors.white, size: 36),
                            ),
                          ),

                          // Placeholder for symmetry
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          : const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text('Initializing Camera...',
                      style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
    double size = 24,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: size),
      ),
    );
  }
}
