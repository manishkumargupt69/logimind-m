import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../../core/services/api/endpoints.dart';
import '../../../../../../core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import '../../../../../../core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/dropdowns/searchable_dropdown.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import '../../models/tripPlanningModels.dart';
import '../../models/resource_allocation_models.dart';
import '../widgets/resource_allocation_ownership_dropdown.dart';
import '../widgets/resource_allocation_vendors_section.dart';
import '../widgets/resource_allocation_helpers.dart';

class ResourceAllocationHandlersTab extends StatefulWidget {
  final TripPlanningRecord trip;
  final List<String>? routeLocations;
  final String? selectedOwnership;
  final ValueChanged<String?> onOwnershipChanged;
  final bool showOwnershipError;

  final String? selectedVendorId;
  final Map<String, dynamic>? selectedVendorData;
  final ValueChanged<String?> onVendorIdChanged;
  final ValueChanged<Map<String, dynamic>?> onVendorSelected;
  final bool showVendorError;

  final DateTime? selectedLastResponseDate;
  final ValueChanged<DateTime?> onLastResponseDateChanged;
  final bool showLastResponseDateError;

  final TextEditingController remarksController;
  final List<HandlerEntry> handlerEntries;
  final VoidCallback onEntriesChanged;

  final List<dynamic> vendors;
  final bool isLoadingVendors;
  final VoidCallback onFetchVendors;
  final ValueChanged<int> onDeleteVendor;

  const ResourceAllocationHandlersTab({
    super.key,
    required this.trip,
    this.routeLocations,
    required this.selectedOwnership,
    required this.onOwnershipChanged,
    required this.showOwnershipError,
    required this.selectedVendorId,
    required this.selectedVendorData,
    required this.onVendorIdChanged,
    required this.onVendorSelected,
    required this.showVendorError,
    required this.selectedLastResponseDate,
    required this.onLastResponseDateChanged,
    required this.showLastResponseDateError,
    required this.remarksController,
    required this.handlerEntries,
    required this.onEntriesChanged,
    required this.vendors,
    required this.isLoadingVendors,
    required this.onFetchVendors,
    required this.onDeleteVendor,
  });

  @override
  State<ResourceAllocationHandlersTab> createState() => _ResourceAllocationHandlersTabState();
}

class _ResourceAllocationHandlersTabState extends State<ResourceAllocationHandlersTab> {
  List<String> get _dropdownLocations {
    if (widget.routeLocations != null && widget.routeLocations!.isNotEmpty) {
      return widget.routeLocations!;
    }

    final List<String> locs = [];
    if (widget.trip.source.trim().isNotEmpty) {
      locs.add(widget.trip.source.trim());
    }
    for (final job in widget.trip.bookingJobs) {
      final loc = (job.jobLocation != null && job.jobLocation!.trim().isNotEmpty)
          ? job.jobLocation!.trim()
          : ((job.sourceLocationAddress != null && job.sourceLocationAddress!.trim().isNotEmpty)
              ? job.sourceLocationAddress!.trim()
              : ((job.consignorAddress != null && job.consignorAddress!.trim().isNotEmpty)
                  ? job.consignorAddress!.trim()
                  : ((job.from != null && job.from!.trim().isNotEmpty)
                      ? job.from!.trim()
                      : '')));
      if (loc.isNotEmpty && !locs.contains(loc)) locs.add(loc);

      final destLoc = (job.destinationLocationAddress != null && job.destinationLocationAddress!.trim().isNotEmpty)
          ? job.destinationLocationAddress!.trim()
          : ((job.consigneeAddress != null && job.consigneeAddress!.trim().isNotEmpty)
              ? job.consigneeAddress!.trim()
              : ((job.to != null && job.to!.trim().isNotEmpty)
                  ? job.to!.trim()
                  : ''));
      if (destLoc.isNotEmpty && !locs.contains(destLoc)) locs.add(destLoc);
    }
    if (widget.trip.via != null && widget.trip.via!.trim().isNotEmpty && !locs.contains(widget.trip.via!.trim())) {
      locs.add(widget.trip.via!.trim());
    }
    if (widget.trip.destination.trim().isNotEmpty && !locs.contains(widget.trip.destination.trim())) {
      locs.add(widget.trip.destination.trim());
    }
    return locs.where((l) => l.trim().isNotEmpty).toList();
  }

  void _showHandlerFormDialog({HandlerEntry? entry, int? index}) {
    final isEditing = entry != null;
    final tempEntry = isEditing
        ? HandlerEntry(
            roleId: entry.roleId,
            roleData: entry.roleData,
            count: entry.count,
            askingPrice: entry.askingPrice,
            timeFrom: entry.timeFrom,
            timeTo: entry.timeTo,
            locationId: entry.locationId,
            locationData: entry.locationData,
            details: entry.details
                .map((d) => HandlerDetail(
                      employeeId: d.employeeId,
                      employeeData: d.employeeData,
                      employeeCode: d.employeeCode,
                      contactNumber: d.contactNumber,
                    ))
                .toList(),
          )
        : HandlerEntry();

    final countController = TextEditingController(
      text: tempEntry.count != null ? tempEntry.count.toString() : '',
    );
    final askingPriceController = TextEditingController(
      text: tempEntry.askingPrice != null ? tempEntry.askingPrice.toString() : '',
    );

    bool showRoleError = false;
    bool showCountError = false;
    bool showAskingPriceError = false;
    bool showTimeFromError = false;
    bool showTimeToError = false;
    bool showLocationError = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return CommonFormDialog(
              title: isEditing ? 'Edit Handler' : 'Add Handler',
              showCloseIcon: true,
              onClose: () => Navigator.pop(context),
              showCloseButton: true,
              closeButtonText: 'Cancel',
              onCloseButton: () => Navigator.pop(context),
              showSaveButton: false,
              showSaveAndCloseButton: true,
              saveAndCloseButtonText: isEditing ? 'Save' : 'Add',
              onSaveAndClose: () {
                bool hasDialogError = false;
                if (tempEntry.roleId == null) {
                  setDialogState(() => showRoleError = true);
                  hasDialogError = true;
                }
                if (tempEntry.count == null) {
                  setDialogState(() => showCountError = true);
                  hasDialogError = true;
                }
                if (widget.selectedOwnership == 'Market' && tempEntry.askingPrice == null) {
                  setDialogState(() => showAskingPriceError = true);
                  hasDialogError = true;
                }
                if (widget.selectedOwnership != 'Own' && tempEntry.timeFrom == null) {
                  setDialogState(() => showTimeFromError = true);
                  hasDialogError = true;
                }
                if (widget.selectedOwnership != 'Own' && tempEntry.timeTo == null) {
                  setDialogState(() => showTimeToError = true);
                  hasDialogError = true;
                }
                if (tempEntry.locationId == null) {
                  setDialogState(() => showLocationError = true);
                  hasDialogError = true;
                }

                // Check if handler count exceeds available team members
                if (widget.selectedOwnership == 'Dedicated' &&
                    widget.selectedVendorData != null &&
                    tempEntry.roleId != null) {
                  final vendorTeams = widget.selectedVendorData!['vendorTeams'] as List<dynamic>?;
                  if (vendorTeams != null) {
                    final maxAvailableCount =
                        vendorTeams.where((member) => member['roleId'] == tempEntry.roleId).length;
                    if (tempEntry.count != null && tempEntry.count! > maxAvailableCount) {
                      hasDialogError = true;
                    }
                  }
                }

                if (hasDialogError) return;

                setState(() {
                  final targetCount = tempEntry.count ?? 0;
                  if (tempEntry.details.length != targetCount) {
                    if (tempEntry.details.length < targetCount) {
                      for (int i = tempEntry.details.length; i < targetCount; i++) {
                        tempEntry.details.add(HandlerDetail());
                      }
                    } else {
                      tempEntry.details = tempEntry.details.sublist(0, targetCount);
                    }
                  }

                  if (isEditing) {
                    widget.handlerEntries[index!] = tempEntry;
                  } else {
                    widget.handlerEntries.add(tempEntry);
                  }
                });
                widget.onEntriesChanged();
                Navigator.pop(context);
              },
              children: [

                      // Role *
                      LazyMockupSearchableDropdown<String>(
                        label: 'Role *',
                        hint: 'Select Role',
                        value: tempEntry.roleId,
                        selectedOptionData: tempEntry.roleData,
                        endpoint: Endpoints.searchRole(),
                        optionLabel: 'roleName',
                        optionValue: 'id',
                        labelField: 'roleName',
                        payload: const {
                          "sortOrder": "asc",
                          "sortBy": "roleName",
                          "limit": 10,
                          "page": 1,
                          "select": {
                            "id": true,
                            "roleName": true,
                          }
                        },
                        onChanged: (val) {
                          setDialogState(() {
                            tempEntry.roleId = val;
                            tempEntry.roleData = null;
                            showRoleError = false;

                            if (widget.selectedOwnership == 'Dedicated' && widget.selectedVendorData != null) {
                              final vendorTeams = widget.selectedVendorData!['vendorTeams'] as List<dynamic>?;
                              if (vendorTeams != null) {
                                final matchingCount = vendorTeams.where((member) => member['roleId'] == val).length;
                                tempEntry.count = matchingCount;
                                countController.text = matchingCount.toString();
                                showCountError = false;
                              }
                            }
                          });
                        },
                        onOptionSelected: (role) {
                          setDialogState(() {
                            tempEntry.roleData = role;

                            if (widget.selectedOwnership == 'Dedicated' && widget.selectedVendorData != null) {
                              final vendorTeams = widget.selectedVendorData!['vendorTeams'] as List<dynamic>?;
                              if (vendorTeams != null) {
                                final matchingCount =
                                    vendorTeams.where((member) => member['roleId'] == tempEntry.roleId).length;
                                tempEntry.count = matchingCount;
                                countController.text = matchingCount.toString();
                                showCountError = false;
                              }
                            }
                          });
                        },
                      ),
                      if (showRoleError)
                        const Padding(
                          padding: EdgeInsets.only(top: 4.0, left: 4.0),
                          child: Text('Role is required', style: TextStyle(color: Colors.red, fontSize: 11)),
                        ),
                      const SizedBox(height: 14),

                      // Handler Count *
                      CustomTextField(
                        label: 'Handler Count *',
                        hintText: 'Enter Count',
                        keyboardType: TextInputType.number,
                        controller: countController,
                        onChanged: (val) {
                          tempEntry.count = int.tryParse(val);
                          setDialogState(() {
                            if (tempEntry.count != null) {
                              showCountError = false;
                            }
                          });
                        },
                      ),
                      if (showCountError)
                        const Padding(
                          padding: EdgeInsets.only(top: 4.0, left: 4.0),
                          child: Text('Count is required', style: TextStyle(color: Colors.red, fontSize: 11)),
                        ),
                      // Vendor Teams Role Matching Check
                      Builder(
                        builder: (context) {
                          int? maxAvailableCount;
                          if (widget.selectedOwnership == 'Dedicated' &&
                              widget.selectedVendorData != null &&
                              tempEntry.roleId != null) {
                            final vendorTeams = widget.selectedVendorData!['vendorTeams'] as List<dynamic>?;
                            if (vendorTeams != null) {
                              maxAvailableCount =
                                  vendorTeams.where((member) => member['roleId'] == tempEntry.roleId).length;
                            }
                          }

                          if (maxAvailableCount != null &&
                              tempEntry.count != null &&
                              tempEntry.count! > maxAvailableCount) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 4.0, left: 4.0),
                              child: Text(
                                'Only $maxAvailableCount member(s) available for this role',
                                style: TextStyle(
                                    color: Colors.orange.shade800, fontSize: 11, fontWeight: FontWeight.w500),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                      const SizedBox(height: 14),

                      // Asking Price
                      if (widget.selectedOwnership == 'Contracted' || widget.selectedOwnership == 'Market') ...[
                        CustomTextField(
                          label: widget.selectedOwnership == 'Market' ? 'Asking Price *' : 'Asking Price',
                          hintText: '0.00',
                          keyboardType: TextInputType.number,
                          controller: askingPriceController,
                          onChanged: (val) {
                            tempEntry.askingPrice = double.tryParse(val);
                            if (tempEntry.askingPrice != null) {
                              setDialogState(() => showAskingPriceError = false);
                            }
                          },
                        ),
                        if (showAskingPriceError)
                          const Padding(
                            padding: EdgeInsets.only(top: 4.0, left: 4.0),
                            child: Text('Asking Price is required', style: TextStyle(color: Colors.red, fontSize: 11)),
                          ),
                        const SizedBox(height: 14),
                      ],

                      // Time From & Time To (Not required for 'Own' ownership)
                      if (widget.selectedOwnership != 'Own') ...[
                        InkWell(
                          onTap: () => pickResourceAllocationDateTime(context, (dt) {
                            setDialogState(() {
                              tempEntry.timeFrom = dt;
                              showTimeFromError = false;
                            });
                          }, initialDate: tempEntry.timeFrom),
                          child: IgnorePointer(
                            child: CustomTextField(
                              label: 'Time From *',
                              hintText: 'Select Date & Time',
                              readOnly: true,
                              controller: TextEditingController(
                                text: tempEntry.timeFrom != null
                                    ? DateFormat('dd/MM/yyyy HH:mm').format(tempEntry.timeFrom!)
                                    : '',
                              ),
                              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                            ),
                          ),
                        ),
                        if (showTimeFromError)
                          const Padding(
                            padding: EdgeInsets.only(top: 4.0, left: 4.0),
                            child: Text('Time From is required', style: TextStyle(color: Colors.red, fontSize: 11)),
                          ),
                        const SizedBox(height: 14),

                        InkWell(
                          onTap: () => pickResourceAllocationDateTime(context, (dt) {
                            setDialogState(() {
                              tempEntry.timeTo = dt;
                              showTimeToError = false;
                            });
                          }, initialDate: tempEntry.timeTo),
                          child: IgnorePointer(
                            child: CustomTextField(
                              label: 'Time To *',
                              hintText: 'Select Date & Time',
                              readOnly: true,
                              controller: TextEditingController(
                                text: tempEntry.timeTo != null
                                    ? DateFormat('dd/MM/yyyy HH:mm').format(tempEntry.timeTo!)
                                    : '',
                              ),
                              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                            ),
                          ),
                        ),
                        if (showTimeToError)
                          const Padding(
                            padding: EdgeInsets.only(top: 4.0, left: 4.0),
                            child: Text('Time To is required', style: TextStyle(color: Colors.red, fontSize: 11)),
                          ),
                        const SizedBox(height: 14),
                      ],

                      // Location *
                      SearchableDropdown<String>(
                        label: 'Location *',
                        hint: 'Select Location',
                        value: tempEntry.locationId,
                        items: () {
                          final locItems = List<String>.from(_dropdownLocations);
                          if (tempEntry.locationId != null &&
                              tempEntry.locationId!.trim().isNotEmpty &&
                              !locItems.contains(tempEntry.locationId!.trim())) {
                            locItems.add(tempEntry.locationId!.trim());
                          }
                          return locItems
                              .map((l) => SearchableDropdownItem<String>(
                                    value: l,
                                    label: l,
                                  ))
                              .toList();
                        }(),
                        onChanged: (val) {
                          setDialogState(() {
                            tempEntry.locationId = val;
                            showLocationError = false;
                          });
                        },
                      ),
                      if (showLocationError)
                        const Padding(
                          padding: EdgeInsets.only(top: 4.0, left: 4.0),
                          child: Text('Location is required', style: TextStyle(color: Colors.red, fontSize: 11)),
                        ),
                      const SizedBox(height: 14),
              ],
            );
          },
        );
      },
    );
  }

  void _showHandlerDetailsDialog(HandlerEntry entry, int index) {
    final targetCount = entry.count ?? 0;
    if (entry.details.length != targetCount) {
      if (entry.details.length < targetCount) {
        for (int i = entry.details.length; i < targetCount; i++) {
          entry.details.add(HandlerDetail());
        }
      } else {
        entry.details = entry.details.sublist(0, targetCount);
      }
    }

    final tempDetails = entry.details
        .map((d) => HandlerDetail(
              employeeId: d.employeeId,
              employeeData: d.employeeData,
              employeeCode: d.employeeCode,
              contactNumber: d.contactNumber,
            ))
        .toList();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDetailsState) {
            final filledCount = tempDetails.where((d) => d.employeeId != null).length;

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              titlePadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Handler Details',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Add up to ${entry.count ?? 0} handler(s) for this row',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.95,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.7,
                  ),
                  child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text(
                        '$filledCount slot(s) pre-filled — select handlers below.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(tempDetails.length, (rowIndex) {
                        final detail = tempDetails[rowIndex];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '# ${rowIndex + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Colors.purple.shade700,
                                    ),
                                  ),
                                  if (detail.employeeId != null)
                                    IconButton(
                                      onPressed: () {
                                        setDetailsState(() {
                                          detail.employeeId = null;
                                          detail.employeeData = null;
                                          detail.employeeCode = null;
                                          detail.contactNumber = null;
                                        });
                                      },
                                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // HANDLER NAME *
                              LazyMockupSearchableDropdown<String>(
                                label: 'Handler Name *',
                                hint: 'Select Handler',
                                value: detail.employeeId,
                                selectedOptionData: detail.employeeData,
                                endpoint: Endpoints.searchEmployee(),
                                optionLabel: 'nameCode',
                                optionValue: 'id',
                                labelField: 'nameCode',
                                payload: {
                                  "sortOrder": "asc",
                                  "sortBy": "nameCode",
                                  "page": 1,
                                  "limit": 10,
                                  "select": {
                                    "id": true,
                                    "nameCode": true,
                                    "fullName": true,
                                    "employeeCode": true,
                                    "phoneNumber": true,
                                    "roleId": true
                                  },
                                  "filters": {
                                    "roleId": {
                                      "equals": entry.roleId ?? ""
                                    }
                                  }
                                },
                                onChanged: (val) {
                                  setDetailsState(() {
                                    detail.employeeId = val;
                                    detail.employeeData = null;
                                  });
                                },
                                onOptionSelected: (emp) {
                                  setDetailsState(() {
                                    detail.employeeData = emp;
                                    detail.employeeCode = emp['employeeCode'];
                                    detail.contactNumber = emp['phoneNumber'];
                                  });
                                },
                              ),
                              const SizedBox(height: 12),

                              // EMPLOYEE ID (disabled)
                              CustomTextField(
                                label: 'Employee ID',
                                hintText: 'Auto filled',
                                readOnly: true,
                                controller: TextEditingController(text: detail.employeeCode ?? ''),
                              ),
                              const SizedBox(height: 12),

                              // CONTACT (disabled)
                              CustomTextField(
                                label: 'Contact',
                                hintText: 'Auto filled',
                                readOnly: true,
                                controller: TextEditingController(text: detail.contactNumber ?? ''),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    bool hasError = false;
                    for (var d in tempDetails) {
                      if (d.employeeId == null) {
                        hasError = true;
                      }
                    }
                    if (hasError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please select Handler Names for all slots')),
                      );
                      return;
                    }

                    setState(() {
                      entry.details = tempDetails;
                    });
                    widget.onEntriesChanged();
                    Navigator.pop(context);
                  },
                  child: const Text('Done'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResourceAllocationOwnershipDropdown(
            label: 'Ownership Type',
            selectedValue: widget.selectedOwnership,
            onChanged: (val) {
              widget.onOwnershipChanged(val);
              if (val == 'Contracted' || val == 'Market') {
                if (widget.vendors.isEmpty) {
                  widget.onFetchVendors();
                }
              }
            },
          ),

          if (widget.selectedOwnership != null) ...[
            const SizedBox(height: 16),

            // Condition 1: Dedicated - show Vendor dropdown
            if (widget.selectedOwnership == 'Dedicated') ...[
              LazyMockupSearchableDropdown<String>(
                label: 'Vendor *',
                hint: 'Select Vendor',
                value: widget.selectedVendorId,
                selectedOptionData: widget.selectedVendorData,
                endpoint: Endpoints.searchVendor(),
                optionLabel: 'nameCode',
                optionValue: 'id',
                labelField: 'nameCode',
                payload: const {
                  "sortOrder": "asc",
                  "sortBy": "nameCode",
                  "page": 1,
                  "limit": 10,
                  "include": {
                    "status": {
                      "select": {"codeValue": true}
                    },
                    "associatedBranches": {
                      "select": {"branchId": true}
                    },
                    "vendorTeams": {
                      "select": {
                        "firstName": true,
                        "lastName": true,
                        "id": true,
                        "roleId": true,
                        "mobile": true,
                        "teamMember": true,
                        "employeeCode": true,
                        "phoneNumber": true
                      }
                    },
                    "vendorEquipments": {
                      "select": {
                        "serials": true,
                        "equipment": {
                          "select": {"nameCode": true, "id": true}
                        }
                      }
                    }
                  },
                  "filters": {
                    "associatedBranches": {
                      "some": {
                        "branchId": {"equals": "13706e85-3ac2-473a-a4a0-d62534cf0fe4"}
                      }
                    },
                    "vendorTypes": {
                      "some": {
                        "type": {
                          "codeValue": {
                            "in": ["Contracted", "Dedicated"]
                          }
                        }
                      }
                    },
                    "status": {"codeValue": "Approved"}
                  }
                },
                onChanged: widget.onVendorIdChanged,
                onOptionSelected: (vendor) => widget.onVendorSelected(vendor as Map<String, dynamic>?),
              ),
              if (widget.showVendorError)
                const Padding(
                  padding: EdgeInsets.only(top: 6.0, left: 4.0),
                  child: Text(
                    'Vendor is required',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 16),
            ],

            // Condition 2: Contracted or Market - show Last Response Date & Remarks
            if (widget.selectedOwnership == 'Contracted' || widget.selectedOwnership == 'Market') ...[
              // Last Response Date & Time *
              InkWell(
                onTap: () => pickResourceAllocationDateTime(
                  context,
                  (dt) => widget.onLastResponseDateChanged(dt),
                  initialDate: widget.selectedLastResponseDate,
                ),
                child: IgnorePointer(
                  child: CustomTextField(
                    label: 'Last Response Date & Time *',
                    hintText: 'Select Date & Time',
                    readOnly: true,
                    controller: TextEditingController(
                      text: widget.selectedLastResponseDate != null
                          ? DateFormat('dd/MM/yyyy HH:mm').format(widget.selectedLastResponseDate!)
                          : '',
                    ),
                    suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                  ),
                ),
              ),
              if (widget.showLastResponseDateError)
                const Padding(
                  padding: EdgeInsets.only(top: 6.0, left: 4.0),
                  child: Text(
                    'Last Response Date & Time is required',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 16),

              // Remarks
              CustomTextField(
                label: 'Remarks',
                hintText: 'Enter Remarks',
                controller: widget.remarksController,
                maxLines: 2,
              ),
              const SizedBox(height: 16),
            ],

            // Header for Handlers list with Add Handler button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Handlers List',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showHandlerFormDialog(),
                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  label: const Text('Add Handler', style: TextStyle(color: Colors.white, fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Dynamic list of Handlers
            if (widget.handlerEntries.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Icon(Icons.people_outline, size: 32, color: Colors.grey.shade400),
                    const SizedBox(height: 8),
                    Text(
                      'No Handlers Added Yet.',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Click "Add Handler" above to add one.',
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.handlerEntries.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final entry = widget.handlerEntries[index];
                  final roleName = entry.roleData?['roleName'] ?? 'No Role Selected';
                  final branchName = entry.locationId ?? 'No Location';
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.purple.shade100),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row: Role Name and Actions
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                roleName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () => _showHandlerFormDialog(entry: entry, index: index),
                                  icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 18),
                                  constraints: const BoxConstraints(),
                                  padding: const EdgeInsets.all(4),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      widget.handlerEntries.removeAt(index);
                                    });
                                    widget.onEntriesChanged();
                                  },
                                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                  constraints: const BoxConstraints(),
                                  padding: const EdgeInsets.all(4),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Info Row: Icon, Count & Location
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.purple.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.person, color: Colors.purple.shade700, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Count: ${entry.count ?? 0} | Location: $branchName',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Action Button: Handler Details Badge
                        Builder(
                          builder: (context) {
                            final totalCount = entry.count ?? 0;
                            final filledCount = entry.details.where((d) => d.employeeId != null).length;
                            final isFullyFilled = totalCount > 0 && filledCount == totalCount;

                            return InkWell(
                              onTap: () => _showHandlerDetailsDialog(entry, index),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isFullyFilled ? Colors.green.shade50 : Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isFullyFilled ? Colors.green.shade200 : Colors.red.shade200,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.people_alt_outlined,
                                          size: 16,
                                          color: isFullyFilled ? Colors.green.shade700 : Colors.red.shade700,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Handler Details: $filledCount/$totalCount',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: isFullyFilled ? Colors.green.shade700 : Colors.red.shade700,
                                          ),
                                        ),
                                        if (!isFullyFilled) ...[
                                          const SizedBox(width: 4),
                                          Text(
                                            '(Details required)',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.normal,
                                              color: Colors.red.shade700,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 11,
                                      color: isFullyFilled ? Colors.green.shade700 : Colors.red.shade700,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),

            // Handler Suppliers (only if Contracted or Market)
            if (widget.selectedOwnership == 'Contracted' || widget.selectedOwnership == 'Market')
              ResourceAllocationVendorsSection(
                theme: theme,
                title: 'Handler Suppliers',
                vendors: widget.vendors,
                isLoading: widget.isLoadingVendors,
                onDelete: widget.onDeleteVendor,
              ),
          ] else ...[
            const SizedBox(height: 32),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.arrow_upward, size: 24, color: Colors.grey),
                  const SizedBox(height: 8),
                  Text(
                    'Please select an Ownership Type above to proceed',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
