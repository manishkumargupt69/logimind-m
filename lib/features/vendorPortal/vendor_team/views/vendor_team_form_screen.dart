import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/utils/camera/camera_service.dart';
import 'package:transportation/core/utils/permissions/permission_handler.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/vendor_team_form_controller.dart';

class VendorTeamFormScreen extends GetView<VendorTeamFormController> {
  const VendorTeamFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Get.isDarkMode ? AppColors.black : const Color(0xFFF8FAFC),
      appBar: AppBar(
        toolbarHeight: 72.0,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leadingWidth: 72,
        leading: Center(
          child: GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.0),
                color: Colors.white.withValues(alpha: 0.15),
              ),
              child: const Center(child: Icon(Icons.arrow_back, size: 20, color: AppColors.white)),
            ),
          ),
        ),
        title: Text(
          controller.editingMemberId != null ? 'Edit Team Member' : 'New Team Member',
          style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.white, letterSpacing: 0.5, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Obx(
          () => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: controller.firstNameController,
                        label: 'First Name',
                        hintText: 'Enter First Name',
                        textInputAction: TextInputAction.next,
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: controller.lastNameController,
                        label: 'Last Name',
                        hintText: 'Enter Last Name',
                        textInputAction: TextInputAction.next,
                        isRequired: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: controller.fatherNameController,
                  label: 'Father Name',
                  hintText: 'Enter Father Name',
                  textInputAction: TextInputAction.next,
                  isRequired: true,
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Date of Birth',
                        hintText: 'Select DOB',
                        controller: controller.dobController,
                        readOnly: true,
                        onTap: () => controller.pickDob(context),
                        suffixIcon: const Icon(Icons.calendar_month, size: 18),
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SearchableDropdown<String>(
                        label: 'Gender *',
                        hint: 'Select Gender',
                        value: controller.selectedGender.value.isEmpty
                            ? null
                            : controller.selectedGender.value,
                        isRequired: true,
                        items: const [
                          SearchableDropdownItem(value: 'MALE', label: 'Male'),
                          SearchableDropdownItem(value: 'FEMALE', label: 'Female'),
                          SearchableDropdownItem(value: 'OTHER', label: 'Other'),
                        ],
                        onChanged: (v) =>
                            controller.selectedGender.value = v ?? '',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                LazyMockupSearchableDropdown<String>(
                  label: 'Web Role Name *',
                  hint: 'Select Web Role',
                  value: controller.selectedRoleId.value.isEmpty
                      ? null
                      : controller.selectedRoleId.value,
                  endpoint: Endpoints.searchRole(),
                  optionLabel: 'nameCode',
                  optionValue: 'id',
                  labelField: 'nameCode',
                  selectedOptionData: controller.selectedRoleId.value.isEmpty
                      ? null
                      : {
                          'id': controller.selectedRoleId.value,
                          'nameCode': controller.roles.firstWhereOrNull(
                            (r) => r['id'] == controller.selectedRoleId.value,
                          )?['name']?.toString() ?? '',
                        },
                  payload: const {
                    "sortBy": "nameCode",
                    "sortOrder": "asc",
                  },
                  onChanged: (v) {
                    controller.selectedRoleId.value = v ?? '';
                  },
                  isRequired: true,
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: controller.teamMemberCodeController,
                        label: 'Team Member Code',
                        hintText: 'Enter Member Code',
                        textInputAction: TextInputAction.next,
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: controller.mobileController,
                        label: 'Mobile',
                        hintText: 'Enter Mobile Number',
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        maxLength: 10,
                        isRequired: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: controller.emailController,
                        label: 'Email',
                        hintText: 'name@gmail.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        ],
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: controller.aadharController,
                        label: 'Aadhar No',
                        hintText: 'Enter 12-digit Aadhar',
                        keyboardType: TextInputType.number,
                        maxLength: 12,
                        textInputAction: TextInputAction.next,
                        isRequired: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: controller.panController,
                  label: 'PAN No',
                  hintText: 'ABCDE1234F',
                  maxLength: 10,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[0-9A-Za-z]'),
                    ),
                    LengthLimitingTextInputFormatter(10),
                    _UpperCaseTextFormatter(),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Date of Joining',
                        hintText: 'Select Date',
                        controller: controller.dojController,
                        readOnly: true,
                        onTap: () => controller.pickDoj(context),
                        suffixIcon: const Icon(Icons.calendar_month, size: 18),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Last Working Date',
                        hintText: 'Select Date',
                        controller: controller.lastWorkingDateController,
                        readOnly: true,
                        onTap: () =>
                            controller.pickLastWorkingDate(context),
                        suffixIcon: const Icon(Icons.calendar_month, size: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Obx(() {
                  final hasDoc = controller.selectedDocType.value.isNotEmpty ||
                      controller.existingAttachments.isNotEmpty ||
                      controller.attachments.isNotEmpty;
                  final totalDocs = controller.existingAttachments.length +
                      controller.attachments.length;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Documents',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Total Documents: ${totalDocs > 0 ? totalDocs : (hasDoc ? 1 : 0)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _showDocumentUploadDialog(context),
                            icon: const Icon(Icons.add, size: 12),
                            label: Text(
                              hasDoc ? 'Edit Document' : 'Add Document',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (!hasDoc)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: const Center(
                            child: Text(
                              'No documents uploaded yet.',
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ),
                        )
                      else
                        Card(
                          margin: EdgeInsets.zero,
                          elevation: 0,
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F3FB),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(11),
                                    topRight: Radius.circular(11),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.folder_open,
                                            size: 18,
                                            color: Colors.blue,
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              controller.selectedDocType.value.isNotEmpty
                                                  ? controller.selectedDocType.value
                                                  : 'Document',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                                color: Colors.black87,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          if (controller.docNumberController.text.isNotEmpty) ...[
                                            Flexible(
                                              child: Text(
                                                ' (${controller.docNumberController.text})',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.normal,
                                                  fontSize: 12,
                                                  color: Colors.black54,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade200,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '$totalDocs Files',
                                            style: const TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () {
                                            controller.selectedDocType.value = '';
                                            controller.docNumberController.clear();
                                            controller.docDescriptionController.clear();
                                            controller.attachments.clear();
                                            controller.existingAttachments.clear();
                                          },
                                          child: Icon(Icons.delete_outline, size: 18, color: theme.colorScheme.error),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (controller.existingAttachments.isNotEmpty || controller.attachments.isNotEmpty)
                                ListView(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(12),
                                  children: [
                                    // 1. Existing Attachments from Server
                                    ...controller.existingAttachments.asMap().entries.map((entry) {
                                      final idx = entry.key;
                                      final att = entry.value;
                                      final name = att.documentNumber != null && att.documentNumber!.isNotEmpty
                                          ? '${att.documentType} • ${att.documentNumber}'
                                          : att.documentType;

                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEFF6FF),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(6),
                                                child: att.attachmentUrl.toLowerCase().endsWith('.pdf')
                                                    ? const Icon(Icons.picture_as_pdf, color: Colors.red, size: 20)
                                                    : Image.network(
                                                        att.attachmentUrl,
                                                        fit: BoxFit.cover,
                                                        errorBuilder: (c, e, s) => const Icon(
                                                          Icons.description_outlined,
                                                          color: Colors.blue,
                                                          size: 20,
                                                        ),
                                                      ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    name,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 12,
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    att.description?.isNotEmpty == true ? att.description! : 'Saved Attachment',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      color: Colors.black54,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, size: 18),
                                              onPressed: () => controller.removeExistingAttachmentAt(idx),
                                              color: Colors.red.shade400,
                                              tooltip: 'Remove',
                                            ),
                                          ],
                                        ),
                                      );
                                    }),

                                    // 2. Newly Added Local Attachments
                                    ...controller.attachments.asMap().entries.map((entry) {
                                      final idx = entry.key;
                                      final file = entry.value;
                                      final name = file.path.split('/').last.split('\\').last;
                                      final size = file.lengthSync();
                                      final sizeStr = '${(size / 1024).toStringAsFixed(1)} KB (New)';

                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF1EEFA),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(6),
                                                child: Image.file(
                                                  file,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (c, o, s) =>
                                                      const Icon(Icons.insert_drive_file, size: 20),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    name,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 12,
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    sizeStr,
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      color: Colors.green,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, size: 18),
                                              onPressed: () => controller.removeAttachmentAt(idx),
                                              color: Colors.black54,
                                              tooltip: 'Remove',
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                )
                              else
                                const Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Center(
                                    child: Text(
                                      'No files attached to this document.',
                                      style: TextStyle(color: Colors.grey, fontSize: 11),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  );
                }),
                const SizedBox(height: 24),
                CustomButton(
                  text: controller.editingMemberId != null ? 'Update' : 'Submit',
                  onPressed: controller.submit,
                  height: 50,
                  isLoading: controller.isSubmitting.value,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDocumentUploadDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final colorScheme = theme.colorScheme;

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(dialogContext).size.height * 0.85,
              maxWidth: MediaQuery.of(dialogContext).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Upload Document',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(dialogContext).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Obx(
                          () => SearchableDropdown<String>(
                            label: 'Document Type',
                            hint: 'Select Document Type',
                            value: controller.selectedDocType.value.isEmpty
                                ? null
                                : controller.selectedDocType.value,
                            items: controller.documentTypes
                                .map(
                                  (e) => SearchableDropdownItem<String>(
                                    value: e['value']?.toString() ?? '',
                                    label: e['value']?.toString() ?? '',
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                controller.selectedDocType.value = v ?? '',
                          ),
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: controller.docNumberController,
                          label: 'Document Number',
                          hintText: 'Enter Document Number',
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: controller.docDescriptionController,
                          label: 'Description',
                          hintText: 'Enter Description',
                          maxLines: 4,
                          maxLength: 200,
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: 16),
                        Obx(() {
                          final isFormValid = controller.selectedDocType.value.isNotEmpty;
                          final hasFile = controller.attachments.isNotEmpty;
                          final fileCount = controller.attachments.length;
                          final displayFileName = fileCount == 1
                              ? controller.attachments.first.path.split('/').last
                              : '$fileCount files selected';

                          return GestureDetector(
                            onTap: isFormValid
                                ? () => _pickAttachment(dialogContext)
                                : null,
                            child: Container(
                              height: 72,
                              decoration: BoxDecoration(
                                color: hasFile
                                    ? const Color(0xFFE8F5E9)
                                    : (isFormValid
                                        ? const Color(0xFFF5F3FF)
                                        : const Color(0xFFF9FAFB)),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: hasFile
                                      ? const Color(0xFF81C784)
                                      : (isFormValid
                                          ? colorScheme.primary.withValues(alpha: 0.3)
                                          : Colors.grey.shade200),
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      hasFile ? Icons.check_circle : Icons.add_circle_outline_outlined,
                                      color: hasFile ? const Color(0xFF2E7D32) : (isFormValid ? colorScheme.primary : Colors.grey),
                                      size: 24,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            hasFile ? 'File Selected' : 'Upload Files',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: hasFile ? const Color(0xFF2E7D32) : (isFormValid ? colorScheme.primary : Colors.grey),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            hasFile
                                                ? displayFileName
                                                : (isFormValid
                                                    ? 'Click to select and upload document'
                                                    : 'Select document type first'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: hasFile ? const Color(0xFF2E7D32) : (isFormValid ? Colors.black54 : Colors.red.shade400),
                                              fontWeight: (isFormValid || hasFile) ? FontWeight.normal : FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (hasFile)
                                      GestureDetector(
                                        onTap: () {
                                          controller.attachments.clear();
                                        },
                                        child: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                          size: 20,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                          foregroundColor: Colors.grey.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        child: const Text(
                          'Close',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              if (controller.selectedDocType.value.isEmpty) {
                                Get.snackbar(
                                  'Required Field',
                                  'Document Type is required to save.',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor: Colors.red.shade50,
                                  colorText: Colors.red.shade900,
                                );
                                return;
                              }
                              Get.snackbar(
                                'Success',
                                'Document saved successfully.',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: const Color(0xFFE8F5E9),
                                colorText: const Color(0xFF2E7D32),
                                icon: const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32)),
                                duration: const Duration(seconds: 2),
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: colorScheme.primary,
                              elevation: 0,
                              side: BorderSide(color: colorScheme.primary, width: 1.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                            ),
                            child: const Text(
                              'Save',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              if (controller.selectedDocType.value.isEmpty) {
                                Get.snackbar(
                                  'Required Field',
                                  'Document Type is required to save.',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor: Colors.red.shade50,
                                  colorText: Colors.red.shade900,
                                );
                                return;
                              }
                              Navigator.of(dialogContext).pop();
                              Get.snackbar(
                                'Success',
                                'Document saved successfully.',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: const Color(0xFFE8F5E9),
                                colorText: const Color(0xFF2E7D32),
                                icon: const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32)),
                                duration: const Duration(seconds: 2),
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                            ),
                            child: const Text(
                              'Save & Close',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickAttachment(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(ctx).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Upload file',
              style: Theme.of(
                ctx,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _SourceOption(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  onTap: () async {
                    Navigator.pop(ctx);
                    if (await AppPermissionHandler()
                        .requestCameraPermission()) {
                      if (context.mounted) {
                        final file = await CameraService.openCustomCamera(
                          context,
                        );
                        if (file != null) controller.addAttachment(file);
                      }
                    }
                  },
                ),
                _SourceOption(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: () async {
                    Navigator.pop(ctx);
                    if (await AppPermissionHandler()
                        .requestGalleryPermission()) {
                      if (context.mounted) {
                        final file = await Navigator.push<File>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CustomGalleryPage(),
                          ),
                        );
                        if (file != null) controller.addAttachment(file);
                      }
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final upper = newValue.text.toUpperCase();
    return newValue.copyWith(
      text: upper,
      selection: newValue.selection,
      composing: TextRange.empty,
    );
  }
}

