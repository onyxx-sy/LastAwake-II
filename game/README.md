# LastAwake - II   ·   v1.2.0

## جناح ١٤

**فكرة وإخراج Ram Suleiman**

كيف صار اسم الزائر في سجلّ الوفيات؟ ارجع مع سامر إلى ليلة نقل أخيه نادر. القصة خيالية وتستند إلى فكرة التحقق من أكثر من معلومة لهوية المريض.

للتجربة الكاملة ابدأ **لعبة جديدة**. تبدأ المناوبة لحظة الاستيقاظ، من 03:10 إلى 03:40. كل ثلاث دقائق يصدر نداء في مكان مختلف. يمكنك التحقيق بين النداءات والعودة إلى أي نداء سابق، حتى بعد آخر موعد. اللمبة الصفراء تومض في موقع النداء. لا يفتح الخروج قبل اكتمال التحقيق والنداءات العشرة. اللعب السريع قد يترك وقتًا بين النداءات. تتوقف الساعة في القوائم وأثناء التلميح.

يمكن متابعة حفظ v1.1.0 بالمسار القديم دون إلزامك بإعادة المناوبة. الحفظ التلقائي مشترك بين النسختين. احفظ لعبتك القديمة في خانة يدوية قبل بدء لعبة جديدة إن أردت الاحتفاظ بها.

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
| H | عرض التلميح والنداء التالي أو العودة للعب |
| Esc | إغلاق الورقة أو العودة أو إيقاف اللعب مؤقتًا |
| F5 | الحفظ في الخانة اليدوية الثالثة |
| Space | تخطّي المشهد الافتتاحي |

تظهر المهمة أعلى اليمين. عند فتح الدرج اترك له مساحة ثم انظر إلى داخله. إذا كان درج آخر يحجب الرؤية فأغلقه أولًا. لاستخدام أداة، اخترها من الحقيبة أو بالعجلة، ثم تفاعل مع الهدف. اضغط باستمرار لانتزاع كل مسمار على حدة. حرّك الفأرة لتدوير الورقة والعجلة لتكبيرها، ثم اضغط E لإعادتها.

درج المبنى يخدم القبو B والاستقبال G والعنبر والأرشيف في الطابق الأول والمشرحة في الثاني. عندما تواجه عمود الدرج، اصعد من اليمين وانزل من اليسار. في الأمن، صوّب نحو الزر النحاسي أسفل التلفزيون واضغط E لتغيير القناة. يظهر البث على الزجاج نفسه.

يحفظ التقدم كل ٢٠ ثانية عند الوقوف على الأرض بعيدًا عن الخطر، وعند محطات القصة. قياس صوت الميكروفون اختياري ومغلق افتراضيًا. عند تشغيله يُقاس مستوى الصوت محليًا في جناح المرضى دون تسجيل أو إرسال الصوت. يستطيع الطبيب سماع الركض أيضًا.

## Ward 14

Created and directed by Ram Suleiman. Start a **new game** for the full shift. The story is fictional. It draws on checking multiple patient identifiers during a hospital transfer.

From waking at 03:10 until 03:40, a call becomes available every three minutes of gameplay. Investigate while calls arrive and look for the blinking amber indicator. Missed calls stay available. Menus and hints pause the shift. Leaving requires both the investigation and all ten calls, so fast players may have time between calls. Old v1.1.0 saves follow the earlier route without a new timer. The autosave slot is shared. Use a manual slot to keep your old run before starting a new one.

The game features blood, changing lights, sudden sounds and psychological horror. Windows x64, unsigned. Personal noncommercial use only.

Move with WASD. Shift runs, C or Ctrl crouches, E or left click interacts, F toggles the flashlight. Tab opens your bag. Select a tool using the wheel, number keys or bag before interacting. Hold E or left click on each nail. Step back for a drawer to extend. Close drawers above it if they block your view. R rereads a selected document or replays the recorder. Move the mouse to turn the page, use the wheel to zoom, and press E to put it away. H gives directions. Esc pauses. F5 overwrites manual slot 3. Space skips the opening.

Follow the current objective at the top right. B is Security and Power, G is Reception, 1 holds the ward and records, and 2 houses the mortuary. Face the stair pillar. Go right to climb and left to descend. In Security press E on the brass button beneath a monitor to cycle channels. Watch the actual screens. The game saves every 20 seconds when safe on solid ground and at story milestones. Optional local microphone detection is off by default. In the first-floor ward, the doctor can hear loud sounds and running. No microphone audio is recorded or sent.

## Development

Open game/project.godot in Godot 4.4.1 Standard, let imports finish and press F5. For export, install the matching Windows x64 template and configure rcedit for the icon and Windows version metadata. Use Wine with rcedit on Linux. Export the Windows Desktop preset with the PCK embedded.

```sh
godot --import
godot --headless --export-release "Windows Desktop" ../LastAwake-II-v1.2.0-Windows-x64.exe
```

Campaign saves use the II11- prefix in Godot user data. Settings retain II24-config.json. See licenses/ATTRIBUTION.txt and licenses/ARABIC-VOICE.txt for third-party terms. Replace restricted audio or obtain permission before considering commercial distribution.
