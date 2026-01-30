#!/bin/bash
# Polymarket Sports Arbitrage Bot - DigitalOcean Auto-Setup Script
# Run this on your fresh Ubuntu 22.04 droplet

echo "=========================================="
echo "Polymarket Sports Bot - Auto Setup"
echo "=========================================="
echo ""

# Update system
echo "📦 Step 1/6: Updating system packages..."
apt update && apt upgrade -y

# Install Python and dependencies
echo "🐍 Step 2/6: Installing Python 3.11..."
apt install -y python3 python3-pip python3-venv git curl wget nano

# Create bot directory
echo "📁 Step 3/6: Creating bot directory..."
mkdir -p /root/polymarket-bot
cd /root/polymarket-bot

# Install Python packages
echo "📚 Step 4/6: Installing Python packages..."
echo "This will take 3-5 minutes..."

pip3 install --break-system-packages \
    py-clob-client>=0.20.0 \
    web3>=6.0.0 \
    anthropic>=0.18.0 \
    sentence-transformers>=2.2.0 \
    numpy>=1.24.0 \
    pandas>=2.0.0 \
    aiohttp>=3.9.0 \
    asyncio-throttle>=1.0.0 \
    python-json-logger>=2.0.0

# Create systemd service
echo "⚙️  Step 5/6: Creating systemd service..."
cat > /etc/systemd/system/polymarket-bot.service << 'EOF'
[Unit]
Description=Polymarket Sports Arbitrage Bot
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/root/polymarket-bot
ExecStart=/usr/bin/python3 /root/polymarket-bot/sports_arbitrage_bot.py
Restart=always
RestartSec=10
StandardOutput=append:/root/polymarket-bot/bot.log
StandardError=append:/root/polymarket-bot/bot_error.log

[Install]
WantedBy=multi-user.target
EOF

# Setup cron job for periodic scans
echo "⏰ Step 6/6: Setting up scheduled scans..."
cat > /root/polymarket-bot/run_scan.sh << 'EOF'
#!/bin/bash
cd /root/polymarket-bot
/usr/bin/python3 sports_arbitrage_bot.py >> /root/polymarket-bot/scan.log 2>&1
EOF

chmod +x /root/polymarket-bot/run_scan.sh

# Add cron job (every 30 minutes)
(crontab -l 2>/dev/null; echo "*/30 * * * * /root/polymarket-bot/run_scan.sh") | crontab -

echo ""
echo "✅ Setup Complete!"
echo ""
echo "=========================================="
echo "Next Steps:"
echo "=========================================="
echo ""
echo "1. Upload your bot files to /root/polymarket-bot/"
echo "   - sports_arbitrage_bot.py"
echo "   - config.json (with your API keys)"
echo ""
echo "2. Test the bot:"
echo "   cd /root/polymarket-bot"
echo "   python3 sports_arbitrage_bot.py"
echo ""
echo "3. Enable 24/7 auto-run:"
echo "   systemctl enable polymarket-bot"
echo "   systemctl start polymarket-bot"
echo ""
echo "4. Check bot status:"
echo "   systemctl status polymarket-bot"
echo ""
echo "5. View logs:"
echo "   tail -f /root/polymarket-bot/bot.log"
echo ""
echo "=========================================="
