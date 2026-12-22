# LastAwake - II

لعبة رعب نفسي وألغاز بمنظور الشخص الأول. تصحو في جناح مظلم، وبجوار كرسي مكسور أول أداة تحتاجها. استكشف الممرات، واجمع الأدلة، وانتبه لما يسمعه الطبيب. للعبة ثلاث نهايات.

[الإصدارات على GitHub](https://github.com/onyxx-sy/LastAwake-II/releases) · [دليل اللعب والتحكم](game/README.md) · [سجل التحديثات](CHANGELOG.md)

![لقطات من اللعبة والقائمة الرئيسية](docs/preview.jpg)

## اللعب على ويندوز

- اختر ملفًا واحدًا من صفحة الإصدار. ملف `.7z` أصغر حجمًا ويحتاج إلى فك الضغط، وملف `.exe` يعمل مباشرة على Windows x64. ملف التشغيل غير موقّع رقميًا.
- اختر العربية أو الإنجليزية من القائمة. اضغط **H** للتلميح و**Tab** لفتح الحقيبة.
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

LastAwake - II is a first-person psychological horror game with Arabic and English dialogue, environmental puzzles and three endings. The optional microphone measures volume locally and starts disabled. Expect flashing lights, sudden sounds and blood.

On Windows x64, choose the smaller 7z archive or the standalone unsigned executable from [Releases](https://github.com/onyxx-sy/LastAwake-II/releases). To run the source, import `game/project.godot` with Godot 4.4.1 Standard and press **F5** after import. See the [player and build guide](game/README.md) and [animation and test notes](extras/README.md).

Personal, noncommercial use only for this edition. See [asset credits](game/licenses/ATTRIBUTION.txt) and [Arabic voice terms](game/licenses/ARABIC-VOICE.txt).
