# LastAwake - II
## آخر من ينام · الجناح المنسي
إصدار 2.4 لأجهزة ويندوز 64 بت. شغّل ملف اللعبة مباشرة أو فك ضغط الأرشيف أولاً. ملف التشغيل مستقل وغير موقّع رقمياً. فيه أضواء متقطّعة، أصوات مفاجئة ومشاهد دم. للمستخدمين الذين يتأثرون بالوميض، تتوفر خيارات لإيقاف نبضات الشاشة وحبيبات الصورة، لكن بعض الإضاءة تظل متقطّعة.

- يبدأ هذا الإصدار بحفظ منفصل. لم تتغيّر ملفات الإصدارات السابقة.
- تحرّك بمفاتيح WASD وانظر بالفأرة. استخدم Shift للركض و C أو Ctrl للانحناء و E أو الزر الأيسر للتفاعل. يمكن تخطّي المقدّمة بالمسافة.
- ابدأ بالبحث عن المصباح قرب الكرسي المكسور. اضغط F لتشغيله. افتح الحقيبة بزر Tab، واختر الأداة ثم اضغط «استخدام». يمكنك التبديل أيضاً بالأرقام 1 و2 و3 أو عجلة الفأرة.
- اضغط H لتلميح عن خطوتك الحالية. اختر «أرشدني للمكان» لتمييز الباب أو العنصر التالي لمدة 32 ثانية، أو «اكشف الحل» لمعرفة الحل. يمكنك طلب التلميح من داخل الألغاز. تتوفر أدلّتك في الحقيبة. لا توجد شاشة خريطة.
- بعد جناح النوم، اعبر إلى الأرشيف. على يمين المدخل الدرج المؤدي إلى الاستقبال A04. عند الطرف الآخر على اليسار ينزل الدرج إلى الممر الزجاجي نحو التعقيم B04. يمكنك البدء بأي جناح. تحدّد قراراتك ما سيحدث في النهاية.
- شريط العاملين وبطاقة الموظف من المقتنيات الاختيارية. يمكنك إنهاء القصة بدونهما.
- يفتح Esc الخيارات. يحفظ F5 في الخانة الثالثة. يُحفظ التقدّم تلقائياً مع المهمات، وكل 22 ثانية أثناء الاستكشاف الآمن على أرض ثابتة خارج المطاردة.
- الميكروفون مغلق افتراضياً. لا يحتاجه إنهاء اللعبة. اختبره من الإعدادات، واختر جهاز الإدخال. اضغط المعايرة والتزم الصمت ثلاث ثوانٍ. أثناء اللعب في الجناحين يتتبّع المؤشر مستوى صوتك. الخط الذهبي هو عتبة الانتباه. عندما تتجاوزها يسمع الطبيب موقع الصوت، ثم يعود إلى دوريته. يظل بإمكانه سماع الركض حتى والميكروفون مغلق. تُقاس الشدّة محلياً فقط. لا تُحفظ عينات صوتك ولا تُرسل. جرّب سمّاعات الرأس، وراجع إذن الميكروفون لتطبيقات سطح المكتب في ويندوز إذا لم يتحرك المؤشر.
- الدقّة الديناميكية مغلقة افتراضياً. اختر «جهاز ضعيف» لتفعيلها مع خفض مؤثرات الرسوم. مرّر الفأرة فوق علامة الاستفهام بجانب الخيار لقراءة شرحه.
- اللعب الشخصي غير التجاري فقط في هذه النسخة بسبب ترخيص نموذج الصوت العربي.

## Windows build 2.4
Run the standalone unsigned x64 executable. English is available on the title screen. Flashing lights, loud audio, horror and blood. Use WASD, Shift, C or Ctrl to lower the view, E or left click, F, Tab, number keys 1–3, mouse wheel, H for context help, Space to skip the opening, Esc to pause. F5 replaces manual slot 3. Safe exploration autosaves every 22 seconds with additional milestones. Start a new game, previous releases use different saves.

Find the flashlight near the broken chair. After the ward, take the right stairs at the archive entrance to Reception or the stairs on the far left across the glass bridge to Sterilization. H can mark the next doorway. The optional staff items are separate from the investigation. Inventory contains a 3D preview and collected evidence.

Optional microphone is off by default. When enabled on the mic settings page or in the two listening zones, a muted audio bus measures short-lived sample amplitudes locally. No microphone audio goes to disk or the network. The gold marker is the threshold. Headphones are recommended. The doctor can also hear running. Dynamic resolution is optional and disabled by default.

## Project
Open game/project.godot in Godot 4.4.1 Standard. Let the editor finish importing art, audio and fonts. F5 runs main.tscn. Install 4.4.1 Windows templates and configure rcedit for Windows application metadata and ICO resources. On Linux, configure Wine for rcedit. Use the Windows Desktop preset with embedded PCK. The provided executable uses the stock 4.4.1 template with Windows resources customized before packing. No add-ons, servers or voice models are needed.
```
godot --import
godot --headless --export-release "Windows Desktop" ../LastAwake-II-Night.exe
```
The world is built from main.gd at runtime. See PLAN and LINKS for room footprints and doorways, fit_lights, install and island for fixtures, group_solids for static rendering batches, clue_point and hint_lines for guidance and listener_tick for hearing. Save data goes under %APPDATA%/Godot/app_userdata/LastAwake - II with the II24- prefix. Dialogue is in lines.json, speech, roles.json and mouth.json. Animation uses baked channels from curves.json and the glTF rigs. Source extras are separate from the Godot project.

See licenses/ATTRIBUTION.txt and licenses/ARABIC-VOICE.txt. Personal noncommercial use only for this edition. Replace the Arabic voice tracks or obtain additional permission before considering commercial publication. Check third-party asset and attribution terms separately.
