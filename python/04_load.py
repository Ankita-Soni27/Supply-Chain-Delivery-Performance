import pandas as pd
from sqlalchemy import create_engine

engine = create_engine('mysql+pymysql://root:YOUR_PASSWORD@localhost/supply_chain')

for name in ['fact_order_items', 'dim_product', 'dim_vendor',
             'dim_date', 'dim_geography', 'dim_shipping_mode']:
    pd.read_csv(f'../data_clean/{name}.csv').to_sql(name, engine, if_exists='replace', index=False)