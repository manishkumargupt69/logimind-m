import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../../core/services/api/endpoints.dart';
import '../../../../../../core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import '../../../../../../core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/dropdowns/searchable_dropdown.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import '../../models/tripPlanningModels.dart';
import '../../models/resource_allocation_models.dart';
import '../../repositories/trip_planning_repository.dart';
import '../widgets/custom_dropdown_field.dart';
import '../widgets/resource_allocation_ownership_dropdown.dart';
import '../widgets/resource_allocation_vendors_section.dart';
import '../widgets/resource_allocation_helpers.dart';

class ResourceAllocationEquipmentTab extends StatefulWidget {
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
  final List<EquipmentEntry> equipmentEntries;
  final VoidCallback onEntriesChanged;

  final List<dynamic> equipmentVendors;
  final bool isLoadingEquipmentVendors;
  final VoidCallback onFetchEquipmentVendors;
  final ValueChanged<int> onDeleteEquipmentVendor;

  const ResourceAllocationEquipmentTab({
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
    required this.equipmentEntries,
    required this.onEntriesChanged,
    required this.equipmentVendors,
    required this.isLoadingEquipmentVendors,
    required this.onFetchEquipmentVendors,
    required this.onDeleteEquipmentVendor,
  });

  @override
  State<ResourceAllocationEquipmentTab> createState() => _ResourceAllocationEquipmentTabState();
}

class _ResourceAllocationEquipmentTabState extends State<ResourceAllocationEquipmentTab> {
  final TripPlanningRepository _repository = Get.isRegistered<TripPlanningRepository>()
      ? Get.find<TripPlanningRepository>()
      : Get.put(TripPlanningRepository());

  List<dynamic> _selectedEquipmentVendorEquipmentsData = [];
  final Map<String, List<String>> _equipmentOwnSerialsMap = {};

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

  @override
  void initState() {
    super.initState();
    if (widget.selectedOwnership == 'Dedicated' && widget.selectedVendorId != null) {
      _fetchVendorEquipments(widget.selectedVendorId!);
    } else if (widget.selectedOwnership == 'Own') {
      for (var entry in widget.equipmentEntries) {
        if (entry.itemId != null && !_equipmentOwnSerialsMap.containsKey(entry.itemId)) {
          _fetchOwnInventorySerials(entry.itemId!);
        }
      }
    }
  }

  Future<void> _fetchVendorEquipments(String vendorId) async {
    setState(() {
      _selectedEquipmentVendorEquipmentsData.clear();
    });

    try {
      final data = await _repository.fetchVendorEquipments(vendorId);
      if (mounted) {
        setState(() {
          _selectedEquipmentVendorEquipmentsData = data;
        });
      }
    } catch (e) {
      debugPrint("Error fetching vendor equipments: $e");
    }
  }

  Future<void> _fetchOwnInventorySerials(String itemId) async {
    try {
      final serials = await _repository.fetchOwnInventorySerials(itemId);
      if (mounted) {
        setState(() {
          _equipmentOwnSerialsMap[itemId] = serials;
        });
      }
    } catch (e) {
      debugPrint("Error fetching own inventory serials: $e");
    }
  }

  void _showEquipmentFormDialog({EquipmentEntry? entry, int? index}) {
    final isEditing = entry != null;
    final tempEntry = isEditing
        ? EquipmentEntry(
            itemId: entry.itemId,
            itemData: entry.itemData,
            itemCode: entry.itemCode,
            quantity: entry.quantity,
            askingPrice: entry.askingPrice,
            timeFrom: entry.timeFrom,
            timeTo: entry.timeTo,
            locationId: entry.locationId,
            details: entry.details,
          )
        : EquipmentEntry(quantity: 1);

    if (widget.selectedOwnership == 'Own' &&
        tempEntry.itemId != null &&
        !_equipmentOwnSerialsMap.containsKey(tempEntry.itemId)) {
      _fetchOwnInventorySerials(tempEntry.itemId!);
    }

    final quantityController = TextEditingController(
      text: tempEntry.quantity != null ? tempEntry.quantity.toString() : '1',
    );
    final itemCodeController = TextEditingController(
      text: tempEntry.itemCode ?? '',
    );
    final askingPriceController = TextEditingController(
      text: tempEntry.askingPrice != null ? tempEntry.askingPrice.toString() : '',
    );

    bool showItemError = false;
    bool showQuantityError = false;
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
              title: isEditing ? 'Edit Equipment' : 'Add Equipment',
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
                if (tempEntry.itemId == null) {
                  setDialogState(() => showItemError = true);
                  hasDialogError = true;
                }
                if (tempEntry.quantity == null) {
                  setDialogState(() => showQuantityError = true);
                  hasDialogError = true;
                }
                if (widget.selectedOwnership == 'Market' && tempEntry.askingPrice == null) {
                  setDialogState(() => showAskingPriceError = true);
                  hasDialogError = true;
                }
                if (tempEntry.timeFrom == null) {
                  setDialogState(() => showTimeFromError = true);
                  hasDialogError = true;
                }
                if (tempEntry.timeTo == null) {
                  setDialogState(() => showTimeToError = true);
                  hasDialogError = true;
                }
                if (tempEntry.locationId == null) {
                  setDialogState(() => showLocationError = true);
                  hasDialogError = true;
                }

                // Check if quantity exceeds available serials in Dedicated mode
                if (widget.selectedOwnership == 'Dedicated' && tempEntry.itemId != null) {
                  final vendorEquip = _selectedEquipmentVendorEquipmentsData.firstWhere(
                    (e) {
                      final equip = e['equipment'] as Map?;
                      return equip != null && equip['id']?.toString() == tempEntry.itemId;
                    },
                    orElse: () => null,
                  );
                  if (vendorEquip != null) {
                    final serialsList = vendorEquip['serials'] as List<dynamic>?;
                    if (serialsList != null &&
                        tempEntry.quantity != null &&
                        tempEntry.quantity! > serialsList.length) {
                      hasDialogError = true;
                    }
                  }
                } else if (widget.selectedOwnership == 'Own' && tempEntry.itemId != null) {
                  final serialsList = _equipmentOwnSerialsMap[tempEntry.itemId];
                  if (serialsList != null &&
                      tempEntry.quantity != null &&
                      tempEntry.quantity! > serialsList.length) {
                    hasDialogError = true;
                  }
                }

                if (hasDialogError) return;

                setState(() {
                  if (isEditing) {
                    widget.equipmentEntries[index!] = tempEntry;
                  } else {
                    widget.equipmentEntries.add(tempEntry);
                  }
                });
                widget.onEntriesChanged();
                Navigator.pop(context);
              },
              children: [
                const SizedBox(height: 8),

                      // Equipment Name *
                      if (widget.selectedOwnership == 'Dedicated') ...[
                        CustomDropdownField(
                          label: 'Equipment Name *',
                          hintText: 'Select Equipment',
                          value: () {
                            final match = _selectedEquipmentVendorEquipmentsData.firstWhere(
                              (e) {
                                final equip = e['equipment'] as Map?;
                                return equip != null && equip['id']?.toString() == tempEntry.itemId;
                              },
                              orElse: () => null,
                            );
                            if (match != null) {
                              final equip = match['equipment'] as Map?;
                              return equip?['nameCode']?.toString();
                            }
                            return null;
                          }(),
                          items: _selectedEquipmentVendorEquipmentsData
                              .map<String>((e) {
                                final equip = e['equipment'] as Map?;
                                return equip?['nameCode']?.toString() ?? '';
                              })
                              .where((s) => s.isNotEmpty)
                              .toList(),
                          onChanged: (val) {
                            setDialogState(() {
                              final vendorEquip = _selectedEquipmentVendorEquipmentsData.firstWhere(
                                (e) {
                                  final equip = e['equipment'] as Map?;
                                  return equip != null && equip['nameCode']?.toString() == val;
                                },
                                orElse: () => null,
                              );
                              if (vendorEquip != null) {
                                final equip = vendorEquip['equipment'] as Map?;
                                tempEntry.itemId = equip?['id']?.toString();
                                tempEntry.itemData = equip != null ? Map<String, dynamic>.from(equip) : null;
                                final nameCode = val ?? '';
                                final match = RegExp(r'\((.*?)\)').firstMatch(nameCode);
                                final code = match != null ? match.group(1) ?? '' : '';
                                tempEntry.itemCode = code;
                                itemCodeController.text = code;

                                final serialsList = vendorEquip['serials'] as List<dynamic>? ?? [];
                                tempEntry.quantity = serialsList.length;
                                quantityController.text = serialsList.length.toString();
                              }
                              showItemError = false;
                            });
                          },
                        ),
                      ] else ...[
                        LazyMockupSearchableDropdown<String>(
                          label: 'Equipment Name *',
                          hint: 'Select Equipment',
                          value: tempEntry.itemId,
                          selectedOptionData: tempEntry.itemData,
                          endpoint: Endpoints.searchItem(),
                          optionLabel: 'nameCode',
                          optionValue: 'id',
                          labelField: 'nameCode',
                          payload: const {
                            "sortOrder": "asc",
                            "sortBy": "nameCode",
                            "page": 1,
                            "filters": {
                              "itemType": {
                                "codeValue": "Equipment"
                              },
                              "serialNumber": true
                            },
                            "select": {
                              "nameCode": true,
                              "id": true
                            },
                            "limit": 10
                          },
                          onChanged: (val) {
                            setDialogState(() {
                              tempEntry.itemId = val;
                              tempEntry.itemData = null;
                              showItemError = false;
                            });
                            if (widget.selectedOwnership == 'Own' && val != null) {
                              _fetchOwnInventorySerials(val).then((_) {
                                final serials = _equipmentOwnSerialsMap[val] ?? [];
                                setDialogState(() {
                                  tempEntry.quantity = serials.length;
                                  quantityController.text = serials.length.toString();
                                });
                              });
                            }
                          },
                          onOptionSelected: (item) {
                            setDialogState(() {
                              tempEntry.itemData = item;
                              final nameCode = item['nameCode'] as String? ?? '';
                              final match = RegExp(r'\((.*?)\)').firstMatch(nameCode);
                              final code = match != null ? match.group(1) ?? '' : '';
                              tempEntry.itemCode = code;
                              itemCodeController.text = code;
                              showItemError = false;
                            });
                            final val = item['id']?.toString();
                            if (widget.selectedOwnership == 'Own' && val != null) {
                              _fetchOwnInventorySerials(val).then((_) {
                                final serials = _equipmentOwnSerialsMap[val] ?? [];
                                setDialogState(() {
                                  tempEntry.quantity = serials.length;
                                  quantityController.text = serials.length.toString();
                                });
                              });
                            }
                          },
                        ),
                      ],
                      if (showItemError)
                        const Padding(
                          padding: EdgeInsets.only(top: 4.0, left: 4.0),
                          child: Text('Equipment Name is required', style: TextStyle(color: Colors.red, fontSize: 11)),
                        ),
                      const SizedBox(height: 14),

                      // Equipment Code
                      CustomTextField(
                        label: 'Equipment Code',
                        hintText: 'Enter code',
                        controller: itemCodeController,
                        onChanged: (val) {
                          tempEntry.itemCode = val;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Quantity *
                      CustomTextField(
                        label: 'Quantity *',
                        hintText: 'Enter Quantity',
                        keyboardType: TextInputType.number,
                        controller: quantityController,
                        onChanged: (val) {
                          tempEntry.quantity = int.tryParse(val);
                          if (tempEntry.quantity != null) {
                            setDialogState(() => showQuantityError = false);
                          }
                        },
                      ),
                      if (showQuantityError)
                        const Padding(
                          padding: EdgeInsets.only(top: 4.0, left: 4.0),
                          child: Text('Quantity is required', style: TextStyle(color: Colors.red, fontSize: 11)),
                        ),
                      // Dedicated/Own Serial Count Limit Warning
                      Builder(
                        builder: (context) {
                          int? maxSerialsCount;
                          if (widget.selectedOwnership == 'Dedicated' && tempEntry.itemId != null) {
                            final vendorEquip = _selectedEquipmentVendorEquipmentsData.firstWhere(
                              (e) {
                                final equip = e['equipment'] as Map?;
                                return equip != null && equip['id']?.toString() == tempEntry.itemId;
                              },
                              orElse: () => null,
                            );
                            if (vendorEquip != null) {
                              final serialsList = vendorEquip['serials'] as List<dynamic>?;
                              if (serialsList != null) {
                                maxSerialsCount = serialsList.length;
                              }
                            }
                          } else if (widget.selectedOwnership == 'Own' && tempEntry.itemId != null) {
                            maxSerialsCount = _equipmentOwnSerialsMap[tempEntry.itemId]?.length;
                          }

                          if (maxSerialsCount != null &&
                              tempEntry.quantity != null &&
                              tempEntry.quantity! > maxSerialsCount) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 4.0, left: 4.0),
                              child: Text(
                                'Only $maxSerialsCount serial(s)',
                                style: TextStyle(
                                    color: Colors.orange.shade800, fontSize: 11, fontWeight: FontWeight.w500),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                      const SizedBox(height: 14),

                      // Asking Price (only if Market)
                      if (widget.selectedOwnership == 'Market') ...[
                        CustomTextField(
                          label: 'Asking Price *',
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
                      ] else ...[
                        CustomTextField(
                          label: 'Asking Price',
                          hintText: 'N/A',
                          readOnly: true,
                          controller: TextEditingController(text: 'N/A'),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Time From *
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

                      // Time To *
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

  void _showEquipmentDetailsDialog(EquipmentEntry entry, int index) {
    final targetCount = entry.quantity ?? 0;
    if (entry.details.length != targetCount) {
      if (entry.details.length < targetCount) {
        for (int i = entry.details.length; i < targetCount; i++) {
          entry.details.add(EquipmentDetail());
        }
      } else {
        entry.details = entry.details.sublist(0, targetCount);
      }
    }

    final tempDetails = entry.details
        .map((d) => EquipmentDetail(
              serialId: d.serialId,
              serialNumber: d.serialNumber,
              operatorName: d.operatorName,
              operatorContact: d.operatorContact,
            ))
        .toList();

    List<String> serialNumbers = [];
    if (widget.selectedOwnership == 'Dedicated') {
      final vendorEquip = _selectedEquipmentVendorEquipmentsData.firstWhere(
        (e) {
          final equip = e['equipment'] as Map?;
          return equip != null && equip['id']?.toString() == entry.itemId;
        },
        orElse: () => null,
      );
      final serialsList = vendorEquip != null ? (vendorEquip['serials'] as List<dynamic>? ?? []) : [];
      serialNumbers = serialsList
          .map<String>((s) => s['serialNumber']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (widget.selectedOwnership == 'Own') {
      serialNumbers = _equipmentOwnSerialsMap[entry.itemId] ?? [];
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDetailsState) {
            final filledCount = tempDetails.where((d) => d.serialNumber != null).length;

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
                          'Equipment Details',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Add up to ${entry.quantity ?? 0} detail(s) for this row',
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
                    maxHeight: MediaQuery.of(context).size.height * 0.65,
                  ),
                  child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text(
                        '$filledCount slot(s) pre-filled — fill details below.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(tempDetails.length, (rowIndex) {
                        final detail = tempDetails[rowIndex];
                        final nameCtrl = TextEditingController(text: detail.operatorName ?? '');
                        final contactCtrl = TextEditingController(text: detail.operatorContact ?? '');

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
                                      color: Colors.orange.shade800,
                                    ),
                                  ),
                                  if (detail.serialNumber != null)
                                    IconButton(
                                      onPressed: () {
                                        setDetailsState(() {
                                          detail.serialId = null;
                                          detail.serialNumber = null;
                                          detail.operatorName = null;
                                          detail.operatorContact = null;
                                        });
                                      },
                                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // SERIAL NUMBER *
                              CustomDropdownField(
                                label: 'Serial Number *',
                                hintText: 'Select Serial No.',
                                value: detail.serialNumber,
                                items: serialNumbers,
                                onChanged: (val) {
                                  setDetailsState(() {
                                    detail.serialNumber = val;
                                    if (widget.selectedOwnership == 'Dedicated') {
                                      final vendorEquip = _selectedEquipmentVendorEquipmentsData.firstWhere(
                                        (e) {
                                          final equip = e['equipment'] as Map?;
                                          return equip != null && equip['id']?.toString() == entry.itemId;
                                        },
                                        orElse: () => null,
                                      );
                                      final List<dynamic> serialsList =
                                          vendorEquip != null ? (vendorEquip['serials'] as List<dynamic>? ?? []) : [];
                                      final match = serialsList.firstWhere(
                                        (s) => s['serialNumber']?.toString() == val,
                                        orElse: () => null,
                                      );
                                      detail.serialId = match != null ? match['id']?.toString() : null;
                                    } else {
                                      detail.serialId = val;
                                    }
                                  });
                                },
                              ),
                              const SizedBox(height: 12),

                              // OPERATOR NAME
                              CustomTextField(
                                label: 'Operator Name',
                                hintText: 'Enter operator name',
                                controller: nameCtrl,
                                onChanged: (val) {
                                  detail.operatorName = val;
                                },
                              ),
                              const SizedBox(height: 12),

                              // OPERATOR CONTACT
                              CustomTextField(
                                label: 'Operator Contact',
                                hintText: 'Enter contact number',
                                controller: contactCtrl,
                                onChanged: (val) {
                                  detail.operatorContact = val;
                                },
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
                      if (d.serialNumber == null) {
                        hasError = true;
                      }
                    }
                    if (hasError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please select Serial Numbers for all slots')),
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
                if (widget.equipmentVendors.isEmpty) {
                  widget.onFetchEquipmentVendors();
                }
              }
            },
          ),

          if (widget.selectedOwnership != null) ...[
            const SizedBox(height: 16),

            // Vendor Dropdown for Dedicated Equipment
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
                onChanged: (val) {
                  widget.onVendorIdChanged(val);
                  if (val != null) {
                    _fetchVendorEquipments(val);
                  }
                },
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

            // Last Response Date & Time * (if Contracted or Market)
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

            // Equipment Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Equipment List',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showEquipmentFormDialog(),
                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  label: const Text('Add Equipment', style: TextStyle(color: Colors.white, fontSize: 13)),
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

            // Dynamic list of Equipments
            if (widget.equipmentEntries.isEmpty)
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
                    Icon(Icons.build_outlined, size: 32, color: Colors.grey.shade400),
                    const SizedBox(height: 8),
                    Text(
                      'No Equipment Added Yet.',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Click "Add Equipment" above to add one.',
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.equipmentEntries.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final entry = widget.equipmentEntries[index];
                  final itemName = entry.itemData?['nameCode'] ?? 'No Equipment Selected';
                  final itemCodeStr = entry.itemCode ?? 'N/A';
                  final locationName = entry.locationId ?? 'No Location';

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade100),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                itemName,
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
                                  onPressed: () => _showEquipmentFormDialog(entry: entry, index: index),
                                  icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 18),
                                  constraints: const BoxConstraints(),
                                  padding: const EdgeInsets.all(4),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      widget.equipmentEntries.removeAt(index);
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

                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.build_outlined, color: Colors.orange.shade800, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Code: $itemCodeStr | Qty: ${entry.quantity ?? 0} | Location: $locationName',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (entry.timeFrom != null && entry.timeTo != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Duration: ${DateFormat('dd/MM HH:mm').format(entry.timeFrom!)} - ${DateFormat('dd/MM HH:mm').format(entry.timeTo!)}',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                          ),
                        ],
                        if (widget.selectedOwnership == 'Dedicated' || widget.selectedOwnership == 'Own') ...[
                          const SizedBox(height: 12),
                          Builder(
                            builder: (context) {
                              final totalCount = entry.quantity ?? 0;
                              final filledCount = entry.details.where((d) => d.serialNumber != null).length;
                              final isFullyFilled = totalCount > 0 && filledCount == totalCount;

                              return InkWell(
                                onTap: () => _showEquipmentDetailsDialog(entry, index),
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
                                            Icons.settings_outlined,
                                            size: 16,
                                            color: isFullyFilled ? Colors.green.shade700 : Colors.red.shade700,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Equipment Details: $filledCount/$totalCount',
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
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),

            // Equipment Suppliers
            if (widget.selectedOwnership == 'Contracted' || widget.selectedOwnership == 'Market')
              ResourceAllocationVendorsSection(
                theme: theme,
                title: 'Equipment Suppliers',
                vendors: widget.equipmentVendors,
                isLoading: widget.isLoadingEquipmentVendors,
                onDelete: widget.onDeleteEquipmentVendor,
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
