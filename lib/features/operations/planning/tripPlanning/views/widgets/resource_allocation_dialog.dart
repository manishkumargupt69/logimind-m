import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import '../../models/tripPlanningModels.dart';
import '../../repositories/trip_planning_repository.dart';

class ResourceAllocationDialog extends StatefulWidget {
  final TripPlanningRecord trip;
  const ResourceAllocationDialog({super.key, required this.trip});

  @override
  State<ResourceAllocationDialog> createState() => _ResourceAllocationDialogState();
}

class _ResourceAllocationDialogState extends State<ResourceAllocationDialog> {
  final TripPlanningRepository _repository = Get.isRegistered<TripPlanningRepository>()
      ? Get.find<TripPlanningRepository>()
      : Get.put(TripPlanningRepository());
  bool _isLoadingVendors = false;
  List<dynamic> _vendors = [];
  
  // Selected ownership type for each tab
  String? _selectedVehicleDriverOwnership;
  String? _selectedHandlersOwnership;
  String? _selectedEquipmentOwnership;

  // Last Response Date & Remarks for Vehicle Driver tab
  DateTime? _selectedLastResponseDate;
  final TextEditingController _remarksController = TextEditingController();

  // Validation flags
  bool _showVehicleDriverValidationError = false;
  bool _showHandlersValidationError = false;
  bool _showEquipmentValidationError = false;
  bool _showLastResponseDateValidationError = false;

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _fetchVendors() async {
    setState(() {
      _isLoadingVendors = true;
    });

    try {
      final data = await _repository.fetchApprovedVendors(widget.trip.branchId);
      setState(() {
        _vendors = data;
      });
    } catch (e) {
      debugPrint("Error fetching vendors: $e");
    } finally {
      setState(() {
        _isLoadingVendors = false;
      });
    }
  }

  Future<void> _pickLastResponseDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedLastResponseDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date != null) {
      if (!mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedLastResponseDate ?? DateTime.now()),
      );
      if (time != null) {
        setState(() {
          _selectedLastResponseDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
          _showLastResponseDateValidationError = false;
        });
      }
    }
  }

  void _handleSubmit() {
    // Validate current selections
    bool hasError = false;
    
    if (_selectedVehicleDriverOwnership == null) {
      setState(() {
        _showVehicleDriverValidationError = true;
      });
      hasError = true;
    }
    if (_selectedHandlersOwnership == null) {
      setState(() {
        _showHandlersValidationError = true;
      });
      hasError = true;
    }
    if (_selectedEquipmentOwnership == null) {
      setState(() {
        _showEquipmentValidationError = true;
      });
      hasError = true;
    }
    if (_selectedVehicleDriverOwnership == 'Contracted' && _selectedLastResponseDate == null) {
      setState(() {
        _showLastResponseDateValidationError = true;
      });
      hasError = true;
    }

    if (hasError) {
      Get.snackbar(
        "Validation Error",
        "Please fill in all required fields before submitting.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    // Success flow - print details and close dialog
    debugPrint("Submit Resource Allocation:");
    debugPrint("Trip ID: ${widget.trip.id}");
    debugPrint("Vehicle/Driver Ownership: $_selectedVehicleDriverOwnership");
    debugPrint("Last Response Date: $_selectedLastResponseDate");
    debugPrint("Remarks: ${_remarksController.text}");
    debugPrint("Vendors Selected Count: ${_vendors.length}");
    debugPrint("Handlers Ownership: $_selectedHandlersOwnership");
    debugPrint("Equipment Ownership: $_selectedEquipmentOwnership");

    Get.snackbar(
      "Success",
      "Resource allocation submitted successfully",
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      clipBehavior: Clip.antiAlias,
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      child: DefaultTabController(
        length: 4,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Blue Header
              Container(
                color: theme.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Resource Allocation : ${widget.trip.tripNumber}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // TabBar Header
              TabBar(
                labelColor: theme.primaryColor,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                indicatorColor: theme.primaryColor,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                tabs: const [
                  Tab(text: 'Basic Info'),
                  Tab(text: 'Vehicle Driver'),
                  Tab(text: 'Handlers'),
                  Tab(text: 'Equipment'),
                ],
              ),

              const Divider(height: 1),

              // TabBar View Body
              Expanded(
                child: TabBarView(
                  children: [
                    _buildBasicInfoTab(theme),
                    _buildVehicleDriverTab(theme),
                    _buildHandlersTab(theme),
                    _buildEquipmentTab(theme),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Footer Buttons (Submit / Close)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close, size: 16),
                      label: const Text('Close'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade700,
                        side: BorderSide(color: Colors.grey.shade300),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: _handleSubmit,
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Submit'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoTab(ThemeData theme) {
    final statusColor = Colors.green;
    final statusBgColor = statusColor.withValues(alpha: 0.1);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: theme.primaryColor),
              const SizedBox(width: 8),
              Text(
                'BASIC INFORMATION',
                style: TextStyle(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildInfoGrid([
            _InfoItem('SOURCE', widget.trip.source),
            _InfoItem('DESTINATION', widget.trip.destination),
            _InfoItem('ROUTE', widget.trip.routeName ?? 'Unassigned'),
            _InfoItem('DISTANCE', '${widget.trip.routeKm} Km'),
            _InfoItem(
              'VEHICLE TYPE',
              widget.trip.vehicleType != null
                  ? '${widget.trip.vehicleType!.vehicleType ?? "Unassigned"} (Cap: ${widget.trip.vehicleType!.capacity ?? 0.0} Ton)'
                  : 'Unassigned',
            ),
            _InfoItem('WEIGHT', '${widget.trip.totalWeight} Ton'),
            _InfoItem('VOLUME WITHOUT PACKING', '${widget.trip.totalVolume} CFT'),
          ]),
          const SizedBox(height: 16),
          const Text(
            'STATUS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusBgColor,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: statusColor.withValues(alpha: 0.2)),
            ),
            child: Text(
              widget.trip.status?.codeValue ?? 'Created',
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleDriverTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOwnershipDropdown(
            label: 'Ownership Type *',
            selectedValue: _selectedVehicleDriverOwnership,
            onChanged: (val) {
              setState(() {
                _selectedVehicleDriverOwnership = val;
                _showVehicleDriverValidationError = false;
              });
              if (val == 'Contracted') {
                _fetchVendors();
              }
            },
          ),
          if (_showVehicleDriverValidationError)
            const Padding(
              padding: EdgeInsets.only(top: 6.0, left: 4.0),
              child: Text(
                'Ownership Type Required',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          
          if (_selectedVehicleDriverOwnership == 'Contracted') ...[
            const SizedBox(height: 16),
            
            // Asking Price
            const CustomTextField(
              label: 'Asking Price',
              hintText: 'N/A',
              readOnly: true,
            ),
            const SizedBox(height: 16),

            // Last Response Date *
            InkWell(
              onTap: _pickLastResponseDateTime,
              child: IgnorePointer(
                child: CustomTextField(
                  label: 'Last Response Date *',
                  hintText: 'Select Date & Time',
                  readOnly: true,
                  controller: TextEditingController(
                    text: _selectedLastResponseDate != null
                        ? DateFormat('dd/MM/yyyy HH:mm').format(_selectedLastResponseDate!)
                        : '',
                  ),
                  suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                ),
              ),
            ),
            if (_showLastResponseDateValidationError)
              const Padding(
                padding: EdgeInsets.only(top: 6.0, left: 4.0),
                child: Text(
                  'Last Response Date Required',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 16),

            // Remarks
            CustomTextField(
              label: 'Remarks',
              hintText: 'Enter Remarks',
              controller: _remarksController,
              maxLines: 2,
            ),
            const SizedBox(height: 20),

            // Available Vendors
            _buildAvailableVendorsSection(theme),
          ],
        ],
      ),
    );
  }

  Widget _buildAvailableVendorsSection(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green.shade50.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
              border: Border(bottom: BorderSide(color: Colors.green.shade200)),
            ),
            child: Row(
              children: [
                Icon(Icons.table_chart_outlined, size: 18, color: Colors.green.shade800),
                const SizedBox(width: 8),
                Text(
                  'Available Vendors (${_vendors.length})',
                  style: TextStyle(
                    color: Colors.green.shade800,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Vendors list or loader
          if (_isLoadingVendors)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            )
          else if (_vendors.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                child: Text(
                  'No vendors available for this branch.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: _vendors.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final vendor = _vendors[index];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Vendor Name
                            Text(
                              'Vendor Name',
                              style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              vendor['nameCode']?.toString() ?? 'N/A',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),

                            Row(
                              children: [
                                // Contact Person
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Contact Person',
                                        style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        vendor['contactPerson']?.toString() ?? 'N/A',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                // Phone Number
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Phone Number',
                                        style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        vendor['mobile']?.toString() ?? 'N/A',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _vendors.removeAt(index);
                          });
                        },
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        splashRadius: 20,
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHandlersTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOwnershipDropdown(
            label: 'Ownership Type *',
            selectedValue: _selectedHandlersOwnership,
            onChanged: (val) {
              setState(() {
                _selectedHandlersOwnership = val;
                _showHandlersValidationError = false;
              });
            },
          ),
          if (_showHandlersValidationError)
            const Padding(
              padding: EdgeInsets.only(top: 6.0, left: 4.0),
              child: Text(
                'Ownership Type is required',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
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
      ),
    );
  }

  Widget _buildEquipmentTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOwnershipDropdown(
            label: 'Ownership Type *',
            selectedValue: _selectedEquipmentOwnership,
            onChanged: (val) {
              setState(() {
                _selectedEquipmentOwnership = val;
                _showEquipmentValidationError = false;
              });
            },
          ),
          if (_showEquipmentValidationError)
            const Padding(
              padding: EdgeInsets.only(top: 6.0, left: 4.0),
              child: Text(
                'Ownership Type is required',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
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
      ),
    );
  }

  Widget _buildOwnershipDropdown({
    required String label,
    required String? selectedValue,
    required ValueChanged<String?> onChanged,
  }) {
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

  Widget _buildInfoGrid(List<_InfoItem> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        );
      },
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  _InfoItem(this.label, this.value);
}
