"""Small validation helpers for untrusted browser input (no Flask dependency)."""
from math import isfinite


class ValidationError(ValueError):
    """A readable message that the API returns with HTTP 400."""


def positive_id(value, field='id'):
    """Require an integer ID, excluding booleans and arbitrary strings."""
    if isinstance(value, bool) or not isinstance(value, int) or value <= 0 or value > 2_000_000_000:
        raise ValidationError(f'{field} must be a positive integer.')
    return value


def validate_design(data):
    """Validate one complete design/draft before writing any database rows."""
    if not isinstance(data, dict):
        raise ValidationError('Design must be a JSON object.')
    name = data.get('name', 'Untitled kitchen')
    if not isinstance(name, str) or not 1 <= len(name.strip()) <= 80:
        raise ValidationError('Design name must contain 1–80 characters.')
    template_id = positive_id(data.get('template_id'), 'template_id')
    items = data.get('items')
    if not isinstance(items, list) or len(items) > 60:
        raise ValidationError('Design items must be a list with at most 60 items.')
    cleaned = []
    for position, item in enumerate(items):
        if not isinstance(item, dict):
            raise ValidationError(f'Item {position + 1} must be an object.')
        variant_id = positive_id(item.get('variant_id'), 'variant_id')
        values = {}
        for key, low, high in [('x', -1000, 2000), ('y', -1000, 1500),
                               ('width', 20, 1200), ('height', 20, 1200),
                               ('rotation', -360, 360)]:
            raw = item.get(key)
            if isinstance(raw, bool) or not isinstance(raw, (int, float)) or not isfinite(raw):
                raise ValidationError(f'Item {position + 1} has invalid {key}.')
            if not low <= raw <= high:
                raise ValidationError(f'Item {position + 1} {key} is out of range.')
            values[key] = round(float(raw), 2)
        # Persist mirroring as a boolean; older saved designs default to unflipped.
        flipped = item.get('flipped', False)
        if not isinstance(flipped, bool):
            raise ValidationError(f'Item {position + 1} has invalid flipped value.')
        cleaned.append({'variant_id': variant_id, **values, 'flipped': flipped})
    return {'name': name.strip(), 'template_id': template_id, 'items': cleaned}
