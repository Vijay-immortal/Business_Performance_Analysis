# Business Performance Analysis Using SQL, Python, Excel, and Power BI

## 📊 Project Overview
This project replicates a real-world analytics workflow implemented during my internship at **Inlighn Tech**. The objective was to build a fully functional KPI-based business performance reporting system using a complete data stack — SQL, Python, Excel, and Power BI.

## 🚀 Objective
Analyze and visualize company performance across three major dimensions:
- Sales KPIs (Revenue, Profit, Margins)
- Purchase KPIs (Vendor Performance, Cost Efficiency)
- Inventory KPIs (Turnover, Stock Holding Days)

## 🧠 Tools & Technologies
- **SQL (MySQL)** — Data storage, joins, and KPI aggregation views
- **Python** — ETL scripting and automation (data loading and exporting)
- **Excel** — KPI validation and intermediate report
- **Power BI** — Visualization, storytelling, and insights generation

## ⚙️ Workflow
1. Imported raw data (CSV) into MySQL using Python.
2. Created SQL views for KPI computation (sales, purchases, inventory).
3. Extracted KPI tables to Excel using Python.
4. Imported data into Power BI for modeling and visualization.
5. Linked datasets using ProductKey (Brand + Description + Size).
6. Designed an interactive Power BI dashboard with insights and slicers.

## 📈 Key KPIs
- Total Sales
- Total Profit
- Profit Margin (%)
- Average Order Value
- Total Purchase Cost
- Average Purchase Price
- Vendor Fulfillment Rate
- Average Payment Delay
- Average Inventory Value
- Inventory Turnover Ratio
- Stock Holding Days

## 💡 Key Insights
- Certain product lines drive consistently higher profit margins.
- Vendors with faster payment clearance correlate with better supply performance.
- Inventory optimization reduced stock holding duration by improving turnover rates.
- Sales peaks align with seasonal demand cycles.
- Strong link observed between pricing strategy and overall profitability.

## 🗂 Repository Structure
```
📁 Business_Performance_Analysis/
│
├── 📂 data/
│   ├── sales.csv
│   ├── purchases.csv
│   ├── begin_inventory.csv
│   ├── end_inventory.csv
│   ├── purchase_prices.csv
│   └── vendor_invoice.csv
│
├── 📂 scripts/
│   ├── send_to_sql.py
│   ├── get_kpis_from_sql.py
│
├── 📂 reports/
│   ├── Company_Performance(KPIs)_Report.xlsx
│   └── Business_Performance_Report.pbix
│
├── 📂 documentation/
│   ├── Project_Documentation_Business_Performance_Analysis.docx
│   └── README.md
│
├── requirements.txt
└── .gitignore
```

## 🧩 Outcome
A professional-grade data analysis pipeline integrating SQL, Python, Excel, and Power BI — demonstrating strong technical proficiency and business acumen in developing KPI-driven BI systems.

---
🧠 *Developed by Boyinapalli Vijay Sagar — Data Analyst | Business Intelligence | SQL | Power BI | Python*
