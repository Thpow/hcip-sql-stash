import pymysql

DB_HOST = "mysql-70d20bf-charlotte-8742.b.aivencloud.com"
DB_PORT = 26335
DB_USER = "avnadmin"
DB_PASSWORD = "AVNS_Wd5eBrZ7103Hu7Pwi4L"
DB_NAME = "staging_db"
SSL_CA = "ca.pem"

tables = [
    "stg_applications", 
    "stg_products", 
    "stg_te", 
    "stg_marketing_status", 
    "stg_marketing_status_lookup", 
    "stg_application_docs", 
    "stg_submissions", 
    "stg_submission_property_type", 
    "stg_submission_class_lookup", 
    "stg_action_types_lookup", 
    "stg_application_docs_type_lookup", 
    "stg_join_submission_actiontype", 
    "stg_fdalabel"
]

def main():
    print("Connecting to Aiven MySQL to verify row counts in staging_db...")
    try:
        conn = pymysql.connect(
            host=DB_HOST, 
            port=DB_PORT, 
            user=DB_USER, 
            password=DB_PASSWORD, 
            database=DB_NAME, 
            ssl={'ca': SSL_CA}
        )
        with conn.cursor() as cursor:
            for table in tables:
                try:
                    cursor.execute(f"SELECT COUNT(*) FROM {table}")
                    count = cursor.fetchone()[0]
                    print(f"[OK] {table.ljust(35)} : {count:,} rows")
                except Exception as e:
                    print(f"[ERROR] {table.ljust(32)} : {e}")
        conn.close()
        print("\nVerification complete!")
    except Exception as e:
        print(f"Connection failed: {e}")

if __name__ == "__main__":
    main()
