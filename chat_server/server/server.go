// Package server implements the KokoaTalk UDP chat server.
//
// Protocol overview:
//   - UDP transport for low-latency messaging
//   - AES-256-CBC per-room encryption
//   - HMAC-SHA256 packet authentication
//   - Per-room key rotation support
//   - Heartbeat-based presence detection
package server

import (
	"context"
	"encoding/json"
	"log"
	"net"
	"sync"
	"sync/atomic"
	"time"

	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/service/dynamodb"
	"github.com/aws/aws-sdk-go-v2/service/dynamodb/types"
	"github.com/kokoa-talk/chat-server/encryption"
	"github.com/kokoa-talk/chat-server/models"
)

const (
	maxUDPPacketSize     = 65507
	heartbeatTimeout     = 60 * time.Second
	cleanupInterval      = 30 * time.Second
	messagesTable        = "kokoa-messages"
)

// ChatServer is the main KokoaTalk UDP chat server.
type ChatServer struct {
	conn      *net.UDPConn
	clients   map[string]*models.Client // addr -> client
	rooms     map[string]*models.Room   // roomId -> room
	mu        sync.RWMutex
	serverKey []byte        // AES-256 server-level key
	seqNum    atomic.Uint32 // monotonically increasing packet sequence number
	dynamo    *dynamodb.Client
}

// New creates a new ChatServer bound to the given address (e.g., ":9000").
func New(addr string, dynamoClient *dynamodb.Client) (*ChatServer, error) {
	udpAddr, err := net.ResolveUDPAddr("udp", addr)
	if err != nil {
		return nil, err
	}
	conn, err := net.ListenUDP("udp", udpAddr)
	if err != nil {
		return nil, err
	}

	serverKey, err := encryption.GenerateRoomKey()
	if err != nil {
		conn.Close()
		return nil, err
	}

	s := &ChatServer{
		conn:      conn,
		clients:   make(map[string]*models.Client),
		rooms:     make(map[string]*models.Room),
		serverKey: serverKey,
		dynamo:    dynamoClient,
	}
	return s, nil
}

// Serve starts accepting UDP packets. It blocks until ctx is cancelled.
func (s *ChatServer) Serve(ctx context.Context) error {
	log.Printf("[INFO] KokoaTalk chat server listening on %s", s.conn.LocalAddr())

	go s.cleanupLoop(ctx)

	buf := make([]byte, maxUDPPacketSize)
	for {
		select {
		case <-ctx.Done():
			return ctx.Err()
		default:
		}

		// Set a read deadline so we can check ctx cancellation regularly
		if err := s.conn.SetReadDeadline(time.Now().Add(1 * time.Second)); err != nil {
			return err
		}

		n, addr, err := s.conn.ReadFromUDP(buf)
		if err != nil {
			if netErr, ok := err.(net.Error); ok && netErr.Timeout() {
				continue
			}
			log.Printf("[ERROR] read error: %v", err)
			continue
		}

		// Copy packet data and process in a goroutine
		pkt := make([]byte, n)
		copy(pkt, buf[:n])
		go s.handlePacket(addr, pkt)
	}
}

// Close gracefully shuts down the server.
func (s *ChatServer) Close() {
	_ = s.conn.Close()
}

// getOrCreateRoom returns an existing room or creates a new one with a fresh key.
// Caller must hold s.mu write lock.
func (s *ChatServer) getOrCreateRoom(roomID string) *models.Room {
	if room, ok := s.rooms[roomID]; ok {
		return room
	}
	key, err := encryption.GenerateRoomKey()
	if err != nil {
		key = s.serverKey // fallback
	}
	room := &models.Room{
		ID:           roomID,
		Participants: make(map[string]*models.Client),
		EncKey:       key,
	}
	s.rooms[roomID] = room
	return room
}

// nextSeq returns and increments the global packet sequence number.
func (s *ChatServer) nextSeq() uint32 {
	return s.seqNum.Add(1)
}

// sendTo writes a raw packet to the given UDP address.
func (s *ChatServer) sendTo(addr *net.UDPAddr, pkt []byte) {
	if _, err := s.conn.WriteToUDP(pkt, addr); err != nil {
		log.Printf("[WARN] send to %s failed: %v", addr, err)
	}
}

// persistMessage saves a message to DynamoDB asynchronously.
func (s *ChatServer) persistMessage(msg *models.Message) {
	if s.dynamo == nil {
		return
	}

	contentJSON, _ := json.Marshal(msg)

	item := map[string]types.AttributeValue{
		"id":        &types.AttributeValueMemberS{Value: msg.ID},
		"roomId":    &types.AttributeValueMemberS{Value: msg.RoomID},
		"senderId":  &types.AttributeValueMemberS{Value: msg.SenderID},
		"type":      &types.AttributeValueMemberS{Value: string(msg.Type)},
		"content":   &types.AttributeValueMemberS{Value: msg.Content},
		"createdAt": &types.AttributeValueMemberS{Value: msg.CreatedAt.UTC().Format(time.RFC3339)},
		"data":      &types.AttributeValueMemberS{Value: string(contentJSON)},
	}

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if _, err := s.dynamo.PutItem(ctx, &dynamodb.PutItemInput{
		TableName: aws.String(messagesTable),
		Item:      item,
	}); err != nil {
		log.Printf("[WARN] failed to persist message %s: %v", msg.ID, err)
	}
}

// cleanupLoop periodically removes stale clients that have not sent a heartbeat.
func (s *ChatServer) cleanupLoop(ctx context.Context) {
	ticker := time.NewTicker(cleanupInterval)
	defer ticker.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			s.cleanupStaleClients()
		}
	}
}

func (s *ChatServer) cleanupStaleClients() {
	threshold := time.Now().Add(-heartbeatTimeout)
	s.mu.Lock()
	defer s.mu.Unlock()

	for addr, client := range s.clients {
		if client.LastSeen.Before(threshold) {
			log.Printf("[INFO] removing stale client %s (%s)", client.UserID, addr)
			// Remove from all rooms
			for roomID := range client.Rooms {
				if room, ok := s.rooms[roomID]; ok {
					delete(room.Participants, client.UserID)
				}
			}
			delete(s.clients, addr)
		}
	}
}
