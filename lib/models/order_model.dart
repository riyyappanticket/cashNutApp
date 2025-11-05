class OrderModel {
  final String mobile;
  final String pincode;
  final double quantity;
  final double productCost;
  final double courierCost;
  final double total;

  OrderModel({
    required this.mobile,
    required this.pincode,
    required this.quantity,
    required this.productCost,
    required this.courierCost,
    required this.total,
  });
}
