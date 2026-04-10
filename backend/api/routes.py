import sys
import os
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from controllers.speech_controller import SpeechController
from fastapi import APIRouter, UploadFile, File
import shutil
router = APIRouter(
    prefix="/api",
    tags=["Healthcare Translator"]
)

translation_controller = SpeechController()

@router.get("")
def read_root():
    return {"Hello": "World"}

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