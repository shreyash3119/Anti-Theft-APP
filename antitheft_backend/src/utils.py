# src/utils.py
import secrets

def generate_device_secret(length: int = 32) -> str:
    return secrets.token_urlsafe(length)
