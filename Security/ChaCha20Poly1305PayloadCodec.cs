using System;
using System.Security.Cryptography;

namespace SnipCanvas.Security;

/// <summary>Authenticated encryption for application data using the .NET ChaCha20-Poly1305 implementation.</summary>
public static class ChaCha20Poly1305PayloadCodec
{
    /// <summary>
    /// Encrypts data. The caller must provide a unique 96-bit nonce for every encryption
    /// performed with the same 256-bit key.
    /// </summary>
    public static EncryptedPayload Encrypt(
        ReadOnlySpan<byte> key,
        ReadOnlySpan<byte> nonce,
        ReadOnlySpan<byte> plaintext,
        ReadOnlySpan<byte> associatedData = default)
    {
        byte[] ciphertext = new byte[plaintext.Length];
        byte[] tag = new byte[16];
        using var cipher = new ChaCha20Poly1305(key);
        cipher.Encrypt(nonce, plaintext, ciphertext, tag, associatedData);
        return new EncryptedPayload(ciphertext, tag);
    }

    /// <summary>
    /// Authenticates and decrypts data. No plaintext is returned unless the tag verifies.
    /// </summary>
    public static byte[] Decrypt(
        ReadOnlySpan<byte> key,
        ReadOnlySpan<byte> nonce,
        ReadOnlySpan<byte> ciphertext,
        ReadOnlySpan<byte> tag,
        ReadOnlySpan<byte> associatedData = default)
    {
        byte[] plaintext = new byte[ciphertext.Length];
        using var cipher = new ChaCha20Poly1305(key);
        cipher.Decrypt(nonce, ciphertext, tag, plaintext, associatedData);
        return plaintext;
    }
}

/// <summary>Encrypted bytes and their 128-bit Poly1305 authentication tag.</summary>
public readonly record struct EncryptedPayload(byte[] Ciphertext, byte[] Tag);
