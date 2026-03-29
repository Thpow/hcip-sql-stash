SET SESSION sql_require_primary_key = 0;

DROP DATABASE IF EXISTS stagingdb;
CREATE DATABASE stagingdb;
USE stagingdb;


/* staging table creation */

CREATE TABLE IF NOT EXISTS stg_applications (
    ApplNo              VARCHAR(10), ApplType            VARCHAR(10), ApplPublicNotes     TEXT, SponsorName         TEXT
);

CREATE TABLE IF NOT EXISTS stg_products (
    ApplNo              VARCHAR(10), ProductNo           VARCHAR(10), Form                VARCHAR(255), Strength            VARCHAR(240),
    ReferenceDrug       VARCHAR(10), DrugName            VARCHAR(125), ActiveIngredient    VARCHAR(255), ReferenceStandard   VARCHAR(10)     
);

CREATE TABLE IF NOT EXISTS stg_te (
    ApplNo              VARCHAR(10), ProductNo           VARCHAR(10), MarketingStatusID   VARCHAR(10), TECode              VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS stg_marketing_status (
    MarketingStatusID   VARCHAR(10), ApplNo              VARCHAR(10), ProductNo           VARCHAR(10)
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

CREATE TABLE IF NOT EXISTS stg_fdalabel (
    Labeling_Type VARCHAR(100),
    Dosage_Form_s VARCHAR(200),
    Route_s__of_Administration VARCHAR(200),
    Marketing_Category VARCHAR(50),
    Application_Number_s VARCHAR(100),
    Trade_Name VARCHAR(200),
    Generic_Proper_Name_s VARCHAR(500),
    SPL_Effective_Date__Month_Day_Year VARCHAR(50),
    Established_Pharmacologic_Class_es TEXT,
    Initial_U_S__Approval VARCHAR(10),
    Company VARCHAR(200),
    Marketing_Date_s___YYYY_MM_DD VARCHAR(100),
    NDC_s VARCHAR(500),
    Active_Ingredient_UNII_s VARCHAR(500),
    Active_Ingredient_s VARCHAR(500),
    Active_Moiety_Name_s VARCHAR(500),
    Active_Moiety_UNII_s VARCHAR(500),
    FDALabel_Link VARCHAR(500),
    DailyMed_SPL_Link VARCHAR(500),
    DailyMed_PDF_Link VARCHAR(500),
    SET_ID VARCHAR(100),
    Query_Link_for_Entire_Search_Output TEXT,
    Result_Link_for_Entire_Search_Output TEXT,
    Export_Date__YYYY_MM_DD__and_Time_for_Entire_Search_Output VARCHAR(100)
);

SET GLOBAL local_infile = 'ON'; 

/* dropping table for now, once data is loaded this should be removed -- */
DROP DATABASE IF EXISTS defaultdb; 
CREATE DATABASE defaultdb;
USE defaultdb;

CREATE TABLE IF NOT EXISTS MarketingStatus_Lookup(
    MarketingStatusID INT NOT NULL,
    MarketingStatusDescription VARCHAR(200) NOT NULL,
    PRIMARY KEY (MarketingStatusID)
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

CREATE TABLE IF NOT EXISTS Applications(
	ApplNo VARCHAR(10) NOT NULL,
	ApplType VARCHAR(10) NOT NULL,
	ApplPublicNotes TEXT,
	SponsorName TEXT,
	PRIMARY KEY (ApplNo)
);

CREATE TABLE IF NOT EXISTS Products(
	ProductNo VARCHAR(10) NOT NULL,
	ApplNo VARCHAR(10) NOT NULL,
	Form VARCHAR(255),
	Strength VARCHAR(240),
	ReferenceDrug INT,
	DrugName VARCHAR(125),
	ActiveIngredient VARCHAR(255),
	ReferenceStandard INT,
	PRIMARY KEY (ApplNo, ProductNo),
	CONSTRAINT fk_products_applications
		FOREIGN KEY (ApplNo)
		REFERENCES Applications (ApplNo)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS TE(
	TEID INT NOT NULL AUTO_INCREMENT,
    ApplNo VARCHAR(10) NOT NULL,
    ProductNo VARCHAR(10) NOT NULL,
    MarketingStatusID int NOT NULL,
    TECode VARCHAR(100) NOT NULL,
    PRIMARY KEY (TEID),
    CONSTRAINT fk_te_products
	    FOREIGN KEY (ApplNo, ProductNo)
	    REFERENCES Products (ApplNo, ProductNo)
	    ON DELETE CASCADE
	    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS MarketingStatus(
	ApplNo VARCHAR(10) NOT NULL,
	ProductNo VARCHAR(10) NOT NULL,
	MarketingStatusID int NOT NULL,
    PRIMARY KEY (ApplNo, ProductNo, MarketingStatusID),
    CONSTRAINT fk_ms_products
        FOREIGN KEY (ApplNo, ProductNo)
        REFERENCES Products (ApplNo, ProductNo)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_ms_lookup
        FOREIGN KEY (MarketingStatusID)
        REFERENCES MarketingStatus_Lookup(MarketingStatusID)
);

CREATE TABLE IF NOT EXISTS Submissions(
	ApplNo VARCHAR(10) NOT NULL,
	SubmissionClassCodeID int,
	SubmissionType VARCHAR(10) NOT NULL,
	SubmissionNo int NOT NULL,
	SubmissionStatus VARCHAR(5),
	SubmissionStatusDate datetime,
	SubmissionsPublicNotes text,
	ReviewPriority VARCHAR(20),
    PRIMARY KEY (ApplNo, SubmissionType, SubmissionNo),
    CONSTRAINT fk_submissions_applications
        FOREIGN KEY (ApplNo)
        REFERENCES Applications(ApplNo)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS SubmissionPropertyType(
    SubmissionPropertyTypeID int NOT NULL AUTO_INCREMENT,
	ApplNo VARCHAR(10) NOT NULL,
	SubmissionType VARCHAR(10) NOT NULL,
	SubmissionNo int NOT NULL,
	SubmissionPropertyTypeCode varchar(50),
    PRIMARY KEY (SubmissionPropertyTypeID),
    CONSTRAINT fk_spt_submissions
        FOREIGN KEY (ApplNo, SubmissionType, SubmissionNo)
        REFERENCES Submissions(ApplNo, SubmissionType, SubmissionNo)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS ApplicationDocs(
	ApplicationDocsID int AUTO_INCREMENT,
	ApplicationDocsTypeID int NOT NULL,
	ApplNo VARCHAR(10) NOT NULL,
	SubmissionType VARCHAR(10) NOT NULL,
	SubmissionNo int NOT NULL,
	ApplicationDocsTitle varchar(100),
	ApplicationDocsURL varchar(200),
	ApplicationDocsDate datetime,
    PRIMARY KEY (ApplicationDocsID),
    CONSTRAINT fk_ad_applications
        FOREIGN KEY (ApplNo)
        REFERENCES Applications(ApplNo)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS Join_Submission_ActionType (
    J_SubmissionActionTypeID    INT         NOT NULL AUTO_INCREMENT,
    ApplNo                      VARCHAR(10) NOT NULL,
    SubmissionType              VARCHAR(10) NOT NULL,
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

CREATE TABLE IF NOT EXISTS FDALabel (
    id INT NOT NULL AUTO_INCREMENT,
    Labeling_Type VARCHAR(100),
    Dosage_Form VARCHAR(200),
    Route_of_Administration VARCHAR(200),
    Marketing_Category VARCHAR(50),
    Application_Numbers VARCHAR(100),
    Trade_Name VARCHAR(200),
    Generic_Proper_Names VARCHAR(500),
    SPL_Effective_Date VARCHAR(50),
    Pharmacologic_Classes TEXT,
    Initial_US_Approval VARCHAR(10),
    Company VARCHAR(200),
    Marketing_Dates VARCHAR(100),
    NDCs VARCHAR(500),
    Active_Ingredient_UNIIs VARCHAR(500),
    Active_Ingredients VARCHAR(500),
    Active_Moiety_Names VARCHAR(500),
    Active_Moiety_UNIIs VARCHAR(500),
    FDALabel_Link VARCHAR(500),
    DailyMed_SPL_Link VARCHAR(500),
    DailyMed_PDF_Link VARCHAR(500),
    SET_ID VARCHAR(100),
    Query_Link TEXT,
    Result_Link TEXT,
    Export_Date VARCHAR(100),
    PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS FDALabel_Product_Map (
    ApplNo VARCHAR(10) NOT NULL,
    ProductNo VARCHAR(10) NOT NULL,
    FDALabel_id INT NOT NULL,
    PRIMARY KEY (ApplNo, ProductNo, FDALabel_id),
    CONSTRAINT fk_fpm_products
        FOREIGN KEY (ApplNo, ProductNo)
        REFERENCES Products (ApplNo, ProductNo)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_fpm_fdalabel
        FOREIGN KEY (FDALabel_id)
        REFERENCES FDALabel (id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


/* insert from stg to target */ 

INSERT INTO MarketingStatus_Lookup (MarketingStatusID, MarketingStatusDescription)
SELECT
    CAST(MarketingStatusID AS UNSIGNED),
    MarketingStatusDescription
FROM stagingdb.stg_marketing_status_lookup
WHERE MarketingStatusID IS NOT NULL AND MarketingStatusID != ''
ON DUPLICATE KEY UPDATE
    MarketingStatusDescription = VALUES(MarketingStatusDescription);

INSERT INTO SubmissionClass_Lookup (SubmissionClassCodeID, SubmissionClassCode, SubmissionClassCodeDescription)
SELECT
    CAST(SubmissionClassCodeID AS UNSIGNED),
    SubmissionClassCode,
    SubmissionClassCodeDescription
FROM stagingdb.stg_submission_class_lookup
WHERE SubmissionClassCodeID IS NOT NULL AND SubmissionClassCodeID != ''
ON DUPLICATE KEY UPDATE
    SubmissionClassCode            = VALUES(SubmissionClassCode),
    SubmissionClassCodeDescription = VALUES(SubmissionClassCodeDescription);

INSERT INTO ActionTypes_Lookup (ActionTypes_LookupID, ActionTypes_LookupDescription, SupplCategoryLevel1Code, SupplCategoryLevel2Code)
SELECT
    CAST(ActionTypes_LookupID AS UNSIGNED),
    ActionTypes_LookupDescription,
    NULLIF(SupplCategoryLevel1Code, ''),
    NULLIF(SupplCategoryLevel2Code, '')
FROM stagingdb.stg_action_types_lookup
WHERE ActionTypes_LookupID IS NOT NULL AND ActionTypes_LookupID != ''
ON DUPLICATE KEY UPDATE
    ActionTypes_LookupDescription = VALUES(ActionTypes_LookupDescription),
    SupplCategoryLevel1Code       = VALUES(SupplCategoryLevel1Code),
    SupplCategoryLevel2Code       = VALUES(SupplCategoryLevel2Code);

INSERT INTO ApplicationsDocsType_Lookup (ApplicationDocsType_Lookup_ID, ApplicationDocsType_Lookup_Description)
SELECT
    CAST(ApplicationDocsType_Lookup_ID AS UNSIGNED),
    ApplicationDocsType_Lookup_Description
FROM stagingdb.stg_application_docs_type_lookup
WHERE ApplicationDocsType_Lookup_ID IS NOT NULL AND ApplicationDocsType_Lookup_ID != ''
ON DUPLICATE KEY UPDATE
    ApplicationDocsType_Lookup_Description = VALUES(ApplicationDocsType_Lookup_Description);


INSERT INTO Applications (ApplNo, ApplType, ApplPublicNotes, SponsorName)
SELECT DISTINCT
    TRIM(ApplNo),
    TRIM(ApplType),
    NULLIF(TRIM(ApplPublicNotes), ''),
    NULLIF(TRIM(SponsorName), '')
FROM stagingdb.stg_applications
WHERE ApplNo IS NOT NULL AND TRIM(ApplNo) != ''
ON DUPLICATE KEY UPDATE
    ApplType    = VALUES(ApplType),
    SponsorName = VALUES(SponsorName);
    
INSERT INTO Products (ApplNo, ProductNo, Form, Strength, ReferenceDrug,
                      DrugName, ActiveIngredient, ReferenceStandard)
SELECT DISTINCT
    TRIM(ApplNo),
    TRIM(ProductNo),
    NULLIF(TRIM(Form), ''),
    NULLIF(TRIM(Strength), ''),
    CASE WHEN ReferenceDrug REGEXP '^[0-9]+$' THEN CAST(ReferenceDrug AS UNSIGNED) ELSE NULL END,
    NULLIF(TRIM(DrugName), ''),
    NULLIF(TRIM(ActiveIngredient), ''),
    CASE WHEN ReferenceStandard REGEXP '^[0-9]+$' THEN CAST(ReferenceStandard AS UNSIGNED) ELSE NULL END
FROM stagingdb.stg_products
WHERE TRIM(ApplNo) IN (SELECT ApplNo FROM Applications)
  AND ProductNo IS NOT NULL AND TRIM(ProductNo) != ''
ON DUPLICATE KEY UPDATE
    Form             = VALUES(Form),
    Strength         = VALUES(Strength),
    DrugName         = VALUES(DrugName),
    ActiveIngredient = VALUES(ActiveIngredient);
    
INSERT INTO MarketingStatus (ApplNo, ProductNo, MarketingStatusID)
SELECT DISTINCT
    TRIM(s.ApplNo),
    TRIM(s.ProductNo),
    CAST(s.MarketingStatusID AS UNSIGNED)
FROM stagingdb.stg_marketing_status s
WHERE TRIM(s.ApplNo) IN (SELECT ApplNo FROM Applications)
  AND EXISTS (SELECT 1 FROM Products p WHERE p.ApplNo = TRIM(s.ApplNo) AND p.ProductNo = TRIM(s.ProductNo))
  AND CAST(s.MarketingStatusID AS UNSIGNED) IN (SELECT MarketingStatusID FROM MarketingStatus_Lookup)
ON DUPLICATE KEY UPDATE
    MarketingStatusID = VALUES(MarketingStatusID);
    
INSERT INTO TE (ApplNo, ProductNo, TECode, MarketingStatusID)
SELECT DISTINCT
    TRIM(ApplNo),
    TRIM(ProductNo),
    TRIM(TECode),
    CAST(MarketingStatusID AS UNSIGNED)
FROM stagingdb.stg_te
WHERE TRIM(ApplNo) IN (SELECT ApplNo FROM Applications)
  AND EXISTS (SELECT 1 FROM Products p WHERE p.ApplNo = TRIM(stg_te.ApplNo) AND p.ProductNo = TRIM(stg_te.ProductNo))
  AND TECode IS NOT NULL AND TRIM(TECode) != ''
ON DUPLICATE KEY UPDATE
    MarketingStatusID = VALUES(MarketingStatusID);

INSERT INTO Submissions (ApplNo, SubmissionType, SubmissionNo,
                         SubmissionClassCodeID, SubmissionStatus,
                         SubmissionStatusDate, SubmissionsPublicNotes, ReviewPriority)
SELECT DISTINCT
    TRIM(ApplNo),
    TRIM(SubmissionType),
    CAST(SubmissionNo AS UNSIGNED),
    CASE
        WHEN SubmissionClassCodeID IS NOT NULL AND SubmissionClassCodeID != ''
         AND SubmissionClassCodeID REGEXP '^[0-9]+$'
         AND CAST(SubmissionClassCodeID AS UNSIGNED) IN (SELECT SubmissionClassCodeID FROM SubmissionClass_Lookup)
        THEN CAST(SubmissionClassCodeID AS UNSIGNED)
        ELSE NULL
    END,
    NULLIF(TRIM(SubmissionStatus), ''),
    CASE
        WHEN SubmissionStatusDate IS NOT NULL AND TRIM(SubmissionStatusDate) != ''
        THEN STR_TO_DATE(TRIM(SubmissionStatusDate), '%Y-%m-%d %H:%i:%s')
        ELSE NULL
    END,
    NULLIF(TRIM(SubmissionsPublicNotes), ''),
    CASE
        WHEN UPPER(TRIM(ReviewPriority)) = 'STANDARD' THEN 'Standard'
        WHEN UPPER(TRIM(ReviewPriority)) = 'PRIORITY'  THEN 'Priority'
        ELSE NULLIF(TRIM(ReviewPriority), '')
    END
FROM stagingdb.stg_submissions
WHERE TRIM(ApplNo) IN (SELECT ApplNo FROM Applications)
  AND SubmissionNo IS NOT NULL AND TRIM(SubmissionNo) != ''
ON DUPLICATE KEY UPDATE
    SubmissionStatus       = VALUES(SubmissionStatus),
    SubmissionStatusDate   = VALUES(SubmissionStatusDate),
    SubmissionsPublicNotes = VALUES(SubmissionsPublicNotes),
    ReviewPriority         = VALUES(ReviewPriority);

INSERT INTO SubmissionPropertyType (ApplNo, SubmissionType,
                                    SubmissionNo, SubmissionPropertyTypeCode)
SELECT DISTINCT
    TRIM(ApplNo),
    TRIM(SubmissionType),
    CAST(SubmissionNo AS UNSIGNED),
    NULLIF(TRIM(SubmissionPropertyTypeCode), '')
FROM stagingdb.stg_submission_property_type
WHERE TRIM(ApplNo) IN (SELECT ApplNo FROM Applications)
  AND EXISTS (
      SELECT 1 FROM Submissions s
      WHERE s.ApplNo = TRIM(stg_submission_property_type.ApplNo)
        AND s.SubmissionType = TRIM(stg_submission_property_type.SubmissionType)
        AND s.SubmissionNo = CAST(stg_submission_property_type.SubmissionNo AS UNSIGNED)
  );
    
INSERT INTO ApplicationDocs (ApplicationDocsID, ApplicationDocsTypeID, ApplNo,
                              SubmissionType, SubmissionNo,
                              ApplicationDocsTitle, ApplicationDocsURL, ApplicationDocsDate)
SELECT DISTINCT
    CAST(ApplicationDocsID AS UNSIGNED),
    CAST(ApplicationDocsTypeID AS UNSIGNED),
    TRIM(ApplNo),
    TRIM(SubmissionType),
    CAST(SubmissionNo AS UNSIGNED),
    NULLIF(TRIM(ApplicationDocsTitle), ''),
    NULLIF(TRIM(ApplicationDocsURL), ''),
    CASE
        WHEN ApplicationDocsDate IS NOT NULL AND TRIM(ApplicationDocsDate) != ''
        THEN STR_TO_DATE(TRIM(ApplicationDocsDate), '%Y-%m-%d %H:%i:%s')
        ELSE NULL
    END
FROM stagingdb.stg_application_docs
WHERE TRIM(ApplNo) IN (SELECT ApplNo FROM Applications)
  AND ApplicationDocsID IS NOT NULL AND TRIM(ApplicationDocsID) != ''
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
    TRIM(ApplNo),
    TRIM(SubmissionType),
    CAST(SubmissionNo AS UNSIGNED),
    CAST(ActionTypes_LookupID AS UNSIGNED)
FROM stagingdb.stg_join_submission_actiontype
WHERE TRIM(ApplNo) IN (SELECT ApplNo FROM Applications)
  AND EXISTS (
      SELECT 1 FROM Submissions s
      WHERE s.ApplNo = TRIM(stg_join_submission_actiontype.ApplNo)
        AND s.SubmissionType = TRIM(stg_join_submission_actiontype.SubmissionType)
        AND s.SubmissionNo = CAST(stg_join_submission_actiontype.SubmissionNo AS UNSIGNED)
  )
  AND CAST(ActionTypes_LookupID AS UNSIGNED) IN
      (SELECT ActionTypes_LookupID FROM ActionTypes_Lookup)
ON DUPLICATE KEY UPDATE
    ActionTypes_LookupID = VALUES(ActionTypes_LookupID);

INSERT INTO FDALabel (
    Labeling_Type, Dosage_Form, Route_of_Administration, Marketing_Category,
    Application_Numbers, Trade_Name, Generic_Proper_Names, SPL_Effective_Date,
    Pharmacologic_Classes, Initial_US_Approval, Company, Marketing_Dates,
    NDCs, Active_Ingredient_UNIIs, Active_Ingredients, Active_Moiety_Names,
    Active_Moiety_UNIIs, FDALabel_Link, DailyMed_SPL_Link, DailyMed_PDF_Link,
    SET_ID, Query_Link, Result_Link, Export_Date
)
SELECT
    Labeling_Type, Dosage_Form_s, Route_s__of_Administration, Marketing_Category,
    Application_Number_s, Trade_Name, Generic_Proper_Name_s, SPL_Effective_Date__Month_Day_Year,
    Established_Pharmacologic_Class_es, Initial_U_S__Approval, Company, Marketing_Date_s___YYYY_MM_DD,
    NDC_s, Active_Ingredient_UNII_s, Active_Ingredient_s, Active_Moiety_Name_s,
    Active_Moiety_UNII_s, FDALabel_Link, DailyMed_SPL_Link, DailyMed_PDF_Link,
    SET_ID, Query_Link_for_Entire_Search_Output, Result_Link_for_Entire_Search_Output,
    Export_Date__YYYY_MM_DD__and_Time_for_Entire_Search_Output
FROM stagingdb.stg_fdalabel;
