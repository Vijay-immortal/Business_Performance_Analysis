import pandas as pd 
from sqlalchemy import create_engine
engine = create_engine("mysql+mysqlconnector://root:Vijay%40immortal@localhost/project")

tables = {
    "sales" : "sales.csv",
    "begin_inventory" : "begin_inventory.csv",
    "end_inventory"  : "end_inventory.csv",
    "purchases"  :  "purchases.csv",
    "purchase_prices" : "purchase_prices.csv",
    "vendor_invoice"  : "vendor_invoice.csv"
}


for key,value in tables.items():
    df = pd.read_csv(value)
    df.to_sql(key , con = engine , if_exists='replace',index=False)

print("all the tables were exported to sql")

