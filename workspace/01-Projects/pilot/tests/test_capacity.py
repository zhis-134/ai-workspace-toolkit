import unittest
from capacity import capacity


class CapacityTest(unittest.TestCase):
    def test_low(self):
        self.assertEqual(capacity(14.99), "pause")

    def test_threshold(self):
        self.assertEqual(capacity(15), "ready")

    def test_high(self):
        self.assertEqual(capacity(30), "ready")

    def test_invalid(self):
        for value in (-1, float("nan"), float("inf")):
            with self.subTest(value=value), self.assertRaises(ValueError):
                capacity(value)
