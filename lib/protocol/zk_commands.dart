class ZkCommands {
  static const int cmdConnect = 1000;
  static const int cmdExit = 1001;
  static const int cmdEnableDevice = 1002;
  static const int cmdDisableDevice = 1003;
  static const int cmdRestart = 1004;
  static const int cmdPoweroff = 1005;
  static const int cmdSleep = 1006;
  static const int cmdResume = 1007;

  static const int cmdPrepareData = 1500;
  static const int cmdData = 1501;
  static const int cmdFreeData = 1502;
  static const int cmdDataWrrq = 1503;
  static const int cmdDataRdy = 1504;

  static const int cmdUserTempRrq = 9;
  static const int cmdAttLogRrq = 13;
  static const int cmdClearAttLog = 15;
  static const int cmdGetFreeSizes = 50;
  static const int cmdRegEvent = 500;

  static const int cmdGetTime = 201;
  static const int cmdSetTime = 202;
  static const int cmdGetVersion = 1100;

  static const int efAttLog = 1;
  static const int efFinger = 2;
  static const int efEnrollUser = 4;
  static const int efEnrollFinger = 8;
  static const int efButton = 16;
  static const int efUnlock = 32;
  static const int efVerify = 128;
  static const int efAlarm = 512;

  static const int cmdAckOk = 2000;
  static const int cmdAckError = 2001;
  static const int cmdAckData = 2002;
  static const int cmdAckRepeat = 2003;
  static const int cmdAckUnknown = 65535;
  static const int cmdAckErrorCmd = 65533;
  static const int cmdAckErrorData = 65531;
}
