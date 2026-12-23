# LastAwake - II

## آخر طلب نقل · v1.3.0

**فكرة وإخراج Ram Suleiman**

في تسجيل الممرّضة صوت باب يفتح. في صورة الكاميرا، الباب ما زال مغلقًا. عُد إلى جناح ١٤ واعرف من كان هناك ليلة نقل أخيك نادر.

ابحث عن الأدلة بنفسك، من الصمام المفقود في المغسلة إلى الصورة السالبة في مختبر المشرحة. تتقدم القصة بأفعالك، ويمكنك الوصول إلى ثلاث نهايات. ابدأ **لعبة جديدة** لخوض المسار كاملًا. يمكنك استكمال حفظ قديم وسيتجاوز بعض الألغاز المضافة.

[ويندوز x64](https://github.com/onyxx-sy/LastAwake-II/releases/tag/v1.3.0) · [أندرويد ARM64](https://github.com/onyxx-sy/LastAwake-II/releases/tag/android-v1.3.0) · [دليل اللعب والتحكم](game/README.md) · [سجل التحديثات](CHANGELOG.md)

![شاشات المراقبة داخل غرفة الأمن](docs/security.jpg)

![قاعة التشريح والبرادات في المشرحة](docs/mortuary.jpg)

![خزانة القبول](docs/admissions.jpg)

![مباني المدينة من داخل الجناح](docs/city.jpg)

## اللعب على ويندوز

- اختر ملفًا واحدًا من صفحة الإصدار. ملف `.7z` أصغر حجمًا ويحتاج إلى فك الضغط، وملف `.exe` يعمل مباشرة على Windows x64. ملف التشغيل غير موقّع رقميًا.
- اختر العربية أو الإنجليزية من القائمة. تظهر المهمة أعلى اليمين. اضغط **H** للتوجيه و**Tab** للحقيبة و**R** لمراجعة ما تمسكه من أوراق. تُسمع التسجيلات مرة واحدة.
- الميكروفون اختياري ومغلق افتراضيًا. عند تفعيله تقيس اللعبة مستوى الصوت محليًا من دون حفظ تسجيلات أو إرسالها.
- تحتوي اللعبة على مشاهد رعب ودماء وأضواء وامضة وأصوات مفاجئة.

## اللعب على أندرويد

حمّل ملف APK من [إصدار الهاتف](https://github.com/onyxx-sy/LastAwake-II/releases/tag/android-v1.3.0) لأجهزة Android ARM64 التي تدعم OpenGL ES 3.0. العب بالعرض، واسحب على اليسار للمشي وعلى اليمين للنظر. اضغط على صورة الغرض لحمله أو افتح الحقيبة. يدعم قارئ الأوراق التكبير بإصبعين. لا يحتاج التطبيق إلى الميكروفون أو الاتصال بالإنترنت.

![التحكم باللمس وشريط المقتنيات](docs/android.jpg)

## العمل على المشروع

افتح [game/project.godot](game/project.godot) في **Godot 4.4.1 Standard**. انتظر اكتمال استيراد الملفات، ثم اضغط **F5**. لا تحتاج إلى Blender لتشغيل اللعبة.

| المسار | المحتوى |
| --- | --- |
| [game/](game/) | المشروع وكود اللعبة والمشاهد والصوت والرسوم |
| [extras/](extras/README.md) | ملفات Blender وأدوات التحريك والاختبارات |
| [game/licenses/](game/licenses/) | حقوق الأصول وشروط استخدامها |
| [docs/RELEASING.md](docs/RELEASING.md) | ترقيم التحديثات ونشرها |

هذه النسخة للاستخدام الشخصي غير التجاري وفق [شروط الصوت العربي](game/licenses/ARABIC-VOICE.txt). راجع [حقوق بقية الأصول](game/licenses/ATTRIBUTION.txt) قبل إعادة التوزيع.

## English

LastAwake - II is a bilingual first-person psychological horror game. Explore four floors, recover physical evidence and uncover three endings. Created and directed by Ram Suleiman. Progress is driven by evidence and actions. Start a new game for the full investigation. Older saves can skip some steps. The optional microphone measures volume locally and starts disabled. Expect flashing lights, sudden sounds and blood.

On Android ARM64, install the signed APK from the [Android release](https://github.com/onyxx-sy/LastAwake-II/releases/tag/android-v1.3.0). See [touch controls](game/README.md) and [mobile build steps](extras/README.md). Android uses movement noise and requires no microphone access.

On Windows x64, choose the smaller 7z archive or the standalone unsigned executable from [Releases](https://github.com/onyxx-sy/LastAwake-II/releases). To run the source, import `game/project.godot` with Godot 4.4.1 Standard and press **F5** after import. See the [player and build guide](game/README.md) and [animation and test notes](extras/README.md).

Personal, noncommercial use only for this edition. See [asset credits](game/licenses/ATTRIBUTION.txt) and [Arabic voice terms](game/licenses/ARABIC-VOICE.txt).
