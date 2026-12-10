# سند ERP (sanad_erp)

تطبيق Flutter لإدارة الشركة. بيتكلم مع موقع Sanad (Elite Synergy) عن طريق `/api/erp/*`.

## الربط بالموقع

عنوان الموقع بيتمرر وقت التشغيل أو البناء بـ `API_BASE_URL` (من غير `/` في الآخر).
الملفين الجاهزين (مفيهمش أسرار):

| الملف | العنوان |
| --- | --- |
| `config/prod.json` | `https://sanad-future.vercel.app` |
| `config/dev.json` | `http://localhost:3000` |

```bash
cd app
flutter pub get

# تشغيل على الموقع المنشور
flutter run --dart-define-from-file=config/prod.json

# ويب
flutter run -d chrome --web-port 5000 --dart-define-from-file=config/prod.json

# بناء إصدارات
flutter build apk --release --dart-define-from-file=config/prod.json
flutter build web --release --dart-define-from-file=config/prod.json
flutter build windows --release --dart-define-from-file=config/prod.json
```

## تسجيل الدخول

الدخول بحساب موظف ERP (`ErpStaff`) عن طريق `POST /api/erp/auth/login`. التطبيق بيستخدم Staff JWT بس.
**ممنوع** تحط `ERP_HMAC_SECRET` أو أي سر داخل التطبيق.
لإنشاء حساب موظف من الموقع: `npx tsx scripts/create-erp-staff.ts` (في ريبو Sanad).

## CORS (للويب بس)

لو شغّلت التطبيق كويب من دومين تاني، لازم الدومين ده يتضاف في متغير `ERP_ALLOWED_ORIGINS` على Vercel
(مفصولين بفاصلة، مثلاً `https://erp.example.com,http://localhost:5000`). أندرويد وويندوز ولينكس مش محتاجينه.

## الصلاحيات

| الدور | الشاشات |
| --- | --- |
| ADMIN | كل حاجة، بما فيها الـ audit والصلاحيات |
| REVIEWER | الشركات والحالات والتقييمات والمراجعة الأمنية والتذاكر وتقييم التسليمات |
| MODERATOR | المجتمع والتذاكر |
| STAFF | قراءة الطلاب بس |

## الاختبارات

```bash
flutter analyze
flutter test
```
