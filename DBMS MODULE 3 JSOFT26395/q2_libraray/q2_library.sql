CREATE DATABASE IF NOT EXISTS library_db;
USE library_db;
CREATE TABLE branches (
    branch_id CHAR(3) PRIMARY KEY,
    branch_name VARCHAR(80) NOT NULL,
    location VARCHAR(80) NOT NULL
);

CREATE TABLE members (
    mem_id CHAR(4) PRIMARY KEY,
    mem_name VARCHAR(60) NOT NULL,
    branch_id CHAR(3) NULL,
    referred_by CHAR(4) NULL,
    annual_fee DECIMAL(8,2) NOT NULL,
    city VARCHAR(60) NOT NULL,
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    FOREIGN KEY (referred_by) REFERENCES members(mem_id)
);

CREATE TABLE books (
    book_id CHAR(4) PRIMARY KEY,
    title VARCHAR(120) NOT NULL,
    branch_id CHAR(3) NOT NULL,
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);

CREATE TABLE loans (
    mem_id CHAR(4) NOT NULL,
    book_id CHAR(4) NOT NULL,
    days_borrowed SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (mem_id, book_id),
    FOREIGN KEY (mem_id) REFERENCES members(mem_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);
INSERT INTO branches (branch_id, branch_name, location) VALUES
('B01', 'Main Library', 'Block A'),
('B02', 'Science Library', 'Block B'),
('B03', 'Law Library', 'Block C'),
('B04', 'Digital Library', 'Block D'),
('B05', 'Archives', 'Block E');

INSERT INTO members (mem_id, mem_name, branch_id, referred_by, annual_fee, city) VALUES
('M201', 'Nisha', 'B01', NULL, 1200, 'Kochi'),
('M203', 'Pooja', 'B02', NULL, 1000, 'Kottayam');

INSERT INTO members (mem_id, mem_name, branch_id, referred_by, annual_fee, city) VALUES
('M202', 'Omar', 'B01', 'M201', 800, 'Thrissur'),
('M204', 'Qadir', 'B03', 'M203', 600, 'Kochi');

INSERT INTO members (mem_id, mem_name, branch_id, referred_by, annual_fee, city) VALUES
('M205', 'Riya', 'B03', 'M204', 900, 'Aluva'),
('M206', 'Sanjay', NULL, 'M201', 500, 'Kochi');

INSERT INTO books (book_id, title, branch_id) VALUES
('BK01', 'Database Systems', 'B01'),
('BK02', 'Constitutional Law', 'B03'),
('BK03', 'Quantum Physics', 'B02'),
('BK04', 'Digital Archiving', 'B05');

INSERT INTO loans (mem_id, book_id, days_borrowed) VALUES
('M201', 'BK01', 14),
('M202', 'BK01', 10),
('M203', 'BK03', 21),
('M204', 'BK02', 7),
('M206', 'BK04', 5);
SELECT m.mem_name, b.branch_name
FROM members AS m
INNER JOIN branches AS b ON m.branch_id = b.branch_id;
SELECT m.mem_name, b.branch_name
FROM members AS m
LEFT JOIN branches AS b ON m.branch_id = b.branch_id;
SELECT b.branch_name, m.mem_name
FROM members AS m
RIGHT JOIN branches AS b ON m.branch_id = b.branch_id;
SELECT b.branch_id, b.branch_name, m.mem_id, m.mem_name
FROM branches AS b
LEFT JOIN members AS m ON b.branch_id = m.branch_id
UNION ALL
SELECT b.branch_id, b.branch_name, m.mem_id, m.mem_name
FROM members AS m
LEFT JOIN branches AS b ON m.branch_id = b.branch_id
WHERE b.branch_id IS NULL;
SELECT m.mem_name AS member_name, r.mem_name AS referrer_name
FROM members AS m
LEFT JOIN members AS r ON m.referred_by = r.mem_id;
SELECT b.branch_name, bk.title
FROM branches AS b
CROSS JOIN books AS bk;
SELECT mem_name, annual_fee
FROM members
WHERE annual_fee > (SELECT AVG(annual_fee) FROM members);
SELECT b.branch_name, fees.average_fee
FROM (
    SELECT branch_id, AVG(annual_fee) AS average_fee
    FROM members
    WHERE branch_id IS NOT NULL
    GROUP BY branch_id
) AS fees
JOIN branches AS b ON b.branch_id = fees.branch_id
WHERE fees.average_fee > 800;
SELECT b.branch_name,
       (SELECT COUNT(*)
        FROM members AS m
        WHERE m.branch_id = b.branch_id) AS member_count
FROM branches AS b;
SELECT m.mem_name, m.branch_id, m.annual_fee
FROM members AS m
WHERE m.branch_id IS NOT NULL
  AND m.annual_fee > (
      SELECT AVG(m2.annual_fee)
      FROM members AS m2
      WHERE m2.branch_id = m.branch_id
  );
  SELECT b.branch_id, b.branch_name
FROM branches AS b
WHERE EXISTS (
    SELECT 1
    FROM members AS m
    WHERE m.branch_id = b.branch_id
);
SELECT b.branch_id, b.branch_name
FROM branches AS b
WHERE NOT EXISTS (
    SELECT 1
    FROM members AS m
    WHERE m.branch_id = b.branch_id
);
SELECT mem_name, annual_fee
FROM members
WHERE annual_fee > ANY (
    SELECT annual_fee FROM members WHERE branch_id = 'B03'
);
SELECT mem_name, annual_fee
FROM members
WHERE annual_fee > ALL (
    SELECT annual_fee FROM members WHERE branch_id = 'B03'
);
SELECT branch_id FROM members WHERE branch_id IS NOT NULL
UNION
SELECT branch_id FROM books;
SELECT branch_id FROM members WHERE branch_id IS NOT NULL
UNION ALL
SELECT branch_id FROM books;
SELECT branch_id FROM members WHERE branch_id IS NOT NULL
INTERSECT
SELECT branch_id FROM books;
SELECT branch_id FROM members WHERE branch_id IS NOT NULL
EXCEPT
SELECT branch_id FROM books;