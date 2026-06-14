#!/bin/bash
set -e

echo "🧹 Pre-cleaning existing structures..."
podman pod rm -f ai-ecosystem 2>/dev/null || true

echo "📦 Step 1: Compiling Custom Multi-Profile Ollama Image (Baking weights)..."
podman build -t localhost/ollama-custom:latest ./ollama

echo "🎨 Step 2: Compiling Customized Open WebUI Asset Layer..."
podman build -t localhost/webui-custom:latest ./webui

echo "🚀 Step 3: Provisioning the Shared Pod Capsule Network Boundary..."
# Creates a unified pod wrapper. Maps 8080 internally to 3000 externally on your Mac.
podman pod create \
  --name ai-ecosystem \
  -p 11434:11434 \
  -p 3000:8080

echo "🤖 Step 4: Spawning Ollama Container Engine inside the Pod..."
# Mounts a dedicated named volume inside the stable VM storage space to bypass host permission blocks
podman run -d \
  --pod ai-ecosystem \
  --name ollama-engine \
  -v ollama-storage:/root/.ollama \
  --restart always \
  localhost/ollama-custom:latest

echo "🖥️ Step 5: Spawning Open WebUI Dashboard inside the Pod..."
podman run -d \
  --pod ai-ecosystem \
  --name open-webui-dashboard \
  -v open-webui-storage:/app/backend/data \
  --restart always \
  localhost/webui-custom:latest

echo "⏳ Allowing backend services 15 seconds to synchronize databases..."
sleep 15

echo "📊 Verifying Ecosystem Health Matrix:"
podman ps --filter pod=ai-ecosystem

echo "========================================================="
echo "✨ DEPLOYMENT COMPLETE! YOUR PLATFORM IS LIVE!"
echo "📍 Browser Dashboard Target: http://localhost:3000"
echo "========================================================="