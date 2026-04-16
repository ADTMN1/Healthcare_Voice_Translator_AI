SOMALI_HEALTHCARE_TERMS = {

    # Greetings
    "salaan calaykum": "ሰላም አለይኩም",
    "subax wanaagsan": "እንደምን አደርክ",
    "galab wanaagsan": "እንደምን አመሸህ",
    "sidee tahay": "እንደምን ነህ",
    "sidee ka tahay": "እንደምን ነህ",
    "mahadsanid": "አመሰግናለሁ",
    "shukran": "አመሰግናለሁ",
    "fadlan": "እባክህ",
    "haa": "አዎ",
    "maya": "አይ",

    # Medical phrases
    "waan xanuunahay": "እታመማለሁ",
    "waan qandho": "ትኩሳት አለብኝ",
    "madaxay xanuun": "ራሴ ይታመማል",
    "calooshay xanuun": "ሆዴ ይታመማል",
    "waan baahanahay dhakhtar": "ዶክተር እፈልጋለሁ",
    "waan baahanahay dawo": "መድሃኒት እፈልጋለሁ",
    "dhakhtar joogaa": "ዶክተር አለ?",
    "cisbitaal joogaa": "ሆስፒታል አለ?",
    "naafadaa": "አስቸኳይ ሁኔታ",
    "naafadaa ah": "ድንገተኛ ነው",
    "waqtigeey": "አስቸኳይ",
    "maxaa khalad ah": "ምን ችግር አለ",
    "waan leeyahay": "አለብኝ",
    "waan oginayaa": "እሰማለሁ",

    # Medical staff
    "dhakhtar": "ዶክተር",
    "nurse": "ነርስ",
    "bukaan": "ታካሚ",
    "cisbitaal": "ሆስፒታል",
    "farmashi": "ፋርማሲ",
    "nursar": "ነርስ",

    # Symptoms
    "qufac": "እስማ",
    "qandho": "ትኩሳት",
    "dhiig": "ደም",
    "neefso xumo": "መተንፈስ ችግር",
    "neefso waydaran": "ከባድ መተንፈስ ችግር",
    "xanuun": "ህመም",
    "madax xanuun": "ራስ ምታት",
    "caloosho xanuun": "ሆድ ህመም",
    "sonkorta": "የስኳር በሽታ",
    "cadaadis dhiig": "የደም ግፊት",
    "wadnaha": "ልብ",
    "saafka": "ሳንባ",

    # Medical treatments
    "dawo": "መድሃኒት",
    "daawo": "ሕክምና",
    "qorshey": "መውጊያ",
    "shiil": "ቀዶ ጥገና",
    "tikur": "መድሃኒት",

    # Instructions
    "cab biyo badan": "ብዙ ውሃ ጠጣ",
    "seexo": "እረፍ",
    "tag dhakhtar": "ወደ ዶክተር ሂድ",
    "tag cisbitaal": "ወደ ሆስፒታል ሂድ",

    # Body parts
    "madax": "ራስ",
    "il": "አይን",
    "sanka": "አፍንጫ",
    "af": "አፍ",
    "dheg": "ጆሮ",
    "gacan": "እጅ",
    "lug": "እግር",

    # Time
    "maanta": "ዛሬ",
    "berri": "ነገ",
    "hada": "አሁን",

    # -------- NEW FULL PHRASES --------

    # Emergency
    "fadlan i caawi waa xaalad degdeg ah": "እባክህ እርዳኝ ድንገተኛ ሁኔታ ነው",
    "fadlan ambalaas ii wac": "እባክህ አምቡላንስ ደውልልኝ",
    "waan neefsan kari laahay fadlan i caawi": "መተንፈስ አልችልም እባክህ እርዳኝ",

    # Doctor interaction
    "fadlan dhakhtar i eeg waan xanuunsanahay": "እባክህ ዶክተር እየኝ ታመምኩ",
    "waxaan rabaa inaan la hadlo dhakhtar": "ከዶክተር ጋር መነጋገር እፈልጋለሁ",
    "goorma ayaan arki karaa dhakhtar": "መቼ ዶክተር ማየት እችላለሁ",

    # Symptoms
    "waan leeyahay madax xanuun daran": "ከባድ ራስ ምታት አለብኝ",
    "calooshay aad bay u xanuunaysaa": "ሆዴ በጣም ይታመማል",
    "waan leeyahay qandho sare": "ከፍተኛ ትኩሳት አለብኝ",
    "jidhkayga oo dhan ayaa i xanuunaya": "ሰውነቴ ሁሉ ይታመማል",

    # Medication
    "fadlan i sii daawo xanuunka": "እባክህ የህመም መድሃኒት ስጠኝ",
    "sidee ayaan u qaataa daawadan": "ይህን መድሃኒት እንዴት እውስድ",
    "immisa jeer ayaan qaataa daawada": "መድሃኒቱን ስንት ጊዜ እውስድ",

    # Vaccination
    "waan rabaa tallaal fadlan iga caawi": "ክትባት እፈልጋለሁ እባክህ እርዳኝ",
    "goorma ayaan qaadan karaa tallaalka": "ክትባቱን መቼ እውስድ",

    # Hospital navigation
    "xagee ku yaal farmashiyaha": "ፋርማሲው የት ነው",
    "halkee ayaan iska diiwaan geliyaa": "የት ነው መመዝገብ የምችለው",

    # Children
    "ilmahaygu wuu xanuunsan yahay": "ልጄ ታመመ",
    "ilmaha wuxuu leeyahay qandho": "ልጁ ትኩሳት አለው",

    # General health
    "waan daalanahay mar walba": "ሁልጊዜ ደክሞኛል",
    "ma seexan karo habeenkii": "ሌሊት መተኛት አልችልም",
}

def validate_somali_text(text):
    """
    Validate if the text contains valid Somali healthcare terms
    """
    if not text or not isinstance(text, str):
        return False
    
    text_lower = text.lower().strip()
    
    # Check for exact matches
    for term in SOMALI_HEALTHCARE_TERMS.keys():
        if term.lower() in text_lower:
            return True
    
    # Check for partial matches (for longer phrases)
    for term in SOMALI_HEALTHCARE_TERMS.keys():
        if text_lower in term.lower() or term.lower() in text_lower:
            return True
    
    return False

def is_healthcare_term(text):
    """
    Check if the given text is a healthcare term
    """
    if not text or not isinstance(text, str):
        return False
    
    text_lower = text.lower().strip()
    
    # Direct healthcare terms
    healthcare_keywords = [
        'xanuun', 'dhakhtar', 'dawo', 'cisbitaal', 'naafadaa',
        'qandho', 'qufac', 'dhiig', 'madax', 'caloosho',
        'farmashi', 'bukaan', 'nurse', 'nursar', 'shiil',
        'qorshey', 'tikur', 'sonkorta', 'cadaadis', 'wadnaha'
    ]
    
    # Check if any healthcare keyword is in the text
    for keyword in healthcare_keywords:
        if keyword in text_lower:
            return True
    
    # Check against our dictionary
    return validate_somali_text(text)

def find_dictionary_match(somali_text):
    """
    Find matching Somali phrase in dictionary using multiple matching strategies
    Returns the matching phrase or None if no match found
    """
    if not somali_text or somali_text.strip() == "":
        return None
        
    # Clean and normalize text
    text_clean = somali_text.lower().strip()
    
    # Level 1: Exact phrase matches in dictionary
    for phrase in SOMALI_HEALTHCARE_TERMS.keys():
        if phrase in text_clean:
            print(f"Found phrase: '{phrase}' in transcription")
            return phrase
    
    # Level 2: Individual word matches
    words = text_clean.split()
    matched_words = []
    
    for word in words:
        clean_word = word.strip(".,!?;:")
        if is_healthcare_term(clean_word):
            matched_words.append(clean_word)
    
    # If we found dictionary matches, return them
    if matched_words:
        return " ".join(matched_words)
    
    # Level 3: Fuzzy matching for transcription errors
    for phrase in SOMALI_HEALTHCARE_TERMS.keys():
        phrase_words = phrase.split()
        text_words = text_clean.split()
        
        # Check if most words match (at least 60% similarity)
        matches = 0
        for p_word in phrase_words:
            for t_word in text_words:
                if _word_similarity(p_word, t_word) > 0.6:
                    matches += 1
                    break
        
        if matches >= len(phrase_words) * 0.6:  # 60% match threshold
            print(f"Fuzzy match found: '{phrase}' ~ '{text_clean}'")
            return phrase
    
    return None

def _word_similarity(word1, word2):
    """
    Calculate similarity between two words for fuzzy matching
    """
    if word1 == word2:
        return 1.0
    
    # Simple Levenshtein-like similarity
    len1, len2 = len(word1), len(word2)
    if len1 == 0 or len2 == 0:
        return 0.0
    
    # Count common characters
    common = 0
    for char in word1:
        if char in word2:
            common += 1
    
    # Calculate similarity ratio
    similarity = (2 * common) / (len1 + len2)
    return similarity

def get_amharic_translation(somali_phrase):
    """
    Get Amharic translation for Somali phrase from dictionary
    Returns the Amharic translation or the original phrase if not found
    """
    return SOMALI_HEALTHCARE_TERMS.get(somali_phrase, somali_phrase)