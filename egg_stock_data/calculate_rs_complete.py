import json
import pandas as pd
from datetime import datetime
from pykrx import stock

def calculate_rs_complete_final(market_json='market_data.json', sector_json='sector_data.json'):
    """RS 계산 + 필터 데이터 통합 (최종판 - RS 규칙 준수)"""
    
    print("=" * 60)
    print("RS 점수 계산 + 필터 데이터 통합 (최종판)")
    print("=" * 60)
    
    # 1. 일봉 데이터 로드
    print("\n[1/6] 일봉 데이터 로드 중...")
    with open(market_json, 'r', encoding='utf-8') as f:
        market_data = json.load(f)
    print(f"  ✓ {len(market_data)}개 종목")
    
    # 2. 업종 데이터 로드
    print("\n[2/6] 업종 데이터 로드 중...")
    with open(sector_json, 'r', encoding='utf-8') as f:
        sector_data = json.load(f)
    print(f"  ✓ {len(sector_data)}개 종목")
    
    # 3. 시가총액 데이터 수집
    print("\n[3/6] 시가총액 데이터 수집 중...")
    print("  (종목별로 개별 수집 - 약 5-10분 소요)")
    date_str = datetime.now().strftime('%Y%m%d')
    market_cap_dict = {}
    
    # 전체 종목 리스트
    all_tickers = list(market_data.keys())
    
    for i, ticker in enumerate(all_tickers):
        try:
            # 각 종목을 하나씩 조회
            cap_data = stock.get_market_cap(date_str, date_str, ticker)
            if len(cap_data) > 0:
                market_cap_dict[ticker] = int(cap_data['시가총액'].iloc[0])
            
            # 진행상황 출력 (100개마다)
            if (i + 1) % 100 == 0:
                print(f"  진행: {i + 1}/{len(all_tickers)} ({(i+1)/len(all_tickers)*100:.1f}%)")
        except:
            # 실패해도 계속 진행
            continue
    
    print(f"  ✓ {len(market_cap_dict)}개 종목 시가총액 수집 완료")
    
    # 4. RS 계산 + 필터 데이터
    print("\n[4/6] RS 점수 및 필터 데이터 계산 중...")
    rs_results = []
    failed_count = 0
    
    for i, (ticker, stock_info) in enumerate(market_data.items()):
        try:
            name = stock_info['name']
            data = stock_info['data']
            
            # 데이터 충분성 확인
            if len(data) < 200:
                failed_count += 1
                continue
            
            # DataFrame 변환
            df = pd.DataFrame(data)
            df['날짜'] = pd.to_datetime(df['날짜'])
            df = df.sort_values('날짜')
            
            # 현재가
            current_price = df['종가'].iloc[-1]
            current_date = df['날짜'].iloc[-1]
            
            # 전일 대비 등락률
            if len(df) >= 2:
                prev_price = df['종가'].iloc[-2]
                change_rate = (current_price - prev_price) / prev_price * 100
            else:
                change_rate = 0
            
            # 분기별 가격
            total_days = len(df)
            idx_3m = max(0, total_days - 63)
            idx_6m = max(0, total_days - 126)
            idx_9m = max(0, total_days - 189)
            idx_12m = 0
            
            price_current = current_price
            price_3m = df['종가'].iloc[idx_3m]
            price_6m = df['종가'].iloc[idx_6m]
            price_9m = df['종가'].iloc[idx_9m]
            price_12m = df['종가'].iloc[idx_12m]
            
            # ===== William O'Neil 공식대로 계산 (필터링 없음!) =====
            q4_return = ((price_current - price_3m) / price_3m * 100) if price_3m > 0 else 0
            q3_return = ((price_3m - price_6m) / price_6m * 100) if price_6m > 0 else 0
            q2_return = ((price_6m - price_9m) / price_9m * 100) if price_9m > 0 else 0
            q1_return = ((price_9m - price_12m) / price_12m * 100) if price_12m > 0 else 0
            
            # RS RAW 계산 (40% Q4, 20% Q1-Q3)
            rs_raw = (q1_return * 0.2) + (q2_return * 0.2) + (q3_return * 0.2) + (q4_return * 0.4)
            
            # 12개월 총 수익률
            total_return = ((price_current - price_12m) / price_12m * 100) if price_12m > 0 else 0
            
            # 업종 정보
            sector_info = sector_data.get(ticker, {
                'market': 'UNKNOWN',
                'sector': '기타',
                'industry': '기타'
            })
            
            # 시가총액
            if ticker in market_cap_dict:
                market_cap = int(market_cap_dict[ticker] / 100000000)  # 억 단위
            else:
                # 없으면 0
                market_cap = 0
            
            # ETF/SPAC 판별
            is_etf = any(keyword in name for keyword in ['ETF', 'ETN'])
            is_spac = any(keyword in name for keyword in ['SPAC', '스팩'])
            
            # 거래량 분석
            current_volume = int(df['거래량'].iloc[-1])
            avg_volume_20d = int(df['거래량'].tail(20).mean())
            volume_surge = round(current_volume / avg_volume_20d, 2) if avg_volume_20d > 0 else 1.0
            
            # 평균 거래대금
            if '거래대금' in df.columns:
                avg_trading_value = int(df['거래대금'].tail(20).mean() / 100000000)
            else:
                avg_trading_value = int(avg_volume_20d * current_price / 100000000)
            
            # ===== 모멘텀 품질 (판단 자료) =====
            positive_quarters = sum([
                q1_return > 0,
                q2_return > 0,
                q3_return > 0,
                q4_return > 0
            ])
            
            recent_momentum = q4_return > 0
            
            if positive_quarters == 4 and q4_return > q3_return:
                momentum_quality = 'excellent'
            elif positive_quarters >= 3 and recent_momentum:
                momentum_quality = 'good'
            elif positive_quarters >= 2:
                momentum_quality = 'fair'
            else:
                momentum_quality = 'poor'
            
            # ===== 극단적 변동성 플래그 (제외는 안 함, 표시만) =====
            has_extreme_volatility = any([
                abs(q1_return) > 500,
                abs(q2_return) > 500,
                abs(q3_return) > 500,
                abs(q4_return) > 500
            ])
            
            rs_results.append({
                'ticker': ticker,
                'name': name,
                'market': sector_info.get('market', 'UNKNOWN'),
                'sector': sector_info.get('sector', '기타'),
                'industry': sector_info.get('industry', '기타'),
                'price': int(current_price),
                'change_rate': round(change_rate, 2),
                
                # RS 정보
                'rs_raw': round(rs_raw, 2),
                'q1_return': round(q1_return, 2),
                'q2_return': round(q2_return, 2),
                'q3_return': round(q3_return, 2),
                'q4_return': round(q4_return, 2),
                'total_return_12m': round(total_return, 2),
                
                # 필터 데이터
                'market_cap': market_cap,
                'is_etf': is_etf,
                'is_spac': is_spac,
                'current_volume': current_volume,
                'avg_volume': avg_volume_20d,
                'volume_surge': volume_surge,
                'avg_trading_value': avg_trading_value,
                
                # 모멘텀 품질 (판단 자료)
                'positive_quarters': positive_quarters,
                'recent_momentum': recent_momentum,
                'momentum_quality': momentum_quality,
                'has_extreme_volatility': has_extreme_volatility,  # 플래그만
                
                'data_days': total_days,
                'updated_at': current_date.strftime('%Y-%m-%d')
            })
            
            if (i + 1) % 500 == 0:
                print(f"  진행: {i + 1}/{len(market_data)}")
            
        except Exception as e:
            failed_count += 1
            continue
    
    print(f"  ✓ 성공: {len(rs_results)}개")
    print(f"  ✓ 실패: {failed_count}개")
    
    # 5. 정렬 및 순위 (모든 종목 포함)
    print("\n[5/6] 순위 계산 중...")
    df_result = pd.DataFrame(rs_results)
    df_result = df_result.sort_values('rs_raw', ascending=False).reset_index(drop=True)
    df_result['rank'] = df_result.index + 1
    total_stocks = len(df_result)
    df_result['rs_score'] = (99 - (df_result.index / total_stocks * 98)).round(0).astype(int)
    df_result['percentile'] = ((df_result.index + 1) / total_stocks * 100).round(1)
    
    print(f"  ✓ 총 {len(df_result)}개 종목 순위 계산 완료")
    
    # 6. JSON 저장
    print("\n[6/6] 저장 중...")
    result_json = {
        'metadata': {
            'updated_at': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'total_count': len(df_result),
            'rs_90_plus': len(df_result[df_result['rs_score'] >= 90]),
            'rs_80_plus': len(df_result[df_result['rs_score'] >= 80]),
            'healthy_rs_90': len(df_result[
                (df_result['rs_score'] >= 90) & 
                (df_result['recent_momentum'] == True) &
                (df_result['positive_quarters'] >= 3)
            ]),
            'extreme_volatility_count': len(df_result[df_result['has_extreme_volatility'] == True]),
            'etf_count': len(df_result[df_result['is_etf'] == True]),
            'spac_count': len(df_result[df_result['is_spac'] == True]),
            'volume_surge_2x': len(df_result[df_result['volume_surge'] >= 2.0]),
            'kospi_count': len(df_result[df_result['market'] == 'KOSPI']),
            'kosdaq_count': len(df_result[df_result['market'] == 'KOSDAQ']),
            'has_market_cap': len(df_result[df_result['market_cap'] > 0])
        },
        'stocks': df_result.to_dict('records')
    }
    
    with open('rs_scores_complete.json', 'w', encoding='utf-8') as f:
        json.dump(result_json, f, ensure_ascii=False, indent=2)
    
    file_size_mb = len(json.dumps(result_json, ensure_ascii=False)) / 1024 / 1024
    print(f"  ✓ rs_scores_complete.json 저장 완료!")
    print(f"  ✓ 파일 크기: {file_size_mb:.2f} MB")
    
    # 통계
    print("\n" + "=" * 60)
    print("통계 (모든 종목 포함)")
    print("=" * 60)
    
    print(f"\n총 종목 수: {len(df_result)}개")
    print(f"시가총액 수집: {result_json['metadata']['has_market_cap']}개")
    print(f"극단적 변동성: {result_json['metadata']['extreme_volatility_count']}개")
    
    print("\n=== RS 90+ 상위 20개 (극단적 변동성 포함) ===")
    top_20 = df_result[df_result['rs_score'] >= 90].head(20)
    print(top_20[['rank', 'name', 'rs_score', 'q4_return', 'has_extreme_volatility', 'momentum_quality']].to_string(index=False))
    
    print("\n=== RS 90+ & 건강한 모멘텀 (극단적 변동성 제외) ===")
    healthy = df_result[
        (df_result['rs_score'] >= 90) & 
        (df_result['momentum_quality'].isin(['excellent', 'good'])) &
        (df_result['has_extreme_volatility'] == False)
    ]
    print(f"조건 충족: {len(healthy)}개")
    if len(healthy) > 0:
        print(healthy[['rank', 'name', 'sector', 'rs_score', 'q4_return', 'volume_surge']].head(20).to_string(index=False))
    
    return df_result

if __name__ == "__main__":
    df_rs = calculate_rs_complete_final()