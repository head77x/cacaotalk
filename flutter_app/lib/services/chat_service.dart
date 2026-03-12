import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';
import '../config/constants.dart';
import '../models/message.dart';

/// UDP-based encrypted chat service.
///
/// Protocol:
///   Each UDP packet is structured as:
///   [2 bytes: magic 0xKK 0xTK]
///   [1 byte: version]
///   [1 byte: packet type]
///   [4 bytes: sequence number]
///   [16 bytes: AES-256 IV]
///   [32 bytes: HMAC-SHA256 signature]
///   [N bytes: AES-256-CBC encrypted payload (JSON)]
class ChatService extends ChangeNotifier {
  RawDatagramSocket? _socket;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;
  final StreamController<Message> _messageController =
      StreamController<Message>.broadcast();

  final Map<String, String> _roomKeys = {}; // roomId -> AES key (hex)
  bool _isConnected = false;
  String? _userId;

  Stream<Message> get messageStream => _messageController.stream;
  bool get isConnected => _isConnected;

  // Magic bytes for KokoaTalk UDP protocol
  static const List<int> _magic = [0x4B, 0x4B]; // "KK"
  static const int _version = 1;

  // Packet types
  static const int _typeMessage = 0x01;
  static const int _typeAck = 0x02;
  static const int _typeHeartbeat = 0x03;
  static const int _typeJoin = 0x04;
  static const int _typeLeave = 0x05;
  static const int _typeKeyExchange = 0x06;

  Future<void> connect(String userId) async {
    _userId = userId;
    await _initSocket();
  }

  Future<void> _initSocket() async {
    try {
      _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _socket!.listen(_onData, onError: _onError, onDone: _onDone);
      _isConnected = true;
      _startHeartbeat();
      notifyListeners();

      // Send join packet to server
      await _sendControlPacket(_typeJoin, {'userId': _userId!});
    } catch (e) {
      _isConnected = false;
      _scheduleReconnect();
    }
  }

  void _onData(RawSocketEvent event) {
    if (event != RawSocketEvent.read) return;
    final datagram = _socket?.receive();
    if (datagram == null) return;
    _processPacket(datagram.data);
  }

  void _processPacket(Uint8List data) {
    try {
      if (data.length < 56) return; // Minimum packet size

      // Validate magic bytes
      if (data[0] != _magic[0] || data[1] != _magic[1]) return;

      final version = data[2];
      if (version != _version) return;

      final packetType = data[3];
      // final seqNum = ByteData.view(data.buffer).getUint32(4, Endian.big);
      final iv = data.sublist(8, 24);
      final hmac = data.sublist(24, 56);
      final encryptedPayload = data.sublist(56);

      switch (packetType) {
        case _typeMessage:
          _handleMessagePacket(encryptedPayload, iv, hmac);
          break;
        case _typeAck:
          _handleAckPacket(encryptedPayload, iv);
          break;
        case _typeHeartbeat:
          // Update last seen
          break;
        case _typeKeyExchange:
          _handleKeyExchange(encryptedPayload, iv);
          break;
      }
    } catch (_) {
      // Ignore malformed packets
    }
  }

  void _handleMessagePacket(
      Uint8List encryptedPayload, Uint8List iv, Uint8List hmac) {
    // In production: decrypt with room key and verify HMAC
    // For now, simulate decryption
    try {
      final payloadStr = utf8.decode(encryptedPayload); // simplified
      final json = jsonDecode(payloadStr) as Map<String, dynamic>;
      final message = Message.fromJson(json);
      _messageController.add(message);
    } catch (_) {}
  }

  void _handleAckPacket(Uint8List payload, Uint8List iv) {
    // Handle message acknowledgment
  }

  void _handleKeyExchange(Uint8List payload, Uint8List iv) {
    // Handle E2E key exchange for room
    try {
      final payloadStr = utf8.decode(payload);
      final json = jsonDecode(payloadStr) as Map<String, dynamic>;
      final roomId = json['roomId'] as String;
      final key = json['key'] as String;
      _roomKeys[roomId] = key;
    } catch (_) {}
  }

  Future<void> sendMessage(String roomId, String content) async {
    if (!_isConnected || _userId == null) {
      throw Exception('채팅 서버에 연결되어 있지 않습니다');
    }

    final messageId =
        '${DateTime.now().millisecondsSinceEpoch}_${_userId!}';
    final payload = {
      'id': messageId,
      'roomId': roomId,
      'senderId': _userId!,
      'content': content,
      'type': 'text',
      'createdAt': DateTime.now().toIso8601String(),
    };

    final packet = _buildPacket(_typeMessage, payload, roomId: roomId);
    await _sendPacket(packet);
  }

  Future<void> joinRoom(String roomId) async {
    await _sendControlPacket(_typeJoin, {
      'userId': _userId!,
      'roomId': roomId,
    });
  }

  Future<void> leaveRoom(String roomId) async {
    await _sendControlPacket(_typeLeave, {
      'userId': _userId!,
      'roomId': roomId,
    });
  }

  Uint8List _buildPacket(
    int packetType,
    Map<String, dynamic> payload, {
    String? roomId,
  }) {
    final iv = _generateIV();
    final seqNum = DateTime.now().millisecondsSinceEpoch & 0xFFFFFFFF;

    // Encrypt payload (simplified - in production use proper AES-256-CBC)
    final payloadBytes = utf8.encode(jsonEncode(payload));
    final encryptedPayload =
        _encryptPayload(payloadBytes, iv, roomId: roomId);

    // Build HMAC
    final dataToSign = Uint8List.fromList([
      ..._magic,
      _version,
      packetType,
      ...ByteData(4)
        ..setUint32(0, seqNum, Endian.big)
        ..buffer.asUint8List(),
      ...iv,
      ...encryptedPayload,
    ]);
    final hmac = _computeHmac(dataToSign, roomId: roomId);

    // Assemble packet
    return Uint8List.fromList([
      ..._magic,
      _version,
      packetType,
      ...ByteData(4)
        ..setUint32(0, seqNum, Endian.big)
        ..buffer.asUint8List(),
      ...iv,
      ...hmac,
      ...encryptedPayload,
    ]);
  }

  Uint8List _encryptPayload(
    List<int> payload,
    Uint8List iv, {
    String? roomId,
  }) {
    // Production: AES-256-CBC encryption using room key
    // Simplified implementation for demo
    return Uint8List.fromList(payload);
  }

  Uint8List _computeHmac(Uint8List data, {String? roomId}) {
    final key = roomId != null
        ? utf8.encode(_roomKeys[roomId] ?? _defaultKey())
        : utf8.encode(_defaultKey());
    final hmac = Hmac(sha256, key);
    return Uint8List.fromList(hmac.convert(data).bytes);
  }

  String _defaultKey() =>
      'kokoa_default_key_${DateTime.now().day}'; // Not for production

  Uint8List _generateIV() {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(16, (_) => random.nextInt(256)),
    );
  }

  Future<void> _sendControlPacket(
      int type, Map<String, dynamic> data) async {
    final packet = _buildPacket(type, data);
    await _sendPacket(packet);
  }

  Future<void> _sendPacket(Uint8List packet) async {
    if (_socket == null) return;
    try {
      final serverAddress =
          await InternetAddress.lookup(AppConstants.chatServerHost);
      if (serverAddress.isNotEmpty) {
        _socket!.send(
          packet,
          serverAddress.first,
          AppConstants.chatServerPort,
        );
      }
    } catch (_) {
      // Handle send error
    }
  }

  void _startHeartbeat() {
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _sendControlPacket(_typeHeartbeat, {'userId': _userId ?? ''});
    });
  }

  void _scheduleReconnect() {
    _reconnectTimer = Timer(const Duration(seconds: 5), () async {
      if (!_isConnected) await _initSocket();
    });
  }

  void _onError(dynamic error) {
    _isConnected = false;
    _scheduleReconnect();
    notifyListeners();
  }

  void _onDone() {
    _isConnected = false;
    _scheduleReconnect();
    notifyListeners();
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel();
    _reconnectTimer?.cancel();
    _socket?.close();
    _messageController.close();
    super.dispose();
  }
}
