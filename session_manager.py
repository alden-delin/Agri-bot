from collections import defaultdict
from typing import List, Dict

# In-memory store: device_id -> list of messages
conversation_store: Dict[str, List[dict]] = defaultdict(list)

# Max messages to keep per session (to avoid token overflow)
MAX_HISTORY = 10


def get_history(device_id: str) -> List[dict]:
    """Get conversation history for a device."""
    return conversation_store[device_id]


def add_message(device_id: str, role: str, content: str):
    """Add a message to the conversation history."""
    conversation_store[device_id].append({
        "role": role,
        "content": content
    })

    # Keep only last MAX_HISTORY messages to avoid token overflow
    if len(conversation_store[device_id]) > MAX_HISTORY:
        conversation_store[device_id] = conversation_store[device_id][-MAX_HISTORY:]


def clear_history(device_id: str):
    """Clear conversation history for a device."""
    conversation_store[device_id] = []