import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_colors.dart';
import '../widgets/in_app_camera_screen.dart';

class ImagePickerHelper {
  static final ImagePicker _picker = ImagePicker();

  static Future<XFile?> pickImageWithSourceSelection() async {
    String? choice; // 'camera' or 'gallery'

    await Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Image Source',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildOption(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  onTap: () {
                    choice = 'camera';
                    Get.back();
                  },
                ),
                _buildOption(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: () {
                    choice = 'gallery';
                    Get.back();
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );

    if (choice == 'camera') {
      // Use in-app camera to keep app in foreground (prevents lmkd kills)
      return await _captureWithInAppCamera();
    } else if (choice == 'gallery') {
      return await pickImage(ImageSource.gallery);
    }
    return null;
  }

  /// Opens our custom in-app camera screen.
  /// This keeps the Flutter app as the foreground process, preventing
  /// Android's Low Memory Killer from terminating it.
  static Future<XFile?> _captureWithInAppCamera() async {
    // Check camera permission first
    var status = await Permission.camera.request();
    if (status.isDenied) {
      Get.snackbar('Permission Denied', 'Camera permission is required to take photos');
      return null;
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
      return null;
    }

    // Navigate to in-app camera and wait for result (a file path string)
    final String? imagePath = await Get.to<String?>(
      () => const InAppCameraScreen(),
      fullscreenDialog: true,
      transition: Transition.downToUp,
    );

    if (imagePath != null) {
      return XFile(imagePath);
    }
    return null;
  }

  static Future<XFile?> pickImage(ImageSource source) async {
    try {
      // Check permissions
      if (source == ImageSource.camera) {
        var status = await Permission.camera.request();
        if (status.isDenied) {
          Get.snackbar('Permission Denied', 'Camera permission is required to take photos');
          return null;
        } else if (status.isPermanentlyDenied) {
          openAppSettings();
          return null;
        }
        // For camera source, use in-app camera to prevent lmkd kills
        return await _captureWithInAppCamera();
      } else {
        // For Gallery - handling Android 13+ permissions
        var status = await Permission.photos.request();
        if (status.isDenied) {
          // Fallback to storage permission for older Android versions
          status = await Permission.storage.request();
        }

        if (status.isDenied) {
          Get.snackbar('Permission Denied', 'Gallery permission is required to pick photos');
          return null;
        } else if (status.isPermanentlyDenied) {
          openAppSettings();
          return null;
        }

        final XFile? image = await _picker.pickImage(
          source: source,
          imageQuality: 60,
          maxWidth: 1280,
          maxHeight: 960,
        );
        return image;
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      Get.snackbar('Error', 'Failed to pick image: ${e.toString()}');
      return null;
    }
  }

  /// This method handles photo recovery for gallery picks only.
  /// Since camera now uses in-app screen, process-death recovery
  /// is only needed for gallery picks.
  static Future<XFile?> handleLostData() async {
    try {
      final LostDataResponse response = await _picker.retrieveLostData();
      if (response.isEmpty) {
        return null;
      }
      if (response.file != null) {
        return response.file;
      }
      return null;
    } catch (e) {
      debugPrint('Error retrieving lost data: $e');
      return null;
    }
  }

  static Widget _buildOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
