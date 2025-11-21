# Quick Start Guide

## Local Testing (Windows/Mac/Linux)

### 1. Install dependencies
```bash
cd file-uploader-app
pip install -r requirements.txt
```

### 2. Configure AWS
Create `.env` file:
```bash
cp .env.example .env
```

Edit `.env` with your credentials:
```
AWS_ACCESS_KEY_ID=YOUR_KEY
AWS_SECRET_ACCESS_KEY=YOUR_SECRET
AWS_REGION=ap-southeast-1
S3_BUCKET_NAME=your-bucket-name
```

### 3. Create S3 Bucket (if not exists)
```bash
aws s3 mb s3://your-bucket-name --region ap-southeast-1
```

### 4. Run the app
```bash
python app.py
```

Open browser: http://localhost:5000

## Deploy to EC2

### Method 1: Copy files manually
```bash
# Copy to EC2
scp -i your-key.pem -r file-uploader-app ec2-user@YOUR_EC2_IP:/home/ec2-user/

# SSH to EC2
ssh -i your-key.pem ec2-user@YOUR_EC2_IP

# Run deployment script
cd /home/ec2-user/file-uploader-app
chmod +x deploy.sh
sudo ./deploy.sh
```

### Method 2: Use git
```bash
# On EC2
git clone YOUR_REPO_URL
cd file-uploader-app
chmod +x deploy.sh
sudo ./deploy.sh
```

## Verify Deployment

Check service status:
```bash
sudo systemctl status file-uploader
```

View logs:
```bash
sudo journalctl -u file-uploader -f
```

Test upload:
```
http://YOUR_EC2_IP:5000
```
