# collect_sector_fixed.py
import pandas as pd
import requests
import json
from io import StringIO

def collect_krx_by_market(market_type, market_name):
    """시장별로 따로 수집"""
    
    print(f"\n{market_name} 종목 수집 중...")
    
    url = 'http://kind.krx.co.kr/corpgeneral/corpList.do'
    
    params = {
        'method': 'download',
        'marketType': market_type
    }
    
    headers = {
        'User-Agent': 'Mozilla/5.0'
    }
    
    try:
        response = requests.get(url, params=params, headers=headers)
        
        # StringIO로 감싸기 (Warning 해결)
        dfs = pd.read_html(StringIO(response.text), encoding='cp949')
        df = dfs[0]
        
        print(f"  {market_name}: {len(df)}개 종목")
        
        return df
        
    except Exception as e:
        print(f"  오류: {e}")
        return None

def collect_all_sectors():
    """전체 시장 업종 정보 수집"""
    
    print("=" * 50)
    print("KRX 전체 종목 업종 정보 수집")
    print("=" * 50)
    
    all_dfs = []
    
    # KOSPI (코스피)
    df_kospi = collect_krx_by_market('stockMkt', 'KOSPI')
    if df_kospi is not None:
        df_kospi['시장구분'] = 'KOSPI'
        all_dfs.append(df_kospi)
    
    # KOSDAQ (코스닥)
    df_kosdaq = collect_krx_by_market('kosdaqMkt', 'KOSDAQ')
    if df_kosdaq is not None:
        df_kosdaq['시장구분'] = 'KOSDAQ'
        all_dfs.append(df_kosdaq)
    
    # KONEX (코넥스)
    df_konex = collect_krx_by_market('konexMkt', 'KONEX')
    if df_konex is not None:
        df_konex['시장구분'] = 'KONEX'
        all_dfs.append(df_konex)
    
    # 합치기
    if not all_dfs:
        print("\n오류: 데이터 수집 실패!")
        return None
    
    df_all = pd.concat(all_dfs, ignore_index=True)
    
    print(f"\n총 {len(df_all)}개 종목 수집 완료!")
    print(f"컬럼: {df_all.columns.tolist()}")
    
    # 딕셔너리로 변환
    sector_dict = {}
    
    for _, row in df_all.iterrows():
        ticker = str(row['종목코드']).zfill(6)
        
        sector_dict[ticker] = {
            'name': row['회사명'],
            'market': row['시장구분'],
            'sector': row.get('업종', '기타'),
            'industry': row.get('업종', '기타')
        }
    
    # JSON 저장
    with open('sector_data.json', 'w', encoding='utf-8') as f:
        json.dump(sector_dict, f, ensure_ascii=False, indent=2)
    
    print(f"\nsector_data.json 저장 완료!")
    print(f"파일 크기: {len(json.dumps(sector_dict)) / 1024:.1f} KB")
    
    # 시장별 통계
    print("\n=== 시장별 종목 수 ===")
    market_counts = df_all['시장구분'].value_counts()
    print(market_counts)
    
    # 업종별 통계
    print("\n=== 업종별 종목 수 (상위 20개) ===")
    sector_counts = df_all['업종'].value_counts()
    print(sector_counts.head(20))
    
    # 삼성전자 확인
    print("\n=== 삼성전자(005930) 정보 ===")
    samsung_info = sector_dict.get('005930')
    if samsung_info:
        print(json.dumps(samsung_info, indent=2, ensure_ascii=False))
    else:
        print("삼성전자 정보 없음!")
    
    # SK하이닉스 확인
    print("\n=== SK하이닉스(000660) 정보 ===")
    sk_info = sector_dict.get('000660')
    if sk_info:
        print(json.dumps(sk_info, indent=2, ensure_ascii=False))
    
    return sector_dict

if __name__ == "__main__":
    sector_dict = collect_all_sectors()