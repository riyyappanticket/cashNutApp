import 'package:flutter/material.dart';
import '../models/order_model.dart';
import 'payment_screen.dart';

class CounterScreen extends StatefulWidget {
  final String mobile;
  final String pincode;

  const CounterScreen({required this.mobile, required this.pincode, super.key});

  @override
  _CounterScreenState createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  double quantity = 0.5; // ✅ start at 0.5 kg
  final double pricePerKg = 800.0;
  bool isLoading = false;

  // ✅ Fixed courier cost table (integer kg values only)
  final Map<int, double> courierRates = {
    1: 62,
    2: 94,
    3: 118,
    4: 142,
    5: 220,
    6: 260,
    7: 300,
    8: 340,
    9: 380,
    10: 420,
    11: 460,
    12: 500,
    13: 540,
    14: 580,
    15: 620,
    16: 660,
    17: 700,
    18: 740,
    19: 780,
    20: 820,
    21: 860,
    22: 900,
    23: 940,
    24: 980,
    25: 1020,
    26: 1060,
    27: 1100,
    28: 1140,
    29: 1180,
    30: 1220,
    31: 1260,
    32: 1300,
    33: 1340,
    34: 1380,
    35: 1420,
  };

  // ✅ Linear interpolation for fractional kg and extrapolation > 35 kg
  double getCourierCost(double qty) {
    int floorKg = qty.floor();
    int ceilKg = qty.ceil();

    if (floorKg < 1) return courierRates[1]! * qty; // below 1 kg ≈ proportional

    if (courierRates.containsKey(ceilKg)) {
      double lower = courierRates[floorKg]!;
      double upper = courierRates[ceilKg]!;
      double fraction = qty - floorKg;
      return lower + (upper - lower) * fraction;
    } else {
      // > 35 kg → add ₹40 per extra kg (linear growth)
      double base = courierRates[35]!;
      return base + (qty - 35) * 40;
    }
  }

  void _calculateAndProceed() async {
    setState(() => isLoading = true);

    try {
      double productCost = quantity * pricePerKg;
      double courierCost = getCourierCost(quantity);
      double serviceCharges = quantity * 10;
      double profit = quantity * 10;
      double packaging = quantity * 5;

      double total =
          productCost + courierCost + serviceCharges + profit + packaging;

      print("💰 Product: ₹$productCost");
      print("🚚 Courier: ₹$courierCost");
      print("⚙️ Service: ₹$serviceCharges");
      print("📦 Packaging: ₹$packaging");
      print("🏷️ Profit: ₹$profit");
      print("🧾 Total: ₹$total");

      final order = OrderModel(
        mobile: widget.mobile,
        pincode: widget.pincode,
        quantity: quantity,
        productCost: productCost,
        courierCost: courierCost,
        total: total,
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentScreen(order: order),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Calculation error: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Quantity')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${quantity.toStringAsFixed(1)} kg',
                style: const TextStyle(fontSize: 40)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton(
                  heroTag: 'dec',
                  onPressed: () {
                    setState(() {
                      quantity = (quantity - 0.5).clamp(0.5, 999);
                    });
                  },
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: 20),
                FloatingActionButton(
                  heroTag: 'inc',
                  onPressed: () {
                    setState(() {
                      quantity += 0.5;
                    });
                  },
                  child: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 30),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _calculateAndProceed,
                    child: const Text('Proceed to Payment'),
                  ),
          ],
        ),
      ),
    );
  }
}
