class MenuResponse {
  final String? status;
  final String? message;
  final RoleData? data;

  MenuResponse({this.status, this.message, this.data});

  factory MenuResponse.fromJson(Map<String, dynamic> json) {
    return MenuResponse(
      status: json['status'],
      message: json['message'],
      data: json['data'] != null ? RoleData.fromJson(json['data']) : null,
    );
  }
}

class RoleData {
  final String? roleId;
  final String? roleName;
  final List<MenuComponent>? roleComponent;

  RoleData({this.roleId, this.roleName, this.roleComponent});

  factory RoleData.fromJson(Map<String, dynamic> json) {
    return RoleData(
      roleId: json['roleId'],
      roleName: json['roleName'],
      roleComponent: json['roleComponent'] != null
          ? (json['roleComponent'] as List)
              .map((e) => MenuComponent.fromJson(e))
              .toList()
          : null,
    );
  }
}

class MenuComponent {
  final String? id;
  final String? componentName;
  final String? moduleName;
  final String? componentType;
  final String? description;
  final String? routeLink;
  final String? icon;
  final String? mobileRouteLink;
  final String? mobileIcon;
  final int? orderNo;
  final List<String>? permission;
  final bool? hasAccess;
  final List<MenuComponent>? children;

  MenuComponent({
    this.id,
    this.componentName,
    this.moduleName,
    this.componentType,
    this.description,
    this.routeLink,
    this.icon,
    this.mobileRouteLink,
    this.mobileIcon,
    this.orderNo,
    this.permission,
    this.hasAccess,
    this.children,
  });

  factory MenuComponent.fromJson(Map<String, dynamic> json) {
    return MenuComponent(
      id: json['id'],
      componentName: json['componentName'],
      moduleName: json['moduleName'],
      componentType: json['componentType'],
      description: json['description'],
      routeLink: json['routeLink'],
      icon: json['icon'],
      mobileRouteLink: json['mobileRouteLink'],
      mobileIcon: json['mobileIcon'],
      orderNo: json['orderNo'],
      permission: json['permission'] != null
          ? List<String>.from(json['permission'])
          : null,
      hasAccess: json['hasAccess'],
      children: json['children'] != null
          ? (json['children'] as List)
              .map((e) => MenuComponent.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'componentName': componentName,
      'moduleName': moduleName,
      'componentType': componentType,
      'description': description,
      'routeLink': routeLink,
      'icon': icon,
      'mobileRouteLink': mobileRouteLink,
      'mobileIcon': mobileIcon,
      'orderNo': orderNo,
      'permission': permission,
      'hasAccess': hasAccess,
      'children': children?.map((e) => e.toJson()).toList(),
    };
  }
}
