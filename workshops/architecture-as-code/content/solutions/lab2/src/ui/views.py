import requests

def show_orders(session):
    return requests.get("https://api.internal/orders", timeout=5).json()
