import 'dart:typed_data';
import 'zk_commands.dart';
import 'zk_checksum.dart';
import 'zk_constants.dart';

Uint8List createTCPHeader(int command, int sessionId, int replyId, Uint8List data) {
  final buf = Uint8List(8 + data.length);
  final bd = buf.buffer.asByteData();

  bd.setUint16(0, command, Endian.little);
  bd.setUint16(2, 0, Endian.little);
  bd.setUint16(4, sessionId, Endian.little);
  bd.setUint16(6, replyId, Endian.little);
  buf.setRange(8, 8 + data.length, data);

  final chksum = createChkSum(buf);
  bd.setUint16(2, chksum, Endian.little);

  final updatedReplyId = (replyId + 1) % ZkConstants.ushrtMax;
  bd.setUint16(6, updatedReplyId, Endian.little);

  final prefix = Uint8List(8);
  prefix[0] = 0x50;
  prefix[1] = 0x50;
  prefix[2] = 0x82;
  prefix[3] = 0x7D;
  prefix.buffer.asByteData().setUint16(4, buf.length, Endian.little);
  prefix[6] = 0x00;
  prefix[7] = 0x00;

  return Uint8List.fromList([...prefix, ...buf]);
}

Uint8List createTCPHeaderMinimal(int command, int sessionId, int replyId) {
  return createTCPHeader(command, sessionId, replyId, Uint8List(0));
}

Uint8List buildChunkRequest(int sessionId, int replyId, int offset, int size) {
  final data = Uint8List(8);
  final bd = data.buffer.asByteData();
  bd.setUint32(0, offset, Endian.little);
  bd.setUint32(4, size, Endian.little);
  return createTCPHeader(ZkCommands.cmdDataRdy, sessionId, replyId, data);
}
