# SPDX-FileCopyrightText: 2026 SAP SE or an SAP affiliate company and btp-terraform-samples contributors
# SPDX-License-Identifier: Apache-2.0

import unittest
from pathlib import Path

from libs.inspection.provider import TF_Provider


class CloudFoundryProviderTest(unittest.TestCase):
    def check_provider(self, source, versions):
        inspector = TF_Provider.__new__(TF_Provider)
        inspector.folder = Path("sample")
        inspector.findings = []
        inspector._check_providers("cloudfoundry", {
            "required_providers": {
                "cloudfoundry": {"source": source, "version_constraints": versions}
            }
        })
        return inspector.findings

    def test_maintained_provider(self):
        self.assertEqual(self.check_provider("Cloudfoundry/cloudfoundry", ["~> 1.19.0"]), [])

    def test_legacy_or_incomplete_namespace(self):
        for source in ["SAP/cloudfoundry", "cloudfoundry-community/cloudfoundry", "cloudfoundry", ""]:
            with self.subTest(source=source):
                self.assertTrue(self.check_provider(source, ["~> 1.19.0"]))

    def test_obsolete_or_missing_version(self):
        for versions in [["1.0.0-rc1"], ["0.53.1"], [">= 1.0.0"], []]:
            with self.subTest(versions=versions):
                self.assertTrue(self.check_provider("cloudfoundry/cloudfoundry", versions))


if __name__ == "__main__":
    unittest.main()
