import 'package:transportation/core/constants/map_constants.dart';

class Endpoints {
  static String get olaMapsApiKey => MapConstants.olaMapsApiKey;
  static const Map<String, String> environments = {

    'Dev': 'https://dev.jivonex.com/api',
    'Staging': 'https://staging.jivonex.com/api',
    'Prod': 'https://app.jivonex.com/api',
  };

  static String baseUrl = environments['Dev']!;

  static String get authBase => '$baseUrl/auth';
  static String get ticketBase => '$baseUrl/ticket';
  static String get departmentBase => '$baseUrl/department';

  // Auth
  static Uri login() => Uri.parse('$authBase/login');
  static Uri logout() => Uri.parse('$authBase/logout');
  static Uri logoutSessionByToken() => Uri.parse('$authBase/logout-session-by-token');
  static Uri register() => Uri.parse('$baseUrl/user/add-user');
  static Uri searchUser() => Uri.parse('$baseUrl/user/search-user');
  static Uri updateUser(String id) =>
      Uri.parse('$baseUrl/user/update-user/$id');

  static Uri otpGenerate() => Uri.parse('$baseUrl/public/otpGenerate');
  static Uri loginOtpGenerate() =>
      Uri.parse('$baseUrl/public/loginOtpGenerate');
  static Uri verifyOtp() => Uri.parse('$baseUrl/public/verify-otp');
  static Uri forgotPassword() => Uri.parse('$baseUrl/public/forgot-password');
  static Uri forgotMpin() => Uri.parse('$baseUrl/public/forgot-mpin');
  //static Uri setMpin() => Uri.parse('$baseUrl/public/set-mpin');
  static Uri userSetMpin() => Uri.parse('$baseUrl/user/set-mpin');

  // Ticket
  static Uri addTicket() => Uri.parse('$ticketBase/add-ticket');
  // Local test backend — update IP to your machine's IP when testing on a physical device
  // Run: ifconfig | grep "inet " to find your IP
  // Start backend with: PROXY_TO=dev node app.js  (logs + forwards to real dev backend)
  static const String _localTestIp =
      '192.168.2.14'; // ← replace with your machine IP
  static Uri testUpload() =>
      Uri.parse('http://$_localTestIp:3000/api/test-upload');
  static Uri searchTicket() => Uri.parse('$ticketBase/search-ticket');
  static Uri ticketDetails(String id) =>
      Uri.parse('$ticketBase/details-ticket/$id');
  static Uri deleteTicket() => Uri.parse('$ticketBase/delete-ticket');
  static Uri ticketChat(String id) =>
      Uri.parse('$ticketBase/ticket-chat/$id');
  static Uri updateTicket(String id) =>
      Uri.parse('$ticketBase/update-ticket/$id');
  // static Uri ticketStatusCount() => Uri.parse('$baseUrl/ticket/status-count');
  static Uri searchUserList() => Uri.parse('$baseUrl/user/search-user');

  // Department
  static Uri searchDepartment() =>
      Uri.parse('$departmentBase/search-department');

  // Process
  static Uri searchProcess() => Uri.parse('$baseUrl/process/search-process');
  static Uri searchProcessLevel() => Uri.parse('$baseUrl/processLevel/search-processLevel');

  // Sub-Process
  static Uri searchSubProcess() =>
      Uri.parse('$baseUrl/sub-Process/search-sub-Process');

  // Problem Type
  static Uri searchProblemType() =>
      Uri.parse('$baseUrl/problemType/search-problemType');

  // General Code (App Environment)
  static Uri searchGeneralCode() =>
      Uri.parse('$baseUrl/quick/search-generalCode');

  // Application
  static Uri searchApplication() =>
      Uri.parse('$baseUrl/applicationMaster/search-applicationMaster');

  // Contract
  static Uri searchContract() => Uri.parse('$baseUrl/contract/search-contract');

  // Ship Point
  static Uri searchShipPoint() =>
      Uri.parse('$baseUrl/shipPoint/search-shipPoint');

  // Service
  static Uri searchJob() => Uri.parse('$baseUrl/job/search-job');
  static Uri searchCountry() => Uri.parse('$baseUrl/country/search-country');
  static Uri searchService() => Uri.parse('$baseUrl/service/search-service');
  static Uri searchServiceNetwork() => Uri.parse('$baseUrl/serviceNetwork/search-serviceNetwork');

  // Instruction
  static Uri searchInstruction() =>
      Uri.parse('$baseUrl/instruction/search-instruction');

  // Document Type
  static Uri searchDocumentType() =>
      Uri.parse('$baseUrl/documentType/search-documentType');

  // UOM
  static Uri searchUom() => Uri.parse('$baseUrl/uom/search-uom');

  // GHU
  static Uri searchGhu() => Uri.parse('$baseUrl/GHU/search-GHU');

  // Material
  static Uri searchMaterial() => Uri.parse('$baseUrl/material/search-material');

  // Vehicle Type
  static Uri searchVehicleType() =>
      Uri.parse('$baseUrl/vehicleType/search-vehicleType');

  // GC
  static Uri addGc() => Uri.parse('$baseUrl/gc/add-gc');
  static Uri searchGc() => Uri.parse('$baseUrl/gc/search-gc');
  static Uri detailsGc(String id) => Uri.parse('$baseUrl/gc/details-gc/$id');
  static Uri updateGc(String id) => Uri.parse('$baseUrl/gc/update-gc/$id');
  static Uri confirmGc(String id) => Uri.parse('$baseUrl/gc/confirm/$id');
  static Uri checkPrePrinted() => Uri.parse('$baseUrl/gc/check-pre-printed');

  // CN Tracking
  static Uri searchCnTracking() =>
      Uri.parse('$baseUrl/cnTracking/search-cnTracking');

  // Trip Tracking
  static Uri searchTripTracking() =>
      Uri.parse('$baseUrl/tripTracking/search-tripTracking');

  // Booking
  static Uri searchBooking() => Uri.parse('$baseUrl/booking/search-booking');
  static Uri detailsBooking(String id) =>
      Uri.parse('$baseUrl/booking/details-booking/$id');
  static Uri getContractRate() => Uri.parse('$baseUrl/booking/contract-rate');

  // Order Tracking
  static Uri searchOrderTracking() =>
      Uri.parse('$baseUrl/orderTracking/search-orderTracking');

  // New Endpoints for SignUp
  static Uri searchState() => Uri.parse('$baseUrl/state/search-state');
  static Uri searchStatusHandler() =>
      Uri.parse('$baseUrl/statusHandler/search-status-handler');
  static Uri searchCity() => Uri.parse('$baseUrl/city/search-city');
  static Uri searchPostalCode() =>
      Uri.parse('$baseUrl/postalCode/search-postalCode');
  static Uri searchCompany() => Uri.parse('$baseUrl/company/search-company');
  static Uri searchBranch() => Uri.parse('$baseUrl/location/search-location');
  static Uri searchRole() => Uri.parse('$baseUrl/role/search-role');
  static Uri searchVendor() => Uri.parse('$baseUrl/vendor/search-vendor');
  static Uri searchCustomer() => Uri.parse('$baseUrl/customer/search-customer');
  static Uri searchBillingParty() => Uri.parse('$baseUrl/billingParty/search-billingParty');
  static Uri searchDriver() =>
      Uri.parse('$baseUrl/driverMaster/search-driverMaster');
  static Uri searchEmployee() => Uri.parse('$baseUrl/employee/search-employee');
  static Uri searchVendorTeam() =>
      Uri.parse('$baseUrl/vendorTeam/search-vendorTeam');
  static Uri addVendorTeam() => Uri.parse('$baseUrl/vendorTeam/add-vendorTeam');
  static Uri updateVendorTeam(String id) =>
      Uri.parse('$baseUrl/vendorTeam/update-vendorTeam/$id');
  static Uri extractTyreNumber() =>
      Uri.parse('$baseUrl/ai/extract-tyre-number');
  static Uri detectPersonWithLogoAndUniform() =>
      Uri.parse('$baseUrl/ai/detect-person-with-logo-and-uniform');
  static Uri extractContainerNumber() =>
      Uri.parse('$baseUrl/ai/extract-container-number');
  static Uri extractGcDetails() =>
      Uri.parse('$baseUrl/ai/extract-gc-details');
  static Uri extractContractClauses() =>
      Uri.parse('$baseUrl/ai/extract-contract-clauses');
  static Uri recognizeLicensePlate() =>
      Uri.parse('$baseUrl/ai/recognize-license-plate');
  static Uri validateNumberPlateWithHumanDetect() =>
      Uri.parse('$baseUrl/ai/loading_truck_with_vehicle_plate');
  static Uri classifyDocument() => Uri.parse('$baseUrl/ai/classify-document');
  static Uri classifyDocumentExtract() =>
      Uri.parse('$baseUrl/ai/document-classification/extract');
  static Uri searchAiDocumentType() =>
      Uri.parse('$baseUrl/aiDocumentType/search-documentType');
  static Uri searchAiDocumentSubType() =>
      Uri.parse('$baseUrl/aiDocumentSubType/search-documentSubType');
  static Uri faceRegister() => Uri.parse('$baseUrl/face/register');
  static Uri faceVerify() => Uri.parse('$baseUrl/face/verify');
  static Uri faceReRegister() => Uri.parse('$baseUrl/face/re-register');

  static Uri checkDuplicateImage() =>
      Uri.parse('$baseUrl/ai/check-duplicate-image');

  // Profile
  static Uri changePassword() => Uri.parse('$baseUrl/user/change-password');
  static Uri changeMpin() => Uri.parse('$baseUrl/user/change-mpin');

  // Role
  static Uri switchRole() => Uri.parse('$authBase/switch-role');
  static Uri changeLanguage() => Uri.parse('$authBase/change-language');

  // Vendor Equipment Endpoints
  static Uri searchVendorEquipment() =>
      Uri.parse('$baseUrl/vendorEquipment/search-vendorEquipment');
  static Uri addVendorEquipment() =>
      Uri.parse('$baseUrl/vendorEquipment/add-vendorEquipment');
  static Uri updateVendorEquipment(String id) =>
      Uri.parse('$baseUrl/vendorEquipment/update-vendorEquipment/$id');

  // Equipment (for dropdown)
  static Uri searchItem() => Uri.parse('$baseUrl/item/search-item');

  // Procurement - Bids
  static Uri listBids() => Uri.parse('$baseUrl/bid/list-bids');
  static Uri bidDetails(String id) =>
      Uri.parse('$baseUrl/bid/details-bids/$id');
  static Uri updateSupplierResponse(String id) =>
      Uri.parse('$baseUrl/bid/update-supplier-response/$id');

  // Internal Stock Transfer
  static Uri searchStockTransfer() =>
      Uri.parse('$baseUrl/internalStockTransfer/search-internalStockTransfer');
  static Uri searchDispatchStockTransfer() =>
      Uri.parse('$baseUrl/internalStockTransfer/search-dispatch-internalStockTransfer');
  static Uri searchReceiveStockTransfer() =>
      Uri.parse('$baseUrl/internalStockTransfer/search-receive-internalStockTransfer');
  static Uri addStockTransfer() =>
      Uri.parse('$baseUrl/internalStockTransfer/add-internalStockTransfer');
  static Uri detailsStockTransfer(String id) => Uri.parse(
    '$baseUrl/internalStockTransfer/details-internalStockTransfer/$id',
  );
  static Uri detailsReceiveStockTransfer(String id) => Uri.parse(
    '$baseUrl/internalStockTransfer/details-receive-internalStockTransfer/$id',
  );
  static Uri updateStockTransfer(String id) => Uri.parse(
    '$baseUrl/internalStockTransfer/update-internalStockTransfer/$id',
  );
  static Uri dispatchStockTransfer(String id) => Uri.parse(
    '$baseUrl/internalStockTransfer/dispatch-internalStockTransfer/$id',
  );
  static Uri receiveStockTransfer(String id) => Uri.parse(
    '$baseUrl/internalStockTransfer/receive-internalStockTransfer/$id',
  );
  static Uri searchOnHandInventory() =>
      Uri.parse('$baseUrl/onHandInventory/search-OnHandInventory');
  static Uri detailsOnHandInventory(String id) =>
      Uri.parse('$baseUrl/onHandInventory/details-OnHandInventory/$id');

  // Lookup dropdowns for STN form
  static Uri searchItemGroup() =>
      Uri.parse('$baseUrl/itemGroup/search-itemGroup');
  static Uri searchItemSubGroup() =>
      Uri.parse('$baseUrl/itemSubGroup/search-itemSubGroup');
  static Uri searchStore() => Uri.parse('$baseUrl/store/search-store');

  // Hub Receipt Endpoints
  static Uri searchLocation() => Uri.parse('$baseUrl/location/search-location');
  static Uri searchTrip() => Uri.parse('$baseUrl/trip/search-trip');
  static Uri fetchJobs() => Uri.parse('$baseUrl/trip/fetch-jobs');
  static Uri searchEligibleItems() =>
      Uri.parse('$baseUrl/internalStockTransfer/search-eligible-items');
  static Uri receiveItems() =>
      Uri.parse('$baseUrl/internalStockTransfer/receive-items');
  static Uri markItemDamage() =>
      Uri.parse('$baseUrl/internalStockTransfer/mark-damage');
  static Uri removeScannedItem() =>
      Uri.parse('$baseUrl/internalStockTransfer/remove-scanned-item');
  static Uri submitHubReceipt() =>
      Uri.parse('$baseUrl/internalStockTransfer/submit-receipt');
  static Uri hubReceiptTripGcs() => Uri.parse('$baseUrl/hubReceipt/trip-gcs');
  static Uri hubReceiptReceipt() => Uri.parse('$baseUrl/hubReceipt/receipt');
  static Uri hubCnInvDamage() => Uri.parse('$baseUrl/hubCNInv/damage');
  static Uri hubCnInvScan() => Uri.parse('$baseUrl/hubCNInv/scan');
  static Uri searchHubCnInv() => Uri.parse('$baseUrl/hubCNInv/search-HubCNInv');
  static Uri hubLoadingLoading() => Uri.parse('$baseUrl/hubLoading/loading');

  // Hub Freight Consolidate Endpoints
  static Uri hubFreightConsolidateBranchGcs() =>
      Uri.parse('$baseUrl/hubFreightConsolidate/branch-gcs');
  static Uri hubFreightConsolidateSave() =>
      Uri.parse('$baseUrl/hubFreightConsolidate/consolidate');
  static Uri hubFreightDeconsolidate() =>
      Uri.parse('$baseUrl/hubFreightConsolidate/deconsolidate');
  static Uri searchFc() =>
      Uri.parse('$baseUrl/hubFreightConsolidate/search-fc');
  static Uri detailsFc(String id) =>
      Uri.parse('$baseUrl/hubFreightConsolidate/details-fc/$id');

  static Uri searchArticle() => Uri.parse('$baseUrl/article/search-article');

  // Push Notifications
  static Uri searchPushNotification() =>
      Uri.parse('$baseUrl/pushNotification/search-push');
  static Uri countPushNotification() =>
      Uri.parse('$baseUrl/pushNotification/count-push');
  static Uri markReadPushNotification() =>
      Uri.parse('$baseUrl/pushNotification/mark-read');

  // Live Tracking Endpoint
  static Uri liveTracking() => Uri.parse('$baseUrl/tracking/live');
  static Uri playbackDetail() => Uri.parse('$baseUrl/tracking/playback-detail');
  static Uri playback() => Uri.parse('$baseUrl/tracking/playback');
  static Uri searchApproval() => Uri.parse('$baseUrl/approval/search-approval');
  static Uri approveApproval(String id) => Uri.parse('$baseUrl/approval/approve/$id');
  static Uri rejectApproval(String id) => Uri.parse('$baseUrl/approval/reject/$id');
  static Uri addBooking() => Uri.parse('$baseUrl/booking/add-booking');
  static Uri updateBooking(String id) => Uri.parse('$baseUrl/booking/update-booking/$id');


  //Mayanks - 09-06
  static Uri detailsTrip(String id) => Uri.parse('$baseUrl/trip/details-trip/$id');
  static Uri editTrip(String id) => Uri.parse('$baseUrl/trip/edit-trip/$id');
  static Uri releaseTrip(String id) => Uri.parse('$baseUrl/trip/release-trip/$id');
  static Uri allocateResource(String id) => Uri.parse('$baseUrl/trip/allocate-resource/$id');
  static Uri searchTransport() => Uri.parse('$baseUrl/transportRoute/search-transport');
  static Uri searchTransportMode() => Uri.parse('$baseUrl/transportMode/search-transportMode');
  static Uri searchBookingJob() => Uri.parse('$baseUrl/bookingJob/search-bookingJob');
  static Uri allocateTrip() => Uri.parse('$baseUrl/bookingJob/allocateTrip');
  static Uri updateTrip(String id) => Uri.parse('$baseUrl/bookingJob/updateTrip/$id');

  // Empty Trip (Fleet Operations)
  static Uri allocateEmptyTrip() => Uri.parse('$baseUrl/trip/allocateTrip');
  static Uri updateEmptyTrip(String id) => Uri.parse('$baseUrl/trip/edit-trip/$id');
  static Uri cancelEmptyTrip(String id) => Uri.parse('$baseUrl/trip/cancel-trip/$id');
  static Uri releaseEmptyTrip(String id) => Uri.parse('$baseUrl/trip/release-trip/$id');
  static Uri setTripStartDate(String id) => Uri.parse('$baseUrl/trip/start-date/$id');
  static Uri setTripEndDate(String id) => Uri.parse('$baseUrl/trip/end-date/$id');
  static Uri detailsEmptyTrip(String id) => Uri.parse('$baseUrl/trip/details-empty-trip/$id');
  static Uri tripRouteSegment() => Uri.parse('$baseUrl/trip/route-segment');
  static Uri depsByCn(String cnId) => Uri.parse('$baseUrl/deps/by-cn/$cnId');
  static Uri searchDeps() => Uri.parse('$baseUrl/deps/search-deps');
  static Uri addDeps() => Uri.parse('$baseUrl/deps/add-deps');
  static Uri detailsDeps(String id) => Uri.parse('$baseUrl/deps/details-deps/$id');
  static Uri updateDeps(String id) => Uri.parse('$baseUrl/deps/update-deps/$id');
  static Uri saveInvestigation(String id) => Uri.parse('$baseUrl/deps/save-investigation/$id');
  static Uri gcPodStatus(String id) => Uri.parse('$baseUrl/gc/pod-status/$id');
  static Uri saveCnPod() => Uri.parse('$baseUrl/cn/save-pod');

  // Bid Summary
  static Uri bidSummary(String tripId) => Uri.parse('$baseUrl/bid/bid-summary/$tripId');
  static Uri selectSupplier(String tripId) => Uri.parse('$baseUrl/bid/select-supplier/$tripId');
  static Uri bidStatusCount() => Uri.parse('$baseUrl/bid/status-count');
  static Uri searchVehicle() => Uri.parse('$baseUrl/vehicle/search-vehicle');
  static Uri searchVehicleDailyKilometer() => Uri.parse('$baseUrl/vehicleDailyKilometer/search-vehicleDailyKilometer');
  static Uri vehicleDetails(String id) => Uri.parse('$baseUrl/vehicle/details-vehicle/$id');
  static Uri searchTripSheet() => Uri.parse('$baseUrl/tripSheet/search-tripSheet');
  static Uri addTripSheet() => Uri.parse('$baseUrl/tripSheet/add-tripSheet');
  static Uri detailsTripSheet(String id) => Uri.parse('$baseUrl/tripSheet/details-tripSheet/$id');
  static Uri updateTripSheet(String id) => Uri.parse('$baseUrl/tripSheet/update-tripSheet/$id');

  // Transhipment
  static Uri tripTranshipment() => Uri.parse('$baseUrl/trip/transhipment');
  static Uri addTranshipment() => Uri.parse('$baseUrl/transhipment/add-transhipment');

  // Trip Events
  static Uri searchEvent() => Uri.parse('$baseUrl/event/search-event');
  static Uri searchSubEvent() => Uri.parse('$baseUrl/subEvent/search-subEvent');
  static Uri addTripEvent() => Uri.parse('$baseUrl/trip/add-tripEvent');

  static Uri detailsApproval(String id) => Uri.parse('$baseUrl/approval/details-approval/$id');

  //Orm
  static Uri searchOnRoadMaintenance() => Uri.parse('$baseUrl/onRoadMaintenance/search-onRoadMaintenance');
  // ORM CRUD endpoints
  static Uri detailsOnRoadMaintenance(String id) => Uri.parse('$baseUrl/onRoadMaintenance/details-onRoadMaintenance/$id');
  static Uri addOnRoadMaintenance() => Uri.parse('$baseUrl/onRoadMaintenance/add-onRoadMaintenance');
  static Uri updateOnRoadMaintenance(String id) => Uri.parse('$baseUrl/onRoadMaintenance/update-onRoadMaintenance/$id');
  static Uri completeOnRoadMaintenance(String id) => Uri.parse('$baseUrl/onRoadMaintenance/complete-onRoadMaintenance/$id');
  static Uri searchItemWorkSubGroup() => Uri.parse('$baseUrl/itemWorkSubGroup/search-itemWorkSubGroup');
  static Uri getLocation() => Uri.parse('$baseUrl/quick/getLocation');
  static Uri ormRemarkHistory(String id) => Uri.parse('$baseUrl/onRoadMaintenance/remark-history/$id');
  static Uri ormUpdateRemark(String id) => Uri.parse('$baseUrl/onRoadMaintenance/update-remark/$id');

  //Job Sheet
  static Uri searchJobSheet() => Uri.parse('$baseUrl/jobSheet/search-jobSheet');
  static Uri addJobSheet() => Uri.parse('$baseUrl/jobSheet/add-jobSheet');
  static Uri detailsJobSheet(String id) => Uri.parse('$baseUrl/jobSheet/details-jobSheet/$id');
  static Uri updateJobSheet(String id) => Uri.parse('$baseUrl/jobSheet/update-jobSheet/$id');
  static Uri searchWorkItems() => Uri.parse('$baseUrl/jobSheet/search-work-items');

  static Uri detailsMaterialRequest(String id) => Uri.parse('$baseUrl/materialRequest/details-mr/$id');
  static Uri searchMaterialRequest() => Uri.parse('$baseUrl/materialRequest/search-mr');
  static Uri addMaterialRequest() => Uri.parse('$baseUrl/materialRequest/add-mr');
  static Uri updateMaterialRequest(String id) => Uri.parse('$baseUrl/materialRequest/update-mr/$id');
  static Uri issueMrMaterial() => Uri.parse('$baseUrl/materialRequest/issue-mr-material');
  static Uri consumeMrMaterial() => Uri.parse('$baseUrl/materialRequest/consume-mr-material');
  static Uri returnMrMaterial() => Uri.parse('$baseUrl/materialRequest/return-mr-material');
  static Uri listJobSheetWorkItems() => Uri.parse('$baseUrl/jobSheetWorkItems/SearchList');
  static Uri jobSheetByWorkItem() => Uri.parse('$baseUrl/jobSheetWorkItems/detailList');
  static Uri searchMechanic() => Uri.parse('$baseUrl/mechanicMaster/search-mechanicMaster');
  static Uri assignMechanic() => Uri.parse('$baseUrl/jobSheetWorkItems/assign-mechanic');
  static Uri searchMechanicJobSheets() => Uri.parse('$baseUrl/jobSheetMechanics/search-jobsheets');
  static Uri searchAssignedMechanics() => Uri.parse('$baseUrl/jobSheetWorkItems/search-assignedMechanics');
  static Uri reassignMechanic() => Uri.parse('$baseUrl/jobSheetWorkItems/reassign-mechanic');
  static Uri startMechanicTask(String id) => Uri.parse('$baseUrl/jobSheetMechanics/start/$id');
  static Uri endMechanicTask(String id) => Uri.parse('$baseUrl/jobSheetMechanics/end/$id');
  static Uri holdMechanicTask(String id) => Uri.parse('$baseUrl/jobSheetMechanics/hold/$id');
  static Uri resumeMechanicTask(String id) => Uri.parse('$baseUrl/jobSheetMechanics/resume/$id');
  static Uri addMechanic()=>Uri.parse('$baseUrl//jobSheetWorkItems/add-mechanic');
  static Uri mechanicTasks() => Uri.parse('$baseUrl/jobSheetWorkItems/mechanic-tasks');
  static Uri bulkReassignMechanic() => Uri.parse('$baseUrl/jobSheetWorkItems/bulk-reassign-mechanic');

  // Material Issue
  static Uri searchMaterialAgainstJobSheet() => Uri.parse('$baseUrl/materialAgainstJobsheet/search-material-against-jobSheet');
  static Uri issueMaterial() => Uri.parse('$baseUrl/materialAgainstJobsheet/issue-material');
  static Uri consumeMaterial() => Uri.parse('$baseUrl/jobSheet/consume-material');
  static Uri returnMaterial() => Uri.parse('$baseUrl/materialAgainstJobsheet/return-material');

  //gsRn
  static Uri searchgsRn()=>Uri.parse('$baseUrl/gsrn/search-gsrn');
  static Uri addgsRn()=>Uri.parse('$baseUrl/gsrn/add-gsrn');
  static Uri detailsgsRn(String id)=>Uri.parse('$baseUrl/gsrn/details-gsrn/$id');
  static Uri updategsRn(String id)=>Uri.parse('$baseUrl/gsrn/update-gsrn/$id');
  static Uri searchPo()=>Uri.parse('$baseUrl/po/search-po');

// Tyre Management
  static Uri searchTyreMaster() => Uri.parse('$baseUrl/tyreMaster/search-tyreMaster');
  static Uri detailsTyreMaster(String id) => Uri.parse('$baseUrl/tyreMaster/details-tyreMaster/$id');
  static Uri searchTyreModelConfigure() => Uri.parse('$baseUrl/tyreModelConfigure/search-tyreModelConfigure');
  static Uri receiptFromVehicle() => Uri.parse('$baseUrl/tyreMaster/receipt-from-vehicle');
  static Uri issueToVehicle() => Uri.parse('$baseUrl/tyreMaster/issue-to-vehicle');
  static Uri updateTyreStockStatus(String id) => Uri.parse('$baseUrl/tyreMaster/update-stock-status/$id');
  static Uri searchTyreJobSheet() => Uri.parse('$baseUrl/tyreJobSheet/search-tyreJobSheet');
  static Uri detailsTyreJobSheet(String id) => Uri.parse('$baseUrl/tyreJobSheet/details-tyreJobSheet/$id');
  static Uri updateTyreJobSheet(String id) => Uri.parse('$baseUrl/tyreJobSheet/update-tyreJobSheet/$id');
  static Uri updateTyreReading() => Uri.parse('$baseUrl/tyreJobSheet/update-tyre-reading');

// Repair Order
  static Uri searchRepairOrder() => Uri.parse('$baseUrl/repairOrder/search-repair-order');
  static Uri detailsRepairOrder(String id) => Uri.parse('$baseUrl/repairOrder/details-repair-order/$id');

// ChatBot
  static Uri chatBotHistory() => Uri.parse('$baseUrl/chatBot/search-chat-session');
  static Uri chatStream() => Uri.parse('$baseUrl/chatBot/ai-chat-stream');
  static Uri chatBotDetails(String id) => Uri.parse('$baseUrl/chatBot/details-chat-session/$id');

// Inventory Status
  static Uri inventoryStatus() => Uri.parse('$baseUrl/inventoryStatus/search-inventoryStatus');

// Stock Status
  static Uri stockStatus() => Uri.parse('$baseUrl/stockStatus/search-stockStatus');

  // Tyre Scrap-Retread-Claim Order
  static Uri searchOrderTyre() => Uri.parse('$baseUrl/tyreOrderTransaction/search-orderTyre');
  static Uri createTyreOrder() => Uri.parse('$baseUrl/tyreOrderTransaction/create-tyre-order');
  static Uri addOrderTyre() => Uri.parse('$baseUrl/tyreOrderTransaction/create-tyre-order');
  static Uri updateTyreOrder(String id) => Uri.parse('$baseUrl/tyreOrderTransaction/update-tyre-order/$id');
  static Uri updateOrderTyre(String id) => Uri.parse('$baseUrl/tyreOrderTransaction/update-tyre-order/$id');
  static Uri detailsOrderTyre(String id) => Uri.parse('$baseUrl/tyreOrderTransaction/details-orderTyre/$id');
  static Uri closeTyreOrder(String id) => Uri.parse('$baseUrl/tyreOrderTransaction/close-tyre-order/$id');

  // Gate Pass
  static Uri searchGatePass() => Uri.parse('$baseUrl/gatePass/search-gatepass');

  // Vehicle Tool
  static Uri activeToolsByVehicle() => Uri.parse('$baseUrl/vehicleTool/active-tools-by-vehicle');
  static Uri verifyTools() => Uri.parse('$baseUrl/vehicleTool/verify-tools');
  static Uri searchBayMaster() => Uri.parse('$baseUrl/bayMaster/search-bayMaster');
}
