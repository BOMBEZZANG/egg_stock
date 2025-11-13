#!/usr/bin/env python3
"""
Quick Firebase verification script
Tests connection and data upload status
"""

import firebase_admin
from firebase_admin import credentials, firestore

def main():
    print("🔍 Verifying Firebase Connection & Data")
    print("=" * 60)

    # Initialize Firebase
    try:
        cred = credentials.Certificate('serviceAccountKey.json')
        firebase_admin.initialize_app(cred)
        db = firestore.client()
        print("✅ Firebase connected successfully")
        print(f"   Project ID: eggstock-7e57f")
    except Exception as e:
        print(f"❌ Firebase connection failed: {e}")
        return

    # Check metadata
    print("\n📊 Checking Metadata...")
    try:
        metadata_ref = db.collection('metadata').document('rs_scores')
        metadata_doc = metadata_ref.get()
        if metadata_doc.exists:
            data = metadata_doc.to_dict()
            print("✅ Metadata exists")
            print(f"   Updated: {data.get('updated_at')}")
            print(f"   Total stocks: {data.get('total_count')}")
            print(f"   RS 90+: {data.get('rs_90_plus')}")
        else:
            print("❌ Metadata NOT found - data not uploaded yet!")
            return
    except Exception as e:
        print(f"❌ Error reading metadata: {e}")
        return

    # Check stocks
    print("\n📈 Checking Stocks Collection...")
    try:
        stocks_ref = db.collection('stocks')

        # Count total documents (sample)
        sample_docs = list(stocks_ref.limit(10).stream())
        print(f"✅ Found {len(sample_docs)} sample stocks")

        # Show first stock
        if sample_docs:
            first = sample_docs[0]
            stock = first.to_dict()
            print(f"\n📋 Sample Stock:")
            print(f"   Ticker: {stock.get('ticker')}")
            print(f"   Name: {stock.get('name')}")
            print(f"   RS Score: {stock.get('rs_score')}")
            print(f"   Price: {stock.get('price')}")
            print(f"   Market: {stock.get('market')}")
    except Exception as e:
        print(f"❌ Error reading stocks: {e}")
        print(f"   This might be a permission issue!")
        return

    # Test query with filter
    print("\n🔎 Testing Filtered Query (RS 90+)...")
    try:
        high_rs_stocks = stocks_ref.where('rs_score', '>=', 90).limit(5).stream()
        count = sum(1 for _ in high_rs_stocks)
        print(f"✅ Found {count} stocks with RS 90+")
    except Exception as e:
        print(f"⚠️  Query failed: {e}")
        print("   This is normal if indexes aren't created yet")

    print("\n" + "=" * 60)
    print("🎉 Verification Complete!")
    print("\nNext steps:")
    print("1. If data exists: Update Firestore rules for read access")
    print("2. If data missing: Run upload_to_firebase.py")
    print("3. Test Flutter app with: flutter run")

if __name__ == '__main__':
    main()
