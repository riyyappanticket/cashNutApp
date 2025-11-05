import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'order_success_screen.dart';

class AddressScreen extends StatefulWidget {
  final String mobile;
  final String pincode;
  final double counter;
  final double calculatedCharge;
  final double totalAmount;

  const AddressScreen({
    super.key,
    required this.mobile,
    required this.pincode,
    required this.counter,
    required this.calculatedCharge,
    required this.totalAmount,
  });

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final TextEditingController _addressController = TextEditingController();

  Future<void> _saveOrder() async {
    final address = _addressController.text.trim();
    print("🟢 Save button clicked");

    if (address.isEmpty) {
      print("⚠️ Address is empty");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your delivery address')),
      );
      return;
    }

    try {
      print("📦 Getting current user...");
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        print("❌ User not signed in!");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not signed in')),
        );
        return;
      }

      print("📦 Saving order to Firestore...");
      await FirebaseFirestore.instance.collection('orders').add({
        'userId': user.uid,
        'mobile': widget.mobile,
        'pincode': widget.pincode,
        'weight': widget.counter,
        'amount_paid': true,
        'address': address,
        'courier_charge': widget.calculatedCharge,
        'total_amount': widget.totalAmount,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print("✅ Firestore save complete");

      if (!mounted) return;
      print("➡️ Navigating to success screen...");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const OrderSuccessScreen(),
        ),
      );
    } catch (e, st) {
      print("❌ Firestore save failed: $e");
      print(st);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving order: $e')),
      );
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Delivery Address")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Order Summary", style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text("Weight: ${widget.counter} kg"),
                    Text("Courier Charge: ₹${widget.calculatedCharge.toStringAsFixed(2)}"),
                    Text(
                      "Total Amount Paid: ₹${widget.totalAmount.toStringAsFixed(2)}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Full Address',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: _saveOrder,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                ),
                child: const Text("Save Address & Confirm Order"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
