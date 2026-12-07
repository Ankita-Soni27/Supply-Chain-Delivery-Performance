import pandas as pd
import numpy as np

rng = np.random.default_rng(42)
df = pd.read_csv('../data_clean/orders_apparel_clean.csv',
                 parse_dates=['order_date', 'shipping_date'])

# 1. Simulated vendors
dim_vendor = pd.DataFrame({
    'vendor_id': range(1, 9),
    'vendor_name': ['Vendor ' + c for c in 'ABCDEFGH'],
    'country': ['India', 'India', 'Sri Lanka', 'Bangladesh',
                'Vietnam', 'China', 'China', 'Indonesia'],
    'is_simulated': 1})
products = df['product_card_id'].unique()
vmap = pd.DataFrame({'product_card_id': products,
                     'vendor_id': rng.integers(1, 9, size=len(products))})
df = df.merge(vmap, on='product_card_id', how='left')

# 2. Dimensions
dates = pd.DataFrame({'date': pd.date_range(df['order_date'].min().normalize(),
                                            df['order_date'].max().normalize())})
dates['date_key'] = dates['date'].dt.strftime('%Y%m%d').astype(int)
dates['year'] = dates['date'].dt.year
dates['month'] = dates['date'].dt.month
dates['month_label'] = dates['date'].dt.strftime('%Y-%m')
dates['weekday'] = dates['date'].dt.day_name()

dim_product = (df[['product_card_id', 'product_name', 'category_name', 'product_price']]
               .drop_duplicates('product_card_id'))
dim_ship = pd.DataFrame({'shipping_mode': df['shipping_mode'].unique()})
dim_ship['shipping_mode_id'] = range(1, len(dim_ship) + 1)
geo_cols = ['order_region', 'order_country', 'market']
dim_geo = df[geo_cols].drop_duplicates().reset_index(drop=True)
dim_geo['region_id'] = dim_geo.index + 1

# 3. Fact table
df['order_date_key'] = df['order_date'].dt.strftime('%Y%m%d').astype(int)
df = df.merge(dim_ship, on='shipping_mode').merge(dim_geo, on=geo_cols)
fact = df[['order_item_id', 'order_id', 'order_date_key', 'product_card_id',
           'vendor_id', 'shipping_mode_id', 'region_id', 'order_item_quantity',
           'sales', 'days_for_shipment_scheduled', 'days_for_shipping_real',
           'delay_days', 'is_late', 'delivery_status']]

tables = {'fact_order_items': fact, 'dim_vendor': dim_vendor, 'dim_date': dates,
          'dim_product': dim_product, 'dim_shipping_mode': dim_ship,
          'dim_geography': dim_geo}
for name, table in tables.items():
    table.to_csv(f'../data_clean/{name}.csv', index=False)