# Firestore Security Rules Setup

## Current Issue

Your Firestore rules are set to deny all access:
```javascript
allow read, write: if false;  // ❌ Blocks everything!
```

This will prevent the Flutter app from reading stock data.

## Solution: Update Firestore Rules

### Option 1: Copy Rules from File (Recommended)

I've created a `firestore.rules` file with secure rules.

**Steps:**
1. Open `firestore.rules` in this folder
2. Copy all the content
3. Go to [Firebase Console](https://console.firebase.google.com/)
4. Select **eggstock-7e57f** project
5. Go to **Firestore Database** → **Rules** tab
6. Paste the rules
7. Click **Publish**

### Option 2: Manual Entry

Go to Firebase Console and paste these rules:

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {

    // Metadata collection - read-only for everyone
    match /metadata/{document=**} {
      allow read: if true;
      allow write: if false;  // Only allow writes from backend/admin
    }

    // Stocks collection - read-only for everyone
    match /stocks/{ticker} {
      allow read: if true;
      allow write: if false;  // Only allow writes from backend/admin
    }

    // Deny all other collections by default
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

## What These Rules Do

### ✅ Allow (Safe for Production)
- **Read metadata**: Anyone can read the `metadata/rs_scores` document
- **Read stocks**: Anyone can read stock data from the `stocks` collection
- This is safe because stock data is public information

### ❌ Deny (Secure)
- **Write to metadata**: Only backend/admin can update
- **Write to stocks**: Only backend/admin can update
- **All other collections**: Completely blocked

## Security Considerations

### Why allow read access without authentication?

1. **Public data**: Stock prices and RS scores are public information
2. **Better UX**: Users can browse data immediately without login
3. **Cost control**: We implement rate limiting via caching in the app
4. **Future-ready**: Easy to add authentication later if needed

### How to prevent abuse?

The app implements several protections:

1. **Client-side caching**: Data cached for 24 hours, reduces reads
2. **Offline persistence**: Firestore caches data locally
3. **Efficient queries**: Only fetch what's needed
4. **Pagination**: Load data in chunks (if needed)

### Free Tier Limits

Firestore free tier includes:
- **50,000 reads/day** - With caching, this supports thousands of users
- **20,000 writes/day** - Only used for backend updates
- **1 GB storage** - Your data is ~10 MB, plenty of room

### Future Authentication (Optional)

If you want to add user authentication later, you can update rules to:

```javascript
// Require authentication for reads
match /stocks/{ticker} {
  allow read: if request.auth != null;
  allow write: if false;
}
```

But for now, public read access is fine for this type of app.

## Verify Rules Are Working

After publishing rules:

1. **Test in Firebase Console**:
   - Go to Firestore Database
   - Try to view a stock document
   - You should be able to see the data

2. **Test in Flutter app**:
   - Run `flutter run`
   - The app should fetch and display stocks
   - Check the debug console for any permission errors

## Troubleshooting

### Error: "Permission denied"
- Make sure you published the rules
- Wait 1-2 minutes for rules to propagate
- Check that you're reading from `stocks` or `metadata` collections

### Error: "Rules did not match"
- Check the collection path matches exactly: `stocks` and `metadata`
- Make sure document IDs are correct

### Want to test rules without publishing?
- Use the **Rules Playground** in Firebase Console
- It shows you if a query would be allowed/denied

## Next Steps

1. ✅ Update Firestore rules (using steps above)
2. ✅ Re-run upload script (type 'yes')
3. ✅ Verify data in Firebase Console
4. ✅ Test Flutter app data fetching

---

**Security Level**: ✅ **Production Ready**
- Public read access is appropriate for stock market data
- Write access is properly restricted
- Rate limiting handled by app caching
