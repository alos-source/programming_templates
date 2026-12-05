# Windows 11 Credential Storage & Handling Reference

Use this reference whenever a Windows 11 desktop app (.NET or Python) stores or handles passwords, API keys, OAuth tokens, or connection secrets.

## 1. Approved Storage Mechanisms

Store secrets in OS-managed, user-scoped storage — **never** in plaintext JSON/INI/YAML configs, `.env` files inside `%ProgramFiles%`, Base64 "obfuscation", or homegrown encryption with hardcoded keys.

| Stack | Packaging | Recommended Mechanism | Notes |
| :--- | :--- | :--- | :--- |
| **Python** (PySide6 / Tkinter) | Any | `keyring` (Windows Credential Manager backend) | Stores entries per Windows user in Credential Manager (`CredWrite`/`CredRead`). |
| **.NET** (WinUI 3) | Packaged (MSIX) | `Windows.Security.Credentials.PasswordVault` | Native WinRT vault backed by Windows Credential Manager. |
| **.NET** (WinUI 3 / WPF) | Unpackaged | Windows Credential Manager or **DPAPI** (`ProtectedData.Protect`) | For DPAPI, use `DataProtectionScope.CurrentUser` and store encrypted blobs under `%LocalAppData%\<AppName>\`. |

## 2. Key Naming & Profile Isolation

Namespace keys by application and active profile/environment so `PROD`/`TEST` or `Home`/`Work` profiles never collide:

```text
Service / Target:  <AppName>:<ProfileOrEnv>
Account / Key:     <CredentialPurpose>   (e.g. "api_token", "smtp_password")
```

- Omit `<ProfileOrEnv>` only if the app has no profiles or target environments (`<AppName>`).

## 3. UI & Runtime Hygiene

- **Masked inputs:** Always mask secret fields (`PasswordBox` in WinUI 3/WPF, `QLineEdit.EchoMode.Password` in PySide6, `show="*"` in Tkinter). Provide an explicit reveal toggle if users need to inspect input.
- **No secret leakage:** Never write passwords, tokens, `Authorization` headers, or full connection strings to logs (even at `DEBUG`), error dialogs, crash reports, or the "Systeminfo kopieren" clipboard payload.
- **Lifecycle & recovery:**
  - Provide a clear action to remove stored credentials (sign-out, "Forget credentials", or deleting a profile).
  - If a credential is missing or DPAPI decryption fails (e.g., data copied from another Windows account/machine), log a non-sensitive warning and prompt the user to re-enter credentials instead of crashing.
- **In-memory minimization:** Keep secrets only as long as needed; avoid caching plaintext credentials inside general settings objects that get serialized to disk.

## 4. Minimal Examples

### Python (`keyring`)
```python
import keyring

SERVICE_NAME = "MyDesktopApp:prod"

keyring.set_password(SERVICE_NAME, "api_token", token)
token = keyring.get_password(SERVICE_NAME, "api_token")
keyring.delete_password(SERVICE_NAME, "api_token")
```

### .NET (DPAPI `CurrentUser` for Unpackaged Apps)
```csharp
using System.Security.Cryptography;
using System.Text;

byte[] plainBytes = Encoding.UTF8.GetBytes(secret);
byte[] protectedBytes = ProtectedData.Protect(plainBytes, optionalEntropy: null, DataProtectionScope.CurrentUser);

// Later, to decrypt:
byte[] restoredBytes = ProtectedData.Unprotect(protectedBytes, optionalEntropy: null, DataProtectionScope.CurrentUser);
string restoredSecret = Encoding.UTF8.GetString(restoredBytes);
```
