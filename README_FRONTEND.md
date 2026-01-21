# دليل المطور - الواجهة الأمامية (Frontend)
## Social Connect - Dark Edition 📱

> دليل شامل لمطوري الواجهة الأمامية لتطبيق Social Connect المبني بـ Flutter

---

## 📋 نظرة عامة

تطبيق Social Connect هو منصة تواصل اجتماعي شاملة مبنية بـ Flutter، مصممة خصيصاً للعمل على الويب مع واجهة داكنة جذابة. يدعم التطبيق إدارة المستخدمين، المنشورات، المجموعات، الصفحات، والمحادثات الفورية.

---

## 🏗️ البنية التحتية للمشروع

### هيكل الملفات والمجلدات

```
frontend/
├── lib/
│   ├── main.dart                          # نقطة البداية الرئيسية
│   ├── components/                        # المكونات القابلة لإعادة الاستخدام
│   │   ├── admin_item.dart               # عنصر الإدارة
│   │   ├── admins_tab.dart               # تاب الإداريين
│   │   ├── app_bar_button.dart           # زر شريط التطبيق
│   │   ├── buttons/
│   │   │   └── action_button.dart        # أزرار العمليات
│   │   ├── custom_status_button.dart     # زر الحالة المخصص
│   │   ├── custom_text_field.dart        # حقل النص المخصص
│   │   ├── empty_state.dart              # حالة فارغة
│   │   ├── group_settings_card.dart      # بطاقة إعدادات المجموعة
│   │   ├── index.dart                    # ملف التصدير الرئيسي
│   │   ├── join_request_item.dart        # عنصر طلب الانضمام
│   │   ├── loading_state.dart            # حالة التحميل
│   │   ├── member_item.dart              # عنصر العضو
│   │   ├── members_tab.dart              # تاب الأعضاء
│   │   ├── network_image_with_fallback.dart # صورة الشبكة مع احتياطي
│   │   ├── post_card.dart                # بطاقة المنشور
│   │   ├── section_header.dart           # رأس القسم
│   │   ├── settings_tab.dart             # تاب الإعدادات
│   │   ├── social_action_button.dart     # زر العمل الاجتماعي
│   │   ├── user_avatar.dart              # أفاتار المستخدم
│   │   ├── user_card.dart                # بطاقة المستخدم
│   │   └── *.dart                        # مكونات إضافية
│   │
│   ├── constants/                        # الثوابت والمتغيرات العامة
│   │   ├── app_colors.dart               # ألوان التطبيق
│   │   └── figma_style.dart              # أنماط Figma
│   │
│   ├── screens/                          # شاشات التطبيق
│   │   ├── auth/                         # شاشات المصادقة
│   │   │   ├── login_screen_dark.dart    # شاشة تسجيل الدخول
│   │   │   └── register_screen_dark.dart # شاشة التسجيل
│   │   ├── main_screen_dark.dart         # الشاشة الرئيسية
│   │   ├── explore_screen_dark.dart      # شاشة الاستكشاف (الخلاصة)
│   │   ├── profile_screen.dart           # شاشة الملف الشخصي
│   │   ├── profile_edit_screen.dart      # تعديل الملف الشخصي
│   │   ├── create_post_screen.dart       # إنشاء منشور
│   │   ├── comments_screen.dart          # شاشة التعليقات
│   │   ├── groups/                       # شاشات المجموعات
│   │   │   ├── groups_screen.dart        # قائمة المجموعات
│   │   │   ├── view_group_screen.dart    # عرض المجموعة
│   │   │   └── create_group_screen.dart  # إنشاء مجموعة
│   │   ├── pages/                        # شاشات الصفحات
│   │   │   ├── pages_screen.dart         # قائمة الصفحات
│   │   │   └── view_page_screen.dart     # عرض الصفحة
│   │   ├── messages/                     # شاشات الرسائل
│   │   │   ├── messages_list_screen.dart # قائمة المحادثات
│   │   │   ├── chat_screen.dart          # شاشة المحادثة
│   │   │   └── new_conversation_screen.dart # محادثة جديدة
│   │   ├── stories_screen.dart           # شاشة القصص
│   │   ├── search_screen.dart            # شاشة البحث
│   │   └── splash_screen_dark.dart       # شاشة البداية
│   │
│   ├── services/                         # خدمات التطبيق
│   │   ├── api_service.dart              # خدمة API الرئيسية
│   │   ├── auth_service.dart             # خدمة المصادقة
│   │   └── socket_service.dart           # خدمة WebSocket
│   │
│   ├── theme/                           # ملفات التصميم
│   │   ├── app_theme_dark.dart          # التصميم الداكن
│   │   └── app_theme.dart               # التصميم العام
│   │
│   ├── utils/                           # أدوات مساعدة
│   │   └── id_helper.dart               # مساعد معالجة المعرفات
│   │
│   └── widgets/                         # الودجيتات المخصصة
│       ├── animated_post_card.dart      # بطاقة منشور متحركة
│       ├── glass_card.dart              # بطاقة زجاجية
│       ├── glassmorphic_card.dart       # بطاقة زجاجية متقدمة
│       ├── gradient_button_dark.dart    # زر متدرج داكن
│       ├── gradient_button.dart         # زر متدرج عام
│       ├── post_card_dark.dart          # بطاقة منشور داكنة
│       └── story_circle.dart            # دائرة القصة
│
├── assets/                              # الملفات الثابتة
│   └── images/                          # الصور
├── pubspec.yaml                        # إعدادات المشروع
└── README.md                           # هذا الملف
```

---

## 📦 المكتبات والتبعيات

### المكتبات الأساسية

| المكتبة | الإصدار | الوصف |
|---------|----------|--------|
| **Flutter SDK** | `>=3.0.0 <4.0.0` | إطار العمل الأساسي |
| **Dart SDK** | `>=3.0.0 <4.0.0` | لغة البرمجة |

### مكتبات HTTP والتواصل

| المكتبة | الإصدار | الاستخدام |
|---------|----------|-----------|
| **http** | `^1.1.0` | طلبات HTTP الأساسية |
| **dio** | `^5.4.0` | HTTP متقدم لرفع الملفات |
| **socket_io_client** | `^2.0.3+1` | اتصال WebSocket |

### إدارة الحالة والتخزين

| المكتبة | الإصدار | الاستخدام |
|---------|----------|-----------|
| **provider** | `^6.1.1` | إدارة الحالة العالمية |
| **shared_preferences** | `^2.2.2` | تخزين محلي |

### مكتبات الواجهة

| المكتبة | الإصدار | الاستخدام |
|---------|----------|-----------|
| **cupertino_icons** | `^1.0.6` | أيقونات iOS |
| **cached_network_image** | `^3.3.0` | تحميل وتخزين الصور |

### مكتبات الملفات والوسائط

| المكتبة | الإصدار | الاستخدام |
|---------|----------|-----------|
| **image_picker** | `^1.0.7` | اختيار الصور من الجهاز |
| **file_picker** | `^6.1.1` | اختيار الملفات |
| **video_player** | `^2.8.2` | تشغيل الفيديو |

---

## 🏛️ نمط التصميم (Architecture Pattern)

### MVVM مع Provider

يستخدم التطبيق نمط **MVVM (Model-View-ViewModel)** مع **Provider** لإدارة الحالة:

```
📱 View (الشاشات)
    ↓ Provider
🎯 ViewModel (الخدمات)
    ↓ API/Repository
🗄️ Model (البيانات)
```

### تفاصيل النمط:

#### **1. View Layer (الشاشات)**
- **مسؤولية**: عرض البيانات واستقبال تفاعلات المستخدم
- **ملفات**: `screens/*.dart`
- **مثال**: `ExploreScreenDark`, `ProfileScreen`

#### **2. ViewModel Layer (الخدمات)**
- **مسؤولية**: منطق العمل وإدارة الحالة
- **ملفات**: `services/*.dart`
- **مثال**: `AuthService`, `ApiService`

#### **3. Model Layer (البيانات)**
- **مسؤولية**: تمثيل البيانات والتحقق من الصحة
- **ملفات**: DTOs و Models
- **مثال**: User models, API responses

---

## 🔧 إجراءات التثبيت والتشغيل

### متطلبات النظام

- **Flutter**: `>=3.0.0`
- **Dart**: `>=3.0.0`
- **Node.js**: `>=16.0.0` (للباك اند)
- **MongoDB**: `>=5.0`

### خطوات التثبيت

```bash
# 1. استنساخ المشروع
git clone <repository-url>
cd frontend

# 2. تثبيت التبعيات
flutter pub get

# 3. تشغيل الباك اند أولاً
cd ../backend
npm install
npm run start:dev

# 4. تشغيل الفرونت اند
cd ../frontend
flutter run --web-port=8080
```

### متغيرات البيئة

```dart
// في lib/services/api_service.dart
static const String baseUrl = 'http://192.168.1.15:3000/api'; // غيّر حسب عنوان الخادم
```

### أوامر مفيدة

```bash
# تشغيل على الويب
flutter run -d chrome --web-port=8080

# بناء للإنتاج
flutter build web

# تشغيل الاختبارات
flutter test

# تحليل الكود
flutter analyze

# تنسيق الكود
flutter format .
```

---

## 📱 مكونات الواجهة الرئيسية

### 1. نظام المصادقة (Authentication)

#### **AuthService**
```dart
class AuthService extends ChangeNotifier {
  // تسجيل الدخول برمز 70 حرف
  Future<bool> login(String authCode)

  // التسجيل وإنشاء رمز جديد
  Future<bool> register({
    required String username,
    String? firstName,
    String? lastName,
  })

  // تسجيل الخروج
  Future<void> logout()

  // تحديث رمز المصادقة
  Future<void> updateAuthCode()
}
```

#### **تدفق المصادقة:**
1. **التسجيل**: إدخال البيانات → توليد رمز → عرض الرمز
2. **الدخول**: إدخال الرمز → التحقق → إنشاء JWT tokens
3. **البقاء**: حفظ التوكن محلياً مع إمكانية التجديد

### 2. خدمة API (ApiService)

#### **الخصائص الرئيسية:**
- **Base URL**: قابل للتخصيص حسب البيئة
- **JWT Authentication**: تلقائي في كل طلب
- **Token Refresh**: تجديد تلقائي عند الانتهاء
- **Error Handling**: معالجة شاملة للأخطاء

#### **الدوال الأساسية:**
```dart
static Future<Map<String, dynamic>> get(String endpoint)
static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body)
static Future<Map<String, dynamic>> patch(String endpoint, Map<String, dynamic> body)
static Future<void> delete(String endpoint)
```

### 3. إدارة الحالة (State Management)

#### **Provider Pattern:**
```dart
// في main.dart
ChangeNotifierProvider.value(
  value: authService,
  child: const MyApp(),
)

// في أي شاشة
final authService = Provider.of<AuthService>(context);
final user = authService.user;
final isAuthenticated = authService.isAuthenticated;
```

---

## 🎨 نظام التصميم

### الثيم الداكن (Dark Theme)

```dart
// في app_theme_dark.dart
class AppThemeDark {
  static const Color primaryIndigo = Color(0xFF4F46E5);
  static const Color backgroundMain = Color(0xFF0F172A);
  static const Color surfaceCard = Color(0xFF1E293B);

  static ThemeData get theme => ThemeData(
    brightness: Brightness.dark,
    primaryColor: primaryIndigo,
    scaffoldBackgroundColor: backgroundMain,
    // ... إعدادات أخرى
  );
}
```

### مكونات التصميم الأساسية

#### **الألوان:**
- **Primary**: Indigo (#4F46E5)
- **Background**: Dark Navy (#0F172A)
- **Surface**: Slate (#1E293B)
- **Text**: Light colors for contrast

#### **الخطوط:**
- **Primary Font**: Poppins
- **Fallback**: System fonts

#### **الأشكال:**
- **Border Radius**: Small (12px), Medium (20px), Large (35px)
- **Shadows**: Subtle with blur and offset

---

## 📱 حالات الاستخدام الرئيسية

### 1. تدفق المستخدم الجديد

```mermaid
graph TD
    A[شاشة البداية] --> B[التسجيل]
    B --> C[عرض رمز المصادقة]
    C --> D[نسخ الرمز]
    D --> E[تسجيل الدخول]
    E --> F[الشاشة الرئيسية]
```

### 2. تدفق الاستخدام اليومي

```mermaid
graph TD
    A[تسجيل الدخول] --> B[الشاشة الرئيسية]
    B --> C[الخلاصة - Explore]
    C --> D[الملف الشخصي]
    D --> E[تعديل الملف]
    B --> F[إنشاء منشور]
    F --> G[مشاركة]
```

### 3. تدفق المجموعات والصفحات

```mermaid
graph TD
    A[الشاشة الرئيسية] --> B[المجموعات]
    B --> C[إنشاء مجموعة]
    C --> D[إدارة المجموعة]
    A --> E[الصفحات]
    E --> F[إنشاء صفحة]
    F --> G[إدارة الصفحة]
```

---

## 🛠️ نصائح التصحيح (Debugging Tips)

### 1. تسجيل الدخول والتوكن

```dart
// في AuthService
print('Login error: $e');
print('Token: ${await ApiService.getToken()}');
```

### 2. طلبات API

```dart
// في ApiService
print('Request: $endpoint');
print('Response: $response');
```

### 3. أخطاء الشبكة

```dart
try {
  final response = await ApiService.get('/posts');
} catch (e) {
  print('Network error: $e');
  // عرض رسالة للمستخدم
}
```

### 4. مشاكل التصميم

```dart
// في أي ودجيت
LayoutBuilder(
  builder: (context, constraints) {
    print('Width: ${constraints.maxWidth}');
    print('Height: ${constraints.maxHeight}');
    return Container();
  },
)
```

### 5. مشاكل الحالة

```dart
// في Provider
@override
void notifyListeners() {
  print('State changed: $user');
  super.notifyListeners();
}
```

---

## 🔒 الأمان والخصوصية

### 1. تخزين التوكن محلياً

```dart
// في ApiService
static Future<String?> getToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('auth_token');
}
```

### 2. تجديد التوكن تلقائياً

```dart
// في ApiService.get()
if (response.statusCode == 401) {
  // محاولة التجديد
  await ApiService.refreshToken(refreshToken!);
  // إعادة المحاولة
}
```

### 3. تنظيف البيانات الحساسة

```dart
// في AuthService.logout()
await ApiService.deleteToken();
// تنظيف البيانات المحلية
```

---

## 🚀 الأداء والتحسين

### 1. تحميل الصور

```dart
// استخدام CachedNetworkImage
CachedNetworkImage(
  imageUrl: imageUrl,
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
)
```

### 2. إدارة الذاكرة

```dart
// في StatefulWidget
@override
void dispose() {
  _controller.dispose(); // تنظيف controllers
  super.dispose();
}
```

### 3. تحسين إعادة البناء

```dart
// استخدام const constructors
const Text('Hello World');

// استخدام const widgets
const SizedBox(height: 16);
```

---

## 📚 المراجع والموارد

### روابط مفيدة

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language](https://dart.dev/)
- [Provider Package](https://pub.dev/packages/provider)
- [Material Design](https://material.io/design)

### أنماط التصميم المستخدمة

- **MVVM**: Model-View-ViewModel
- **Provider**: لإدارة الحالة
- **Repository**: للوصول للبيانات
- **Observer**: للتحديثات التلقائية

### معايير الجودة

- **Linting**: استخدام `flutter_lints`
- **Testing**: وحدات اختبار شاملة
- **Documentation**: تعليقات واضحة
- **Performance**: تحسين مستمر للأداء

---

## 👥 دليل المساهمة

### إضافة ميزة جديدة

1. **التخطيط**: مناقشة المتطلبات
2. **التطوير**: كتابة الكود مع الاختبارات
3. **المراجعة**: فحص الكود
4. **الدمج**: دمج التغييرات

### معايير الكود

```dart
// استخدم هذا النمط
class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // تنفيذ الودجيت
    );
  }
}
```

### تسمية الملفات

- **screens**: `*_screen.dart`
- **widgets**: `*_widget.dart`
- **services**: `*_service.dart`
- **models**: `*_model.dart`

---

## 🐛 حل المشاكل الشائعة

### 1. مشاكل الاتصال بالباك اند

```dart
// تحقق من عنوان الخادم في api_service.dart
static const String baseUrl = 'http://192.168.1.15:3000/api';
```

### 2. مشاكل التوكن

```dart
// تنظيف التوكن المخزن
await SharedPreferences.getInstance().then((prefs) {
  prefs.remove('auth_token');
  prefs.remove('refresh_token');
});
```

### 3. أخطاء البناء

```bash
# تنظيف المشروع
flutter clean
flutter pub get

# إعادة بناء
flutter run
```

---

## 📈 خطط التطوير المستقبلية

### الميزات القادمة

- [ ] **Push Notifications**: إشعارات فورية
- [ ] **Offline Mode**: وضع عدم الاتصال
- [ ] **Multi-language**: دعم اللغات المتعددة
- [ ] **Dark/Light Theme Toggle**: تبديل الثيم
- [ ] **Advanced Search**: بحث متقدم
- [ ] **Video Posts**: منشورات الفيديو

### تحسينات الأداء

- [ ] **Lazy Loading**: تحميل تدريجي
- [ ] **Caching**: تخزين ذكي
- [ ] **Image Optimization**: تحسين الصور
- [ ] **Bundle Size**: تقليل حجم التطبيق

---

*تم إنشاء هذا الدليل بواسطة فريق تطوير Social Connect - Dark Edition* 🏗️