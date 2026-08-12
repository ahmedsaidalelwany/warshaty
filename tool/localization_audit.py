import os
import json
import re

base_dir = r"C:\Users\ahmed\.gemini\antigravity\scratch\warshaty"
l10n_dir = os.path.join(base_dir, "lib", "l10n")
arb_en = os.path.join(l10n_dir, "app_en.arb")
arb_ar = os.path.join(l10n_dir, "app_ar.arb")

def analyze_arb():
    print("=== ARB CONSISTENCY ===")
    if not os.path.exists(arb_en) or not os.path.exists(arb_ar):
        print("Missing ARB files")
        return
        
    with open(arb_en, "r", encoding="utf-8") as f:
        en_data = json.load(f)
    with open(arb_ar, "r", encoding="utf-8") as f:
        ar_data = json.load(f)
        
    en_keys = set([k for k in en_data.keys() if not k.startswith('@')])
    ar_keys = set([k for k in ar_data.keys() if not k.startswith('@')])
    
    missing_in_ar = en_keys - ar_keys
    missing_in_en = ar_keys - en_keys
    
    print(f"EN Keys: {len(en_keys)}")
    print(f"AR Keys: {len(ar_keys)}")
    
    if missing_in_ar:
        print(f"Missing in AR: {missing_in_ar}")
    if missing_in_en:
        print(f"Missing in EN: {missing_in_en}")
        
    # check placeholders
    for key in en_keys.intersection(ar_keys):
        en_val = en_data[key]
        ar_val = ar_data[key]
        en_ph = set(re.findall(r'\{([^}]+)\}', en_val))
        ar_ph = set(re.findall(r'\{([^}]+)\}', ar_val))
        if en_ph != ar_ph:
            print(f"Placeholder mismatch for '{key}': EN={en_ph}, AR={ar_ph}")
            
def find_hardcoded_strings():
    print("\n=== HARDCODED STRINGS ===")
    pattern = re.compile(r"""(?:Text|hintText|labelText|errorText|tooltip|semanticLabel|message|title|subtitle|content|text)\s*:\s*(['"])(.*?)\1""")
    lib_dir = os.path.join(base_dir, "lib")
    
    hardcoded = []
    
    for root, _, files in os.walk(lib_dir):
        for file in files:
            if file.endswith('.dart') and 'generated' not in root and 'l10n' not in root:
                path = os.path.join(root, file)
                with open(path, "r", encoding="utf-8") as f:
                    content = f.read()
                    
                matches = pattern.finditer(content)
                for match in matches:
                    val = match.group(2).strip()
                    if val and not val.startswith('$') and not val.endswith('$') and len(val) > 1 and not re.match(r'^[\W\d_]+$', val):
                        # ignore single chars, purely numeric/symbols
                        hardcoded.append((os.path.relpath(path, base_dir), match.group(0)))
                        
    for path, match in hardcoded:
        print(f"{path}: {match}")
    print(f"Total potential hardcoded: {len(hardcoded)}")

if __name__ == "__main__":
    analyze_arb()
    find_hardcoded_strings()
