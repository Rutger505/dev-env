#!/bin/bash
set -e

# The headless agent VM has no Omarchy
[[ -d /usr/share/omarchy ]] || exit 0

# Omarchy's notification service drops notifications while a fullscreen window is focused
# (straight to history), with no setting for it. Patch that check out of the packaged file
# after every Omarchy update; Do Not Disturb keeps working.
sudo install -Dm755 /dev/stdin /usr/local/lib/dev-env/notifications-fullscreen <<'EOF'
#!/bin/sh
file=/usr/share/omarchy/shell/plugins/notifications/Delivery.js
sed -i 's/if (!doNotDisturb && !fullscreen) return ""/if (!doNotDisturb) return ""/' "$file"
if ! grep -q 'if (!doNotDisturb) return ""' "$file"; then
  echo "dev-env: Omarchy changed $file, notifications stay hidden in fullscreen; update install/notifications-fullscreen.sh" >&2
  exit 1
fi
EOF

sudo tee /etc/pacman.d/hooks/dev-env-notifications-fullscreen.hook >/dev/null <<'EOF'
[Trigger]
Type = Path
Operation = Install
Operation = Upgrade
Target = usr/share/omarchy/shell/plugins/notifications/Delivery.js

[Action]
Description = Showing notifications over fullscreen windows...
When = PostTransaction
Exec = /usr/local/lib/dev-env/notifications-fullscreen
EOF

sudo /usr/local/lib/dev-env/notifications-fullscreen
