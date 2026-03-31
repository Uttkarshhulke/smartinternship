import mysql.connector  

def get_db_connection():
    return mysql.connector.connect(
        host="localhost",        
        user="root",             
        password="Uttkarsh_895", 
        database="internship_db" # <--- CHANGED THIS WORD
    )