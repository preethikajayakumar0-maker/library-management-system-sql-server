
-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- SQL SERVER - SSMS
-- ==========================================

-- STEP 1: CREATE DATABASE

IF DB_ID('LibraryDB') IS NULL
BEGIN
    CREATE DATABASE LibraryDB;
END
GO

USE LibraryDB;
GO

-- STEP 2: REMOVE OLD OBJECTS
-- This allows the script to be executed again.

DROP VIEW IF EXISTS open_loans;
GO

DROP TRIGGER IF EXISTS trg_issue;
DROP TRIGGER IF EXISTS trg_return;
GO

DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS books;
GO

-- STEP 3: CREATE BOOKS TABLE

CREATE TABLE books (
    book_id INT IDENTITY(1,1) PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    author VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    copies INT NOT NULL CHECK (copies >= 0)
);
GO

-- STEP 4: CREATE MEMBERS TABLE

CREATE TABLE members (
    member_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15)
);
GO

-- STEP 5: CREATE LOANS TABLE

CREATE TABLE loans (
    loan_id INT IDENTITY(1,1) PRIMARY KEY,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    issue_date DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    due_on DATE NOT NULL,
    returned_on DATE NULL,

    CONSTRAINT FK_Loans_Books
        FOREIGN KEY (book_id) REFERENCES books(book_id),

    CONSTRAINT FK_Loans_Members
        FOREIGN KEY (member_id) REFERENCES members(member_id)
);
GO

-- STEP 6: CREATE INDEX

CREATE INDEX idx_loans_book
ON loans(book_id);
GO

-- STEP 7: INSERT BOOK DETAILS

INSERT INTO books (title, author, category, copies)
VALUES
('The Alchemist', 'Paulo Coelho', 'Fiction', 5),
('Wings of Fire', 'A.P.J. Abdul Kalam', 'Biography', 4),
('Atomic Habits', 'James Clear', 'Self Help', 3),
('Rich Dad Poor Dad', 'Robert Kiyosaki', 'Finance', 2),
('The Power of Now', 'Eckhart Tolle', 'Self Help', 3);
GO

-- STEP 8: INSERT MEMBER DETAILS

INSERT INTO members (name, email, phone)
VALUES
('Arun', 'arun@gmail.com', '9876543210'),
('Priya', 'priya@gmail.com', '9876543211'),
('Karthik', 'karthik@gmail.com', '9876543212'),
('Divya', 'divya@gmail.com', '9876543213'),
('Rahul', 'rahul@gmail.com', '9876543214');
GO

-- STEP 9: CREATE ISSUE BOOK TRIGGER

CREATE TRIGGER trg_issue
ON loans
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Check whether enough copies are available

    IF EXISTS (
        SELECT 1
        FROM books b
        INNER JOIN (
            SELECT book_id, COUNT(*) AS total
            FROM inserted
            GROUP BY book_id
        ) i ON b.book_id = i.book_id
        WHERE b.copies < i.total
    )
    BEGIN
        THROW 50001, 'Not enough book copies available.', 1;
    END;

    -- Reduce available copies

    UPDATE b
    SET b.copies = b.copies - i.total
    FROM books b
    INNER JOIN (
        SELECT book_id, COUNT(*) AS total
        FROM inserted
        GROUP BY book_id
    ) i ON b.book_id = i.book_id;
END;
GO

-- STEP 10: ISSUE BOOKS

INSERT INTO loans (book_id, member_id, due_on)
VALUES
(1, 1, DATEADD(DAY, 14, CAST(GETDATE() AS DATE))),
(2, 2, DATEADD(DAY, 14, CAST(GETDATE() AS DATE))),
(3, 3, DATEADD(DAY, 14, CAST(GETDATE() AS DATE))),
(4, 4, DATEADD(DAY, 14, CAST(GETDATE() AS DATE))),
(5, 5, DATEADD(DAY, 14, CAST(GETDATE() AS DATE)));
GO

-- STEP 11: CREATE RETURN BOOK TRIGGER

CREATE TRIGGER trg_return
ON loans
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Increase copies only when a book is returned
    -- (returned_on changes from NULL to a date)

    UPDATE b
    SET b.copies = b.copies + r.total
    FROM books b
    INNER JOIN (
        SELECT i.book_id, COUNT(*) AS total
        FROM inserted i
        INNER JOIN deleted d
            ON i.loan_id = d.loan_id
        WHERE d.returned_on IS NULL
          AND i.returned_on IS NOT NULL
        GROUP BY i.book_id
    ) r ON b.book_id = r.book_id;
END;
GO

-- STEP 12: RETURN A BOOK

UPDATE loans
SET returned_on = CAST(GETDATE() AS DATE)
WHERE loan_id = 1;
GO

-- STEP 13: CREATE VIEW FOR OPEN LOANS

CREATE VIEW open_loans
AS
SELECT
    l.loan_id,
    m.name AS member_name,
    b.title AS book_title,
    l.issue_date,
    l.due_on
FROM loans l
INNER JOIN members m
    ON l.member_id = m.member_id
INNER JOIN books b
    ON l.book_id = b.book_id
WHERE l.returned_on IS NULL;
GO

-- ==========================================
-- STEP 14: OUTPUT AND TESTING QUERIES
-- ==========================================

-- 1. Display all books

SELECT * FROM books;

-- 2. Display all members

SELECT * FROM members;

-- 3. Display all loan records

SELECT * FROM loans;

-- 4. Display currently issued books

SELECT * FROM open_loans;

-- 5. Display available books

SELECT *
FROM books
WHERE copies > 0;

-- 6. Display books with their authors

SELECT title, author
FROM books;

-- 7. Display member names and issued books

SELECT
    m.name,
    b.title,
    l.issue_date,
    l.due_on
FROM loans l
INNER JOIN members m
    ON l.member_id = m.member_id
INNER JOIN books b
    ON l.book_id = b.book_id;

-- 8. Calculate overdue fines
-- Fine: Rs. 5 per overdue day

SELECT
    l.loan_id,
    m.name AS member_name,
    b.title AS book_title,
    l.due_on,
    DATEDIFF(
        DAY,
        l.due_on,
        CAST(GETDATE() AS DATE)
    ) AS overdue_days,
    DATEDIFF(
        DAY,
        l.due_on,
        CAST(GETDATE() AS DATE)
    ) * 5 AS fine_amount
FROM loans l
INNER JOIN members m
    ON l.member_id = m.member_id
INNER JOIN books b
    ON l.book_id = b.book_id
WHERE l.returned_on IS NULL
  AND l.due_on < CAST(GETDATE() AS DATE);

-- 9. Count total books by category

SELECT
    category,
    COUNT(*) AS number_of_titles,
    SUM(copies) AS available_copies
FROM books
GROUP BY category;

-- 10. Count books issued by each member

SELECT
    m.name,
    COUNT(l.loan_id) AS total_books_issued
FROM members m
LEFT JOIN loans l
    ON m.member_id = l.member_id
GROUP BY m.name;

-- 11. Display books sorted alphabetically

SELECT *
FROM books
ORDER BY title ASC;
GO
