from backend.api.controllers.speech_controller import SpeechController
from backend.api.controllers.translation_controller import TranslationController, TranslationRequest
from fastapi import APIRouter, UploadFile, File, HTTPException
import shutil
import os

router = APIRouter(
    prefix="/api",
    tags=["Healthcare Translator"]
)

speech_controller = SpeechController()
translation_controller = TranslationController()

@router.get("")
def read_root():
    return {"Hello": "World"}

@router.post("/translate")
def translate_text(request: TranslationRequest):
    return translation_controller.translate(request)

@router.post("/am_to_som")
async def get_am_to_som_translations(audio: UploadFile = File(...)):
    if not audio.filename:
        raise HTTPException(status_code=400, detail="Audio file is required")
    
    # 1. Save the incoming audio to a temporary location
    os.makedirs("temp", exist_ok=True)
    file_path = f"temp/{audio.filename}"
    
    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(audio.file, buffer)
    
    # 2. Pass the file path to the controller
    return speech_controller.am_to_so_transilation(file_path)

@router.post("/som_to_amh")
async def get_som_to_amh_translations(audio: UploadFile = File(...)):
    if not audio.filename:
        raise HTTPException(status_code=400, detail="Audio file is required")
    
    # 1. Save the incoming audio to a temporary location
    os.makedirs("temp", exist_ok=True)
    file_path = f"temp/{audio.filename}"
    
    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(audio.file, buffer)
    
    # 2. Pass the file path to the controller
    return speech_controller.som_to_amh_translation(file_path)

@router.post("/translate_bidirectional")
async def translate_bidirectional(audio: UploadFile = File(...), source_lang: str = "am", target_lang: str = "so"):
    """
    Universal translation endpoint that handles both directions
    source_lang: 'am' for Amharic, 'so' for Somali
    target_lang: 'so' for Somali, 'am' for Amharic
    """
    if not audio.filename:
        raise HTTPException(status_code=400, detail="Audio file is required")
    
    # 1. Save the incoming audio to a temporary location
    os.makedirs("temp", exist_ok=True)
    file_path = f"temp/{audio.filename}"
    
    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(audio.file, buffer)
    
    # 2. Choose the appropriate translation service based on language direction
    if source_lang == "am" and target_lang == "so":
        return speech_controller.am_to_so_transilation(file_path)
    elif source_lang == "so" and target_lang == "am":
        return speech_controller.som_to_amh_translation(file_path)
    else:
        raise HTTPException(status_code=400, detail="Unsupported language combination")

@router.get("/health")
def health_check():
    return {"status": "healthy", "service": "Healthcare Translator API"}