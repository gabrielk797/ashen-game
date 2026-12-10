#!/bin/bash
# .devcontainer/setup-godot.sh
set -euo pipefail

GODOT_VERSION="4.3"
GODOT_CHANNEL="stable"
ARCH="x86_64"  # Codespaces roda em x86_64

echo "📦 Instalando dependências..."
apt-get update && apt-get install -y --no-install-recommends \
    wget unzip ca-certificates \
    libfreetype6 libfontconfig1 libx11-6 libxcursor1 \
    libxrandr2 libxi6 libxxf86vm1 libgl1 mesa-utils

echo "⬇️ Baixando Godot ${GODOT_VERSION} headless..."
cd /tmp
wget -q "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-${GODOT_CHANNEL}/Godot_v${GODOT_VERSION}-${GODOT_CHANNEL}_linux.${ARCH}.zip" \
    -O godot.zip
unzip -q godot.zip
mv "Godot_v${GODOT_VERSION}-${GODOT_CHANNEL}_linux.${ARCH}" /usr/local/bin/godot
chmod +x /usr/local/bin/godot

echo "⬇️ Baixando Export Templates..."
wget -q "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-${GODOT_CHANNEL}/Godot_v${GODOT_VERSION}-${GODOT_CHANNEL}_export_templates.tpz" \
    -O /tmp/templates.tpz
mkdir -p ~/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_CHANNEL}
unzip -q /tmp/templates.tpz -d ~/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_CHANNEL}/

echo "✅ Godot pronto: $(godot --version)"
