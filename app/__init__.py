"""MyKitchenSpace Flask app factory and shared error handling."""
import logging
import os
from pathlib import Path

from dotenv import load_dotenv
from flask import Flask, jsonify, render_template, request
from mysql.connector import Error as MySQLError
from werkzeug.exceptions import HTTPException

from . import db
from .validation import ValidationError

BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / '.env')


def create_app(test_config=None):
    """Configure Flask without requiring a database connection at startup."""
    app = Flask(__name__, template_folder=str(BASE_DIR / 'templates'),
                static_folder=str(BASE_DIR / 'static'))
    app.config.update(
        DB_HOST=os.getenv('DB_HOST', '127.0.0.1'),
        DB_PORT=int(os.getenv('DB_PORT', '3306')),
        DB_USER=os.getenv('DB_USER', 'mks_app'),
        DB_PASSWORD=os.getenv('DB_PASSWORD', ''),
        DB_NAME=os.getenv('DB_NAME', 'mykitchenspace'),
        MAX_CONTENT_LENGTH=8 * 1024 * 1024,
        JSON_SORT_KEYS=False,
    )
    if test_config:
        app.config.update(test_config)
    app.teardown_appcontext(db.close_connection)

    # Reject write requests from other browser origins; local-only, single-user application.
    @app.before_request
    def check_origin():
        if request.path.startswith('/api/') and request.method in {'POST', 'PUT', 'PATCH', 'DELETE'}:
            origin = request.headers.get('Origin')
            if origin and origin.rstrip('/') != request.host_url.rstrip('/'):
                return jsonify(error='Requests from another origin are not allowed.'), 403

    # Supply a friendly, non-sensitive error response to the frontend.
    @app.errorhandler(ValidationError)
    def invalid_input(error):
        return jsonify(error=str(error)), 400

    @app.errorhandler(MySQLError)
    def database_failed(error):
        logging.error('MySQL error: %s', type(error).__name__)
        return jsonify(error='Cannot access MySQL. Check the server, schema, and .env settings.'), 503

    @app.errorhandler(HTTPException)
    def http_failure(error):
        if request.path.startswith('/api/'):
            return jsonify(error=error.description), error.code
        return error

    @app.errorhandler(Exception)
    def unexpected_failure(error):
        app.logger.exception('Unhandled request failure')
        return jsonify(error='Unexpected server error.'), 500

    @app.after_request
    def response_headers(response):
        response.headers['X-Content-Type-Options'] = 'nosniff'
        response.headers['X-Frame-Options'] = 'DENY'
        if request.path.startswith('/api/'):
            response.headers['Cache-Control'] = 'no-store'
        return response

    # Five UI pages share one template and navbar.
    pages = {'/': ('home.html', 'home'), '/products': ('products.html', 'products'),
             '/wishlist': ('wishlist.html', 'wishlist'), '/canvas': ('canvas.html', 'canvas'),
             '/gallery': ('gallery.html', 'gallery')}
    for path, (template, page) in pages.items():
        def view(template_name=template, page_name=page):
            return render_template(template_name, page=page_name)
        app.add_url_rule(path, endpoint=f'page_{page}', view_func=view)

    from .api import api
    app.register_blueprint(api, url_prefix='/api')
    return app
