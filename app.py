from flask import Flask, request, jsonify, render_template
from db import get_db_connection
from pymongo import MongoClient
import datetime
import mysql.connector

# 🔥 THE ML UPGRADES
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.metrics.pairwise import cosine_similarity

app = Flask(__name__)

# ================== NOSQL CONNECTION (MONGODB) ==================
try:
    mongo_client = MongoClient("mongodb://localhost:27017/")
    mongo_db = mongo_client["internship_nosql_db"]
    activity_logs = mongo_db["logs"]
    print("✅ Connected to MongoDB successfully!")
except Exception as e:
    print("❌ MongoDB connection failed:", e)

# ================== HOME ==================
@app.route('/')
def home():
    return render_template('index.html')

# ================== UPGRADE 2: LOGIN AUTHENTICATION ==================
@app.route('/login', methods=['POST'])
def login():
    data = request.json
    email = data.get('email')

    db = get_db_connection()
    cursor = db.cursor(dictionary=True)

    try:
        cursor.execute("SELECT user_id, name FROM users WHERE email = %s", (email,))
        user = cursor.fetchone()

        if user:
            return jsonify({"message": f"Welcome back, {user['name']}!", "user_id": user['user_id']})
        else:
            return jsonify({"error": "Email not found. Please create a profile first."}), 404

    except Exception as e:
        return jsonify({"error": str(e)}), 500
    finally:
        cursor.close()
        db.close()

# ================== ADD USER + SKILLS ==================
@app.route('/add_user', methods=['POST'])
def add_user():
    data = request.json
    db = get_db_connection()
    cursor = db.cursor()

    try:
        query = """
        INSERT INTO users (name, email, cgpa, branch)
        VALUES (%s, %s, %s, %s)
        """
        values = (data['name'], data['email'], data['cgpa'], data['branch'])

        cursor.execute(query, values)
        user_id = cursor.lastrowid  

        for skill_id in data.get('skills', []):
            cursor.execute(
                "INSERT INTO user_skills (user_id, skill_id) VALUES (%s, %s)",
                (user_id, skill_id)
            )

        db.commit()
        return jsonify({"message": f"User added successfully (ID: {user_id})", "user_id": user_id})

    except Exception as e:
        db.rollback()
        return jsonify({"error": str(e)}), 500

    finally:
        cursor.close()
        db.close()


# ================== UPGRADE 1 & 4: REAL AI RECOMMENDATION ENGINE ==================
@app.route('/recommend/<int:user_id>', methods=['GET'])
def recommend(user_id):
    db = get_db_connection()
    cursor = db.cursor(dictionary=True)

    try:
        # 1. Get the User's Skills and CGPA
        cursor.execute("""
            SELECT u.cgpa, GROUP_CONCAT(s.skill_name SEPARATOR ' ') AS user_skills_str,
                   GROUP_CONCAT(s.skill_name) AS user_skills_list
            FROM users u
            JOIN user_skills us ON u.user_id = us.user_id
            JOIN skills s ON us.skill_id = s.skill_id
            WHERE u.user_id = %s
            GROUP BY u.user_id
        """, (user_id,))
        user_data = cursor.fetchone()

        if not user_data or not user_data['user_skills_str']:
            return jsonify([]) # No skills, no matches

        user_cgpa = user_data['cgpa']
        user_skills_text = user_data['user_skills_str']
        user_skills_set = set(user_data['user_skills_list'].split(','))

        # 2. Get all Internships the user is academically eligible for
        cursor.execute("""
            SELECT i.internship_id, i.title, c.company_name, 
                   GROUP_CONCAT(s.skill_name SEPARATOR ' ') AS job_skills_str,
                   GROUP_CONCAT(s.skill_name) AS job_skills_list
            FROM internships i
            JOIN companies c ON i.company_id = c.company_id
            JOIN internship_skills is_s ON i.internship_id = is_s.internship_id
            JOIN skills s ON is_s.skill_id = s.skill_id
            WHERE i.required_cgpa <= %s
            GROUP BY i.internship_id
        """, (user_cgpa,))
        jobs = cursor.fetchall()

        if not jobs:
            return jsonify([])

        # 3. AI LOGIC: Cosine Similarity Vectorization
        job_texts = [job['job_skills_str'] for job in jobs]
        documents = [user_skills_text] + job_texts 

        vectorizer = CountVectorizer()
        vectors = vectorizer.fit_transform(documents).toarray()
        
        # Compare User (Vector 0) against all Jobs (Vectors 1 to N)
        cosine_scores = cosine_similarity([vectors[0]], vectors[1:])[0]

        # 4. Format Output with Explanations
        recommendations = []
        for idx, job in enumerate(jobs):
            score = round(cosine_scores[idx] * 100) 
            if score > 0:
                # Find the exact intersection of skills for the explanation
                job_skills_set = set(job['job_skills_list'].split(','))
                matched_skills = list(user_skills_set.intersection(job_skills_set))

                recommendations.append({
                    "internship_id": job["internship_id"],
                    "title": job["title"],
                    "company": job["company_name"],
                    "match_score": score,
                    "explanation": f"You matched because you know: {', '.join(matched_skills)}"
                })

        # Sort by best match
        recommendations = sorted(recommendations, key=lambda x: x['match_score'], reverse=True)
        
        # 🔥 ADD THIS LINE: Keep only the Top 5 highest scoring matches
        top_5_recommendations = recommendations[:5] 
        
        return jsonify(top_5_recommendations)
    except Exception as e:
        return jsonify({"error": str(e)}), 500
    finally:
        cursor.close()
        db.close()


# ================== SKILL GAP ==================
@app.route('/skill-gap/<int:user_id>/<int:internship_id>', methods=['GET'])
def skill_gap(user_id, internship_id):
    db = get_db_connection()
    cursor = db.cursor(dictionary=True)

    query = """
    SELECT s.skill_name 
    FROM internship_skills iskill
    JOIN skills s ON iskill.skill_id = s.skill_id
    WHERE iskill.internship_id = %s
    AND iskill.skill_id NOT IN (
        SELECT skill_id FROM user_skills WHERE user_id = %s
    )
    """

    try:
        cursor.execute(query, (internship_id, user_id))
        results = cursor.fetchall()
        return jsonify(results)
    except Exception as e:
        return jsonify({"error": str(e)}), 500
    finally:
        cursor.close()
        db.close()


# ================== UPGRADE 3: APPLY (WITH DUPLICATE PREVENTION) ==================
@app.route('/apply', methods=['POST'])
def apply():
    data = request.json
    user_id = data['user_id']
    internship_id = data['internship_id']

    db = get_db_connection()
    cursor = db.cursor()

    try:
        # PL/SQL REQUIREMENT: Use Stored Procedure
        cursor.callproc('ApplyForInternship', (user_id, internship_id))
        db.commit()

        # NOSQL REQUIREMENT: Save log to MongoDB
        try:
            activity_logs.insert_one({
                "user_id": user_id,
                "action": "Applied for internship ID: " + str(internship_id),
                "timestamp": datetime.datetime.now()
            })
        except Exception:
            pass # Fails safely if Mongo is down

        return jsonify({"message": "Applied successfully!"})

    # 🔥 PREVENT DUPLICATE APPLY 
    except mysql.connector.Error as err:
        db.rollback()
        # 1062 is the specific MySQL error code for a duplicate unique entry
        if err.errno == 1062:
            return jsonify({"error": "You have already applied for this role!"}), 400
        return jsonify({"error": str(err)}), 500
        
    except Exception as e:
        db.rollback()
        return jsonify({"error": str(e)}), 500

    finally:
        cursor.close()
        db.close()


# ================== ADMIN DASHBOARD (ALL APPLICATIONS) ==================
@app.route('/all_applications', methods=['GET'])
def get_all_applications():
    db = get_db_connection()
    cursor = db.cursor(dictionary=True)

    query = """
    SELECT 
        a.application_id, 
        u.user_id, 
        u.name, 
        i.title AS internship, 
        c.company_name AS company, 
        a.status
    FROM applications a
    JOIN users u ON a.user_id = u.user_id
    JOIN internships i ON a.internship_id = i.internship_id
    JOIN companies c ON i.company_id = c.company_id
    ORDER BY a.application_id DESC
    """

    try:
        cursor.execute(query)
        results = cursor.fetchall()
        return jsonify(results)
    except Exception as e:
        return jsonify({"error": str(e)}), 500
    finally:
        cursor.close()
        db.close()

# ================== RUN SERVER ==================
if __name__ == '__main__':
    print("🚀 Server starting...")
    app.run(debug=True)