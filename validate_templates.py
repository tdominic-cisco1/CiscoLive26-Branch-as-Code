import yaml
from pathlib import Path

# Constants
SCRIPT_DIR = Path(__file__).resolve().parent
CONFIG_FILE = SCRIPT_DIR / "data" / "pods_variables.nac.yaml"
TEMPLATES_GLOB = SCRIPT_DIR / "data" / "templates*.yaml"


def extract_required_templates(config_path):
    """Extract all templates used in all networks from the variable config file."""
    with open(config_path, "r") as f:
        data = yaml.safe_load(f)

    required = set()
    try:
        networks = data["meraki"]["domains"][0]["organizations"][0]["networks"]
        for net in networks:
            templates = net.get("templates", [])
            required.update(templates)
    except (KeyError, IndexError) as e:
        print(f"Error extracting templates from {config_path}: {e}")

    return required


def extract_available_templates():
    """Extract all available template names from all templates*.yaml files."""
    available = set()
    for file in SCRIPT_DIR.glob("data/templates*.yaml"):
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
    required_templates = extract_required_templates(CONFIG_FILE)
    available_templates = extract_available_templates()

    print("\n=== Template Validation ===")
    for t in sorted(required_templates):
        if t in available_templates:
            print(f"✅ Found: {t}")
        else:
            print(f"❌ Missing: {t}")

    print("\nSummary:")
    print(f"Required:  {len(required_templates)} templates")
    print(f"Available: {len(available_templates)} templates")
    missing = required_templates - available_templates
    if missing:
        print(f"❗ Missing Templates: {', '.join(sorted(missing))}")
    else:
        print("🎉 All required templates are available!")


if __name__ == "__main__":
    main()
