import json
import os

en_path = r'lib\l10n\app_en.arb'
ar_path = r'lib\l10n\app_ar.arb'

with open(en_path, 'r', encoding='utf-8') as f:
    en_data = json.load(f)

with open(ar_path, 'r', encoding='utf-8') as f:
    ar_data = json.load(f)

# Add keys to EN
en_data['scheduled'] = 'Scheduled'
en_data['noScheduledPayments'] = 'No scheduled payments'
en_data['confirm'] = 'Confirm'
en_data['paymentConfirmed'] = 'Payment confirmed'
en_data['scheduledPaymentsWithCount'] = 'Scheduled Payments ({count})'
en_data['@scheduledPaymentsWithCount'] = {
    "placeholders": {
        "count": {
            "type": "int"
        }
    }
}

# Add keys to AR
ar_data['scheduled'] = 'مجدولة'
ar_data['noScheduledPayments'] = 'لا توجد دفعات مجدولة'
ar_data['confirm'] = 'تأكيد'
ar_data['paymentConfirmed'] = 'تم تأكيد الدفعة'
ar_data['scheduledPaymentsWithCount'] = 'الدفعات المجدولة ({count})'
ar_data['@scheduledPaymentsWithCount'] = {
    "placeholders": {
        "count": {
            "type": "int"
        }
    }
}

with open(en_path, 'w', encoding='utf-8') as f:
    json.dump(en_data, f, ensure_ascii=False, indent=2)

with open(ar_path, 'w', encoding='utf-8') as f:
    json.dump(ar_data, f, ensure_ascii=False, indent=2)

print("Updated ARB files")
