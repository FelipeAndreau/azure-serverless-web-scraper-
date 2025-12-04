#!/bin/bash
# Setup script para configurar la VM Spot manualmente
# Este script se ejecuta UNA VEZ para configurar la VM

set -e

echo "=== Azure Scraper VM Setup ==="

# Verificar que se ejecuta como root
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (sudo)"
  exit 1
fi

# Update system
echo "Updating system..."
apt-get update
apt-get upgrade -y

# Install Python
echo "Installing Python..."
apt-get install -y python3-pip python3-venv git curl unzip

# Install scraping dependencies
echo "Installing scraping tools..."
pip3 install scrapy selenium beautifulsoup4 requests azure-storage-blob azure-storage-queue lxml

# Install Chrome for Selenium
echo "Installing Chrome..."
wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | apt-key add -
echo "deb http://dl.google.com/linux/chrome/deb/ stable main" >> /etc/apt/sources.list.d/google-chrome.list
apt-get update
apt-get install -y google-chrome-stable

# Install ChromeDriver
echo "Installing ChromeDriver..."
CHROMEDRIVER_VERSION=$(curl -sS chromedriver.storage.googleapis.com/LATEST_RELEASE)
wget -N https://chromedriver.storage.googleapis.com/$CHROMEDRIVER_VERSION/chromedriver_linux64.zip
unzip -o chromedriver_linux64.zip
mv chromedriver /usr/local/bin/
chmod +x /usr/local/bin/chromedriver
rm chromedriver_linux64.zip

# Create working directory
echo "Creating working directory..."
mkdir -p /opt/scraper
chown azureuser:azureuser /opt/scraper

# Prompt for storage connection string
echo ""
echo "=== Configuration Required ==="
echo "Please enter your Azure Storage Connection String:"
read -r STORAGE_CONN

# Save to environment
echo "export AZURE_STORAGE_CONNECTION_STRING='$STORAGE_CONN'" >> /home/azureuser/.bashrc
echo "export AZURE_STORAGE_CONNECTION_STRING='$STORAGE_CONN'" >> /etc/environment

# Create systemd service
echo "Creating systemd service..."
cat > /etc/systemd/system/scraper-worker.service <<EOF
[Unit]
Description=Azure Scraper Worker
After=network.target

[Service]
Type=simple
User=azureuser
WorkingDirectory=/opt/scraper
Environment="AZURE_STORAGE_CONNECTION_STRING=$STORAGE_CONN"
ExecStart=/usr/bin/python3 /opt/scraper/heavy_scraper.py
Restart=no
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

# Enable service
systemctl daemon-reload
systemctl enable scraper-worker.service

echo ""
echo "=== Setup Complete! ==="
echo ""
echo "Next steps:"
echo "1. Upload heavy_scraper.py to /opt/scraper/"
echo "   Example: scp heavy_scraper.py azureuser@<VM_IP>:/opt/scraper/"
echo ""
echo "2. Start the scraper service:"
echo "   sudo systemctl start scraper-worker"
echo ""
echo "3. Check status:"
echo "   sudo systemctl status scraper-worker"
echo ""
echo "4. View logs:"
echo "   sudo journalctl -u scraper-worker -f"
echo ""
