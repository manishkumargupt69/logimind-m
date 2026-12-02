class CNManagementFilter {
  static const Map<String, dynamic> fetchPrintLabelDetails = {
    "include": {
      "shipmentDetails": {
        "select": {
          "id": true,
          "ghuid": true,
          "ghuName": true,
          "ghuCode": true,
          "ghuDescription": true,
          "quantity": true,
          "weight": true,
          "totalWeight": true,
          "totalVolume": true,
          "totalDistance": true,
          "totalPackages": true,
          "weightUom": true,
          "volumeUom": true,
          "goodsValue": true,
          "hsnCode": true,
          "materialGroup": true,
          "dimensions": true,
          "isHazardous": true,
          "material": {
            "select": {
              "id": true,
              "materialName": true,
              "nameCode": true
            }
          },
          "materialId": true,
          "bookingRequestId": true,
          "gcId": true,
          "articleMasterId": true,
          "serials": true,
          "labelSerials": true
        }
      },
      "bookingBranch": {
        "select": {
          "branchName": true
        }
      },
      "servingBranch": {
        "select": {
          "branchName": true
        }
      },
      "deliveryBranch": {
        "select": {
          "branchName": true,
          "branchCode": true,
          "nameCode": true
        }
      },
      "customer": {
        "select": {
          "nameCode": true,
          "name": true
        }
      }
    }
  };

  static Map<String, dynamic> fetchGcDetails = {
    "include": {
      "billingParty": true,
      "Charge": {
        "include": {
          "includingCharge": {
            "include": {
              "chargeType": true
            }
          }
        }
      },
      "instructions": true,
      "shipmentDetails": {
        "select": {
          "id": true,
          "ghuid": true,
          "ghuName": true,
          "ghuCode": true,
          "ghuDescription": true,
          "ghuSrNo": true,
          "quantity": true,
          "weight": true,
          "totalWeight": true,
          "totalVolume": true,
          "totalDistance": true,
          "totalPackages": true,
          "weightUom": true,
          "volumeUom": true,
          "goodsValue": true,
          "hsnCode": true,
          "dimensions": true,
          "isHazardous": true,
          "materialId": true,
          "materialGroup": true,
          "labelSerials": true,
          "serialNo": true,
          "bookingRequestId": true,
          "gcId": true,
          "articleMasterId": true,
          "serials": true
        }
      },
      "vehicleType": {
        "select": {"vehicleType": true, "id": true},
      },
      "invoice": true,
      "bookingBranch": {
        "select": {
          "nameCode": true,
          "id": true,
          "city": {
            "select": {"name": true},
          },
        },
      },
      "servingBranch": {
        "select": {"nameCode": true, "id": true},
      },
      "deliveryBranch": {
        "select": {"nameCode": true, "id": true},
      },
      "customerContract": {
        "include": {"rateCharts": true, "ntRateCharts": true},
      },
      "consignor": {
        "include": {
          "city": {
            "select": {
              "name": true,
              "clientWiseCity": {
                "select": {
                  "pickupBranch": {
                    "select": {"nameCode": true, "id": true},
                  },
                  "deliveryBranch": {
                    "select": {"nameCode": true, "id": true},
                  },
                },
              },
            },
          },
        },
      },
      "consignee": {
        "include": {
          "city": {
            "select": {
              "name": true,
              "clientWiseCity": {
                "select": {
                  "pickupBranch": {
                    "select": {"nameCode": true, "id": true},
                  },
                  "deliveryBranch": {
                    "select": {"nameCode": true, "id": true},
                  },
                },
              },
            },
          },
        },
      },
      "attachments": true,
      "articles": {
        "include": {
          "articleCategory": {
            "select": {"codeValue": true},
          },
          "articleLocation": {
            "select": {"codeValue": true},
          },
        },
      },
      "BookingService": {
        "select": {
          "serviceId": true,
          "subServiceId": true,
          "bookingServiceJob": true,
          "isReadOnly": true,
          "startDate": true,
          "endDate": true,
        },
      },
      "transportSubService": {
        "select": {
          "subService": {
            "select": {"name": true, "id": true},
          },
        },
      },
      "bookingJobs": {
        "include": {"bookingTask": true},
      },
      "booking": {
        "select": {"id": true, "bookingNo": true},
      },
      "gcStatus": {
        "select": {"codeValue": true},
      },
      "customer": {
        "select": {
          "id": true,
          "name": true,
          "code": true,
          "nameCode": true,

        },
      },
    },
  };

  static Map<String, dynamic> fetchCustomers = {
    "page": 1,
    "limit": 50,
    "sortBy": "nameCode",
    "sortOrder": "asc",
    "select": {
      "country": {
        "select": {"id": true, "name": true, "code": true},
      },
      "id": true,
      "orderBreakAllowed": true,
      "multiCNAllowed": true,
      "CNBreakAllowed": true,
      "isCNSAddAllowed": true,

      "name": true,
      "code": true,
      "nameCode": true,
    },
    "filters": {},
  };

  static Map<String, dynamic> fetchContracts = {
    "page": 1,
    "limit": 100,
    "sortBy": "nameCode",
    "sortOrder": "asc",
    "filters": {"standardContract": true, "type": "SELL"},
    "include": {
      "rateCharts": {
        "include": {
          "service": {
            "select": {"nameCode": true},
          },
          "chargeType": {
            "select": {"nameCode": true},
          },
          "subService": {
            "select": {"name": true},
          },
          "materialType": {
            "select": {"nameCode": true},
          },
          "vehicleType": {
            "select": {"vehicleType": true},
          },
        },
      },
      "ntRateCharts": {
        "include": {
          "service": {
            "select": {"nameCode": true},
          },
          "chargeType": {
            "select": {"nameCode": true},
          },
          "subService": {
            "select": {"name": true},
          },
          "materialType": {
            "select": {"nameCode": true},
          },
        },
      },
    },
  };

  static Map<String, dynamic> fetchBookingList(String customerId) => {
    "page": 1,
    "limit": 25,
    "sortBy": "createdAt",
    "sortOrder": "desc",
    "filters": {
      "customerId": {"equals": customerId},
    },
    "brStatus": {"codeValue": "Confirmed"},
    "gcId": {"equals": null},
  };

  static Map<String, dynamic> fetchBookingDetails = {
    "include": {
      "billingParty": true,
      "Charge": {
        "include": {
          "includingCharge": {
            "include": {
              "chargeType": true
            }
          }
        }
      },
      "instructions": true,
      "shipmentDetails": {
        "select": {
          "id": true,
          "ghuid": true,
          "ghuName": true,
          "ghuCode": true,
          "ghuDescription": true,
          "ghuSrNo": true,
          "quantity": true,
          "weight": true,
          "totalWeight": true,
          "totalVolume": true,
          "totalDistance": true,
          "totalPackages": true,
          "weightUom": true,
          "volumeUom": true,
          "goodsValue": true,
          "hsnCode": true,
          "dimensions": true,
          "isHazardous": true,
          "materialId": true,
          "materialGroup": true,
          "labelSerials": true,
          "serialNo": true,
          "bookingRequestId": true,
          "gcId": true,
          "articleMasterId": true,
          "serials": true
        }
      },
      "vehicleType": {
        "select": {"vehicleType": true, "id": true},
      },
      "invoice": true,
      "bookingBranch": {
        "select": {
          "nameCode": true,
          "id": true,
          "city": {
            "select": {"name": true},
          },
        },
      },
      "servingBranch": {
        "select": {"nameCode": true, "id": true},
      },
      "deliveryBranch": {
        "select": {"nameCode": true, "id": true},
      },
      "customerContract": {
        "include": {"rateCharts": true, "ntRateCharts": true},
      },
      "consignor": {
        "include": {
          "city": {
            "select": {
              "name": true,
              "clientWiseCity": {
                "select": {
                  "pickupBranch": {
                    "select": {"nameCode": true, "id": true},
                  },
                  "deliveryBranch": {
                    "select": {"nameCode": true, "id": true},
                  },
                },
              },
            },
          },
        },
      },
      "consignee": {
        "include": {
          "city": {
            "select": {
              "name": true,
              "clientWiseCity": {
                "select": {
                  "pickupBranch": {
                    "select": {"nameCode": true, "id": true},
                  },
                  "deliveryBranch": {
                    "select": {"nameCode": true, "id": true},
                  },
                },
              },
            },
          },
        },
      },
      "attachments": true,
      "articles": {
        "include": {
          "articleCategory": {
            "select": {"codeValue": true},
          },
          "articleLocation": {
            "select": {"codeValue": true},
          },
        },
      },
      "BookingService": {
        "select": {
          "serviceId": true,
          "subServiceId": true,
          "bookingServiceJob": true,
          "isReadOnly": true,
          "startDate": true,
          "endDate": true,
        },
      },
      "transportSubService": {
        "select": {
          "subService": {
            "select": {"name": true, "id": true},
          },
        },
      },
      "bookingJobs": {
        "include": {"bookingTask": true},
      },
      "gcs": {
        "select": {"id": true, "gcNumber": true},
      },
      "brStatus": {
        "select": {"codeValue": true},
      },
      "customer": {
        "select": {
          "id": true,
          "name": true,
          "code": true,
          "nameCode": true,

        },
      },
    },
  };

  static Map<String, dynamic> fetchConsignors(String customerId) => {
    "sortBy": "nameCode",
    "sortOrder": "asc",
    "filters": {
      "type": {"codeValue": "Consignor-Consignee"},
      "customerId": customerId,
    },
    "include": {
      "state": {
        "select": {"name": true},
      },
      "city": {
        "select": {
          "name": true,
          "clientWiseCity": {
            "select": {
              "pickupBranch": {
                "select": {"nameCode": true, "id": true},
              },
              "deliveryBranch": {
                "select": {"nameCode": true, "id": true},
              },
            },
          },
        },
      },
      "postalCode": {
        "select": {"code": true},
      },
      "type": {
        "select": {"codeValue": true},
      },
    },
  };

  static Map<String, dynamic> fetchServices = {
    "page": 1,
    "limit": 50,
    "sortBy": "nameCode",
    "sortOrder": "asc",
    "select": {
      "id": true,
      "serviceCode": true,
      "description": true,
      "serviceName": {
        "select": {"nameCode": true, "id": true},
      },
      "SubService": {
        "select": {
          "id": true,
          "name": true,
          "description": true,
          "JobMaster": {
            "select": {
              "instructions": true,
              "descriptions": true,
              "jobLocation": true,
              "jobType": true,
              "mandatory": true,
              "id": true,
              "TaskMaster": {
                "select": {
                  "id": true,
                  "name": true,
                  "sequence": true,
                  "mandatory": true,
                  "repeat": true,
                  "multiUser": true,
                  "taskActions": true,
                  "taskInstructions": true,
                },
                "orderBy": {"name": "asc"},
              },
              "jobName": {
                "select": {"id": true, "jobCode": true, "nameCode": true},
              },
            },
          },
        },
        "orderBy": {"name": "asc"},
      },
    },
  };

  static Map<String, dynamic> fetchLoadWeightUoms = {
    "filters": {
      "type": {"codeValue": "Weight"},
    },
    "sortBy": "options",
    "sortOrder": "asc",
  };

  static Map<String, dynamic> fetchVolumeUoms = {
    "filters": {
      "type": {"codeValue": "Volume"},
    },
    "sortBy": "options",
    "sortOrder": "asc",
  };

  static Map<String, dynamic> fetchGhuList = {
    "page": 1,
    "limit": 100,
    "sortBy": "nameCode",
    "sortOrder": "asc",
    "include": {
      "ghuCode": {
        "select": {"itemName": true, "serialNumber": true},
      },
    },
    "filters": {},
  };

  static Map<String, dynamic> fetchMaterialList = {
    "page": 1,
    "limit": 50,
    "sortBy": "nameCode",
    "sortOrder": "asc",
    "select": {
      "materialCode": true,
      "materialName": true,
      "nameCode": true,
      "id": true,
      "hsnCode": true,
      "remarks": true,
      "materialGroup": true,
      "Instruction": {
        "select": {
          "instruction": {
            "select": {
              "name": true,
              "code": true,
              "description": true,
              "instructionType": {
                "select": {"codeValue": true},
              },
            },
          },
        },
      },
    },
    "filters": {},
  };

  static Map<String, dynamic> fetchGcList = {
    "page": 1,
    "limit": 25,
    "include": {
      "gcStatus": {
        "select": {
          "codeValue": true
        }
      },
      "serviceNetwork": {
        "select": {
          "name": true
        }
      },
      "vehicleType": {
        "select": {
          "vehicleType": true
        }
      },
      "customer": {
        "select": {
          "nameCode": true
        }
      },
      "shipmentDetails": {
        "select": {
          "ghuName": true,
          "ghuDescription": true,
          "quantity": true,
          "goodsValue": true,
          "weight": true,
        }
      },
      "invoice": {
        "select": {
          "invoiceNumber": true,
          "invoiceDate": true,
          "value": true,
          "eWaybill": true
        }
      },
      "Charge": {
        "select": {
          "chargeName": true,
          "isAutoPopulated": true,
          "chargeRate": true,
          "chargeValue": true,
          "taxRate": true,
          "taxValue": true,
          "totalAmount": true
        }
      },
      "instructions": {
        "select": {
          "instructionName": true,
          "isAutoPopulated": true,
          "instructionType": true,
          "description": true
        }
      },
      "articles": {
        "select": {
          "articleName": true,
          "quantity": true,
          "unitPrice": true,
          "totalPrice": true
        }
      },
      "riskCover": {
        "select": {
          "codeValue": true
        }
      },
      "bookingBranch": {
        "select": {
          "branchName": true
        }
      },
      "servingBranch": {
        "select": {
          "branchName": true
        }
      },
      "deliveryBranch": {
        "select": {
          "branchName": true
        }
      },
      "customerContract": {
        "select": {
          "contractName": true
        }
      },
      "transportServiceType": {
        "select": {
          "serviceName": {
            "select": {
              "nameCode": true
            }
          }
        }
      },
      "transportSubService": {
        "select": {
          "subService": {
            "select": {
              "name": true,
              "id": true
            }
          }
        }
      }
    },
    "sortBy": "createdAt",
    "sortOrder": "desc"
  };
}
