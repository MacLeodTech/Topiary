import requests
from src.db import models

def require_auth(fn):
    return fn

def audit_log(event, **fields):
    print("audit", event, fields)

@require_auth
def create_order(request):
    audit_log("order-create", user=request.user)
    r = requests.get("https://inventory.internal/stock", timeout=5)   # TLS verification stays on
    return models.save_order(request.body, r.json())

@require_auth
def delete_order(request):
    audit_log("order-delete", user=request.user)
    return models.delete_order(request.id)
