class AttendanceRecord {
  final String deviceUserId;
  final DateTime timestamp;
  String? name;
  String? cardNo;

  String get uniqueKey => '${cardNo ?? deviceUserId}|${timestamp.millisecondsSinceEpoch}';

  AttendanceRecord({
    required this.deviceUserId,
    required this.timestamp,
    this.name,
    this.cardNo,
  });

  Map<String, dynamic> toMap() => {
        'deviceUserId': deviceUserId,
        'name': name,
        'cardNo': cardNo,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'uniqueKey': uniqueKey,
      };

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) => AttendanceRecord(
        deviceUserId: map['deviceUserId'] as String,
        timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
        name: map['name'] as String?,
        cardNo: map['cardNo'] as String?,
      );
}
