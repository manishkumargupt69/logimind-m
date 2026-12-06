class AppRoutes {
  
  AppRoutes._();
  static const String dashboard = '/Dashboard';
  static const String home = '/home';
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String signup = '/signup';
  static const String auth = '/auth';
  static const String verification = '/verification';
  static const String languageTheme = '/language-theme';
  static const String forgetPassword = '/forget-password';
  static const String forgetMpin = '/forget-mpin';
  static const String newPassword = '/new-password';
  static const String newMpin = '/new-mpin';
  static const String support = '/support/supportTicket';
  static const String createTicket = '/create-ticket';
  static const String settings = '/settings';
  static const String defaultUom = '/settings/default-uom';
  static const String profile = '/profile';
  static const String faceVerification = '/face/faceVerification';
  static const String ticketAssigned = '/myActionable/ticketAssigned';
  static const String userMaster = '/user-master';
  static const String cnManagement = '/operations/orderManagement/cnManagement';
  static const String cnDetails = '/operations/consignment/details';

  static const String vendorTeam = '/procurement/vendorTeam';
  static const String vendorTeamNew = '/procurement/vendorTeam/new';
  static const String vendorEquipment = '/procurement/vendorEquipment';
  static const String vendorEquipmentNew = '/procurement/vendorEquipment/new';
  static const String bidPending = '/procurement/bidPending';
  static const String bidCompleted = '/procurement/bidCompleted';
  static const String vendorDashboard = '/dashboards/vendor-dashboard';

  // stock Transfer
  static const String generateStn = '/inventory/stockTransfer/generateStn';
  static const String stockTransferNew = '/inventory/stockTransfer/new';
  static const String stockTransferDispatched = '/inventory/stockTransfer/dispatchedStn';
  static const String stockTransferDisPatch = '/inventory/stockTransfer/dispatchStn';
  static const String stockTransferReceived = '/inventory/stockTransfer/receivedStn';
  static const String stockTransferReceive = '/inventory/stockTransfer/receiveStn';

  // In AppRoutes class
  static const String hubReceipt = '/hub/hubReceipt';
  static const String hubLoading = '/hub/hubLoading';
  static const String consignmentInventory = '/hub/consignmentInventory';
  static const String consolidation = '/hub/consolidation';
  static const String deConsolidation = '/hub/deConsolidation';
  static const String workflowLog = '/approve/already_approved';
  static const String pendingApproval = '/approve/pending_approve';
  static const String bookingRequest = '/operations/orderManagement/bookingRequest';
  static const String deps = '/order-management/deps';
  static const String depsForm = '/order-management/deps/deps-form';
  static const String depsDetail = '/order-management/deps/deps-detail';

  static const String emptyTrip = '/fleetOperation/emptyTrip';
  static const String emptyTripForm = '/fleet/empty-trip/form';
  static const String tripSheet = '/fleetOperation/tripSheet';
  static const String tripAdvanceRequest = '/fleetOperation/tripAdvance/tripAdvanceRequest';
  static const String tripSheetForm = '/fleetOperation/tripSheet/form';
  static const String tripPlanning = '/operations/planning/tripPlanning/tripPlanningScreen';
  static const String tripPlanningForm = '/trip-planning/form';
  static const String tripExecution = '/operations/execution/trip-execution';
  static const String tripManagement = '/operations/fleet-operations/trip-management';
  static const String tripSummary = '/trip-summary';
  static const String faceRegistration = '/face/faceRegistration';
  //orm
  static const String orm = '/fleetMaintenance/orm';
  static const String ormForm = '/fleet/orm/form';

  //JobSheet
  static const String jobSheet = '/fleetMaintenance/jobSheet';
  static const String tyreJobSheet = '/fleetMaintenance/tyreJobSheet';
  static const String tyreJobSheetForm = '/fleetMaintenance/tyreJobSheet/form';
  static const String jobSheetForm = '/jobsheet/form';
  static const String mechanicAssignment = '/fleetMaintenance/jobSheetManagement/mechanicAssignment';
  static const String mechanicWorkTransfer = '/fleetMaintenance/jobSheetManagement/mechanicWorkTransfer';
  static const String task = '/fleetMaintenance/jobSheetManagement/task';
  static const String materialIssue = '/fleetMaintenance/jobSheetManagement/materialIssue';
  static const String materialRequest = '/procurement/materialRequest';
  static const String tyreManagement = '/fleetMaintenance/tyreManagement';
  static const String tyreMaster = '/masterData/fleet-maintenance/tyre-master';
  static const String traceTyre='/fleetMaintenance/traceTyre';
  static const String tyreScrapRetreadClaim = '/fleet-maintenance/tyre-fleet-managment';
  static const String tyreScrapRetreadClaimForm = '/fleet-maintenance/tyre-fleet-managment/form';
  static const String gatePass = '/fleet-maintenance/tyre-fleet-managment/gate-pass';
  static const String lastWorkItemComplete = '/fleetMaintenance/jobSheetManagement/lastWorkItemComplete';

  static const String gsRn='/procurement/gsrn';
  static const String gsRnForm='/gsrn/form';

  static const String aiUtility='/systemUtilities/aiUtility';
  static const String onHandInventoryDetails='/inventory/onHandInventory/onHandInventoryDetails';

  //Ai Module
  static const String aiModule='/aiModule/chatBot';

  static const String resourceAllocation = '/operations/planning/tripPlanning/resourceAllocation';
  static const String bidResponse = '/operations/planning/tripPlanning/bidResponse';

  // Tracking / GPS Module
  static const String tracking = '/tracking';
  static const String cnTracking = '/visibility/cnTracking';
  static const String orderVisibility = '/visibility/orderVisibility';
  static const String tripTracking = '/visibility/trip-visibility';
}


