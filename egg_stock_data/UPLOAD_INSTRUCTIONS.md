# Firebase Data Upload Instructions

## Overview

This guide will help you upload the RS scores data to Firebase Firestore for the EGG Stock app.

## Prerequisites

1. ✅ Python 3.7 or higher installed
2. ✅ Firebase project created (eggstock-7e57f)
3. ✅ Service account key from Firebase

## Step-by-Step Instructions

### Step 1: Install Python Dependencies

```bash
cd /mnt/c/Projects/egg_stock/egg_stock_data

# Install firebase-admin
pip install firebase-admin

# Or use requirements file
pip install -r requirements.txt
```

### Step 2: Download Firebase Service Account Key

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **eggstock-7e57f**
3. Click the gear icon (⚙️) → **Project Settings**
4. Go to the **Service Accounts** tab
5. Click **"Generate new private key"**
6. Click **"Generate key"** to download the JSON file
7. **Save the file** as `serviceAccountKey.json` in the `egg_stock_data` folder

**Important**: The file should be named exactly `serviceAccountKey.json` and placed in:
```
/mnt/c/Projects/egg_stock/egg_stock_data/serviceAccountKey.json
```

### Step 3: Verify Files

Make sure you have these files:
```
egg_stock_data/
├── rs_scores_complete.json      ✅ (your data file)
├── upload_to_firebase.py         ✅ (upload script)
├── serviceAccountKey.json        ⚠️  (download this!)
└── requirements.txt              ✅ (python dependencies)
```

### Step 4: Run the Upload Script

```bash
cd /mnt/c/Projects/egg_stock/egg_stock_data

# Run the upload script
python upload_to_firebase.py
```

### Step 5: Confirm Upload

The script will show you what will be uploaded:
```
⚠️  About to upload to Firebase project: eggstock-7e57f
   - Metadata: 1 document
   - Stocks: 2,681 documents

This will overwrite existing data!

Proceed with upload? (yes/no):
```

Type **`yes`** and press Enter to proceed.

### Step 6: Wait for Upload

The script will:
1. Upload metadata (1 document)
2. Upload stocks in batches of 500 (2,681 documents)
3. Verify the upload
4. Show instructions for creating indexes

Expected output:
```
📊 Uploading metadata...
✅ Metadata uploaded successfully

📈 Uploading 2681 stocks (batch size: 500)...
   ✓ Uploaded 2681/2681 stocks
✅ All 2681 stocks uploaded successfully

🔍 Verifying upload...
✅ Metadata verified
✅ Stocks collection verified

🎉 Upload completed successfully!
```

### Step 7: Create Firestore Indexes (IMPORTANT!)

After upload, you need to create composite indexes for efficient querying.

#### Option A: Automatic (Recommended)

The Flutter app will automatically trigger index creation when you first run queries. Firebase will show an error with a link to create the index. Click the link and it will auto-create it.

#### Option B: Manual

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select **eggstock-7e57f** project
3. Go to **Firestore Database** → **Indexes** tab
4. Click **"Create Index"**

Create these indexes:

**Index 1: RS Score filtering**
- Collection: `stocks`
- Fields:
  - `rs_score` - **Descending**
- Query scope: **Collection**

**Index 2: Sector + RS Score**
- Collection: `stocks`
- Fields:
  - `sector` - **Ascending**
  - `rs_score` - **Descending**
- Query scope: **Collection**

**Index 3: Market + RS Score**
- Collection: `stocks`
- Fields:
  - `market` - **Ascending**
  - `rs_score` - **Descending**
- Query scope: **Collection**

## Verify Upload in Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select **eggstock-7e57f**
3. Go to **Firestore Database**
4. You should see:
   - Collection: `metadata` → Document: `rs_scores`
   - Collection: `stocks` → 2,681 documents

## Data Structure

### Metadata Document
```
metadata/rs_scores
├── updated_at: "2025-11-13 10:48:07"
├── total_count: 2681
├── rs_90_plus: 260
├── rs_80_plus: 534
├── healthy_rs_90: 183
├── etf_count: 0
├── spac_count: 63
├── kospi_count: 840
└── kosdaq_count: 1727
```

### Stock Document Example
```
stocks/005930 (Samsung Electronics)
├── ticker: "005930"
├── name: "삼성전자"
├── market: "KOSPI"
├── rs_score: 87
├── price: 76200
├── change_rate: 1.50
└── ... (other fields)
```

## Troubleshooting

### Error: "firebase-admin not installed"
```bash
pip install firebase-admin
```

### Error: "Service account key not found"
Download the service account key from Firebase Console and save it as `serviceAccountKey.json` in the same folder.

### Error: "Permission denied"
Make sure your service account has the **"Cloud Datastore User"** or **"Editor"** role in Firebase.

### Error: "Invalid JSON"
Check that `rs_scores_complete.json` is valid JSON and not corrupted.

### Upload is slow
This is normal! Uploading 2,681 documents takes time (approx 1-2 minutes).

### Want to re-upload?
Just run the script again. It will overwrite existing data.

## Security Notes

⚠️ **IMPORTANT**: Never commit `serviceAccountKey.json` to git!

Add to `.gitignore`:
```
serviceAccountKey.json
*.json  # Be careful with this - it will ignore ALL JSON files
```

The service account key gives full access to your Firebase project. Keep it secure!

## Next Steps

After successful upload:

1. ✅ Data is in Firestore
2. ✅ Indexes created (or will be auto-created)
3. 🚀 Test the Flutter app
4. 📱 Implement Phase 2 features (Firebase service, providers)

## Script Features

The upload script includes:
- ✅ Batch uploads (500 documents per batch)
- ✅ Progress tracking
- ✅ Error handling
- ✅ Verification
- ✅ Confirmation prompt
- ✅ Detailed logging

## Cost Considerations

**Free Tier Limits (Firestore)**:
- Reads: 50,000/day
- Writes: 20,000/day
- Deletes: 20,000/day
- Storage: 1 GB

**This upload will use**:
- ~2,682 writes (well within free tier)
- Storage: ~5-10 MB (well within free tier)

Your daily app usage should easily fit within free tier limits with proper caching.

---

**Ready to upload?** Follow the steps above! 🚀
