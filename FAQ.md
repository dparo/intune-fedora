## FAQ — How do I fix Intune Portal error `4kv4v` on Fedora 45?

### Symptoms

The WebKit sign-in window opened by `intune-portal` shows this error immediately after you submit
your Microsoft account credentials, before the two-factor authentication (2FA) prompt appears.
Sign-in stops at the error page.

```text
Correlation Id: 3fe62308-de57-4cb5-a176-74e8d9ca85c6
Timestamp: 2026-12-09T17:46:45.000Z
DPTI: 09cf576bc3f863664af243ac1197d02913fa9439f53e8b53fd6acb60276fda52
Message: An unexpected error occurred.
Tag: 4kv4v
Code: 0
```

### Check which keyring Intune is using

Intune's sign-in depends on the Secret Service provider running in your session. The provider can
vary by distribution, spin, and session configuration. In testing, sign-in failed with **oo7** on
Fedora 45 and with **KWallet's `ksecretd`** in KDE Plasma. Sign-in worked in **Sway with GNOME
Keyring**.

Microsoft's official Linux enrollment requirements list **Ubuntu Desktop 24.04 or 26.04 LTS** and
**Red Hat Enterprise Linux 9 or 10**, with a **GNOME graphical desktop environment**. The steps
below document a workaround for Fedora 45 based on the observed keyring behavior.

From a terminal in the same desktop session where you run Intune, run this without `sudo`:

```sh
busctl --user status org.freedesktop.secrets
```

| If `Exe=` ends in      | Active provider                                  |
| ---------------------- | ------------------------------------------------ |
| `oo7-daemon`           | oo7, Fedora 45's default Secret Service provider |
| `ksecretd`             | KDE's KWallet Secret Service provider            |
| `gnome-keyring-daemon` | GNOME Keyring                                    |

### Switch to GNOME Keyring and retry

1. **Close Intune and install GNOME Keyring.**

   ```sh
   sudo dnf install gnome-keyring gnome-keyring-pam
   ```

2. **Stop the current provider from claiming `org.freedesktop.secrets`.**

   - **oo7:** Disable its user service.

     ```sh
     systemctl --user disable --now oo7-daemon.service
     ```

     If oo7 returns after you log back in, mask the service to prevent it from being started on
     demand.

     ```sh
     systemctl --user mask --now oo7-daemon.service
     ```

   - **KWallet (`ksecretd`):** In KWallet settings, turn off **Use KWallet for the Secret Service
     interface**.

3. **Log out of the desktop and log back in with your password.** Run the `busctl` command again. If
   it reports that the name has no owner, start GNOME Keyring and check again.

   ```sh
   systemctl --user start gnome-keyring-daemon.service
   busctl --user status org.freedesktop.secrets
   ```

   Confirm that `Exe=` ends in `gnome-keyring-daemon` before retrying Intune.

4. **Test that you can store and retrieve a secret.** The lookup should print `test-value`.

   ```sh
   printf '%s' 'test-value' |
     secret-tool store --label='Intune keyring test' application intune-portal-test

   secret-tool lookup application intune-portal-test
   secret-tool clear application intune-portal-test
   ```

5. **Reopen `intune-portal` and sign in.** If your organization requires 2FA, you should now reach
   the prompt and be able to complete sign-in.

### Additional resources

- [Microsoft Learn — Enroll a Linux device in Intune](https://learn.microsoft.com/en-us/intune/user-help/enrollment/enroll-linux)
- [Fedora 45 — oo7 Secret Service provider](https://fedoraproject.org/wiki/Changes/oo7_Secrets_Service_Provider)
- [KDE — KWallet's Secret Service interface setting](https://bugs.kde.org/show_bug.cgi?id=504693)
- [Intune on Linux — Troubleshooting the `4kv4v` keyring error](https://github.com/hiaror/intune-linux-4kv4v-keyring-fix)
