from fastapi import APIRouter
from .controllers.speech_controller import SpeechController

router = APIRouter(
    prefix="/api",
    tags=["Healthcare Translator"]
)

translation_controller = SpeechController()

@router.get("")
def read_root():
    return {"Hello": "World"}

@router.get("/am_to_som")
def get_am_to_som_translations():
    return translation_controller.am_to_so_transilation()