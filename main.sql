-- dropiing table for now, once data is loaded this should be removed -- 
DROP DATABASE IF EXISTS defaultdb; 
CREATE DATABASE defaultdb;
USE defaultdb;

CREATE TABLE IF NOT EXISTS Applications(
	ApplNo CHAR(6) NOT NULL,
	ApplType CHAR(5) NOT NULL,
	ApplPublicNotes TEXT,
	SponsorName TEXT,
	PRIMARY KEY (ApplNo)
);

CREATE TABLE IF NOT EXISTS Products(
	ProductNo CHAR(6) NOT NULL,
	ApplNo CHAR(6) NOT NULL,
	Form VARCHAR(255),
	Strength VARCHAR(240),
	ReferenceDrug INT,
	DrugName VARCHAR(125),
	ActiveIngredient VARCHAR(255),
	ReferenceStandard INT,
	PRIMARY KEY (ProductNo),

	CONSTRAINT fk_products_applications
		FOREIGN KEY (ApplNo)
		REFERENCES Applications (ApplNo)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS TE(
	TECode VARCHAR(100) NOT NULL,
    ApplNo CHAR(6) NOT NULL,
    MarketingStatusID int NOT NULL,
    ProductNo CHAR(6) NOT NULL,
    PRIMARY KEY (TECode),
    
    FOREIGN KEY (ProductNo)
	REFERENCES Products (ProductNo)
	ON DELETE CASCADE
	ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS MarketingStatus(
	ApplNo char(6) NOT NULL,
	ProductNo char(6) NOT NULL,
	MarketingStatusID int NOT NULL,
    PRIMARY KEY (MarketingStatusId),
    
    FOREIGN KEY (ProductNo)
    REFERENCES Products (ProductNo)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS MarketingStatus_Lookup(
    MarketingStatusID INT AUTO_INCREMENT,
    MarketingStatusDescription VARCHAR(200) NOT NULL,
    PRIMARY KEY (MarketingStatusID)
);

CREATE TABLE IF NOT EXISTS ApplicationDocs(
	ApplicationDocsID int AUTO_INCREMENT,
	ApplicationDocsTypeID int NOT NULL,
	ApplNo char(6) NOT NULL,
	SubmissionType char(10) NOT NULL,
	SubmissionNo int NOT NULL,
	ApplicationDocsTitle varchar(100),
	ApplicationDocsURL varchar(200),
	ApplicationDocsDate datetime,
    PRIMARY KEY (ApplicationDocsID),
    
    FOREIGN KEY (ApplNo)
    REFERENCES Applications(ApplNo)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS Submissions(
	ApplNo char(6) NOT NULL,
	SubmissionClassCodeID int,
	SubmissionType char(10) NOT NULL,
	SubmissionNo int NOT NULL,
	SubmissionStatus char(2),
	SubmissionStatusDate datetime,
	SubmissionsPublicNotes text,
	ReviewPriority ENUM('Standard', 'Priority'),
    PRIMARY KEY (SubmissionNo),
    
    FOREIGN KEY (ApplNo)
    REFERENCES Applications(ApplNo)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS Join_Submission_ActionType_Lookup(
	J_SubmissionActionTypeID int AUTO_INCREMENT NOT NULL,
	SubmissionNo int NOT NULL,
	SubmissionType char(10) NOT NULL,
	ApplNo char(6) NOT NULL,
	ActionTypes_LookupID int NOT NULL,
	PRIMARY KEY (J_SubmissionActionTypeID),
    
    FOREIGN KEY (SubmissionNo)
    REFERENCES Submissions(SubmissionNo)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS SubmissionPropertyType(
	ApplNo char(6) NOT NULL,
	SubmissionType char(10) NOT NULL,
	SubmissionNo int NOT NULL,
	SubmissionPropertyTypeCode varchar(50),
	SubmissionPropertyTypeID int NOT NULL,
    PRIMARY KEY (SubmissionPropertyTypeID),
    
    FOREIGN KEY (SubmissionNo)
    REFERENCES Submissions(SubmissionNo)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS SubmissionClass_Lookup(
	SubmissionClassCodeID int AUTO_INCREMENT NOT NULL,
	SubmissionClassCode varchar(50) NOT NULL,
	SubmissionClassCodeDescription varchar(500),
    PRIMARY KEY (SubmissionClassCodeID)
);

CREATE TABLE IF NOT EXISTS ActionTypes_Lookup(
	ActionTypes_LookupID int AUTO_INCREMENT NOT NULL,
	ActionTypes_LookupDescription varchar(100) NOT NULL,
	SupplCategoryLevel1Code varchar(100) NULL,
	SupplCategoryLevel2Code varchar(100) NULL,
    PRIMARY KEY (ActionTypes_LookupID)
);

CREATE TABLE IF NOT EXISTS ApplicationsDocsType_Lookup(
ApplicationDocsType_Lookup_ID int AUTO_INCREMENT NOT NULL,
ApplicationDocsType_Lookup_Description varchar(200) NOT NULL,
PRIMARY KEY (ApplicationDocsType_Lookup_ID)
);
