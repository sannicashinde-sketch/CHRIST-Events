from flask import Flask, request, jsonify, session, send_from_directory
from werkzeug.security import generate_password_hash, check_password_hash
import sqlite3
import os

app = Flask(__name__)

# Secret key for secure login sessions
app.secret_key = os.environ["SECRET_KEY"]

DATABASE = "database.db"


# Connect to SQLite database
def get_db():
    conn = sqlite3.connect(DATABASE)
    conn.row_factory = sqlite3.Row
    return conn


# Create student table
# Create student and event registration tables
def create_database():
    conn = get_db()

    # Student table
    conn.execute("""
        CREATE TABLE IF NOT EXISTS students (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT UNIQUE NOT NULL,
            department TEXT NOT NULL,
            password TEXT NOT NULL
        )
    """)

    # Event registration table
    conn.execute("""
        CREATE TABLE IF NOT EXISTS event_registrations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            student_id INTEGER NOT NULL,
            event_name TEXT NOT NULL,
            registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (student_id) REFERENCES students(id)
        )
    """)

    conn.commit()
    conn.close()


# Open existing website
@app.route("/")
def home():
    return send_from_directory(".", "index.html")


# STUDENT SIGN UP
@app.route("/api/signup", methods=["POST"])
def signup():
    data = request.get_json()

    name = data.get("name", "").strip()
    email = data.get("email", "").strip().lower()
    department = data.get("department", "").strip()
    password = data.get("password", "")

    if not all([name, email, department, password]):
        return jsonify({"message": "Please fill in all fields."}), 400

    if len(password) < 8:
        return jsonify({"message": "Password must have at least 8 characters."}), 400

    hashed_password = generate_password_hash(password)

    conn = get_db()

    try:
        conn.execute(
            """INSERT INTO students (name, email, department, password)
               VALUES (?, ?, ?, ?)""",
            (name, email, department, hashed_password)
        )
        conn.commit()

        return jsonify({"message": "Account created successfully!"}), 201

    except sqlite3.IntegrityError:
        return jsonify({"message": "This email is already registered."}), 409

    finally:
        conn.close()


# STUDENT SIGN IN
@app.route("/api/login", methods=["POST"])
def login():
    data = request.get_json()

    email = data.get("email", "").strip().lower()
    password = data.get("password", "")

    conn = get_db()
    student = conn.execute(
        "SELECT * FROM students WHERE email = ?", (email,)
    ).fetchone()
    conn.close()

    if student and check_password_hash(student["password"], password):
        session.clear()
        session["student_id"] = student["id"]

        return jsonify({"message": "Login successful!"})

    return jsonify({"message": "Invalid email or password."}), 401


# CHECK LOGGED-IN STUDENT
@app.route("/api/me")
def current_student():
    if "student_id" not in session:
        return jsonify({"logged_in": False}), 401

    conn = get_db()
    student = conn.execute(
        "SELECT id, name, email, department FROM students WHERE id = ?",
        (session["student_id"],)
    ).fetchone()
    conn.close()

    if not student:
        session.clear()
        return jsonify({"logged_in": False}), 401

    return jsonify({
        "logged_in": True,
        "student": dict(student)
    })
# EVENT REGISTRATION
@app.route("/api/register-event", methods=["POST"])
def register_event():
    if "student_id" not in session:
        return jsonify({"message": "Please sign in first."}), 401

    data = request.get_json() or {}
    event_name = data.get("event_name", "").strip()

    allowed_events = [
        "Tech Fest 2026",
        "Cultural Night",
        "Sports Meet"
    ]

    if event_name not in allowed_events:
        return jsonify({"message": "Please select a valid event."}), 400

    conn = get_db()

    conn.execute(
        """INSERT INTO event_registrations (student_id, event_name)
           VALUES (?, ?)""",
        (session["student_id"], event_name)
    )

    conn.commit()
    conn.close()

    return jsonify({"message": "Event registration successful!"}), 201

# STUDENT LOGOUT
@app.route("/api/logout", methods=["POST"])
def logout():
    session.clear()
    return jsonify({"message": "Logged out successfully."})


if __name__ == "__main__":
    create_database()
    app.run(debug=True)

