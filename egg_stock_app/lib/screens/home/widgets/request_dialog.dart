import 'package:flutter/material.dart';
import '../../../utils/constants.dart';
import '../../../services/feature_request_service.dart';

/// Dialog for submitting feature requests
class RequestDialog extends StatefulWidget {
  const RequestDialog({super.key});

  @override
  State<RequestDialog> createState() => _RequestDialogState();
}

class _RequestDialogState extends State<RequestDialog> {
  final TextEditingController _requestController = TextEditingController();

  @override
  void dispose() {
    _requestController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.add_chart, color: AppConstants.rsScoreGood),
          SizedBox(width: AppConstants.paddingSmall),
          const Text('새로운 지표 요청하기'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '어떤 지표가 필요하신가요?\n\n'
              '필요하신 기능을 요청해주시면 업데이트 하도록 하겠습니다.\n\n'
              '다만 종목 추천이나 매수 매도 타점 추천 등은 반영되지 않습니다.\n\n'
              '감사합니다!',
              style: TextStyle(height: 1.5, fontSize: 13),
            ),
            SizedBox(height: AppConstants.paddingLarge),

            // Text input field
            TextField(
              controller: _requestController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: '요청하실 기능이나 지표를 입력해주세요...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.borderRadiusSmall,
                  ),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            SizedBox(height: AppConstants.paddingLarge),

            Container(
              padding: EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(
                  AppConstants.borderRadiusSmall,
                ),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.email_outlined,
                    color: AppConstants.rsScoreGood, size: 20),
                  SizedBox(width: AppConstants.paddingSmall),
                  const Expanded(
                    child: Text(
                      '이메일: eggsoft.cs@gmail.com',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('닫기'),
        ),
        ElevatedButton(
          onPressed: () async {
            final requestText = _requestController.text.trim();
            if (requestText.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('요청 내용을 입력해주세요.')),
              );
              return;
            }

            Navigator.pop(context);

            // Show loading indicator
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('제출 중...')),
            );

            // Submit to Firestore
            final success = await FeatureRequestService.submitRequest(requestText);

            // Show result
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  success
                      ? '요청이 제출되었습니다. 감사합니다!'
                      : '제출 중 오류가 발생했습니다. 다시 시도해주세요.',
                ),
                duration: const Duration(seconds: 2),
                backgroundColor: success ? AppConstants.rsScoreGood : AppConstants.errorColor,
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.rsScoreGood,
            foregroundColor: Colors.white,
          ),
          child: const Text('제출하기'),
        ),
      ],
    );
  }
}
