import 'package:flutter/material.dart';
import 'kgcashewquantity.dart';
class MobileEntryScreen extends StatefulWidget {
  @override
  _MobileEntryScreenState createState() => _MobileEntryScreenState();
}

class _MobileEntryScreenState extends State<MobileEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _pincodeController = TextEditingController();

  void _proceed() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CounterScreen(
            mobile: _mobileController.text,
            pincode: _pincodeController.text,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Enter Mobile & Pincode')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _mobileController,
                maxLength: 10,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: 'Mobile Number'),
                validator: (value) =>
                    value != null && value.length == 10 ? null : 'Enter valid number',
              ),
              TextFormField(
                controller: _pincodeController,
                maxLength: 6,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Delivery Pincode'),
                validator: (value) =>
                    value != null && value.length == 6 ? null : 'Enter valid pincode',
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _proceed,
                child: Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
