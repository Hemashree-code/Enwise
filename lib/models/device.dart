class Device {
  final String id;
  final String type;
  final String location;
  final String status;
  final String lastPing;
  final String battery;

  Device({
    required this.id, required this.type, required this.location,
    required this.status, required this.lastPing, required this.battery,
  });
}


