import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/dropdowns/searchable_dropdown.dart';
import '../../models/entity_item_model.dart';

class FaceEntitySelectionSection extends StatelessWidget {
  final String? selectedEntityType;
  final EntityItemModel? selectedEntity;
  final ValueChanged<String?> onEntityTypeChanged;
  final ValueChanged<EntityItemModel?> onEntitySelected;

  const FaceEntitySelectionSection({
    super.key,
    required this.selectedEntityType,
    required this.selectedEntity,
    required this.onEntityTypeChanged,
    required this.onEntitySelected,
  });

  Uri _getEndpointForType(String? type) {
    if (type == 'Vendor') return Endpoints.searchVendor();
    if (type == 'Employee') return Endpoints.searchEmployee();
    return Endpoints.searchDriver();
  }

  Map<String, dynamic> _getPayloadForType(String? type) {
    if (type == 'Vendor') {
      return const {
        "select": {
          "id": true,
          "vendorName": true,
          "vendorCode": true,
          "nameCode": true,
        }
      };
    }
    if (type == 'Employee') {
      return const {
        "select": {
          "id": true,
          "empName": true,
          "empCode": true,
          "nameCode": true,
        }
      };
    }
    return const {
      "select": {
        "id": true,
        "name": true,
        "code": true,
        "nameCode": true,
        "faceRegistered": true,
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dropdown 1: Entity Type (Searchable Dropdown)
        Text(
          'select_entity_type'.tr,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        SearchableDropdown<String>(
          label: 'entity_type'.tr,
          hint: 'select_entity_type_hint'.tr,
          value: selectedEntityType,
          isRequired: true,
          items: [
            SearchableDropdownItem(value: 'Driver', label: 'driver'.tr),
            SearchableDropdownItem(value: 'Vendor', label: 'vendor'.tr),
            SearchableDropdownItem(value: 'Employee', label: 'employee'.tr),
          ],
          onChanged: onEntityTypeChanged,
        ),
        const SizedBox(height: 20),

        // Dropdown 2: Entity Master Selection (LazyMockupSearchableDropdown)
        if (selectedEntityType != null) ...[
          Text(
            'select_entity_master'.trParams({'entity': selectedEntityType?.toLowerCase().tr ?? ''}),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Builder(
            builder: (context) {
              final type = selectedEntityType;
              final localizedType = type?.toLowerCase().tr ?? '';
              Map<String, dynamic>? selectedData;
              if (selectedEntity != null) {
                selectedData = {
                  'id': selectedEntity!.id,
                  'nameCode': selectedEntity!.displayName,
                  'name': selectedEntity!.name,
                  'code': selectedEntity!.code,
                };
              }

              return LazyMockupSearchableDropdown<String>(
                key: ValueKey(type),
                label: 'entity_master_label'.trParams({'entity': localizedType}),
                hint: '${'search_select'.tr} $localizedType',
                value: selectedEntity?.id,
                selectedOptionData: selectedData,
                endpoint: _getEndpointForType(type),
                optionLabel: 'nameCode',
                optionValue: 'id',
                labelField: 'nameCode',
                payload: _getPayloadForType(type),
                isRequired: true,
                onChanged: (val) {
                  if (val == null) {
                    onEntitySelected(null);
                  }
                },
                onOptionSelected: (data) {
                  if (data is Map) {
                    final mapData = Map<String, dynamic>.from(data);
                    EntityItemModel? entity;
                    if (type == 'Driver') {
                      entity = EntityItemModel.fromDriverJson(mapData);
                    } else if (type == 'Vendor') {
                      entity = EntityItemModel.fromVendorJson(mapData);
                    } else if (type == 'Employee') {
                      entity = EntityItemModel.fromEmployeeJson(mapData);
                    }
                    onEntitySelected(entity);
                  } else {
                    onEntitySelected(null);
                  }
                },
              );
            },
          ),
          const SizedBox(height: 24),
        ],

        // Entity Info Card if selected
        if (selectedEntity != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.badge, color: theme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'selected_entity_details'.tr,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${'name_label'.tr}: ${selectedEntity!.name}', style: theme.textTheme.bodyMedium),
                Text('${'code_label'.tr}: ${selectedEntity!.code}', style: theme.textTheme.bodyMedium),
                Text('${'type_label'.tr}: ${selectedEntity!.entityType.toLowerCase().tr}', style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
      ],
    );
  }
}
