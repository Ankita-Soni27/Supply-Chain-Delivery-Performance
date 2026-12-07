# Supply Chain Delivery Performance Project

## What this is
An end-to-end analysis of order delivery performance, built as a portfolio project for a BI Analyst role. Data: the DataCo Smart Supply Chain dataset from Kaggle, apparel categories only.

Data: https://www.kaggle.com/datasets/ahmadyasser7/dataco-smart-supply-chain-for-big-data-analysis

## Screenshots
![Dashboard overview](docs/screenshots/dashboard_overview.jpg)
![Vendor and shipping](docs/screenshots/dashboard_vendor_shipping.jpg)
![Data quality](docs/screenshots/dashboard_data_quality.jpg)
![Excel checks](docs/screenshots/excel_checks.jpg)
![Pipeline](docs/screenshots/pipeline_diagram.drawio.png)

## Live app
\https://order-data-checkergit-cxrepzwpcpgoe3q32szccj.streamlit.app/

## What is real and what is simulated
- Real: the order data from DataCo (a sporting goods retailer, used here as a proxy for apparel).
- Simulated: the vendor table (made-up vendors assigned to products at random).

## Tools used
Python (pandas) for cleaning and modelling, MySQL for SQL, Excel for checks, Power BI for the dashboard, Streamlit for the data checker.

## How to run it
1. Put DataCoSupplyChainDataset.csv in the data_raw folder.
2. In the python folder run: python 02_etl.py, then python 03_model.py, then python 04_load.py
3. Run the queries in sql/queries.sql in MySQL Workbench.
4. Open powerbi/supply_chain_dashboard.pbix in Power BI Desktop.

## Key findings

Finding 1:
Most apparel items arrive late. What I saw: only 43.0% of shipped items arrived on time or early, so 57.0% were late, and late items were about 1.6 days late on average. Why it matters: a late rate this high would be a serious problem for a real retailer. What I would suggest: make on-time % the headline KPI, track it monthly and set a target.


Finding 2:
Shipping mode explains most of the lateness. What I saw: 100% of First Class items were late (3,626 items) and 79.2% of Second Class items; Standard Class was best at 39.4% late, and Same Day was 47.9%. Second Class late items were the worst, about 2.5 days late on average. Why it matters: the faster, more expensive modes are the least reliable because their promised times are too short. First Class promises 1 day but always takes 2. What I would suggest: reset the promised days for First Class and Second Class (for example 2 and 4 days instead of 1 and 2), or review the carriers used for those modes.


Finding 3:
The problem looks the same in every category and region. What I saw: late % by product category only ranges from 53.4% (Golf Apparel) to 58.4% (Girls’ Apparel), and by region from 51.8% (Canada) to 63.2% (Southern Africa, but that is only 144 items). Why it matters: it points to a company-wide delivery promise problem, not one weak category or region. What I would suggest: fix the shipping mode promises first, before looking at individual categories or regions.

Finding 4: 
The problem is steady, not a short spike. What I saw: monthly on-time % stays in a narrow band, between 37.9% (June 2016) and 47.5% (January 2017), across 37 months. Why it matters: it will not fix itself, and it is not caused by one bad month. What I would suggest: repeat the monthly check after the shipping promises are changed, to see if the band moves up.


## Limitations

• The vendor layer is simulated. With only 11 apparel products, just 6 vendors have orders, and Vendor A carries about 88% of the shipped items, so do not draw conclusions about individual vendors.
• The data comes from a sporting goods retailer, used here as a proxy for apparel.
• The overall late rate of 57% is far higher than a real supply chain would tolerate, which suggests the data is synthetic.


