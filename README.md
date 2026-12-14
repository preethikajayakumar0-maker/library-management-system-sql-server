# Library Management System using SQL Server 📚

## About the Project

I developed this Library Management System using Microsoft SQL Server to understand how databases can be used to manage everyday library activities.

The main idea behind this project is to make it easier to maintain book records, manage member details, track issued and returned books, and calculate fines for overdue books.

While developing this project, I worked with different SQL concepts and explored how database operations can be automated using triggers.

## What This Project Does

- Maintains a record of books, including their titles, authors, categories, and available copies.
- Stores library member details such as name, email, and phone number.
- Keeps track of which books are issued to members.
- Updates the available book count automatically when a book is issued or returned.
- Identifies books that have crossed their due dates.
- Calculates overdue fines based on the number of delayed days.
- Displays currently issued books using a SQL view.

## Technologies Used

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Transact-SQL (T-SQL)

## Database Tables

I created three main tables to organize the library information:

| Table | Purpose |
|---|---|
| `books` | Stores book details and available copies. |
| `members` | Stores information about library members. |
| `loans` | Records book issue dates, due dates, and return dates. |

These tables are connected using primary keys and foreign keys to maintain relationships between books, members, and loan records.

## SQL Concepts I Practiced

During this project, I worked with:

- Creating databases and tables.
- Inserting, updating, and retrieving records.
- Primary keys and foreign key constraints.
- Joins and subqueries.
- Aggregate functions such as COUNT() and SUM().
- GROUP BY and ORDER BY.
- Creating indexes and views.
- Writing triggers for automatic book availability updates.
- Date functions such as GETDATE(), DATEADD(), and DATEDIFF().

## How to Run

1. Open Microsoft SQL Server Management Studio.
2. Connect to your SQL Server instance.
3. Open a new query window.
4. Download or copy the `LibraryManagementSystem.sql` file from this repository.
5. Execute the SQL script.
6. Check the Results tab to view the outputs.

## What I Learned

Working on this project helped me understand how relational databases work in a practical way. I got hands-on experience creating tables, connecting related data, writing queries, and using triggers to automate certain operations.

It also helped me understand how SQL can be used to solve simple real-world data management problems.




---

*Built as a hands-on project to improve my SQL and database management skills.*
