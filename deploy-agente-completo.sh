#!/bin/bash

#####################################################################
# 🚀 SCRIPT AUTOMATIZADO: Deploy Completo del Agente Fer
# Solo necesitas ejecutar esto UNA vez
#####################################################################

set -e

echo "════════════════════════════════════════════════════════════"
echo "  INICIANDO DEPLOY AUTOMÁTICO DEL AGENTE FER"
echo "════════════════════════════════════════════════════════════"

# ───────────────────────────────────────────────────────────────
# PASO 1: Configurar Git
# ───────────────────────────────────────────────────────────────

cd /Users/truki/whatsapp-agentkit

echo ""
echo "📋 PASO 1/5: Configurando Git..."

git config user.email "ceo@truki.mx"
git config user.name "Ray Truki"

if ! git rev-parse --git-dir > /dev/null 2>&1; then
    git init
    echo "✅ Git inicializado"
else
    echo "✅ Git ya existe"
fi

git add .
git commit -m "Deploy automatizado del agente Fer - $(date)" || echo "⚠️  Sin cambios nuevos"

git branch -M main 2>/dev/null || true

echo "✅ Git configurado"

# ───────────────────────────────────────────────────────────────
# PASO 2: Crear archivo de instrucciones para GitHub
# ───────────────────────────────────────────────────────────────

echo ""
echo "📋 PASO 2/5: Preparando para GitHub..."

cat > /tmp/github-instructions.txt << 'EOF'
════════════════════════════════════════════════════════════════
  ⚠️  ACCIÓN MANUAL REQUERIDA EN GITHUB
════════════════════════════════════════════════════════════════

1. Abre GitHub: https://github.com
2. Inicia sesión con tu cuenta
3. Click en ➕ (arriba a la derecha) → "New repository"
4. Nombre: whatsapp-agentkit
5. Click "Create repository"
6. GitHub te mostrará dos opciones. ELIGE:
   "...or push an existing repository from the command line"
7. Copia los comandos que aparecen (algo como):
   git remote add origin https://github.com/TU_USERNAME/whatsapp-agentkit.git
   git push -u origin main

8. Pega esos comandos en tu terminal (esta ventana)

Mientras espero, continúa con el siguiente paso en otra terminal...
════════════════════════════════════════════════════════════════
EOF

cat /tmp/github-instructions.txt
echo ""
read -p "Presiona ENTER una vez que hayas hecho push a GitHub..."

# ───────────────────────────────────────────────────────────────
# PASO 3: Configurar variables de entorno
# ───────────────────────────────────────────────────────────────

echo ""
echo "📋 PASO 3/5: Configurando variables de entorno..."

# Crear .env si no existe
if [ ! -f .env ]; then
    cp .env.example .env 2>/dev/null || true
fi

echo ""
echo "ℹ️  NECESITO INFORMACIÓN PARA CONTINUAR:"
echo ""
read -p "¿Deseas configurar Meta Cloud API ahora? (s/n): " setup_meta

if [[ $setup_meta == "s" || $setup_meta == "S" ]]; then
    echo ""
    echo "Meta Cloud API - Obtén estos datos en https://developers.facebook.com"
    echo ""
    read -p "META_ACCESS_TOKEN: " meta_token
    read -p "META_PHONE_NUMBER_ID: " meta_phone_id
    read -p "META_BUSINESS_ACCOUNT_ID: " meta_biz_id

    # Actualizar .env
    sed -i '' 's|WHATSAPP_PROVIDER=twilio|WHATSAPP_PROVIDER=meta|g' .env
    sed -i '' "s|ANTHROPIC_API_KEY=.*|ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY:-sk-ant-...}|g" .env

    # Agregar Meta variables
    cat >> .env << EOF

# ── Meta Cloud API ──────────────────────────────────────────
WHATSAPP_PROVIDER=meta
META_ACCESS_TOKEN=${meta_token}
META_PHONE_NUMBER_ID=${meta_phone_id}
META_VERIFY_TOKEN=truki-verify-token-2024
META_BUSINESS_ACCOUNT_ID=${meta_biz_id}
EOF

    echo "✅ Configuración Meta guardada"
else
    echo "⏭️  Saltando Meta por ahora (puedes configurar después)"
fi

# ───────────────────────────────────────────────────────────────
# PASO 4: Push final a GitHub
# ───────────────────────────────────────────────────────────────

echo ""
echo "📋 PASO 4/5: Push final a GitHub..."

if git remote get-url origin >/dev/null 2>&1; then
    git add .
    git commit -m "Configure Meta Cloud API" || true
    git push origin main
    echo "✅ Código pusheado a GitHub"
else
    echo "⚠️  Git remote no configurado. Necesitas hacerlo manualmente."
fi

# ───────────────────────────────────────────────────────────────
# PASO 5: Instrucciones para Railway
# ───────────────────────────────────────────────────────────────

echo ""
echo "════════════════════════════════════════════════════════════"
echo "  ✅ CASI LISTO"
echo "════════════════════════════════════════════════════════════"
echo ""
echo "Próximos pasos:"
echo ""
echo "1️⃣  Railway - Deploy automático:"
echo "   • Ve a: https://railway.app"
echo "   • Click "New Project" → "Deploy from GitHub""
echo "   • Conecta tu GitHub"
echo "   • Selecciona: whatsapp-agentkit"
echo "   • Railway te dará una URL pública (cópiala)"
echo ""
echo "2️⃣  Meta - Configurar Webhook:"
echo "   • Ve a: https://developers.facebook.com"
echo "   • Tu app → WhatsApp → Configuración"
echo "   • Webhook URL: https://TU_URL_RAILWAY/webhook"
echo "   • Verify Token: truki-verify-token-2024"
echo ""
echo "3️⃣  WhatsApp - Activar Sandbox:"
echo "   • En Meta, busca "sandbox" en WhatsApp settings"
echo "   • Envía el mensaje "join ..." desde tu WhatsApp"
echo ""
echo "4️⃣  Prueba:"
echo "   • Envía un mensaje a tu número de WhatsApp"
echo "   • Fer debería responder en 3-5 segundos ✨"
echo ""
echo "════════════════════════════════════════════════════════════"
echo "  🚀 ¡LISTO! El agente está preparado para WhatsApp"
echo "════════════════════════════════════════════════════════════"
