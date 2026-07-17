import sqlite3

try:
    conn = sqlite3.connect('backend/lingua_bridge.db')
    cursor = conn.cursor()
    cursor.execute("PRAGMA table_info(history)")
    columns = cursor.fetchall()
    print("History table columns:")
    for col in columns:
        print(f"  {col[1]} ({col[2]})")
    
    cursor.execute("PRAGMA table_info(documents)")
    columns = cursor.fetchall()
    print("\nDocuments table columns:")
    for col in columns:
        print(f"  {col[1]} ({col[2]})")
    conn.close()
except Exception as e:
    print(f"Error: {e}")
