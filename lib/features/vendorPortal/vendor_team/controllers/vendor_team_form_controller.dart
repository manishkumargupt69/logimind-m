import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import '../models/vendor_team_models.dart';
import '../repositories/vendor_team_repository.dart';

class VendorTeamFormController extends GetxController {
  final VendorTeamRepository _repository;

  VendorTeamFormController({VendorTeamRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<VendorTeamRepository>()
                ? Get.find<VendorTeamRepository>()
                : Get.put(VendorTeamRepository()));

  final teamMemberCodeController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final fatherNameController = TextEditingController();
  final aadharController = TextEditingController();
  final panController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();

  final dobController = TextEditingController();
  final dojController = TextEditingController();
  final lastWorkingDateController = TextEditingController();

  final docNumberController = TextEditingController();
  final docDescriptionController = TextEditingController();

  final RxString selectedGender = ''.obs;
  final RxString selectedRoleId = ''.obs;
  final RxString selectedDocType = ''.obs;

  final RxList<Map<String, dynamic>> roles = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> documentTypes = <Map<String, dynamic>>[].obs;
  final RxBool isLoadingDocumentTypes = false.obs;

  final RxList<File> attachments = <File>[].obs;
  final RxList<VendorTeamAttachment> existingAttachments = <VendorTeamAttachment>[].obs;
  final RxBool isSubmitting = false.obs;

  DateTime? _dob;
  DateTime? _doj;
  DateTime? _lastWorkingDate;

  String? editingMemberId;

  @override
  void onInit() {
    super.onInit();
    fetchRoles();
    fetchDocumentTypes();
    _checkEditing();
  }

  void _checkEditing() {
    final args = Get.arguments;
    if (args is VendorTeamMember) {
      final member = args;
      editingMemberId = member.id;
      teamMemberCodeController.text = member.teamMember;
      firstNameController.text = member.firstName;
      lastNameController.text = member.lastName;
      fatherNameController.text = member.fatherName;
      aadharController.text = member.aadharNo;
      panController.text = member.panNo ?? '';
      mobileController.text = member.mobile;
      emailController.text = member.email;
      selectedGender.value = member.gender;
      selectedRoleId.value = member.roleId;

      _dob = _tryParseDate(member.dob);
      if (_dob != null) dobController.text = _fmtUiDate(_dob!);
      _doj = _tryParseDate(member.doj);
      if (_doj != null) dojController.text = _fmtUiDate(_doj!);
      _lastWorkingDate = _tryParseDate(member.lastWorkingDate);
      if (_lastWorkingDate != null) lastWorkingDateController.text = _fmtUiDate(_lastWorkingDate!);

      if (member.attachments.isNotEmpty) {
        existingAttachments.assignAll(member.attachments);
        final attachment = member.attachments.first;
        selectedDocType.value = attachment.documentType;
        docNumberController.text = attachment.documentNumber ?? '';
        docDescriptionController.text = attachment.description ?? '';
      } else if (editingMemberId != null) {
        fetchMemberDetails(editingMemberId!);
      }
    }
  }

  Future<void> fetchMemberDetails(String id) async {
    try {
      final member = await _repository.fetchMemberDetails(id);
      if (member != null && member.attachments.isNotEmpty) {
        existingAttachments.assignAll(member.attachments);
        final attachment = member.attachments.first;
        selectedDocType.value = attachment.documentType;
        docNumberController.text = attachment.documentNumber ?? '';
        docDescriptionController.text = attachment.description ?? '';
      }
    } catch (e) {
      debugPrint('Error fetching member details: $e');
    }
  }

  void removeExistingAttachmentAt(int index) {
    if (index >= 0 && index < existingAttachments.length) {
      existingAttachments.removeAt(index);
    }
  }

  DateTime? _tryParseDate(String? raw) {
    final v = raw?.trim();
    if (v == null || v.isEmpty) return null;
    final normalized = v.contains(' ') && !v.contains('T') ? v.replaceFirst(' ', 'T') : v;
    return DateTime.tryParse(normalized);
  }

  @override
  void onClose() {
    teamMemberCodeController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    fatherNameController.dispose();
    aadharController.dispose();
    panController.dispose();
    mobileController.dispose();
    emailController.dispose();
    dobController.dispose();
    dojController.dispose();
    lastWorkingDateController.dispose();
    docNumberController.dispose();
    docDescriptionController.dispose();
    super.onClose();
  }

  Future<void> fetchRoles() async {
    try {
      final fetched = await _repository.fetchRoles();
      roles.assignAll(fetched);
    } catch (_) {}
  }

  Future<void> fetchDocumentTypes() async {
    if (isLoadingDocumentTypes.value) return;
    isLoadingDocumentTypes.value = true;
    try {
      final fetched = await _repository.fetchDocumentTypes();
      documentTypes.assignAll(fetched);
    } catch (_) {}
    finally {
      isLoadingDocumentTypes.value = false;
    }
  }

  Future<void> pickDob(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    _dob = picked;
    dobController.text = _fmtUiDate(picked);
  }

  Future<void> pickDoj(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _doj ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked == null) return;
    _doj = picked;
    dojController.text = _fmtUiDate(picked);
  }

  Future<void> pickLastWorkingDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastWorkingDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked == null) return;
    _lastWorkingDate = picked;
    lastWorkingDateController.text = _fmtUiDate(picked);
  }

  void addAttachment(File file) {
    attachments.add(file);
  }

  void removeAttachmentAt(int index) {
    if (index < 0 || index >= attachments.length) return;
    attachments.removeAt(index);
  }

  Future<void> submit() async {
    if (isSubmitting.value) return;
    FocusManager.instance.primaryFocus?.unfocus();

    String vendorId = '';
    final args = Get.arguments;
    if (args is Map && (args['vendorId']?.toString().trim().isNotEmpty ?? false)) {
      vendorId = args['vendorId'].toString().trim();
    }
    if (vendorId.isEmpty) {
      final p = Get.parameters['vendorId']?.toString().trim();
      if (p != null && p.isNotEmpty) vendorId = p;
    }
    if (vendorId.isEmpty) {
      final ud = await StorageHelper.getUserData();
      final savedVendorId = ud?.vendorId?.toString().trim();
      if (savedVendorId != null && savedVendorId.isNotEmpty) {
        vendorId = savedVendorId;
      } else {
        final id = ud?.id?.toString().trim();
        if (id != null && id.isNotEmpty) vendorId = id;
      }
    }
    if (vendorId.isEmpty) {
      final details = await StorageHelper.getUserDetails();
      final id = details?.userId.toString().trim();
      if (id != null && id.isNotEmpty) vendorId = id;
    }

    final teamMemberCode = teamMemberCodeController.text.trim();
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final fatherName = fatherNameController.text.trim();
    final aadharNo = aadharController.text.trim();
    final panNo = panController.text.trim().toUpperCase();
    final mobile = mobileController.text.trim();
    final email = emailController.text.trim().toLowerCase();

    if (vendorId.isEmpty ||
        teamMemberCode.isEmpty ||
        firstName.isEmpty ||
        lastName.isEmpty ||
        fatherName.isEmpty ||
        _dob == null ||
        selectedGender.value.isEmpty ||
        selectedRoleId.value.isEmpty ||
        aadharNo.isEmpty ||
        mobile.isEmpty ||
        email.isEmpty) {
      showCommonDialog(
        title: 'Missing Fields',
        message: 'Please fill all required fields.',
        isError: true,
      );
      return;
    }

    if (mobile.length != 10 || int.tryParse(mobile) == null) {
      showCommonDialog(title: 'Error', message: 'Please enter a valid 10-digit mobile number', isError: true);
      return;
    }

    if (!GetUtils.isEmail(email)) {
      showCommonDialog(title: 'Error', message: 'Please enter a valid email', isError: true);
      return;
    }

    if (!email.endsWith('@gmail.com')) {
      showCommonDialog(
        title: 'Error',
        message: 'Please enter a valid Gmail address (e.g. name@gmail.com)',
        isError: true,
      );
      return;
    }

    final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
    if (panNo.isNotEmpty && !panRegex.hasMatch(panNo)) {
      showCommonDialog(
        title: 'Error',
        message: 'Please enter a valid PAN (e.g. ABCDE1234F)',
        isError: true,
      );
      return;
    }

    if (aadharNo.length < 12) {
      showCommonDialog(title: 'Error', message: 'Please enter a valid Aadhar number', isError: true);
      return;
    }

    final data = <String, dynamic>{
      "vendorId": vendorId,
      "teamMember": teamMemberCode,
      "firstName": firstName,
      "lastName": lastName,
      "dob": _toIsoUtc(_dob!),
      "fatherName": fatherName,
      "gender": selectedGender.value,
      "roleId": selectedRoleId.value,
      "aadharNo": aadharNo,
      "mobile": mobile,
      "email": email,
    };

    if (panNo.isNotEmpty) {
      data["panNo"] = panNo;
    }
    if (_doj != null) {
      data["doj"] = _toIsoUtc(_doj!);
    }
    if (_lastWorkingDate != null) {
      data["lastWorkingDate"] = _toIsoUtc(_lastWorkingDate!);
    }

    final documentType = selectedDocType.value.trim().isEmpty ? 'VENDOR' : selectedDocType.value.trim();
    final documentNumber = docNumberController.text.trim();
    final description = docDescriptionController.text.trim();

    isSubmitting.value = true;
    try {
      final isEditing = editingMemberId != null;
      final response = await _repository.submitVendorTeamMember(
        data: data,
        attachments: attachments,
        documentType: documentType,
        documentNumber: documentNumber,
        description: description,
        editingMemberId: editingMemberId,
      );

      final status = response?['status']?.toString();
      final msg = response?['message']?.toString();

      if (status?.toLowerCase() == 'success') {
        Get.back(result: true);
        showCommonDialog(
          title: 'Success',
          message: msg ?? (isEditing ? 'Team member updated successfully' : 'Team member created successfully'),
          isError: false,
        );
      } else {
        showCommonDialog(
          title: 'Error',
          message: msg ?? (isEditing ? 'Failed to update team member' : 'Failed to create team member'),
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
    } finally {
      isSubmitting.value = false;
    }
  }

  static String _fmtUiDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
  }

  static String _toIsoUtc(DateTime d) {
    return DateTime.utc(d.year, d.month, d.day).toIso8601String();
  }
}
