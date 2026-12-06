import 'package:get/get.dart';
import 'package:transportation/features/gpsData/tracking/tracking_screen.dart';
import 'package:transportation/features/gpsData/tracking/bindings/tracking_binding.dart';
import 'package:transportation/features/visibility/cnTracking/views/cn_tracking_screen.dart';
import 'package:transportation/features/visibility/cnTracking/bindings/cn_tracking_binding.dart';
import 'package:transportation/features/visibility/tripTracking/views/trip_tracking_screen.dart';
import 'package:transportation/features/visibility/tripTracking/bindings/trip_tracking_binding.dart';
import 'package:transportation/features/visibility/orderVisibility/views/order_visibility_screen.dart';
import 'package:transportation/features/visibility/orderVisibility/bindings/order_visibility_binding.dart';
import 'package:transportation/features/approve/bindings/workflow_log_binding.dart';
import 'package:transportation/features/approve/views/workflow_log_screen.dart';
import 'package:transportation/features/vendorPortal/equipments/binding/vendor_equipment_binding.dart';
import 'package:transportation/features/vendorPortal/equipments/binding/vendor_equipment_form_binding.dart';
import 'package:transportation/features/vendorPortal/equipments/view/vendor_equipment_screen.dart';
import 'package:transportation/features/vendorPortal/equipments/view/vendore_equipment_form_screen.dart';
import 'package:transportation/features/face/faceRegistration/bindings/face_registration_binding.dart';
import 'package:transportation/features/face/faceRegistration/views/face_registration_screen.dart';
import 'package:transportation/features/face/faceVerification/bindings/face_verification_binding.dart';
import 'package:transportation/features/face/faceVerification/views/face_verification_screen.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/bindings/job_sheet_binding.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/controllers/job_sheet_form_controller.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/views/job_sheet_form_screen.dart';
import 'package:transportation/features/fleetMaintenance/jobSheet/views/job_sheet_screen.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/tyreJobSheet/bindings/tyre_job_sheet_binding.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/tyreJobSheet/bindings/tyre_job_sheet_form_binding.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/tyreJobSheet/views/tyre_job_sheet_screen.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/tyreJobSheet/views/tyre_job_sheet_form_screen.dart';
import 'package:transportation/features/fleetMaintenance/material_management/materialIssue/bindings/material_binding.dart';
import 'package:transportation/features/fleetMaintenance/material_management/materialRequest/bindings/material_request_binding.dart';
import 'package:transportation/features/fleetMaintenance/material_management/materialRequest/views/material_request_screen.dart';

import 'package:transportation/features/fleetMaintenance/orm/bindings/orm_binding.dart';
import 'package:transportation/features/fleetMaintenance/orm/controllers/orm_form_controller.dart';
import 'package:transportation/features/fleetMaintenance/orm/views/orm_form_screen.dart';
import 'package:transportation/features/fleetMaintenance/orm/views/orm_screen.dart';
import 'package:transportation/features/fleet_operations/emptyTrip/bindings/empty_trip_binding.dart';
import 'package:transportation/features/fleet_operations/tripSheet/bindings/trip_sheet_binding.dart';
import 'package:transportation/features/fleet_operations/emptyTrip/views/empty_trip_form.dart';
import 'package:transportation/features/fleet_operations/emptyTrip/views/empty_trip_list.dart';
import 'package:transportation/features/fleet_operations/tripSheet/views/trip_sheet_form_screen.dart';
import 'package:transportation/features/fleet_operations/tripSheet/views/trip_sheet_screen.dart';
import 'package:transportation/features/home/widgets/nav_bar.dart';
import 'package:transportation/features/hub/hub_receipt/binding/hub_receipt_binding.dart';
import 'package:transportation/features/hub/hub_receipt/view/hub_receipt_screen.dart';
import 'package:transportation/features/hub/hub_loading/binding/hub_loading_binding.dart';
import 'package:transportation/features/hub/hub_loading/view/hub_loading_screen.dart';
import 'package:transportation/features/hub/consolidation/bindings/consolidation_binding.dart';
import 'package:transportation/features/hub/consolidation/views/consolidation_screen.dart';
import 'package:transportation/features/hub/deConsolidation/bindings/de_consolidation_binding.dart';
import 'package:transportation/features/hub/deConsolidation/views/de_consolidation_screen.dart';
import 'package:transportation/features/inventory/OnHandInventory/OnHandInventoryDetails/bindings/on_hand_inventory_details_binding.dart';
import 'package:transportation/features/inventory/OnHandInventory/OnHandInventoryDetails/views/on_hand_inventory_details_list_view.dart';
import 'package:transportation/features/inventory/stockTransfer/generateStn/bindings/generate_stn_binding.dart';
import 'package:transportation/features/inventory/stockTransfer/generateStn/views/generate_stock_transfer_screen.dart';
import 'package:transportation/features/inventory/stockTransfer/generateStn/views/generate_stock_transfer_form_screen.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchedStn/binding/dispatched_stn_binding.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchedStn/view/dispatched_stn_screen.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/binding/dispatch_stn_binding.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/view/dispatch_stn_screen.dart';
import 'package:transportation/features/inventory/stockTransfer/receivedStn/binding/received_stn_binding.dart';
import 'package:transportation/features/inventory/stockTransfer/receivedStn/view/received_detail.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/binding/receive_stn_binding.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/view/receive_stn_screen.dart';
import 'package:transportation/features/approve/bindings/pending_approval_binding.dart';
import 'package:transportation/features/approve/views/pending_approval_screen.dart';
import 'package:transportation/features/operations/planning/tripPlanning/controllers/tripPlanningFormController.dart';
import 'package:transportation/features/operations/planning/tripPlanning/views/bid_response_screen.dart';
import 'package:transportation/features/operations/planning/tripPlanning/views/tripPlanningFormScreen.dart';
import 'package:transportation/features/orderManagement/bookingRequest/bindings/booking_request_binding.dart';
import 'package:transportation/features/orderManagement/bookingRequest/views/booking_request_screen.dart';
import 'package:transportation/features/orderManagement/cnManagement/bindings/cn_binding.dart';
import 'package:transportation/features/orderManagement/cnManagement/views/cn_details_screen.dart';
import 'package:transportation/features/orderManagement/deps/bindings/deps_binding.dart';
import 'package:transportation/features/orderManagement/deps/views/deps_list_view.dart';
import 'package:transportation/features/orderManagement/deps/views/deps_form_screen.dart';
import 'package:transportation/features/orderManagement/deps/views/deps_detail_view.dart';
import 'package:transportation/features/myActionable/ticketsAssigned/ticketsAssignedScreen.dart';
import 'package:transportation/features/support/supportTicket/bindings/support_binding.dart';
import 'package:transportation/features/support/supportTicket/views/create_ticket_screen.dart';
import 'package:transportation/features/support/supportTicket/views/support_screen.dart';
import 'package:transportation/features/support/supportTicket/views/user_master_screen.dart';
import 'package:transportation/features/fleet_operations/tripManagement/bindings/trip_management_binding.dart';
import 'package:transportation/features/fleet_operations/tripManagement/views/trip_management_screen.dart';
import 'app_routes.dart';
import '../features/home/home_screen.dart';
import '../features/home/home_binding.dart';
import '../features/onboarding/views/onboarding_screen.dart';
import '../features/onboarding/bindings/onboarding_binding.dart';
import '../features/auth/signup/views/signup_screen.dart';
import '../features/auth/signup/bindings/signup_binding.dart';
import '../features/auth/views/auth_screen.dart';
import '../features/auth/bindings/auth_binding.dart';
import '../features/auth/verification/views/verification_screen.dart';
import '../features/auth/verification/bindings/verification_binding.dart';
import '../features/language_theme/views/language_theme_screen.dart';
import '../features/language_theme/bindings/language_theme_binding.dart';
import '../features/auth/forget_password/views/forget_password_screen.dart';
import '../features/auth/forget_password/bindings/forget_password_binding.dart';
import '../features/auth/forget_mpin/views/forget_mpin_screen.dart';
import '../features/auth/forget_mpin/bindings/forget_mpin_binding.dart';
import '../features/auth/new_password/views/new_password_screen.dart';
import '../features/auth/new_password/bindings/new_password_binding.dart';
import '../features/systemUtilities/aiUtility/views/ai_utility_screen.dart';
import '../features/systemUtilities/aiUtility/binding/ai_utility_binding.dart';
import '../features/auth/new_mpin/views/new_mpin_screen.dart';
import '../features/auth/new_mpin/bindings/new_mpin_binding.dart';
import '../features/settings/setting_screen.dart';
import '../features/settings/setting_binding.dart';
import 'package:transportation/features/settings/uom/default_uom_screen.dart';
import '../features/profile/views/profile_screen.dart';
import '../features/profile/bindings/profile_binding.dart';
import 'package:transportation/features/vendorPortal/vendor_team/views/vendor_team_screen.dart';
import 'package:transportation/features/vendorPortal/vendor_team/bindings/vendor_team_binding.dart';
import 'package:transportation/features/vendorPortal/vendor_team/views/vendor_team_form_screen.dart';
import 'package:transportation/features/vendorPortal/vendor_team/bindings/vendor_team_form_binding.dart';
import 'package:transportation/features/vendorPortal/bid_pending/views/bid_pending_screen.dart';
import 'package:transportation/features/vendorPortal/bid_pending/bindings/bid_pending_binding.dart';
import 'package:transportation/features/vendorPortal/bid_completed/views/bid_completed_screen.dart';
import 'package:transportation/features/vendorPortal/bid_completed/bindings/bid_completed_binding.dart';
import 'package:transportation/features/vendorPortal/vendor_dashboard/bindings/vendor_dashboard_binding.dart';
import 'package:transportation/features/vendorPortal/vendor_dashboard/views/vendor_dashboard_screen.dart';
import 'package:transportation/features/procurement/gsRn/bindings/gsrn_binding.dart';
import 'package:transportation/features/procurement/gsRn/views/gsrn_screen.dart';
import 'package:transportation/features/procurement/gsRn/views/gsrn_form_screen.dart';

import 'package:transportation/features/hub/consignmentInventory/views/consignment_inventory_view.dart';
import 'package:transportation/features/hub/consignmentInventory/bindings/consignment_inventory_binding.dart';
import 'package:transportation/features/operations/planning/tripPlanning/bindings/tripPlanningBinding.dart';
import 'package:transportation/features/operations/planning/tripPlanning/views/tripPlanningScreen.dart';
import 'package:transportation/features/operations/planning/tripPlanning/views/resource_allocation_screen.dart';
import 'package:transportation/features/operations/execution/tripExecution/bindings/trip_execution_binding.dart';
import 'package:transportation/features/operations/execution/tripExecution/views/trip_execution_screen.dart';

import 'package:transportation/features/aiModule/chatBot/bindings/chat_bot_binding.dart';
import 'package:transportation/features/aiModule/chatBot/views/chatbot_screen.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/lastWorkItemComplete/bindings/last_work_item_complete_binding.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/lastWorkItemComplete/views/last_work_item_complete_screen.dart';
import 'package:transportation/features/fleetMaintenance/traceTyre/bindings/trace_tyre_binding.dart';
import 'package:transportation/features/fleetMaintenance/traceTyre/views/trace_tyre_screen.dart';
import 'package:transportation/features/fleetMaintenance/tyreMaster/bindings/tyre_master_binding.dart';
import 'package:transportation/features/fleetMaintenance/tyreMaster/views/tyre_master_screen.dart';

import 'package:transportation/features/fleetMaintenance/tyreManagement/bindings/tyre_management_binding.dart';
import 'package:transportation/features/fleetMaintenance/tyreManagement/views/tyre_management_screen.dart';

import 'package:transportation/features/fleetMaintenance/jobSheetManagement/mechanicAssignment/bindings/mechanic_assignment_binding.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/mechanicAssignment/views/mechanic_assignment_screen.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/mechanicWorkTransfer/bindings/mechanic_work_transfer_binding.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/mechanicWorkTransfer/views/mechanic_work_transfer_screen.dart';

import 'package:transportation/features/fleetMaintenance/jobSheetManagement/task/bindings/task_binding.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/task/views/task_screen.dart';
import 'package:transportation/features/fleetMaintenance/material_management/materialIssue/views/material_issue_screen.dart';
import 'package:transportation/features/fleetMaintenance/tyreScrapRetreadClaim/bindings/tyre_scrap_retread_claim_binding.dart';
import 'package:transportation/features/fleetMaintenance/tyreScrapRetreadClaim/views/tyre_scrap_retread_claim_screen.dart';
import 'package:transportation/features/fleetMaintenance/tyreScrapRetreadClaim/bindings/tyre_scrap_retread_claim_form_binding.dart';
import 'package:transportation/features/fleetMaintenance/tyreScrapRetreadClaim/views/tyre_scrap_retread_claim_form_screen.dart';
import 'package:transportation/features/fleetMaintenance/gatePass/bindings/gate_pass_binding.dart';
import 'package:transportation/features/fleetMaintenance/gatePass/views/gate_pass_screen.dart';
class AppPages {
  AppPages._();

  static const initial = AppRoutes.auth;

  static final routes = [
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const NavBar(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.splash,
      page: () => const AuthScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignUpScreen(),
      binding: SignUpBinding(),
    ),
    GetPage(
      name: AppRoutes.auth,
      page: () => const AuthScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.verification,
      page: () => const VerificationScreen(),
      binding: VerificationBinding(),
    ),
    GetPage(
      name: AppRoutes.languageTheme,
      page: () => const LanguageThemeScreen(),
      binding: LanguageThemeBinding(),
    ),
    GetPage(
      name: AppRoutes.forgetPassword,
      page: () => const ForgetPasswordScreen(),
      binding: ForgetPasswordBinding(),
    ),
    GetPage(
      name: AppRoutes.forgetMpin,
      page: () => const ForgetMpinScreen(),
      binding: ForgetMpinBinding(),
    ),
    GetPage(
      name: AppRoutes.newPassword,
      page: () => const NewPasswordScreen(),
      binding: NewPasswordBinding(),
    ),
    GetPage(
      name: AppRoutes.newMpin,
      page: () => const NewMpinScreen(),
      binding: NewMpinBinding(),
    ),
    GetPage(
      name: AppRoutes.support,
      page: () => const SupportScreen(),
      binding: SupportBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingScreen(),
      binding: SettingBinding(),
    ),
    GetPage(
      name: AppRoutes.defaultUom,
      page: () => const DefaultUomScreen(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.createTicket,
      page: () => const CreateTicketScreen(),
      binding: SupportBinding(),
    ),
    GetPage(
      name: AppRoutes.ticketAssigned,
      page: () => const Ticketsassignedscreen(),
      binding: SupportBinding(),
    ),
    GetPage(name: AppRoutes.userMaster, page: () => const UserMasterScreen()),
    GetPage(
      name: AppRoutes.cnManagement,
      page: () => const CnDetailsScreen(),
      binding: CnBinding(),
    ),
    GetPage(
      name: AppRoutes.cnDetails,
      page: () => const CnDetailsScreen(),
      binding: CnBinding(),
    ),
    GetPage(
      name: AppRoutes.deps,
      page: () => const DepsListView(),
      binding: DepsBinding(),
    ),
    GetPage(
      name: AppRoutes.depsForm,
      page: () => const DepsFormScreen(),
      binding: DepsBinding(),
    ),
    GetPage(
      name: AppRoutes.depsDetail,
      page: () => const DepsDetailView(),
      binding: DepsBinding(),
    ),
    GetPage(
      name: AppRoutes.aiUtility,
      page: () => const AiUtilityScreen(),
      binding: AiUtilityBinding(),
    ),
    GetPage(
      name: AppRoutes.vendorTeam,
      page: () => const VendorTeamScreen(),
      binding: VendorTeamBinding(),
    ),
    GetPage(
      name: AppRoutes.vendorTeamNew,
      page: () => const VendorTeamFormScreen(),
      binding: VendorTeamFormBinding(),
    ),

    GetPage(
      name: AppRoutes.vendorEquipment,
      page: () => const VendorEquipmentScreen(),
      binding: VendorEquipmentBinding(),
    ),
    GetPage(
      name: AppRoutes.vendorEquipmentNew,
      page: () => const VendorEquipmentFormScreen(),
      binding: VendorEquipmentFormBinding(),
    ),
    GetPage(
      name: AppRoutes.bidPending,
      page: () => const BidPendingScreen(),
      binding: BidPendingBinding(),
    ),
    GetPage(
      name: AppRoutes.bidCompleted,
      page: () => const BidCompletedScreen(),
      binding: BidCompletedBinding(),
    ),
    GetPage(
      name: AppRoutes.vendorDashboard,
      page: () => const VendorDashboardScreen(),
      binding: VendorDashboardBinding(),
    ),
    GetPage(
      name: AppRoutes.generateStn,
      page: () => const GenerateStockTransferScreen(),
      binding: GenerateStnBinding(),
    ),
    GetPage(
      name: AppRoutes.stockTransferNew,
      page: () => const GenerateStockTransferFormScreen(),
      binding: GenerateStnBinding(),
    ),

    // In routes list
    GetPage(
      name: AppRoutes.stockTransferDispatched,
      page: () => const StnDispatchScreen(),
      binding: DispatchedStnBinding(),
    ),

    // In routes list
    GetPage(
      name: AppRoutes.stockTransferDisPatch,
      page: () => const DispatchStnScreen(),
      binding: DispatchStnBinding(),
    ),

    // In routes list
    GetPage(
      name: AppRoutes.stockTransferReceived,
      page: () => const StnReceivedScreen(),
      binding: ReceivedStnBinding(),
    ),
    GetPage(
      name: AppRoutes.stockTransferReceive,
      page: () => const ReceiveStnScreen(),
      binding: ReceiveStnBinding(),
    ),
    
    GetPage(
      name: AppRoutes.hubReceipt,
      page: () => const HubReceiptScreen(),
      binding: HubReceiptBinding(),
    ),
    GetPage(
      name: AppRoutes.hubLoading,
      page: () => const HubLoadingScreen(),
      binding: HubLoadingBinding(),
    ),
    GetPage(
      name: AppRoutes.consolidation,
      page: () => const ConsolidationScreen(),
      binding: ConsolidationBinding(),
    ),
    GetPage(
      name: AppRoutes.deConsolidation,
      page: () => const DeConsolidationScreen(),
      binding: DeConsolidationBinding(),
    ),
    GetPage(
      name: AppRoutes.workflowLog,
      page: () => const WorkflowLogScreen(),
      binding: WorkflowLogBinding(),
    ),
    GetPage(
      name: AppRoutes.pendingApproval,
      page: () => const PendingApprovalScreen(),
      binding: PendingApprovalBinding(),
    ),
    GetPage(
      name: AppRoutes.bookingRequest,
      page: () => const BookingRequestScreen(),
      binding: BookingRequestBinding(),
    ),
    GetPage(
      name: AppRoutes.emptyTrip,
      page: () => const EmptyTripListScreen(),
      binding: EmptyTripBinding(),
    ),
    GetPage(
      name: AppRoutes.emptyTripForm,
      page: () => const EmptyTripFormScreen(),
      binding: EmptyTripBinding(),
    ),
    GetPage(
      name: AppRoutes.tripSheet,
      page: () => const TripSheetScreen(),
      binding: TripSheetBinding(),
    ),
    GetPage(
      name: AppRoutes.tripSheetForm,
      page: () => const TripSheetFormScreen(),
      binding: TripSheetBinding(),
    ),
    GetPage(
      name: AppRoutes.faceVerification,
      page: () => const FaceVerificationScreen(),
      binding: FaceVerificationBinding(),
    ),
    GetPage(
      name: AppRoutes.faceRegistration,
      page: () => const FaceRegistrationScreen(),
      binding: FaceRegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.orm,
      page: () => const OrmScreen(),
      binding: OrmBinding(),
    ),
    GetPage(
      name: AppRoutes.ormForm,
      page: () => const OrmFormScreen(),
      binding: BindingsBuilder(() {
        Get.delete<OrmFormController>(force: true);
        Get.put(OrmFormController());
      }),
    ),
    GetPage(
      name: AppRoutes.jobSheet,
      page: () => const JobSheetScreen(),
      binding: JobSheetBinding(),
    ),
    GetPage(
      name: AppRoutes.tyreJobSheet,
      page: () => const TyreJobSheetScreen(),
      binding: TyreJobSheetBinding(),
    ),
    GetPage(
      name: '/fleetMaintenance/tyreJobSheet',
      page: () => const TyreJobSheetScreen(),
      binding: TyreJobSheetBinding(),
    ),
    GetPage(
      name: AppRoutes.tyreJobSheetForm,
      page: () => const TyreJobSheetFormScreen(),
      binding: TyreJobSheetFormBinding(),
    ),
    GetPage(
      name: '/fleetMaintenance/tyreJobSheet/form',
      page: () => const TyreJobSheetFormScreen(),
      binding: TyreJobSheetFormBinding(),
    ),
    GetPage(
      name: '/tyreJobSheet/form',
      page: () => const TyreJobSheetFormScreen(),
      binding: TyreJobSheetFormBinding(),
    ),
    GetPage(
      name: AppRoutes.jobSheetForm,
      page: () => const JobSheetFormScreen(),
      binding: BindingsBuilder(() {
        Get.delete<JobSheetFormController>(force: true);
        Get.put(JobSheetFormController());
      }),
    ),
    GetPage(
      name: AppRoutes.gsRn,
      page: () => const GsRnScreen(),
      binding: GsRnBinding(),
    ),
    GetPage(
      name: AppRoutes.gsRnForm,
      page: () => const GsRnFormScreen(),
      binding: GsRnBinding(),
    ),
    GetPage(
      name: AppRoutes.onHandInventoryDetails,
      page: ()=> const OnHandInventoryScreen(),
      binding: OnHandInventoryBinding(),
    ),
    GetPage(

      name: AppRoutes.consignmentInventory,
      page: ()=> const ConsignmentInventoryView(),
      binding: ConsignmentInventoryBinding(),
    ),
    GetPage(
      name: AppRoutes.tripPlanning,
      page: () => const TripPlanningScreen(),
      binding: TripPlanningBinding(),
    ),
    GetPage(
      name: AppRoutes.tripExecution,
      page: () => const TripExecutionScreen(),
      binding: TripExecutionBinding(),
    ),
    GetPage(
      name: AppRoutes.tripManagement,
      page: () => const TripManagementScreen(),
      binding: TripManagementBinding(),
    ),
    GetPage(
      name: AppRoutes.resourceAllocation,
      page: () => const ResourceAllocationScreen(),
    ),
    GetPage(
      name: AppRoutes.bidResponse,
      page: () => const BidResponseScreen(),
    ),
    GetPage(
      name: AppRoutes.tripPlanningForm,
      page: () => const TripPlanningFormScreen(),
      binding: BindingsBuilder(() {
        Get.delete<TripPlanningFormController>(force: true);
        Get.put(TripPlanningFormController());
      }),
    ),
  GetPage(
  name: AppRoutes.aiModule,
  page: () => const ChatBotScreen(),
  binding: ChatBotBinding(),
  ),

  GetPage(
  name: AppRoutes.mechanicAssignment,
  page: () => const MechanicAssignmentScreen(),
  binding: MechanicAssignmentBinding(),
  ),
  GetPage(
    name: AppRoutes.mechanicWorkTransfer,
    page: () => const MechanicWorkTransferScreen(),
    binding: MechanicWorkTransferBinding(),
  ),
    GetPage(
      name: AppRoutes.task,
      page: () => const TaskScreen(),
      binding: TaskBinding(),
    ),
    GetPage(
      name: AppRoutes.materialIssue,
      page: () => const MaterialIssueScreen(),
      binding: MaterialIssueBinding(),
    ),
    GetPage(
      name: AppRoutes.materialRequest,
      page: () => const MaterialRequestScreen(),
      binding: MaterialRequestBinding(),
    ),
    GetPage(
      name: AppRoutes.tyreManagement,
      page: () => const TyreManagementScreen(),
      binding: TyreManagementBinding(),

    ),
    GetPage(
        name: AppRoutes.tyreMaster,
        page: () => const TyreMasterScreen(),
        binding: TyreMasterBinding(),
    ),
    GetPage(
      name: AppRoutes.traceTyre,
      page: () => const TraceTyreScreen(),
      binding: TraceTyreBinding(),
    ),
    GetPage(
      name: AppRoutes.lastWorkItemComplete,
      page: () => const LastWorkItemCompleteScreen(),
      binding: LastWorkItemCompleteBinding(),
    ),
    GetPage(
      name: AppRoutes.tyreScrapRetreadClaim,
      page: () => const TyreScrapRetreadClaimScreen(),
      binding: TyreScrapRetreadClaimBinding(),
    ),
    GetPage(
      name: AppRoutes.tyreScrapRetreadClaimForm,
      page: () => const TyreScrapRetreadClaimFormScreen(),
      binding: TyreScrapRetreadClaimFormBinding(),
    ),
    GetPage(
      name: AppRoutes.gatePass,
      page: () => const GatePassScreen(),
      binding: GatePassBinding(),
    ),
    GetPage(
      name: AppRoutes.tracking,
      page: () => const TrackingScreen(),
      binding: TrackingBinding(),
    ),
    GetPage(
      name: AppRoutes.cnTracking,
      page: () => const CnTrackingScreen(),
      binding: CnTrackingBinding(),
    ),
    GetPage(
      name: AppRoutes.tripTracking,
      page: () => const TripTrackingScreen(),
      binding: TripTrackingBinding(),
    ),
    GetPage(
      name: AppRoutes.orderVisibility,
      page: () => const OrderVisibilityScreen(),
      binding: OrderVisibilityBinding(),
    ),
    GetPage(
      name: '/gps-data/tracking',
      page: () => const TrackingScreen(),
      binding: TrackingBinding(),
    ),
  ];
}
