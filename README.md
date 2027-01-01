# FDA Drug Database Analysis & Modernization

## Project Overview
This repository contains a fully containerized, reproducible SQL environment for analyzing FDA Drug Approval and Active Ingredient (`FDALabel`) data. It provides the schemas, mapping architecture, seeding scripts, and Jupyter notebooks necessary to query tens of thousands of FDA product registrations programmatically. 

Dataset 1: Drugs@FDA (dafdata20260211) Drugs@FDA is a publicly maintained database from the FDA's Center for Drug Evaluation and Research (CDER). It is the official administrative record of every drug application the FDA has received and acted on since 1939, updated every weekday morning. The download consists of 12 tab-delimited text tables. 

Dataset 2: FDA Drug Label / Active Ingredients (activeingredients20260219) Sourced from DailyMed, the FDA's official repository of structured drug labeling information. Where Drugs@FDA records what was approved and when, FDALabel records what the drug is; its active ingredients, dosage form, route of administration, pharmacologic class, marketing category, NDC codes, and links to the full structured label text.

Combined system total: approximately 817,716 rows across 13 tables.

Data source links:
Drugs@FDA Data Files: https://www.fda.gov/drugs/drug-approvals-and-databases/drugsfda-data-files
DailyMed (FDA Drug Labels): https://dailymed.nlm.nih.gov/dailymed/


## Data Architecture
The data system is powered by a relational logic mapping tying two historically disparate datasets together:
1.  **The DrugsFDA Database:** Standard FDA schemas encompassing `Applications`, `Products`, `Submissions`, `TE`, `MarketingStatus`, and `ApplicationDocs`.
2.  **FDA Active Ingredients (`FDALabel`):** A massive index of active ingredients, pharmacologic classes, and labeling types.

### The Problem Solved: String Mismatches
Natively, these databases lack a formal explicit foreign key connecting their core active ingredient values due to mismatched text formatting (e.g. `ACETAMINOPHEN, HYDROCODONE` vs `ACETAMINOPHEN; HYDROCODONE`).

### The Solution: The Bridge Table
We built `build_mapping_bridge.py`. This script runs deep Regex algorithms evaluating mathematical `ApplNo` assignments alongside a completely flattened string manipulation logic to securely map 91.2% of all `Products` strings to their valid `FDALabel` target. It outputs a native SQL table: `FDALabel_Product_Map`.

## Project Structure & How to Run

### 1. Launching the Environment (Docker)
We use `docker-compose` to spin up the local development suite. 
```bash
# Boot the local MySQL Database (Port 3307) and two phpMyAdmin UIs
docker-compose up -d --remove-orphans
```
*   **Local UI (Fresh DB):** `http://localhost:8080` (root / localpassword)
*   **Aiven UI (Cloud DB):** `http://localhost:8081` (avnadmin)

*Note: The local Docker instance runs on port `3307` to avoid locking conflicts with native `3306` services on the host.*

### 2. Seeding the Core Local Database
All raw text data has been organized neatly inside `/data/raw/` and `/data/csv/`. 
Because MySQL 8.0 enforces strict file-reading constraints via `LOAD DATA LOCAL INFILE`, our seeder relies entirely on a native Python CSV loop to ensure complete local capability.
```bash
python seed_local_db_csv2.py
```
*This injects roughly 200,000+ relational entries into your local database based exactly on `main.sql` definitions.*

### 3. Generating the Mapping / Bridge Table
Once the database is populated, launch the bridge generator to build the custom `FDALabel_Product_Map` mapping table. This allows the backend `jupyter` queries to evaluate data natively without crashing the kernel.
```bash
# Build map on local Docker instance
python build_mapping_bridge.py --env local

# Or, sync the map on the Cloud environment (If Aiven quota permissions allow)
python build_mapping_bridge.py --env cloud
```

### 4. Running the Jupyter Analysis
Once the Bridge is constructed, simply load the finalized Jupyter Notebook:
`fda_analysis_notebook.ipynb`

This notebook interacts elegantly via `%sql` magic, natively visualizing data properties natively connecting:
`Products -> FDALabel_Product_Map -> FDALabel`

## Data Provenance
*   **dafdata20260211**: Core DrugsFDA tables (Products, Submissions, MarketingStatus, etc.)
*   **activeingredients20260219**: Pharmacologic attributes and ingredient classes.

## Data Inventory & Table Status (Cloud)
The following is the live row-count breakdown as of the final modernization sync on the Aiven environment:

| Table | Cloud Row Count |
| :--- | :--- |
| ActionTypes_Lookup | 59 |
| ApplicationDocs | 79,119 |
| Applications | 28,842 |
| ApplicationsDocsType_Lookup | 62 |
| FDALabel | 50,998 |
| FDALabel_Product_Map | 3,390,000 |
| Join_Submission_ActionType | 200,013 |
| MarketingStatus | 50,704 |
| MarketingStatus_Lookup | 5 |
| Products | 50,704 |
| SubmissionClass_Lookup | 28 |
| SubmissionPropertyType | 145,117 |
| Submissions | 185,580 |
| TE | 25,610 |

*Note: The `FDALabel_Product_Map` is a junction table representing nearly 4 million many-to-many relationship mappings between drug products and their respective active ingredients.*

## Conclusion

This project was as much a data engineering challenge as it was a SQL analysis. The most important lesson we took away is that the quality of your analytical output is bounded by the quality of your data pipeline. Two datasets, no shared key, and no obvious path to connecting them. The regex bridge was not something we anticipated needing when we started; it emerged as a requirement once we understood the actual shape of the data.

From the SQL side, the most valuable technical takeaway was understanding when standard aggregation breaks down and a window function becomes necessary. Queries like Q17 and Q18 are not just syntactically different from a GROUP BY approach, as they answer questions that a GROUP BY approach structurally cannot answer. Ranking sponsors within independent application type categories, or computing a running cumulative total while preserving the per-year row, requires the engine to operate across a defined window of rows rather than collapsing them. That distinction between aggregation and windowing was the clearest conceptual growth across the project.

If we were to extend this project, some improvements would be sponsor name normalization to resolve duplicates like Genentech versus Genentech Inc, a false positive audit on the bridge table to validate match precision rather than just coverage, and NDC code matching as a supplementary join path to recover some of the 8.8% of unmatched records. Each of those would meaningfully improve the analytical integrity of the cross-dataset queries.

## Author

Maintained by [Thomas Powell](https://thomaspowell.dev/) — artificial intelligence engineer at SAS. [Thomas Powell — Artificial Intelligence Engineer on LinkedIn](https://www.linkedin.com/in/twpow/) · [Writing](https://thomaspowell.dev/writing/) · [Project appendix](https://thomaspowell.dev/projects/#health-data-systems)
