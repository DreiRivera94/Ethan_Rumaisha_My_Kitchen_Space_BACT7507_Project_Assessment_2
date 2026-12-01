"""Start the local MyKitchenSpace application with: python run.py"""
from app import create_app

application = create_app()

if __name__ == '__main__':
    # Listen only on this computer: there is no public-facing account system.
    application.run(host='127.0.0.1', port=5000, debug=False)