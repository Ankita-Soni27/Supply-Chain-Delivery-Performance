import streamlit as st
import pandas as pd

st.title('Order Data Checker')
file = st.file_uploader('Upload a CSV file', type='csv')

if file:
    df = pd.read_csv(file, encoding='latin-1')
    st.write('Rows:', len(df), '| Columns:', df.shape[1])
    st.write('Duplicate rows:', int(df.duplicated().sum()))
    missing = df.isna().sum()
    st.subheader('Columns with missing values')
    st.dataframe(missing[missing > 0])
    if 'order date (DateOrders)' in df.columns  and 'shipping date (DateOrders)' in df.columns:
            ship = pd.to_datetime(df['shipping date (DateOrders)'])
            order = pd.to_datetime(df['order date (DateOrders)'])
            st.write('Rows where shipping date is before order date:', int((ship < order).sum()))