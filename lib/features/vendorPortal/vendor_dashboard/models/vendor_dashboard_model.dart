import 'package:flutter/material.dart';

class VendorDashboardModel {
  final int total;
  final int pending;
  final int completed;
  final int interested;
  final int responded;
  final int selected;
  final int notInterested;
  final VendorDashboardByType byType;

  VendorDashboardModel({
    this.total = 0,
    this.pending = 0,
    this.completed = 0,
    this.interested = 0,
    this.responded = 0,
    this.selected = 0,
    this.notInterested = 0,
    required this.byType,
  });

  factory VendorDashboardModel.fromJson(Map<String, dynamic> json) {
    return VendorDashboardModel(
      total: _toInt(json['total']),
      pending: _toInt(json['pending']),
      completed: _toInt(json['completed']),
      interested: _toInt(json['interested']),
      responded: _toInt(json['responded']),
      selected: _toInt(json['selected']),
      notInterested: _toInt(json['notInterested']),
      byType: json['byType'] is Map
          ? VendorDashboardByType.fromJson(Map<String, dynamic>.from(json['byType']))
          : VendorDashboardByType.empty(),
    );
  }

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}

class VendorDashboardByType {
  final VendorTypeItem vehicle;
  final VendorTypeItem handler;
  final VendorTypeItem equipment;
  final VendorTypeItem goodsAndServices;

  VendorDashboardByType({
    required this.vehicle,
    required this.handler,
    required this.equipment,
    required this.goodsAndServices,
  });

  factory VendorDashboardByType.fromJson(Map<String, dynamic> json) {
    return VendorDashboardByType(
      vehicle: json['VEHICLE'] is Map
          ? VendorTypeItem.fromJson(Map<String, dynamic>.from(json['VEHICLE']))
          : VendorTypeItem.empty(),
      handler: json['HANDLER'] is Map
          ? VendorTypeItem.fromJson(Map<String, dynamic>.from(json['HANDLER']))
          : VendorTypeItem.empty(),
      equipment: json['EQUIPMENT'] is Map
          ? VendorTypeItem.fromJson(Map<String, dynamic>.from(json['EQUIPMENT']))
          : VendorTypeItem.empty(),
      goodsAndServices: (json['GOODS_AND_SERVICES'] is Map || json['GOODS_SERVICES'] is Map)
          ? VendorTypeItem.fromJson(Map<String, dynamic>.from(
              (json['GOODS_AND_SERVICES'] ?? json['GOODS_SERVICES']) as Map))
          : VendorTypeItem.empty(),
    );
  }

  factory VendorDashboardByType.empty() {
    return VendorDashboardByType(
      vehicle: VendorTypeItem.empty(),
      handler: VendorTypeItem.empty(),
      equipment: VendorTypeItem.empty(),
      goodsAndServices: VendorTypeItem.empty(),
    );
  }

  List<VendorCategoryData> get chartSegments {
    final list = <VendorCategoryData>[];
    if (vehicle.total > 0) {
      list.add(VendorCategoryData(
        type: 'Vehicle',
        total: vehicle.total,
        pending: vehicle.pending,
        completed: vehicle.completed,
        color: const Color(0xFFF97316), // Orange
        icon: Icons.local_shipping_rounded,
      ));
    }
    if (handler.total > 0) {
      list.add(VendorCategoryData(
        type: 'Handler',
        total: handler.total,
        pending: handler.pending,
        completed: handler.completed,
        color: const Color(0xFF2563EB), // Blue
        icon: Icons.person_rounded,
      ));
    }
    if (equipment.total > 0) {
      list.add(VendorCategoryData(
        type: 'Equipment',
        total: equipment.total,
        pending: equipment.pending,
        completed: equipment.completed,
        color: const Color(0xFF06B6D4), // Cyan
        icon: Icons.settings_rounded,
      ));
    }
    if (goodsAndServices.total > 0) {
      list.add(VendorCategoryData(
        type: 'Goods & Services',
        total: goodsAndServices.total,
        pending: goodsAndServices.pending,
        completed: goodsAndServices.completed,
        color: const Color(0xFFEF4444), // Red
        icon: Icons.shopping_bag_rounded,
      ));
    }
    return list;
  }
}

class VendorTypeItem {
  final int total;
  final int pending;
  final int completed;

  VendorTypeItem({
    this.total = 0,
    this.pending = 0,
    this.completed = 0,
  });

  factory VendorTypeItem.fromJson(Map<String, dynamic> json) {
    return VendorTypeItem(
      total: VendorDashboardModel._toInt(json['total']),
      pending: VendorDashboardModel._toInt(json['pending']),
      completed: VendorDashboardModel._toInt(json['completed']),
    );
  }

  factory VendorTypeItem.empty() => VendorTypeItem();
}

class VendorCategoryData {
  final String type;
  final int total;
  final int pending;
  final int completed;
  final Color color;
  final IconData icon;

  VendorCategoryData({
    required this.type,
    required this.total,
    required this.pending,
    required this.completed,
    required this.color,
    required this.icon,
  });
}
