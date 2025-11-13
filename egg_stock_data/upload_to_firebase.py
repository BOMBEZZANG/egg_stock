#!/usr/bin/env python3
"""
Firebase Data Upload Script for EGG Stock App
Upload RS scores data to Firestore

Requirements:
    pip install firebase-admin

Usage:
    python upload_to_firebase.py
"""

import json
import sys
from pathlib import Path

try:
    import firebase_admin
    from firebase_admin import credentials, firestore
except ImportError:
    print("❌ Error: firebase-admin not installed")
    print("Please install it with: pip install firebase-admin")
    sys.exit(1)


def load_json_data(file_path):
    """Load JSON data from file"""
    print(f"📂 Loading data from {file_path}...")
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            data = json.load(f)
        print(f"✅ Loaded {len(data.get('stocks', []))} stocks")
        return data
    except FileNotFoundError:
        print(f"❌ Error: File not found: {file_path}")
        sys.exit(1)
    except json.JSONDecodeError as e:
        print(f"❌ Error: Invalid JSON format: {e}")
        sys.exit(1)


def initialize_firebase(service_account_path):
    """Initialize Firebase Admin SDK"""
    print(f"🔧 Initializing Firebase...")

    try:
        cred = credentials.Certificate(service_account_path)
        firebase_admin.initialize_app(cred)
        db = firestore.client()
        print("✅ Firebase initialized successfully")
        return db
    except FileNotFoundError:
        print(f"❌ Error: Service account key not found: {service_account_path}")
        print("\nTo download your service account key:")
        print("1. Go to Firebase Console > Project Settings > Service Accounts")
        print("2. Click 'Generate new private key'")
        print(f"3. Save the file as '{service_account_path}'")
        sys.exit(1)
    except Exception as e:
        print(f"❌ Error initializing Firebase: {e}")
        sys.exit(1)


def upload_metadata(db, metadata):
    """Upload metadata to Firestore"""
    print("\n📊 Uploading metadata...")

    # Add missing field for compatibility with Flutter model
    metadata_to_upload = metadata.copy()
    if 'rs_70_plus' not in metadata_to_upload:
        # Calculate from total_count if not present
        metadata_to_upload['rs_70_plus'] = metadata.get('total_count', 0)

    try:
        metadata_ref = db.collection('metadata').document('rs_scores')
        metadata_ref.set(metadata_to_upload)
        print("✅ Metadata uploaded successfully")
        print(f"   - Updated at: {metadata.get('updated_at')}")
        print(f"   - Total stocks: {metadata.get('total_count')}")
        print(f"   - RS 90+: {metadata.get('rs_90_plus')}")
        print(f"   - RS 80+: {metadata.get('rs_80_plus')}")
    except Exception as e:
        print(f"❌ Error uploading metadata: {e}")
        raise


def upload_stocks(db, stocks, batch_size=500):
    """Upload stocks to Firestore in batches"""
    print(f"\n📈 Uploading {len(stocks)} stocks (batch size: {batch_size})...")

    total_uploaded = 0
    batch = db.batch()

    for i, stock in enumerate(stocks):
        # Use ticker as document ID
        doc_ref = db.collection('stocks').document(stock['ticker'])

        # Add the stock data
        batch.set(doc_ref, stock)

        # Commit batch when it reaches batch_size or at the end
        if (i + 1) % batch_size == 0 or (i + 1) == len(stocks):
            try:
                batch.commit()
                total_uploaded += min(batch_size, len(stocks) - total_uploaded)
                print(f"   ✓ Uploaded {total_uploaded}/{len(stocks)} stocks", end='\r')
                batch = db.batch()
            except Exception as e:
                print(f"\n❌ Error uploading batch at stock {i+1}: {e}")
                raise

    print(f"\n✅ All {total_uploaded} stocks uploaded successfully")


def verify_upload(db):
    """Verify the uploaded data"""
    print("\n🔍 Verifying upload...")

    try:
        # Check metadata
        metadata_ref = db.collection('metadata').document('rs_scores')
        metadata_doc = metadata_ref.get()
        if metadata_doc.exists:
            print("✅ Metadata verified")
        else:
            print("⚠️  Warning: Metadata document not found")

        # Check stocks count
        stocks_ref = db.collection('stocks')
        # Get first few documents to verify
        sample_docs = stocks_ref.limit(5).stream()
        sample_count = sum(1 for _ in sample_docs)

        if sample_count > 0:
            print(f"✅ Stocks collection verified (sampled {sample_count} documents)")
        else:
            print("⚠️  Warning: No stock documents found")

        # Show sample stock
        first_stock = stocks_ref.limit(1).stream()
        for doc in first_stock:
            print(f"\n📋 Sample stock data:")
            stock_data = doc.to_dict()
            print(f"   Ticker: {stock_data.get('ticker')}")
            print(f"   Name: {stock_data.get('name')}")
            print(f"   RS Score: {stock_data.get('rs_score')}")
            print(f"   Market: {stock_data.get('market')}")
            break

    except Exception as e:
        print(f"⚠️  Error during verification: {e}")


def create_firestore_indexes_info():
    """Display information about required Firestore indexes"""
    print("\n📌 IMPORTANT: Firestore Indexes Required")
    print("=" * 60)
    print("To enable efficient querying, create these composite indexes:")
    print()
    print("1. For filtering by RS score:")
    print("   Collection: stocks")
    print("   Fields: rs_score (Descending)")
    print()
    print("2. For filtering by sector + RS score:")
    print("   Collection: stocks")
    print("   Fields: sector (Ascending), rs_score (Descending)")
    print()
    print("3. For filtering by market + RS score:")
    print("   Collection: stocks")
    print("   Fields: market (Ascending), rs_score (Descending)")
    print()
    print("How to create indexes:")
    print("1. Go to Firebase Console > Firestore Database > Indexes")
    print("2. Click 'Create Index'")
    print("3. Add the fields and sort orders as specified above")
    print()
    print("Note: Single-field indexes are created automatically.")
    print("=" * 60)


def main():
    """Main upload function"""
    print("=" * 60)
    print("🚀 EGG Stock - Firebase Data Upload")
    print("=" * 60)

    # File paths
    current_dir = Path(__file__).parent
    json_file = current_dir / 'rs_scores_complete.json'
    service_account_key = current_dir / 'serviceAccountKey.json'

    # Check if service account key exists
    if not service_account_key.exists():
        print(f"\n⚠️  Service account key not found: {service_account_key}")
        print("\nPlease download your Firebase service account key:")
        print("1. Go to: https://console.firebase.google.com/")
        print("2. Select your project (eggstock-7e57f)")
        print("3. Go to Project Settings > Service Accounts")
        print("4. Click 'Generate new private key'")
        print(f"5. Save the file as: {service_account_key}")
        print("\nThen run this script again.")
        sys.exit(1)

    # Load data
    data = load_json_data(json_file)

    # Initialize Firebase
    db = initialize_firebase(service_account_key)

    # Confirm before upload
    print(f"\n⚠️  About to upload to Firebase project: eggstock-7e57f")
    print(f"   - Metadata: 1 document")
    print(f"   - Stocks: {len(data['stocks'])} documents")
    print(f"\nThis will overwrite existing data!")

    response = input("\nProceed with upload? (yes/no): ").strip().lower()
    if response != 'yes':
        print("❌ Upload cancelled")
        sys.exit(0)

    try:
        # Upload metadata
        upload_metadata(db, data['metadata'])

        # Upload stocks
        upload_stocks(db, data['stocks'])

        # Verify upload
        verify_upload(db)

        # Show index info
        create_firestore_indexes_info()

        print("\n" + "=" * 60)
        print("🎉 Upload completed successfully!")
        print("=" * 60)
        print("\nNext steps:")
        print("1. ✅ Data uploaded to Firestore")
        print("2. 📊 Create composite indexes (see instructions above)")
        print("3. 📱 Test the Flutter app with real data")
        print()

    except Exception as e:
        print(f"\n❌ Upload failed: {e}")
        sys.exit(1)


if __name__ == '__main__':
    main()
