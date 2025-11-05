//database

FirebaseFirestore.instance.collection('orders').add({
  'mobile': widget.mobile,
  'pincode': widget.pincode,
  'weight': counter,
  'amount_paid': true,
  'address': address,
  'courier_charge': calculatedCharge,
  'timestamp': FieldValue.serverTimestamp(),
});

