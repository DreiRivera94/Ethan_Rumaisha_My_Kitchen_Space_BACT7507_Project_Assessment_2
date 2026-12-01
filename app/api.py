"""Focused Flask endpoints; persistent application data lives in MySQL."""
from datetime import datetime
from pathlib import Path
from uuid import uuid4

from flask import Blueprint, abort, current_app, jsonify, request
from PIL import Image, ImageOps, UnidentifiedImageError

from . import db
from .validation import ValidationError, positive_id, validate_design

api = Blueprint('api', __name__)


def json_body():
    """Reject non-JSON requests before attempting to validate their content."""
    if not request.is_json:
        raise ValidationError('Send application/json content.')
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        raise ValidationError('Request body must be a JSON object.')
    return data


def check_references(design):
    """Prevent unknown room templates and product variants from being saved."""
    if not db.one_row('SELECT id FROM room_templates WHERE id = %s', (design['template_id'],)):
        raise ValidationError('The selected room template does not exist.')
    ids = sorted(set(item['variant_id'] for item in design['items']))
    if ids:
        placeholders = ','.join(['%s'] * len(ids))
        rows = db.all_rows(f'SELECT id FROM product_variants WHERE id IN ({placeholders})', tuple(ids))
        if len(rows) != len(ids):
            raise ValidationError('One or more kitchen product variants no longer exist.')


def replace_items(design_id, items):
    """Replace all placed items within the caller's single MySQL transaction."""
    db.execute('DELETE FROM design_items WHERE design_id = %s', (design_id,))
    for order, item in enumerate(items):
        db.execute('''INSERT INTO design_items
                  (design_id, variant_id, item_order, x, y, width, height, rotation, flipped)
                  VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)''',
                  (design_id, item['variant_id'], order, item['x'], item['y'],
                   item['width'], item['height'], item['rotation'], item['flipped']))


def design_detail(design_id, draft=False):
    """Load one saved kitchen with its items, including the chosen room background."""
    row = db.one_row('''SELECT d.id, d.name, d.template_id, d.is_draft, d.created_at,
                          d.updated_at, r.name AS room_name, r.image_path AS room_image
                          FROM designs d JOIN room_templates r ON d.template_id = r.id
                          WHERE d.id = %s AND d.is_draft = %s''',
                     (design_id, 1 if draft else 0))
    if not row:
        return None
    items = db.all_rows('''SELECT variant_id, x, y, width, height, rotation, flipped
                           FROM design_items WHERE design_id = %s ORDER BY item_order, id''', (design_id,))
    return {'id': row['id'], 'name': row['name'], 'template_id': row['template_id'],
            'room_name': row['room_name'], 'room_image': row['room_image'],
            'is_draft': bool(row['is_draft']),
            'created_at': row['created_at'].isoformat(),
            'updated_at': row['updated_at'].isoformat(),
            'items': [{k: float(v) if k in {'x', 'y', 'width', 'height', 'rotation'}
                       else bool(v) if k == 'flipped' else v
                       for k, v in item.items()} for item in items]}


@api.get('/health')
def health():
    """Check Flask-to-MySQL connectivity after configuring the database."""
    db.one_row('SELECT 1 AS connected')
    return jsonify(status='ok', database='connected')


@api.get('/products')
def products():
    """Search product records in MySQL, then attach each available SVG variant."""
    search = request.args.get('search', '', type=str).strip()[:70]
    category = request.args.get('category', '', type=str).strip()[:60]
    pattern = f'%{search}%'
    rows = db.all_rows('''SELECT id, slug, name, category, description, price,
                                 canvas_width, canvas_height
                          FROM products
                          WHERE (%s = '' OR category = %s)
                            AND (%s = '' OR name LIKE %s OR description LIKE %s)
                          ORDER BY category, name''',
                       (category, category, search, pattern, pattern))
    variants = db.all_rows('''SELECT id, product_id, color, image_path
                              FROM product_variants ORDER BY id''')
    indexed = {row['id']: {**row, 'price': float(row['price']), 'variants': []} for row in rows}
    for variant in variants:
        if variant['product_id'] in indexed:
            indexed[variant['product_id']]['variants'].append(variant)
    return jsonify(list(indexed.values()))


@api.get('/categories')
def categories():
    """Drive the category dropdown from database values, not hardcoded JS."""
    rows = db.all_rows('SELECT DISTINCT category FROM products ORDER BY category')
    return jsonify([row['category'] for row in rows])


@api.get('/room-templates')
def room_templates():
    """Return the six built-in rooms and any uploaded custom backgrounds."""
    return jsonify(db.all_rows('''SELECT id, name, image_path, is_custom
                                  FROM room_templates ORDER BY is_custom, id'''))


@api.post('/room-templates/upload')
def upload_room():
    """Safely convert a user photo to WebP; MySQL stores its room-template record."""
    incoming = request.files.get('image')
    if not incoming or not incoming.filename:
        raise ValidationError('Choose a PNG, JPG, or WebP kitchen photo.')
    if Path(incoming.filename).suffix.lower() not in {'.png', '.jpg', '.jpeg', '.webp'}:
        raise ValidationError('Only PNG, JPG, and WebP photos are supported.')
    try:
        with Image.open(incoming.stream) as source:
            if source.format not in {'PNG', 'JPEG', 'WEBP'}:
                raise ValidationError('This is not a supported image file.')
            if source.width * source.height > 20_000_000:
                raise ValidationError('Image is too large (maximum 20 megapixels).')
            photo = ImageOps.exif_transpose(source).convert('RGB')
            photo.thumbnail((1800, 1100), Image.Resampling.LANCZOS)
            identifier = uuid4().hex
            filename = f'{identifier}.webp'
            upload_dir = Path(current_app.static_folder) / 'uploads'
            upload_dir.mkdir(parents=True, exist_ok=True)
            target = upload_dir / filename
            photo.save(target, 'WEBP', quality=85)
    except (UnidentifiedImageError, OSError) as error:
        raise ValidationError('Image could not be opened.') from error
    try:
        name = f'My kitchen photo {datetime.now().strftime("%d %b %Y")}'
        image_path = f'/static/uploads/{filename}'
        new_id = db.execute('''INSERT INTO room_templates (name, image_path, is_custom)
                               VALUES (%s, %s, 1)''', (name, image_path))
        db.connection().commit()
        return jsonify(id=new_id, name=name, image_path=image_path, is_custom=True), 201
    except Exception:
        target.unlink(missing_ok=True)
        raise


@api.get('/wishlist')
def wishlist():
    """Return selected variant IDs; the catalogue supplies product display details."""
    rows = db.all_rows('SELECT variant_id FROM wishlist ORDER BY added_at DESC')
    return jsonify([row['variant_id'] for row in rows])


@api.post('/wishlist')
def wishlist_add():
    """Add a specific color variant once, using a unique MySQL primary key."""
    variant_id = positive_id(json_body().get('variant_id'), 'variant_id')
    if not db.one_row('SELECT id FROM product_variants WHERE id = %s', (variant_id,)):
        raise ValidationError('Unknown product variant.')
    db.execute('INSERT IGNORE INTO wishlist (variant_id) VALUES (%s)', (variant_id,))
    db.connection().commit()
    return jsonify(variant_id=variant_id), 201


@api.delete('/wishlist/<int:variant_id>')
def wishlist_remove(variant_id):
    """Remove an item without affecting the global product catalogue."""
    db.execute('DELETE FROM wishlist WHERE variant_id = %s', (positive_id(variant_id),))
    db.connection().commit()
    return '', 204


@api.get('/designs')
def list_designs():
    """Display only named saved designs, with each background and item count."""
    rows = db.all_rows('''SELECT d.id, d.name, d.template_id, d.updated_at,
                                 r.image_path AS room_image, COUNT(i.id) AS item_count
                          FROM designs d
                          JOIN room_templates r ON r.id = d.template_id
                          LEFT JOIN design_items i ON i.design_id = d.id
                          WHERE d.is_draft = 0
                          GROUP BY d.id, d.name, d.template_id, d.updated_at, r.image_path
                          ORDER BY d.updated_at DESC''')
    return jsonify([{**r, 'updated_at': r['updated_at'].isoformat()} for r in rows])


@api.get('/designs/<int:design_id>')
def get_design(design_id):
    """Open one saved kitchen, leaving all data in MySQL."""
    result = design_detail(positive_id(design_id))
    return jsonify(result) if result else abort(404, 'Kitchen design not found.')


@api.post('/designs')
def create_design():
    """Validate and commit the new design and all placed items atomically."""
    payload = validate_design(json_body())
    check_references(payload)
    design_id = db.execute('''INSERT INTO designs (name, template_id, is_draft)
                              VALUES (%s, %s, 0)''', (payload['name'], payload['template_id']))
    replace_items(design_id, payload['items'])
    db.connection().commit()
    return jsonify(id=design_id), 201


@api.put('/designs/<int:design_id>')
def update_design(design_id):
    """Update a saved design without changing the independent working draft."""
    design_id = positive_id(design_id)
    if not design_detail(design_id):
        abort(404, 'Kitchen design not found.')
    payload = validate_design(json_body())
    check_references(payload)
    db.execute('''UPDATE designs SET name = %s, template_id = %s, updated_at = NOW()
                  WHERE id = %s AND is_draft = 0''',
               (payload['name'], payload['template_id'], design_id))
    replace_items(design_id, payload['items'])
    db.connection().commit()
    return jsonify(id=design_id)


@api.delete('/designs/<int:design_id>')
def delete_design(design_id):
    """Delete a saved design and cascade its placed items, never the draft."""
    if not design_detail(positive_id(design_id)):
        abort(404, 'Kitchen design not found.')
    db.execute('DELETE FROM designs WHERE id = %s AND is_draft = 0', (design_id,))
    db.connection().commit()
    return '', 204


@api.get('/draft')
def get_draft():
    """Load the unique working draft, or a clean default if no draft exists."""
    data = design_detail(1, draft=True)
    return jsonify(data if data else {'id': None, 'name': 'Untitled kitchen',
                                       'template_id': 1, 'is_draft': True, 'items': []})


@api.put('/draft')
def save_draft():
    """Persist unsaved canvas work in MySQL, not browser localStorage."""
    payload = validate_design(json_body())
    check_references(payload)
    db.execute('''INSERT INTO designs (id, name, template_id, is_draft)
                  VALUES (1, %s, %s, 1)
                  ON DUPLICATE KEY UPDATE name = VALUES(name), template_id = VALUES(template_id),
                  updated_at = NOW()''', (payload['name'], payload['template_id']))
    replace_items(1, payload['items'])
    db.connection().commit()
    return jsonify(id=1, message='Draft saved in MySQL.')
