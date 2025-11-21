# S3 File Uploader

Simple Flask application to upload images and files to AWS S3 bucket.

## Features

- Upload images (PNG, JPG, JPEG, GIF)
- Upload documents (PDF, TXT, DOC, DOCX, XLSX, CSV)
- View list of uploaded files
- File validation (type and size)
- Plain HTML interface (CSS will be added via CI/CD)

## Prerequisites

- Python 3.8+
- AWS Account with S3 bucket
- AWS credentials (Access Key ID and Secret Access Key)

## Setup Instructions

### 1. Install Dependencies

```bash
cd file-uploader-app
pip install -r requirements.txt
```

### 2. Configure AWS Credentials

Create a `.env` file in the project root (copy from `.env.example`):

```bash
cp .env.example .env
```

Edit `.env` and add your AWS credentials:

```
AWS_ACCESS_KEY_ID=your_access_key_id
AWS_SECRET_ACCESS_KEY=your_secret_access_key
AWS_REGION=ap-southeast-1
S3_BUCKET_NAME=your-bucket-name
SECRET_KEY=your-secret-key
```

### 3. Create S3 Bucket

Make sure you have created an S3 bucket in your AWS account:

```bash
aws s3 mb s3://your-bucket-name --region ap-southeast-1
```

### 4. Run the Application

```bash
python app.py
```

The application will be available at: http://localhost:5000

## Usage

1. **Upload Files**: Go to http://localhost:5000 and select a file to upload
2. **View Files**: Click "View Uploaded Files" to see all uploaded files
3. **Health Check**: Visit http://localhost:5000/health to check app status

## File Restrictions

- **Allowed types**: PNG, JPG, JPEG, GIF, PDF, TXT, DOC, DOCX, XLSX, CSV
- **Maximum size**: 16 MB

## Deployment to EC2

### Option 1: Manual Deployment

1. Copy files to EC2:
```bash
scp -r file-uploader-app ec2-user@YOUR_EC2_IP:/home/ec2-user/
```

2. SSH to EC2 and install dependencies:
```bash
ssh ec2-user@YOUR_EC2_IP
cd file-uploader-app
sudo yum install python3-pip -y
pip3 install -r requirements.txt
```

3. Create .env file with AWS credentials

4. Run the app:
```bash
python3 app.py
```

### Option 2: Use Systemd Service

Create a systemd service file `/etc/systemd/system/file-uploader.service`:

```ini
[Unit]
Description=S3 File Uploader Flask App
After=network.target

[Service]
User=ec2-user
WorkingDirectory=/home/ec2-user/file-uploader-app
Environment="PATH=/usr/local/bin"
ExecStart=/usr/bin/python3 /home/ec2-user/file-uploader-app/app.py
Restart=always

[Install]
WantedBy=multi-user.target
```

Enable and start the service:
```bash
sudo systemctl daemon-reload
sudo systemctl enable file-uploader
sudo systemctl start file-uploader
sudo systemctl status file-uploader
```

## API Endpoints

- `GET /` - Home page with upload form
- `POST /upload` - Upload file endpoint
- `GET /files` - List uploaded files
- `GET /health` - Health check endpoint

## Security Notes

⚠️ **Important**: This is a basic implementation without authentication. For production use:

1. Add user authentication
2. Use IAM roles instead of access keys on EC2
3. Enable HTTPS
4. Add rate limiting
5. Implement CORS if needed
6. Use environment-specific configurations

## Future Enhancements

- [ ] Add CSS styling via CI/CD
- [ ] User authentication
- [ ] File download functionality
- [ ] Image preview
- [ ] Progress bar for uploads
- [ ] Multiple file upload
- [ ] File deletion feature

## License

MIT
PS C:\Users\Hoang\Desktop\New folder\aws-pj> python -c "import secrets; print(secrets.token_hex(32))"
9c6ec4f33fae857ba98c1cdb317b8946860c00c952df9f2aa7be440d46dc71e4