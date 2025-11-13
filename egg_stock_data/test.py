import FinanceDataReader as fdr
import pandas as pd

# 실제 데이터 구조 확인
df_kospi = fdr.StockListing('KOSPI')

print("=== KOSPI 데이터 샘플 ===")
print(df_kospi.head(10))

print("\n=== 컬럼 목록 ===")
print(df_kospi.columns.tolist())

print("\n=== 각 컬럼의 샘플 데이터 ===")
for col in df_kospi.columns:
    print(f"\n{col}:")
    print(df_kospi[col].head(3).tolist())

# 삼성전자 데이터 확인
samsung = df_kospi[df_kospi['Code'] == '005930']
print("\n=== 삼성전자 전체 정보 ===")
print(samsung.to_dict('records'))