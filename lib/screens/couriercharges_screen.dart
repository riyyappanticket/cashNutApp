import 'package:your_app/services/rocketship_api.dart';

void calculateCharge() async {
  try {
    double rate = await RocketShipAPI.getCourierRate(
      fromPincode: '600001',
      toPincode: '560001',
      weight: 2.0,
    );
    print('Courier Charge: ₹$rate');
    setState(() {
      courierCharge = rate;
    });
  } catch (e) {
    print('Error: $e');
  }
}
