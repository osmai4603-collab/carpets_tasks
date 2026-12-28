#!/usr/bin/env python3
import json, sys
from pathlib import Path
from jsonschema import Draft202012Validator, FormatChecker
ROOT=Path(__file__).resolve().parents[1]; SD=ROOT/'contracts'/'schemas'; ED=ROOT/'contracts'/'examples'
pairs={'work-package.example.json':'work-package.schema.json','execution-contract.example.json':'execution-contract.schema.json','verification-contract.example.json':'verification-contract.schema.json'}
errors=[]
for p in sorted(SD.glob('*.json')):
 s=json.loads(p.read_text(encoding='utf-8'))
 try: Draft202012Validator.check_schema(s)
 except Exception as e: errors.append(f'{p.name}: {e}')
for en,sn in pairs.items():
 s=json.loads((SD/sn).read_text(encoding='utf-8')); d=json.loads((ED/en).read_text(encoding='utf-8'))
 for e in Draft202012Validator(s,format_checker=FormatChecker()).iter_errors(d): errors.append(f'{en}: {list(e.absolute_path)}: {e.message}')
if errors:
 print('FAIL',len(errors)); [print('ERROR:',e) for e in errors]; sys.exit(1)
print(f'PASS: {len(list(SD.glob("*.json")))} Draft 2020-12 schemas; {len(pairs)} examples valid.')
