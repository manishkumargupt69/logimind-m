import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/trip_management_model.dart';

class TripManagementRepository {
  final ApiService _apiService;

  TripManagementRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  static const Map<String, dynamic> _includeConfig = {
    'hubLoadings': true,
    'hubReceivings': true,
    'hubScanSessions': true,
    'bookingJobs': true,
    'branch': {
      'select': {
        'id': true,
        'branchName': true,
        'branchCode': true,
      }
    },
    'tripEvents': {
      'select': {
        'eventName': true,
        'eventDate': true,
      }
    },
    'routeSegment': {
      'include': {
        'operationEvents': {
          'include': {
            'podDocuments': true,
          }
        }
      }
    },
    'vehicleInfos': {
      'select': {
        'driverName': true,
        'driverCode': true,
        'vehicleNumber': true,
      }
    },
    'status': {
      'select': {
        'codeValue': true,
      }
    },
    'vehicleType': {
      'select': {
        'vehicleType': true,
        'capacity': true,
      }
    },
    'vendor': {
      'select': {
        'id': true,
        'name': true,
        'code': true,
      }
    },
    'vehicle': {
      'select': {
        'vehicleNumber': true,
      }
    },
    'driver': {
      'select': {
        'nameCode': true,
      }
    },
    'tripHandlers': {
      'include': {
        'bid': {
          'include': {
            'bidSuppliers': {
              'include': {
                'vendor': true,
                'bidSupplierResponses': true,
              }
            }
          }
        },
        'details': {
          'include': {
            'role': {
              'select': {
                'id': true,
                'roleName': true,
              }
            },
            'handlerInfo': {
              'select': {
                'employeeName': true,
                'empCode': true,
                'employeeContact': true,
                'vendorEmployeeId': true,
                'employeeId': true,
              }
            }
          }
        }
      }
    },
    'tripEquipments': {
      'include': {
        'bid': {
          'include': {
            'bidSuppliers': {
              'include': {
                'vendor': true,
                'bidSupplierResponses': true,
              }
            }
          }
        },
        'details': {
          'include': {
            'equipment': {
              'select': {
                'id': true,
                'itemId': true,
                'nameCode': true,
              }
            },
            'equipmentInfo': {
              'select': {
                'operatorName': true,
                'operatorContact': true,
                'equipmentSrNo': true,
              }
            }
          }
        }
      }
    },
    'bid': {
      'where': {
        'tripHandler': null,
        'tripEquipment': null,
      },
      'include': {
        'bidSuppliers': {
          'include': {
            'vendor': true,
            'bidSupplierResponses': true,
          }
        }
      }
    },
    'tripSheet': {
      'include': {
        'vehicle': {
          'select': {
            'id': true,
            'vehicleNumber': true,
          }
        },
        'driver': {
          'select': {
            'id': true,
            'nameCode': true,
          }
        }
      }
    }
  };

  /// Searches trips using the exact backend payload configuration
  Future<TripManagementSearchResponse> searchTrips({
    required int page,
    required int limit,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    Map<String, dynamic>? filters,
  }) async {
    final Map<String, dynamic> body = {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      if (filters != null && filters.isNotEmpty) 'filters': filters,
      'include': _includeConfig,
    };

    debugPrint("Trip Management API URL: ${Endpoints.searchTrip()}");
    debugPrint("Trip Management Payload: $body");

    final response = await _apiService.postJson(
      Endpoints.searchTrip(),
      body,
    );

    return TripManagementSearchResponse.fromJson(
      Map<String, dynamic>.from(response ?? {}),
    );
  }
}
