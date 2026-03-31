# 🧠 SmartInternship

> **A DBMS-driven full-stack system that recommends internships using SQL logic, tracks applications, and provides analytics through a normalized relational database.**

SmartInternship is a comprehensive, full-stack web application designed to bridge the gap between students and companies. By leveraging a robust relational database schema, it dynamically matches users to internships based on their technical and soft skills, handles application tracking, and provides insightful analytics for both applicants and recruiters.

---

## 🏗️ Tech Stack

* **Frontend:** HTML, CSS (Dark UI Theme), JavaScript
* **Backend:** Flask (Python)
* **Database:** MySQL
* **Core Concepts:** DBMS, SQL, Joins, Aggregation, Transactions, Triggers, Normalization, Indexing

---

## 🔥 Core Features

* 👤 **User Management:** Dynamic user profile creation with an interactive skill selection and tag system.
* 🧠 **Smart Recommendation Engine:** Utilizes advanced SQL (`JOIN`, `GROUP BY`, `COUNT`) to calculate a match percentage and return sorted, personalized internship opportunities.
    * *Match % = (matched skills / total required skills) * 100*
* 💡 **Skill Gap Analysis:** Highlights missing skills for specific internships, helping users identify areas for improvement.
* 📄 **Application System & Tracking:** Seamless application process directly from the UI, ensuring data consistency via SQL Transactions (`START TRANSACTION` + `COMMIT`).
* ⚡ **Automated Logging:** Database triggers (`AFTER INSERT ON applications`) automatically log system actions.
* 🧑‍💼 **Company Dashboard:** Analytics view showing the number of applications per internship and popular roles.
* 🎨 **Modern UI/UX:** Features a sleek dark theme, card-based layout, loading spinners, dynamic skill search, and toast notifications for a smooth user experience.

---

## 🗄️ Database Design

The database is fully normalized to ensure data integrity and minimize redundancy.

| Table | Description |
| :--- | :--- |
| `users` | Stores user information (Name, CGPA, Branch, Year). Uses `AUTO_INCREMENT` for IDs. |
| `skills` | A comprehensive dictionary of all technical and soft skills. |
| `user_skills` | Resolves the many-to-many relationship between users and their possessed skills. |
| `companies` | Normalized table storing specific company details. |
| `internships` | Stores available internship roles, linked directly to the `companies` table via Foreign Key. |
| `internship_skills` | Maps the required skills to each specific internship role. |
| `applications` | Tracks which user applied to which internship and monitors application status. |
| `logs` | Automatically populated via SQL Triggers to track system events. |

---

## 🔗 Backend APIs (Flask)

| Endpoint | Method | Function |
| :--- | :--- | :--- |
| `/add_user` | `POST` | Registers a new user and maps their selected skills. |
| `/recommend/<id>` | `GET` | Fetches and calculates internship recommendations for a specific user ID. |
| `/apply` | `POST` | Processes a user's application to an internship (Uses Transactions). |
| `/applications/<id>`| `GET` | Retrieves the application history and status for a user. |
| `/stats` | `GET` | Fetches data for the company analytics dashboard. |
| `/skill-gap/<user>/<internship>` | `GET` | Calculates and returns the specific skill gap for a role. |

---

## 🧪 System Workflow

1.  **Profile Creation:** User enters their academic profile and selects their skills.
2.  **Data Storage:** Details are stored securely in the MySQL database.
3.  **Recommendation Request:** User requests tailored internship matches.
4.  **SQL Execution:** The backend executes complex SQL queries to match user skills against internship requirements.
5.  **Result Display:** Internships are displayed on the UI alongside a calculated Match Percentage.
6.  **Application:** The user applies for a role. The transaction is committed, and an automated trigger logs the action.
7.  **Dashboard Update:** Both the user's application history and the company's tracking dashboards are updated in real-time.

---

## 💥 What Makes This Project Strong

* **Logic Over CRUD:** Moves beyond basic Create/Read/Update/Delete operations by integrating complex matching logic directly at the database level.
* **Real-World Application:** Solves a genuine problem for students seeking relevant experience.
* **Full-Stack Integration:** Seamlessly connects a modern UI, a Python backend, and a rigorous relational database architecture.
* **Data Integrity & Automation:** Utilizes ACID properties, indexing for performance, and triggers for hands-off logging.

---

## 🚀 Future Improvements

* [ ] Admin Panel UI for system-wide management.
* [ ] Secure User Authentication (JWT/OAuth).
* [ ] Resume upload and automatic skill parsing.
* [ ] Machine Learning integration for advanced, predictive recommendations.
* [ ] Cloud Deployment (e.g., Render, AWS, or Heroku).

---
*Created by Uttkarsh S. Hulke