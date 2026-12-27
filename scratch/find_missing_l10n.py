import json

def find_missing_keys(file1, file2):
    with open(file1, 'r', encoding='utf-8') as f1, open(file2, 'r', encoding='utf-8') as f2:
        data1 = json.load(f1)
        data2 = json.load(f2)
        
    keys1 = set(data1.keys())
    keys2 = set(data2.keys())
    
    missing_in_2 = keys1 - keys2
    missing_in_1 = keys2 - keys1
    
    return missing_in_2, missing_in_1, data1

ar_path = '/home/osmsoftwareengineering/StudioProjects/carpets_tasks/lib/l10n/app_ar.arb'
en_path = '/home/osmsoftwareengineering/StudioProjects/carpets_tasks/lib/l10n/app_en.arb'

missing_en, missing_ar, ar_data = find_missing_keys(ar_path, en_path)

print(f"Missing in English ({len(missing_en)}):")
for key in sorted(missing_en):
    print(f'  "{key}": "{ar_data[key]}"')

print(f"\nMissing in Arabic ({len(missing_ar)}):")
for key in sorted(missing_ar):
    print(f"  {key}")
