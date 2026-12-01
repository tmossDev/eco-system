import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parents[1] / 'scripts'


class FeatureNamespaces(unittest.TestCase):
    def run_mapping(self, branch):
        return subprocess.check_output([SCRIPTS / 'feature-namespace.sh', branch], text=True).strip()

    def test_legacy_and_descriptive_mapping(self):
        self.assertEqual(self.run_mapping('feature/abc123'), 'abc123')
        name = self.run_mapping('feature/homelab-deploy')
        self.assertRegex(name, r'^f-[0-9a-f]{12}$')
        self.assertEqual(name, self.run_mapping('feature/homelab-deploy'))
        self.assertNotEqual(name, self.run_mapping('feature/homelab-deploy-2'))
        self.assertNotEqual(self.run_mapping('feature/default'), 'default')
        self.assertNotEqual(subprocess.run([SCRIPTS / 'feature-namespace.sh', 'main'], capture_output=True).returncode, 0)

    def test_refuses_unrelated_or_other_branch_namespace(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            temp = Path(temp_dir)
            fake = temp / 'kubectl'
            fake.write_text('#!/bin/sh\nif [ "$1" = get ]; then cat "$FAKE_NS"; else exit 0; fi\n')
            fake.chmod(0o755)
            state = temp / 'namespace.json'
            env = dict(os.environ, PATH=f'{temp}:{os.environ["PATH"]}', FAKE_NS=str(state))
            branch = 'feature/homelab-deploy'
            name = self.run_mapping(branch)
            command = [SCRIPTS / 'ensure-feature-namespace.sh', name, branch]
            state.write_text(json.dumps({'metadata': {'labels': {}}}))
            self.assertNotEqual(subprocess.run(command, env=env, capture_output=True).returncode, 0)
            labels = {'eco-system-managed-by': 'github-actions', 'eco-system-deployment': 'feature'}
            state.write_text(json.dumps({'metadata': {'labels': labels, 'annotations': {'eco-system.dev/feature-branch': 'feature/other'}}}))
            self.assertNotEqual(subprocess.run(command, env=env, capture_output=True).returncode, 0)
            state.write_text(json.dumps({'metadata': {'labels': labels, 'annotations': {'eco-system.dev/feature-branch': branch}}}))
            self.assertEqual(subprocess.run(command, env=env, capture_output=True).returncode, 0)

    def test_cleanup_protects_active_descriptive_branch_and_aborts_on_remote_failure(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            temp = Path(temp_dir)
            active = self.run_mapping('feature/homelab-deploy')
            stale = self.run_mapping('feature/old-long-branch')
            git = temp / 'git'
            git.write_text('#!/bin/sh\n[ -z "$FAIL_REMOTE" ] || exit 1\nprintf "a refs/heads/feature/homelab-deploy\\n"\n')
            git.chmod(0o755)
            kubectl = temp / 'kubectl'
            kubectl.write_text('''#!/bin/bash
if [[ "$1 $2" == "get namespaces" ]]; then printf '%s\\n' "$ACTIVE" "$STALE"; exit; fi
if [[ "$1 $2" == "get namespace" ]]; then
  if [[ "$*" == *'eco-system-deployment'* ]]; then printf feature; else printf github-actions; fi
  exit
fi
if [[ "$1 $2" == "delete namespace" ]]; then echo "$3" >> "$DELETIONS"; exit; fi
exit 1
''')
            kubectl.chmod(0o755)
            deleted = temp / 'deleted'
            env = dict(os.environ, PATH=f'{temp}:{os.environ["PATH"]}', ACTIVE=active, STALE=stale, DELETIONS=str(deleted), DRY_RUN='false')
            subprocess.run([SCRIPTS / 'cleanup-feature-namespaces.sh'], env=env, check=True, capture_output=True)
            self.assertEqual(deleted.read_text().splitlines(), [stale])
            deleted.unlink()
            env['FAIL_REMOTE'] = '1'
            self.assertNotEqual(subprocess.run([SCRIPTS / 'cleanup-feature-namespaces.sh'], env=env, capture_output=True).returncode, 0)
            self.assertFalse(deleted.exists())


if __name__ == '__main__':
    unittest.main()
