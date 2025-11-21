import os
from flask import Flask, render_template, request, redirect, url_for, flash, jsonify
from werkzeug.utils import secure_filename
import boto3
from botocore.exceptions import ClientError
from dotenv import load_dotenv
from datetime import datetime

# Load environment variables
load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv('SECRET_KEY', 'dev-secret-key-change-in-production')

# AWS S3 Configuration
AWS_ACCESS_KEY_ID = os.getenv('AWS_ACCESS_KEY_ID')
AWS_SECRET_ACCESS_KEY = os.getenv('AWS_SECRET_ACCESS_KEY')
AWS_REGION = os.getenv('AWS_REGION', 'ap-southeast-1')
S3_BUCKET_NAME = os.getenv('S3_BUCKET_NAME')

# File upload configuration
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif', 'pdf', 'txt', 'doc', 'docx', 'xlsx', 'csv'}
MAX_FILE_SIZE = 16 * 1024 * 1024  # 16MB

# Initialize S3 client
s3_client = boto3.client(
    's3',
    aws_access_key_id=AWS_ACCESS_KEY_ID,
    aws_secret_access_key=AWS_SECRET_ACCESS_KEY,
    region_name=AWS_REGION
)


def allowed_file(filename):
    """Check if file extension is allowed"""
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS


def upload_file_to_s3(file, bucket_name, object_name=None):
    """
    Upload a file to S3 bucket
    
    :param file: File to upload
    :param bucket_name: Bucket to upload to
    :param object_name: S3 object name. If not specified, file.filename is used
    :return: True if file was uploaded, else False
    """
    if object_name is None:
        object_name = file.filename

    # Add timestamp to avoid filename conflicts
    timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
    filename, ext = os.path.splitext(object_name)
    object_name = f"{filename}_{timestamp}{ext}"

    try:
        s3_client.upload_fileobj(
            file,
            bucket_name,
            object_name,
            ExtraArgs={'ContentType': file.content_type}
        )
        return True, object_name
    except ClientError as e:
        print(f"Error uploading file: {e}")
        return False, None


def list_s3_files(bucket_name):
    """List all files in S3 bucket"""
    try:
        response = s3_client.list_objects_v2(Bucket=bucket_name)
        if 'Contents' in response:
            files = []
            for obj in response['Contents']:
                files.append({
                    'name': obj['Key'],
                    'size': obj['Size'],
                    'last_modified': obj['LastModified'].strftime('%Y-%m-%d %H:%M:%S')
                })
            return files
        return []
    except ClientError as e:
        print(f"Error listing files: {e}")
        return []


@app.route('/')
def index():
    """Home page with upload form"""
    return render_template('index.html')


@app.route('/upload', methods=['POST'])
def upload_file():
    """Handle file upload"""
    # Check if file is present in request
    if 'file' not in request.files:
        flash('No file selected', 'error')
        return redirect(url_for('index'))
    
    file = request.files['file']
    
    # Check if user selected a file
    if file.filename == '':
        flash('No file selected', 'error')
        return redirect(url_for('index'))
    
    # Validate file
    if not allowed_file(file.filename):
        flash(f'Invalid file type. Allowed types: {", ".join(ALLOWED_EXTENSIONS)}', 'error')
        return redirect(url_for('index'))
    
    # Check file size
    file.seek(0, os.SEEK_END)
    file_size = file.tell()
    file.seek(0)
    
    if file_size > MAX_FILE_SIZE:
        flash(f'File too large. Maximum size: {MAX_FILE_SIZE / (1024*1024)}MB', 'error')
        return redirect(url_for('index'))
    
    # Secure filename
    filename = secure_filename(file.filename)
    
    # Upload to S3
    success, s3_filename = upload_file_to_s3(file, S3_BUCKET_NAME, filename)
    
    if success:
        flash(f'File "{s3_filename}" uploaded successfully!', 'success')
        return render_template('success.html', filename=s3_filename, bucket=S3_BUCKET_NAME)
    else:
        flash('Error uploading file to S3', 'error')
        return redirect(url_for('index'))


@app.route('/files')
def list_files():
    """List all uploaded files"""
    files = list_s3_files(S3_BUCKET_NAME)
    return render_template('files.html', files=files, bucket=S3_BUCKET_NAME)


@app.route('/health')
def health():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'bucket': S3_BUCKET_NAME,
        'region': AWS_REGION
    })


if __name__ == '__main__':
    # Check if S3 bucket is configured
    if not S3_BUCKET_NAME:
        print("ERROR: S3_BUCKET_NAME not set in environment variables")
        print("Please create a .env file with your AWS credentials")
        exit(1)
    
    print(f"Starting Flask app...")
    print(f"S3 Bucket: {S3_BUCKET_NAME}")
    print(f"AWS Region: {AWS_REGION}")
    app.run(host='0.0.0.0', port=5000, debug=True)
