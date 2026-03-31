DROP DATABASE IF EXISTS internship_db;
CREATE DATABASE internship_db;
USE internship_db;

-- =====================================
-- 1. CREATE CORE TABLES
-- =====================================
-- Notice the AUTO_INCREMENT = 1001 at the very end of this table!
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    cgpa DECIMAL(3,2),
    branch ENUM('Computer Science', 'Information Technology', 'Artificial Intelligence', 'Data Science', 'Machine Learning', 'Software Engineering', 'Electronics & Telecom', 'Other') NOT NULL
) AUTO_INCREMENT = 1001; 

CREATE TABLE skills (
    skill_id INT PRIMARY KEY, 
    skill_name VARCHAR(50) UNIQUE
);

CREATE TABLE companies (
    company_id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(100) UNIQUE,
    location VARCHAR(50)
);

CREATE TABLE internships (
    internship_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100),
    company_id INT,
    required_cgpa DECIMAL(3,2),
    stipend INT,
    FOREIGN KEY (company_id) REFERENCES companies(company_id)
);

-- =====================================
-- 2. CREATE MAPPING TABLES 
-- =====================================
CREATE TABLE user_skills (
    user_id INT,
    skill_id INT,
    PRIMARY KEY (user_id, skill_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE CASCADE
);

CREATE TABLE internship_skills (
    internship_id INT,
    skill_id INT,
    PRIMARY KEY (internship_id, skill_id),
    FOREIGN KEY (internship_id) REFERENCES internships(internship_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE CASCADE
);

CREATE TABLE applications (
    application_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    internship_id INT,
    status VARCHAR(20) DEFAULT 'Applied',
    applied_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (internship_id) REFERENCES internships(internship_id)
);

CREATE TABLE logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(100),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================
-- 3. VIEWS, INDEXES & PL/SQL 
-- =====================================
CREATE INDEX idx_user ON user_skills(user_id);
CREATE INDEX idx_internship ON internship_skills(internship_id);
CREATE INDEX idx_user_cgpa ON users(cgpa); 

CREATE VIEW vw_admin_dashboard AS
SELECT a.application_id, u.user_id, u.name, i.title AS internship, c.company_name AS company, a.status
FROM applications a
JOIN users u ON a.user_id = u.user_id
JOIN internships i ON a.internship_id = i.internship_id
JOIN companies c ON i.company_id = c.company_id;

DELIMITER //

CREATE TRIGGER after_apply
AFTER INSERT ON applications
FOR EACH ROW
BEGIN
    INSERT INTO logs (user_id, action)
    VALUES (NEW.user_id, 'Applied for internship');
END; //

-- Reverted to INT for easy Python integration
CREATE PROCEDURE ApplyForInternship(IN p_user_id INT, IN p_internship_id INT)
BEGIN
    INSERT INTO applications (user_id, internship_id) 
    VALUES (p_user_id, p_internship_id);
END; //

CREATE FUNCTION CheckEligibility(p_user_cgpa DECIMAL(3,2), p_required_cgpa DECIMAL(3,2)) 
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    IF p_user_cgpa >= p_required_cgpa THEN
        RETURN 'Eligible';
    ELSE
        RETURN 'Not Eligible';
    END IF;
END; //

DELIMITER ;

-- =====================================
-- 4. INSERT ALL 83 SKILLS 
-- =====================================
INSERT INTO skills (skill_id, skill_name) VALUES
(1, 'Python'), (2, 'JavaScript'), (3, 'TypeScript'), (4, 'Java'), (5, 'C++'), (6, 'C#'), (7, 'C'), (8, 'Ruby'), (9, 'Go'), (10, 'Rust'), (11, 'PHP'), (12, 'Swift'), (13, 'Kotlin'), (14, 'R'), (15, 'MATLAB'),
(16, 'HTML'), (17, 'CSS'), (18, 'React.js'), (19, 'Angular'), (20, 'Vue.js'), (21, 'Next.js'), (22, 'Tailwind CSS'), (23, 'Bootstrap'), (24, 'Web Development'), (25, 'Frontend Development'), (26, 'UI/UX Design'), (27, 'Figma'),
(28, 'Node.js'), (29, 'Express.js'), (30, 'Django'), (31, 'Flask'), (32, 'FastAPI'), (33, 'Spring Boot'), (34, 'ASP.NET'), (35, 'REST APIs'), (36, 'GraphQL'), (37, 'Backend Development'), (38, 'Full Stack Development'),
(39, 'SQL'), (40, 'MySQL'), (41, 'PostgreSQL'), (42, 'MongoDB'), (43, 'Redis'), (44, 'Oracle'), (45, 'Firebase'), (46, 'DBMS'),
(47, 'Machine Learning'), (48, 'Deep Learning'), (49, 'Artificial Intelligence'), (50, 'Data Science'), (51, 'Data Analysis'), (52, 'NLP (Natural Language Processing)'), (53, 'Computer Vision'), (54, 'TensorFlow'), (55, 'PyTorch'), (56, 'Scikit-learn'), (57, 'Pandas'), (58, 'NumPy'), (59, 'Excel'), (60, 'Power BI'), (61, 'Tableau'), (62, 'Prompt Engineering'),
(63, 'Git'), (64, 'GitHub'), (65, 'Docker'), (66, 'Kubernetes'), (67, 'AWS'), (68, 'Google Cloud (GCP)'), (69, 'Microsoft Azure'), (70, 'Linux'), (71, 'CI/CD'), (72, 'Agile Methodology'), (73, 'Scrum'),
(74, 'Communication'), (75, 'Teamwork'), (76, 'Leadership'), (77, 'Problem Solving'), (78, 'Critical Thinking'), (79, 'Time Management'), (80, 'Adaptability'), (81, 'Work Ethic'), (82, 'Public Speaking'), (83, 'Project Management');

-- =====================================
-- 5. INSERT 15 USERS (Starting at 1001)
-- =====================================
INSERT INTO users (user_id, name, email, cgpa, branch) VALUES
(1001, 'Uttkarsh', 'uttkarsh@gmail.com', 8.5, 'Artificial Intelligence'),
(1002, 'Rahul', 'rahul@gmail.com', 7.8, 'Computer Science'),
(1003, 'Sneha', 'sneha@gmail.com', 9.1, 'Information Technology'),
(1004, 'Priya', 'priya@gmail.com', 8.8, 'Data Science'),
(1005, 'Anjali', 'anjali@gmail.com', 9.0, 'Machine Learning'),
(1006, 'Rohan', 'rohan@gmail.com', 7.2, 'Computer Science'),
(1007, 'Vikram', 'vikram@gmail.com', 8.4, 'Software Engineering'),
(1008, 'Neha', 'neha@gmail.com', 8.9, 'Electronics & Telecom'),
(1009, 'Amit', 'amit@gmail.com', 6.5, 'Other'),
(1010, 'Yash', 'yash@gmail.com', 8.1, 'Artificial Intelligence'),
(1011, 'Pooja', 'pooja@gmail.com', 7.9, 'Information Technology'),
(1012, 'Kiran', 'kiran@gmail.com', 9.3, 'Data Science'),
(1013, 'Rohit', 'rohit@gmail.com', 8.6, 'Machine Learning'),
(1014, 'Simran', 'simran@gmail.com', 7.5, 'Computer Science'),
(1015, 'Arjun', 'arjun@gmail.com', 8.2, 'Software Engineering');

INSERT INTO companies (company_name, location) VALUES
('TCS', 'Pune'),
('Infosys', 'Bangalore'),
('Google', 'Remote'),
('Accenture', 'Mumbai');

-- =====================================
-- 6. INSERT INTERNSHIPS
-- =====================================
INSERT INTO internships (title, company_id, required_cgpa, stipend) VALUES
('Data Science Intern', 1, 8.0, 15000),
('Software Engineer Intern', 2, 7.5, 20000),
('Web Developer Intern', 3, 7.0, 10000),
('ML Intern', 4, 8.5, 25000);

-- =====================================
-- 7. MAPPINGS & APPLICATIONS (Using new 100X IDs)
-- =====================================
INSERT INTO user_skills (user_id, skill_id) VALUES
(1001,1), (1001,47), (1001,54), (1001,55),
(1002,4), (1002,39), (1002,64),
(1003,16), (1003,17), (1003,18), (1003,28),
(1004,1), (1004,50), (1004,51), (1004,57), (1004,58),
(1005,1), (1005,47), (1005,48), (1005,56),
(1006,5), (1006,39), (1006,63),
(1007,4), (1007,33), (1007,40),
(1008,7), (1008,15), (1008,74),
(1009,74), (1009,75), (1009,76),
(1010,1), (1010,49), (1010,62),
(1011,1), (1011,30), (1011,41),
(1012,14), (1012,51), (1012,60), (1012,61),
(1013,1), (1013,47), (1013,54),
(1014,2), (1014,18), (1014,28),
(1015,4), (1015,6), (1015,72);

INSERT INTO internship_skills (internship_id, skill_id) VALUES
(1,1), (1,39), (1,51), (1,57), (1,58),
(2,4), (2,5), (2,63),
(3,16), (3,17), (3,18), (3,28),
(4,1), (4,47), (4,54), (4,55);

INSERT INTO applications (user_id, internship_id, status) VALUES
(1001, 4, 'Applied'),
(1002, 2, 'Selected'),
(1003, 3, 'Applied'),
(1004, 1, 'Applied'),
(1005, 4, 'Selected');


