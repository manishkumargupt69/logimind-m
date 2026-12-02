import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:transportation/core/utils/permissions/permission_handler.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/features/face/shared/models/entity_item_model.dart';
import '../repositories/face_verification_repository.dart';

enum WorkflowStep { selectUser, cameraCapture, review }

class FaceVerificationController extends GetxController with WidgetsBindingObserver {
  late final FaceVerificationRepository _verificationRepository;

  FaceVerificationController({FaceVerificationRepository? repository}) {
    _verificationRepository = repository ??
        (Get.isRegistered<FaceVerificationRepository>()
            ? Get.find<FaceVerificationRepository>()
            : FaceVerificationRepository());
  }

  // State Variables
  final Rx<WorkflowStep> workflowStep = WorkflowStep.selectUser.obs;

  final RxnString selectedEntityType = RxnString(); // 'Driver', 'Vendor', 'Employee'
  final Rxn<EntityItemModel> selectedEntity = Rxn<EntityItemModel>();

  // Camera State
  final Rxn<CameraController> cameraController = Rxn<CameraController>();
  final RxBool initializingCamera = false.obs;
  final RxBool processingCapture = false.obs;
  final RxBool permissionDenied = false.obs;

  // Captured Photo
  final RxnString capturedPath = RxnString();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopCamera();
    _deleteCapturedFile();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = cameraController.value;
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      if (controller != null && controller.value.isInitialized) {
        _stopCamera();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (workflowStep.value == WorkflowStep.cameraCapture) {
        _initCamera();
      }
    }
  }

  Future<void> _deleteCapturedFile() async {
    final path = capturedPath.value;
    if (path != null) {
      capturedPath.value = null;
      await _deleteFile(path);
    }
  }

  Future<void> _deleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('File deletion error: $e');
    }
  }

  void onEntityTypeChanged(String? entityType) {
    if (entityType == null) return;
    selectedEntityType.value = entityType;
    selectedEntity.value = null;
  }

  void onEntitySelected(EntityItemModel? entity) {
    selectedEntity.value = entity;
  }

  Future<void> proceedToCamera() async {
    if (selectedEntity.value == null) {
      showCommonDialog(
        title: 'warning'.tr,
        message: 'please_select_valid_entity'.tr,
        isError: true,
      );
      return;
    }

    await _deleteCapturedFile();
    workflowStep.value = WorkflowStep.cameraCapture;

    final granted = await AppPermissionHandler().requestCameraPermission();
    if (!granted) {
      permissionDenied.value = true;
      return;
    }

    permissionDenied.value = false;
    await _initCamera();
  }

  Future<void> retryPermissionAndInitCamera() async {
    final granted = await AppPermissionHandler().requestCameraPermission();
    if (granted) {
      permissionDenied.value = false;
      await _initCamera();
    } else {
      permissionDenied.value = true;
      await openAppSettings();
    }
  }

  Future<void> _initCamera() async {
    await _stopCamera();
    initializingCamera.value = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw Exception('no_camera_available'.tr);
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      cameraController.value = controller;
      await controller.initialize();
      initializingCamera.value = false;
    } catch (e) {
      initializingCamera.value = false;
      showCommonDialog(
        title: 'error'.tr,
        message: "${'camera_init_error'.tr}: ${e.toString().replaceAll('Exception:', '').trim()}",
        isError: true,
      );
    }
  }

  Future<void> takePicture() async {
    if (processingCapture.value) return;
    final controller = cameraController.value;
    if (controller == null || !controller.value.isInitialized) return;

    processingCapture.value = true;
    try {
      final file = await controller.takePicture();
      final compressed = await _compressCapture(file.path);
      if (compressed != null) {
        _deleteCapturedFile();
        capturedPath.value = compressed.path;
        await _stopCamera();
        workflowStep.value = WorkflowStep.review;
      }
    } catch (e) {
      debugPrint('Error capturing verification picture: $e');
    } finally {
      processingCapture.value = false;
    }
  }

  static const int _maxFileSizeBytes = 5 * 1024 * 1024; // 5 MB max threshold

  Future<File?> _compressCapture(String originalPath) async {
    final originalFile = File(originalPath);
    if (!await originalFile.exists()) return null;

    final dir = originalFile.parent;
    final targetPath = "${dir.path}/${DateTime.now().millisecondsSinceEpoch}_compressed.jpg";

    try {
      final result = await FlutterImageCompress.compressAndGetFile(
        originalPath,
        targetPath,
        quality: 70,
        minWidth: 480,
        minHeight: 480,
      );
      if (result != null) {
        final compressedFile = File(result.path);
        if (await compressedFile.exists() && await compressedFile.length() <= _maxFileSizeBytes) {
          try {
            await originalFile.delete();
          } catch (_) {}
          return compressedFile;
        }
      }
    } catch (e) {
      debugPrint("Compression failed: $e");
    }

    try {
      final originalSize = await originalFile.length();
      if (originalSize <= _maxFileSizeBytes) {
        return originalFile;
      }

      final fallbackPath = "${dir.path}/${DateTime.now().millisecondsSinceEpoch}_fallback.jpg";
      final fallbackResult = await FlutterImageCompress.compressAndGetFile(
        originalPath,
        fallbackPath,
        quality: 45,
        minWidth: 360,
        minHeight: 360,
      );
      if (fallbackResult != null) {
        final fallbackFile = File(fallbackResult.path);
        if (await fallbackFile.exists() && await fallbackFile.length() <= _maxFileSizeBytes) {
          try {
            await originalFile.delete();
          } catch (_) {}
          return fallbackFile;
        }
      }
    } catch (e) {
      debugPrint("Fallback compression failed: $e");
    }

    showCommonDialog(
      title: 'warning'.tr,
      message: 'Captured image exceeds maximum size limit (5MB). Please retake photo.'.tr,
      isError: true,
    );
    return null;
  }

  void cancelCameraToSelection() {
    _stopCamera();
    _deleteCapturedFile();
    workflowStep.value = WorkflowStep.selectUser;
  }

  void restartWorkflow() {
    _stopCamera();
    _deleteCapturedFile();
    workflowStep.value = WorkflowStep.selectUser;
  }

  Future<void> _stopCamera() async {
    final controller = cameraController.value;
    if (controller != null) {
      try {
        await controller.dispose();
      } catch (_) {}
    }
    cameraController.value = null;
    initializingCamera.value = false;
  }

  void _showLoadingDialog() {
    Get.dialog(
      PopScope(
        canPop: false,
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Lottie.asset(
                'assets/lottie/Face Recognition.json',
                width: 140,
                height: 140,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<void> verifyFace() async {
    final entity = selectedEntity.value;
    final imagePath = capturedPath.value;

    if (entity == null || imagePath == null) {
      showCommonDialog(
        title: 'warning'.tr,
        message: 'incomplete_verification_data'.tr,
        isError: true,
      );
      return;
    }

    _showLoadingDialog();
    try {
      final response = await _verificationRepository.verifyFace(
        entity: entity,
        imagePath: imagePath,
      );

      if (Get.isDialogOpen ?? false) Get.back();

      if (response != null) {
        final data = response['data'] is Map ? Map<String, dynamic>.from(response['data']) : {};
        final bool isApiSuccess = response['status'] == 'success';
        final bool isMatch = data['isMatch'] == true;
        final bool overallSuccess = isApiSuccess && isMatch;
        final String msg;
        if (overallSuccess) {
          msg = response['message']?.toString() ??
              data['message']?.toString() ??
              'face_verified_success'.tr;
        } else {
          msg = data['message']?.toString() ??
              (isApiSuccess
                  ? 'face_mismatch_error'.tr
                  : (response['message']?.toString() ?? 'face_verification_failed'.tr));
        }

        showCommonDialog(
          title: overallSuccess ? 'success'.tr : 'error'.tr,
          message: msg,
          isError: !overallSuccess,
          barrierDismissible: false,
          lottieAsset: overallSuccess
              ? 'assets/lottie/Face Id Authenticate sucess.json'
              : 'assets/lottie/Failed.json',
          confirmText: overallSuccess ? 'OK'.tr : 'try_again'.tr,
          onConfirm: () async {
            if (overallSuccess) {
              Get.back(result: true);
            } else {
              restartWorkflow();
            }
          },
        );
      } else {
        throw Exception('face_verification_failed'.tr);
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      showCommonDialog(
        title: 'error'.tr,
        message: e.toString().replaceAll('Exception:', '').trim(),
        isError: true,
        barrierDismissible: false,
        lottieAsset: 'assets/lottie/Failed.json',
        confirmText: 'try_again'.tr,
        onConfirm: restartWorkflow,
      );
    }
  }
}
