import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../controllers/cn_form_controller.dart';
import 'cn_details_dialog.dart';

class InstructionsStep extends StatefulWidget {
  final CnFormController controller;

  const InstructionsStep({super.key, required this.controller});

  @override
  State<InstructionsStep> createState() => _InstructionsStepState();
}

class _InstructionsStepState extends State<InstructionsStep> {
  bool _isInstructionsListExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Collapsible Header section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() {
                        _isInstructionsListExpanded = !_isInstructionsListExpanded;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Obx(() {
                        final count = controller.instructions.length;
                        return Row(
                          children: [
                            Text(
                              'Added Instructions',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0369A1),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              _isInstructionsListExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                              color: Colors.grey.shade500,
                              size: 20,
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    controller.clearInstructionForm();
                    _showInstructionFormDialog(context, controller);
                  },
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text(
                    'Add Instruction',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.08),
                    foregroundColor: theme.colorScheme.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    minimumSize: const Size(0, 42),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(() {
              final count = controller.instructions.length;
              return AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: _isInstructionsListExpanded
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (count == 0)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade200,
                                ),
                              ),
                              child: Text(
                                'No instructions added yet',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: count,
                              itemBuilder: (context, index) {
                                final it = controller.instructions[index];
                                return _InstructionCardItem(
                                  index: index,
                                  it: it,
                                  controller: controller,
                                  onShowDetails: () => _showInstructionDetailsDialog(context, it),
                                  onEdit: () {
                                    controller.editInstruction(index);
                                    _showInstructionFormDialog(context, controller, editIndex: index);
                                  },
                                );
                              },
                            ),
                          const SizedBox(height: 12),
                        ],
                      )
                    : const SizedBox.shrink(),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _showInstructionFormDialog(BuildContext context, CnFormController controller, {int? editIndex}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = editIndex != null;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, dialogConstraints) {
              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                  maxWidth: MediaQuery.of(context).size.width * 0.95,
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
                          Text(
                            isEditing ? 'Edit Instruction' : 'Add New Instruction',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              controller.clearInstructionForm();
                              Navigator.pop(context);
                            },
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
                            Obx(() => LazyMockupSearchableDropdown<String>(
                              label: 'Instruction Type *',
                              hint: 'Select Instruction Type',
                              value: controller.selectedInstructionTypeId.value,
                              endpoint: Endpoints.searchGeneralCode(),
                              optionLabel: 'codeValue',
                              optionValue: 'id',
                              labelField: 'codeValue',
                              payload: const {
                                'sortBy': 'codeValue',
                                'sortOrder': 'asc',
                                'filters': {'codeType': 'InstructionType'},
                              },
                              selectedOptionData: controller.selectedInstructionTypeId.value == null
                                  ? null
                                  : {
                                      'id': controller.selectedInstructionTypeId.value,
                                      'codeValue': controller.instructionTypeOptions.firstWhereOrNull((e) => e['id'] == controller.selectedInstructionTypeId.value)?['value'] ?? '',
                                    },
                              onChanged: (val) {
                                controller.selectInstructionType(val);
                              },
                              onOptionSelected: (opt) {
                                if (opt is Map) {
                                  final option = {
                                    'id': opt['id']?.toString() ?? '',
                                    'value': opt['codeValue']?.toString() ?? '',
                                  };
                                  if (!controller.instructionTypeOptions.any((e) => e['id'] == option['id'])) {
                                    controller.instructionTypeOptions.add(option);
                                  }
                                }
                              },
                            )),
                            const SizedBox(height: 12),
                            Obx(() {
                              final typeSelected = (controller.selectedInstructionTypeId.value ?? '').isNotEmpty;
                              final isLoading = controller.isLoadingInstructionNames.value;
                              final enabled = typeSelected && !isLoading;

                              return Opacity(
                                opacity: enabled ? 1.0 : 0.55,
                                child: IgnorePointer(
                                  ignoring: !enabled,
                                  child: LazyMockupSearchableDropdown<String>(
                                    label: 'Instruction Name *',
                                    hint: isLoading ? 'Loading...' : 'Select Instruction',
                                    value: controller.selectedInstructionNameId.value,
                                    endpoint: Endpoints.searchInstruction(),
                                    optionLabel: 'nameCode',
                                    optionValue: 'id',
                                    labelField: 'nameCode',
                                    payload: {
                                      'sortBy': 'name',
                                      'sortOrder': 'asc',
                                      'filters': {'instructionTypeId': controller.selectedInstructionTypeId.value ?? ''},
                                    },
                                    selectedOptionData: controller.selectedInstructionNameId.value == null
                                        ? null
                                        : {
                                            'id': controller.selectedInstructionNameId.value,
                                            'nameCode': controller.instructionNameOptions.firstWhereOrNull((e) => e['id'] == controller.selectedInstructionNameId.value)?['value'] ?? '',
                                          },
                                    onChanged: (val) {
                                      controller.selectInstructionName(val);
                                    },
                                    onOptionSelected: (opt) {
                                      if (opt is Map) {
                                        final option = {
                                          'id': opt['id']?.toString() ?? '',
                                          'value': opt['nameCode']?.toString() ?? opt['name']?.toString() ?? '',
                                          'plainName': opt['name']?.toString() ?? '',
                                          'description': opt['description']?.toString() ?? '',
                                        };
                                        if (!controller.instructionNameOptions.any((e) => e['id'] == option['id'])) {
                                          controller.instructionNameOptions.add(option);
                                        }
                                        
                                        // Auto populate description if available
                                        final desc = opt['description']?.toString() ?? '';
                                        if (desc.isNotEmpty) {
                                          controller.instructionDescriptionController.text = desc;
                                        }
                                      }
                                    },
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 12),
                            CustomTextField(
                              controller: controller.instructionDescriptionController,
                              label: 'Description *',
                              hintText: 'Enter Instruction Description',
                              maxLines: 3,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              controller.clearInstructionForm();
                              Navigator.pop(context);
                            },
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
                          Obx(() {
                            final okType = (controller.selectedInstructionTypeId.value ?? '').isNotEmpty;
                            final okName = (controller.selectedInstructionNameId.value ?? '').isNotEmpty;

                            return AnimatedBuilder(
                              animation: controller.instructionDescriptionController,
                              builder: (context, _) {
                                final okDesc = controller.instructionDescriptionController.text.trim().isNotEmpty;
                                final canSave = okType && okName && okDesc;

                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ElevatedButton(
                                      onPressed: canSave
                                          ? () {
                                              final wasEditing = isEditing;
                                              controller.addInstruction();
                                              SnackbarHelper.showSuccess(
                                                wasEditing ? 'Instruction updated successfully.' : 'Instruction added successfully.',
                                              );
                                            }
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: colorScheme.primary,
                                        elevation: 0,
                                        side: canSave ? BorderSide(color: colorScheme.primary, width: 1.0) : BorderSide(color: Colors.grey.shade300),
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
                                      onPressed: canSave
                                          ? () {
                                              final wasEditing = isEditing;
                                              controller.addInstruction();
                                              Navigator.pop(context);
                                              SnackbarHelper.showSuccess(
                                                wasEditing ? 'Instruction updated successfully.' : 'Instruction added successfully.',
                                              );
                                            }
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: colorScheme.primary,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(17),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 14),
                                      ),
                                      child: Text(
                                        isEditing ? 'Update & Close' : 'Save & Close',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showInstructionDetailsDialog(BuildContext context, Map<String, dynamic> it) {
    CnDetailsDialog.show(
      context,
      title: (it['instructionName'] ?? 'Instruction Details').toString().trim(),
      details: [
        CnDetailItem('Instruction Type', (it['instructionType'] ?? '').toString()),
        CnDetailItem('Description', (it['description'] ?? '').toString()),
      ],
    );
  }
}

class _InstructionCardItem extends StatelessWidget {
  final int index;
  final Map<String, dynamic> it;
  final CnFormController controller;
  final VoidCallback onShowDetails;
  final VoidCallback onEdit;

  const _InstructionCardItem({
    required this.index,
    required this.it,
    required this.controller,
    required this.onShowDetails,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final type = (it['instructionType'] ?? '').toString();
    final name = (it['instructionName'] ?? '').toString();
    final desc = (it['description'] ?? '').toString();

    return Obx(() {
      final isEditingThis = controller.editingInstructionIndex.value == index;

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isEditingThis ? theme.colorScheme.primary : Colors.grey.shade200,
            width: isEditingThis ? 1.5 : 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40091E42),
              blurRadius: 8,
              spreadRadius: -2,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Color(0x14091E42),
              blurRadius: 0,
              spreadRadius: 1,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: theme.colorScheme.primary.withValues(alpha: 0.06),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '#${index + 1}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        name.isNotEmpty ? name : 'Instruction',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: onShowDetails,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.visibility_outlined,
                            color: theme.colorScheme.primary,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onEdit,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            color: Color(0xFF475569),
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          if (isEditingThis) {
                            controller.clearInstructionForm();
                          }
                          controller.removeInstruction(index);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFDC2626),
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onShowDetails,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'INSTRUCTION TYPE',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            type.isNotEmpty ? type : '-',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DESCRIPTION',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            desc.isNotEmpty ? desc : '-',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
