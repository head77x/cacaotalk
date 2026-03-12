package config

import "os"

// ServerConfig holds runtime configuration for the chat server.
type ServerConfig struct {
	UDPAddr       string
	AWSRegion     string
	DynamoTable   string
	LogLevel      string
	MaxPacketSize int
}

// Load reads configuration from environment variables with sensible defaults.
func Load() *ServerConfig {
	return &ServerConfig{
		UDPAddr:       getEnv("CHAT_UDP_ADDR", ":9000"),
		AWSRegion:     getEnv("AWS_REGION", "ap-northeast-2"),
		DynamoTable:   getEnv("DYNAMO_MESSAGES_TABLE", "kokoa-messages"),
		LogLevel:      getEnv("LOG_LEVEL", "info"),
		MaxPacketSize: 65507,
	}
}

func getEnv(key, def string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return def
}
