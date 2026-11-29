import unittest

from src.app import somar, dividir


class TestAplicacao(unittest.TestCase):

    def test_somar(self):
        self.assertEqual(somar(10, 5), 15)

    def test_dividir(self):
        self.assertEqual(dividir(10, 2), 5)

    def test_dividir_por_zero(self):
        with self.assertRaises(ValueError):
            dividir(10, 0)


if __name__ == "__main__":
    unittest.main()
