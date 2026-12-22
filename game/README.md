# LastAwake - II   ·   v1.1.0

## جناح ١٤

ابدأ **لعبة جديدة** مع هذا الإصدار. للحملة الجديدة ملفات حفظ مستقلة ولا تُحذف ملفات الإصدار السابق. تدور القصة حول سوارين اختلطا ليلة دخول أخوين إلى المستشفى.

تتضمن اللعبة رعبًا نفسيًا ودماء وإضاءة متغيرة وأصواتًا مفاجئة. ملف ويندوز x64 غير موقّع رقميًا. هذه النسخة للاستخدام الشخصي غير التجاري.

### التحكم

| المفاتيح | الاستخدام |
| --- | --- |
| WASD و Shift | المشي والركض |
| Ctrl أو C | الانحناء للنظر أسفل الأثاث |
| E أو زر الفأرة الأيسر | التفاعل مع الغرض الذي تصوّب عليه |
| F | تشغيل المصباح وإطفاؤه |
| Tab أو عجلة الفأرة | فتح الحقيبة أو التبديل بين مقتنياتك |
| R | إعادة قراءة الورقة أو تشغيل التسجيل المحدد |
| H | توجيه إضافي للمهمة الحالية |
| Esc | إغلاق الورقة أو العودة أو إيقاف اللعب مؤقتًا |
| F5 | الحفظ في الخانة اليدوية الثالثة |
| Space | تخطّي المشهد الافتتاحي |

تظهر المهمة أعلى اليمين. عند فتح الدرج اترك له مساحة ثم انظر إلى داخله. إذا كان درج آخر يحجب الرؤية فأغلقه أولًا. لاستخدام أداة، اخترها من الحقيبة أو بالعجلة، ثم تفاعل مع الهدف. اضغط باستمرار لانتزاع كل مسمار على حدة. حرّك الفأرة لتدوير الورقة والعجلة لتكبيرها، ثم اضغط E لإعادتها.

درج المبنى يخدم القبو B والاستقبال G والعنبر والأرشيف في الطابق الأول والمشرحة في الثاني. علامة السهم بجانب رقم الطابق تبيّن اتجاه الدرج. يمكنك استكشاف استراحة الموظفين وصالة الزوار وغرفة المراقبة دون اشتراط زيارتها لإكمال القصة.

يحفظ التقدم كل ٢٠ ثانية عند الوقوف على الأرض بعيدًا عن الخطر، وعند محطات القصة. قياس صوت الميكروفون اختياري ومغلق افتراضيًا. عند تشغيله يُقاس مستوى الصوت محليًا في جناح المرضى دون تسجيل أو إرسال الصوت. يستطيع الطبيب سماع الركض أيضًا.

## Ward 14

Start a **new game**. This campaign uses separate saves and leaves the previous edition intact. The game features blood, changing lights, sudden sounds and psychological horror. Windows x64, unsigned. Personal noncommercial use only.

Move with WASD. Shift runs, C or Ctrl crouches, E or left click interacts, F toggles the flashlight. Tab opens your bag. Select a tool using the wheel, number keys or bag before interacting. Hold E or left click on each nail. Step back for a drawer to extend. Close drawers above it if they block your view. R rereads a selected document or replays the recorder. Move the mouse to turn the page, use the wheel to zoom, and press E to put it away. H gives directions. Esc pauses. F5 overwrites manual slot 3. Space skips the opening.

Follow the current objective at the top right. B is Security and Power, G is Reception, 1 holds the ward and records, and 2 houses the mortuary. The visitors’ lounge, staff break room and viewing room are optional. The game saves every 20 seconds when safe on solid ground and at story milestones. Optional local microphone detection is off by default. In the first-floor ward, the doctor can hear loud sounds and running. No microphone audio is recorded or sent.

## Development

Open game/project.godot in Godot 4.4.1 Standard, let imports finish and press F5. For export, install the matching Windows x64 template and configure rcedit for the icon and Windows version metadata. Use Wine with rcedit on Linux. Export the Windows Desktop preset with the PCK embedded.

```sh
godot --import
godot --headless --export-release "Windows Desktop" ../LastAwake-II-v1.1.0-Windows-x64.exe
```

Campaign saves use the II11- prefix in Godot user data. Settings retain II24-config.json. See licenses/ATTRIBUTION.txt and licenses/ARABIC-VOICE.txt for third-party terms. Replace restricted audio or obtain permission before considering commercial distribution.
