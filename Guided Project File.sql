use odinlibrary;

#Query-1:Books Not Loaned Out in the Last 6 Months#

SELECT b.BookID, b.Title
FROM Books b
LEFT JOIN Loans l ON b.BookID = l.BookID AND l.LoanDate >= CURDATE() - INTERVAL 6 MONTH
WHERE l.LoanID IS NULL;

#Query-2:Top Members by Number of Books Borrowed in the Last Year

SELECT m.MemberID, CONCAT(m.FirstName, ' ', m.LastName) AS MemberName, COUNT(*) AS BooksBorrowed
FROM Loans l
JOIN Members m ON l.MemberID = m.MemberID
WHERE l.LoanDate >= CURDATE() - INTERVAL 1 YEAR
GROUP BY m.MemberID
ORDER BY BooksBorrowed DESC
LIMIT 5;

#Query-3:Overdue Books Report

SELECT l.LoanID, b.Title, m.FirstName, m.LastName, l.DueDate
FROM Loans l
JOIN Books b ON l.BookID = b.BookID
JOIN Members m ON l.MemberID = m.MemberID
WHERE l.Returned = FALSE AND l.DueDate < CURDATE();

#Query-4:Top 3 Most Borrowed Categories

SELECT c.CategoryName, COUNT(*) AS BorrowCount
FROM BookCategories bc
JOIN Categories c ON bc.CategoryID = c.CategoryID
JOIN Loans l ON bc.BookID = l.BookID
GROUP BY c.CategoryID
ORDER BY BorrowCount DESC
LIMIT 3;

#Quer-5:Are there any books Belonging to Multiple Categories

SELECT b.BookID, b.Title, COUNT(*) AS CategoryCount
FROM BookCategories bc
JOIN Books b ON bc.BookID = b.BookID
GROUP BY bc.BookID
HAVING COUNT(*) > 1;


#Query-6:Average Number of Days Books Are Kept

SELECT AVG(DATEDIFF(ReturnDate, LoanDate)) AS AvgDaysKept
FROM Loans
WHERE ReturnDate IS NOT NULL;

#Query-7:Members with Reservations but No Loans in the Last Year

SELECT DISTINCT m.MemberID, m.FirstName, m.LastName
FROM Members m
JOIN Reservations r ON m.MemberID = r.MemberID
WHERE m.MemberID NOT IN (
    SELECT DISTINCT MemberID FROM Loans
    WHERE LoanDate >= CURDATE() - INTERVAL 1 YEAR
);

#Query-8:Percentage of Books Loaned Out per Category

SELECT c.CategoryName,
       COUNT(DISTINCT l.BookID) * 100.0 / (SELECT COUNT(*) FROM Books) AS LoanedPercentage
FROM Loans l
JOIN BookCategories bc ON l.BookID = bc.BookID
JOIN Categories c ON bc.CategoryID = c.CategoryID
GROUP BY c.CategoryName;

#Query-9:Total Number of Loans and Reservations Per Member

SELECT m.MemberID, CONCAT(m.FirstName, ' ', m.LastName) AS MemberName,
       COUNT(DISTINCT l.LoanID) AS TotalLoans,
       COUNT(DISTINCT r.ReservationID) AS TotalReservations
FROM Members m
LEFT JOIN Loans l ON m.MemberID = l.MemberID
LEFT JOIN Reservations r ON m.MemberID = r.MemberID
GROUP BY m.MemberID;

#Query-10:Members Who Borrowed Books by the Same Author More Than Once

SELECT l.MemberID, a.AuthorID, COUNT(*) AS TimesBorrowed
FROM Loans l
JOIN Books b ON l.BookID = b.BookID
JOIN Authors a ON b.AuthorID = a.AuthorID
GROUP BY l.MemberID, a.AuthorID
HAVING COUNT(*) > 1;

#Query-11:Members Who Have Both Borrowed and Reserved the Same Book

SELECT DISTINCT l.MemberID, b.Title
FROM Loans l
JOIN Reservations r ON l.MemberID = r.MemberID AND l.BookID = r.BookID
JOIN Books b ON b.BookID = l.BookID;

#Query-12:Books Loaned and Never Returned

SELECT b.BookID, b.Title
FROM Loans l
JOIN Books b ON l.BookID = b.BookID
WHERE l.Returned = FALSE AND l.ReturnDate IS NULL
ORDER BY b.BookID;

#Query-13:Authors with the Most Borrowed Books

SELECT a.AuthorID, CONCAT(a.FirstName, ' ', a.LastName) AS AuthorName, COUNT(*) AS BorrowCount
FROM Loans l
JOIN Books b ON l.BookID = b.BookID
JOIN Authors a ON b.AuthorID = a.AuthorID
GROUP BY a.AuthorID
ORDER BY BorrowCount DESC
LIMIT 10;

#Query-14:Books Borrowed by Members Who Joined in the Last 6 Months

SELECT DISTINCT b.Title, CONCAT(m.FirstName,' ',m.LastName) AS MemberName
FROM Loans l
JOIN Members m ON l.MemberID = m.MemberID
JOIN Books b ON l.BookID = b.BookID
WHERE m.MembershipStartDate >= CURDATE() - INTERVAL 6 MONTH;




