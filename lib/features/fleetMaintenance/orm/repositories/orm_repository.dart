import 'dart:convert';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/orm_models.dart';

class OrmRepository {
  final ApiService _apiService = Get.find<ApiService>();

  // ---------------------------------------------------------------------------
  // Dropdown Payloads & Response Transformers (used by Form & Repository)
  // ---------------------------------------------------------------------------

  static const Map<String, dynamic> documentTypeDropdownPayload = {
    'sortBy': 'category',
    'sortOrder': 'asc',
    'filters': {
      'documentType': {
        'codeValue': {'equals': 'ORM'}
      }
    }
  };

  static const Map<String, dynamic> tripSheetVehicleDropdownPayload = {
    'sortOrder': 'asc',
    'sortBy': 'vehicle.vehicleNumber',
    'filters': {'toDate': null},
    'include': {
      'vehicle': {
        'select': {
          'currentGPSStatus': {
            'select': {'address': true}
          },
          'id': true,
          'vehicleNumber': true,
          'vehicleTypeId': true,
          'fleetTraffic': {
            'select': {
              'fleetSupervisor': {
                'select': {'nameCode': true}
              },
              'fleetTrafficName': true,
            }
          },
          'gpsLastLocation': true,
          'gpsLastLocationTime': true,
        }
      },
      'driver': {
        'select': {'nameCode': true, 'id': true, 'mobile': true}
      },
      'status': {
        'select': {'codeValue': true}
      },
      'trips': {
        'select': {
          'id': true,
          'endDate': true,
          'startDate': true,
          'tripNumber': true,
          'status': {
            'select': {'codeValue': true}
          }
        }
      }
    },
    'page': 1,
    'limit': 10,
  };

  static const Map<String, dynamic> directVehicleDropdownPayload = {
    'sortOrder': 'asc',
    'sortBy': 'vehicleNumber',
    'page': 1,
    'limit': 10,
    'select': {
      'vehicleNumber': true,
      'id': true,
      'currentDriverId': true,
      'currentDriverName': true,
      'currentDriverCode': true,
      'currentDriverMobile': true,
      'fleetTraffic': {
        'select': {'fleetTrafficName': true}
      },
      'fleetSupervisor': true,
      'gpsLastLocation': true,
    }
  };

  static const Map<String, dynamic> locationDropdownPayload = {
    'sortBy': 'nameCode',
    'sortOrder': 'asc',
    'select': {
      'nameCode': true,
      'id': true,
      'branchName': true,
    },
    'page': 1,
    'limit': 50,
  };

  static const Map<String, dynamic> stockStatusDropdownPayload = {
    'sortBy': 'status',
    'sortOrder': 'asc',
    'select': {
      'status': true,
      'id': true,
    },
    'page': 1,
    'limit': 50,
  };

  static const Map<String, dynamic> cityDropdownPayload = {
    'sortBy': 'name',
    'sortOrder': 'asc',
    'include': {
      'clientWiseCity': {
        'select': {
          'hub': {
            'select': {
              'id': true,
              'branchName': true,
              'branchCode': true,
              'nameCode': true,
            }
          }
        }
      }
    },
    'page': 1,
    'limit': 10,
  };

  static Map<String, dynamic> buildItemSubGroupPayload(String itemGroupId) => {
        'sortOrder': 'asc',
        'sortBy': 'nameCode',
        'filters': {
          'itemGroupId': itemGroupId.isNotEmpty
              ? itemGroupId
              : '23628e71-77af-4e5c-8973-4e3561df61f3',
        },
        'select': {
          'nameCode': true,
          'id': true,
        },
        'page': 1,
        'limit': 10,
      };

  static Map<String, dynamic> buildPartItemPayload(String subGroupId) => {
        'sortOrder': 'asc',
        'sortBy': 'nameCode',
        'select': {
          'id': true,
          'nameCode': true,
        },
        'filters': {
          'itemSubGroupId': subGroupId.isNotEmpty
              ? subGroupId
              : '2c25f644-5b9a-495d-9add-7517575ac590',
          'goodsService': {
            'codeValue': {
              'contains': 'Goods',
              'mode': 'insensitive',
            },
          },
        },
        'page': 1,
        'limit': 10,
      };

  static Map<String, dynamic> buildStoreDropdownPayload(String locationId) => {
        'sortBy': 'storeName',
        'sortOrder': 'asc',
        'filters': {
          if (locationId.isNotEmpty) 'locationId': locationId,
        },
        'select': {
          'storeName': true,
          'id': true,
        },
        'page': 1,
        'limit': 50,
      };

  static Map<String, dynamic> buildSupervisorPayload({
    required String branchId,
    required String roleName,
  }) =>
      {
        'sortBy': 'nameCode',
        'sortOrder': 'asc',
        'select': {
          'id': true,
          'name': true,
          'nameCode': true,
        },
        'filters': {
          'userCompany': {
            'some': {
              'userBranch': {
                'some': {
                  'branchId': branchId,
                }
              },
              if (roleName.isNotEmpty)
                'userRole': {
                  'some': {
                    'role': {'roleName': roleName}
                  }
                }
            }
          }
        },
        'page': 1,
        'limit': 10,
      };

  static List<Map<String, dynamic>> transformDocTypeResponse(dynamic response) {
    if (response is Map) {
      final dataObj = response['data'];
      final list =
          (dataObj is Map ? dataObj['data'] : response['data']) as List?;
      if (list != null && list.isNotEmpty) {
        final firstItem = list[0];
        final categories = firstItem['category'];
        List<dynamic> catList = [];
        if (categories is List) {
          catList = categories;
        } else if (categories is String) {
          final trimmed = categories.trim();
          if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
            try {
              catList = jsonDecode(trimmed) as List;
            } catch (_) {}
          } else {
            catList = trimmed
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();
          }
        }
        return catList
            .map<Map<String, dynamic>>((c) => {'codeValue': c.toString()})
            .toList();
      }
    }
    return [];
  }

  // ---------------------------------------------------------------------------
  // ORM List & Approval History
  // ---------------------------------------------------------------------------

  Future<OrmSearchResponse> searchOnRoadMaintenance({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    Map<String, dynamic>? filters,
  }) async {
    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      'select': {
        'id': true,
        'ormNumber': true,
        'ormDate': true,
        'tripsheetNo': true,
        'driverName': true,
        'maintenanceSupervisorName': true,
        'ormCreationDateTime': true,
        'ormPlace': true,
        'approxAmount': true,
        'approvedAmount': true,
        'paidByDriver': true,
        'paidToVendorId': true,
        'paidAmount': true,
        'isVendorRegister': true,
        'registeredVendor': true,
        'vendorName': true,
        'vendorAddress': true,
        'vendorPhone': true,
        'vendorContactNo': true,
        'vendorEmail': true,
        'createdBy': true,
        'createdAt': true,
        'driverComments': true,
        'fleetSupervisorRemarks': true,
        'maintenanceSupervisorRemarks': true,
        'verificationRemarks': true,
        'verifiedBy': true,
        'parts': {
          'select': {
            'itemGroup': {
              'select': {'nameCode': true, 'itemGroupName': true}
            },
            'itemSubGroup': {
              'select': {'itemSubGroupName': true, 'nameCode': true}
            },
            'item': {
              'select': {'nameCode': true, 'itemName': true}
            },
            'lineNo': true,
            'qty': true,
            'oldPartsReturnRequired': true,
            'stockStatus': {
              'select': {'nameCode': true}
            },
            'inventoryStatus': {
              'select': {'nameCode': true}
            }
          }
        },
        'status': {
          'select': {'codeValue': true}
        },
        'maintenanceSupervisor': {
          'select': {'nameCode': true}
        },
        'ormNature': {
          'select': {'codeValue': true}
        },
        'ormType': {
          'select': {'codeValue': true}
        },
        'vehicle': {
          'select': {
            'vehicleNumber': true,
            'ownershipType': true,
            'fleetTraffic': {
              'select': {
                'fleetSupervisor': {
                  'select': {'nameCode': true}
                }
              }
            }
          }
        },
        'workGroup': {
          'select': {'id': true, 'itemGroupName': true, 'nameCode': true}
        }
      },
      if (filters != null && filters.isNotEmpty) 'filters': filters,
    };

    final response = await _apiService.postJson(
      Endpoints.searchOnRoadMaintenance(),
      body,
    );

    return OrmSearchResponse.fromJson(
      Map<String, dynamic>.from(response ?? {}),
    );
  }

  Future<List<dynamic>> fetchApprovalHistory(String ormId) async {
    if (ormId.isEmpty) return [];
    final res = await _apiService.postJson(
      Endpoints.detailsOnRoadMaintenance(ormId),
      {
        'select': {'approvals': true}
      },
    );
    if (res is Map && res['status'] == 'success') {
      return res['data']?['data']?['approvals'] as List? ?? [];
    }
    return [];
  }

  // ---------------------------------------------------------------------------
  // ORM Remarks & Chat
  // ---------------------------------------------------------------------------

  Future<dynamic> fetchRemarkHistory(String ormId) {
    return _apiService.postJson(
      Endpoints.ormRemarkHistory(ormId),
      {},
    );
  }

  Future<dynamic> updateRemarkMultipart({
    required String ormId,
    required Map<String, String> fields,
    required List<MultipartFilePath> files,
  }) {
    return _apiService.putMultipartFromPaths(
      Endpoints.ormUpdateRemark(ormId),
      fields: fields,
      files: files,
    );
  }

  Future<dynamic> updateRemarkJson({
    required String ormId,
    required String remark,
  }) {
    return _apiService.putJson(
      Endpoints.ormUpdateRemark(ormId),
      {'remark': remark},
    );
  }

  // ---------------------------------------------------------------------------
  // ORM Form Lookups & Dependencies
  // ---------------------------------------------------------------------------

  Future<bool?> fetchTripSheetRequiredSetting() async {
    final res = await _apiService.postJson(
      Endpoints.searchProcessLevel(),
      {
        'page': 1,
        'limit': 1,
        'select': {
          'id': true,
          'parameterName': true,
          'parameterValue': true,
        },
        'filters': {'parameterName': 'ORM-TripSheet-Required'}
      },
    );
    if (res is Map && res['status'] == 'success') {
      final list = res['data']?['data'];
      if (list is List && list.isNotEmpty) {
        final paramVal = list.first['parameterValue']?.toString().trim();
        if (paramVal != null) {
          return paramVal.toLowerCase() != 'false';
        }
      }
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> fetchProcessLevels(
      List<String> parameterNames) async {
    final res = await _apiService.postJson(
      Endpoints.searchProcessLevel(),
      {
        'page': 1,
        'limit': 10,
        'sortBy': 'createdAt',
        'sortOrder': 'desc',
        'filters': {
          'parameterName': {'in': parameterNames}
        }
      },
    );
    return _extractDataList(res);
  }

  Future<String?> fetchItemGroupIdByName(String groupName) async {
    final res = await _apiService.postJson(
      Endpoints.searchItemGroup(),
      {
        'page': 1,
        'limit': 1,
        'sortBy': 'nameCode',
        'sortOrder': 'asc',
        'filters': {
          'nameCode': {'contains': groupName}
        }
      },
    );
    final list = _extractDataList(res);
    if (list.isNotEmpty) {
      return list.first['id']?.toString();
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> fetchVehicles() async {
    final res = await _apiService.postJson(
      Endpoints.searchTripSheet(),
      {
        'sortBy': 'vehicle.vehicleNumber',
        'sortOrder': 'asc',
        'filters': {'toDate': null},
        'include': {
          'vehicle': {
            'select': {
              'currentGPSStatus': true,
              'id': true,
              'vehicleNumber': true,
              'vehicleTypeId': true,
              'fleetTraffic': {
                'select': {
                  'fleetSupervisor': {
                    'select': {'nameCode': true}
                  },
                  'fleetTrafficName': true,
                }
              },
              'gpsLastLocation': true,
              'gpsLastLocationTime': true,
            },
          },
          'driver': {
            'select': {'nameCode': true, 'id': true, 'mobile': true},
          },
          'status': {
            'select': {'codeValue': true},
          },
          'trips': {
            'select': {
              'id': true,
              'tripNumber': true,
              'endDate': true,
              'startDate': true,
              'status': {
                'select': {'codeValue': true}
              }
            },
          },
        },
      },
    );
    return _extractDataList(res);
  }

  Future<List<Map<String, dynamic>>> fetchSupervisors({
    required String branchId,
    required String roleName,
  }) async {
    final payload = buildSupervisorPayload(
      branchId: branchId,
      roleName: roleName,
    );
    final res = await _apiService.postJson(Endpoints.searchUser(), payload);
    return _extractDataList(res);
  }

  Future<List<Map<String, dynamic>>> fetchGeneralCodes(String codeType) async {
    final res = await _apiService.postJson(
      Endpoints.searchGeneralCode(),
      {
        'page': 1,
        'limit': 100,
        'filters': {
          'codeType': {'equals': codeType}
        }
      },
    );
    return _extractDataList(res);
  }

  Future<List<Map<String, dynamic>>> fetchWorkGroups() async {
    final res = await _apiService.postJson(
      Endpoints.searchItemSubGroup(),
      {
        'sortOrder': 'asc',
        'sortBy': 'createdAt',
        'page': 1,
        'limit': 10,
        'select': {
          'id': true,
          'itemSubGroupName': true,
          'nameCode': true,
          'itemGroup': {
            'select': {'itemGroupName': true}
          }
        },
        'filters': {
          'itemGroup': {'itemGroupName': 'Fleet Maintenance'}
        }
      },
    );
    return _extractDataList(res);
  }

  Future<List<Map<String, dynamic>>> fetchWorkItemsForGroup(
      String workGroupId) async {
    final res = await _apiService.postJson(
      Endpoints.searchItem(),
      {
        'sortOrder': 'asc',
        'sortBy': 'nameCode',
        'page': 1,
        'limit': 10,
        'select': {
          'id': true,
          'nameCode': true,
          'itemId': true,
          'itemSubGroupId': true,
          'workSubGroupId': true,
          'item': true,
        },
        'filters': {
          'itemSubGroupId': workGroupId.isNotEmpty
              ? workGroupId
              : '18b3ba7d-e53e-46a2-84e0-c41f5574bb7f',
        },
      },
    );
    return _extractDataList(res);
  }

  Future<List<Map<String, dynamic>>> fetchCities() async {
    final res = await _apiService.postJson(
      Endpoints.searchCity(),
      {
        'sortBy': 'name',
        'sortOrder': 'asc',
        'include': {
          'clientWiseCity': {
            'select': {
              'hub': {
                'select': {
                  'id': true,
                  'branchName': true,
                  'branchCode': true,
                  'nameCode': true,
                }
              }
            }
          }
        }
      },
    );
    return _extractDataList(res);
  }

  Future<List<Map<String, dynamic>>> fetchDocTypes() async {
    final res = await _apiService.postJson(
      Endpoints.searchDocumentType(),
      documentTypeDropdownPayload,
    );
    if (res is Map && res['status'] == 'success') {
      final list = res['data']?['data'];
      if (list is List && list.isNotEmpty) {
        final transformed = transformDocTypeResponse(res);
        if (transformed.isNotEmpty) {
          return transformed
              .map<Map<String, dynamic>>((c) => {
                    'label': c['codeValue']?.toString() ?? '',
                    'value': c['codeValue']?.toString() ?? '',
                  })
              .toList();
        }
        return list
            .map<Map<String, dynamic>>((e) => {
                  'label': e['description']?.toString() ??
                      e['codeValue']?.toString() ??
                      '',
                  'value': e['documentTypeId']?.toString() ??
                      e['id']?.toString() ??
                      '',
                })
            .toList();
      }
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> fetchItemGroups() async {
    final res = await _apiService.postJson(
      Endpoints.searchItemGroup(),
      {
        'page': 1,
        'limit': 100,
        'sortBy': 'nameCode',
        'sortOrder': 'asc',
      },
    );
    if (res is Map && (res['status'] == 'success' || res['success'] == true)) {
      final list = res['data']?['data'];
      if (list is List) {
        return list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> fetchItemSubGroups(
      String itemGroupId) async {
    final res = await _apiService.postJson(
      Endpoints.searchItemSubGroup(),
      buildItemSubGroupPayload(itemGroupId),
    );
    return _extractDataList(res);
  }

  Future<List<Map<String, dynamic>>> fetchItemsBySubGroup(
      String itemSubGroupId) async {
    final res = await _apiService.postJson(
      Endpoints.searchItem(),
      buildPartItemPayload(itemSubGroupId),
    );
    return _extractDataList(res);
  }

  Future<List<Map<String, dynamic>>> fetchLocationSuggestions(
      String query) async {
    final uri = Uri.parse('${Endpoints.baseUrl}/public/getLocation');
    final res = await _apiService.postJson(uri, {'address': query});
    if (res is Map && res['status'] == 'success') {
      final data = res['data'];
      if (data is List) {
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      } else if (data is Map) {
        final nestedList = data['data'];
        if (nestedList is List) {
          return nestedList.map((e) => Map<String, dynamic>.from(e)).toList();
        }
        return [Map<String, dynamic>.from(data)];
      }
    }
    return [];
  }

  Future<num> fetchAvailableStock({
    required String itemId,
    required String locationId,
    required String storeId,
    required String stockStatusId,
    required String inventoryStatusId,
  }) async {
    final res = await _apiService.postJson(
      Endpoints.searchOnHandInventory(),
      {
        'filters': {
          'itemId': itemId,
          'locationId': locationId,
          'storeId': storeId,
          'stockStatusId': stockStatusId,
          'inventoryStatusId': inventoryStatusId,
        },
        'select': {
          'availableQty': true,
          'stockQty': true,
        },
        'page': 1,
        'limit': 1,
      },
    );
    final list = _extractDataList(res);
    if (list.isNotEmpty) {
      final rawQty = list.first['availableQty'] ?? list.first['stockQty'] ?? 0;
      if (rawQty is num) return rawQty;
      return num.tryParse(rawQty.toString()) ?? 0;
    }
    return 0;
  }

  Future<String?> fetchVendorNameById(String vendorId) async {
    if (vendorId.isEmpty) return null;
    final res = await _apiService.postJson(
      Endpoints.searchVendor(),
      {
        'page': 1,
        'limit': 1,
        'filters': {
          'id': {'equals': vendorId}
        }
      },
    );
    final list = _extractDataList(res);
    if (list.isNotEmpty) {
      return list.first['nameCode']?.toString() ??
          list.first['vendorName']?.toString() ??
          '';
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchOrmDetails(String id) async {
    final res = await _apiService.postJson(
      Endpoints.detailsOnRoadMaintenance(id),
      {
        'include': {
          'attachments': true,
          'parts': {
            'select': {
              'id': true,
              'qty': true,
              'sourceType': true,
              'locationId': true,
              'storeId': true,
              'stockStatusId': true,
              'inventoryStatusId': true,
              'availableQty': true,
              'issueQty': true,
              'unitRate': true,
              'taxableAmount': true,
              'gstPercentage': true,
              'gstAmount': true,
              'totalAmount': true,
              'oldPartsRequired': true,
              'oldPartsReturnRequired': true,
              'itemSubGroup': {
                'select': {'nameCode': true, 'id': true}
              },
              'itemGroup': {
                'select': {'nameCode': true, 'id': true}
              },
              'item': {
                'select': {'nameCode': true, 'id': true}
              },
              'location': {
                'select': {'nameCode': true, 'branchName': true, 'id': true}
              },
              'store': {
                'select': {'storeName': true, 'id': true}
              },
              'stockStatus': {
                'select': {'nameCode': true, 'status': true, 'id': true}
              },
              'inventoryStatus': {
                'select': {'nameCode': true, 'status': true, 'id': true}
              },
            }
          },
          'ormNature': {
            'select': {'codeValue': true}
          },
          'ormType': {
            'select': {'codeValue': true}
          },
          'vehicle': {
            'select': {
              'id': true,
              'vehicleNumber': true,
              'fleetTraffic': {
                'select': {
                  'fleetTrafficName': true,
                  'fleetSupervisor': true,
                  'email': true,
                },
              },
            },
          },
          'driver': {
            'select': {
              'id': true,
              'name': true,
              'code': true,
              'nameCode': true,
              'mobile': true
            }
          },
          'workGroup': {
            'select': {
              'id': true,
              'itemWorkSubGroup': {
                'select': {'id': true, 'codeValue': true, 'codeType': true}
              }
            }
          },
          'nearestCity': {
            'select': {
              'id': true,
              'name': true,
              'clientWiseCity': {
                'select': {
                  'hub': {
                    'select': {
                      'id': true,
                      'branchName': true,
                      'branchCode': true,
                      'nameCode': true
                    }
                  }
                }
              }
            }
          },
          'trip': {
            'select': {
              'id': true,
              'tripNumber': true,
              'status': {
                'select': {'codeValue': true}
              }
            }
          },
          'tripSheet': {
            'select': {
              'id': true,
              'tripSheetNumber': true,
              'status': {
                'select': {'codeValue': true}
              }
            }
          }
        }
      },
    );

    if (res is Map && res['status'] == 'success') {
      final data = res['data']?['data'] ?? res['data'];
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Create / Update / Delete Attachments
  // ---------------------------------------------------------------------------

  Future<dynamic> createOrm(Map<String, dynamic> payload) {
    return _apiService.postJson(
      Endpoints.addOnRoadMaintenance(),
      payload,
    );
  }

  Future<dynamic> createOrmMultipart({
    required Map<String, String> fields,
    required List<MultipartFilePath> files,
  }) {
    return _apiService.postMultipartFromPaths(
      Endpoints.addOnRoadMaintenance(),
      fields: fields,
      files: files,
    );
  }

  Future<dynamic> updateOrm(String id, Map<String, dynamic> payload) {
    return _apiService.putJson(
      Endpoints.updateOnRoadMaintenance(id),
      payload,
    );
  }

  Future<dynamic> completeOrm(String id) {
    return _apiService.putJson(
      Endpoints.completeOnRoadMaintenance(id),
      <String, dynamic>{},
    );
  }

  Future<dynamic> updateOrmMultipart({
    required String id,
    required Map<String, String> fields,
    required List<MultipartFilePath> files,
  }) {
    return _apiService.putMultipartFromPaths(
      Endpoints.updateOnRoadMaintenance(id),
      fields: fields,
      files: files,
    );
  }

  Future<dynamic> deleteAttachment(String fileId) {
    final uri = Uri.parse('${Endpoints.baseUrl}/document/delete/$fileId');
    return _apiService.putJson(uri, {'id': fileId});
  }

  Future<Uint8List> fetchRemoteFileBytes(String url) async {
    final response = await http.get(Uri.parse(url));
    return response.bodyBytes;
  }

  // ---------------------------------------------------------------------------
  // Private Helpers
  // ---------------------------------------------------------------------------

  List<Map<String, dynamic>> _extractDataList(dynamic res) {
    if (res is Map && res['status'] == 'success') {
      final list = res['data']?['data'];
      if (list is List) {
        return list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    }
    return [];
  }
}
