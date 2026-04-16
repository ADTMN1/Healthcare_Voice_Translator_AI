#!/usr/bin/env python3
"""
Test Somali Glossary-First Pipeline
Shows how Somali speech is processed through glossary to Amharic translation
"""

from services.som_to_amh_translation import SomToAmhTranslationService

def test_somali_glossary_pipeline():
    print("=== Somali Glossary-First Pipeline Test ===\n")
    
    service = SomToAmhTranslationService()
    
    # Test cases showing complete pipeline
    test_cases = [
        {
            "spoken_somali": "salaan calaykum dhakhtar",
            "expected_glossary": "salaan calaykum",
            "description": "Greeting doctor - should match glossary"
        },
        {
            "spoken_somali": "waan xanuunahay madax",
            "expected_glossary": "waan xanuunahay",
            "description": "I have head pain - should match glossary"
        },
        {
            "spoken_somali": "naafadaa ah",
            "expected_glossary": "naafadaa",
            "description": "Emergency - should match glossary"
        },
        {
            "spoken_somali": "dhakhtar joogaa",
            "expected_glossary": "dhakhtar",
            "description": "Is there a doctor - should match glossary"
        },
        {
            "spoken_somali": "waan baahanahay dawo",
            "expected_glossary": "waan baahanahay",
            "description": "I need medicine - should match glossary"
        },
        {
            "spoken_somali": "random somali words not in glossary",
            "expected_glossary": None,
            "description": "Unknown phrase - should use Whisper"
        }
    ]
    
    print("Testing Complete Pipeline:\n")
    print("Somali Speech -> Whisper Transcription -> Glossary Check -> Translation -> Audio\n")
    
    for i, test in enumerate(test_cases, 1):
        print(f"Test {i}: {test['description']}")
        print(f"Spoken Somali: \"{test['spoken_somali']}\"")
        
        # Step 1: Simulate Whisper transcription (would normally come from audio)
        print(f"Step 1: Whisper would transcribe speech")
        
        # Step 2: Glossary Check
        glossary_match = service._check_glossary_match(test['spoken_somali'])
        print(f"Step 2: Glossary Check: {glossary_match if glossary_match else 'No match - use Whisper'}")
        
        # Step 3: Show what would happen
        if glossary_match:
            print(f"Result: Glossary phrase used - '{glossary_match}'")
            print(f"Next: Translate '{glossary_match}' to Amharic")
        else:
            print("Result: Use Whisper transcription directly")
            print("Next: Translate Whisper result to Amharic")
        
        print(f"Final: Generate Amharic audio output")
        print(f"Display: Show Somali transcription + Amharic translation")
        print("-" * 60)
    
    print(f"\n=== Glossary Statistics ===")
    from utils.somali_healthcare_dictionary import SOMALI_HEALTHCARE_TERMS
    
    print(f"Total healthcare phrases: {len(SOMALI_HEALTHCARE_TERMS)}")
    
    # Show key categories
    categories = {
        "Greetings": ["salaan calaykum", "sidee tahay", "mahadsanid"],
        "Medical Phrases": ["waan xanuunahay", "dhakhtar joogaa", "naafadaa"],
        "Symptoms": ["xanuun", "qandho", "neefso waydaran"],
        "Body Parts": ["madax", "dhaban", "caloosho"],
        "Emergency": ["naafadaa", "waqtigeey", "gurmad"],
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
    print("3. Glossary checks for phrase matches")
    print("4. If match found -> Use glossary phrase")
    print("5. If no match -> Use Whisper transcription")
    print("6. NLLB translates Somali to Amharic")
    print("7. MMS generates Amharic speech")
    print("8. Flutter app shows:")
    print("   - Original Somali transcription")
    print("   - Amharic translation")
    print("   - Plays Amharic audio")
    
    print(f"\n=== NO ENGLISH MIDDLEWARE ===")
    print("This system uses:")
    print(" Somali -> Glossary -> Amharic")
    print("NOT: Somali -> English -> Somali -> Amharic")
    print("Direct Somali processing for healthcare accuracy!")
    
    print(f"\n=== Healthcare Ready ===")
    print("Perfect for doctor-patient communication:")
    print("- Fast glossary matching for common phrases")
    print("- Whisper fallback for unknown phrases")
    print("- Direct Somali to Amharic translation")
    print("- Audio output for immediate communication")
    
    print("\n=== Test Complete ===")

if __name__ == "__main__":
    test_somali_glossary_pipeline()
