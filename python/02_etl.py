import pandas as pd

# EXTRACT
df = pd.read_csv('../data_raw/DataCoSupplyChainDataset.csv', encoding='latin-1')

# TRANSFORM: drop private or empty columns
df = df.drop(columns=['Customer Email', 'Customer Password', 'Customer Fname',
                      'Customer Lname', 'Customer Street', 'Product Description',
                      'Product Image', 'Order Zipcode'])

# tidy column names
df.columns = (df.columns.str.strip().str.lower().str.replace(' ', '_')
              .str.replace('(', '', regex=False).str.replace(')', '', regex=False))

# real dates and the two core fields
df['order_date'] = pd.to_datetime(df['order_date_dateorders'])
df['shipping_date'] = pd.to_datetime(df['shipping_date_dateorders'])
df['delay_days'] = df['days_for_shipping_real'] - df['days_for_shipment_scheduled']
df['is_late'] = (df['delay_days'] > 0).astype(int)

# VALIDATE: every rule marks bad rows with a reason
rules = {
    'shipping before order date': df['shipping_date'] < df['order_date'],
    'duplicate order item': df.duplicated(subset=['order_item_id'], keep='first'),
    'quantity not positive': df['order_item_quantity'] <= 0,
    'missing category': df['category_name'].isna(),
}
bad = pd.DataFrame()
for reason, mask in rules.items():
    part = df[mask].copy()
    part['reject_reason'] = reason
    bad = pd.concat([bad, part])
bad.to_csv('../data_clean/rejected_rows.csv', index=False)
df = df.drop(index=bad.index.unique())

# apparel-type categories only (this also catches Golf Apparel; decide if you keep it)
apparel = df[df['category_name'].str.contains('Apparel|Clothing', na=False)]

# LOAD
df.to_csv('../data_clean/orders_all_clean.csv', index=False)
apparel.to_csv('../data_clean/orders_apparel_clean.csv', index=False)
print('clean:', len(df), 'apparel:', len(apparel), 'rejected:', len(bad))