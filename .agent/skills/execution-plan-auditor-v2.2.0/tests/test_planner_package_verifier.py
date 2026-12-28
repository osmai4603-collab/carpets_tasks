from __future__ import annotations
import hashlib, json, shutil, subprocess, sys, tempfile, unittest, zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
SCRIPT=ROOT/'tools/verify_planner_package.py'
PIN='c739b879cdf3d542767fa0a051b4fb689bb85934f0339d8581a070cab6bc9019'
class PlannerPackageVerifierTests(unittest.TestCase):
    def test_rejects_unpinned_archive_hash(self):
        with tempfile.TemporaryDirectory() as td:
            z=Path(td)/'fake.zip'
            with zipfile.ZipFile(z,'w') as f: f.writestr('x.txt','not the planner')
            r=subprocess.run([sys.executable,str(SCRIPT),'--archive',str(z),'--package-root',td],capture_output=True,text=True)
            self.assertEqual(r.returncode,1)
            self.assertIn('archive SHA-256 mismatch',r.stdout)
    def test_requires_explicit_package_root_and_does_not_extract(self):
        with tempfile.TemporaryDirectory() as td:
            z=Path(td)/'empty.zip'
            with zipfile.ZipFile(z,'w'): pass
            r=subprocess.run([sys.executable,str(SCRIPT),'--archive',str(z)],capture_output=True,text=True)
            self.assertEqual(r.returncode,2)
            self.assertIn('does not extract',r.stdout)
    def test_package_root_must_match_archive_member_bytes(self):
        from tools.verify_planner_package import verify_archive_tree
        with tempfile.TemporaryDirectory() as td:
            root=Path(td)/'root'; root.mkdir()
            (root/'nested').mkdir()
            (root/'nested'/'file.txt').write_text('original',encoding='utf-8')
            z=Path(td)/'source.zip'
            with zipfile.ZipFile(z,'w') as f:
                f.writestr('package/nested/file.txt','original')
            self.assertEqual(verify_archive_tree(z,root),[])
            (root/'nested'/'file.txt').write_text('tampered',encoding='utf-8')
            self.assertTrue(any('bytes differ' in e for e in verify_archive_tree(z,root)))
    def test_reports_expected_version_and_archive_pin_constants(self):
        source=SCRIPT.read_text(encoding='utf-8')
        self.assertIn("PINNED_VERSION = '4.1.0'",source)
        self.assertIn(PIN,source)
        self.assertIn("'urn:execution-plan:manifest:2.1.0'",source)
        self.assertIn("'urn:execution-plan:work-package:1.1.0'",source)
if __name__=='__main__': unittest.main()
