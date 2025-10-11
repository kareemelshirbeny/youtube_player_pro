# دليل نشر الـ Package على pub.dev

## 📋 المتطلبات الأساسية / Prerequisites

قبل النشر، تأكد من:

- [ ] لديك حساب على [pub.dev](https://pub.dev)
- [ ] لديك حساب Google
- [ ] قمت بتسجيل الدخول باستخدام `dart pub login`

## 🛠️ خطوات التحضير / Preparation Steps

### 1. تحديث معلومات الـ Package

قبل النشر، تحتاج لتحديث الروابط في `pubspec.yaml`:

```yaml
name: youtube_player_pro
description: A Flutter package for playing YouTube videos with fullscreen support, custom controls, and WebView integration.
version: 0.1.0
homepage: https://github.com/karimelsherbinii/youtube_player_pro # ⚠️ غير هنا
repository: https://github.com/karimelsherbinii/youtube_player_pro # ⚠️ غير هنا
issue_tracker: https://github.com/karimelsherbinii/youtube_player_pro/issues # ⚠️ غير هنا
```

**مهم:** استبدل `karimelsherbinii` باسم المستخدم الخاص بك على GitHub.

### 2. إنشاء Repository على GitHub

```bash
# أنشئ repository جديد على GitHub
# ثم قم بالتالي:

cd /Users/karimelsherbiny/My-Files/develop/ICORESOFT_workspace/youtube_player
git init
git add .
git commit -m "Initial commit: YouTube Player Pro Package v0.1.0"
git branch -M main
git remote add origin https://github.com/karimelsherbinii/youtube_player_pro.git
git push -u origin main
```

### 3. التحقق من الملفات المطلوبة

تأكد من وجود جميع هذه الملفات:

- [x] `README.md` - وصف الـ package وكيفية استخدامه
- [x] `CHANGELOG.md` - سجل التغييرات
- [x] `LICENSE` - ترخيص MIT
- [x] `pubspec.yaml` - معلومات الـ package
- [x] `lib/` - كود الـ package
- [x] `example/` - أمثلة على الاستخدام

## 🚀 خطوات النشر / Publishing Steps

### الخطوة 1: تسجيل الدخول

```bash
dart pub login
```

سيفتح متصفح لتسجيل الدخول بحساب Google الخاص بك.

### الخطوة 2: اختبار النشر (Dry Run)

```bash
flutter pub publish --dry-run
```

سيتحقق من:

- صحة ملف `pubspec.yaml`
- وجود جميع الملفات المطلوبة
- عدم وجود أخطاء

### الخطوة 3: النشر الفعلي

```bash
flutter pub publish
```

ستظهر رسالة تأكيد، اكتب `y` للموافقة.

## ✅ بعد النشر / After Publishing

### 1. التحقق من الصفحة

- انتقل إلى: `https://pub.dev/packages/youtube_player_pro`
- تأكد من ظهور جميع المعلومات بشكل صحيح

### 2. إضافة Badge إلى README

أضف badge النشر في بداية README:

```markdown
[![pub package](https://img.shields.io/pub/v/youtube_player_pro.svg)](https://pub.dev/packages/youtube_player_pro)
```

### 3. نشر الإعلان

شارك الـ package على:

- Twitter
- Reddit (r/FlutterDev)
- Flutter Community Discord
- LinkedIn

## 📝 نشر تحديث جديد / Publishing an Update

عند نشر تحديث:

### 1. تحديث الإصدار

في `pubspec.yaml`:

```yaml
version: 0.1.1 # زود الرقم
```

### 2. تحديث CHANGELOG

أضف التغييرات في `CHANGELOG.md`:

```markdown
## [0.1.1] - 2025-01-12

### Fixed

- Fixed volume control issue
- Improved fullscreen exit button

### Added

- New feature here
```

### 3. النشر

```bash
git add .
git commit -m "Release v0.1.1"
git tag v0.1.1
git push origin main
git push origin v0.1.1
flutter pub publish
```

## 🔍 قواعد تسمية الإصدارات / Version Naming Rules

اتبع [Semantic Versioning](https://semver.org/):

- `0.1.0` - أول إصدار
- `0.1.1` - إصلاح أخطاء (bug fixes)
- `0.2.0` - ميزات جديدة (new features)
- `1.0.0` - إصدار مستقر (stable release)

**القاعدة:**

- `MAJOR.MINOR.PATCH`
- `MAJOR` - تغييرات غير متوافقة (breaking changes)
- `MINOR` - ميزات جديدة متوافقة
- `PATCH` - إصلاح أخطاء

## ⚠️ ملاحظات مهمة / Important Notes

### 1. لا يمكن حذف الإصدار المنشور

بمجرد النشر، لا يمكن حذف الإصدار. تأكد من جميع المعلومات قبل النشر!

### 2. اسم الـ Package يجب أن يكون فريداً

تأكد من أن اسم `youtube_player` غير مستخدم على pub.dev.
إذا كان مستخدماً، غير الاسم إلى:

- `youtube_player_flutter`
- `yt_player`
- `flutter_youtube_video_player`

### 3. License مطلوب

تأكد من وجود ملف LICENSE (MIT License متضمن).

### 4. Documentation مهم

كلما كانت الـ documentation أفضل، كلما حصل الـ package على استخدام أكثر.

## 🆘 حل المشاكل / Troubleshooting

### مشكلة: Package name already exists

**الحل:** غير اسم الـ package في `pubspec.yaml` و `lib/youtube_player.dart`

### مشكلة: Invalid pubspec.yaml

**الحل:** تأكد من صحة تنسيق YAML وجميع الحقول المطلوبة

### مشكلة: Authentication failed

**الحل:** قم بتسجيل الدخول مرة أخرى:

```bash
dart pub logout
dart pub login
```

## 📚 مصادر إضافية / Additional Resources

- [pub.dev Publishing Guide](https://dart.dev/tools/pub/publishing)
- [Package Layout Conventions](https://dart.dev/tools/pub/package-layout)
- [Writing Package Documentation](https://dart.dev/guides/libraries/writing-package-pages)
- [Semantic Versioning](https://semver.org/)

## ✨ نصائح للنجاح / Success Tips

1. **Documentation واضحة** - اكتب أمثلة واضحة وبسيطة
2. **Screenshots** - أضف صور للـ package في العمل
3. **Example App** - قدم مثال كامل يعمل
4. **Responsive** - رد على issues و pull requests بسرعة
5. **Tests** - أضف unit tests و widget tests
6. **CI/CD** - استخدم GitHub Actions للتحقق التلقائي

---

**جاهز للنشر؟** 🚀

قم بتنفيذ الخطوات أعلاه بالترتيب ولا تنسى:

1. تحديث الروابط في `pubspec.yaml`
2. إنشاء repository على GitHub
3. تسجيل الدخول: `dart pub login`
4. نشر: `flutter pub publish`

**Good luck!** 🎉
