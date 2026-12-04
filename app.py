from flask import Flask, jsonify, render_template, request

app = Flask(__name__)

DEFAULT_AVATAR = "https://api.dicebear.com/9.x/initials/svg?seed="


@app.route("/", methods=["GET", "POST"])
def index():
    profile_data = None

    if request.method == "POST":
        name = request.form.get("name", "").strip()
        bio = request.form.get("bio", "").strip()
        image_url = request.form.get("image_url", "").strip()

        if name:
            # Generate an initials avatar if no image URL is provided
            if not image_url:
                image_url = f"{DEFAULT_AVATAR}{name.replace(' ', '%20')}"

            profile_data = {
                "name": name,
                "bio": bio or "No bio provided.",
                "image_url": image_url,
            }

    return render_template("index.html", profile=profile_data)


# Optional JSON API endpoint if you prefer submitting via JavaScript Fetch
@app.route("/api/generate-card", methods=["POST"])
def generate_card_api():
    data = request.get_json() or {}
    name = (data.get("name") or "").strip()
    bio = (data.get("bio") or "").strip()
    image_url = (data.get("image_url") or "").strip()

    if not name:
        return jsonify({"error": "Name is required"}), 400

    if not image_url:
        image_url = f"{DEFAULT_AVATAR}{name.replace(' ', '%20')}"

    return jsonify({
        "name": name,
        "bio": bio or "No bio provided.",
        "image_url": image_url,
    })


if __name__ == "__main__":
    app.run(debug=True)
