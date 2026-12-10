import pytest
from unittest.mock import Mock
from app.helpers import to_dict, format_validation_error


def test_to_dict_success():
    model = Mock()
    model.dict.return_value = {"name": "Banana"}

    result = to_dict(model)

    assert result == {"name": "Apple"}


def test_to_dict_invalid_object():
    with pytest.raises(ValueError):
        to_dict("invalid object")


def test_missing_field():
    error = Mock()
    error.errors.return_value = [
        {
            "loc": ["name"],
            "type": "value_error.missing"
        }
    ]

    result = format_validation_error(error)

    assert result == "The field 'name' cannot be empty."


def test_invalid_type():
    error = Mock()
    error.errors.return_value = [
        {
            "loc": ["quantity"],
            "type": "type_error",
            "ctx": {"expected_type": "integer"}
        }
    ]

    result = format_validation_error(error)

    assert result == (
        "The field 'quantity' has an invalid type. "
        "Please provide a valid integer."
    )


def test_minimum_value():
    error = Mock()
    error.errors.return_value = [
        {
            "loc": ["quantity"],
            "type": "value_error.number.not_ge",
            "ctx": {"limit_value": 1}
        }
    ]

    result = format_validation_error(error)

    assert result == (
        "The field 'quantity' should be greater "
        "than or equal to 1."
    )
      
  
