import pandas as pd
import streamlit as st
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

st.set_page_config(page_title="E-Commerce Analytics", layout="wide")
st.title("E-Commerce Sales & Customer Analytics")

password = st.sidebar.text_input("MySQL password", type="password")
if not password:
    st.info("Enter your MySQL password in the sidebar.")
    st.stop()

engine = create_engine(URL.create("mysql+pymysql", username="sa", password=password,
                                  host="localhost", database="ecommerce_analytics"))

def q(sql):
    with engine.connect() as con:
        df = pd.read_sql(sql, con)
    return df

k = q("SELECT SUM(order_value) rev, COUNT(*) orders, AVG(order_value) aov, "
      "AVG(review_score) score FROM v_sales").iloc[0]
a, b, c, d = st.columns(4)
a.metric("Revenue (R$)", f"{float(k.rev):,.0f}")
b.metric("Delivered orders", f"{int(k.orders):,}")
c.metric("Avg order value (R$)", f"{float(k.aov):,.2f}")
d.metric("Avg review score", f"{float(k.score):.2f}")

m = q("SELECT order_month, revenue FROM v_monthly_revenue ORDER BY order_month")
m["revenue"] = m["revenue"].astype(float)
st.subheader("Monthly revenue")
st.line_chart(m, x="order_month", y="revenue")

left, right = st.columns(2)
cat = q("SELECT category, revenue FROM v_category_revenue ORDER BY revenue DESC LIMIT 10")
cat["revenue"] = cat["revenue"].astype(float)
left.subheader("Top 10 categories")
left.bar_chart(cat, x="category", y="revenue", horizontal=True)

late = q("SELECT IF(DATE(delivered_at) > DATE(estimated_at), 'late', 'on time') AS status, "
         "AVG(review_score) AS score FROM v_sales WHERE delivered_at IS NOT NULL GROUP BY status")
late["score"] = late["score"].astype(float)
right.subheader("Review score by delivery")
right.bar_chart(late, x="status", y="score")

st.subheader("Top 10 customers")
st.dataframe(q("SELECT customer_unique_id, SUM(order_value) AS spent FROM v_sales "
               "GROUP BY customer_unique_id ORDER BY spent DESC LIMIT 10"), hide_index=True)
