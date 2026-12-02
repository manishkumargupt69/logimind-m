import 'package:flutter/material.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import '../../models/mechanic_assignment_model.dart';

class MechanicSearchDropdown extends StatelessWidget {
  final String label;
  final String hint;
  final String? value;
  final String? workSubGroupId;
  final ValueChanged<MechanicOption>? onMechanicSelected;
  final ValueChanged<dynamic>? onOptionSelected;
  final ValueChanged<String?>? onChanged;

  const MechanicSearchDropdown({
    super.key,
    this.label = "Mechanic Name",
    this.hint = "Select Mechanic",
    this.value,
    this.workSubGroupId,
    this.onMechanicSelected,
    this.onOptionSelected,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LazyMockupSearchableDropdown<String>(
      label: label,
      hint: hint,
      value: value,
      endpoint: Endpoints.searchMechanic(),
      payload: {
        "sortBy": "createdAt",
        "sortOrder": "desc",
        "include": {
          "mechanicType": {
            "select": {"codeValue": true}
          },
          "skillMatrix": {
            "where": {"workSubGroupId": workSubGroupId},
            "select": {
              "workSubGroupId": true,
              "workSubGroup": {
                "select": {
                  "itemWorkSubGroupId": true,
                  "itemWorkSubGroup": {
                    "select": {"codeValue": true}
                  }
                }
              },
              "skillLevel": {
                "select": {"codeValue": true}
              },
            }
          }
        },
        "filters": {"skillMatrix.workSubGroupId": workSubGroupId},
        "page": 1,
        "limit": 10
      },
      optionLabel: "displayName",
      optionValue: "id",
      labelField: "name",
      responseTransform: (response) {
        final list = response['data']['data'] as List;
        return list.map((item) {
          String skillLevel = 'N/A';
          try {
            final skillMatrix = item['skillMatrix'];
            if (skillMatrix is List && skillMatrix.isNotEmpty) {
              final firstSkill = skillMatrix.first;
              if (firstSkill is Map) {
                final skillLevelData = firstSkill['skillLevel'];
                if (skillLevelData is Map) {
                  skillLevel = skillLevelData['codeValue']?.toString() ?? 'N/A';
                }
              }
            }
          } catch (_) {}

          return {
            ...Map<String, dynamic>.from(item as Map),
            'displayName': '${item['name'] ?? ''} - $skillLevel',
          };
        }).toList();
      },
      onChanged: (val) {
        onChanged?.call(val);
      },
      onOptionSelected: (data) {
        if (data != null) {
          try {
            final Map<String, dynamic> castedData =
                Map<String, dynamic>.from(data as Map);
            final mechanic = MechanicOption.fromJson(castedData);
            onMechanicSelected?.call(mechanic);
          } catch (e) {
            debugPrint("Error parsing MechanicOption: $e");
          }
        }
        onOptionSelected?.call(data);
      },
    );
  }
}
