import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../protocol/zk_commands.dart';
import '../protocol/zk_constants.dart';
import '../protocol/zk_packet.dart';
import '../protocol/zk_parser.dart';
import '../models/user.dart';
import '../models/attendance_record.dart';
import '../core/logger.dart';
import '../core/exceptions.dart';

class ZkTecoService {
  final String _ip;
  final int _port;
  final int _timeout;

  Socket? _socket;
  StreamSubscription<Uint8List>? _subscription;

  int _sessionId = 0;
  int _replyId = 0;

  final List<int> _buffer = [];

  ZkTecoService({
    required String ip,
    int port = ZkConstants.defaultPort,
    int timeout = ZkConstants.defaultTimeout,
  })  : _ip = ip,
        _port = port,
        _timeout = timeout;

  bool get isConnected => _socket != null;

  Future<void> connect() async {
    if (kIsWeb) {
      throw ZKException('Device connection not available in web browsers.');
    }
    _sessionId = 0;
    _replyId = 0;
    _buffer.clear();

    final log = Logger();
    log.info('Connecting to $_ip:$_port...');

    _socket = await Socket.connect(
      _ip,
      _port,
      timeout: Duration(milliseconds: _timeout),
    );
    _socket!.setOption(SocketOption.tcpNoDelay, true);

    _subscription = _socket!.listen(
      _onData,
      onError: (e) => log.error('Socket error: $e'),
      onDone: () {
        _socket = null;
        log.info('Socket closed.');
      },
      cancelOnError: false,
    );

    final response = await _sendCommand(ZkCommands.cmdConnect);
    final inner = response.sublist(8);
    _sessionId = inner.buffer.asByteData().getUint16(4, Endian.little);
    log.info('Connected. Session ID: $_sessionId');
  }

  Future<void> disconnect() async {
    if (_socket == null) return;
    final log = Logger();
    try {
      await _sendCommand(ZkCommands.cmdExit);
    } catch (_) {}
    await _subscription?.cancel();
    _subscription = null;
    try {
      await _socket?.close();
    } catch (_) {}
    _socket = null;
    log.info('Disconnected from device.');
  }

  Future<List<User>> getUsers() async {
    final log = Logger();
    final data = await _requestData(ZkConstants.reqGetUsers, ZkConstants.userRecordSizeTcp);
    final bd = data.buffer.asByteData();
    final users = <User>[];
    for (int i = 4; i + ZkConstants.userRecordSizeTcp <= data.length; i += ZkConstants.userRecordSizeTcp) {
      final rec = parseUserRecordTcp(bd, i);
      if (rec != null) {
        users.add(User(
          uid: rec.uid,
          name: rec.name,
          cardNo: rec.cardNo,
          userId: rec.userId,
        ));
      }
    }
    log.info('Parsed ${users.length} users.');
    return users;
  }

  Future<List<AttendanceRecord>> getAttendances() async {
    final log = Logger();
    final data = await _requestData(ZkConstants.reqGetAttLogs, ZkConstants.attRecordSizeTcp);
    final bd = data.buffer.asByteData();
    final records = <AttendanceRecord>[];
    for (int i = 4; i + ZkConstants.attRecordSizeTcp <= data.length; i += ZkConstants.attRecordSizeTcp) {
      final rec = parseAttRecordTcp(bd, i);
      if (rec != null) {
        records.add(AttendanceRecord(
          deviceUserId: rec.deviceUserId,
          timestamp: rec.recordTime,
        ));
      }
    }
    log.info('Parsed ${records.length} attendance records.');
    return records;
  }

  Future<Uint8List> _sendCommand(int command, {Uint8List? data}) async {
    final packet = createTCPHeader(command, _sessionId, _replyId, data ?? Uint8List(0));
    final completer = Completer<Uint8List>();
    Timer? timer;

    void onData(Uint8List chunk) {
      _subscription?.pause();
      timer?.cancel();
      _buffer.addAll(chunk);
      if (_buffer.length >= 8) {
        final payloadLen = ByteData.view(Uint8List.fromList(_buffer).buffer)
            .getUint16(4, Endian.little);
        final totalLen = 8 + payloadLen;
        if (_buffer.length >= totalLen) {
          final full = Uint8List.fromList(_buffer.sublist(0, totalLen));
          _buffer.removeRange(0, totalLen);
          _subscription?.resume();
          completer.complete(full);
          return;
        }
      }
      _subscription?.resume();
    }

    await _subscription?.cancel();
    _subscription = _socket!.listen(
      onData,
      onError: (e) {
        if (!completer.isCompleted) completer.completeError(e);
      },
      cancelOnError: false,
    );

    _socket!.add(packet);

    final timeoutMs = (command == ZkCommands.cmdConnect || command == ZkCommands.cmdExit)
        ? ZkConstants.connectExitTimeout
        : _timeout;
    timer = Timer(Duration(milliseconds: timeoutMs), () {
      if (!completer.isCompleted) {
        completer.completeError(
          TimeoutException('Command $command timed out after ${timeoutMs}ms'),
        );
      }
    });

    _replyId = (_replyId + 1) % ZkConstants.ushrtMax;
    return completer.future;
  }

  Future<Uint8List> _requestData(Uint8List requestData, int recordSize) async {
    final log = Logger();

    await _sendCommand(ZkCommands.cmdFreeData);

    final resp = await _sendCommand(ZkCommands.cmdDataWrrq, data: requestData);
    final header = decodeTCPHeader(resp);

    Uint8List accumulated;

    if (header.commandId == ZkCommands.cmdData) {
      accumulated = resp.sublist(16);
    } else if (header.commandId == ZkCommands.cmdAckOk ||
               header.commandId == ZkCommands.cmdPrepareData) {
      final sizeBytes = resp.sublist(16);
      final size = ByteData.view(sizeBytes.buffer).getUint32(1, Endian.little);
      accumulated = await _receiveChunks(size);
    } else {
      throw ZKException('Unexpected response command: ${header.commandId}');
    }

    await _sendCommand(ZkCommands.cmdFreeData);

    return accumulated;
  }

  Future<Uint8List> _receiveChunks(int totalSize) async {
    final completer = Completer<Uint8List>();
    final chunks = <Uint8List>[];
    int received = 0;
    Timer? inactivityTimer;

    void resetTimer() {
      inactivityTimer?.cancel();
      inactivityTimer = Timer(Duration(milliseconds: ZkConstants.chunkTimeoutTcp), () {
        if (!completer.isCompleted) {
          completer.completeError(
            TimeoutException('Chunk reception timed out. Received $received of $totalSize bytes'),
          );
        }
      });
    }

    void requestNext() {
      if (received >= totalSize) {
        inactivityTimer?.cancel();
        completer.complete(Uint8List.fromList(chunks.expand((c) => c).toList()));
        return;
      }
      final remain = totalSize - received;
      final chunkSize = remain > ZkConstants.maxChunk ? ZkConstants.maxChunk : remain;
      final packet = buildChunkRequest(_sessionId, _replyId, received, chunkSize);
      _replyId = (_replyId + 1) % ZkConstants.ushrtMax;
      _socket!.add(packet);
      resetTimer();
    }

    await _subscription?.cancel();
    _subscription = _socket!.listen((raw) {
      if (isEventPacketTcp(raw)) return;

      final data = raw.sublist(16);
      chunks.add(data);
      received += data.length;
      requestNext();
    }, onError: (e) {
      if (!completer.isCompleted) completer.completeError(e);
    }, cancelOnError: false);

    requestNext();
    return completer.future;
  }

  void _onData(Uint8List chunk) {
    _buffer.addAll(chunk);
  }
}
