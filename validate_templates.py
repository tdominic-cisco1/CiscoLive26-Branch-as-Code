import os
import yaml
from pathlib import Path

CONFIG_FILE = "pod3.nac.yaml"
CONFIG_DIR = "./data"  # Change this if your files are in another folder


def extract_templates_from_main(file_path):
    with open(file_path, "r") as f:
        data = yaml.safe_load(f)

    templates = []
    try:
        networks = data["meraki"]["domains"][0]["organizations"][0]["networks"]
        for net in networks:
            if net["name"] == "sb-test-pod-3":
                templates = net.get("templates", [])
                break
    except (KeyError, IndexError) as e:
        print(f"Error extracting templates from {file_path}: {e}")

    return templates


def extract_available_templates_from_files(directory, exclude_file):
    available = set()
    for file in Path(directory).glob("*.nac.yaml"):
        if file.name == exclude_file:
            continue

        with open(file, "r") as f:
            try:
                data = yaml.safe_load(f)
                templates = data.get("meraki", {}).get("template", {}).get("networks", [])
                for t in templates:
                    name = t.get("name")
                    if name:
                        available.add(name)
            except Exception as e:
                print(f"Failed to parse {file}: {e}")

    return available


def main():
    config_path = Path(CONFIG_DIR) / CONFIG_FILE
    required_templates = extract_templates_from_main(config_path)
    available_templates = extract_available_templates_from_files(CONFIG_DIR, CONFIG_FILE)

    print("\n=== Template Check ===")
    for t in required_templates:
        if t in available_templates:
            print(f"✅ Found: {t}")
        else:
            print(f"❌ Missing: {t}")

if __name__ == "__main__":
    main()
