USE defaultdb;

CREATE TABLE IF NOT EXISTS Applications(
	ApplNo CHAR(6) NOT NULL,
	ApplType CHAR(5) NOT NULL,
	ApplPublicNotes TEXT,
	SponsorName CHAR(500),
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
	PRIMARY KEY (ApplNo, ProductNo),

	CONSTRAINT fk_products_applications
		FOREIGN KEY (ApplNo)
		REFERENCES Applications (ApplNo)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);
