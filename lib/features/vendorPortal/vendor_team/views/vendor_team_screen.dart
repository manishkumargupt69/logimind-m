import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/vendor_team_controller.dart';
import '../models/vendor_team_models.dart';

class VendorTeamScreen extends GetView<VendorTeamController> {
  const VendorTeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty &&
          controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.members.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Vendor Team',
        subtitle: 'Total $count members',
        showSearch: true,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.searchQuery.value = '';
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by Member Name or Code...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.searchQuery.value = val;
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context),
        showRefresh: true,
        onRefresh: controller.refreshList,
        floatingActionButton: GradientFloatingActionButton(
          label: 'Create',
          onTap: () async {
            final result = await Get.toNamed(AppRoutes.vendorTeamNew);
            if (result == true) {
              controller.refreshList();
            }
          },
        ),
        body: CommonPagedListView<VendorTeamMember>(
          controller: controller,
          items: controller.filteredMembers,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          emptyIcon: Icons.people_outline,
          emptyTitle: 'No team members found',
          emptySubtitle: controller.errorMessage.value.isEmpty
              ? 'Try modifying your search or click refresh.'
              : controller.errorMessage.value,
          itemBuilder: (context, item, index) => _MemberCard(member: item),
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Member Code',
          field: 'teamMember',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'First Name',
          field: 'firstName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Mobile',
          field: 'mobile',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Gender',
          field: 'gender',
          type: ColumnDataType.dropdown,
          options: ['MALE', 'FEMALE', 'OTHER'],
        ),
        FilterColumn(
          label: 'Status',
          field: 'isActive',
          type: ColumnDataType.dropdown,
          options: ['true', 'false'],
        ),
        FilterColumn(
          label: 'Face Registered',
          field: 'faceRegistered',
          type: ColumnDataType.dropdown,
          options: ['true', 'false'],
        ),
        FilterColumn(
          label: 'Date of Joining',
          field: 'doj',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Date of Birth',
          field: 'dob',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Created Date',
          field: 'createdAt',
          type: ColumnDataType.date,
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: const [
        SortOption(label: 'Member Code', value: 'teamMember'),
        SortOption(label: 'First Name', value: 'firstName'),
        SortOption(label: 'Last Name', value: 'lastName'),
        SortOption(label: 'Date of Joining', value: 'doj'),
        SortOption(label: 'Date of Birth', value: 'dob'),
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Status', value: 'isActive'),
      ],
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.activeFilters.assignAll(result.filters);
      controller.sortBy.value = result.sortBy;
      controller.sortOrder.value = result.sortOrder;
      controller.refreshList();
    }
  }
}

class _MemberCard extends StatelessWidget {
  final VendorTeamMember member;

  const _MemberCard({required this.member});

  Widget _vendorBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFF10B981),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text.toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF047857),
                fontSize: 9.5,
                letterSpacing: 0.3,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color bg;
    Color textColor;
    final val = status.toUpperCase();

    if (val == 'ACTIVE' || val == 'TRUE') {
      bg = const Color(0xFFECFDF5);
      textColor = const Color(0xFF047857);
    } else {
      bg = const Color(0xFFFFF1F2);
      textColor = const Color(0xFFBE123C);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        val == 'TRUE' ? 'ACTIVE' : val,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: textColor,
          fontSize: 9.5,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildBodyRow({
    required String leftLabel,
    required String leftValue,
    required String rightLabel,
    required String rightValue,
    bool rightAlignRightColumn = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                leftLabel,
                style: const TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                leftValue,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: rightAlignRightColumn ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                rightLabel,
                style: const TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                rightValue,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    final String memberCode = member.teamMember.isNotEmpty ? member.teamMember.trim() : 'NO CODE';
    final String formattedDate = _fmtDate(member.createdAt);

    final String roleText = member.role?.nameCode.isNotEmpty == true ? member.role!.nameCode : '—';
    final String vendorNameText = member.vendor?.nameCode.isNotEmpty == true ? member.vendor!.nameCode : 'OWN';

    const labelStyle = TextStyle(
      fontSize: 8.5,
      fontWeight: FontWeight.bold,
      color: Color(0xFF94A3B8),
      letterSpacing: 0.5,
    );

    const valueStyle = TextStyle(
      fontSize: 13.5,
      fontWeight: FontWeight.w800,
      color: Color(0xFF1E293B),
    );

    return CommonCard(
      header: CommonCardHeader(
        title: memberCode,
        subtitle: member.fullName.isNotEmpty ? member.fullName : null,
        date: formattedDate.isNotEmpty && formattedDate != '-' ? formattedDate : null,
        actions: [
          CommonCardViewButton(
            onTap: () => showVendorTeamDetailSheet(context, member),
            color: const Color(0xFF1D4ED8),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () async {
              final result = await Get.toNamed(
                AppRoutes.vendorTeamNew,
                arguments: member,
              );
              if (result == true) {
                Get.find<VendorTeamController>().refreshList();
              }
            },
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.edit_outlined,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Role | Badges inline
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  roleText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _vendorBadge(vendorNameText),
                  const SizedBox(width: 6),
                  _statusBadge(member.isActive ? 'Active' : 'Inactive'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Mobile / Location | Gender rich text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  member.mobile.isEmpty ? 'No Mobile' : member.mobile,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              RichText(
                text: TextSpan(
                  text: 'GENDER: ',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                  children: [
                    TextSpan(
                      text: member.gender.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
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

          // Row 3: 3 Columns with dividers (DOB | Face Registered | DOJ)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DATE OF BIRTH', style: labelStyle),
                    const SizedBox(height: 2),
                    Text(_fmtDate(member.dob), style: valueStyle),
                  ],
                ),
              ),
              Container(
                height: 20,
                width: 1,
                color: const Color(0xFFE2E8F0),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text('FACE REGISTERED', style: labelStyle),
                    const SizedBox(height: 2),
                    Text(member.faceRegistered ? 'YES' : 'PENDING', style: valueStyle),
                  ],
                ),
              ),
              Container(
                height: 20,
                width: 1,
                color: const Color(0xFFE2E8F0),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('DATE OF JOINING', style: labelStyle),
                    const SizedBox(height: 2),
                    Text(_fmtDate(member.doj), style: valueStyle),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 4: Father Name | Email ID
          _buildBodyRow(
            leftLabel: 'FATHER NAME',
            leftValue: member.fatherName.isEmpty ? '—' : member.fatherName,
            rightLabel: 'EMAIL ID',
            rightValue: member.email.isEmpty ? '—' : member.email,
            rightAlignRightColumn: true,
          ),
        ],
      ),
    );
  }
}

// Launches CommonDetailsSheet populated with VendorTeamMember properties
void showVendorTeamDetailSheet(BuildContext context, VendorTeamMember member) {
  openCommonDetailsPage(
    context: context,
    appBarTitle: 'Team Member Details',
    title: member.teamMember.isNotEmpty ? member.teamMember.trim() : 'NO CODE',
    subtitle: member.fullName,
    statusText: member.isActive ? 'ACTIVE' : 'INACTIVE',
    sections: [
      DetailSection(
        title: 'Member Information',
        items: [
          DetailItem(label: 'First Name', value: member.firstName.isNotEmpty ? member.firstName : '-', icon: Icons.person_outline),
          DetailItem(label: 'Last Name', value: member.lastName.isNotEmpty ? member.lastName : '-', icon: Icons.person_outline),
          DetailItem(label: 'Father Name', value: member.fatherName.isNotEmpty ? member.fatherName : '-', icon: Icons.person_outline),
          DetailItem(label: 'Gender', value: member.gender.isNotEmpty ? member.gender : '-', icon: Icons.face_outlined),
          DetailItem(label: 'Date of Birth', value: _fmtDate(member.dob), icon: Icons.calendar_today_outlined),
        ],
      ),
      DetailSection(
        title: 'Contact & Identification',
        items: [
          DetailItem(label: 'Mobile', value: member.mobile.isNotEmpty ? member.mobile : '-', icon: Icons.phone_outlined),
          DetailItem(label: 'Email', value: member.email.isNotEmpty ? member.email : '-', icon: Icons.email_outlined),
          DetailItem(label: 'Aadhar No', value: member.aadharNo.isNotEmpty ? member.aadharNo : '-', icon: Icons.credit_card_outlined),
          DetailItem(label: 'PAN No', value: member.panNo?.isNotEmpty == true ? member.panNo! : '-', icon: Icons.badge_outlined),
        ],
      ),
      DetailSection(
        title: 'Employment Info',
        items: [
          DetailItem(label: 'Role', value: member.role?.nameCode.isNotEmpty == true ? member.role!.nameCode : '-', icon: Icons.work_outline),
          DetailItem(label: 'Vendor', value: member.vendor?.nameCode.isNotEmpty == true ? member.vendor!.nameCode : 'OWN', icon: Icons.store_outlined),
          DetailItem(label: 'Date of Joining', value: _fmtDate(member.doj), icon: Icons.calendar_today_outlined),
          DetailItem(label: 'Last Working Date', value: _fmtDate(member.lastWorkingDate), icon: Icons.calendar_today_outlined),
          DetailItem(label: 'Face Registered', value: member.faceRegistered ? 'Yes' : 'No', icon: Icons.face_retouching_natural_outlined),
        ],
      ),
      DetailSection(
        title: 'System Logs',
        items: [
          DetailItem(label: 'Created By', value: member.createdBy.isNotEmpty ? member.createdBy : '-', icon: Icons.create_outlined),
          DetailItem(label: 'Created By Role', value: member.createdByRole.isNotEmpty ? member.createdByRole : '-', icon: Icons.work_history_outlined),
          DetailItem(label: 'Created At', value: _fmtDateTime(member.createdAt), icon: Icons.access_time_outlined),
          DetailItem(label: 'Updated By', value: member.updateBy.isNotEmpty ? member.updateBy : '-', icon: Icons.edit_outlined),
          DetailItem(label: 'Updated At', value: _fmtDateTime(member.updateAt), icon: Icons.access_time_outlined),
        ],
      ),
      if (member.attachments.isNotEmpty)
        DetailSection(
          title: 'Attachments',
          items: member.attachments.map((a) {
            final docTitle = a.documentNumber == null || a.documentNumber!.isEmpty
                ? a.documentType
                : '${a.documentType} • ${a.documentNumber}';
            return DetailItem(
              label: docTitle,
              value: a.attachmentUrl,
              icon: Icons.attachment_outlined,
            );
          }).toList(),
        ),
    ],
  );
}

String _fmtDate(String? raw) {
  final dt = _tryParseDate(raw);
  if (dt == null) return raw?.isNotEmpty == true ? raw! : '-';
  return DateFormat('dd-MMM-yyyy').format(dt);
}

String _fmtDateTime(String? raw) {
  final dt = _tryParseDate(raw);
  if (dt == null) return raw?.isNotEmpty == true ? raw! : '-';
  return DateFormat('dd-MMM-yy hh:mm a').format(dt);
}

DateTime? _tryParseDate(String? raw) {
  final v = raw?.trim();
  if (v == null || v.isEmpty) return null;
  final normalized = v.contains(' ') && !v.contains('T') ? v.replaceFirst(' ', 'T') : v;
  return DateTime.tryParse(normalized);
}
