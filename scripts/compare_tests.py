"""Compares the tests that just ran with baseline-tests.txt, name by name.

Cucumber scenarios are left out: Gradle and Maven name them differently.
"""
import glob
import os
import sys
import xml.etree.ElementTree as ET

BASELINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'baseline-tests.txt')


def read(*patterns):
    tests = {}
    for pattern in patterns:
        for path in glob.glob(pattern, recursive=True):
            for case in ET.parse(path).getroot().iter('testcase'):
                name = f"{case.get('classname')}.{case.get('name')}"
                if 'Scenario' in name or 'cucumber' in name or '.lambda.' in name:
                    continue
                tests[name] = not any(x.tag in ('failure', 'error', 'skipped') for x in case)
    return tests


if len(sys.argv) == 3 and sys.argv[1] == '--create':
    names = sorted(read(os.path.join(sys.argv[2], '**/*.xml')))
    with open(BASELINE, 'w', encoding='utf-8') as f:
        f.write('\n'.join(names) + '\n')
    print(f'{len(names)} tests written to baseline-tests.txt')
    sys.exit()

with open(BASELINE, encoding='utf-8') as f:
    old = set(f.read().split('\n')) - {''}
new = read('**/target/surefire-reports/TEST-*.xml', '**/target/failsafe-reports/TEST-*.xml')
broken = [n for n, ok in new.items() if not ok]
missing = sorted(old - set(new))

print(f'baseline={len(old)} now={len(new)} missing={len(missing)} new={len(set(new) - old)} broken={len(broken)}')
for n in missing:
    print('  missing', n)
for n in sorted(set(new) - old):
    print('  new    ', n)
for n in broken:
    print('  broken ', n)
sys.exit(1 if missing or broken else 0)
