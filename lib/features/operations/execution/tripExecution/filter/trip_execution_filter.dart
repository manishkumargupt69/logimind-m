class TripExecutionFilter {
  TripExecutionFilter._();

  /// Default relational include map for Trip Execution search
  static const Map<String, dynamic> defaultInclude = {
    'tripEvents': true,
    'status': {
      'select': {'codeValue': true},
    },
    'vehicleType': {
      'select': {'vehicleType': true, 'capacity': true},
    },
    'vendor': {
      'select': {'id': true, 'name': true, 'code': true},
    },
    'vehicle': {
      'select': {'vehicleNumber': true},
    },
    'driver': {
      'select': {'nameCode': true},
    },
    'branch': {
      'select': {'id': true, 'branchName': true, 'branchCode': true},
    },
    'tripHandlers': {
      'include': {
        'bid': {
          'include': {
            'bidSuppliers': {
              'include': {'vendor': true, 'bidSupplierResponses': true},
            },
          },
        },
        'details': {
          'include': {
            'role': {
              'select': {'id': true, 'roleName': true},
            },
            'handlerInfo': {
              'select': {
                'employeeName': true,
                'empCode': true,
                'employeeContact': true,
                'vendorEmployeeId': true,
                'employeeId': true,
              },
            },
          },
        },
      },
    },
    'tripEquipments': {
      'include': {
        'bid': {
          'include': {
            'bidSuppliers': {
              'include': {'vendor': true, 'bidSupplierResponses': true},
            },
          },
        },
        'details': {
          'include': {
            'equipment': {
              'select': {'id': true, 'itemId': true, 'nameCode': true},
            },
            'equipmentInfo': {
              'select': {
                'operatorName': true,
                'operatorContact': true,
                'equipmentSrNo': true,
              },
            },
          },
        },
      },
    },
    'bid': {
      'where': {'tripHandler': null, 'tripEquipment': null},
      'include': {
        'bidSuppliers': {
          'include': {'vendor': true, 'bidSupplierResponses': true},
        },
      },
    },
    'tripSheet': {
      'include': {
        'vehicle': {
          'select': {'id': true, 'vehicleNumber': true},
        },
        'driver': {
          'select': {'id': true, 'nameCode': true},
        },
      },
    },
  };

  /// Builds the search payload for the `/trip/search-trip` endpoint.
  static Map<String, dynamic> buildFetchPayload({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    required String selectedStatusTab,
    required bool showCancelled,
    Map<String, dynamic>? activeFilters,
  }) {
    final filters = <String, dynamic>{
      'isCancelled': showCancelled,
    };

    // Status filter based on tab selection
    if (selectedStatusTab == 'Started') {
      filters['status'] = {
        'codeValue': 'Started',
      };
    } else if (selectedStatusTab == 'Released') {
      filters['status'] = {
        'codeValue': 'Released',
      };
    } else {
      filters['status'] = {
        'codeValue': {
          'in': ['Started', 'Released'],
        },
      };
    }

    // Add dynamic filters selected by user
    if (activeFilters != null && activeFilters.isNotEmpty) {
      filters.addAll(activeFilters);
    }

    return <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      'filters': filters,
      'include': defaultInclude,
    };
  }
}
