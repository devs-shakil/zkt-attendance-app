import 'dart:typed_data';
import 'zk_constants.dart';

int createChkSum(Uint8List buf) {
  int chksum = 0;
  final bd = buf.buffer.asByteData();
  for (int i = 0; i < buf.length; i += 2) {
    if (i == buf.length - 1) {
      chksum += buf[i];
    } else {
      chksum += bd.getUint16(i, Endian.little);
    }
    chksum %= ZkConstants.ushrtMax;
  }
  return (ZkConstants.ushrtMax - chksum - 1) & 0xFFFF;
}
