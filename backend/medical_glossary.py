"""
Medical Glossary Module
Handles medical terminology corrections and enhancements
"""

import pandas as pd
import os

class MedicalGlossary:
    def __init__(self):
        self.glossary_path = '../data/processed/glossary.csv'
        self.glossary = {}
        self.load_glossary()
        
    def load_glossary(self):
        """
        Load medical glossary from CSV file
        """
        try:
            df = pd.read_csv(self.glossary_path)
            for _, row in df.iterrows():
                term = row['term'].lower()
                self.glossary[term] = {
                    'amharic': row['amharic'],
                    'oromo': row['oromo'],
                    'category': row['category']
                }
        except FileNotFoundError:
            print(f"Glossary file not found at {self.glossary_path}")
        except Exception as e:
            print(f"Error loading glossary: {e}")
    
    def enhance_medical_terms(self, text, target_language):
        """
        Enhance text with proper medical terminology
        
        Args:
            text (str): Input text
            target_language (str): Target language code
            
        Returns:
            str: Enhanced text with proper medical terms
        """
        words = text.lower().split()
        enhanced_words = []
        
        for word in words:
            # Check if word is a medical term
            if word in self.glossary:
                if target_language == 'am':
                    enhanced_words.append(self.glossary[word]['amharic'])
                elif target_language == 'om':
                    enhanced_words.append(self.glossary[word]['oromo'])
                else:
                    enhanced_words.append(word)
            else:
                enhanced_words.append(word)
        
        return ' '.join(enhanced_words)
    
    def get_medical_term(self, term, language):
        """
        Get medical term translation
        
        Args:
            term (str): Medical term to translate
            language (str): Target language code
            
        Returns:
            str: Translated medical term
        """
        term_lower = term.lower()
        if term_lower in self.glossary:
            if language == 'am':
                return self.glossary[term_lower]['amharic']
            elif language == 'om':
                return self.glossary[term_lower]['oromo']
        
        return term  # Return original if not found
    
    def is_medical_term(self, word):
        """
        Check if a word is a medical term
        
        Args:
            word (str): Word to check
            
        Returns:
            bool: True if medical term, False otherwise
        """
        return word.lower() in self.glossary
    
    def get_terms_by_category(self, category):
        """
        Get all medical terms in a specific category
        
        Args:
            category (str): Category name
            
        Returns:
            dict: Medical terms in the category
        """
        terms = {}
        for term, info in self.glossary.items():
            if info['category'] == category:
                terms[term] = info
        return terms
