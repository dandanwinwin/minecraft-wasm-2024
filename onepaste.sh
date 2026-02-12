mkdir -p minecraft-wasm-2024/bridge/config
mkdir -p minecraft-wasm-2024/paper-server/plugins
mkdir -p minecraft-wasm-2024/paper-server/world
mkdir -p minecraft-wasm-2024/fabric-server/mods
mkdir -p minecraft-wasm-2024/fabric-server/world
mkdir -p minecraft-wasm-2024/launcher
mkdir -p minecraft-wasm-2024/docker

# bridge config
cat > minecraft-wasm-2024/bridge/config/bridge-config.json << 'EOF'
{
  "serverType": "paper",
  "serverHost": "127.0.0.1",
  "serverPort": 25565,
  "bridgePort": 8081,
  "useWebRTC": true,
  "maxPlayers": 50,
  "logConnections": true
}
EOF

# eula
echo "eula=true" > minecraft-wasm-2024/paper-server/eula.txt
echo "eula=true" > minecraft-wasm-2024/fabric-server/eula.txt

# paper server.properties
cat > minecraft-wasm-2024/paper-server/server.properties << 'EOF'
server-port=25565
online-mode=false
enable-command-block=true
motd=WASM 1.20.4 Server (Paper)
EOF

# fabric server.properties
cat > minecraft-wasm-2024/fabric-server/server.properties << 'EOF'
server-port=25566
online-mode=false
motd=WASM 1.20.4 Server (Fabric)
EOF

# ops.json (auto admin)
cat > minecraft-wasm-2024/paper-server/ops.json << 'EOF'
[
  {
    "uuid": "00000000-0000-0000-0000-000000000000",
    "name": "dandanfunfunwinw",
    "level": 4
  }
]
EOF

cat > minecraft-wasm-2024/fabric-server/ops.json << 'EOF'
[
  {
    "uuid": "00000000-0000-0000-0000-000000000000",
    "name": "dandanfunfunwinw",
    "level": 4
  }
]
EOF

# start scripts
echo "#!/bin/bash
java -Xmx2G -jar server.jar nogui" > minecraft-wasm-2024/paper-server/start.sh

echo "#!/bin/bash
java -Xmx2G -jar server.jar nogui" > minecraft-wasm-2024/fabric-server/start.sh

# launcher files
cat > minecraft-wasm-2024/launcher/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
<title>WASM Minecraft Launcher</title>
<meta charset="utf-8">
</head>
<body>
<h1>Unofficial Minecraft 1.20.4 WASM Launcher</h1>
<p>Client WASM files must be added manually.</p>

launcher-config.js</script>
</body>
</html>
EOF

cat > minecraft-wasm-2024/launcher/launcher-config.js << 'EOF'
window.LauncherConfig = {
  username: "dandanfunfunwinw",
  connect: "ws://YOUR_HOST:8081",
  autoLogin: true
};
EOF

echo "body { font-family: sans-serif; background: #222; color: #eee; text-align: center; padding-top: 40px; }" > minecraft-wasm-2024/launcher/style.css

# Dockerfiles
cat > minecraft-wasm-2024/docker/Dockerfile.paper << 'EOF'
FROM openjdk:17-slim

WORKDIR /app

COPY paper-server ./server
COPY bridge ./bridge

EXPOSE 8081
EXPOSE 25565

CMD ["bash", "-c", "cd bridge && ./bridge-binary & cd ../server && ./start.sh"]
EOF

cat > minecraft-wasm-2024/docker/Dockerfile.fabric << 'EOF'
FROM openjdk:17-slim

WORKDIR /app

COPY fabric-server ./server
COPY bridge ./bridge

EXPOSE 8081
EXPOSE 25566

CMD ["bash", "-c", "cd bridge && ./bridge-binary & cd ../server && ./start.sh"]
EOF

# entrypoint
cat > minecraft-wasm-2024/docker/entrypoint.sh << 'EOF'
#!/bin/bash
chmod +x bridge/bridge-binary
chmod +x paper-server/start.sh
chmod +x fabric-server/start.sh
EOF

# railway config
cat > minecraft-wasm-2024/docker/railway.json << 'EOF'
{
  "build": {
    "builder": "dockerfile",
    "dockerfilePath": "docker/Dockerfile.paper"
  },
  "deploy": {
    "restartPolicyType": "ON_FAILURE"
  }
}
EOF

# readme
cat > minecraft-wasm-2024/README.md << 'EOF'
This is a legal, asset-free template for deploying an unofficial
WebAssembly-powered Minecraft 1.20.4 environment.

You must add your own:
- Paper/Fabric server jars
- WASM client files
- Assets
- Bridge binary

Auto-OP configured for: dandanfunfunwinw
EOF

echo "🎉 Project generated successfully!"
