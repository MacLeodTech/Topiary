import os

REGION = os.environ.get("AWS_REGION", "ca-central-1")


def sync():
    return f"syncing stock from {REGION}"
