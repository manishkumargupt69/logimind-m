import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/enums/form_type.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/additional_service_entry.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/customer_option.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/ship_point_option.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/features/orderManagement/cnManagement/filter/cn_filter.dart';
import '../controllers/cn_form_controller.dart';
import '../controllers/article_controller.dart';
import 'article_list_screen.dart';
import 'goods_info_step.dart';
import 'charges_step.dart';
import 'booking_execution_plan_step.dart';
import 'br_cn_step.dart';


class CnFormScreen extends StatelessWidget {
  final FormType formType;
  final String? tag;
  final String? initialBookingId;

  const CnFormScreen({
    super.key,
    this.formType = FormType.cn,
    this.tag,
    this.initialBookingId,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CnFormController>(
      tag: tag,
      init: CnFormController(tag: tag),
      initState: (state) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final c = tag != null
              ? Get.find<CnFormController>(tag: tag)
              : Get.find<CnFormController>();
          c.formType.value = formType;
          c.bootstrap(createFromBookingId: initialBookingId);
        });
      },
      builder: (c) {
        c.formType.value = formType;
        final theme = Theme.of(context);
        return Obx(
          () => Scaffold(
            appBar: GradientAppBar(
              title: c.formType.value == FormType.bookingRequest
                  ? (c.isEditMode.value
                  ? (c.editingGcNumber.value != null && c.editingGcNumber.value!.isNotEmpty
                  ? 'Edit Booking: ${c.editingGcNumber.value}'
                  : 'Edit Booking')
                  : 'Booking Request')
                  : (c.isEditMode.value
                  ? (c.editingGcNumber.value != null && c.editingGcNumber.value!.isNotEmpty
                  ? 'Edit CN: ${c.editingGcNumber.value}'
                  : 'Edit CN')
                  : 'CN Management'),
            ),
            body: c.isLoadingBootstrap.value
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Loading form details...',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : Stack(
                    children: [
                SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: _StepHeader(
                          controller: c,
                          currentStep: c.currentStep.value,
                          onStepTap: c.goToStep,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: PageView(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: c.pageController,
                          onPageChanged: (i) {
                            final prev = c.currentStep.value;
                            if (c.formType.value == FormType.bookingRequest && prev == 1 && i != 1) {
                              if (Get.isRegistered<ArticleController>()) {
                                final ac = Get.find<ArticleController>();
                                c.setArticles(ac.selectedArticles.toList());
                              }
                            }
                            c.currentStep.value = i;
                          },
                          children: [
                            SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                              child: Form(
                                key: c.formKey,
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final twoCols = constraints.maxWidth > 700;
                                    final fieldW = _fieldWidth(twoCols, constraints.maxWidth);
                                    final halfW = (constraints.maxWidth - 20) / 2;
                                    return Wrap(
                                      spacing: 16,
                                      runSpacing: 12,
                                      children: [
                                        // ── CN Specific Fields (Customer Name first) ──
                                        if (c.formType.value == FormType.cn) ...[
                                          Obx(() => SizedBox(
                                            width: fieldW,
                                            child: LazyMockupSearchableDropdown<String>(
                                              label: 'Customer Name *',
                                              hint: 'Select Customer',
                                              value: c.customer.value,
                                              endpoint: Endpoints.searchCustomer(),
                                              optionLabel: 'nameCode',
                                              optionValue: 'nameCode',
                                              labelField: 'nameCode',
                                              selectedOptionData: c.customer.value == null
                                                  ? null
                                                  : {'id': c.selectedCustomerId.value, 'nameCode': c.customer.value},
                                              payload: CNManagementFilter.fetchCustomers,
                                              onChanged: (v) {},
                                              onOptionSelected: (opt) {
                                                if (opt == null) {
                                                  c.selectCustomerByName(null);
                                                  return;
                                                }
                                                final optId = opt['id']?.toString();
                                                final optName = opt?['nameCode']?.toString();
                                                if (optId != null && optName != null) {
                                                  final alreadyHas = c.customerOptions.any((e) => e.id == optId);
                                                  if (!alreadyHas) {
                                                    c.customerOptions.add(CustomerOption(
                                                      id: optId,
                                                      name: optName,
                                                      plainName: opt?['name']?.toString() ?? optName,
                                                      code: opt?['code']?.toString() ?? '',
                                                      prePrinted: opt?['prePrinted'] == true,
                                                    ));
                                                    c.customers.add(optName);
                                                  }
                                                  c.selectCustomerByName(optName);
                                                }
                                              },
                                            ),
                                          )),
                                          Obx(() {
                                            final isEnabled = c.selectedCustomerId.value != null &&
                                                c.selectedCustomerId.value!.isNotEmpty &&
                                                c.bookings.isNotEmpty;

                                            return SizedBox(
                                              width: fieldW,
                                              child: SearchableDropdown<String>(
                                                label: 'Booking List',
                                                hint: isEnabled ? 'Select Booking List' : 'Select Customer First',
                                                value: c.booking.value,
                                                isLoading: c.isLoadingBookingList.value || c.isLoadingBookingDetails.value,
                                                items: c.bookings.map((e) => SearchableDropdownItem(value: e, label: e)).toList(),
                                                onChanged: isEnabled ? (v) => c.selectBookingByNo(v) : (_) {},
                                              ),
                                            );
                                          }),
                                          Obx(() => SizedBox(
                                            width: halfW, // Changed from fieldW to halfW
                                            child: SearchableDropdown<String>(
                                              label: 'CN Type *',
                                              hint: 'Select CN Type',
                                              value: c.cnType.value,
                                              isLoading: c.isLoadingCnType.value,
                                              items: c.cnTypes.map((e) => SearchableDropdownItem(value: e, label: e)).toList(),
                                              onChanged: (v) => c.selectCnTypeByValue(v),
                                            ),
                                          )),
                                          Obx(() => SizedBox(
                                            width: halfW, // Changed from fieldW to halfW
                                            child: InkWell(
                                              onTap: () => c.pickDateNonNull(
                                                c.cnDate,
                                                c.cnDate.value,
                                                context,
                                              ),
                                              child: IgnorePointer(
                                                child: CustomTextField(
                                                  label: 'CN Date',
                                                  hintText: 'Select Date',
                                                  isRequired: true,
                                                  readOnly: true,
                                                  controller: TextEditingController(
                                                    text: c.cnDate.value == null
                                                        ? ''
                                                        : DateFormat('dd-MMM-yyyy').format(c.cnDate.value!),
                                                  ),
                                                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                                                ),
                                              ),
                                            ),
                                          )),
                                          Obx(() {
                                            if (!c.isCnPrePrinted.value) {
                                              return const SizedBox.shrink();
                                            }
                                            return SizedBox(
                                              width: fieldW,
                                              child: CustomTextField(
                                                label: 'CN Number',
                                                hintText: 'Enter CN Number',
                                                isRequired: false,
                                                controller: c.cnNumberController,
                                              ),
                                            );
                                          }),
                                        ],

                                        // ── Booking Request Specific Fields (Customer Name after Date) ──
                                        if (c.formType.value == FormType.bookingRequest) ...[
                                          SizedBox(
                                            width: fieldW,
                                            child: CustomTextField(
                                              controller: c.customerRefController,
                                              label: 'Customer Ref#',
                                              hintText: 'Customer Ref#',
                                            ),
                                          ),
                                          Obx(() => SizedBox(
                                            width: fieldW,
                                            child: InkWell(
                                              onTap: () => c.pickDateNonNull(
                                                c.bookingRequestDate,
                                                c.bookingRequestDate.value,
                                                context,
                                              ),
                                              child: IgnorePointer(
                                                child: CustomTextField(
                                                  label: 'Booking Request Date',
                                                  hintText: 'Select Date',
                                                  readOnly: true,
                                                  controller: TextEditingController(
                                                    text: c.bookingRequestDate.value == null
                                                        ? ''
                                                        : DateFormat('dd-MMM-yyyy').format(c.bookingRequestDate.value!),
                                                  ),
                                                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                                                ),
                                              ),
                                            ),
                                          )),
                                          Obx(() => SizedBox(
                                            width: fieldW,
                                            child: LazyMockupSearchableDropdown<String>(
                                              label: 'Customer Name *',
                                              hint: 'Select Customer',
                                              value: c.customer.value,
                                              endpoint: Endpoints.searchCustomer(),
                                              optionLabel: 'nameCode',
                                              optionValue: 'nameCode',
                                              labelField: 'nameCode',
                                              selectedOptionData: c.customer.value == null
                                                  ? null
                                                  : {'id': c.selectedCustomerId.value, 'nameCode': c.customer.value},
                                              payload: CNManagementFilter.fetchCustomers,
                                              onChanged: (v) {},
                                              onOptionSelected: (opt) {
                                                if (opt == null) {
                                                  c.selectCustomerByName(null);
                                                  return;
                                                }
                                                final optId = opt['id']?.toString();
                                                final optName = opt?['nameCode']?.toString();
                                                if (optId != null && optName != null) {
                                                  final alreadyHas = c.customerOptions.any((e) => e.id == optId);
                                                  if (!alreadyHas) {
                                                    c.customerOptions.add(CustomerOption(
                                                      id: optId,
                                                      name: optName,
                                                      plainName: opt?['name']?.toString() ?? optName,
                                                      code: opt?['code']?.toString() ?? '',
                                                      prePrinted: opt?['prePrinted'] == true,
                                                    ));
                                                    c.customers.add(optName);
                                                  }
                                                  c.selectCustomerByName(optName);
                                                }
                                              },
                                            ),
                                          )),
                                        ],


                                        Obx(() => SizedBox(
                                          width: fieldW,
                                          child: LazyMockupSearchableDropdown<String>(
                                            label: c.formType.value == FormType.cn ? 'Billing Party *' : 'Billing Party',
                                            hint: 'Select Billing Party',
                                            value: c.billingParty.value,
                                            endpoint: Endpoints.searchBillingParty(),
                                            optionLabel: 'nameCode',
                                            optionValue: 'nameCode',
                                            labelField: 'nameCode',
                                            selectedOptionData: c.billingParty.value == null
                                                ? null
                                                : {'id': c.selectedBillingPartyId.value, 'nameCode': c.billingParty.value},
                                            payload: {
                                              "page": 1,
                                              "limit": 10,
                                              "sortBy": "nameCode",
                                              "sortOrder": "asc",
                                              "select": {
                                                "nameCode": true,
                                                "id": true,
                                                "name": true
                                              },
                                              "filters": {
                                                "customerId": c.selectedCustomerId.value ?? ''
                                              }
                                            },
                                            onChanged: (v) {},
                                            onOptionSelected: (opt) {
                                              if (opt != null) {
                                                c.selectedBillingPartyId.value = opt['id']?.toString();
                                                c.billingParty.value = opt['nameCode']?.toString();
                                              } else {
                                                c.selectedBillingPartyId.value = null;
                                                c.billingParty.value = null;
                                              }
                                            },
                                          ),
                                        )),
                                        Obx(() => SizedBox(
                                          width: fieldW,
                                          child: LazyMockupSearchableDropdown<String>(
                                            label: 'Consignor Name *',
                                            hint: 'Select Consignor',
                                            value: c.consignor.value,
                                            endpoint: Endpoints.searchShipPoint(),
                                            optionLabel: 'nameCode',
                                            optionValue: 'nameCode',
                                            labelField: 'nameCode',
                                            selectedOptionData: c.consignor.value == null
                                                ? null
                                                : {'id': c.selectedConsignorId.value, 'nameCode': c.consignor.value},
                                            payload: CNManagementFilter.fetchConsignors(c.selectedCustomerId.value ?? ''),
                                            onChanged: (v) {},
                                            onOptionSelected: (opt) {
                                               if (opt == null) {
                                                 c.selectConsignorByName(null);
                                                 return;
                                               }
                                               final id = opt['id']?.toString() ?? '';
                                               if (c.selectedConsigneeId.value != null && c.selectedConsigneeId.value == id) {
                                                 showCommonDialog(
                                                   title: 'Validation Error',
                                                   message: 'Consignor and Consignee cannot be the same.',
                                                   isError: true,
                                                 );
                                                 c.consignor.refresh();
                                                 return;
                                               }
                                               final name = opt['nameCode']?.toString() ?? opt['name']?.toString() ?? '';
                                               final addr1 = opt['address1']?.toString() ?? '';
                                               final addr2 = opt['address2']?.toString() ?? '';
                                               final city = opt['city']?['name']?.toString() ?? '';
                                               final state = opt['state']?['name']?.toString() ?? '';
                                               final pin = opt['postalCode']?['code']?.toString() ?? '';
                                               final address = [addr1, addr2, city, state, pin].where((s) => s.isNotEmpty).join(', ');

                                               final clientWiseCity = (opt['city']?['clientWiseCity'] as List<dynamic>?) ?? const [];
                                               final firstCity = clientWiseCity.isNotEmpty ? clientWiseCity.first as Map? : null;
                                               final pickupBranch = firstCity?['pickupBranch'] as Map?;
                                               final deliveryBranch = firstCity?['deliveryBranch'] as Map?;

                                               final parsedOpt = ShipPointOption(
                                                 id: id,
                                                 name: name,
                                                 address: address,
                                                 email: opt['email']?.toString() ?? '',
                                                 mobile: opt['mobile']?.toString() ?? '',
                                                 code: opt['code']?.toString() ?? '',
                                                 pickupBranchNameCode: pickupBranch?['nameCode']?.toString() ?? '',
                                                 pickupBranchId: pickupBranch?['id']?.toString() ?? '',
                                                 deliveryBranchNameCode: deliveryBranch?['nameCode']?.toString() ?? '',
                                                 deliveryBranchId: deliveryBranch?['id']?.toString() ?? '',
                                               );

                                               final alreadyHas = c.consignorOptions.any((e) => e.id == id);
                                               if (!alreadyHas) {
                                                 c.consignorOptions.add(parsedOpt);
                                                 c.consignors.add(name);
                                                 c.consignees.add(name);
                                               }

                                               c.selectConsignorByName(name);
                                             },
                                          ),
                                        )),
                                        Obx(() => SizedBox(
                                          width: fieldW,
                                          child: LazyMockupSearchableDropdown<String>(
                                            label: 'Consignee Name *',
                                            hint: 'Select Consignee',
                                            value: c.consignee.value,
                                            endpoint: Endpoints.searchShipPoint(),
                                            optionLabel: 'nameCode',
                                            optionValue: 'nameCode',
                                            labelField: 'nameCode',
                                            selectedOptionData: c.consignee.value == null
                                                ? null
                                                : {'id': c.selectedConsigneeId.value, 'nameCode': c.consignee.value},
                                            payload: CNManagementFilter.fetchConsignors(c.selectedCustomerId.value ?? ''),
                                            onChanged: (v) {},
                                            onOptionSelected: (opt) {
                                              if (opt == null) {
                                                c.selectConsigneeByName(null);
                                                return;
                                              }
                                              final id = opt['id']?.toString() ?? '';
                                              if (c.selectedConsignorId.value != null && c.selectedConsignorId.value == id) {
                                                showCommonDialog(
                                                  title: 'Validation Error',
                                                  message: 'Consignor and Consignee cannot be the same.',
                                                  isError: true,
                                                );
                                                c.consignee.refresh();
                                                return;
                                              }
                                              final name = opt['nameCode']?.toString() ?? opt['name']?.toString() ?? '';
                                              final addr1 = opt['address1']?.toString() ?? '';
                                              final addr2 = opt['address2']?.toString() ?? '';
                                              final city = opt['city']?['name']?.toString() ?? '';
                                              final state = opt['state']?['name']?.toString() ?? '';
                                              final pin = opt['postalCode']?['code']?.toString() ?? '';
                                              final address = [addr1, addr2, city, state, pin].where((s) => s.isNotEmpty).join(', ');

                                              final clientWiseCity = (opt['city']?['clientWiseCity'] as List<dynamic>?) ?? const [];
                                              final firstCity = clientWiseCity.isNotEmpty ? clientWiseCity.first as Map? : null;
                                              final pickupBranch = firstCity?['pickupBranch'] as Map?;
                                              final deliveryBranch = firstCity?['deliveryBranch'] as Map?;

                                              final parsedOpt = ShipPointOption(
                                                id: id,
                                                name: name,
                                                address: address,
                                                email: opt['email']?.toString() ?? '',
                                                mobile: opt['mobile']?.toString() ?? '',
                                                code: opt['code']?.toString() ?? '',
                                                pickupBranchNameCode: pickupBranch?['nameCode']?.toString() ?? '',
                                                pickupBranchId: pickupBranch?['id']?.toString() ?? '',
                                                deliveryBranchNameCode: deliveryBranch?['nameCode']?.toString() ?? '',
                                                deliveryBranchId: deliveryBranch?['id']?.toString() ?? '',
                                              );

                                              final alreadyHas = c.consignorOptions.any((e) => e.id == id);
                                              if (!alreadyHas) {
                                                c.consignorOptions.add(parsedOpt);
                                                c.consignors.add(name);
                                                c.consignees.add(name);
                                              }

                                              c.selectConsigneeByName(name);
                                            },
                                          ),
                                        )),
                                        Obx(() => SizedBox(
                                          width: halfW,
                                          child: SearchableDropdown<String>(
                                            label: 'Load Weight UOM',
                                            hint: 'Select UOM',
                                            value: (c.loadWeightUom.value == null || c.loadWeightUom.value!.isEmpty)
                                                ? null
                                                : c.loadWeightUom.value,
                                            items: c.loadWeightUoms.map((e) => SearchableDropdownItem(value: e, label: e)).toList(),
                                            onChanged: (v) => c.loadWeightUom.value = v ?? '',
                                          ),
                                        )),
                                        SizedBox(
                                          width: halfW,
                                          child: CustomTextField(
                                            controller: c.loadWeightController,
                                            label: 'Load Weight',
                                            hintText: 'Load Weight',
                                            keyboardType: TextInputType.number,
                                          ),
                                        ),
                                        Obx(() => SizedBox(
                                          width: fieldW,
                                          child: SearchableDropdown<String>(
                                            label: 'Service *',
                                            hint: 'Select Service',
                                            value: c.service.value,
                                            items: c.services.map((e) => SearchableDropdownItem(value: e, label: e)).toList(),
                                            onChanged: (v) => c.selectServiceByName(v),
                                          ),
                                        )),
                                        Obx(() {
                                          final isEnabled = c.service.value != null && c.subServices.isNotEmpty;
                                          if (!isEnabled) {
                                            return SizedBox(
                                              width: fieldW,
                                              child: CustomTextField(
                                                label: 'Sub Service',
                                                hintText: c.service.value == null
                                                    ? 'Select Service First'
                                                    : 'No sub services for selected service',
                                                readOnly: true,
                                                controller: TextEditingController(
                                                  text: c.selectedSubServices.isEmpty ? '' : c.selectedSubServices.join(', '),
                                                ),
                                              ),
                                            );
                                          }
                                          return SizedBox(
                                            width: fieldW,
                                            child:                                             LazyMockupMultiSearchableDropdown<String>(
                                              label: 'Sub Service',
                                              hint: 'Select Sub Services',
                                              values: c.selectedSubServices.toList(),
                                              endpoint: Endpoints.searchService(),
                                              optionLabel: 'name',
                                              optionValue: 'name',
                                              labelField: 'id', // Changed from 'name' to 'id'
                                              selectedOptionsData: c.selectedSubServices.map((name) => {'name': name}).toList(),
                                              payload: {
                                                "filters": {
                                                  "id": c.selectedServiceId.value ?? ''
                                                },
                                                "include": {
                                                  "SubService": true
                                                }
                                              },
                                              responseTransform: (res) {
                                                final dataList = res['data']?['data'];
                                                if (dataList is List && dataList.isNotEmpty) {
                                                  final serviceObj = dataList.first;
                                                  return serviceObj['SubService'] as List? ?? [];
                                                }
                                                return [];
                                              },
                                              onChanged: (vals) {
                                                c.setSelectedSubServices(vals);
                                              },
                                            ),
                                          );
                                        }),

                                        Obx(() => SizedBox(
                                          width: fieldW,
                                          child: LazyMockupSearchableDropdown<String>(
                                            label: 'Vehicle Type',
                                            hint: 'Select Vehicle Type',
                                            value: c.vehicleType.value,
                                            endpoint: Endpoints.searchVehicleType(),
                                            optionLabel: 'vehicleType',
                                            optionValue: 'vehicleType',
                                            labelField: 'vehicleType',
                                            selectedOptionData: c.vehicleType.value == null
                                                ? null
                                                : {'id': c.selectedVehicleTypeId.value, 'vehicleType': c.vehicleType.value},
                                            payload: const {
                                              "sortBy": "vehicleType",
                                              "sortOrder": "asc",
                                              "filters": {}
                                            },
                                            onChanged: (v) => c.selectVehicleType(v),
                                            onOptionSelected: (opt) {
                                              if (opt != null) {
                                                final id = opt['id']?.toString() ?? '';
                                                final typeName = opt['vehicleType']?.toString() ?? '';
                                                final alreadyHas = c.vehicleTypes.contains(typeName);
                                                if (!alreadyHas) {
                                                  c.vehicleTypes.add(typeName);
                                                }
                                                c.selectVehicleType(typeName);
                                              }
                                            },
                                          ),
                                        )),

                                        SizedBox(
                                          width: constraints.maxWidth,
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: Obx(() => SearchableDropdown<String>(
                                                  label: 'Risk Cover *',
                                                  hint: 'Select Risk Cover',
                                                  value: c.riskCover.value,
                                                  items: c.riskCovers.map((e) => SearchableDropdownItem(value: e, label: e)).toList(),
                                                  onChanged: (v) => c.selectRiskCoverByValue(v),
                                                )),
                                              ),
                                              const SizedBox(width: 16),
                                              Expanded(
                                                child: CustomTextField(
                                                  controller: c.riskCoverAmountController,
                                                  label: 'Risk cover amount',
                                                  hintText: 'Risk cover amount',
                                                  keyboardType: TextInputType.number,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          width: fieldW,
                                          child: CustomTextField(
                                            controller: c.remarksController,
                                            label: 'Remarks',
                                            hintText: 'Remarks',
                                          ),
                                        ),
                                        SizedBox(
                                          width: constraints.maxWidth,
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: Obx(() => InkWell(
                                                  onTap: () => c.pickDateNonNull(
                                                    c.pickupDate,
                                                    c.pickupDate.value,
                                                    context,
                                                    futureOnly: true,
                                                  ),
                                                  child: IgnorePointer(
                                                    child: CustomTextField(
                                                      label: 'PickUp Date',
                                                      hintText: 'Select Date',
                                                      isRequired: true,
                                                      readOnly: true,
                                                      controller: TextEditingController(
                                                        text: c.pickupDate.value == null
                                                            ? ''
                                                            : DateFormat('dd-MMM-yyyy').format(c.pickupDate.value),
                                                      ),
                                                      suffixIcon: const Icon(Icons.calendar_today_outlined),
                                                    ),
                                                  ),
                                                )),
                                              ),
                                              const SizedBox(width: 16),
                                              Expanded(
                                                child: Obx(() => InkWell(
                                                  onTap: () => c.pickDate(
                                                    c.rddDate,
                                                    c.rddDate.value ?? c.pickupDate.value,
                                                    context,
                                                    futureOnly: true,
                                                  ),
                                                  child: IgnorePointer(
                                                    child: CustomTextField(
                                                      label: 'Requested Delivery Date',
                                                      hintText: 'Select Date',
                                                      isRequired: true,
                                                      readOnly: true,
                                                      controller: TextEditingController(
                                                        text: c.rddDate.value == null
                                                            ? ''
                                                            : DateFormat('dd-MMM-yyyy').format(c.rddDate.value!),
                                                      ),
                                                      suffixIcon: const Icon(Icons.calendar_today_outlined),
                                                    ),
                                                  ),
                                                )),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          width: constraints.maxWidth,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Obx(() => CustomRadioTile(
                                                  label: 'Drop By Consignor',
                                                  value: c.dropByConsignor.value,
                                                  onChanged: (val) => c.dropByConsignor.value = val,
                                                )),
                                              ),
                                              const SizedBox(width: 16),
                                              Expanded(
                                                child: Obx(() => CustomRadioTile(
                                                  label: 'Consignee Pickup',
                                                  value: c.consigneePickup.value,
                                                  onChanged: (val) => c.consigneePickup.value = val,
                                                )),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (c.formType.value == FormType.bookingRequest) ...[
                                          const SizedBox(height: 16),
                                          SizedBox(
                                            width: constraints.maxWidth,
                                            child: _AdditionalServices(controller: c),
                                          ),
                                        ],
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                            if (c.formType.value == FormType.bookingRequest)
                              ArticleListScreen(
                                embedded: true,
                                initialSelected: c.articles.toList(),
                                onBack: () => c.goToStep(0),
                                onDone: (items) {
                                  c.setArticles(items);
                                  c.goToStep(2);
                                },
                              ),
                            GoodsInfoStep(controller: c),
                            ChargesStep(controller: c),
                            if (c.formType.value == FormType.bookingRequest)
                              BookingExecutionPlanStep(controller: c),
                            if (c.formType.value == FormType.bookingRequest)
                              BrCnStep(controller: c),
                          ],
                        ),
                      ),
                      Obx(() {
                        final current = c.currentStep.value;
                        final total = c.formType.value == FormType.bookingRequest ? 6 : 3;
                        final isFirst = current == 0;
                        final isLast = current == total - 1;

                        final busy = c.isSubmitting.value ||
                            c.isSaving.value ||
                            c.isLoadingEdit.value;

                        final statusClean = c.bookingStatus.value.trim().toLowerCase();
                        final isConfirmed = statusClean == 'confirmed' || statusClean == 'delivered' || statusClean == 'completed';
                        final isLocked = statusClean == 'submitted' || isConfirmed;
                        final isDraft = !c.isEditMode.value || statusClean == 'draft' || statusClean.isEmpty;

                        final showPrev = !isFirst;
                        final showNext = !isLast;
                        final showActions = !isLocked || c.isEditMode.value;

                        return Container(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          decoration: BoxDecoration(
                            color: theme.scaffoldBackgroundColor,
                            boxShadow: [
                              BoxShadow(
                                color: theme.shadowColor.withValues(
                                  alpha: 0.12,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, -2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Slot 1: Prev Button (Invisible on first step, but maintains its 1/3 size)
                              Expanded(
                                child: Visibility(
                                  visible: showPrev,
                                  maintainSize: true,
                                  maintainAnimation: true,
                                  maintainState: true,
                                  child: SizedBox(
                                    height: 42,
                                    child: OutlinedButton(
                                      onPressed: busy ? null : () => c.goToPreviousStep(),
                                      style: OutlinedButton.styleFrom(
                                        side: BorderSide(color: Colors.grey.shade300, width: 1.0),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        foregroundColor: Colors.grey.shade700,
                                        padding: EdgeInsets.zero,
                                      ),
                                      child: const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.chevron_left, size: 18),
                                          SizedBox(width: 4),
                                          Text(
                                            'Prev',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Slot 2: Save Button (Create mode or Draft mode) OR Submit Button (Submitted Edit mode), Hidden for Confirmed
                              Expanded(
                                child: isConfirmed
                                    ? const SizedBox.shrink()
                                    : (!isDraft
                                        ? SizedBox(
                                            height: 42,
                                            child: ElevatedButton(
                                              onPressed: busy ? null : () => c.onSubmit(),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: theme.colorScheme.primary,
                                                foregroundColor: Colors.white,
                                                elevation: 0,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                padding: EdgeInsets.zero,
                                              ),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  if (c.isSubmitting.value)
                                                    const SizedBox(
                                                      width: 16,
                                                      height: 16,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white,
                                                      ),
                                                    )
                                                  else ...[
                                                    const Text(
                                                      'Submit',
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    const Icon(Icons.chevron_right, size: 18),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          )
                                        : Visibility(
                                            visible: showActions,
                                            maintainSize: true,
                                            maintainAnimation: true,
                                            maintainState: true,
                                            child: SizedBox(
                                              height: 42,
                                              child: OutlinedButton(
                                                onPressed: busy ? null : c.onSave,
                                                style: OutlinedButton.styleFrom(
                                                  side: BorderSide(color: Colors.grey.shade300, width: 1.0),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  foregroundColor: Colors.grey.shade700,
                                                  padding: EdgeInsets.zero,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    if (c.isSaving.value)
                                                      const SizedBox(
                                                        width: 16,
                                                        height: 16,
                                                        child: CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: Colors.grey,
                                                        ),
                                                      )
                                                    else
                                                      Icon(
                                                        c.isEditMode.value ? Icons.edit_outlined : Icons.save_outlined,
                                                        size: 18,
                                                      ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      c.isEditMode.value ? 'Update' : 'save'.tr,
                                                      style: const TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          )),
                              ),
                              const SizedBox(width: 8),

                              // Slot 3: Next Button (if not last step) OR Submit Button (if on the last step in Draft mode)
                              Expanded(
                                child: SizedBox(
                                  height: 42,
                                  child: showNext
                                      ? ElevatedButton(
                                          onPressed: busy ? null : () => c.goToNextStep(),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: theme.colorScheme.primary,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            padding: EdgeInsets.zero,
                                          ),
                                          child: const Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Next',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              SizedBox(width: 4),
                                              Icon(Icons.chevron_right, size: 18),
                                            ],
                                          ),
                                        )
                                      : (isConfirmed || !isDraft
                                          ? const SizedBox.shrink()
                                          : Visibility(
                                              visible: showActions,
                                              maintainSize: true,
                                              maintainAnimation: true,
                                              maintainState: true,
                                              child: ElevatedButton(
                                                onPressed: busy ? null : () => c.onSubmit(),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: theme.colorScheme.primary,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  padding: EdgeInsets.zero,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    if (c.isSubmitting.value)
                                                      const SizedBox(
                                                        width: 16,
                                                        height: 16,
                                                        child: CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: Colors.white,
                                                        ),
                                                      )
                                                    else ...[
                                                      const Text(
                                                        'Submit',
                                                        style: TextStyle(
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      const Icon(Icons.chevron_right, size: 18),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            )),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                if (c.isLoadingEdit.value)
                  Positioned.fill(
                    child: Container(
                      color: theme.colorScheme.surface.withValues(alpha: 0.65),
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  double _fieldWidth(bool twoCols, double maxWidth) {
    if (!twoCols) return maxWidth;
    return (maxWidth - 16) / 2;
  }
}

class _MultiSelectField extends StatefulWidget {
  final String label;
  final List<String> items;
  final RxList<String> selected;
  final ValueChanged<List<String>> onChanged;
  final double width;
  final bool enabled;
  final String? helperText;

  const _MultiSelectField({
    required this.label,
    required this.items,
    required this.selected,
    required this.onChanged,
    required this.width,
    this.enabled = true,
    this.helperText,
  });

  @override
  State<_MultiSelectField> createState() => _MultiSelectFieldState();
}

class _MultiSelectFieldState extends State<_MultiSelectField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final display = widget.selected.isEmpty ? 'Select' : widget.selected.join(', ');
    return SizedBox(
      width: widget.width,
      child: Focus(
        focusNode: _focusNode,
        child: InkWell(
          onTap: widget.enabled
              ? () {
            FocusScope.of(context).unfocus();
            _focusNode.requestFocus();
            _openSelector(context);
          }
              : null,
          child: InputDecorator(
            isFocused: _focusNode.hasFocus,
            isEmpty: widget.selected.isEmpty,
            decoration: InputDecoration(
              labelText: widget.label,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              helperText: widget.helperText,
              suffixIcon: Icon(
                Icons.arrow_drop_down,
                color: _focusNode.hasFocus
                    ? theme.colorScheme.primary
                    : (widget.enabled
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.disabledColor),
              ),
            ),
            child: Text(
              display,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: widget.selected.isEmpty
                  ? theme.textTheme.bodyMedium?.copyWith(
                color: theme.hintColor,
              )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  void _openSelector(BuildContext context) {
    final temp = <String>{...widget.selected};
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: () {
                          temp.clear();
                          (context as Element).markNeedsBuild();
                        },
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: StatefulBuilder(
                    builder: (context, setState) {
                      return ListView.builder(
                        controller: scrollController,
                        itemCount: widget.items.length,
                        itemBuilder: (context, index) {
                          final item = widget.items[index];
                          final checked = temp.contains(item);
                          return CheckboxListTile(
                            value: checked,
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  temp.add(item);
                                } else {
                                  temp.remove(item);
                                }
                              });
                            },
                            title: Text(item, overflow: TextOverflow.ellipsis),
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            widget.onChanged(temp.toList());
                            Navigator.of(context).pop();
                          },
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _StepHeader extends StatelessWidget {
  final CnFormController controller;
  final int currentStep;
  final Function(int) onStepTap;

  const _StepHeader({
    required this.controller,
    required this.currentStep,
    required this.onStepTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primaryColor = colorScheme.primary;

    final c = controller;

    // final isOperationsUser = true; // Inject auth service verification here if needed
    final steps = [
      'Basic Info',
      if (c.formType.value == FormType.bookingRequest)
        'Article List',
      'Goods Info',
      'Charges',
      if (c.formType.value == FormType.bookingRequest)
        'Booking Execution Plan',
      if (c.formType.value == FormType.bookingRequest)
        'BR/CN',
    ];

    final totalSteps = steps.length;
    final title = steps[currentStep];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Title and Step Count Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${currentStep + 1}. $title',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E3E5C), // Dark slate text color matching the mockup
                ),
              ),
            ),
            Text(
              'Step ${currentStep + 1} of $totalSteps',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 2. Clickable Segmented Progress Indicator Dashes
        Row(
          children: List.generate(totalSteps, (index) {
            final isActive = index <= currentStep;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onStepTap(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0), // Comfortable touch target padding
                  child: Container(
                    height: 6, // Segment height
                    margin: EdgeInsets.only(
                      right: index == totalSteps - 1 ? 0 : 6, // Gap between segments
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? primaryColor
                          : const Color(0xFFE5E7EB), // Gray 200 for inactive
                      borderRadius: BorderRadius.circular(3), // Rounded corners
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ComingSoonStep extends StatelessWidget {
  final String title;

  const _ComingSoonStep({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.construction_outlined,
              size: 54,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'This step is under development.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}


class _TextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final double width;

  const _TextField({
    required this.controller,
    required this.label,
    this.keyboardType,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  final double width;

  const _ReadOnlyField({
    super.key,
    required this.label,
    required this.value,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: TextFormField(
        readOnly: true,
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Divider(color: colorScheme.outlineVariant, height: 1),
          ),
        ],
      ),
    );
  }
}




class _AdditionalServices extends StatelessWidget {
  final CnFormController controller;
  const _AdditionalServices({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final theme = Theme.of(context);

    return Obx(() {
      final list = c.additionalServices;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar
          Row(
            children: [
              Icon(
                Icons.business_center_outlined,
                size: 20,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Additional Services',
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.primary,
                  side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () => _showAdditionalServiceDialog(context, c),
                icon: const Icon(Icons.add, size: 14),
                label: Text(
                  'Add',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),

          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No additional services added. Click "+ Add" to start.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final entry = list[index];

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Card Header Row (Styled like JobSheet Driver Complaint card)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.06),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              topRight: Radius.circular(12),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0E7FF),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '#${index + 1}',
                                  style: const TextStyle(
                                    color: Color(0xFF3730A3),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.serviceName.isNotEmpty
                                          ? entry.serviceName
                                          : 'No Service Selected',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: Color(0xFF1E3A8A),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (entry.subServiceName.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        'Sub Service: ${entry.subServiceName}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade700,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Edit button
                                  GestureDetector(
                                    onTap: () => _showAdditionalServiceDialog(context, c, editIndex: index),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE2E8F0),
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
                                  // Delete button
                                  GestureDetector(
                                    onTap: () {
                                      c.additionalServices.removeAt(index);
                                      c.additionalServices.refresh();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEE2E2),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Icon(
                                        Icons.delete_outline,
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

                        // Card Body Content
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Dates Row
                              if (entry.startDate.value != null || entry.endDate.value != null) ...[
                                Row(
                                  children: [
                                    if (entry.startDate.value != null)
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'START DATE',
                                              style: TextStyle(
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF94A3B8),
                                                letterSpacing: 0.3,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              DateFormat('dd-MMM-yyyy').format(entry.startDate.value!),
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF1E293B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (entry.startDate.value != null && entry.endDate.value != null)
                                      Container(
                                        height: 20,
                                        width: 1,
                                        color: const Color(0xFFE2E8F0),
                                        margin: const EdgeInsets.symmetric(horizontal: 8),
                                      ),
                                    if (entry.endDate.value != null)
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'END DATE',
                                              style: TextStyle(
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF94A3B8),
                                                letterSpacing: 0.3,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              DateFormat('dd-MMM-yyyy').format(entry.endDate.value!),
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF1E293B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],

                              // Jobs Chips
                              if (entry.jobs.isNotEmpty) ...[
                                const Text(
                                  'JOBS',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF94A3B8),
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: entry.jobs.map((j) {
                                    final label = j['label']?.toString() ??
                                        j['jobCode']?.toString() ??
                                        'Job';
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: Text(
                                        label,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ] else ...[
                                Text(
                                  'No jobs assigned',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      );
    });
  }

  void _showAdditionalServiceDialog(BuildContext context, CnFormController c, {int? editIndex}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = editIndex != null;

    final existing = isEditing && editIndex >= 0 && editIndex < c.additionalServices.length
        ? c.additionalServices[editIndex]
        : null;

    final selectedService = RxnString(existing?.serviceName.isEmpty == true ? null : existing?.serviceName);
    final selectedSubService = RxnString(existing?.subServiceName.isEmpty == true ? null : existing?.subServiceName);
    final selectedSubServiceId = RxnString(existing?.subServiceId.isEmpty == true ? null : existing?.subServiceId);
    final selectedJobs = RxList<Map<String, dynamic>>(existing?.jobs ?? []);
    final startDate = Rxn<DateTime>(existing?.startDate.value);
    final endDate = Rxn<DateTime>(existing?.endDate.value);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
              maxWidth: MediaQuery.of(context).size.width > 650 ? 550 : MediaQuery.of(context).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Header Bar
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isEditing ? 'Edit Additional Service' : 'Add Additional Service',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() {
                            final count = c.additionalServices.length;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count Added',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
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

                // 2. Dialog Body Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Field 1: Service Dropdown
                        Obx(() {
                          final availableServices = c.serviceOptions
                              .map((e) => e['name']?.toString() ?? '')
                              .where((s) => s.isNotEmpty)
                              .toList();

                          return SearchableDropdown<String>(
                            label: 'Service *',
                            hint: 'Select Service',
                            value: (selectedService.value != null && selectedService.value!.isNotEmpty)
                                ? selectedService.value
                                : null,
                            items: availableServices.map((e) => SearchableDropdownItem(value: e, label: e)).toList(),
                            onChanged: (newService) {
                              selectedService.value = newService;
                              selectedSubService.value = null;
                              selectedSubServiceId.value = null;
                              selectedJobs.clear();
                            },
                          );
                        }),
                        const SizedBox(height: 14),

                        // Field 2: Sub Service Dropdown
                        Obx(() {
                          final currentService = selectedService.value;
                          final serviceOpt = c.serviceOptions.firstWhereOrNull((s) => s['name'] == currentService);
                          final subServiceOpts = serviceOpt != null
                              ? (serviceOpt['subServices'] as List? ?? [])
                                  .map((sub) => sub['name']?.toString() ?? '')
                                  .where((s) => s.isNotEmpty)
                                  .toList()
                              : <String>[];

                          return SearchableDropdown<String>(
                            label: 'Sub Service *',
                            hint: currentService == null ? 'Select Service First' : 'Select Sub Service',
                            value: (selectedSubService.value != null && selectedSubService.value!.isNotEmpty)
                                ? selectedSubService.value
                                : null,
                            items: subServiceOpts.map((e) => SearchableDropdownItem(value: e, label: e)).toList(),
                            onChanged: (newSub) {
                              if (newSub != null) {
                                selectedSubService.value = newSub;
                                final subDetail = (serviceOpt?['subServices'] as List? ?? [])
                                    .firstWhereOrNull((sub) => sub['name'] == newSub);
                                if (subDetail != null) {
                                  selectedSubServiceId.value = subDetail['id']?.toString() ?? '';
                                  final jobsList = (subDetail['jobs'] as List? ?? [])
                                      .map((j) => Map<String, dynamic>.from(j as Map))
                                      .toList();
                                  selectedJobs.assignAll(jobsList);
                                }
                              } else {
                                selectedSubService.value = null;
                                selectedSubServiceId.value = null;
                                selectedJobs.clear();
                              }
                            },
                          );
                        }),
                        const SizedBox(height: 14),

                        // Field 3: Jobs Multi-Select Dropdown
                        Obx(() {
                          final currentService = selectedService.value;
                          final currentSub = selectedSubService.value;
                          final serviceOpt = c.serviceOptions.firstWhereOrNull((s) => s['name'] == currentService);
                          final subDetail = (serviceOpt?['subServices'] as List? ?? [])
                              .firstWhereOrNull((sub) => sub['name'] == currentSub);
                          final allJobs = (subDetail?['jobs'] as List? ?? [])
                              .map((j) => Map<String, dynamic>.from(j as Map))
                              .toList();
                          final availableJobLabels = allJobs
                              .map((j) => j['label']?.toString() ?? '')
                              .where((s) => s.isNotEmpty)
                              .toList();

                          final selectedJobLabels = RxList<String>(selectedJobs.map((j) => j['label']?.toString() ?? '').toList());

                          if (currentSub == null || availableJobLabels.isEmpty) {
                            return CustomTextField(
                              label: 'Jobs',
                              hintText: currentSub == null ? 'Select Sub Service First' : 'No jobs available',
                              readOnly: true,
                              controller: TextEditingController(
                                text: selectedJobLabels.isEmpty ? '' : selectedJobLabels.join(', '),
                              ),
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'JOBS',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _MultiSelectField(
                                label: '',
                                items: availableJobLabels,
                                selected: selectedJobLabels,
                                enabled: true,
                                onChanged: (newLabels) {
                                  selectedJobLabels.assignAll(newLabels);
                                  final matchedJobs = allJobs
                                      .where((j) => newLabels.contains(j['label']?.toString() ?? ''))
                                      .toList();
                                  selectedJobs.assignAll(matchedJobs);
                                },
                                width: double.infinity,
                              ),
                            ],
                          );
                        }),
                        const SizedBox(height: 14),

                        // Field 4 & 5: Start Date and End Date in a Row
                        Row(
                          children: [
                            Expanded(
                              child: Obx(() {
                                final text = startDate.value != null
                                    ? DateFormat('dd-MMM-yyyy').format(startDate.value!)
                                    : '';
                                return CustomTextField(
                                  label: 'Start Date',
                                  hintText: 'Select Start Date',
                                  readOnly: true,
                                  controller: TextEditingController(text: text),
                                  suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                                  onTap: () async {
                                    final now = DateTime.now();
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: startDate.value ?? now,
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2035),
                                    );
                                    if (picked != null) {
                                      startDate.value = picked;
                                    }
                                  },
                                );
                              }),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Obx(() {
                                final text = endDate.value != null
                                    ? DateFormat('dd-MMM-yyyy').format(endDate.value!)
                                    : '';
                                return CustomTextField(
                                  label: 'End Date',
                                  hintText: 'Select End Date',
                                  readOnly: true,
                                  controller: TextEditingController(text: text),
                                  suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                                  onTap: () async {
                                    final now = DateTime.now();
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: endDate.value ?? now,
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2035),
                                    );
                                    if (picked != null) {
                                      endDate.value = picked;
                                    }
                                  },
                                );
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Action Buttons Row (Close | Save | Save & Close)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Left: Close Button
                            OutlinedButton(
                              onPressed: () => Navigator.pop(ctx),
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

                            // Right: Save & Save & Close Buttons
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Save Button
                                ElevatedButton(
                                  onPressed: () {
                                    if (selectedService.value == null || selectedService.value!.isEmpty) {
                                      SnackbarHelper.showWarning('Please select a service.', title: 'Required Field');
                                      return;
                                    }
                                    if (selectedSubService.value == null || selectedSubService.value!.isEmpty) {
                                      SnackbarHelper.showWarning('Please select a sub service.', title: 'Required Field');
                                      return;
                                    }

                                    if (isEditing && existing != null) {
                                      existing.serviceName = selectedService.value!;
                                      existing.subServiceName = selectedSubService.value!;
                                      existing.subServiceId = selectedSubServiceId.value ?? '';
                                      existing.jobs.assignAll(selectedJobs);
                                      existing.startDate.value = startDate.value;
                                      existing.endDate.value = endDate.value;
                                    } else {
                                      final newEntry = AdditionalServiceEntry(
                                        serviceName: selectedService.value!,
                                        subServiceId: selectedSubServiceId.value ?? '',
                                        subServiceName: selectedSubService.value!,
                                        jobs: List<Map<String, dynamic>>.from(selectedJobs),
                                      );
                                      newEntry.startDate.value = startDate.value;
                                      newEntry.endDate.value = endDate.value;
                                      c.additionalServices.add(newEntry);
                                    }
                                    c.additionalServices.refresh();

                                    SnackbarHelper.showSuccess(
                                      isEditing ? 'Additional service updated.' : 'Additional service added.',
                                    );

                                    if (!isEditing) {
                                      selectedService.value = null;
                                      selectedSubService.value = null;
                                      selectedSubServiceId.value = null;
                                      selectedJobs.clear();
                                      startDate.value = null;
                                      endDate.value = null;
                                    }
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

                                // Save & Close Button
                                ElevatedButton(
                                  onPressed: () {
                                    if (selectedService.value == null || selectedService.value!.isEmpty) {
                                      SnackbarHelper.showWarning('Please select a service.', title: 'Required Field');
                                      return;
                                    }
                                    if (selectedSubService.value == null || selectedSubService.value!.isEmpty) {
                                      SnackbarHelper.showWarning('Please select a sub service.', title: 'Required Field');
                                      return;
                                    }

                                    if (isEditing && existing != null) {
                                      existing.serviceName = selectedService.value!;
                                      existing.subServiceName = selectedSubService.value!;
                                      existing.subServiceId = selectedSubServiceId.value ?? '';
                                      existing.jobs.assignAll(selectedJobs);
                                      existing.startDate.value = startDate.value;
                                      existing.endDate.value = endDate.value;
                                    } else {
                                      final newEntry = AdditionalServiceEntry(
                                        serviceName: selectedService.value!,
                                        subServiceId: selectedSubServiceId.value ?? '',
                                        subServiceName: selectedSubService.value!,
                                        jobs: List<Map<String, dynamic>>.from(selectedJobs),
                                      );
                                      newEntry.startDate.value = startDate.value;
                                      newEntry.endDate.value = endDate.value;
                                      c.additionalServices.add(newEntry);
                                    }
                                    c.additionalServices.refresh();

                                    Navigator.pop(ctx);

                                    SnackbarHelper.showSuccess(
                                      isEditing ? 'Additional service updated.' : 'Additional service added.',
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
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
