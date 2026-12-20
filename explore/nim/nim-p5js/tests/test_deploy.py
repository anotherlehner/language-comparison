import importlib.util
from pathlib import Path
import tempfile
import unittest


spec = importlib.util.spec_from_file_location(
    "deploy", Path(__file__).resolve().parents[1] / "scripts/deploy.py"
)
deploy = importlib.util.module_from_spec(spec)
spec.loader.exec_module(deploy)


class DeployTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.directory = Path(directory.name)
        self.compiled = self.directory / "compiled.js"
        self.cart = self.directory / "cart.js"
        self.compiled.write_bytes(b"print('built');\n\n")

    def test_preserves_cartridge_compilation_and_permissions(self):
        prefix = b"// header\r\n" + deploy.START + b"\r\n"
        suffix = deploy.STOP + b"\r\n// <TILES>\r\n// 001:abcd\r\n"
        self.cart.write_bytes(prefix + b"old code\r\n" + suffix)
        self.cart.chmod(0o640)
        deploy.deploy(self.compiled, self.cart)
        expected = prefix + self.compiled.read_bytes() + suffix
        self.assertEqual(self.cart.read_bytes(), expected)
        self.assertEqual(self.cart.stat().st_mode & 0o777, 0o640)
        deploy.deploy(self.compiled, self.cart)
        self.assertEqual(self.cart.read_bytes(), expected)

    def test_adds_separator_when_compilation_has_no_final_newline(self):
        self.cart.write_bytes(deploy.START + b"\nold\n" + deploy.STOP + b"\n")
        self.compiled.write_bytes(b"built();")
        deploy.deploy(self.compiled, self.cart)
        self.assertEqual(
            self.cart.read_bytes(),
            deploy.START + b"\nbuilt();\n" + deploy.STOP + b"\n",
        )

    def test_invalid_markers_do_not_modify_cartridge(self):
        for original in (
            b"no markers\n",
            deploy.STOP + b"\n" + deploy.START + b"\n",
            deploy.START + b"\n" + deploy.START + b"\n" + deploy.STOP + b"\n",
            deploy.START + b"\n" + deploy.STOP + b"\n" + deploy.STOP + b"\n",
        ):
            with self.subTest(original=original):
                self.cart.write_bytes(original)
                with self.assertRaises(ValueError):
                    deploy.deploy(self.compiled, self.cart)
                self.assertEqual(self.cart.read_bytes(), original)

    def test_invalid_compilation_does_not_modify_cartridge(self):
        original = deploy.START + b"\nold\n" + deploy.STOP + b"\n"
        self.cart.write_bytes(original)
        for compiled in (b"", b"  \n", deploy.START + b"\n", deploy.STOP + b"\n"):
            with self.subTest(compiled=compiled):
                self.compiled.write_bytes(compiled)
                with self.assertRaises(ValueError):
                    deploy.deploy(self.compiled, self.cart)
                self.assertEqual(self.cart.read_bytes(), original)


if __name__ == "__main__":
    unittest.main()
