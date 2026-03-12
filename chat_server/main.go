// KokoaTalk Chat Server
//
// A high-performance, encrypted UDP chat server for the KokoaTalk messenger.
// Messages are encrypted with AES-256-CBC per room and authenticated with HMAC-SHA256.
//
// Usage:
//
//	./chat-server -addr :9000 -region ap-northeast-2
package main

import (
	"context"
	"flag"
	"log"
	"os"
	"os/signal"
	"syscall"

	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/dynamodb"
	"github.com/kokoa-talk/chat-server/server"
)

func main() {
	addr := flag.String("addr", ":9000", "UDP address to listen on")
	region := flag.String("region", "ap-northeast-2", "AWS region for DynamoDB")
	flag.Parse()

	// Configure AWS SDK
	cfg, err := config.LoadDefaultConfig(context.Background(),
		config.WithRegion(*region),
	)
	if err != nil {
		log.Printf("[WARN] AWS config failed: %v — DynamoDB persistence disabled", err)
	}

	var dynamoClient *dynamodb.Client
	if err == nil {
		dynamoClient = dynamodb.NewFromConfig(cfg)
		log.Printf("[INFO] DynamoDB client initialized (region: %s)", *region)
	}

	chatServer, err := server.New(*addr, dynamoClient)
	if err != nil {
		log.Fatalf("[FATAL] failed to start chat server: %v", err)
	}
	defer chatServer.Close()

	// Graceful shutdown on SIGTERM / SIGINT
	ctx, cancel := context.WithCancel(context.Background())
	sigCh := make(chan os.Signal, 1)
	signal.Notify(sigCh, syscall.SIGINT, syscall.SIGTERM)

	go func() {
		sig := <-sigCh
		log.Printf("[INFO] received signal %s, shutting down...", sig)
		cancel()
	}()

	if err := chatServer.Serve(ctx); err != nil && err != context.Canceled {
		log.Fatalf("[FATAL] server error: %v", err)
	}

	log.Println("[INFO] chat server stopped")
}
