# LastAwake - II

## جناح ١٤ · v1.1.0

عند الثالثة وسبع عشرة دقيقة، اختلف الاسم على سوار المريض عن الاسم في السجل. ابدأ من صالة الانتظار، واتبع أثر الأخوين عبر أربعة مستويات في المستشفى. قراراتك تفتح ثلاث نهايات.

**ابدأ لعبة جديدة عند الانتقال من v1.0.0.** ملفات الحفظ القديمة تبقى منفصلة ومتاحة للإصدار السابق.

[الإصدارات على GitHub](https://github.com/onyxx-sy/LastAwake-II/releases) · [دليل اللعب والتحكم](game/README.md) · [سجل التحديثات](CHANGELOG.md)

![الاستقبال في الطابق الأرضي](docs/reception.jpg)

![قاعة التشريح والبرادات في المشرحة](docs/mortuary.jpg)

## اللعب على ويندوز

- اختر ملفًا واحدًا من صفحة الإصدار. ملف `.7z` أصغر حجمًا ويحتاج إلى فك الضغط، وملف `.exe` يعمل مباشرة على Windows x64. ملف التشغيل غير موقّع رقميًا.
- اختر العربية أو الإنجليزية من القائمة. تظهر المهمة أعلى اليمين. اضغط **H** للتوجيه و**Tab** للحقيبة و**R** لمراجعة ما تمسكه من أوراق أو تسجيلات.
- الميكروفون اختياري ومغلق افتراضيًا. عند تفعيله تقيس اللعبة مستوى الصوت محليًا من دون حفظ تسجيلات أو إرسالها.
- تحتوي اللعبة على مشاهد رعب ودماء وأضواء وامضة وأصوات مفاجئة.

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

LastAwake - II is a bilingual first-person psychological horror game. Explore four floors, recover physical evidence and uncover three endings. Ward 14 uses a separate save set. Start a new game when upgrading from v1.0.0. The optional microphone measures volume locally and starts disabled. Expect flashing lights, sudden sounds and blood.

On Windows x64, choose the smaller 7z archive or the standalone unsigned executable from [Releases](https://github.com/onyxx-sy/LastAwake-II/releases). To run the source, import `game/project.godot` with Godot 4.4.1 Standard and press **F5** after import. See the [player and build guide](game/README.md) and [animation and test notes](extras/README.md).

Personal, noncommercial use only for this edition. See [asset credits](game/licenses/ATTRIBUTION.txt) and [Arabic voice terms](game/licenses/ARABIC-VOICE.txt).
