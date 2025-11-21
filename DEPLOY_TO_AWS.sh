#!/bin/bash
# Deployment Guide: Deploy Flask App to AWS Dev Environment

# ====================================================================
# STEP 1: Copy files from Windows to Bastion (from your local machine)
# ====================================================================

# From PowerShell on Windows:
# cd C:\Users\Hoang\Desktop\New folder\aws-pj
# scp -i ssh-key-4-dev.pem -r file-uploader-app ec2-user@54.251.2.202:/home/ec2-user/

# ====================================================================
# STEP 2: SSH to Bastion
# ====================================================================

# ssh -i ssh-key-4-dev.pem ec2-user@54.251.2.202

# ====================================================================
# STEP 3: Copy files from Bastion to App Instance (run on Bastion)
# ====================================================================

# Copy SSH key to bastion (if not already done)
# Then from bastion:
scp -r /home/ec2-user/file-uploader-app ec2-user@10.0.11.254:/home/ec2-user/

# ====================================================================
# STEP 4: SSH to App Instance from Bastion
# ====================================================================

ssh ec2-user@10.0.11.254

# ====================================================================
# STEP 5: Setup Environment on App Instance
# ====================================================================

cd /home/ec2-user/file-uploader-app

# Install Python and pip
sudo yum update -y
sudo yum install python3 python3-pip -y

# Install Python packages
pip3 install --user -r requirements.txt

# ====================================================================
# STEP 6: Create .env file with AWS credentials
# ====================================================================

cat > .env << 'EOF'
# AWS Credentials (REPLACE WITH YOUR ACTUAL CREDENTIALS)
AWS_ACCESS_KEY_ID=YOUR_AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY=YOUR_AWS_SECRET_ACCESS_KEY
AWS_REGION=ap-southeast-1

# S3 Bucket Name (REPLACE WITH YOUR BUCKET NAME)
S3_BUCKET_NAME=your-bucket-name

# Flask Secret Key (GENERATE NEW KEY: python -c "import secrets; print(secrets.token_hex(32))")
SECRET_KEY=your-secret-key-here
EOF

# IMPORTANT: Replace the placeholders above with your actual credentials!
# You can find your credentials in the rootkey.csv file (DO NOT COMMIT THIS FILE)

# ====================================================================
# STEP 7: Test run Flask app
# ====================================================================

python3 app.py

# Test in browser (from bastion or via ALB):
# http://10.0.11.254:5000 (from bastion)
# or http://safeorders-dev-alb-682175070.ap-southeast-1.elb.amazonaws.com

# Press Ctrl+C to stop

# ====================================================================
# STEP 8: Create systemd service for auto-start
# ====================================================================

sudo tee /etc/systemd/system/file-uploader.service > /dev/null << 'EOF'
[Unit]
Description=S3 File Uploader Flask Application
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/home/ec2-user/file-uploader-app
Environment="PATH=/home/ec2-user/.local/bin:/usr/local/bin:/usr/bin"
ExecStart=/usr/bin/python3 /home/ec2-user/file-uploader-app/app.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# ====================================================================
# STEP 9: Start and enable service
# ====================================================================

sudo systemctl daemon-reload
sudo systemctl enable file-uploader
sudo systemctl start file-uploader

# Check status
sudo systemctl status file-uploader

# View logs
sudo journalctl -u file-uploader -f

# ====================================================================
# STEP 10: Verify deployment
# ====================================================================

# Test from bastion:
curl http://10.0.11.254:5000/health

# Test from browser (ALB):
# http://safeorders-dev-alb-682175070.ap-southeast-1.elb.amazonaws.com

# ====================================================================
# Troubleshooting
# ====================================================================

# View logs:
# sudo journalctl -u file-uploader -n 50

# Restart service:
# sudo systemctl restart file-uploader

# Stop service:
# sudo systemctl stop file-uploader

# Check if app is listening on port 5000:
# sudo netstat -tlnp | grep 5000
