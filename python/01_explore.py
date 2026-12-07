import pandas as pd

df = pd.read_csv('../data_raw/DataCoSupplyChainDataset.csv', encoding='latin-1')
print(df.shape)
print(df.isna().sum())
print(df['Category Name'].value_counts())
print(df['Delivery Status'].value_counts())