// Package encryption provides AES-256-CBC encryption and HMAC-SHA256 signing
// for the KokoaTalk UDP chat protocol.
package encryption

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/hmac"
	"crypto/rand"
	"crypto/sha256"
	"errors"
	"io"
)

// Encrypt encrypts plaintext using AES-256-CBC with the given key and IV.
// The key must be exactly 32 bytes (AES-256).
// The IV must be exactly 16 bytes (AES block size).
// Returns the ciphertext (padded to block size via PKCS7).
func Encrypt(plaintext, key, iv []byte) ([]byte, error) {
	if len(key) != 32 {
		return nil, errors.New("AES-256 requires a 32-byte key")
	}
	if len(iv) != aes.BlockSize {
		return nil, errors.New("IV must be 16 bytes")
	}

	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, err
	}

	padded := pkcs7Pad(plaintext, aes.BlockSize)
	ciphertext := make([]byte, len(padded))
	mode := cipher.NewCBCEncrypter(block, iv)
	mode.CryptBlocks(ciphertext, padded)
	return ciphertext, nil
}

// Decrypt decrypts AES-256-CBC ciphertext with the given key and IV.
func Decrypt(ciphertext, key, iv []byte) ([]byte, error) {
	if len(key) != 32 {
		return nil, errors.New("AES-256 requires a 32-byte key")
	}
	if len(iv) != aes.BlockSize {
		return nil, errors.New("IV must be 16 bytes")
	}
	if len(ciphertext)%aes.BlockSize != 0 {
		return nil, errors.New("ciphertext length is not a multiple of block size")
	}

	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, err
	}

	plaintext := make([]byte, len(ciphertext))
	mode := cipher.NewCBCDecrypter(block, iv)
	mode.CryptBlocks(plaintext, ciphertext)

	return pkcs7Unpad(plaintext)
}

// GenerateIV creates a cryptographically secure random 16-byte IV.
func GenerateIV() ([16]byte, error) {
	var iv [16]byte
	if _, err := io.ReadFull(rand.Reader, iv[:]); err != nil {
		return iv, err
	}
	return iv, nil
}

// GenerateRoomKey creates a cryptographically secure random 32-byte AES-256 key.
func GenerateRoomKey() ([]byte, error) {
	key := make([]byte, 32)
	if _, err := io.ReadFull(rand.Reader, key); err != nil {
		return nil, err
	}
	return key, nil
}

// ComputeHMAC computes HMAC-SHA256 of data using key.
// Returns a 32-byte digest.
func ComputeHMAC(data, key []byte) [32]byte {
	h := hmac.New(sha256.New, key)
	h.Write(data)
	var result [32]byte
	copy(result[:], h.Sum(nil))
	return result
}

// VerifyHMAC verifies an HMAC-SHA256 digest in constant time.
func VerifyHMAC(data, key []byte, expected [32]byte) bool {
	computed := ComputeHMAC(data, key)
	return hmac.Equal(computed[:], expected[:])
}

// DeriveRoomHMACKey derives a separate HMAC key from the room encryption key
// using SHA-256, so the same key material is not reused for both encryption
// and authentication.
func DeriveRoomHMACKey(roomKey []byte) []byte {
	h := sha256.New()
	h.Write([]byte("KokoaTalk-HMAC-v1"))
	h.Write(roomKey)
	return h.Sum(nil)
}

// pkcs7Pad pads plaintext to a multiple of blockSize using PKCS#7.
func pkcs7Pad(data []byte, blockSize int) []byte {
	padding := blockSize - len(data)%blockSize
	padded := make([]byte, len(data)+padding)
	copy(padded, data)
	for i := len(data); i < len(padded); i++ {
		padded[i] = byte(padding)
	}
	return padded
}

// pkcs7Unpad removes PKCS#7 padding.
func pkcs7Unpad(data []byte) ([]byte, error) {
	if len(data) == 0 {
		return nil, errors.New("empty data")
	}
	padding := int(data[len(data)-1])
	if padding > aes.BlockSize || padding == 0 {
		return nil, errors.New("invalid PKCS7 padding")
	}
	for _, b := range data[len(data)-padding:] {
		if int(b) != padding {
			return nil, errors.New("invalid PKCS7 padding")
		}
	}
	return data[:len(data)-padding], nil
}
