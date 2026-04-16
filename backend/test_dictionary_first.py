#!/usr/bin/env python3
"""
Test the Dictionary-First Approach for Somali to Amharic Translation
"""

from services.som_to_amh_translation import SomToAmhTranslationService

def test_dictionary_first():
    print("=== Dictionary-First Translation Test ===\n")
    
    service = SomToAmhTranslationService()
    
    # Test cases showing the logic
    test_cases = [
        {
            "input": "salaan calaykum dhakhtar",
            "expected": "Dictionary Match Found: dhakhtar",
            "description": "Should match 'dhakhtar' from dictionary"
        },
        {
            "input": "waan leeyahay xanuun madax", 
            "expected": "Dictionary Match Found: leeyahay xanuun madax",
            "description": "Should match multiple dictionary terms"
        },
        {
            "input": "qandho badan",
            "expected": "Dictionary Match Found: qandho", 
            "description": "Should match partial term 'qandho'"
        },
        {
            "input": "random somali words",
            "expected": "No dictionary match, using Whisper transcription",
            "description": "Should fallback to Whisper transcription"
        }
    ]
    
    print("Testing Dictionary Matching Logic:\n")
    
    for i, test in enumerate(test_cases, 1):
        print(f"Test {i}: {test['description']}")
        print(f"Input: \"{test['input']}\"")
        
        # Test dictionary matching
        match = service._check_dictionary_match(test['input'])
        
        if match:
            print(f"Result: Dictionary Match Found: {match}")
        else:
            print("Result: No dictionary match, would use Whisper transcription")
        
        print("-" * 50)
    
    print("\n=== Dictionary Terms Available ===")
    from utils.somali_healthcare_dictionary import SOMALI_HEALTHCARE_TERMS
    
    categories = {
        "Greetings": ["salaan calaykum", "subax wanaagsan", "sidee tahay"],
        "Medical Terms": ["dhakhtar", "xanuun", "qandho", "dawo"],
        "Body Parts": ["madax", "caloosho", "dhaban", "lug"],
        "Emergency": ["naafadaa", "waqtigeey"],
        "Common Words": ["mahadsanid", "fadlan", "haa", "maya"]
    }
    
    for category, terms in categories.items():
        print(f"\n{category}:")
        for term in terms[:5]:  # Show first 5 terms
            if term in SOMALI_HEALTHCARE_TERMS:
                print(f"  - {term} ({SOMALI_HEALTHCARE_TERMS[term]})")
    
    print(f"\nTotal dictionary terms: {len(SOMALI_HEALTHCARE_TERMS)}")
    print("\n=== Test Complete ===")

if __name__ == "__main__":
    test_dictionary_first()
