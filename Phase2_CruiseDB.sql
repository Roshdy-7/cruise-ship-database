/* =====================================================
   PHASE 2 - Cruise Ship Management
   Run Phase1_CruiseDB.sql first. Run this file ONCE.
   ===================================================== */
USE CruiseDB;
GO

/* ========== PART 1: MODIFYING DATA ========== */

-- Parent tables first, then the tables that reference them
INSERT INTO Ship (ShipID, ShipName, Capacity) VALUES
(1, 'Nile Star', 1200), (2, 'Red Sea Pearl', 900), (3, 'Ocean Queen', 2000),
(4, 'Blue Horizon', 1500), (5, 'Desert Rose', 700);

INSERT INTO Port (PortID, PortName, Country) VALUES
(1, 'Alexandria', 'Egypt'), (2, 'Piraeus', 'Greece'), (3, 'Limassol', 'Cyprus'),
(4, 'Jeddah', 'Saudi Arabia'), (5, 'Aqaba', 'Jordan'), (6, 'Valletta', 'Malta');

INSERT INTO Cruise (CruiseID, CruiseName, StartDate, EndDate, ShipID) VALUES
(1, 'Mediterranean Magic', '2026-01-10', '2026-01-17', 1),
(2, 'Greek Islands',       '2026-02-05', '2026-02-10', 2),
(3, 'Red Sea Adventure',   '2026-03-01', '2026-03-08', 3),
(4, 'Cyprus Weekend',      '2026-04-12', '2026-04-16', 4),
(5, 'Spring Escape',       '2026-05-20', '2026-05-27', 1),
(6, 'Summer Breeze',       '2026-06-15', '2026-06-20', 5);

INSERT INTO CruiseStop (CruiseID, PortID, StopOrder) VALUES
(1, 1, 1), (1, 2, 2), (2, 1, 1), (2, 2, 2), (3, 4, 1),
(3, 5, 2), (4, 3, 1), (5, 6, 1), (6, 1, 1);

INSERT INTO Cabin (CabinID, CabinNumber, CabinType, PricePerNight, ShipID) VALUES
(1, 'A101', 'Standard', 100, 1), (2, 'A102', 'Deluxe', 180, 1),
(3, 'B201', 'Suite',    300, 2), (4, 'B202', 'Standard', 110, 2),
(5, 'C301', 'Deluxe',   200, 3), (6, 'D401', 'Suite', 350, 4),
(7, 'E501', 'Standard',  90, 5);

INSERT INTO Passenger (PassengerID, FullName, Email, Nationality, BirthDate) VALUES
(1, 'Ahmed Ali',     'ahmed@mail.com', 'Egyptian', '1995-03-12'),
(2, 'Mona Hassan',   'mona@mail.com',  'Egyptian', '2000-07-25'),
(3, 'John Smith',    'john@mail.com',  'British',  '1980-11-02'),
(4, 'Sara Adel',     'sara@mail.com',  'Egyptian', '1998-01-18'),
(5, 'Omar Khaled',   'omar@mail.com',  'Jordanian','1990-09-09'),
(6, 'Maria Rossi',   'maria@mail.com', 'Italian',  '1987-05-30'),
(7, 'Youssef Samir', 'youssef@mail.com', 'Egyptian', '2002-12-01');

INSERT INTO Booking (BookingID, PassengerID, CruiseID, CabinID, BookingDate, TotalAmount) VALUES
(1, 1, 1, 1, '2025-12-01',  700),
(2, 2, 1, 2, '2025-12-05', 1260),
(3, 3, 2, 3, '2026-01-10', 1500),
(4, 4, 3, 5, '2026-01-20', 1400),
(5, 5, 4, 6, '2026-03-02', 1400),
(6, 1, 5, 1, '2026-04-01',  700),
(7, 1, 2, 4, '2026-01-15',  550);

INSERT INTO Crew (CrewID, CrewName, JobTitle, Salary, ShipID) VALUES
(1, 'Captain Tarek', 'Captain', 40000, 1),
(2, 'Nour Emad',     'Chef',    18000, 1),
(3, 'Ali Mostafa',   'Captain', 38000, 2),
(4, 'Laila Fathy',   'Nurse',   15000, 3),
(5, 'Hany Said',     'Waiter',   9000, 4),
(6, 'Salma Nabil',   'Waiter',   8500, NULL),
(7, 'Karim Wael',    'Engineer',22000, 2);

-- 2 UPDATE statements
UPDATE Cabin SET PricePerNight = 120 WHERE CabinID = 4;
UPDATE Crew  SET Salary = Salary * 1.10 WHERE JobTitle = 'Waiter';

-- 2 DELETE statements
DELETE FROM Booking   WHERE BookingID = 7;
DELETE FROM Passenger WHERE PassengerID = 7;   -- has no bookings, so allowed

-- TRUNCATE on a copy of a table (no foreign key points to it)
SELECT * INTO CrewBackup FROM Crew;
SELECT * FROM CrewBackup;     -- before
TRUNCATE TABLE CrewBackup;
SELECT * FROM CrewBackup;     -- after: empty
GO

/* ========== PART 2: SELECT & SUB-QUERIES ========== */

-- Q1: aliases, AND, BETWEEN, ORDER BY ASC
SELECT c.CabinNumber AS Cabin, c.PricePerNight AS Price
FROM Cabin AS c
WHERE c.PricePerNight BETWEEN 100 AND 300 AND c.CabinType <> 'Standard'
ORDER BY c.PricePerNight ASC;

-- Q2: LIKE, OR, ORDER BY DESC
SELECT p.FullName AS Name, p.Nationality, p.BirthDate
FROM Passenger AS p
WHERE p.FullName LIKE 'M%' OR p.Nationality = 'British'
ORDER BY p.BirthDate DESC;

-- Q3: IN
SELECT cr.CrewName AS Employee, cr.JobTitle AS Job, cr.Salary
FROM Crew AS cr
WHERE cr.JobTitle IN ('Captain', 'Chef')
ORDER BY cr.Salary DESC;

-- Q4: sub-query - bookings above the average amount
SELECT BookingID, PassengerID, TotalAmount
FROM Booking
WHERE TotalAmount > (SELECT AVG(TotalAmount) FROM Booking);

/* ========== PART 3: JOINS ========== */

-- INNER JOIN of 3 tables: who booked which cruise
SELECT p.FullName, cu.CruiseName, b.TotalAmount
FROM Booking AS b
INNER JOIN Passenger AS p  ON b.PassengerID = p.PassengerID
INNER JOIN Cruise    AS cu ON b.CruiseID = cu.CruiseID;

-- LEFT JOIN: all passengers, even without a booking
SELECT p.FullName, b.BookingID
FROM Passenger AS p
LEFT JOIN Booking AS b ON p.PassengerID = b.PassengerID;

-- RIGHT JOIN: all ships, even without crew
SELECT cr.CrewName, s.ShipName
FROM Crew AS cr
RIGHT JOIN Ship AS s ON cr.ShipID = s.ShipID;

-- FULL OUTER JOIN: all crew and all ships
SELECT cr.CrewName, s.ShipName
FROM Crew AS cr
FULL OUTER JOIN Ship AS s ON cr.ShipID = s.ShipID;

/* ========== PART 4: AGGREGATION & GROUPING ========== */

-- The 5 aggregate functions
SELECT COUNT(*)         AS NumberOfBookings,
       SUM(TotalAmount) AS TotalSales,
       AVG(TotalAmount) AS AverageAmount,
       MAX(TotalAmount) AS Highest,
       MIN(TotalAmount) AS Lowest
FROM Booking;

-- GROUP BY: crew on each ship
SELECT ShipID, COUNT(*) AS CrewCount
FROM Crew
WHERE ShipID IS NOT NULL
GROUP BY ShipID;

-- HAVING: cruises with more than 1 booking
SELECT CruiseID, COUNT(*) AS Bookings
FROM Booking
GROUP BY CruiseID
HAVING COUNT(*) > 1;
GO

/* ========== PART 5: VIEWS ========== */

-- View on a single table
CREATE VIEW v_LuxuryCabins AS
SELECT CabinNumber, CabinType, PricePerNight
FROM Cabin
WHERE CabinType IN ('Deluxe', 'Suite');
GO

-- View with JOIN and GROUP BY
CREATE VIEW v_CruiseSales AS
SELECT cu.CruiseName, COUNT(b.BookingID) AS Bookings, SUM(b.TotalAmount) AS Sales
FROM Cruise AS cu
INNER JOIN Booking AS b ON cu.CruiseID = b.CruiseID
GROUP BY cu.CruiseName;
GO

SELECT * FROM v_LuxuryCabins;
SELECT * FROM v_CruiseSales;
GO

DROP VIEW v_LuxuryCabins;
GO
