import pymysql
import re
import argparse

def normalize(name):
    if not name: return ""
    name = name.lower()
    name = re.sub(r'[;,]', ' ', name)
    name = re.sub(r'\b\d+(mg|mcg|g|ml)\b', '', name)
    words = sorted(list(set(name.split())))
    return " ".join(words)

def main():
    parser = argparse.ArgumentParser(description='Build the FDA Label mapping bridge table.')
    parser.add_argument('--env', choices=['local', 'cloud'], default='local', help='Target database environment')
    args = parser.parse_args()

    if args.env == 'local':
        DB_HOST = "127.0.0.1"
        DB_PORT = 3307
        DB_USER = "root"
        DB_PASSWORD = "localpassword"
    else:
        DB_HOST = "mysql-70d20bf-charlotte-8742.b.aivencloud.com"
        DB_PORT = 26335
        DB_USER = "avnadmin"
        DB_PASSWORD = "AVNS_Wd5eBrZ7103Hu7Pwi4L"

    print(f"Connecting to {args.env.upper()} database...")
    conn = pymysql.connect(host=DB_HOST, port=DB_PORT, user=DB_USER, password=DB_PASSWORD, database="defaultdb", autocommit=True)
    cur = conn.cursor()

    # 1. Ensure table exists
    cur.execute("""
    CREATE TABLE IF NOT EXISTS FDALabel_Product_Map (
        ApplNo VARCHAR(10) NOT NULL,
        ProductNo VARCHAR(10) NOT NULL,
        FDALabel_id INT NOT NULL,
        PRIMARY KEY (ApplNo, ProductNo, FDALabel_id),
        CONSTRAINT fk_fpm_products FOREIGN KEY (ApplNo, ProductNo) REFERENCES Products (ApplNo, ProductNo) ON DELETE CASCADE,
        CONSTRAINT fk_fpm_fdalabel FOREIGN KEY (FDALabel_id) REFERENCES FDALabel (id) ON DELETE CASCADE
    )
    """)
    cur.execute("TRUNCATE TABLE FDALabel_Product_Map")

    print("Fetching Products...")
    cur.execute("SELECT ApplNo, ProductNo, ActiveIngredient FROM Products WHERE ActiveIngredient IS NOT NULL AND ActiveIngredient != ''")
    products = cur.fetchall()

    print("Fetching FDALabels...")
    cur.execute("SELECT id, Application_Numbers, Active_Ingredients, Generic_Proper_Names FROM FDALabel")
    fdalabels = cur.fetchall()

    print("Computing fuzzy relations...")
    # Pre-compute FDALabel mappings for performance
    fda_app_map = {}
    fda_norm_names = {}

    for row in fdalabels:
        fda_id, apps, ai, gen = row
        if apps:
            for match in re.findall(r'\d{6}', apps):
                if match not in fda_app_map: fda_app_map[match] = []
                fda_app_map[match].append(fda_id)
        
        # Norm names map
        if ai:
            n_ai = normalize(ai)
            if n_ai not in fda_norm_names: fda_norm_names[n_ai] = []
            fda_norm_names[n_ai].append(fda_id)
        if gen:
            n_gen = normalize(gen)
            if n_gen not in fda_norm_names: fda_norm_names[n_gen] = []
            fda_norm_names[n_gen].append(fda_id)

    insert_rows = set()
    for p_app, p_prod, p_ai in products:
        mapped_ids = set()
        
        # 1. Try Application Number Mapping
        if p_app in fda_app_map:
            mapped_ids.update(fda_app_map[p_app])
            
        # 2. Try Fuzzy Name Mapping (if string is valid)
        p_norm = normalize(p_ai)
        if p_norm in fda_norm_names:
            mapped_ids.update(fda_norm_names[p_norm])
            
        for fda_id in mapped_ids:
            insert_rows.add((p_app, p_prod, fda_id))

    print(f"Generated {len(insert_rows)} relational mappings. Inserting...")
    # Insert in chunks to avoid max_allowed_packet issues
    insert_list = list(insert_rows)
    chunk_size = 10000
    for i in range(0, len(insert_list), chunk_size):
        chunk = insert_list[i:i+chunk_size]
        cur.executemany("INSERT IGNORE INTO FDALabel_Product_Map (ApplNo, ProductNo, FDALabel_id) VALUES (%s, %s, %s)", chunk)

    cur.execute("SELECT COUNT(*) FROM FDALabel_Product_Map")
    final_count = cur.fetchone()[0]
    print(f"Successfully inserted {final_count} map records to {args.env.upper()} database.")

    cur.close()
    conn.close()

if __name__ == "__main__":
    main()
