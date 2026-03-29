"""
Seeds the local docker database using Python's csv module.
Avoids LOAD DATA LOCAL INFILE which is restricted by MySQL 8.0 security configurations.
"""
import pymysql
import csv

DB_HOST = "127.0.0.1"
DB_PORT = 3307
DB_USER = "root"
DB_PASSWORD = "localpassword"
DB_NAME = "defaultdb"

def get_conn():
    return pymysql.connect(
        host=DB_HOST, port=DB_PORT, user=DB_USER, password=DB_PASSWORD,
        database=DB_NAME, autocommit=True
    )

def main():
    print("Connecting to local Docker Database...")
    conn = get_conn()
    cur = conn.cursor()
    
    cur.execute("SET SESSION sql_mode = '';")
    cur.execute("SET SESSION foreign_key_checks = 0;")

    def load_lookup(file_path, table_name, expected_len):
        cur.execute(f"TRUNCATE TABLE {table_name}")
        with open(file_path, 'r', encoding='utf-8-sig', errors='replace') as f:
            reader = csv.reader(f)
            next(reader, None)
            rows = []
            for row in reader:
                if not row: continue
                # Pad or truncate row to exactly expected_len
                r = list(row)
                if len(r) < expected_len:
                    r.extend([None] * (expected_len - len(r)))
                else:
                    r = r[:expected_len]
                rows.append(tuple(r))
                
            if rows:
                placeholders = ",".join(["%s"] * expected_len)
                cur.executemany(f"INSERT IGNORE INTO {table_name} VALUES ({placeholders})", rows)

    print("Loading Lookups...")
    load_lookup("data/csv/MarketingStatus_Lookup.csv", "MarketingStatus_Lookup", 2)
    load_lookup("data/csv/SubmissionClass_Lookup.csv", "SubmissionClass_Lookup", 3)
    load_lookup("data/csv/ActionTypes_Lookup.csv", "ActionTypes_Lookup", 4)
    load_lookup("data/csv/ApplicationsDocsType_Lookup.csv", "ApplicationsDocsType_Lookup", 2)

    print("Loading Application Docs...")
    cur.execute("TRUNCATE TABLE ApplicationDocs")
    with open("data/csv/ApplicationDocs.csv", 'r', encoding='utf-8-sig', errors='replace') as f:
        reader = csv.reader(f)
        next(reader, None)
        rows = []
        for row in reader:
            if not row: continue
            r = list(row)
            # Schema expects 8 columns according to ApplicationDocs
            if len(r) < 8:
                r.extend([None] * (8 - len(r)))
            
            id_val = int(r[0]) if r[0] and r[0].isdigit() else None
            type_id = int(r[1]) if r[1] and r[1].isdigit() else None
            sub_no = int(r[4]) if r[4] and r[4].isdigit() else 0
            date_val = None if not r[7] or not str(r[7]).strip() else str(r[7]).strip()
            
            rows.append((id_val, type_id, r[2], r[3], sub_no, r[5], r[6], date_val))
            
        if rows:
            cur.executemany("INSERT IGNORE INTO ApplicationDocs (ApplicationDocsID, ApplicationDocsTypeID, ApplNo, SubmissionType, SubmissionNo, ApplicationDocsTitle, ApplicationDocsURL, ApplicationDocsDate) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)", rows)

    print("Loading Join_Submission_ActionType...")
    cur.execute("TRUNCATE TABLE Join_Submission_ActionType")
    with open("data/csv/Join_Submission_ActionTypes_Lookup.csv", 'r', encoding='utf-8-sig', errors='replace') as f:
        reader = csv.reader(f)
        next(reader, None)
        rows = []
        for row in reader:
            if not row or len(row) < 5: continue
            # Based on the schema definition in main.sql logic:
            # SubmissionType, j_submissionActionTypeID, ApplNo, SubmissionNo, ActionTypes_LookupID
            try:
                rows.append((
                    int(row[1]) if row[1].isdigit() else None, # j_submissionActionTypeID
                    row[2], # ApplNo
                    row[0], # SubmissionType
                    int(row[3]) if row[3].isdigit() else 0, # SubmissionNo
                    int(row[4]) if row[4].isdigit() else None # ActionTypes_LookupID
                ))
            except:
                pass
        if rows:
            cur.executemany("INSERT IGNORE INTO Join_Submission_ActionType (j_submissionActionTypeID, ApplNo, SubmissionType, SubmissionNo, ActionTypes_LookupID) VALUES (%s, %s, %s, %s, %s)", rows)

    print("Loading SubmissionPropertyType...")
    cur.execute("TRUNCATE TABLE SubmissionPropertyType")
    cur.execute("ALTER TABLE SubmissionPropertyType AUTO_INCREMENT = 1;")
    with open("data/csv/SubmissionPropertyType.csv", 'r', encoding='utf-8-sig', errors='replace') as f:
        reader = csv.reader(f)
        next(reader, None)
        rows = []
        for row in reader:
            if not row or len(row) < 4: continue
            sub_no = int(row[2]) if row[2].isdigit() else 0
            rows.append((row[0], row[1], sub_no, row[3]))
        if rows:
            # Insert 4 columns, letting auto increment handle ID
            cur.executemany("INSERT IGNORE INTO SubmissionPropertyType (ApplNo, SubmissionType, SubmissionNo, SubmissionPropertyTypeCode) VALUES (%s, %s, %s, %s)", rows)

    print("Loading FDALabel (Active Ingredients)...")
    cur.execute("TRUNCATE TABLE FDALabel")
    with open('data/raw/activeingredients20260219/fdalabel-query-378064.csv', 'r', encoding='utf-8-sig', errors='replace') as f:
        reader = csv.reader(f)
        next(reader, None)
        rows = []
        for row in reader:
            if not row: continue
            r = list(row)
            if len(r) < 24:
                r.extend([None] * (24 - len(r)))
            else:
                r = r[:24]
            # ID is autoincrement
            rows.append(tuple(r))
        if rows:
            placeholders = ",".join(["%s"] * 24)
            # id is autoincrement, we skip it
            cur.executemany(f"INSERT IGNORE INTO FDALabel (Labeling_Type, Dosage_Form, Route_of_Administration, Marketing_Category, Application_Numbers, Trade_Name, Generic_Proper_Names, SPL_Effective_Date, Pharmacologic_Classes, Initial_US_Approval, Company, Marketing_Dates, NDCs, Active_Ingredient_UNIIs, Active_Ingredients, Active_Moiety_Names, Active_Moiety_UNIIs, FDALabel_Link, DailyMed_SPL_Link, DailyMed_PDF_Link, SET_ID, Query_Link, Result_Link, Export_Date) VALUES ({placeholders})", rows)
    
    cur.execute("SET SESSION foreign_key_checks = 1;")

    cur.execute("SHOW TABLES")
    tables = [r[0] for r in cur.fetchall()]
    print("\nLocal Load Successful. DB Counts:")
    for t in tables:
        cur.execute(f"SELECT COUNT(*) FROM `{t}`")
        print(f"  {t:<30}: {cur.fetchone()[0]} rows")
        
    cur.close()
    conn.close()

if __name__ == "__main__":
    main()
