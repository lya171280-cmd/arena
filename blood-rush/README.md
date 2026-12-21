# BLOOD RUSH — قتال ثلاثي الأبعاد لأندرويد (Godot 4.8)

لعبة قتال ثلاثية الأبعاد سريعة الإيقاع للهاتف (وضع أفقي، 60FPS مستهدف)، مبنية
على **Godot 4.8 (محرك Mobile)** ومصنوعة لتُبنى كـ APK عبر GitHub Actions.

## المميزات

- **قتال سريع**: لكمات، ركلات، ضربات ثقيلة، صد (Block)، تفادي (Dodge) بنوافذ
  حصانة، ضربات مضادة (Counter)، وضربات خاصة (Special) بمقياس طاقة.
- **أنيميشن**: مقاتلو العظام (`skeleton_warrior.glb`) يملكون **48 حركة قتالية
  أصلية** (Attack_1/2/3, Block, Hit, Death, Victory...)، وبقية المقاتلين
  يستخدمون نظام حركة إجرائية (Procedural) مع تأثيرات اصطدام واهتزاز كاميرا
  وHit-Stop سينمائي.
- **ذكاء اصطناعي**: آلة حالات بأساليب متعددة (Rushdown / Defensive / Counter /
  Grappler / Boss) مع زمن رد فعل وصعوبة تصاعدية مع الموجات.
- **أوضاع اللعب**: القصة (Arcade)، البقاء (Survival — موجات لا نهائية)،
  تحدي الزعيم، التدريب. بنية `net_sync.gd` جاهزة لإضافة أونلاين لاحقاً.
- **5 حلبات**: معبد قديم، ساحة معركة مهدمة، تحت الأرض، منشأة مستقبلية، عرش
  الجحيم (إضاءة/ضباب/خصائص مختلفة لكل حلبة + عناصر قابلة للاهتدام).
- **أعداء وزعماء**: عظام (Grunt/Berserker/Guard) + الزعيم "THE WARDEN"
  (حجم ×1.45، صحة ×3، نمط Boss).
- **أداء موبايل**: إعدادات جودة (High/Medium/Low) — ظلال، MSAA، مقياس رندر،
  جسيمات. محرك Mobile + ضغط ETC2/ASTC.
- **تحكم متعدد اللمس**: عصا افتراضية + أزرار (Punch/Kick/Heavy/Block/Dodge/
  Special). fallback لوحة مفاتيح (WASD + J/K/L/U/I) للاختبار.
- **صوت**: مؤثرات مركّبة (12 مؤثراً) + موسيقى محيطة + معلق صوتي (TTS).

## الأصول (من FAB_ASSETS_VAULT — رخص موثّقة)

| الأصل | الاستخدام | المصدر |
|---|---|---|
| Warrior / Rogue / Survival / Assassin (FBX) | مقاتلو اللاعبين | `FAB_FREE_local/characters/` |
| SK_Skeleton_Classic.glb (48 clip) | الأعداء + BONE REAPER | Funny Skeletons Classic (rigged+animated) |
| Weapons_FREE (axe/knife.glb), LongSword.fbx | أسلحة مثبتة على عظمة اليد | FAB_FREE_local/weapons + Dark Knight Longsword |
| temple.glb, statue.glb, crates.glb, graves.glb | حلبات + عناصر قابلة للاهتدام | T2/T3 FAB vault |

تفاصيل الرخص: `docs/LICENSES.md`. الملفات الأصلية محفوظة كما هي دون تعديل.

## البناء (APK)

كل عملية `push` تغمس مسار `blood-rush/` تشغّل `.github/workflows/blood-rush-apk.yml`:

1. تنزيل Godot 4.8-stable + قوالب التصدير (مع Cache).
2. فحص `gdlint` لكل سكربتات GDScript (البناء يفشل عند وجود أخطاء).
3. استيراد المشروع وتصدير `blood-rush.apk` (arm64-v8a، موقع موقّع debug).
4. رفع النسخة كـ **Draft Release** باسم `blood-rush-apk-latest` (مرئي
   للمالك فقط ما دام المستودع عاماً — سياسة الخصوصية).

### التثبيت على الجهاز

1. من صفحة Releases (Drafts) حمّل `blood-rush.apk`.
2. فعّل "التثبيت من مصادر غير معروفة" لمتصفح الملفات.
3. شغّل APK وثبّته — يتطلب Android 8+ بدعم Vulkan (محرك Mobile).
   للأجهزة الأقدم يمكن تبديل `rendering_method` إلى `gl_compatibility` في
   `project.godot` وإعادة البناء.

### البناء محلياً (اختياري)

```bash
godot --headless --import blood-rush
godot --headless --path blood-rush --export-debug "Android APK" blood-rush.apk
```

## التحكم

| الإجراء | اللمس | لوحة المفاتيح |
|---|---|---|
| حركة | العصا اليسرى | WASD |
| لكمة / ركلة / ثقيلة | P / K / H | J / K / L |
| صد (محمي) | B | Space |
| تفادي | D | I |
| خاص (طاقة كاملة) | S | U |

## ملاحظات تقنية

- **Blender غير متاح** في بيئة البناء الآلية؛ كل الأنماط استُخدمت بصيغها
  الجاهزة (GLB/FBX) كما هي في الخزنة، والتحويلات تمت عبر خط Godot الرسمي.
- الصوت المؤثرات مركّب برمجياً (`tools/synth_sfx.py`) لأن الخزنة لا تحتوي
  ملفات صوتية إطلاقاً؛ المعلق الصوتي TTS.
- المباريات المحلية حالياً؛ طبقة `net_sync.gd` معزولة جاهزة للربط الشبكي.

## الأداء المستهدف

- 60FPS على أجهزة متوسطة (جودة Medium)، 30-60 على الأجهزة الأقدم (Low).
- ضوء اتجاهي واحد + ظلال قابلة للإطفاء + 12 قناة صوت 3D كحد أقصى.
