import pandas as pd 
from sqlalchemy import create_engine
engine = create_engine("mysql+mysqlconnector://root:Vijay%40immortal@localhost/project")

kpi_views = ["sales_kpi_view", "purchases_kpi_view", "inventory_kpi_view"]

with pd.ExcelWriter("company_performance_report.xlsx") as writer:
    for view in kpi_views:
        df = pd.read_sql(f"select *from {view}",engine)
        df.to_excel(writer,sheet_name = view ,index = False)

print("export complete")