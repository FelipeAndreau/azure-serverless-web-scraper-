#!/bin/bash
set -e

echo "Starting VM setup for Azure Scraper..."

# Update system
apt-get update
apt-get upgrade -y

# Install Python and dependencies
apt-get install -y python3-pip python3-venv git curl unzip

# Install scraping tools
pip3 install scrapy selenium beautifulsoup4 requests azure-storage-blob azure-storage-queue lxml

# Install Chrome (for Selenium)
wget -q -O - https://dl-ssl.google.com/linux/linux_signing_key.pub | apt-key add -
echo "deb http://dl.google.com/linux/chrome/deb/ stable main" >> /etc/apt/sources.list.d/google-chrome.list
apt-get update
apt-get install -y google-chrome-stable

# Install ChromeDriver
CHROMEDRIVER_VERSION=$(curl -sS chromedriver.storage.googleapis.com/LATEST_RELEASE)
wget -N https://chromedriver.storage.googleapis.com/$CHROMEDRIVER_VERSION/chromedriver_linux64.zip
unzip chromedriver_linux64.zip
mv chromedriver /usr/local/bin/
chmod +x /usr/local/bin/chromedriver
rm chromedriver_linux64.zip

# Create working directory
mkdir -p /opt/scraper
chown azureuser:azureuser /opt/scraper

# Set environment variable for storage connection
# This will be passed via cloud-init template
echo "export AZURE_STORAGE_CONNECTION_STRING='${storage_connection_string}'" >> /home/azureuser/.bashrc

# Create systemd service for scraper worker
cat > /etc/systemd/system/scraper-worker.service <<EOF
[Unit]
Description=Azure Scraper Worker
After=network.target

[Service]
Type=simple
User=azureuser
WorkingDirectory=/opt/scraper
Environment="AZURE_STORAGE_CONNECTION_STRING=${storage_connection_string}"
ExecStart=/usr/bin/python3 /opt/scraper/heavy_scraper.py
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

echo "VM setup complete!"
echo "Don't forget to upload heavy_scraper.py to /opt/scraper/"
