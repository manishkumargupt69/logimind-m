import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/job_sheet_form_controller.dart';
import 'steps_shared_widgets.dart';

class Step8ReviewSubmit extends GetView<JobSheetFormController> {
  const Step8ReviewSubmit({super.key});

  void _showDriverCounsellingDialog(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    controller.fetchDriverCounselling();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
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
                      const Text(
                        'Driver Counselling',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Obx(() {
                    if (controller.isLoadingCounselling.value) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (controller.driverCounsellings.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Text(
                            'No counselling records found for this period.',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: controller.driverCounsellings.length,
                      itemBuilder: (context, idx) {
                        final counselling = controller.driverCounsellings[idx];

                        Widget buildDetailRow(String label, String value) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 100,
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    value,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        String formattedDate = counselling['counceillingDate'] ?? '-';
                        if (formattedDate != '-') {
                          try {
                            final parsed = DateTime.tryParse(formattedDate);
                            if (parsed != null) {
                              formattedDate = DateFormat('dd-MMM-yyyy').format(parsed);
                            }
                          } catch (_) {}
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      counselling['docNumber'] ?? '-',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        counselling['docType']?['codeValue'] ?? '-',
                                        style: TextStyle(
                                          color: colorScheme.primary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 16),
                                buildDetailRow('Date', formattedDate),
                                buildDetailRow('Driver', counselling['driver']?['nameCode'] ?? '-'),
                                buildDetailRow('Fleet Name', counselling['fleetName'] ?? '-'),
                                buildDetailRow('Segment Name', counselling['segmentName'] ?? '-'),
                                buildDetailRow('Supervisor', counselling['fleetSupervisorName'] ?? '-'),
                                if (counselling['fleetSupervisorRemarks'] != null &&
                                    counselling['fleetSupervisorRemarks'].toString().trim().isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Remarks:',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    counselling['fleetSupervisorRemarks'],
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade200),
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, size: 14),
                        label: const Text('Close'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade300,
                          foregroundColor: Colors.black87,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Widget buildSectionTitle(String title, IconData icon) {
      return Row(
        children: [
          Icon(icon, size: 16, color: colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
        ],
      );
    }

    Widget buildField(String label, String val) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              val.isEmpty ? '-' : val,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      );
    }

    Widget buildCardSection(
      String title,
      List<Widget> children, {
      bool initiallyExpanded = true,
    }) {
      return Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: initiallyExpanded,
            title: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            childrenPadding: const EdgeInsets.all(16),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Review Details',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 20),

          buildCardSection('Basic Information', [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildSectionTitle(
                  'Vehicle & Driver Information',
                  Icons.local_shipping_outlined,
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    _showDriverCounsellingDialog(context);
                  },
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 12),
                  label: const Text('View Counselling'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF1A13C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Vehicle',
                    controller.selectedVehicleNumber.value,
                  ),
                ),
                Expanded(
                  child: buildField(
                    'Vehicle Model',
                    controller.vehicleModelCtrl.text,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Total Tyres',
                    controller.totalTyresCtrl.text,
                  ),
                ),
                Expanded(
                  child: buildField(
                    'Driver Name',
                    controller.driverNameCtrl.text,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Driver Licence',
                    controller.driverLicCtrl.text,
                  ),
                ),
                Expanded(
                  child: buildField(
                    'Driver Lic. Expiry',
                    controller.driverLicExpiryCtrl.text,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            buildSectionTitle('Job Details', Icons.assignment_outlined),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Job Sheet Number',
                    controller.jobSheetNumber.value,
                  ),
                ),
                Expanded(
                  child: buildField(
                    'Last Job Sheet No.',
                    controller.lastJobSheetNoCtrl.text,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Job Sheet Type',
                    controller.selectedJobSheetTypeLabel.value,
                  ),
                ),
                Expanded(
                  child: buildField(
                    'Location',
                    controller.selectedLocationName.value,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Select Store',
                    controller.selectedStoreName.value,
                  ),
                ),
                Expanded(
                  child: buildField(
                    'Workshop Type',
                    controller.selectedWorkshopType.value == 'VENDOR' ||
                            controller.selectedWorkshopType.value == 'OUTSIDE'
                        ? 'OUTSIDE'
                        : controller.selectedWorkshopType.value,
                  ),
                ),
              ],
            ),
            Obx(() {
              if (controller.selectedWorkshopType.value != 'OUTSIDE') {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: buildField(
                        'Workshop Name',
                        controller.selectedWorkshopVendorName.value,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const Divider(height: 24),

            buildSectionTitle('KM Readings & Key Dates', Icons.speed_outlined),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Previous KM',
                    controller.prevKmReadingCtrl.text,
                  ),
                ),
                Expanded(
                  child: buildField(
                    'Current KM',
                    controller.currentKmCtrl.text,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: buildField('Add KM Run', controller.addKmRunCtrl.text),
                ),
                Expanded(
                  child: buildField('Run KM', controller.kmRunCtrl.text),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Vehicle In Date',
                    controller.vehicleInDate.value != null
                        ? DateFormat(
                            'dd-MMM-yyyy',
                          ).format(controller.vehicleInDate.value!)
                        : '-',
                  ),
                ),
                Expanded(
                  child: buildField(
                    'Expected Completion Date',
                    controller.expectedCompletionDate.value != null
                        ? DateFormat(
                            'dd-MMM-yyyy',
                          ).format(controller.expectedCompletionDate.value!)
                        : '-',
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            buildSectionTitle('Personnel & Remarks', Icons.people_outline),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: buildField(
                    'Supervisor',
                    controller.selectedSupervisorName.value,
                  ),
                ),
                Expanded(
                  child: buildField(
                    'Tyre Supervisor',
                    controller.selectedTyreSupervisorName.value,
                  ),
                ),
              ],
            ),
            buildField('Remarks', controller.remarksCtrl.text),
          ]),

          Obx(() {
            return buildCardSection(
              'Driver Complaints (${controller.complaints.length})',
              controller.complaints.isEmpty
                  ? [
                      const Text(
                        'No complaints registered.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ]
                  : controller.complaints.map((c) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: 0,
                        color: const Color(0xFFF8F9FB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                c.selectedWorkItemLabel.value.isNotEmpty
                                    ? c.selectedWorkItemLabel.value
                                    : 'Manual Task',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Group: ${c.selectedWorkGroupLabel.value}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Expanded(
                                    child: buildField(
                                      'Complaint',
                                      c.complaintController.text,
                                    ),
                                  ),
                                  Expanded(
                                    child: buildField(
                                      'Action / Remarks',
                                      c.remarksController.text,
                                    ),
                                  ),
                                ],
                              ),
                              if (c.localAudioPath.value.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                CapsuleAudioPlayer(
                                  controller: controller,
                                  path: c.localAudioPath.value,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
            );
          }),

          Obx(() {
            final pmItems = controller.pmChecklist
                .where((pm) => pm.isSelected.value && pm.isPreventive && !pm.isDriverComplaint.value)
                .toList();
            final movedComplaints = controller.complaints.where((c) {
              if (!c.moveToWorkList.value) return false;
              if (controller.isComplaintInPreventive(c)) return false;
              return true;
            }).toList();
            final totalCount = movedComplaints.length + pmItems.length;

            return buildCardSection(
              'Work List ($totalCount)',
              totalCount == 0
                  ? [
                      const Text(
                        'No work items selected.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ]
                  : [
                      if (movedComplaints.isNotEmpty) ...[
                        const Text(
                          'Complaints Moved to Work List',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...movedComplaints.map(
                          (c) => Card(
                            margin: const EdgeInsets.only(bottom: 6),
                            elevation: 0,
                            color: const Color(0xFFF8F9FB),
                            child: ListTile(
                              dense: true,
                              title: Text(
                                c.selectedWorkItemLabel.value,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                'Group: ${c.selectedWorkGroupLabel.value}',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (pmItems.isNotEmpty) ...[
                        const Text(
                          'Preventive Maintenance Schedule',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...pmItems.map(
                          (pm) => Card(
                            margin: const EdgeInsets.only(bottom: 6),
                            elevation: 0,
                            color: const Color(0xFFF8F9FB),
                            child: ListTile(
                              dense: true,
                              title: Text(
                                pm.workItemName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                'Group: ${pm.workGroupDesc} | ${pm.isMandatory ? "Mandatory" : "Routine"}',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
            );
          }),

          Obx(() {
            final uniqueMechs = controller.assignedMechanics
                .fold<Map<String, Map<String, dynamic>>>({}, (map, m) {
                  final id = m['mechanicId']?.toString() ?? '';
                  if (id.isNotEmpty) {
                    map[id] = m;
                  }
                  return map;
                })
                .values
                .toList();

            return buildCardSection(
              'Mechanics (${uniqueMechs.length})',
              uniqueMechs.isEmpty
                  ? [
                      const Text(
                        'No mechanics assigned.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ]
                  : uniqueMechs.map((m) {
                      final name = m['name']?.toString() ?? '';
                      final phone = m['phone']?.toString() ?? '-';
                      final type = m['mechanicType']?.toString() ?? 'OWN';
                      final skill = m['skillLevel']?.toString() ?? '';

                      String initials = '—';
                      final parts = name.trim().split(' ');
                      if (parts.length >= 2) {
                        initials = (parts[0][0] + parts[1][0]).toUpperCase();
                      } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
                        initials = parts[0][0].toUpperCase();
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: const Color(0xFFE8EEFB),
                              child: Text(
                                initials,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4A68D6),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Phone: $phone | Type: $type${skill.isNotEmpty ? ' | Skill: $skill' : ''}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
            );
          }),

          Obx(() {
            return buildCardSection(
              'Documents (${controller.uploadedDocs.length})',
              controller.uploadedDocs.isEmpty
                  ? [
                      const Text(
                        'No documents uploaded.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ]
                  : controller.uploadedDocs.map((doc) {
                      final name = doc['fileName']?.toString() ?? '';
                      final cat = doc['category']?.toString() ?? '';
                      final num = doc['docNumber']?.toString() ?? '';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: 0,
                        color: const Color(0xFFF8F9FB),
                        child: ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.insert_drive_file_outlined,
                            color: colorScheme.primary,
                          ),
                          title: Text(
                            name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('Category: $cat | Doc No: $num'),
                        ),
                      );
                    }).toList(),
            );
          }),
        ],
      ),
    );
  }
}
