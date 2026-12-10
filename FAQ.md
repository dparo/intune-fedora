## FAQ — How do I fix Intune Portal error `4kv4v` after sign-in on Fedora 45?

### Symptoms

In the WebKit sign-in window opened by `intune-portal`, the error appears immediately after you
submit your Microsoft account credentials, before you receive a two-factor authentication (2FA)
prompt. You can't complete sign-in.

```text
Correlation Id: 3fe62308-de57-4cb5-a176-74e8d9ca85c6
Timestamp: 2026-12-09T17:46:45.000Z
DPTI: 09cf576bc3f863664af243ac1197d02913fa9439f53e8b53fd6acb60276fda52
Message: An unexpected error occurred.
Tag: 4kv4v
Code: 0
```

### Cause

Intune needs a working connection to the desktop's Secret Service, which it uses to store sign-in
data. In this Fedora 45 case, sign-in failed while **oo7**, Fedora 45's new default Secret Service
provider, was active. Switching to **GNOME Keyring** resolved the issue.
[Fedora 45 Secret Service change](https://fedoraproject.org/wiki/Changes/oo7_Secrets_Service_Provider)

### Fix

1. **Check which keyring is active.** Run this without `sudo` from a terminal in the same desktop
   session where you launch Intune.

   ```sh
   busctl --user status org.freedesktop.secrets
   ```

   If the `Exe=` line shows `/usr/libexec/oo7-daemon`, oo7 is the active provider and this
   workaround may apply.

2. **Close Intune, disable oo7, and install GNOME Keyring.**

   ```sh
   systemctl --user disable --now oo7-daemon.service
   sudo dnf install gnome-keyring gnome-keyring-pam
   ```

3. **Log out of the desktop and log back in with your password.** Then store and retrieve a
   throwaway secret to verify that the keyring works.

   ```sh
   printf '%s' 'test-value' |
     secret-tool store --label='Intune keyring test' application intune-portal-test

   secret-tool lookup application intune-portal-test
   ```

   The lookup should print `test-value`.

4. **Verify that GNOME Keyring is serving requests.**

   ```sh
   busctl --user status org.freedesktop.secrets
   ```

   The `Exe=` line should show `/usr/bin/gnome-keyring-daemon`. If oo7 is still active, D-Bus may
   have started it on demand. Mask the oo7 user service, start GNOME Keyring, and repeat the test.

   ```sh
   systemctl --user mask --now oo7-daemon.service
   systemctl --user start gnome-keyring-daemon.service
   ```

5. **Remove the test secret and retry Intune sign-in.** Reopen `intune-portal` and submit your
   credentials. If your organization requires 2FA, you should now be able to reach the prompt and
   finish signing in.

   ```sh
   secret-tool clear application intune-portal-test
   ```

### Additional resources

- [Intune on Linux — troubleshooting the `4kv4v` keyring error](https://github.com/hiaror/intune-linux-4kv4v-keyring-fix)
