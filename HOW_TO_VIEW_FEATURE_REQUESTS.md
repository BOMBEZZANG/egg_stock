# How to View Feature Requests

When users click "제출하기" button in the app, their requests are saved to Firebase Firestore. Here are three ways to view them:

---

## Method 1: Firebase Console (Easiest) ⭐ Recommended

### Steps:
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **egg_stock**
3. Click **Firestore Database** in the left menu
4. Look for the collection: **`feature_requests`**
5. Click on it to see all requests

### What You'll See:
Each document contains:
- **request**: The user's feature request text
- **timestamp**: When it was submitted (server time)
- **status**: Current status (pending/reviewed/completed/rejected)
- **createdAt**: ISO 8601 timestamp

### Managing Requests:
- Click any document to view full details
- You can manually change the `status` field
- You can delete spam/duplicate requests
- Export data using Firebase Console export feature

---

## Method 2: Python Script (For Bulk Operations)

Create a Python script to fetch and analyze requests:

```python
import firebase_admin
from firebase_admin import credentials, firestore
from datetime import datetime

# Initialize Firebase Admin SDK
cred = credentials.Certificate('path/to/serviceAccountKey.json')
firebase_admin.initialize_app(cred)

db = firestore.client()

def get_all_feature_requests():
    """Fetch all feature requests"""
    requests_ref = db.collection('feature_requests')
    requests = requests_ref.order_by('timestamp', direction=firestore.Query.DESCENDING).stream()

    print("=== Feature Requests ===\n")
    for idx, doc in enumerate(requests, 1):
        data = doc.to_dict()
        print(f"{idx}. Request ID: {doc.id}")
        print(f"   Status: {data.get('status', 'N/A')}")
        print(f"   Submitted: {data.get('createdAt', 'N/A')}")
        print(f"   Request: {data.get('request', 'N/A')}")
        print("-" * 80)

def get_pending_requests():
    """Get only pending requests"""
    requests_ref = db.collection('feature_requests')
    pending = requests_ref.where('status', '==', 'pending').stream()

    print("=== Pending Requests ===\n")
    for doc in pending:
        data = doc.to_dict()
        print(f"ID: {doc.id}")
        print(f"Request: {data.get('request')}\n")

def update_request_status(request_id, new_status):
    """Update request status"""
    db.collection('feature_requests').document(request_id).update({
        'status': new_status,
        'updatedAt': firestore.SERVER_TIMESTAMP
    })
    print(f"Updated request {request_id} to {new_status}")

def export_to_csv():
    """Export all requests to CSV"""
    import csv

    requests_ref = db.collection('feature_requests')
    requests = requests_ref.order_by('timestamp', direction=firestore.Query.DESCENDING).stream()

    with open('feature_requests.csv', 'w', newline='', encoding='utf-8') as f:
        writer = csv.writer(f)
        writer.writerow(['ID', 'Status', 'Created At', 'Request'])

        for doc in requests:
            data = doc.to_dict()
            writer.writerow([
                doc.id,
                data.get('status', ''),
                data.get('createdAt', ''),
                data.get('request', '')
            ])

    print("Exported to feature_requests.csv")

if __name__ == '__main__':
    # Uncomment the function you want to run:
    get_all_feature_requests()
    # get_pending_requests()
    # update_request_status('some-request-id', 'reviewed')
    # export_to_csv()
```

### Setup:
1. Download Service Account Key from Firebase Console:
   - Go to Project Settings → Service Accounts
   - Click "Generate New Private Key"
   - Save the JSON file securely

2. Install Firebase Admin SDK:
   ```bash
   pip install firebase-admin
   ```

3. Run the script:
   ```bash
   python view_requests.py
   ```

---

## Method 3: Flutter Admin Dashboard (Advanced)

You can create an admin screen in the Flutter app:

```dart
import 'package:flutter/material.dart';
import '../../services/feature_request_service.dart';

class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feature Requests (Admin)'),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FeatureRequestService.streamRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No requests yet'));
          }

          final requests = snapshot.data!;

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(
                    request['request'] ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    'Status: ${request['status']} | ${request['createdAt']}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      await FeatureRequestService.updateRequestStatus(
                        request['id'],
                        value,
                      );
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'reviewed',
                        child: Text('Mark as Reviewed'),
                      ),
                      const PopupMenuItem(
                        value: 'completed',
                        child: Text('Mark as Completed'),
                      ),
                      const PopupMenuItem(
                        value: 'rejected',
                        child: Text('Mark as Rejected'),
                      ),
                    ],
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Request Details'),
                        content: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Status: ${request['status']}'),
                              const SizedBox(height: 8),
                              Text('Created: ${request['createdAt']}'),
                              const SizedBox(height: 16),
                              const Text(
                                'Request:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(request['request'] ?? ''),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
```

**Note**: For security, you should add authentication to this admin screen.

---

## Method 4: Email Notifications (Future Enhancement)

You can set up Firebase Cloud Functions to send email notifications when a new request is submitted:

```javascript
// Firebase Cloud Function
const functions = require('firebase-functions');
const admin = require('firebase-admin');
const nodemailer = require('nodemailer');

admin.initializeApp();

// Configure email transport
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: 'eggsoft.cs@gmail.com',
    pass: 'your-app-password' // Use App Password, not regular password
  }
});

exports.sendFeatureRequestEmail = functions.firestore
  .document('feature_requests/{requestId}')
  .onCreate(async (snap, context) => {
    const request = snap.data();

    const mailOptions = {
      from: 'eggsoft.cs@gmail.com',
      to: 'your-admin-email@gmail.com',
      subject: '새로운 지표 요청 - EGG Stock',
      text: `
새로운 기능 요청이 접수되었습니다.

요청 내용:
${request.request}

제출 시간: ${request.createdAt}

Firebase Console에서 확인:
https://console.firebase.google.com/project/your-project-id/firestore/data/feature_requests/${context.params.requestId}
      `
    };

    try {
      await transporter.sendMail(mailOptions);
      console.log('Email sent successfully');
    } catch (error) {
      console.error('Error sending email:', error);
    }
  });
```

Deploy with:
```bash
firebase deploy --only functions
```

---

## Firestore Security Rules

The current rules allow:
- ✅ **Anyone can CREATE** (submit requests)
- ❌ **Only admins can READ** (view requests)
- ❌ **Only admins can UPDATE** (change status)
- ❌ **Only admins can DELETE** (remove spam)

### To Deploy Updated Rules:
```bash
cd /mnt/c/Projects/egg_stock/egg_stock_data
firebase deploy --only firestore:rules
```

---

## Data Structure

Each feature request document contains:

```javascript
{
  "request": "PER, PBR 지표를 추가해주세요",
  "timestamp": Timestamp(2025-01-13 10:30:00),
  "status": "pending",
  "createdAt": "2025-01-13T10:30:00.123Z"
}
```

### Status Values:
- **pending**: Newly submitted, not reviewed yet
- **reviewed**: You've seen it and considering it
- **completed**: Feature has been implemented
- **rejected**: Won't implement (e.g., stock recommendations)

---

## Quick Start Guide

1. **Deploy the updated Firestore rules:**
   ```bash
   cd /mnt/c/Projects/egg_stock/egg_stock_data
   firebase deploy --only firestore:rules
   ```

2. **View requests in Firebase Console:**
   - Go to https://console.firebase.google.com/
   - Select your project
   - Navigate to Firestore Database → feature_requests

3. **Test the feature:**
   - Run the app
   - Tap menu (⋮) → "새로운 지표 요청하기"
   - Type a test request
   - Click "제출하기"
   - Check Firebase Console to see it appear

---

## Tips

- **Check regularly**: Visit Firebase Console weekly to review new requests
- **Filter by status**: Use Firestore Console filters to show only pending requests
- **Respond to users**: Consider adding a contact email in popular requests
- **Track trends**: Look for common themes in requests
- **Archive old requests**: Move completed/rejected requests to a separate collection

---

## Support

If you need help setting up any of these methods, let me know!

**Contact**: eggsoft.cs@gmail.com
