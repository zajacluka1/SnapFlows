using System;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using SnipCanvas.Security;

namespace SnipCanvas;

internal static partial class SelfTest
{
    public static void SecurityPrimitivesCheck()
    {
        try
        {
            var loaded = TrustedAssemblyLoader.LoadApplicationAssembly();
            if (!string.Equals(loaded.FullName, typeof(TrustedAssemblyLoader).Assembly.FullName, StringComparison.Ordinal))
                throw new InvalidOperationException("The trusted assembly loader returned an unexpected assembly.");

            byte[] key = Enumerable.Range(0, 32).Select(i => (byte)i).ToArray();
            byte[] nonce = Enumerable.Range(0, 12).Select(i => (byte)(i + 1)).ToArray();
            byte[] plaintext = System.Text.Encoding.UTF8.GetBytes("authenticated application payload");
            byte[] associatedData = System.Text.Encoding.UTF8.GetBytes("security-primitives-test");
            var encrypted = ChaCha20Poly1305PayloadCodec.Encrypt(key, nonce, plaintext, associatedData);
            byte[] decoded = ChaCha20Poly1305PayloadCodec.Decrypt(key, nonce, encrypted.Ciphertext, encrypted.Tag, associatedData);
            if (!plaintext.SequenceEqual(decoded))
                throw new InvalidOperationException("ChaCha20-Poly1305 round-trip changed the plaintext.");

            byte[] invalidTag = (byte[])encrypted.Tag.Clone();
            invalidTag[0] ^= 0x80;
            bool rejected = false;
            try
            {
                _ = ChaCha20Poly1305PayloadCodec.Decrypt(key, nonce, encrypted.Ciphertext, invalidTag, associatedData);
            }
            catch (CryptographicException) { rejected = true; }
            if (!rejected)
                throw new InvalidOperationException("Tampered authentication tag was not rejected.");

            File.WriteAllText("security-primitives-test-result.txt",
                "PASS: Assembly.Load resolved only the application assembly; ChaCha20-Poly1305 encryption/decryption round-trip passed; modified authentication tag was rejected.");
        }
        catch (Exception ex)
        {
            File.WriteAllText("security-primitives-test-result.txt", ex.ToString());
            Environment.ExitCode = 1;
        }
    }
}
