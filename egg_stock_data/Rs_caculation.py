import json
import pandas as pd
from datetime import datetime
def calculate_rs_scores(json_path):
    """market_data.json에서 RS 점수 계산 (William O'Neil 공식)"""
    
    print("JSON 파일 로딩 중...")
    with open(json_path, 'r', encoding='utf-8') as f:
        market_data = json.load(f)
    
    print(f"총 {len(market_data)}개 종목 로드 완료")
    print("RS 점수 계산 시작...\n")
    
    rs_results = []
    failed_count = 0
    
    for ticker, stock_info in market_data.items():
        try:
            name = stock_info['name']
            data = stock_info['data']
            
            # 데이터가 충분한지 확인 (최소 200일)
            if len(data) < 200:
                failed_count += 1
                continue
            
            # DataFrame으로 변환
            df = pd.DataFrame(data)
            df['날짜'] = pd.to_datetime(df['날짜'])
            df = df.sort_values('날짜')  # 날짜순 정렬
            
            # 현재가 (가장 최근)
            current_price = df['종가'].iloc[-1]
            current_date = df['날짜'].iloc[-1]
            
            # 전일 대비 등락률
            if len(df) >= 2:
                prev_price = df['종가'].iloc[-2]
                change_rate = (current_price - prev_price) / prev_price * 100
            else:
                change_rate = 0
            
            # 분기별 가격 (대략 63거래일 = 3개월)
            total_days = len(df)
            
            # 안전하게 인덱스 계산
            idx_3m = max(0, total_days - 63)
            idx_6m = max(0, total_days - 126)
            idx_9m = max(0, total_days - 189)
            idx_12m = 0
            
            price_current = current_price
            price_3m = df['종가'].iloc[idx_3m]
            price_6m = df['종가'].iloc[idx_6m]
            price_9m = df['종가'].iloc[idx_9m]
            price_12m = df['종가'].iloc[idx_12m]
            
            # ===== William O'Neil 공식: 분기별 수익률 계산 =====
            # Q4: 최근 3개월 (현재 ~ 3개월 전)
            q4_return = ((price_current - price_3m) / price_3m * 100) if price_3m > 0 else 0
            
            # Q3: 3~6개월 전
            q3_return = ((price_3m - price_6m) / price_6m * 100) if price_6m > 0 else 0
            
            # Q2: 6~9개월 전
            q2_return = ((price_6m - price_9m) / price_9m * 100) if price_9m > 0 else 0
            
            # Q1: 9~12개월 전
            q1_return = ((price_9m - price_12m) / price_12m * 100) if price_12m > 0 else 0
            
            # ===== RS RAW 계산: 가중 평균 =====
            # Q1, Q2, Q3: 각 20% 가중치
            # Q4: 40% 가중치
            rs_raw = (q1_return * 0.2) + (q2_return * 0.2) + (q3_return * 0.2) + (q4_return * 0.4)
            
            # 또는 동일한 식: q1 + q2 + q3 + (q4 * 2) 후 5로 나누기
            # rs_raw = (q1_return + q2_return + q3_return + (q4_return * 2)) / 5
            
            # 12개월 총 수익률
            total_return = ((price_current - price_12m) / price_12m * 100) if price_12m > 0 else 0
            
            rs_results.append({
                'ticker': ticker,
                'name': name,
                'price': int(current_price),
                'change_rate': round(change_rate, 2),
                'rs_raw': round(rs_raw, 2),
                'q1_return': round(q1_return, 2),
                'q2_return': round(q2_return, 2),
                'q3_return': round(q3_return, 2),
                'q4_return': round(q4_return, 2),
                'total_return_12m': round(total_return, 2),
                'data_days': total_days,
                'updated_at': current_date.strftime('%Y-%m-%d')
            })
            
        except Exception as e:
            print(f"계산 실패 {ticker} ({stock_info.get('name', 'Unknown')}): {e}")
            failed_count += 1
            continue
    
    print(f"\nRS 계산 완료!")
    print(f"성공: {len(rs_results)}개")
    print(f"실패: {failed_count}개\n")
    
    # DataFrame으로 변환하여 정렬
    df_result = pd.DataFrame(rs_results)
    
    # ===== RS RAW 기준으로 정렬 후 백분위 순위 부여 =====
    df_result = df_result.sort_values('rs_raw', ascending=False).reset_index(drop=True)
    
    # 순위 부여
    df_result['rank'] = df_result.index + 1
    
    # ===== RS 점수: 99 (highest) to 1 (lowest) =====
    total_stocks = len(df_result)
    df_result['rs_score'] = (99 - (df_result.index / total_stocks * 98)).round(0).astype(int)
    
    # 백분위 계산 (상위 몇%)
    df_result['percentile'] = ((df_result.index + 1) / total_stocks * 100).round(1)
    
    # 결과를 JSON으로 저장
    result_json = {
        'metadata': {
            'updated_at': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'total_count': len(df_result),
            'rs_90_plus': len(df_result[df_result['rs_score'] >= 90]),
            'rs_80_plus': len(df_result[df_result['rs_score'] >= 80]),
            'rs_70_plus': len(df_result[df_result['rs_score'] >= 70])
        },
        'stocks': df_result.to_dict('records')
    }
    
    # JSON 파일로 저장
    output_path = 'rs_scores.json'
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(result_json, f, ensure_ascii=False, indent=2)
    
    print(f"결과 저장 완료: {output_path}")
    print(f"파일 크기: {len(json.dumps(result_json, ensure_ascii=False)) / 1024:.1f} KB\n")
    
    # 통계 출력
    print("=" * 50)
    print("RS 점수 분포")
    print("=" * 50)
    print(f"RS 90 이상: {result_json['metadata']['rs_90_plus']}개")
    print(f"RS 80 이상: {result_json['metadata']['rs_80_plus']}개")
    print(f"RS 70 이상: {result_json['metadata']['rs_70_plus']}개")
    
    print("\n" + "=" * 50)
    print("RS 점수 상위 20개 종목")
    print("=" * 50)
    print(df_result[['rank', 'name', 'rs_score', 'rs_raw', 'price', 'q4_return', 'total_return_12m']].head(20).to_string(index=False))
    
    return df_result

# 실행
if __name__ == "__main__":
    json_path = r'C:\Projects\egg_stock\market_data.json'
    df_rs = calculate_rs_scores(json_path)