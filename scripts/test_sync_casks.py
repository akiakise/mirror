import hashlib
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import Mock, patch

import sync_casks as sync


def editor_source(version, arm, intel):
    return f'''cask "editor" do
  arch arm: "darwin-arm64", intel: "darwin"

  on_big_sur :or_older do
    version "1.0"
    sha256 arm:   "{'a' * 64}",
           intel: "{'b' * 64}"
  end
  on_monterey :or_newer do
    version "{version}"
    sha256 arm:   "{arm * 64}",
           intel: "{intel * 64}"
  end

  url "https://example.org/#{{version}}/#{{arch}}/stable"
  app "Editor.app"
end
'''.encode()


def editor_metadata(version, arm, intel, source, commit):
    return {
        "token": "editor", "version": version, "sha256": arm * 64, "url_specs": {},
        "url": f"https://example.org/{version}/darwin-arm64/stable",
        "ruby_source_path": "Casks/e/editor.rb", "tap_git_head": commit,
        "ruby_source_checksum": {"sha256": hashlib.sha256(source).hexdigest()},
        "supported_platforms": ["arm64_monterey", "monterey", "arm64_big_sur", "big_sur"],
        "variations": {
            "monterey": {"url": f"https://example.org/{version}/darwin/stable", "sha256": intel * 64},
            "arm64_big_sur": {"url": "https://example.org/1.0/darwin-arm64/stable", "version": "1.0", "sha256": "a" * 64},
            "big_sur": {"url": "https://example.org/1.0/darwin/stable", "version": "1.0", "sha256": "b" * 64},
        },
    }


class CaskSyncTest(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        (self.root / "Casks").mkdir()
        (self.root / "bucket").mkdir()
        (self.root / "README.md").write_text(f"{sync.CATALOG_START}\n{sync.CATALOG_END}\n")
        self.catalog = self.root / sync.MIRROR_LIST
        self.catalog.write_text(json.dumps({"homebrew": {"editor": {}}, "scoop": {}}))
        self.cask = self.root / "Casks/editor.rb"
        self.old_commit, self.head = "1" * 40, "2" * 40
        self.old = editor_source("2.0", "c", "d")
        self.new = editor_source("2.1", "e", "f")
        self.api = f"{sync.CASK_API}/editor.json"
        self.head_url = f"{sync.UPSTREAM_RAW}/{self.head}/Casks/e/editor.rb"
        self.old_url = f"{sync.UPSTREAM_RAW}/{self.old_commit}/Casks/e/editor.rb"
        metadata = editor_metadata("2.0", "c", "d", self.old, self.old_commit)
        self.responses = {self.api: json.dumps(metadata).encode(), self.head_url: self.old, self.old_url: self.old}
        self.progress = Mock(spec=sync.ProgressLog)
        self.progress.command.return_value = f"{self.head}\tHEAD\n".encode()
        self.enterContext(patch.object(sync, "ROOT", self.root))
        self.enterContext(patch.object(sync, "download", side_effect=lambda progress, url: self.responses[url]))
        self.enterContext(patch.object(sync, "github_list", return_value=[]))
        self.publish = self.enterContext(patch.object(sync, "publish_release"))
        self.sync()
        self.publish.reset_mock()
        self.responses[self.head_url] = self.new

    def sync(self, check=False):
        return sync.sync("owner/mirror", "", check, self.progress)

    def test_stale_api_updates_four_assets_and_skips_on_retry_and_api_catchup(self):
        baseline = self.catalog.read_bytes(), self.cask.read_bytes()
        self.sync(check=True)
        self.assertEqual((self.catalog.read_bytes(), self.cask.read_bytes()), baseline)
        self.publish.assert_not_called()
        self.assertEqual(self.sync(), [("homebrew", "editor", "2.1")])
        tag, _, assets = self.publish.call_args.args[1:4]
        self.assertEqual(tag, "mirror-editor--2.1")
        self.assertCountEqual(assets.values(), [
            ("https://example.org/2.1/darwin-arm64/stable", "e" * 64),
            ("https://example.org/2.1/darwin/stable", "f" * 64),
            ("https://example.org/1.0/darwin-arm64/stable", "a" * 64),
            ("https://example.org/1.0/darwin/stable", "b" * 64),
        ])
        self.assertEqual(sync.cask_versions(self.cask.read_text()), {"1.0", "2.1"})
        self.assertEqual(sync.referenced_tags("owner/mirror", self.cask.read_text()), {tag})
        self.assertIn('app "Editor.app"', self.cask.read_text())
        self.publish.reset_mock()
        catalog = self.catalog.read_bytes()
        self.assertEqual(self.sync(), [])
        self.responses[self.api] = json.dumps(editor_metadata("2.1", "e", "f", self.new, self.head)).encode()
        self.assertEqual(self.sync(), [])
        self.assertEqual(self.catalog.read_bytes(), catalog)
        self.publish.assert_not_called()

    def test_hash_change_without_version_change(self):
        self.responses[self.head_url] = editor_source("2.0", "e", "d")
        self.assertEqual(self.sync(), [("homebrew", "editor", "2.0")])
        self.assertIn(("https://example.org/2.0/darwin-arm64/stable", "e" * 64), self.publish.call_args.args[3].values())

    def test_platform_rule_change_waits_and_allows_other_packages_to_sync(self):
        self.responses[self.head_url] = self.new.replace(b"on_monterey", b"on_ventura")
        before = json.loads(self.catalog.read_text())
        before["scoop"]["other"] = {}
        self.catalog.write_text(json.dumps(before))
        self.responses["https://raw.githubusercontent.com/ScoopInstaller/Main/master/bucket/other.json"] = json.dumps({
            "version": "3.0", "url": "https://example.org/other.zip", "hash": "3" * 64,
        }).encode()
        original = self.cask.read_bytes()
        with self.assertRaisesRegex(ValueError, "无法完成预检.*homebrew/editor"):
            self.sync(check=True)
        self.assertEqual(self.sync(), [("scoop", "other", "3.0")])
        self.assertEqual(self.cask.read_bytes(), original)
        self.assertEqual(json.loads(self.catalog.read_text())["homebrew"], before["homebrew"])
        self.assertIn("`2.0`", (self.root / "README.md").read_text())

    def test_mismatched_pinned_source_is_rejected(self):
        self.responses[self.old_url] = self.new
        with self.assertRaisesRegex(ValueError, "SHA-256 不匹配"):
            self.sync()
        self.publish.assert_not_called()

    def test_version_dependent_platform_rule_waits_for_api(self):
        rule = b'  depends_on macos: :ventura if version.major.to_i >= 3\n'
        previous = self.old.replace(b'  app ', rule + b'  app ')
        updated = editor_source("3.0", "e", "f").replace(b'  app ', rule + b'  app ')
        self.responses[self.api] = json.dumps(editor_metadata("2.0", "c", "d", previous, self.old_commit)).encode()
        self.responses[self.old_url] = previous
        self.responses[self.head_url] = updated
        with self.assertRaisesRegex(ValueError, "无法完成预检.*homebrew/editor"):
            self.sync(check=True)
        self.publish.assert_not_called()

    def test_versions_bucket_uses_versions_upstream(self):
        self.responses[self.head_url] = self.old
        catalog = json.loads(self.catalog.read_text())
        catalog["scoop"]["llama.cpp-cu13"] = {"bucket": "versions"}
        self.catalog.write_text(json.dumps(catalog))
        self.responses["https://raw.githubusercontent.com/ScoopInstaller/Versions/master/bucket/llama.cpp-cu13.json"] = json.dumps({
            "version": "b13269",
            "architecture": {
                "64bit": {"url": "https://example.org/llama-x64.zip", "hash": "3" * 64},
                "arm64": {"url": "https://example.org/llama-arm64.zip", "hash": "4" * 64},
            },
        }).encode()

        self.assertEqual(self.sync(), [("scoop", "llama.cpp-cu13", "b13269")])

        tag, _, assets = self.publish.call_args.args[1:4]
        self.assertEqual(tag, "scoop-mirror-llama.cpp-cu13--b13269")
        self.assertEqual(len(assets), 2)
        self.assertIn("llama-cpp-cu13-b13269-windows-x64-", self.root.joinpath("bucket/llama.cpp-cu13.json").read_text())
        self.assertIn(
            "https://github.com/ScoopInstaller/Versions/blob/master/bucket/llama.cpp-cu13.json",
            self.root.joinpath("README.md").read_text(),
        )


if __name__ == "__main__":
    unittest.main()
