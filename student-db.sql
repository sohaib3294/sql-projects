-- Student Management Database
CREATE TABLE teachers (id INT PRIMARY KEY AUTO_INCREMENT, name VARCHAR(100), email VARCHAR(100) UNIQUE);
CREATE TABLE students (id INT PRIMARY KEY AUTO_INCREMENT, name VARCHAR(100), email VARCHAR(100), course VARCHAR(50), teacher_id INT, FOREIGN KEY (teacher_id) REFERENCES teachers(id));
INSERT INTO teachers (name,email) VALUES ('Ali Raza','ali@college.edu'),('Sara Khan','sara@college.edu');
INSERT INTO students (name,email,course,teacher_id) VALUES ('Ahmed','ahmed@mail.com','Web Dev',1),('Fatima','fatima@mail.com','SQA',2),('Bilal','bilal@mail.com','Web Dev',1);
-- Students with teacher names (JOIN)
SELECT s.name, s.course, t.name AS teacher FROM students s JOIN teachers t ON s.teacher_id=t.id;
-- Students per course (GROUP BY)
SELECT course, COUNT(*) AS total FROM students GROUP BY course;
-- Teachers with most students
SELECT t.name, COUNT(s.id) AS students FROM teachers t LEFT JOIN students s ON s.teacher_id=t.id GROUP BY t.name ORDER BY students DESC;
