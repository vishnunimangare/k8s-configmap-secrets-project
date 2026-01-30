from flask import Flask
import os

app = Flask(__name__)

@app.route('/')
def index():
    app_name = os.getenv('APP_NAME', 'DefaultApp')
    db_user = os.getenv('DB_USER', 'root')
    db_pass = os.getenv('DB_PASS', 'password')
    return f"<h2>🚀 {app_name} Demo</h2><p>Database User: {db_user}</p><p>Password: {db_pass}</p>"

if __name__ == '__main__':
    # Allow the port to be configured via the PORT env var so the container and k8s
    # manifest can agree on which port the app listens on. Default to 8080.
    port = int(os.getenv('PORT', '8080'))
    app.run(host='0.0.0.0', port=port)
