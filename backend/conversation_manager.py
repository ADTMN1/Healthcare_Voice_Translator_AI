"""
Conversation Manager
Handles two-way communication logic
"""

class ConversationManager:
    def __init__(self):
        self.conversation_history = []
        self.current_session = None
        
    def start_conversation(self, session_id, languages):
        """
        Start a new conversation session
        
        Args:
            session_id (str): Unique session identifier
            languages (dict): Language preferences {'patient': 'am', 'provider': 'en'}
            
        Returns:
            dict: Session information
        """
        self.current_session = {
            'session_id': session_id,
            'languages': languages,
            'start_time': None,
            'messages': []
        }
        return self.current_session
    
    def add_message(self, sender, message, original_language, translated_message=None):
        """
        Add a message to the conversation
        
        Args:
            sender (str): Who sent the message ('patient' or 'provider')
            message (str): Original message
            original_language (str): Language of original message
            translated_message (str): Translated version of message
            
        Returns:
            dict: Message record
        """
        message_record = {
            'sender': sender,
            'timestamp': None,
            'original_message': message,
            'original_language': original_language,
            'translated_message': translated_message,
            'message_id': len(self.current_session['messages']) + 1
        }
        
        self.current_session['messages'].append(message_record)
        return message_record
    
    def get_conversation_history(self, session_id=None):
        """
        Get conversation history
        
        Args:
            session_id (str): Session ID (optional, defaults to current session)
            
        Returns:
            list: Conversation messages
        """
        if session_id and session_id != self.current_session['session_id']:
            return []
        
        return self.current_session['messages']
    
    def end_conversation(self):
        """
        End the current conversation session
        
        Returns:
            dict: Session summary
        """
        if self.current_session:
            summary = {
                'session_id': self.current_session['session_id'],
                'total_messages': len(self.current_session['messages']),
                'languages': self.current_session['languages']
            }
            self.conversation_history.append(self.current_session)
            self.current_session = None
            return summary
        
        return None
