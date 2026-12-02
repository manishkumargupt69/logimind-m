import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:transportation/core/utils/camera/camera_service.dart';
import 'package:transportation/core/utils/permissions/permission_handler.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/features/systemUtilities/aiUtility/models/ai_utility_model.dart';
import 'package:transportation/features/systemUtilities/aiUtility/repository/ai_utility_repository.dart';

class AiUtilityController extends GetxController {
  final AiUtilityRepository _repository;

  AiUtilityController({AiUtilityRepository? repository})
      : _repository = repository ?? Get.find<AiUtilityRepository>();

  // Document Type Selection
  final RxnString selectedDocumentType = RxnString();

  // Dynamic Fields
  final RxnString selectedFolderName = RxnString();
  final RxnString selectedCategoryId = RxnString();
  final RxnString selectedCategoryName = RxnString();
  final RxnString selectedSubType = RxnString();

  // File Selection & Processing
  final Rxn<File> selectedFile = Rxn<File>();
  final RxBool isProcessing = false.obs;

  // Result Section (specifically for Extract Document Detail)
  final Rxn<ExtractedDocumentDetail> extractedDetail = Rxn<ExtractedDocumentDetail>();

  void onDocumentTypeChanged(String? docType) {
    if (docType == selectedDocumentType.value) return;
    selectedDocumentType.value = docType;
    _resetDynamicFields();
  }

  void onCategoryChanged(String? categoryId) {
    selectedCategoryId.value = categoryId;
    selectedSubType.value = null;
  }

  void onSubTypeChanged(String? subType) {
    selectedSubType.value = subType;
  }

  bool get isPdf => selectedFile.value?.path.toLowerCase().endsWith('.pdf') ?? false;

  bool get isFormValid {
    final docType = selectedDocumentType.value;
    if (docType == null || docType.isEmpty) return false;
    if (selectedFile.value == null) return false;

    if (docType == AiDocumentTypes.checkDuplicateImage) {
      if (selectedFolderName.value == null || selectedFolderName.value!.trim().isEmpty) return false;
    } else if (docType == AiDocumentTypes.classifyDocument || docType == AiDocumentTypes.extractDocumentDetail) {
      if (selectedCategoryId.value == null || selectedCategoryId.value!.isEmpty) return false;
      if (selectedSubType.value == null || selectedSubType.value!.trim().isEmpty) return false;
    }
    return true;
  }

  Future<void> pickFile() async {
    try {
      final resultFile = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'gif', 'pdf'],
      );

      if (resultFile != null && resultFile.files.single.path != null) {
        final file = File(resultFile.files.single.path!);
        final sizeInBytes = await file.length();
        if (sizeInBytes > 10 * 1024 * 1024) {
          showCommonDialog(
            title: 'Error',
            message: 'File size exceeds 10MB limit',
            isError: true,
          );
          return;
        }
        selectedFile.value = file;
        extractedDetail.value = null;
      }
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: 'Failed to pick file: $e',
        isError: true,
      );
    }
  }

  Future<void> pickFromCamera() async {
    if (!await AppPermissionHandler().requestCameraPermission()) return;
    final ctx = Get.context;
    if (ctx == null || !ctx.mounted) return;
    final file = await CameraService.openCustomCamera(ctx);
    if (file != null) {
      selectedFile.value = file;
      extractedDetail.value = null;
    }
  }

  Future<void> onProceed() async {
    final docType = selectedDocumentType.value;
    if (docType == null || docType.isEmpty) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select a Document Type',
        isError: true,
      );
      return;
    }

    final file = selectedFile.value;
    if (file == null) {
      showCommonDialog(
        title: 'Validation Error',
        message: 'Please select or capture an image/file',
        isError: true,
      );
      return;
    }

    // Dynamic field validations
    if (docType == AiDocumentTypes.checkDuplicateImage) {
      if (selectedFolderName.value == null || selectedFolderName.value!.trim().isEmpty) {
        showCommonDialog(
          title: 'Validation Error',
          message: 'Please select a Folder Name',
          isError: true,
        );
        return;
      }
    } else if (docType == AiDocumentTypes.classifyDocument || docType == AiDocumentTypes.extractDocumentDetail) {
      if (selectedCategoryId.value == null || selectedCategoryId.value!.isEmpty) {
        showCommonDialog(
          title: 'Validation Error',
          message: 'Please select a Category Name',
          isError: true,
        );
        return;
      }
      if (selectedSubType.value == null || selectedSubType.value!.trim().isEmpty) {
        showCommonDialog(
          title: 'Validation Error',
          message: 'Please select a Document Sub Type',
          isError: true,
        );
        return;
      }
    }

    isProcessing.value = true;
    extractedDetail.value = null;

    try {
      switch (docType) {
        case AiDocumentTypes.checkDuplicateImage:
          await _handleCheckDuplicateImage(file);
          break;
        case AiDocumentTypes.classifyDocument:
          await _handleClassifyDocument(file);
          break;
        case AiDocumentTypes.containerNumber:
        case AiDocumentTypes.extractCnDetails:
          await _handleSimpleResult(_repository.extractContainerNumber(file: file));
          break;
        case AiDocumentTypes.extractContractClauses:
          await _handleSimpleResult(_repository.extractContractClauses(file: file));
          break;
        case AiDocumentTypes.extractDocumentDetail:
          await _handleExtractDocumentDetail(file);
          break;
        case AiDocumentTypes.personWithLogo:
          await _handleSimpleResult(_repository.detectPersonWithLogo(file: file));
          break;
        case AiDocumentTypes.tyreNumber:
          await _handleSimpleResult(_repository.extractTyreNumber(file: file));
          break;
        case AiDocumentTypes.recognizeLicensePlate:
          await _handleSimpleResult(_repository.recognizeLicensePlate(file: file));
          break;
        case AiDocumentTypes.validateNumberPlateWithHumanDetect:
          await _handleSimpleResult(_repository.validateNumberPlateWithHumanDetect(file: file));
          break;
        default:
          showCommonDialog(
            title: 'Error',
            message: 'Unsupported document type selected',
            isError: true,
          );
          break;
      }
    } catch (e) {
      final cleanMsg = e.toString().replaceAll('Exception:', '').trim();
      showCommonDialog(
        title: 'Error',
        message: cleanMsg.isNotEmpty ? cleanMsg : 'An unexpected error occurred.',
        isError: true,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> _handleCheckDuplicateImage(File file) async {
    final result = await _repository.checkDuplicateImage(
      file: file,
      folderName: selectedFolderName.value!,
    );

    String displayMsg;
    if (result.isDuplicate) {
      displayMsg = 'Duplicate Image Found!\n${result.message}';
    } else {
      displayMsg = 'No Duplicate Image Found.\n${result.message}';
    }

    showCommonDialog(
      title: result.isSuccess ? 'Check Duplicate Image' : 'Error',
      message: displayMsg,
      isError: result.isDuplicate || !result.isSuccess,
    );
  }

  Future<void> _handleClassifyDocument(File file) async {
    final categoryName = selectedCategoryName.value ?? '';
    final subTypeName = selectedSubType.value ?? '';

    final result = await _repository.classifyDocument(
      file: file,
      categoryName: categoryName,
      subTypeName: subTypeName,
    );

    if (result.detected) {
      showCommonDialog(
        title: 'Document Verified',
        message: result.message.isNotEmpty ? result.message : 'Document classification verified successfully.',
        isError: false,
        onConfirm: () => resetForm(),
      );
    } else {
      showCommonDialog(
        title: result.isSuccess ? 'Document Not Verified' : 'Error',
        message: result.message.isNotEmpty ? result.message : 'Document not verified.',
        isError: true,
        onConfirm: () => resetForm(),
      );
    }
  }

  Future<void> _handleExtractDocumentDetail(File file) async {
    final categoryName = selectedCategoryName.value ?? '';
    final subTypeName = selectedSubType.value ?? '';

    final detail = await _repository.extractDocumentDetail(
      file: file,
      categoryName: categoryName,
      subTypeName: subTypeName,
    );

    if (detail != null) {
      extractedDetail.value = detail;
      showCommonDialog(
        title: 'Success',
        message: 'Document information extracted successfully.',
        isError: false,
      );
    } else {
      showCommonDialog(
        title: 'Error',
        message: 'Failed to extract document detail',
        isError: true,
      );
    }
  }

  Future<void> _handleSimpleResult(Future<SimpleAiResult> future) async {
    final result = await future;
    showCommonDialog(
      title: result.isSuccess ? 'Response' : 'Error',
      message: result.message,
      isError: !result.isSuccess,
    );
  }

  void resetForm() {
    selectedFile.value = null;
    selectedFolderName.value = null;
    selectedCategoryId.value = null;
    selectedCategoryName.value = null;
    selectedSubType.value = null;
    extractedDetail.value = null;
  }

  void _resetDynamicFields() {
    selectedFolderName.value = null;
    selectedCategoryId.value = null;
    selectedCategoryName.value = null;
    selectedSubType.value = null;
    selectedFile.value = null;
    extractedDetail.value = null;
  }
}
