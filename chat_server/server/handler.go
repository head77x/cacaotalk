package server

import (
	"encoding/binary"
	"encoding/json"
	"fmt"
	"log"
	"net"
	"time"

	"github.com/kokoa-talk/chat-server/encryption"
	"github.com/kokoa-talk/chat-server/models"
)

// packetMagic is the 2-byte magic header for KokoaTalk UDP packets.
var packetMagic = [2]byte{0x4B, 0x4B} // "KK"

const protocolVersion byte = 1

// parsePacket deserializes raw UDP bytes into a KokoaPacket.
// Returns an error if the packet is malformed or the magic/version is wrong.
func parsePacket(data []byte) (*models.KokoaPacket, error) {
	const minSize = 2 + 1 + 1 + 4 + 16 + 32 // 56 bytes header
	if len(data) < minSize {
		return nil, fmt.Errorf("packet too short: %d bytes", len(data))
	}

	if data[0] != packetMagic[0] || data[1] != packetMagic[1] {
		return nil, fmt.Errorf("invalid magic bytes")
	}
	if data[2] != protocolVersion {
		return nil, fmt.Errorf("unsupported protocol version: %d", data[2])
	}

	pkt := &models.KokoaPacket{
		Version: data[2],
		Type:    models.PacketType(data[3]),
		SeqNum:  binary.BigEndian.Uint32(data[4:8]),
		Payload: data[minSize:],
	}
	copy(pkt.Magic[:], data[0:2])
	copy(pkt.IV[:], data[8:24])
	copy(pkt.HMAC[:], data[24:56])
	return pkt, nil
}

// serializePacket serializes a KokoaPacket to bytes.
func serializePacket(pkt *models.KokoaPacket) []byte {
	header := make([]byte, 56)
	copy(header[0:2], pkt.Magic[:])
	header[2] = pkt.Version
	header[3] = byte(pkt.Type)
	binary.BigEndian.PutUint32(header[4:8], pkt.SeqNum)
	copy(header[8:24], pkt.IV[:])
	copy(header[24:56], pkt.HMAC[:])
	return append(header, pkt.Payload...)
}

// handlePacket dispatches an incoming UDP packet to the appropriate handler.
func (s *ChatServer) handlePacket(addr *net.UDPAddr, data []byte) {
	pkt, err := parsePacket(data)
	if err != nil {
		log.Printf("[WARN] malformed packet from %s: %v", addr, err)
		return
	}

	switch pkt.Type {
	case models.PacketTypeJoin:
		s.handleJoin(addr, pkt)
	case models.PacketTypeLeave:
		s.handleLeave(addr, pkt)
	case models.PacketTypeMessage:
		s.handleMessage(addr, pkt)
	case models.PacketTypeHeartbeat:
		s.handleHeartbeat(addr, pkt)
	case models.PacketTypeKeyExchange:
		s.handleKeyExchange(addr, pkt)
	default:
		log.Printf("[WARN] unknown packet type 0x%02X from %s", pkt.Type, addr)
	}
}

// handleJoin registers a client when they join.
func (s *ChatServer) handleJoin(addr *net.UDPAddr, pkt *models.KokoaPacket) {
	payload, err := s.decryptPayload(pkt, "")
	if err != nil {
		log.Printf("[WARN] join decrypt failed from %s: %v", addr, err)
		return
	}

	var ctrl models.ControlPayload
	if err := json.Unmarshal(payload, &ctrl); err != nil {
		return
	}

	s.mu.Lock()
	defer s.mu.Unlock()

	addrStr := addr.String()
	client, exists := s.clients[addrStr]
	if !exists {
		client = &models.Client{
			UserID:  ctrl.UserID,
			Address: addrStr,
			Rooms:   make(map[string]bool),
		}
		s.clients[addrStr] = client
	}
	client.LastSeen = time.Now()

	if ctrl.RoomID != "" {
		client.Rooms[ctrl.RoomID] = true
		room := s.getOrCreateRoom(ctrl.RoomID)
		room.Participants[ctrl.UserID] = client
		log.Printf("[INFO] user %s joined room %s", ctrl.UserID, ctrl.RoomID)

		// Send room key to new participant
		s.sendRoomKey(addr, pkt, ctrl.RoomID, room.EncKey)

		// Notify other participants
		s.broadcastSystemMessage(ctrl.RoomID, ctrl.UserID,
			fmt.Sprintf("%s님이 입장했습니다", ctrl.UserID), client)
	} else {
		log.Printf("[INFO] user %s connected from %s", ctrl.UserID, addrStr)
	}
}

// handleLeave removes a client from a room.
func (s *ChatServer) handleLeave(addr *net.UDPAddr, pkt *models.KokoaPacket) {
	payload, err := s.decryptPayload(pkt, "")
	if err != nil {
		return
	}

	var ctrl models.ControlPayload
	if err := json.Unmarshal(payload, &ctrl); err != nil {
		return
	}

	s.mu.Lock()
	defer s.mu.Unlock()

	client, exists := s.clients[addr.String()]
	if !exists {
		return
	}

	if ctrl.RoomID != "" {
		delete(client.Rooms, ctrl.RoomID)
		if room, ok := s.rooms[ctrl.RoomID]; ok {
			delete(room.Participants, ctrl.UserID)
		}
		log.Printf("[INFO] user %s left room %s", ctrl.UserID, ctrl.RoomID)
	}
}

// handleMessage decrypts and broadcasts a chat message to all room participants.
func (s *ChatServer) handleMessage(addr *net.UDPAddr, pkt *models.KokoaPacket) {
	// First pass: get roomId without decryption to find key
	// In production, a small unencrypted header would carry roomId.
	// Here we try decryption with a server-level key first.
	payload, err := s.decryptPayload(pkt, "")
	if err != nil {
		log.Printf("[WARN] message decrypt failed from %s: %v", addr, err)
		return
	}

	var msg models.Message
	if err := json.Unmarshal(payload, &msg); err != nil {
		log.Printf("[WARN] invalid message JSON from %s: %v", addr, err)
		return
	}

	// Re-decrypt with room key if available
	s.mu.RLock()
	room, exists := s.rooms[msg.RoomID]
	s.mu.RUnlock()

	if exists && len(room.EncKey) > 0 {
		decrypted, err := s.decryptPayload(pkt, msg.RoomID)
		if err == nil {
			if err := json.Unmarshal(decrypted, &msg); err == nil {
				// Successfully decrypted with room key
			}
		}
	}

	msg.CreatedAt = time.Now()
	log.Printf("[MSG] room=%s sender=%s: %s", msg.RoomID, msg.SenderID, msg.Content)

	// Send ACK to sender
	s.sendAck(addr, pkt, msg.ID, msg.RoomID, "delivered")

	// Broadcast to all other room participants
	s.broadcastMessage(msg.RoomID, &msg, addr)

	// Persist message to DynamoDB
	go s.persistMessage(&msg)
}

// handleHeartbeat updates the client's last-seen timestamp.
func (s *ChatServer) handleHeartbeat(addr *net.UDPAddr, pkt *models.KokoaPacket) {
	s.mu.Lock()
	if client, ok := s.clients[addr.String()]; ok {
		client.LastSeen = time.Now()
	}
	s.mu.Unlock()
}

// handleKeyExchange handles room key distribution.
func (s *ChatServer) handleKeyExchange(addr *net.UDPAddr, pkt *models.KokoaPacket) {
	payload, err := s.decryptPayload(pkt, "")
	if err != nil {
		return
	}

	var ctrl models.ControlPayload
	if err := json.Unmarshal(payload, &ctrl); err != nil {
		return
	}

	s.mu.Lock()
	defer s.mu.Unlock()

	if ctrl.RoomID != "" {
		room := s.getOrCreateRoom(ctrl.RoomID)
		if ctrl.Key != "" {
			// Client is providing a key (for P2P key agreement)
			// In production: use ECDH for secure key exchange
			room.EncKey = []byte(ctrl.Key)
		} else {
			// Client is requesting the room key
			s.sendRoomKey(addr, pkt, ctrl.RoomID, room.EncKey)
		}
	}
}

// broadcastMessage sends a message to all participants in a room except the sender.
func (s *ChatServer) broadcastMessage(roomID string, msg *models.Message, senderAddr *net.UDPAddr) {
	s.mu.RLock()
	room, exists := s.rooms[roomID]
	if !exists {
		s.mu.RUnlock()
		return
	}

	// Collect recipient addresses
	var recipients []*net.UDPAddr
	for _, client := range room.Participants {
		if client.Address == senderAddr.String() {
			continue
		}
		if addr, err := net.ResolveUDPAddr("udp", client.Address); err == nil {
			recipients = append(recipients, addr)
		}
	}
	roomKey := room.EncKey
	s.mu.RUnlock()

	payload, err := json.Marshal(msg)
	if err != nil {
		return
	}

	for _, addr := range recipients {
		pkt, err := s.buildEncryptedPacket(models.PacketTypeMessage, payload, roomKey)
		if err != nil {
			continue
		}
		s.sendTo(addr, pkt)
	}
}

// broadcastSystemMessage sends a system notification to all room members.
func (s *ChatServer) broadcastSystemMessage(roomID, senderID, content string, exclude *models.Client) {
	msg := &models.Message{
		RoomID:    roomID,
		SenderID:  "system",
		Type:      models.MessageTypeSystem,
		Content:   content,
		CreatedAt: time.Now(),
	}

	payload, _ := json.Marshal(msg)
	room, exists := s.rooms[roomID]
	if !exists {
		return
	}

	for _, client := range room.Participants {
		if exclude != nil && client.UserID == exclude.UserID {
			continue
		}
		addr, err := net.ResolveUDPAddr("udp", client.Address)
		if err != nil {
			continue
		}
		pkt, err := s.buildEncryptedPacket(models.PacketTypeMessage, payload, room.EncKey)
		if err != nil {
			continue
		}
		s.sendTo(addr, pkt)
	}
}

// sendAck sends a delivery acknowledgment to the message sender.
func (s *ChatServer) sendAck(addr *net.UDPAddr, origPkt *models.KokoaPacket, msgID, roomID, status string) {
	ack := models.AckPayload{
		MessageID: msgID,
		RoomID:    roomID,
		Status:    status,
	}
	payload, _ := json.Marshal(ack)

	s.mu.RLock()
	var roomKey []byte
	if room, ok := s.rooms[roomID]; ok {
		roomKey = room.EncKey
	}
	s.mu.RUnlock()

	pkt, err := s.buildEncryptedPacket(models.PacketTypeAck, payload, roomKey)
	if err != nil {
		return
	}
	s.sendTo(addr, pkt)
}

// sendRoomKey sends the room's AES key to a newly joined client.
func (s *ChatServer) sendRoomKey(addr *net.UDPAddr, origPkt *models.KokoaPacket, roomID string, key []byte) {
	ctrl := models.ControlPayload{
		RoomID: roomID,
		Key:    fmt.Sprintf("%x", key),
	}
	payload, _ := json.Marshal(ctrl)

	// Key exchange packet is sent with server key (bootstrapping)
	pkt, err := s.buildEncryptedPacket(models.PacketTypeKeyExchange, payload, nil)
	if err != nil {
		return
	}
	s.sendTo(addr, pkt)
}

// buildEncryptedPacket creates a signed and encrypted KokoaPacket.
func (s *ChatServer) buildEncryptedPacket(
	pktType models.PacketType,
	payload []byte,
	roomKey []byte,
) ([]byte, error) {
	iv, err := encryption.GenerateIV()
	if err != nil {
		return nil, err
	}

	encKey := s.serverKey
	hmacKey := encryption.DeriveRoomHMACKey(encKey)
	if len(roomKey) == 32 {
		encKey = roomKey
		hmacKey = encryption.DeriveRoomHMACKey(roomKey)
	}

	encrypted, err := encryption.Encrypt(payload, encKey, iv[:])
	if err != nil {
		return nil, err
	}

	// Build data to sign: header fields + encrypted payload
	seqNum := s.nextSeq()
	headerBytes := make([]byte, 8)
	headerBytes[0] = packetMagic[0]
	headerBytes[1] = packetMagic[1]
	headerBytes[2] = protocolVersion
	headerBytes[3] = byte(pktType)
	binary.BigEndian.PutUint32(headerBytes[4:8], seqNum)
	dataToSign := append(append(headerBytes, iv[:]...), encrypted...)
	sig := encryption.ComputeHMAC(dataToSign, hmacKey)

	pkt := &models.KokoaPacket{
		Magic:   packetMagic,
		Version: protocolVersion,
		Type:    pktType,
		SeqNum:  seqNum,
		IV:      iv,
		HMAC:    sig,
		Payload: encrypted,
	}
	return serializePacket(pkt), nil
}

// decryptPayload verifies HMAC and decrypts a packet's payload.
// roomID is used to look up the room key; empty string uses server key.
func (s *ChatServer) decryptPayload(pkt *models.KokoaPacket, roomID string) ([]byte, error) {
	encKey := s.serverKey
	if roomID != "" {
		s.mu.RLock()
		if room, ok := s.rooms[roomID]; ok && len(room.EncKey) == 32 {
			encKey = room.EncKey
		}
		s.mu.RUnlock()
	}
	hmacKey := encryption.DeriveRoomHMACKey(encKey)

	// Rebuild signed data for verification
	headerBytes := make([]byte, 8)
	copy(headerBytes[0:2], pkt.Magic[:])
	headerBytes[2] = pkt.Version
	headerBytes[3] = byte(pkt.Type)
	binary.BigEndian.PutUint32(headerBytes[4:8], pkt.SeqNum)
	dataToVerify := append(append(headerBytes, pkt.IV[:]...), pkt.Payload...)

	if !encryption.VerifyHMAC(dataToVerify, hmacKey, pkt.HMAC) {
		return nil, fmt.Errorf("HMAC verification failed")
	}

	return encryption.Decrypt(pkt.Payload, encKey, pkt.IV[:])
}
