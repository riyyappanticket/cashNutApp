import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../models/order_model.dart';
import 'address_screen.dart';

class PaymentScreen extends StatefulWidget {
  final OrderModel order; // ✅ Pass complete order data

  const PaymentScreen({super.key, required this.order});

  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late Razorpay _razorpay;
  String? _orderId;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    _createOrderAndPay();
  }

  // Step 1️⃣: Create Razorpay order from backend
  Future<void> _createOrderAndPay() async {
    try {
      final response = await http.post(
        Uri.parse('http://10.229.14.198:3000/create-order'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'amount': widget.order.total}), // ✅ use total
      );

      if (response.statusCode == 200) {
        final orderData = jsonDecode(response.body);
        setState(() => _orderId = orderData['id']);
        _openCheckout(orderData['id']);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error creating order. Try again.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Step 2️⃣: Open Razorpay checkout
  void _openCheckout(String orderId) {
    var options = {
      'key': 'rzp_test_Rah80vCA5MzRMq', // ✅ replace with your Razorpay test key
      'amount': (widget.order.total).toInt(), // in paise
      'name': 'CashNut Store',
      'description': 'Order Payment',
      'order_id': orderId,
      'currency': 'INR',
      'prefill': {'contact': widget.order.mobile, 'email': ''},
    };
    _razorpay.open(options);
  }

  // Step 3️⃣: Verify payment on backend
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    final verifyResponse = await http.post(
      Uri.parse('http://10.229.14.198:3000/verify-payment'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'order_id': response.orderId,
        'payment_id': response.paymentId,
        'signature': response.signature,
      }),
    );

    if (verifyResponse.statusCode == 200) {
      if (!mounted) return;

Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (context) => AddressScreen(
      mobile: widget.order.mobile,
      pincode: widget.order.pincode,
      counter: widget.order.quantity,
      calculatedCharge: widget.order.courierCost,
      totalAmount: widget.order.total,
    ),
  ),
);




    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment verification failed')),
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Payment failed: ${response.message}')),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('External wallet selected')),
    );
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
