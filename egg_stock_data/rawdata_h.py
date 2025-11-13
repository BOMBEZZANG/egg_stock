import pandas as pd
from pykrx import stock
from datetime import datetime, timedelta
import json

def collect_all_market_data():
    """전체 종목의 12개월 데이터 수집 및 JSON 저장"""
    
    # 날짜 설정
    end_date = datetime.now()
    start_date = end_date - timedelta(days=365)
    
    start_str = start_date.strftime('%Y%m%d')
    end_str = end_date.strftime('%Y%m%d')
    
    # 전체 종목 리스트
    kospi_tickers = stock.get_market_ticker_list(market='KOSPI')
    kosdaq_tickers = stock.get_market_ticker_list(market='KOSDAQ')
    all_tickers = kospi_tickers + kosdaq_tickers
    
    print(f"총 {len(all_tickers)}개 종목 데이터 수집 시작...")
    
    all_data = {}
    failed_tickers = []
    
    for i, ticker in enumerate(all_tickers):
        try:
            # 종목명 가져오기
            name = stock.get_market_ticker_name(ticker)
            
            # OHLCV 데이터 가져오기
            df = stock.get_market_ohlcv(start_str, end_str, ticker)
            
            if len(df) > 0:
                # DataFrame을 JSON 저장 가능한 형태로 변환
                all_data[ticker] = {
                    'name': name,
                    'data': df.reset_index().to_dict('records')  # 날짜를 컬럼으로 변환
                }
                
                # 진행상황 출력
                if (i + 1) % 100 == 0:
                    print(f"진행: {i + 1}/{len(all_tickers)} 완료")
            
        except Exception as e:
            print(f"실패: {ticker} - {e}")
            failed_tickers.append(ticker)
            continue
    
    print(f"\n수집 완료!")
    print(f"성공: {len(all_data)}개")
    print(f"실패: {len(failed_tickers)}개")
    
    # JSON 파일로 저장
    with open('market_data.json', 'w', encoding='utf-8') as f:
        json.dump(all_data, f, ensure_ascii=False, indent=2, default=str)
    
    print(f"JSON 파일 저장 완료: market_data.json")
    
    return all_data

# 실행
market_data = collect_all_market_data()