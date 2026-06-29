import 'dart:typed_data';

class ZkConstants {
  static const int defaultPort = 4370;
  static const int defaultTimeout = 10000;

  static const int prefixLength = 8;
  static const int cmdHeaderLength = 8;
  static const int totalOverhead = 16;

  static const int maxChunk = 65472;
  static const int ushrtMax = 65535;

  static const int connectExitTimeout = 2000;
  static const int chunkTimeoutTcp = 10000;
  static const int cmdDataWait = 1000;
  static const int closeFallback = 2000;

  static const int userRecordSizeTcp = 72;
  static const int attRecordSizeTcp = 40;

  static final Uint8List reqGetUsers = Uint8List.fromList(
    [0x01, 0x09, 0x00, 0x05, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00],
  );
  static final Uint8List reqGetAttLogs = Uint8List.fromList(
    [0x01, 0x0D, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00],
  );
  static final Uint8List reqDisableDevice = Uint8List.fromList(
    [0x00, 0x00, 0x00, 0x00],
  );
  static final Uint8List reqRealTimeEvent = Uint8List.fromList(
    [0x01, 0x00, 0x00, 0x00],
  );
}
