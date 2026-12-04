import sqlite3
from datetime import datetime
from flask import Flask, jsonify, render_template, request

app = Flask(__name__)
DB_NAME = "coffee.db"


def init_db():
    with sqlite3.connect(DB_NAME) as conn:
        conn.execute("""
            CREATE TABLE IF NOT EXISTS ratings (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                coffee_name TEXT NOT NULL,
                origin_or_cafe TEXT,
                rating INTEGER NOT NULL CHECK(rating >= 1 AND rating <= 5),
                notes TEXT,
                created_at TEXT NOT NULL
            )
        """)


@app.route("/")
def index():
    return render_template("index.html")


@app.route("/api/ratings", methods=["GET"])
def get_ratings():
    with sqlite3.connect(DB_NAME) as conn:
        conn.row_factory = sqlite3.Row
        cursor = conn.execute(
            "SELECT * FROM ratings ORDER BY id DESC"
        )
        ratings = [dict(row) for row in cursor.fetchall()]
    return jsonify(ratings)


@app.route("/api/ratings", methods=["POST"])
def add_rating():
    data = request.get_json() or {}
    coffee_name = (data.get("coffee_name") or "").strip()
    origin_or_cafe = (data.get("origin_or_cafe") or "").strip()
    notes = (data.get("notes") or "").strip()

    try:
        rating = int(data.get("rating", 0))
    except (TypeError, ValueError):
        rating = 0

    if not coffee_name:
        return jsonify({"error": "Coffee name is required"}), 400
    if rating < 1 or rating > 5:
        return jsonify({"error": "Rating must be between 1 and 5"}), 400

    created_at = datetime.now().strftime("%b %d, %Y")

    with sqlite3.connect(DB_NAME) as conn:
        cursor = conn.execute(
            """
            INSERT INTO ratings (coffee_name, origin_or_cafe, rating, notes, created_at)
            VALUES (?, ?, ?, ?, ?)
            """,
            (coffee_name, origin_or_cafe, rating, notes, created_at),
        )
        rating_id = cursor.lastrowid

    return jsonify({
        "id": rating_id,
        "coffee_name": coffee_name,
        "origin_or_cafe": origin_or_cafe,
        "rating": rating,
        "notes": notes,
        "created_at": created_at,
    }), 201


if __name__ == "__main__":
    init_db()
    app.run(debug=True)
