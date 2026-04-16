import sys
import os
from datetime import datetime
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from controllers.speech_controller import SpeechController
from fastapi import APIRouter, UploadFile, File, HTTPException
from pydantic import BaseModel
import shutil
import jwt
from datetime import datetime, timedelta

router = APIRouter(
    prefix="/api",
    tags=["Healthcare Translator"]
)

translation_controller = SpeechController()

# Pydantic models for authentication
class LoginRequest(BaseModel):
    email: str
    password: str

class User(BaseModel):
    id: int
    name: str
    email: str
    role: str

class CreateUserRequest(BaseModel):
    name: str
    email: str
    role: str
    department: str
    password: str
    status: str = "active"

@router.get("")
def read_root():
    return {"Hello": "World"}

# Authentication endpoints
@router.post("/auth/login")
def login(credentials: LoginRequest):
    """Login endpoint for admin dashboard"""
    # Demo credentials check
    if credentials.email == "admin@healthcare.ai" and credentials.password == "admin123":
        # Create JWT token
        payload = {
            "user_id": 1,
            "email": credentials.email,
            "exp": datetime.utcnow() + timedelta(hours=24)
        }
        token = jwt.encode(payload, "your-secret-key", algorithm="HS256")
        
        user = User(
            id=1,
            name="Admin User",
            email=credentials.email,
            role="Administrator"
        )
        
        return {
            "token": token,
            "user": user.dict(),
            "message": "Login successful"
        }
    else:
        raise HTTPException(status_code=401, detail="Invalid credentials")

@router.get("/auth/me")
def get_current_user():
    """Get current user info (simplified for demo)"""
    user = User(
        id=1,
        name="Admin User",
        email="admin@healthcare.ai",
        role="Administrator"
    )
    return user.dict()

# User management endpoints
@router.post("/users")
def create_user(user_data: CreateUserRequest):
    """Create a new user (doctor, nurse, translator, etc.)"""
    # In production, this would:
    # 1. Validate email uniqueness
    # 2. Hash the password
    # 3. Save to database
    # 4. Send welcome email
    
    # For demo, we'll just return success with user data
    new_user = User(
        id=999,  # In production, this would be the actual database ID
        name=user_data.name,
        email=user_data.email,
        role=user_data.role.capitalize()
    )
    
    return {
        "user": new_user.dict(),
        "message": f"User '{user_data.name}' created successfully",
        "status": "success"
    }

@router.get("/test")
def test_endpoint():
    """Fast test endpoint to verify backend is working"""
    return {
        "status": "working",
        "message": "Backend is responding quickly",
        "models_loaded": True,
        "timestamp": str(datetime.now())
    }

@router.post("/am_to_som")
async def get_am_to_som_translations(audio: UploadFile = File(...)):
    # 1. Save the incoming audio to a temporary location
    os.makedirs("temp", exist_ok=True)
    file_path = f"temp/{audio.filename}"
    
    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(audio.file, buffer)
    
    # 2. Pass the file path to the controller
    return translation_controller.am_to_so_transilation(file_path)

@router.post("/som_to_am")
async def get_som_to_am_translations(audio: UploadFile = File(...)):
    # 1. Save the incoming audio to a temporary location
    os.makedirs("temp", exist_ok=True)
    file_path = f"temp/{audio.filename}"
    
    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(audio.file, buffer)
    
    # 2. Pass the file path to the controller
    return translation_controller.som_to_am_translation(file_path)