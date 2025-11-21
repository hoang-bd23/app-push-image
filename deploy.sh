#!/bin/bash
# Deployment script for S3 File Uploader to EC2

set -e

echo "========================================="
echo "S3 File Uploader - Deployment Script"
echo "========================================="

# Configuration
APP_DIR="/home/ec2-user/file-uploader-app"
APP_NAME="file-uploader"
SYSTEMD_SERVICE="/etc/systemd/system/${APP_NAME}.service"

echo "Step 1: Installing Python and dependencies..."
sudo yum update -y
sudo yum install python3 python3-pip git -y

echo "Step 2: Creating application directory..."
sudo mkdir -p $APP_DIR
sudo chown ec2-user:ec2-user $APP_DIR

echo "Step 3: Copying application files..."
# Assuming files are already copied to the server
cd $APP_DIR
pip3 install --user -r requirements.txt

echo "Step 4: Setting up environment variables..."
if [ ! -f ".env" ]; then
    echo "WARNING: .env file not found!"
    echo "Please create .env file with your AWS credentials:"
    echo "  cp .env.example .env"
    echo "  nano .env"
fi

echo "Step 5: Creating systemd service..."
sudo tee $SYSTEMD_SERVICE > /dev/null <<EOF
[Unit]
Description=S3 File Uploader Flask Application
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=$APP_DIR
Environment="PATH=/home/ec2-user/.local/bin:/usr/local/bin:/usr/bin"
ExecStart=/usr/bin/python3 $APP_DIR/app.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

echo "Step 6: Starting the service..."
sudo systemctl daemon-reload
sudo systemctl enable $APP_NAME
sudo systemctl restart $APP_NAME

echo ""
echo "========================================="
echo "Deployment Complete!"
echo "========================================="
echo ""
echo "Service status:"
sudo systemctl status $APP_NAME --no-pager
echo ""
echo "To view logs:"
echo "  sudo journalctl -u $APP_NAME -f"
echo ""
echo "Application should be running on port 5000"
echo "========================================="
