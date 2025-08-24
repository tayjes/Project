# 📁 Cloud Storage App

A full-stack cloud storage application built with **FastAPI** (Python backend) and **Flutter** (mobile frontend). Upload, download, and manage your files from anywhere with secure JWT authentication.

## 🚀 Features

- 🔐 **Secure Authentication** - JWT-based login/signup system
- 📤 **File Upload** - Upload any file type to cloud storage
- 📥 **File Download** - Download and view files on your device
- 📋 **File Management** - Browse all uploaded files with metadata
- 🎨 **Modern UI** - Beautiful Flutter interface with loading animations
- ☁️ **Cloud Ready** - Easily deployable to cloud platforms

## 🏗️ Project Structure


cloud-storage-app/
├── backend/ # FastAPI Python backend
│ ├── main.py  # Main FastAPI application
│ ├── auth.py  # Authentication routes
│ ├── files.py  # File upload/download routes
│ ├── database.py  # MongoDB connection
│ ├── utils.py  # JWT utilities
│ └── requirements.txt # Python dependencies
└── frontend/ # Flutter mobile app
├── lib/
│ ├── main.dart # App entry point
│ ├── login.dart # Login screen
│ ├── sign.dart # Signup screen
│ ├── home.dart # File management screen
│ └── apikey.dart # API service layer
├── assets/ # Lottie animations
└── pubspec.yaml # Flutter dependencies

## 🛠️ Backend Dependencies (Python)

### Core Requirements (`requirements.txt`)

fastapi
0.104.1uvicorn0.24.0
python-multipart==0.0.6
python-jose[cryptography]==3.3.0
passlib[bcrypt]
1.7.4pymongo4.6.0

### Package Details

| Package | Version | Purpose |
|---------|---------|---------|
| **fastapi** | 0.104.1 | Modern web framework for building APIs |
| **uvicorn** | 0.24.0 | ASGI web server for running FastAPI |
| **python-multipart** | 0.0.6 | Handle file uploads and form data |
| **python-jose[cryptography]** | 3.3.0 | JWT token creation and validation |
| **passlib[bcrypt]** | 1.7.4 | Password hashing and verification |
| **pymongo** | 4.6.0 | MongoDB database driver |

## 📱 Frontend Dependencies (Flutter)

### Core Dependencies (`pubspec.yaml`)

dependencies:
flutter:
sdk: flutter
http: ^1.1.0
path_provider: ^2.1.1
file_picker: ^6.1.1
open_file: ^3.3.2
lottie: ^2.7.0
flutter_advanced_drawer: ^1.3.5

### Package Details

| Package | Version | Purpose |
|---------|---------|---------|
| **http** | ^1.1.0 | HTTP requests to FastAPI backend |
| **path_provider** | ^2.1.1 | Access device file system paths |
| **file_picker** | ^6.1.1 | Pick files from device storage |
| **open_file** | ^3.3.2 | Open downloaded files with system apps |
| **lottie** | ^2.7.0 | Beautiful loading animations |
| **flutter_advanced_drawer** | ^1.3.5 | Animated navigation drawer |

## ⚙️ Installation & Setup

### Backend Setup

1. **Clone the repository**

git clone <repository-url>
cd cloud-storage-app/backend

2. **Create virtual environment**

python -m venv venv
source venv/bin/activate # On Windows: venv\Scripts\activate

3. **Install dependencies**

pip install -r requirements.txt

4. **Set up MongoDB**
- Install MongoDB locally OR use MongoDB Atlas (cloud)
- Update database connection in `database.py`

5. **Run the server**

uvicorn main:app --reload --host 0.0.0.0 --port 8000

### Frontend Setup

1. **Navigate to frontend directory**

cd cloud-storage-app/frontend

2. **Install Flutter dependencies**

flutter pub get

3. **Update API URL**
- Open `lib/apikey.dart`
- Update `backendBase` to your backend URL

4. **Run the app**

flutter run

## 🌐 API Endpoints

### Authentication
- `POST /signup` - Create new user account
- `POST /login` - User login with JWT token

### File Management
- `POST /upload/` - Upload file to server
- `GET /files/` - List all uploaded files
- `GET /view/{filename}` - Download specific file

## 🔧 Environment Variables

### Backend

MongoDB Configuration
MONGODB_URL=mongodb://localhost:27017/cloudstorage
JWT Configuration
SECRET_KEY=your-secret-key-here
ACCESS_TOKEN_EXPIRE_MINUTES=30
File Upload
UPLOAD_FOLDER=./uploads

### Flutter
Update the following in `apikey.dart`:

const String backendBase = "http://your-server-url:8000";

## 🚀 Deployment Options


### Deployment Files

**For Render (`render.yaml`):**

services:
type: web
name: cloud-storage-api
env: python
buildCommand: pip install -r requirements.txt
startCommand: uvicorn main:app --host 0.0.0.0 --port $PORT

**For Docker (`Dockerfile`):**

FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]

## 🔒 Security Features

- **JWT Authentication** - Secure token-based auth
- **Password Hashing** - Bcrypt for password security
- **CORS Protection** - Controlled cross-origin requests
- **Input Validation** - Pydantic models for data validation

## 📝 Development Notes

### Backend Architecture
- **FastAPI** - Modern Python web framework
- **MongoDB** - NoSQL database for user and file metadata
- **JWT** - Stateless authentication
- **Modular Design** - Separate routes, database, and utilities

### Frontend Architecture
- **Flutter** - Cross-platform mobile framework
- **HTTP Client** - Direct API communication
- **Token Storage** - In-memory authentication state
- **Material Design** - Modern UI components
