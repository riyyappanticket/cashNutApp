import 'dart:convert';
import 'package:http/http.dart' as http;

class ShiprocketAPI {
  static const String baseUrl = "http://10.229.14.198:3000"; // backend running locally


  // 🚚 Fetch courier rate
  static Future<double> getCourierRate({
    required String fromPincode,
    required String toPincode,
    required double weight,
  }) async {
    final url = Uri.parse("$baseUrl/get-shipping-rate");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "delivery_pincode": toPincode,
        "weight_kg": weight,
        "cod": false,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print("📦 Courier Rate Response: $data");
      return (data["rate"] as num).toDouble();
    } else {
      print("❌ Failed to fetch rate: ${response.body}");
      throw Exception("Failed to fetch courier rate");
    }
  }
}
