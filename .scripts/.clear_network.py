import os
import requests

MERAKI_API_KEY = os.getenv("MERAKI_API_KEY")
if not MERAKI_API_KEY:
    raise ValueError("Environment variable 'MERAKI_API_KEY' is not set or empty.")

BASE_URL = "https://api.meraki.com/api/v1"
HEADERS = {
    "Content-Type": "application/json",
    "Accept": "application/json",
    "X-Cisco-Meraki-API-Key": MERAKI_API_KEY,
}

TARGET_ORG_NAME = "CX Meraki Lab"
TARGET_NETWORK_NAME = "Unified Branch 2"

def safe_get(url):
    try:
        response = requests.get(url, headers=HEADERS)
        response.raise_for_status()
        return response.json()
    except requests.exceptions.HTTPError as e:
        if response.status_code in [400, 404]:
            print(f"  Skipping or not found: {url} — {e}")
            return []
        else:
            raise

def safe_delete(url, label=None):
    try:
        response = requests.delete(url, headers=HEADERS)
        response.raise_for_status()
        if label:
            print(f"✅ Deleted: {label}")
    except requests.exceptions.HTTPError as e:
        if response.status_code in [400, 403, 404]:
            print(f"⚠️  Skipping delete: {url} — {e}")
        else:
            raise

def get_all_organizations():
    return safe_get(f"{BASE_URL}/organizations")

def get_networks_in_organization(org_id):
    return safe_get(f"{BASE_URL}/organizations/{org_id}/networks")

def get_devices_in_network(network_id):
    return safe_get(f"{BASE_URL}/networks/{network_id}/devices")

def remove_device_from_network(network_id, serial):
    data = {"serial": serial}
    try:
        response = requests.post(f"{BASE_URL}/networks/{network_id}/devices/remove", headers=HEADERS, json=data)
        response.raise_for_status()
        print(f"  Removed device {serial} from network {network_id}")
    except requests.exceptions.HTTPError as e:
        print(f"⚠️  Could not remove device {serial}: {e}")

def delete_network(network_id, network_name):
    safe_delete(f"{BASE_URL}/networks/{network_id}", f"Network '{network_name}' ({network_id})")

def main():
    orgs = get_all_organizations()
    target_org = next((o for o in orgs if o["name"] == TARGET_ORG_NAME), None)

    if not target_org:
        print(f"❌ Organization '{TARGET_ORG_NAME}' not found.")
        return

    org_id = target_org["id"]
    print(f"Found target org '{TARGET_ORG_NAME}' (ID: {org_id})")

    networks = get_networks_in_organization(org_id)
    matching_networks = [n for n in networks if n["name"] == TARGET_NETWORK_NAME]

    if not matching_networks:
        print(f"ℹ️  No networks named '{TARGET_NETWORK_NAME}' found in '{TARGET_ORG_NAME}'.")
        return

    print(f"Found {len(matching_networks)} network(s) named '{TARGET_NETWORK_NAME}' to delete.")

    for net in matching_networks:
        net_id = net["id"]
        net_name = net["name"]
        print(f"\nProcessing network '{net_name}' (ID: {net_id})...")

        devices = get_devices_in_network(net_id)
        for device in devices:
            remove_device_from_network(net_id, device["serial"])

        delete_network(net_id, net_name)

    print("\n✅ Finished deleting all matching networks.")

if __name__ == "__main__":
    main()
