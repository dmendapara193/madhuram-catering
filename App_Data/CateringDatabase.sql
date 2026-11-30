/* Run with sqlcmd against (localdb)\MSSQLLocalDB to create the app database. */
IF DB_ID(N'Catering') IS NULL
    CREATE DATABASE Catering;
GO
USE Catering;
GO

IF OBJECT_ID(N'dbo.CustomerAccounts', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CustomerAccounts
    (
        CustomerID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerAccounts PRIMARY KEY,
        CustomerName NVARCHAR(150) NOT NULL,
        Email NVARCHAR(254) NOT NULL,
        Phone NVARCHAR(30) NOT NULL,
        PasswordSalt VARBINARY(16) NOT NULL,
        PasswordHash VARBINARY(32) NOT NULL,
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_CustomerAccounts_CreatedAt DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT UQ_CustomerAccounts_Email UNIQUE (Email)
    );
END;
GO

IF OBJECT_ID(N'dbo.Bookings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Bookings
    (
        BookingID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Bookings PRIMARY KEY,
        CustomerName NVARCHAR(150) NOT NULL,
        CustomerEmail NVARCHAR(254) NOT NULL,
        CustomerPhone NVARCHAR(30) NOT NULL,
        EventType NVARCHAR(80) NOT NULL,
        EventDate DATE NOT NULL,
        EventTime TIME(0) NOT NULL,
        Guests INT NOT NULL,
        EventAddress NVARCHAR(500) NOT NULL,
        Suggestions NVARCHAR(2000) NULL,
        PackageID INT NULL,
        PackageName NVARCHAR(120) NULL,
        Amount DECIMAL(12,2) NOT NULL,
        Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Bookings_Status DEFAULT (N'Pending'),
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Bookings_CreatedAt DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT CK_Bookings_Guests CHECK (Guests BETWEEN 1 AND 10000),
        CONSTRAINT CK_Bookings_Amount CHECK (Amount >= 0),
        CONSTRAINT CK_Bookings_Status CHECK (Status IN (N'Pending', N'Confirmed', N'Completed', N'Cancelled'))
    );
END;
GO

IF COL_LENGTH(N'dbo.Bookings', N'PackageID') IS NULL
    ALTER TABLE dbo.Bookings ADD PackageID INT NULL;
IF COL_LENGTH(N'dbo.Bookings', N'PackageName') IS NULL
    ALTER TABLE dbo.Bookings ADD PackageName NVARCHAR(120) NULL;
IF COL_LENGTH(N'dbo.Bookings', N'CustomMenuItems') IS NULL
    ALTER TABLE dbo.Bookings ADD CustomMenuItems NVARCHAR(2000) NULL;
IF COL_LENGTH(N'dbo.Bookings', N'PackageItemsSnapshot') IS NULL
    ALTER TABLE dbo.Bookings ADD PackageItemsSnapshot NVARCHAR(2000) NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Bookings_EventDate' AND object_id = OBJECT_ID(N'dbo.Bookings'))
    CREATE INDEX IX_Bookings_EventDate ON dbo.Bookings(EventDate);
GO

IF OBJECT_ID(N'dbo.Packages', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Packages
    (
        PackageID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Packages PRIMARY KEY,
        PackageName NVARCHAR(120) NOT NULL,
        Description NVARCHAR(1000) NOT NULL,
        PackageImagePath NVARCHAR(260) NULL,
        PricePerPerson DECIMAL(10,2) NOT NULL,
        MinGuests INT NOT NULL,
        MaxGuests INT NOT NULL,
        IsActive BIT NOT NULL CONSTRAINT DF_Packages_IsActive DEFAULT (1),
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Packages_CreatedAt DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT CK_Packages_Price CHECK (PricePerPerson > 0),
        CONSTRAINT CK_Packages_Guests CHECK (MinGuests > 0 AND MaxGuests >= MinGuests)
    );
END;
GO

IF COL_LENGTH(N'dbo.Packages', N'PackageImagePath') IS NULL
    ALTER TABLE dbo.Packages ADD PackageImagePath NVARCHAR(260) NULL;
GO

IF OBJECT_ID(N'dbo.Payments', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Payments
    (
        PaymentID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Payments PRIMARY KEY,
        BookingID INT NOT NULL,
        Amount DECIMAL(12,2) NOT NULL,
        PaymentMethod NVARCHAR(30) NOT NULL,
        Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Payments_Status DEFAULT (N'Pending'),
        PaymentDate DATETIME2(0) NOT NULL CONSTRAINT DF_Payments_PaymentDate DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT FK_Payments_Bookings FOREIGN KEY (BookingID) REFERENCES dbo.Bookings(BookingID),
        CONSTRAINT CK_Payments_Amount CHECK (Amount > 0),
        CONSTRAINT CK_Payments_Status CHECK (Status IN (N'Pending', N'Completed', N'Failed', N'Refunded'))
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'IX_Payments_BookingID' AND object_id=OBJECT_ID(N'dbo.Payments'))
    CREATE INDEX IX_Payments_BookingID ON dbo.Payments(BookingID);
GO

IF OBJECT_ID(N'dbo.FoodCategories', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FoodCategories
    (
        CategoryID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_FoodCategories PRIMARY KEY,
        CategoryName NVARCHAR(80) NOT NULL,
        Icon NVARCHAR(20) NOT NULL CONSTRAINT DF_FoodCategories_Icon DEFAULT (N'FO'),
        IsActive BIT NOT NULL CONSTRAINT DF_FoodCategories_IsActive DEFAULT (1),
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_FoodCategories_CreatedAt DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT UQ_FoodCategories_CategoryName UNIQUE (CategoryName)
    );
END;
GO

IF OBJECT_ID(N'dbo.FoodItems', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FoodItems
    (
        ItemID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_FoodItems PRIMARY KEY,
        ItemName NVARCHAR(120) NOT NULL,
        CategoryID INT NOT NULL,
        Price DECIMAL(10,2) NOT NULL,
        Description NVARCHAR(500) NOT NULL,
        ImagePath NVARCHAR(260) NULL,
        IsAvailable BIT NOT NULL CONSTRAINT DF_FoodItems_IsAvailable DEFAULT (1),
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_FoodItems_CreatedAt DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT FK_FoodItems_FoodCategories FOREIGN KEY (CategoryID) REFERENCES dbo.FoodCategories(CategoryID),
        CONSTRAINT CK_FoodItems_Price CHECK (Price > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.PackageFoodItems', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PackageFoodItems
    (
        PackageID INT NOT NULL,
        ItemID INT NOT NULL,
        CONSTRAINT PK_PackageFoodItems PRIMARY KEY (PackageID, ItemID),
        CONSTRAINT FK_PackageFoodItems_Packages FOREIGN KEY (PackageID)
            REFERENCES dbo.Packages(PackageID) ON DELETE CASCADE,
        CONSTRAINT FK_PackageFoodItems_FoodItems FOREIGN KEY (ItemID)
            REFERENCES dbo.FoodItems(ItemID) ON DELETE CASCADE
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'IX_FoodItems_Category_Available' AND object_id=OBJECT_ID(N'dbo.FoodItems'))
    CREATE INDEX IX_FoodItems_Category_Available ON dbo.FoodItems(CategoryID, IsAvailable);
GO

INSERT INTO dbo.FoodCategories (CategoryName, Icon)
SELECT seed.CategoryName, seed.Icon
FROM (VALUES
    (N'Starters', N'ST'), (N'Gujarati', N'GJ'), (N'Punjabi', N'PB'),
    (N'South Indian', N'SI'), (N'Main Course', N'MC'), (N'Bread', N'BR'),
    (N'Rice', N'RC'), (N'Dal', N'DL'), (N'Sweets', N'SW'), (N'Drinks', N'DR')
) AS seed(CategoryName, Icon)
WHERE NOT EXISTS (SELECT 1 FROM dbo.FoodCategories existing WHERE existing.CategoryName=seed.CategoryName);
GO

UPDATE category SET Icon=seed.Icon
FROM dbo.FoodCategories category
INNER JOIN (VALUES
    (N'Starters', N'ST'), (N'Gujarati', N'GJ'), (N'Punjabi', N'PB'),
    (N'South Indian', N'SI'), (N'Main Course', N'MC'), (N'Bread', N'BR'),
    (N'Rice', N'RC'), (N'Dal', N'DL'), (N'Sweets', N'SW'), (N'Drinks', N'DR')
) AS seed(CategoryName, Icon) ON category.CategoryName=seed.CategoryName;
GO

INSERT INTO dbo.FoodItems (ItemName, CategoryID, Price, Description, ImagePath)
SELECT seed.ItemName, category.CategoryID, seed.Price, seed.Description, seed.ImagePath
FROM (VALUES
    (N'Paneer Masala', N'Punjabi', 150.00, N'Rich and creamy paneer cooked in Indian spices.', N'c6.jpg'),
    (N'Paneer Tikka', N'Starters', 180.00, N'Grilled paneer with aromatic spices.', N'c7.jpg'),
    (N'Veg Manchurian', N'Starters', 120.00, N'Crispy vegetable balls in a tasty sauce.', N'c8.jpg'),
    (N'Mix Veg', N'Main Course', 130.00, N'Fresh vegetables cooked with traditional spices.', N'c9.jpg'),
    (N'Shahi Paneer', N'Punjabi', 170.00, N'A royal paneer dish with a creamy gravy.', N'c10.jpg'),
    (N'Dal Makhani', N'Dal', 140.00, N'Slow-cooked lentils with a buttery flavour.', N'c11.jpg')
) AS seed(ItemName, CategoryName, Price, Description, ImagePath)
INNER JOIN dbo.FoodCategories category ON category.CategoryName=seed.CategoryName
WHERE NOT EXISTS
    (SELECT 1 FROM dbo.FoodItems existing WHERE existing.ItemName=seed.ItemName AND existing.CategoryID=category.CategoryID);
GO
