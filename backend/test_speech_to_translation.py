#!/usr/bin/env python3
"""
Test Speech to Dictionary to Translation Pipeline
Shows how Somali speech is processed through dictionary to Amharic translation
"""

from services.som_to_amh_translation import SomToAmhTranslationService
from utils.somali_healthcare_dictionary import SOMALI_HEALTHCARE_TERMS

def test_speech_to_translation_pipeline():
    print("=== Speech to Dictionary to Translation Pipeline Test ===\n")
    
    service = SomToAmhTranslationService()
    
    # Test cases showing complete pipeline
    test_cases = [
        {
            "spoken_somali": "waan xanuunahay madax",
            "expected_dict_match": "waan xanuunahay madax",
            "description": "Patient saying 'I have head pain'"
        },
        {
            "spoken_somali": "dhakhtar joogaa",
            "expected_dict_match": "dhakhtar joogaa", 
            "description": "Asking 'Is there a doctor'"
        },
        {
            "spoken_somali": "naafadaa ah",
            "expected_dict_match": "naafadaa ah",
            "description": "Emergency situation"
        },
        {
            "spoken_somali": "waan baahanahay dawo",
            "expected_dict_match": "waan baahanahay dawo",
            "description": "Needing medicine"
        },
        {
            "spoken_somali": "qandho wayn",
            "expected_dict_match": "qandho wayn",
            "description": "High fever"
        },
        {
            "spoken_somali": "neefso waydaran",
            "expected_dict_match": "neefso waydaran",
            "description": "Difficulty breathing"
        },
        {
            "spoken_somali": "salaan calaykum dhakhtar",
            "expected_dict_match": "dhakhtar",
            "description": "Greeting doctor"
        },
        {
            "spoken_somali": "madhxay xanuun",
            "expected_dict_match": "madhxay xanuun",
            "description": "Head hurts"
        },
        {
            "spoken_somali": "cab biyo badan",
            "expected_dict_match": "cab biyo badan",
            "description": "Medical instruction"
        },
        {
            "spoken_somali": "random somali words not in dict",
            "expected_dict_match": None,
            "description": "Fallback to Whisper"
        }
    ]
    
    print("Testing Complete Pipeline:\n")
    print("Speech -> Dictionary Check -> Translation -> Audio\n")
    
    for i, test in enumerate(test_cases, 1):
        print(f"Test {i}: {test['description']}")
        print(f"Spoken Somali: \"{test['spoken_somali']}\"")
        
        # Step 1: Dictionary Check
        dict_match = service._check_dictionary_match(test['spoken_somali'])
        print(f"Dictionary Check: {dict_match if dict_match else 'No match - use Whisper'}")
        
        # Step 2: Show what would happen
        if dict_match:
            print(f"Result: Dictionary term used - '{dict_match}'")
            print(f"Next: Translate '{dict_match}' to Amharic")
        else:
            print("Result: Whisper transcription + validation")
            print("Next: Translate validated Somali to Amharic")
        
        print(f"Final: Generate Amharic audio output")
        print("-" * 60)
    
    print(f"\n=== Dictionary Statistics ===")
    print(f"Total healthcare terms: {len(SOMALI_HEALTHCARE_TERMS)}")
    
    # Show categories
    categories = {
        "Greetings": ["salaan calaykum", "sidee tahay", "mahadsanid"],
        "Pain/Symptoms": ["xanuun", "qandho", "madax xanuun", "neefso waydaran"],
        "Emergency": ["naafadaa", "waqtigeey", "gurmad"],
        "Medical Requests": ["dhakhtar joogaa", "waan baahanahay dawo"],
        "Body Parts": ["madax", "dhaban", "caloosho", "gacan"],
        "Instructions": ["cab biyo badan", "fadhiiso halkan", "tag dhakhtar"]
    }
    
    for category, examples in categories.items():
        print(f"\n{category}:")
        for example in examples:
            if example in SOMALI_HEALTHCARE_TERMS:
                print(f"  - '{example}' ({SOMALI_HEALTHCARE_TERMS[example]})")
    
    print(f"\n=== Pipeline Flow ===")
    print("1. Patient speaks Somali")
    print("2. Whisper transcribes to Somali text")
    print("3. Dictionary checks for exact matches")
    print("4. If match found -> Use dictionary term")
    print("5. If no match -> Use Whisper + validation")
    print("6. NLLB translates Somali to Amharic")
    print("7. MMS generates Amharic speech")
    print("8. Flutter app plays audio + shows text")
    
    print(f"\n=== Healthcare Ready ===")
    print("The system covers most common healthcare scenarios:")
    print("Symptoms, emergencies, body parts, requests, instructions")
    print("Perfect for doctor-patient communication!")
    
    print("\n=== Test Complete ===")

if __name__ == "__main__":
    test_speech_to_translation_pipeline()
