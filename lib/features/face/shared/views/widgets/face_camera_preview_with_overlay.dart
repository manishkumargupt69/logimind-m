import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class FaceCameraPreviewWithOverlay extends StatelessWidget {
  final bool permissionDenied;
  final bool initializingCamera;
  final CameraController? cameraController;
  final VoidCallback? onRequestPermission;

  const FaceCameraPreviewWithOverlay({
    super.key,
    required this.permissionDenied,
    required this.initializingCamera,
    required this.cameraController,
    this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (permissionDenied)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.camera_enhance_outlined,
                    size: 64,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'camera_permission_denied'.tr,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'camera_permission_required'.tr,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      if (onRequestPermission != null) {
                        onRequestPermission!();
                      } else {
                        openAppSettings();
                      }
                    },
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(
                      'open_settings'.tr.isEmpty || 'open_settings'.tr == 'open_settings'
                          ? 'Open Settings'
                          : 'open_settings'.tr,
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (initializingCamera)
          const Center(child: CircularProgressIndicator())
        else if (cameraController != null && cameraController!.value.isInitialized)
          ClipRect(
            child: SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: cameraController!.value.previewSize?.height ?? 1,
                  height: cameraController!.value.previewSize?.width ?? 1,
                  child: CameraPreview(cameraController!),
                ),
              ),
            ),
          )
        else
          Center(child: Text('camera_not_available'.tr)),

        // Face Oval Outline Overlay
        if (!permissionDenied)
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.72,
              height: MediaQuery.of(context).size.height * 0.42,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.elliptical(150, 200)),
                border: Border.all(
                  color: theme.primaryColor.withValues(alpha: 0.8),
                  width: 3,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
