USE defaultdb;

CREATE TABLE IF NOT EXISTS products(
	PRIMARY KEY (ProductNo)
);

ALTER TABLE products (
	ProductNo int,
    ApplNo int,
    PRIMARY KEY (ProductNo)
)
