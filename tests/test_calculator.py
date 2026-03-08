import pytest
from src.calculator import Calculator


@pytest.fixture
def calc():
    return Calculator()


def test_add(calc):
    assert calc.add(2, 3) == 5


def test_add_negative(calc):
    assert calc.add(-1, -1) == -2


def test_subtract(calc):
    assert calc.subtract(10, 4) == 6


def test_multiply(calc):
    assert calc.multiply(3, 7) == 21


def test_divide(calc):
    assert calc.divide(10, 2) == 5.0


def test_divide_by_zero(calc):
    with pytest.raises(ValueError):
        calc.divide(10, 0)


# ──────────────────────────────────────────────
# Uncomment to demo a failing test:
#
# def test_add_broken(calc):
#     assert calc.add(2, 2) == 5  # This WILL fail — on purpose!
# ──────────────────────────────────────────────
