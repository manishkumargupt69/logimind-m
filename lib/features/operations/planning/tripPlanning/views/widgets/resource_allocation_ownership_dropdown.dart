import 'package:flutter/material.dart';
import '../../../../../../core/services/api/endpoints.dart';
import '../../../../../../core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';

class ResourceAllocationOwnershipDropdown extends StatelessWidget {
  final String label;
  final String? selectedValue;
  final ValueChanged<String?> onChanged;

  const ResourceAllocationOwnershipDropdown({
    super.key,
    required this.label,
    required this.selectedValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LazyMockupSearchableDropdown<String>(
      label: label,
      hint: 'Select Ownership Type',
      value: selectedValue,
      endpoint: Endpoints.searchGeneralCode(),
      optionLabel: 'codeValue',
      optionValue: 'codeValue',
      labelField: 'codeValue',
      payload: const {
        "page": 1,
        "limit": 25,
        "sortBy": "codeValue",
        "sortOrder": "asc",
        "filters": {
          "codeType": "OwnershipType"
        }
      },
      onChanged: onChanged,
    );
  }
}
