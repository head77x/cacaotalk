package models

import "time"

// MessageType represents the type of a chat message.
type MessageType string

const (
	MessageTypeText    MessageType = "text"
	MessageTypeImage   MessageType = "image"
	MessageTypeVideo   MessageType = "video"
	MessageTypeAudio   MessageType = "audio"
	MessageTypeFile    MessageType = "file"
	MessageTypeSticker MessageType = "sticker"
	MessageTypeSystem  MessageType = "system"
)

// PacketType represents the type of UDP packet.
type PacketType byte

const (
	PacketTypeMessage     PacketType = 0x01
	PacketTypeAck         PacketType = 0x02
	PacketTypeHeartbeat   PacketType = 0x03
	PacketTypeJoin        PacketType = 0x04
	PacketTypeLeave       PacketType = 0x05
	PacketTypeKeyExchange PacketType = 0x06
	PacketTypeError       PacketType = 0xFF
)

// KokoaPacket is the UDP packet structure for KokoaTalk chat protocol.
//
// Binary format:
//
//	[2]  Magic bytes: 0x4B 0x4B ("KK")
//	[1]  Version: 1
//	[1]  PacketType
//	[4]  Sequence number (big-endian uint32)
//	[16] AES-256-CBC IV
//	[32] HMAC-SHA256 signature
//	[N]  AES-256-CBC encrypted JSON payload
type KokoaPacket struct {
	Magic     [2]byte
	Version   byte
	Type      PacketType
	SeqNum    uint32
	IV        [16]byte
	HMAC      [32]byte
	Payload   []byte // encrypted
}

// Message is the decrypted payload of a chat message packet.
type Message struct {
	ID          string      `json:"id"`
	RoomID      string      `json:"roomId"`
	SenderID    string      `json:"senderId"`
	SenderName  string      `json:"senderName"`
	Type        MessageType `json:"type"`
	Content     string      `json:"content"`
	MediaURL    string      `json:"mediaUrl,omitempty"`
	CreatedAt   time.Time   `json:"createdAt"`
	ReadCount   int         `json:"readCount"`
}

// Client represents a connected UDP client.
type Client struct {
	UserID  string
	Address string // "ip:port"
	Rooms   map[string]bool
	LastSeen time.Time
}

// Room represents a chat room.
type Room struct {
	ID           string
	Participants map[string]*Client // userID -> client
	EncKey       []byte             // AES-256 room encryption key (32 bytes)
}

// ControlPayload is used for join/leave/key-exchange packets.
type ControlPayload struct {
	UserID string `json:"userId"`
	RoomID string `json:"roomId,omitempty"`
	Key    string `json:"key,omitempty"` // hex-encoded AES key for key exchange
}

// AckPayload is sent back to confirm message delivery.
type AckPayload struct {
	MessageID string `json:"messageId"`
	RoomID    string `json:"roomId"`
	Status    string `json:"status"` // "delivered" | "error"
}
