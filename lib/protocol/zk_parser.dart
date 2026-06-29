import 'dart:typed_data';
import 'zk_commands.dart';

class TcpHeader {
  final int commandId;
  final int checkSum;
  final int sessionId;
  final int replyId;
  final int payloadSize;

  const TcpHeader({
    required this.commandId,
    required this.checkSum,
    required this.sessionId,
    required this.replyId,
    required this.payloadSize,
  });
}

TcpHeader decodeTCPHeader(Uint8List raw) {
  final inner = raw.sublist(8);
  final bd = inner.buffer.asByteData();
  return TcpHeader(
    commandId: bd.getUint16(0, Endian.little),
    checkSum: bd.getUint16(2, Endian.little),
    sessionId: bd.getUint16(4, Endian.little),
    replyId: bd.getUint16(6, Endian.little),
    payloadSize: raw.buffer.asByteData().getUint16(4, Endian.little),
  );
}

DateTime parseTimeToDate(int time) {
  int second = time % 60;
  time = (time - second) ~/ 60;
  int minute = time % 60;
  time = (time - minute) ~/ 60;
  int hour = time % 24;
  time = (time - hour) ~/ 24;
  int day = time % 31 + 1;
  time = (time - (day - 1)) ~/ 31;
  int month = time % 12;
  time = (time - month) ~/ 12;
  int year = time + 2000;
  return DateTime(year, month + 1, day, hour, minute, second);
}

({int uid, String name, String cardNo, String userId})? parseUserRecordTcp(
  ByteData bd,
  int offset,
) {
  final uid = bd.getUint16(offset + 0, Endian.little);
  final nameBytes = bd.buffer.asUint8List(offset + 11, 24);
  final cardNo = bd.getUint32(offset + 35, Endian.little);
  final userIdBytes = bd.buffer.asUint8List(offset + 48, 9);

  final name = String.fromCharCodes(nameBytes).split('\x00').first.trim();
  final userId = String.fromCharCodes(userIdBytes).split('\x00').first.trim();

  if (name.isEmpty && userId.isEmpty) return null;

  return (
    uid: uid,
    name: name,
    cardNo: cardNo.toString(),
    userId: userId,
  );
}

({String deviceUserId, DateTime recordTime})? parseAttRecordTcp(
  ByteData bd,
  int offset,
) {
  final userIdBytes = bd.buffer.asUint8List(offset + 2, 9);
  final rawTime = bd.getUint32(offset + 27, Endian.little);

  final deviceUserId = String.fromCharCodes(userIdBytes).split('\x00').first.trim();

  return (
    deviceUserId: deviceUserId,
    recordTime: parseTimeToDate(rawTime),
  );
}

bool isEventPacketTcp(Uint8List data) {
  if (data.length < 16) return false;
  final inner = data.sublist(8);
  final bd = inner.buffer.asByteData();
  final commandId = bd.getUint16(0, Endian.little);
  final event = bd.getUint16(4, Endian.little);
  return event == ZkCommands.efAttLog && commandId == ZkCommands.cmdRegEvent;
}
