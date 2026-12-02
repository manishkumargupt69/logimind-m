/// Represents a consignor or consignee (shipping point).
class ShipPointOption {
  final String id;
  final String name;
  final String address;
  final String email;
  final String mobile;
  final String code;
  final String pickupBranchNameCode;
  final String pickupBranchId;
  final String deliveryBranchNameCode;
  final String deliveryBranchId;

  const ShipPointOption({
    required this.id,
    required this.name,
    required this.address,
    required this.email,
    required this.mobile,
    required this.code,
    required this.pickupBranchNameCode,
    required this.pickupBranchId,
    required this.deliveryBranchNameCode,
    required this.deliveryBranchId,
  });
}
