import csv
import pymysql
import os
import time
from concurrent.futures import ThreadPoolExecutor, as_completed

# Database connection details
DB_HOST = "mysql-70d20bf-charlotte-8742.b.aivencloud.com"
DB_PORT = 26335
DB_USER = "avnadmin"
DB_PASSWORD = "AVNS_Wd5eBrZ7103Hu7Pwi4L"
DB_NAME = "staging_db" # The loading usually targets staging tables, adjust to "defaultdb" if loading target tables directly.
SSL_CA = "ca.pem"

FILE_TABLE_MAP_TXT = {
    "dafdata20260211/Applications.txt": ("stg_applications", '\t'),
    "dafdata20260211/Products.txt": ("stg_products", '\t'),
    "dafdata20260211/TE.txt": ("stg_te", '\t'),
    "dafdata20260211/MarketingStatus.txt": ("stg_marketing_status", '\t'),
    "dafdata20260211/MarketingStatus_Lookup.txt": ("stg_marketing_status_lookup", '\t'),
    "dafdata20260211/ApplicationDocs.txt": ("stg_application_docs", '\t'),
    "dafdata20260211/Submissions.txt": ("stg_submissions", '\t'),
    "dafdata20260211/SubmissionPropertyType.txt": ("stg_submission_property_type", '\t'),
    "dafdata20260211/SubmissionClass_Lookup.txt": ("stg_submission_class_lookup", '\t'),
    "dafdata20260211/ActionTypes_Lookup.txt": ("stg_action_types_lookup", '\t'),
    "dafdata20260211/ApplicationsDocsType_Lookup.txt": ("stg_application_docs_type_lookup", '\t'),
    "dafdata20260211/Join_Submission_ActionTypes_Lookup.txt": ("stg_join_submission_actiontype", '\t'),
    "activeingredients20260219/fdalabel-query-378064.csv": ("stg_fdalabel", ',')
}

CHUNK_SIZE = 2000 # Number of rows to insert in a single query
MAX_WORKERS = 10  # Number of concurrent threads

def get_connection():
    return pymysql.connect(
        host=DB_HOST,
        port=DB_PORT,
        user=DB_USER,
        password=DB_PASSWORD,
        database=DB_NAME,
        ssl={'ca': SSL_CA}
    )

def insert_chunk(table_name, columns_count, chunk):
    """Inserts a single chunk of data into the database."""
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            placeholders = ", ".join(["%s"] * columns_count)
            query = f"INSERT INTO {table_name} VALUES ({placeholders})"
            cursor.executemany(query, chunk)
        conn.commit()
    except Exception as e:
        print(f"Error inserting chunk into {table_name}: {e}")
        conn.rollback()
    finally:
        conn.close()

def create_table_if_not_exists(table_name, headers):
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            columns = []
            for h in headers:
                # Clean header name
                clean_h = "".join([c if c.isalnum() else "_" for c in h]).strip("_")
                if not clean_h:
                    clean_h = "col"
                columns.append(f"`{clean_h[:64]}` TEXT")
            create_sql = f"CREATE TABLE IF NOT EXISTS {table_name} ({', '.join(columns)});"
            cursor.execute(create_sql)
        conn.commit()
    except Exception as e:
         print(f"Error creating table {table_name}: {e}")
    finally:
        conn.close()

def load_file(file_name, table_name, delimiter):
    """Reads a file and loads it into the database using threaded chunks."""
    if not os.path.exists(file_name):
        print(f"File {file_name} not found. Skipping.")
        return

    print(f"Loading {file_name} into {table_name}...")
    start_time = time.time()
    
    chunks = []
    current_chunk = []
    columns_count = 0

    # Using cp1252 to handle Windows special characters that break utf-8
    with open(file_name, "r", encoding="cp1252", errors="replace") as f:
        reader = csv.reader(f, delimiter=delimiter)
        try:
            header = next(reader) # skip header
            columns_count = len(header)
            # For fdalabel, we might need to actually create the staging table!
            if table_name == "stg_fdalabel":
                create_table_if_not_exists(table_name, header)
                # clear it if we want to reload
                conn = get_connection()
                try:
                    with conn.cursor() as curr:
                        curr.execute(f"TRUNCATE TABLE {table_name}")
                    conn.commit()
                finally:
                    conn.close()
        except StopIteration:
            print(f"File {file_name} is empty.")
            return
            
        for row in reader:
            if len(row) < columns_count:
                 row.extend([''] * (columns_count - len(row)))
            elif len(row) > columns_count:
                 row = row[:columns_count]
                 
            current_chunk.append(tuple(row))
            if len(current_chunk) == CHUNK_SIZE:
                chunks.append(current_chunk)
                current_chunk = []
        
        if current_chunk:
            chunks.append(current_chunk)

    total_chunks = len(chunks)
    print(f"Prepared {total_chunks} chunks for {table_name} with {columns_count} columns. Starting threaded insert...")

    # Using ThreadPoolExecutor to run chunk insertions concurrently
    with ThreadPoolExecutor(max_workers=MAX_WORKERS) as executor:
        futures = {executor.submit(insert_chunk, table_name, columns_count, chunk): i for i, chunk in enumerate(chunks)}
        completed = 0
        for future in as_completed(futures):
            completed += 1
            if completed % 5 == 0 or completed == total_chunks:
                print(f"[{table_name}] Progress: {completed}/{total_chunks} chunks completed.")

    elapsed = time.time() - start_time
    print(f"Finished loading {file_name} in {elapsed:.2f} seconds.\n")

def main():
    for file_name, config in FILE_TABLE_MAP_TXT.items():
        table_name, delimiter = config
        load_file(file_name, table_name, delimiter)
        
    print("All files loaded successfully!")

if __name__ == "__main__":
    main()
