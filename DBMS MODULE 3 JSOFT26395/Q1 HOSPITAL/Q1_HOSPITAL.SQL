CREATE DATABASE IF NOT EXISTS hospital_db;
USE hospital_db;
DROP TABLE IF EXISTS doctor_camp;
DROP TABLE IF EXISTS camps;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
    dept_id CHAR(3) PRIMARY KEY,
    dept_name VARCHAR(60) NOT NULL,
    floor_no TINYINT UNSIGNED NOT NULL
);
CREATE TABLE doctors (
    doc_id CHAR(4) PRIMARY KEY,
    doc_name VARCHAR(60) NOT NULL,
    dept_id CHAR(3) NULL,
    senior_id CHAR(4) NULL,
    consult_fee DECIMAL(8,2) NOT NULL,
    CONSTRAINT fk_doctors_department FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    CONSTRAINT fk_doctors_senior FOREIGN KEY (senior_id) REFERENCES doctors(doc_id)
);
CREATE TABLE camps (
    camp_id CHAR(4) PRIMARY KEY,
    dept_id CHAR(3) NOT NULL,
    camp_name VARCHAR(100) NOT NULL,
    city VARCHAR(60) NOT NULL,
    CONSTRAINT fk_camps_department FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);
CREATE TABLE doctor_camp (
    doc_id CHAR(4) NOT NULL,
    camp_id CHAR(4) NOT NULL,
    hours DECIMAL(5,2) NOT NULL,
    PRIMARY KEY (doc_id, camp_id),
    CONSTRAINT fk_doctor_camp_doctor FOREIGN KEY (doc_id) REFERENCES doctors(doc_id),
    CONSTRAINT fk_doctor_camp_camp FOREIGN KEY (camp_id) REFERENCES camps(camp_id)
);
INSERT INTO departments (dept_id, dept_name, floor_no) VALUES
('D01', 'Cardiology', 2), ('D02', 'Orthopedics', 1),
('D03', 'Pediatrics', 3), ('D04', 'Radiology', 4), ('D05', 'Neurology', 5);
INSERT INTO doctors (doc_id, doc_name, dept_id, senior_id, consult_fee) VALUES
('DR01', 'Meera', 'D01', NULL, 900.00),
('DR03', 'Sneha', 'D02', NULL, 800.00),
('DR06', 'Imran', NULL, NULL, 500.00);
INSERT INTO doctors (doc_id, doc_name, dept_id, senior_id, consult_fee) VALUES
('DR02', 'Rahul', 'D01', 'DR01', 700.00),
('DR04', 'Arjun', 'D03', 'DR03', 600.00),
('DR05', 'Tina', 'D03', 'DR04', 650.00);
INSERT INTO camps (camp_id, dept_id, camp_name, city) VALUES
('CP01', 'D01', 'Cardiac Checkup Camp', 'Kochi'),
('CP02', 'D02', 'Bone Density Camp', 'Thrissur'),
('CP03', 'D03', 'Child Vaccination Drive', 'Kottayam'),
('CP04', 'D03', 'Brain Health Study', 'Kochi');

INSERT INTO doctor_camp (doc_id, camp_id, hours) VALUES
('DR01', 'CP01', 10), ('DR02', 'CP01', 8),
('DR03', 'CP02', 12), ('DR04', 'CP03', 15), ('DR06', 'CP04', 6);
SELECT d.doc_name, dep.dept_name
FROM doctors AS d INNER JOIN departments AS dep ON d.dept_id = dep.dept_id;
SELECT d.doc_name, dep.dept_name
FROM doctors AS d LEFT JOIN departments AS dep ON d.dept_id = dep.dept_id;
SELECT dep.dept_name, d.doc_name
FROM doctors AS d RIGHT JOIN departments AS dep ON d.dept_id = dep.dept_id;
SELECT dep.dept_id, dep.dept_name, d.doc_id, d.doc_name
FROM departments AS dep LEFT JOIN doctors AS d ON dep.dept_id = d.dept_id
UNION ALL
SELECT dep.dept_id, dep.dept_name, d.doc_id, d.doc_name
FROM doctors AS d LEFT JOIN departments AS dep ON d.dept_id = dep.dept_id
WHERE dep.dept_id IS NULL;
SELECT d.doc_name AS doctor_name, s.doc_name AS senior_name
FROM doctors AS d LEFT JOIN doctors AS s ON d.senior_id = s.doc_id;
SELECT dep.dept_name, c.camp_name
FROM departments AS dep CROSS JOIN camps AS c;
SELECT doc_name, consult_fee
FROM doctors
WHERE consult_fee > (SELECT AVG(consult_fee) FROM doctors);
SELECT dep.dept_name, fees.average_fee
FROM (
    SELECT dept_id, AVG(consult_fee) AS average_fee
    FROM doctors WHERE dept_id IS NOT NULL GROUP BY dept_id
) AS fees
JOIN departments AS dep ON dep.dept_id = fees.dept_id
WHERE fees.average_fee > 650;
SELECT dep.dept_name,
       (SELECT COUNT(*) FROM doctors AS d WHERE d.dept_id = dep.dept_id) AS doctor_count
FROM departments AS dep;
SELECT d.doc_name, d.dept_id, d.consult_fee
FROM doctors AS d
WHERE d.dept_id IS NOT NULL
  AND d.consult_fee > (
      SELECT AVG(d2.consult_fee) FROM doctors AS d2 WHERE d2.dept_id = d.dept_id
  );
  SELECT dep.dept_id, dep.dept_name FROM departments AS dep
WHERE EXISTS (SELECT 1 FROM doctors AS d WHERE d.dept_id = dep.dept_id);
SELECT dep.dept_id, dep.dept_name FROM departments AS dep
WHERE EXISTS (SELECT 1 FROM doctors AS d WHERE d.dept_id = dep.dept_id);
SELECT dep.dept_id, dep.dept_name FROM departments AS dep
WHERE NOT EXISTS (SELECT 1 FROM doctors AS d WHERE d.dept_id = dep.dept_id);
SELECT doc_name, consult_fee FROM doctors
WHERE consult_fee > ANY (SELECT consult_fee FROM doctors WHERE dept_id = 'D02');
SELECT doc_name, consult_fee FROM doctors
WHERE consult_fee > ALL (SELECT consult_fee FROM doctors WHERE dept_id = 'D02');
SELECT dept_id FROM doctors WHERE dept_id IS NOT NULL
UNION
SELECT dept_id FROM camps;
SELECT dept_id FROM doctors WHERE dept_id IS NOT NULL
UNION ALL
SELECT dept_id FROM camps;

SELECT dept_id FROM doctors WHERE dept_id IS NOT NULL
INTERSECT
SELECT dept_id FROM camps;

SELECT dept_id FROM doctors WHERE dept_id IS NOT NULL
EXCEPT
SELECT dept_id FROM camps;