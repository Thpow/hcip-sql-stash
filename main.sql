SET SESSION sql_require_primary_key = 0;

DROP DATABASE IF EXISTS staging_db;
CREATE DATABASE staging_db;
USE staging_db;


/* staging table creation */

CREATE TABLE IF NOT EXISTS stg_applications (
    ApplNo              VARCHAR(10), ApplType            VARCHAR(10), ApplPublicNotes     TEXT, SponsorName         TEXT
);

CREATE TABLE IF NOT EXISTS stg_products (
    ProductNo           VARCHAR(10), ApplNo              VARCHAR(10), Form                VARCHAR(255), Strength            VARCHAR(240),
    ReferenceDrug       VARCHAR(10), DrugName            VARCHAR(125), ActiveIngredient    VARCHAR(255), ReferenceStandard   VARCHAR(10)     
);

CREATE TABLE IF NOT EXISTS stg_te (
    TECode              VARCHAR(100), ApplNo              VARCHAR(10), MarketingStatusID   VARCHAR(10),    ProductNo           VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS stg_marketing_status (
    ApplNo              VARCHAR(10), ProductNo           VARCHAR(10), MarketingStatusID   VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS stg_marketing_status_lookup (
    MarketingStatusID           VARCHAR(10), MarketingStatusDescription  VARCHAR(200)
);

CREATE TABLE IF NOT EXISTS stg_application_docs (
    ApplicationDocsID       VARCHAR(20), ApplicationDocsTypeID   VARCHAR(10), ApplNo                  VARCHAR(10), SubmissionType          VARCHAR(20),
    SubmissionNo            VARCHAR(20), ApplicationDocsTitle    VARCHAR(100), ApplicationDocsURL      VARCHAR(200), ApplicationDocsDate     VARCHAR(50)     
);

CREATE TABLE IF NOT EXISTS stg_submissions (
    ApplNo                  VARCHAR(10), SubmissionClassCodeID   VARCHAR(10), SubmissionType          VARCHAR(20), SubmissionNo            VARCHAR(20),
    SubmissionStatus        VARCHAR(10), SubmissionStatusDate    VARCHAR(50), SubmissionsPublicNotes  TEXT, ReviewPriority          VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS stg_submission_property_type (
    ApplNo                      VARCHAR(10), SubmissionType              VARCHAR(20), SubmissionNo                VARCHAR(20), SubmissionPropertyTypeCode  VARCHAR(50),
    SubmissionPropertyTypeID    VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS stg_submission_class_lookup (
    SubmissionClassCodeID           VARCHAR(10), SubmissionClassCode             VARCHAR(50), SubmissionClassCodeDescription  VARCHAR(500)
);

CREATE TABLE IF NOT EXISTS stg_action_types_lookup (
    ActionTypes_LookupID            VARCHAR(10), ActionTypes_LookupDescription   VARCHAR(100), SupplCategoryLevel1Code         VARCHAR(100), SupplCategoryLevel2Code         VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS stg_application_docs_type_lookup (
    ApplicationDocsType_Lookup_ID           VARCHAR(10), ApplicationDocsType_Lookup_Description  VARCHAR(200)
);

CREATE TABLE IF NOT EXISTS stg_join_submission_actiontype (
    SubmissionType          VARCHAR(20),
    j_submissionActionTypeID VARCHAR(20),
    ApplNo                  VARCHAR(10),
    SubmissionNo            VARCHAR(20),
    ActionTypes_LookupID    VARCHAR(10)
);

SET GLOBAL local_infile = 'ON'; 
/* for everyone but admin , this will just result in an error message, so take w a grain of salt */
/* also, data import wizard takes FOREVER, might be worth trying on a better desktop but regardless its because it loads each entry individually*/


/*didnt put actual paths for the files, also i converted every file from txt to csv and put on the github alr!*/ 

LOAD DATA LOCAL INFILE '/Applications.csv'
INTO TABLE stg_applications
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Products.csv'
INTO TABLE stg_products
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/TE.csv'
INTO TABLE stg_te
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/MarketingStatus.csv'
INTO TABLE stg_marketing_status
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/MarketingStatus_Lookup.csv'
INTO TABLE stg_marketing_status_lookup
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/ApplicationDocs.csv'
INTO TABLE stg_application_docs
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Submissions.csv'
INTO TABLE stg_submissions
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/SubmissionPropertyType.csv'
INTO TABLE stg_submission_property_type
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/SubmissionClass_Lookup.csv'
INTO TABLE stg_submission_class_lookup
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/ActionTypes_Lookup.csv'
INTO TABLE stg_action_types_lookup
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/ApplicationsDocsType_Lookup.csv'
INTO TABLE stg_application_docs_type_lookup
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Join_Submission_ActionTypes_Lookup.csv'
INTO TABLE stg_join_submission_actiontype
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;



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
    MarketingStatusID INT NOT NULL,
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
/* i made a joint table so we can have a many to many table, if that doesnt work for u guys then this codes still here , its also referenced later but again you can just remove it */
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

CREATE TABLE IF NOT EXISTS Join_Submission_ActionType (
    J_SubmissionActionTypeID    INT         NOT NULL AUTO_INCREMENT,
    ApplNo                      CHAR(6)     NOT NULL,
    SubmissionType              CHAR(10)    NOT NULL,
    SubmissionNo                INT         NOT NULL,
    ActionTypes_LookupID        INT         NOT NULL,
    PRIMARY KEY (J_SubmissionActionTypeID),
    CONSTRAINT fk_jsat_submissions
        FOREIGN KEY (ApplNo, SubmissionType, SubmissionNo)
        REFERENCES Submissions (ApplNo, SubmissionType, SubmissionNo)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_jsat_actiontypes
        FOREIGN KEY (ActionTypes_LookupID)
        REFERENCES ActionTypes_Lookup (ActionTypes_LookupID)
);



/* insert from stg to target */ 

INSERT INTO MarketingStatus_Lookup (MarketingStatusID, MarketingStatusDescription)
SELECT
    CAST(MarketingStatusID AS UNSIGNED),
    MarketingStatusDescription
FROM staging_db.stg_marketing_status_lookup
WHERE MarketingStatusID IS NOT NULL
ON DUPLICATE KEY UPDATE
    MarketingStatusDescription = VALUES(MarketingStatusDescription);

INSERT INTO SubmissionClass_Lookup (SubmissionClassCodeID, SubmissionClassCode, SubmissionClassCodeDescription)
SELECT
    CAST(SubmissionClassCodeID AS UNSIGNED),
    SubmissionClassCode,
    SubmissionClassCodeDescription
FROM staging_db.stg_submission_class_lookup
WHERE SubmissionClassCodeID IS NOT NULL
ON DUPLICATE KEY UPDATE
    SubmissionClassCode            = VALUES(SubmissionClassCode),
    SubmissionClassCodeDescription = VALUES(SubmissionClassCodeDescription);

INSERT INTO ActionTypes_Lookup (ActionTypes_LookupID, ActionTypes_LookupDescription, SupplCategoryLevel1Code, SupplCategoryLevel2Code)
SELECT
    CAST(ActionTypes_LookupID AS UNSIGNED),
    ActionTypes_LookupDescription,
    NULLIF(SupplCategoryLevel1Code, ''),
    NULLIF(SupplCategoryLevel2Code, '')
FROM staging_db.stg_action_types_lookup
WHERE ActionTypes_LookupID IS NOT NULL
ON DUPLICATE KEY UPDATE
    ActionTypes_LookupDescription = VALUES(ActionTypes_LookupDescription),
    SupplCategoryLevel1Code       = VALUES(SupplCategoryLevel1Code),
    SupplCategoryLevel2Code       = VALUES(SupplCategoryLevel2Code);

INSERT INTO ApplicationsDocsType_Lookup (ApplicationDocsType_Lookup_ID, ApplicationDocsType_Lookup_Description)
SELECT
    CAST(ApplicationDocsType_Lookup_ID AS UNSIGNED),
    ApplicationDocsType_Lookup_Description
FROM staging_db.stg_application_docs_type_lookup
WHERE ApplicationDocsType_Lookup_ID IS NOT NULL
ON DUPLICATE KEY UPDATE
    ApplicationDocsType_Lookup_Description = VALUES(ApplicationDocsType_Lookup_Description);


INSERT INTO Applications (ApplNo, ApplType, ApplPublicNotes, SponsorName)
SELECT DISTINCT
    ApplNo,
    ApplType,
    NULLIF(ApplPublicNotes, ''),
    NULLIF(SponsorName, '')
FROM staging_db.stg_applications
WHERE ApplNo IS NOT NULL
ON DUPLICATE KEY UPDATE
    ApplType    = VALUES(ApplType),
    SponsorName = VALUES(SponsorName);
    
INSERT INTO Products (ApplNo, ProductNo, Form, Strength, ReferenceDrug,
                      DrugName, ActiveIngredient, ReferenceStandard)
SELECT DISTINCT
    ApplNo,
    ProductNo,
    NULLIF(Form, ''),
    NULLIF(Strength, ''),
    CAST(ReferenceDrug AS UNSIGNED),
    NULLIF(DrugName, ''),
    NULLIF(ActiveIngredient, ''),
    CASE WHEN ReferenceStandard = '' THEN NULL ELSE CAST(ReferenceStandard AS UNSIGNED) END
FROM staging_db.stg_products
WHERE ApplNo IN (SELECT ApplNo FROM Applications)
  AND ProductNo IS NOT NULL
ON DUPLICATE KEY UPDATE
    Form             = VALUES(Form),
    Strength         = VALUES(Strength),
    DrugName         = VALUES(DrugName),
    ActiveIngredient = VALUES(ActiveIngredient);
    
INSERT INTO MarketingStatus (ApplNo, ProductNo, MarketingStatusID)
SELECT DISTINCT
    ApplNo,
    ProductNo,
    CAST(MarketingStatusID AS UNSIGNED)
FROM staging_db.stg_marketing_status
WHERE ApplNo IN (SELECT ApplNo FROM Applications)
  AND CAST(MarketingStatusID AS UNSIGNED) IN (SELECT MarketingStatusID FROM MarketingStatus_Lookup)
ON DUPLICATE KEY UPDATE
    MarketingStatusID = VALUES(MarketingStatusID);
    
INSERT INTO TE (ApplNo, ProductNo, TECode, MarketingStatusID)
SELECT DISTINCT
    ApplNo,
    ProductNo,
    TECode,
    CAST(MarketingStatusID AS UNSIGNED)
FROM staging_db.stg_te
WHERE ApplNo IN (SELECT ApplNo FROM Applications)
  AND TECode IS NOT NULL
  AND CAST(MarketingStatusID AS UNSIGNED) IN (SELECT MarketingStatusID FROM MarketingStatus_Lookup)
ON DUPLICATE KEY UPDATE
    MarketingStatusID = VALUES(MarketingStatusID);

INSERT INTO Submissions (ApplNo, SubmissionType, SubmissionNo,
                         SubmissionClassCodeID, SubmissionStatus,
                         SubmissionStatusDate, SubmissionsPublicNotes, ReviewPriority)
SELECT DISTINCT
    ApplNo,
    SubmissionType,
    CAST(SubmissionNo AS UNSIGNED),
    CASE
        WHEN SubmissionClassCodeID != ''
         AND CAST(SubmissionClassCodeID AS UNSIGNED) IN (SELECT SubmissionClassCodeID FROM SubmissionClass_Lookup)
        THEN CAST(SubmissionClassCodeID AS UNSIGNED)
        ELSE NULL
    END,
    NULLIF(SubmissionStatus, ''),
    CASE
        WHEN SubmissionStatusDate != ''
        THEN STR_TO_DATE(SubmissionStatusDate, '%c/%e/%Y %H:%i')
        ELSE NULL
    END,
    NULLIF(SubmissionsPublicNotes, ''),
    CASE
        WHEN UPPER(ReviewPriority) = 'STANDARD' THEN 'Standard'
        WHEN UPPER(ReviewPriority) = 'PRIORITY'  THEN 'Priority'
        ELSE NULL
    END
FROM staging_db.stg_submissions
WHERE ApplNo IN (SELECT ApplNo FROM Applications)
  AND SubmissionNo IS NOT NULL
ON DUPLICATE KEY UPDATE
    SubmissionStatus       = VALUES(SubmissionStatus),
    SubmissionStatusDate   = VALUES(SubmissionStatusDate),
    SubmissionsPublicNotes = VALUES(SubmissionsPublicNotes),
    ReviewPriority         = VALUES(ReviewPriority);

INSERT INTO SubmissionPropertyType (SubmissionPropertyTypeID, ApplNo, SubmissionType,
                                    SubmissionNo, SubmissionPropertyTypeCode)
SELECT DISTINCT
    CAST(SubmissionPropertyTypeID AS UNSIGNED),
    ApplNo,
    TRIM(SubmissionType),
    CAST(SubmissionNo AS UNSIGNED),
    NULLIF(SubmissionPropertyTypeCode, 'Null')
FROM staging_db.stg_submission_property_type
WHERE ApplNo IN (SELECT ApplNo FROM Applications)
  AND SubmissionPropertyTypeID IS NOT NULL
ON DUPLICATE KEY UPDATE
    SubmissionPropertyTypeCode = VALUES(SubmissionPropertyTypeCode);
    
INSERT INTO ApplicationDocs (ApplicationDocsID, ApplicationDocsTypeID, ApplNo,
                              SubmissionType, SubmissionNo,
                              ApplicationDocsTitle, ApplicationDocsURL, ApplicationDocsDate)
SELECT DISTINCT
    CAST(ApplicationDocsID AS UNSIGNED),
    CAST(ApplicationDocsTypeID AS UNSIGNED),
    ApplNo,
    SubmissionType,
    CAST(SubmissionNo AS UNSIGNED),
    NULLIF(ApplicationDocsTitle, ''),
    NULLIF(ApplicationDocsURL, ''),
    CASE
        WHEN ApplicationDocsDate != ''
        THEN STR_TO_DATE(ApplicationDocsDate, '%Y-%m-%d %H:%i:%s')
        ELSE NULL
    END
FROM staging_db.stg_application_docs
WHERE ApplNo IN (SELECT ApplNo FROM Applications)
  AND ApplicationDocsID IS NOT NULL
  AND CAST(ApplicationDocsTypeID AS UNSIGNED) IN
      (SELECT ApplicationDocsType_Lookup_ID FROM ApplicationsDocsType_Lookup)
ON DUPLICATE KEY UPDATE
    ApplicationDocsTitle = VALUES(ApplicationDocsTitle),
    ApplicationDocsURL   = VALUES(ApplicationDocsURL),
    ApplicationDocsDate  = VALUES(ApplicationDocsDate);


INSERT INTO Join_Submission_ActionType
    (j_SubmissionActionTypeID, ApplNo, SubmissionType, SubmissionNo, ActionTypes_LookupID)
SELECT DISTINCT
    CAST(j_submissionActionTypeID AS UNSIGNED),
    ApplNo,
    TRIM(SubmissionType),
    CAST(SubmissionNo AS UNSIGNED),
    CAST(ActionTypes_LookupID AS UNSIGNED)
FROM staging_db.stg_join_submission_actiontype
WHERE ApplNo IN (SELECT ApplNo FROM Applications)
  AND CAST(ActionTypes_LookupID AS UNSIGNED) IN
      (SELECT ActionTypes_LookupID FROM ActionTypes_Lookup)
ON DUPLICATE KEY UPDATE
    ActionTypes_LookupID = VALUES(ActionTypes_LookupID);

