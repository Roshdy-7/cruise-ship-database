/* =====================================================
   PHASE 1 - Cruise Ship Management (SQL Server)
   Before running: create the folder  C:\CruiseDB
   ===================================================== */

USE master;
GO

-- Database: primary file (.mdf), secondary file (.ndf), two log files (.ldf)
CREATE DATABASE CruiseDB
ON PRIMARY
    (NAME = CruiseData1, FILENAME = 'C:\CruiseDB\CruiseData1.mdf',
     SIZE = 10MB, MAXSIZE = 100MB, FILEGROWTH = 5MB),
    (NAME = CruiseData2, FILENAME = 'C:\CruiseDB\CruiseData2.ndf',
     SIZE = 10MB, MAXSIZE = 100MB, FILEGROWTH = 5MB)
LOG ON
    (NAME = CruiseLog1, FILENAME = 'C:\CruiseDB\CruiseLog1.ldf',
     SIZE = 5MB, MAXSIZE = 50MB, FILEGROWTH = 5MB),
    (NAME = CruiseLog2, FILENAME = 'C:\CruiseDB\CruiseLog2.ldf',
     SIZE = 5MB, MAXSIZE = 50MB, FILEGROWTH = 5MB);
GO

USE CruiseDB;
GO

-- 1) Ships
CREATE TABLE Ship (
    ShipID    INT          NOT NULL,
    ShipName  VARCHAR(50)  NOT NULL,
    Capacity  INT          NOT NULL,
    CONSTRAINT PK_Ship PRIMARY KEY (ShipID),
    CONSTRAINT UQ_Ship_Name UNIQUE (ShipName),
    CONSTRAINT CK_Ship_Capacity CHECK (Capacity > 0)
);

-- 2) Ports
CREATE TABLE Port (
    PortID    INT          NOT NULL,
    PortName  VARCHAR(50)  NOT NULL,
    Country   VARCHAR(40)  NOT NULL,
    CONSTRAINT PK_Port PRIMARY KEY (PortID),
    CONSTRAINT UQ_Port_Name UNIQUE (PortName)
);

-- 3) Cruises (trips). One ship makes many cruises (1:M)
CREATE TABLE Cruise (
    CruiseID    INT          NOT NULL,
    CruiseName  VARCHAR(60)  NOT NULL,
    StartDate   DATE         NOT NULL,
    EndDate     DATE         NOT NULL,
    ShipID      INT          NOT NULL,
    CONSTRAINT PK_Cruise PRIMARY KEY (CruiseID),
    CONSTRAINT FK_Cruise_Ship FOREIGN KEY (ShipID) REFERENCES Ship(ShipID),
    CONSTRAINT CK_Cruise_Dates CHECK (EndDate > StartDate)
);

-- 4) Linking table: Cruise <-> Port (M:N)
CREATE TABLE CruiseStop (
    CruiseID   INT  NOT NULL,
    PortID     INT  NOT NULL,
    StopOrder  INT  NOT NULL,
    CONSTRAINT PK_CruiseStop PRIMARY KEY (CruiseID, PortID),
    CONSTRAINT FK_CruiseStop_Cruise FOREIGN KEY (CruiseID) REFERENCES Cruise(CruiseID),
    CONSTRAINT FK_CruiseStop_Port FOREIGN KEY (PortID) REFERENCES Port(PortID),
    CONSTRAINT CK_CruiseStop_Order CHECK (StopOrder >= 1)
);

-- 5) Cabins. One ship has many cabins (1:M)
CREATE TABLE Cabin (
    CabinID        INT           NOT NULL,
    CabinNumber    VARCHAR(10)   NOT NULL,
    CabinType      VARCHAR(20)   NOT NULL CONSTRAINT DF_Cabin_Type DEFAULT 'Standard',
    PricePerNight  DECIMAL(8,2)  NOT NULL,
    ShipID         INT           NOT NULL,
    CONSTRAINT PK_Cabin PRIMARY KEY (CabinID),
    CONSTRAINT FK_Cabin_Ship FOREIGN KEY (ShipID) REFERENCES Ship(ShipID),
    CONSTRAINT UQ_Cabin_Number UNIQUE (ShipID, CabinNumber),
    CONSTRAINT CK_Cabin_Type CHECK (CabinType IN ('Standard', 'Deluxe', 'Suite')),
    CONSTRAINT CK_Cabin_Price CHECK (PricePerNight > 0)
);

-- 6) Passengers
CREATE TABLE Passenger (
    PassengerID  INT          NOT NULL,
    FullName     VARCHAR(60)  NOT NULL,
    Email        VARCHAR(60)  NOT NULL,
    Nationality  VARCHAR(30)  NOT NULL CONSTRAINT DF_Passenger_Nationality DEFAULT 'Egyptian',
    BirthDate    DATE         NOT NULL,
    CONSTRAINT PK_Passenger PRIMARY KEY (PassengerID),
    CONSTRAINT UQ_Passenger_Email UNIQUE (Email)
);

-- 7) Bookings
CREATE TABLE Booking (
    BookingID    INT            NOT NULL,
    PassengerID  INT            NOT NULL,
    CruiseID     INT            NOT NULL,
    CabinID      INT            NOT NULL,
    BookingDate  DATE           NOT NULL CONSTRAINT DF_Booking_Date DEFAULT GETDATE(),
    TotalAmount  DECIMAL(10,2)  NOT NULL,
    CONSTRAINT PK_Booking PRIMARY KEY (BookingID),
    CONSTRAINT FK_Booking_Passenger FOREIGN KEY (PassengerID) REFERENCES Passenger(PassengerID),
    CONSTRAINT FK_Booking_Cruise FOREIGN KEY (CruiseID) REFERENCES Cruise(CruiseID),
    CONSTRAINT FK_Booking_Cabin FOREIGN KEY (CabinID) REFERENCES Cabin(CabinID),
    CONSTRAINT CK_Booking_Amount CHECK (TotalAmount > 0)
);

-- 8) Crew. ShipID can be NULL (not assigned to a ship yet)
CREATE TABLE Crew (
    CrewID    INT           NOT NULL,
    CrewName  VARCHAR(60)   NOT NULL,
    JobTitle  VARCHAR(30)   NOT NULL,
    Salary    DECIMAL(9,2)  NOT NULL,
    ShipID    INT           NULL,
    CONSTRAINT PK_Crew PRIMARY KEY (CrewID),
    CONSTRAINT FK_Crew_Ship FOREIGN KEY (ShipID) REFERENCES Ship(ShipID),
    CONSTRAINT CK_Crew_Salary CHECK (Salary > 0)
);
GO
