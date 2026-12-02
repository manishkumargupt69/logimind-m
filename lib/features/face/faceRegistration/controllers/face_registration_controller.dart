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
import '../repositories/face_registration_repository.dart';

enum RegistrationType { register, reRegister }
enum WorkflowStep { selectUser, cameraCapture, review }

class FaceRegistrationController extends GetxController with WidgetsBindingObserver {
  late final FaceRegistrationRepository _registrationRepository;

  FaceRegistrationController({FaceRegistrationRepository? repository}) {
    _registrationRepository = repository ??
        (Get.isRegistered<FaceRegistrationRepository>()
            ? Get.find<FaceRegistrationRepository>()
            : FaceRegistrationRepository());
  }

  // State Variables
  final Rx<WorkflowStep> workflowStep = WorkflowStep.selectUser.obs;
  final Rx<RegistrationType> selectedAction = RegistrationType.register.obs;

  final RxnString selectedEntityType = RxnString(); // 'Driver', 'Vendor', 'Employee'
  final Rxn<EntityItemModel> selectedEntity = Rxn<EntityItemModel>();

  // Camera State
  final Rxn<CameraController> cameraController = Rxn<CameraController>();
  final RxBool initializingCamera = false.obs;
  final RxBool processingCapture = false.obs;
  final RxBool permissionDenied = false.obs;

  // Captured Photos (slots: 'front', 'left', 'right')
  final RxMap<String, String> capturedPhotos = <String, String>{}.obs;
  final RxString activeSlot = 'front'.obs; // 'front', 'left', 'right'

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopCamera();
    _deleteCapturedFiles();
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

  Future<void> _deleteCapturedFiles() async {
    final paths = capturedPhotos.values.toList();
    capturedPhotos.clear();
    for (final path in paths) {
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

  void onActionSelected(RegistrationType type) {
    selectedAction.value = type;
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

    capturedPhotos.clear();
    activeSlot.value = 'front';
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
        final existingPath = capturedPhotos[activeSlot.value];
        if (existingPath != null) {
          _deleteFile(existingPath);
        }
        capturedPhotos[activeSlot.value] = compressed.path;

        // Auto-advance slot if needed
        if (!capturedPhotos.containsKey('front')) {
          activeSlot.value = 'front';
        } else if (!capturedPhotos.containsKey('left')) {
          activeSlot.value = 'left';
        } else if (!capturedPhotos.containsKey('right')) {
          activeSlot.value = 'right';
        } else {
          // All 3 captured! Move to review
          await _stopCamera();
          workflowStep.value = WorkflowStep.review;
        }
      }
    } catch (e) {
      debugPrint('Error capturing picture: $e');
    } finally {
      processingCapture.value = false;
    }
  }

  void selectSlotForCapture(String slot) async {
    activeSlot.value = slot;
    if (workflowStep.value == WorkflowStep.review) {
      workflowStep.value = WorkflowStep.cameraCapture;
      final granted = await AppPermissionHandler().requestCameraPermission();
      if (!granted) {
        permissionDenied.value = true;
        return;
      }
      permissionDenied.value = false;
      await _initCamera();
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

  void goToReview() async {
    if (!capturedPhotos.containsKey('front') ||
        !capturedPhotos.containsKey('left') ||
        !capturedPhotos.containsKey('right')) {
      showCommonDialog(
        title: 'warning'.tr,
        message: 'please_capture_all_photos'.tr,
        isError: true,
      );
      return;
    }
    await _stopCamera();
    workflowStep.value = WorkflowStep.review;
  }

  void cancelCameraToSelection() {
    _stopCamera();
    _deleteCapturedFiles();
    workflowStep.value = WorkflowStep.selectUser;
  }

  Future<void> retakeAllPhotos() async {
    _deleteCapturedFiles();
    activeSlot.value = 'front';
    workflowStep.value = WorkflowStep.cameraCapture;
    await _initCamera();
  }

  void restartWorkflow({bool clearSelectedEntity = true}) {
    _stopCamera();
    _deleteCapturedFiles();
    activeSlot.value = 'front';
    if (clearSelectedEntity) {
      selectedEntity.value = null;
    }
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

  Future<void> submitRegistration() async {
    final entity = selectedEntity.value;
    final front = capturedPhotos['front'];
    final left = capturedPhotos['left'];
    final right = capturedPhotos['right'];

    if (entity == null || front == null || left == null || right == null) {
      showCommonDialog(
        title: 'warning'.tr,
        message: 'incomplete_registration_data'.tr,
        isError: true,
      );
      return;
    }

    _showLoadingDialog();
    try {
      final isReRegister = selectedAction.value == RegistrationType.reRegister;
      final response = await _registrationRepository.registerFace(
        entity: entity,
        frontPath: front,
        leftPath: left,
        rightPath: right,
        isReRegister: isReRegister,
      );

      if (Get.isDialogOpen ?? false) Get.back();

      if (response != null) {
        final bool isSuccess = response['status'] == 'success';
        final msg = response['message']?.toString() ??
            (isSuccess ? 'face_registered_success'.tr : 'registration_failed'.tr);

        showCommonDialog(
          title: isSuccess ? 'success'.tr : 'error'.tr,
          message: msg,
          isError: !isSuccess,
          barrierDismissible: false,
          lottieAsset: isSuccess
              ? 'assets/lottie/Face Id Authenticate sucess.json'
              : 'assets/lottie/Failed.json',
          confirmText: isSuccess ? 'OK'.tr : 'try_again'.tr,
          onConfirm: () async {
            if (isSuccess) {
              Get.back(result: true);
            } else {
              restartWorkflow();
            }
          },
        );
      } else {
        throw Exception('registration_failed'.tr);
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
