cat > /home/claude/gem_crush_doc.js << 'JSEOF'
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell,
  HeadingLevel, AlignmentType, BorderStyle, WidthType, ShadingType,
  LevelFormat, PageBreak
} = require('docx');
const fs = require('fs');

const PU='7C3AED',PUL='EDE9FE',PUD='3B0764';
const TE='059669',TEL='D1FAE5';
const AM='D97706',AML='FEF3C7';
const RD='DC2626',RDL='FEE2E2';
const BL='1D4ED8',BLL='DBEAFE';
const GL='F3F4F6',GM='E5E7EB',GD='374151',GMD='6B7280';
const BK='111827',WH='FFFFFF';

// Candy brand colors
const CNANO_BLUE   = '00AAFF', CNANO_BLUE_L   = 'E0F4FF';
const CNANO_GREEN  = '00CC44', CNANO_GREEN_L  = 'E0FFE8';
const CNANO_PINK   = 'FF1493', CNANO_PINK_L   = 'FFE0EF';
const CNANO_PURPLE = '9900FF', CNANO_PURPLE_L = 'F0E0FF';
const CLOLLY       = 'FF2D78', CLOLLY_L       = 'FFE0EA';
const CSTAR        = '00CCFF', CSTAR_L        = 'E0FAFF';

const bd=(c=GM,s=4)=>({style:BorderStyle.SINGLE,size:s,color:c});
const ab=(c=GM,s=4)=>({top:bd(c,s),bottom:bd(c,s),left:bd(c,s),right:bd(c,s)});
const nb=()=>({top:{style:BorderStyle.NONE,size:0,color:WH},bottom:{style:BorderStyle.NONE,size:0,color:WH},left:{style:BorderStyle.NONE,size:0,color:WH},right:{style:BorderStyle.NONE,size:0,color:WH}});

const r=(t,o={})=>new TextRun({text:t,font:'Arial',...o});
const b=(t,o={})=>r(t,{bold:true,...o});
const bc=(t,c,o={})=>r(t,{bold:true,color:c,...o});
const col=(t,c,o={})=>r(t,{color:c,...o});
const p=(ch,o={})=>new Paragraph({children:Array.isArray(ch)?ch:[ch],...o});
const sp=(be=120,af=60)=>p([r('')],{spacing:{before:be,after:af}});

const cell=(ch,o={})=>new TableCell({children:Array.isArray(ch)?ch:[ch],margins:{top:100,bottom:100,left:140,right:140},...o});
const hc=(t,bg=PU,tc=WH,w=2340)=>cell([p([bc(t,tc,{size:20})])],{shading:{fill:bg,type:ShadingType.CLEAR},borders:ab(bg,2),width:{size:w,type:WidthType.DXA}});
const dc=(ch,bg=WH,w=2340,brd=ab())=>cell(
  Array.isArray(ch)?ch:[p([typeof ch==='string'?col(ch,GD,{size:18}):ch])],
  {shading:{fill:bg,type:ShadingType.CLEAR},borders:brd,width:{size:w,type:WidthType.DXA}}
);

const sec=(t)=>[
  sp(280,0),
  new Paragraph({heading:HeadingLevel.HEADING_1,children:[bc(t,WH,{size:28})],shading:{fill:PUD,type:ShadingType.CLEAR},border:{bottom:bd(PU,6)},indent:{left:160,right:160},spacing:{before:0,after:0}}),
  sp(60,0),
];
const sub=(t)=>[
  sp(180,0),
  new Paragraph({heading:HeadingLevel.HEADING_2,children:[bc(t,PUD,{size:24})],border:{bottom:bd(PU,4)},spacing:{before:0,after:60}}),
  sp(40,0),
];
const ssub=(t)=>[
  sp(100,0),
  new Paragraph({heading:HeadingLevel.HEADING_3,children:[bc(t,GD,{size:22})],spacing:{before:0,after:40}}),
];

const code=(lines)=>{
  const rows=lines.map(line=>new TableRow({children:[new TableCell({children:[new Paragraph({children:[new TextRun({text:line||' ',font:'Courier New',size:17,color:PU})],spacing:{before:18,after:18}})],borders:nb(),margins:{top:30,bottom:30,left:200,right:200}})]}));
  return new Table({width:{size:9360,type:WidthType.DXA},columnWidths:[9360],rows,borders:ab(PUL,4),shading:{fill:'F5F3FF',type:ShadingType.CLEAR}});
};

const info=(label,text,bg=AML,lc=AM,tc=GD)=>new Table({
  width:{size:9360,type:WidthType.DXA},columnWidths:[1400,7960],
  rows:[new TableRow({children:[
    new TableCell({children:[p([bc(label,lc,{size:18})])],shading:{fill:bg,type:ShadingType.CLEAR},borders:ab(lc,4),margins:{top:100,bottom:100,left:140,right:140},width:{size:1400,type:WidthType.DXA}}),
    new TableCell({children:[p([r(text,{size:18,color:tc})])],shading:{fill:bg,type:ShadingType.CLEAR},borders:ab(lc,4),margins:{top:100,bottom:100,left:140,right:140},width:{size:7960,type:WidthType.DXA}}),
  ]})]
});

const bullet=(t,c=GD)=>new Paragraph({numbering:{reference:'bullets',level:0},children:[r(t,{size:20,color:c})],spacing:{before:40,after:40}});

// Candy color badge cell
const candyCell=(label,main,light,w=1560)=>cell(
  [p([bc(label,WH,{size:18})])],
  {shading:{fill:main,type:ShadingType.CLEAR},borders:ab(main,3),width:{size:w,type:WidthType.DXA}}
);

const doc=new Document({
  numbering:{config:[
    {reference:'bullets',levels:[{level:0,format:LevelFormat.BULLET,text:'•',alignment:AlignmentType.LEFT,style:{paragraph:{indent:{left:560,hanging:280}}}}]},
    {reference:'numbers',levels:[{level:0,format:LevelFormat.DECIMAL,text:'%1.',alignment:AlignmentType.LEFT,style:{paragraph:{indent:{left:560,hanging:280}}}}]},
  ]},
  styles:{
    default:{document:{run:{font:'Arial',size:20,color:BK}}},
    paragraphStyles:[
      {id:'Heading1',name:'Heading 1',basedOn:'Normal',next:'Normal',quickFormat:true,run:{size:28,bold:true,font:'Arial',color:WH},paragraph:{spacing:{before:200,after:100},outlineLevel:0}},
      {id:'Heading2',name:'Heading 2',basedOn:'Normal',next:'Normal',quickFormat:true,run:{size:24,bold:true,font:'Arial',color:PUD},paragraph:{spacing:{before:160,after:80},outlineLevel:1}},
      {id:'Heading3',name:'Heading 3',basedOn:'Normal',next:'Normal',quickFormat:true,run:{size:22,bold:true,font:'Arial',color:GD},paragraph:{spacing:{before:120,after:60},outlineLevel:2}},
    ],
  },
  sections:[{
    properties:{page:{size:{width:12240,height:15840},margin:{top:1000,right:1080,bottom:1000,left:1080}}},
    children:[

      // ══════════════════════════════════════
      // COVER
      // ══════════════════════════════════════
      sp(500,0),
      p([bc('GEM CRUSH',PU,{size:80})],{alignment:AlignmentType.CENTER,spacing:{after:60}}),
      p([bc('Match-3 Candy Crush Style Game',PUD,{size:30})],{alignment:AlignmentType.CENTER,spacing:{after:80}}),
      p([col('Flutter · 100% Offline · Zero Storage · Zero Database · Zero Permissions',GMD,{size:22})],{alignment:AlignmentType.CENTER,spacing:{after:40}}),
      p([col('Lightweight (~8MB APK) · Google AdMob Ready · Android + iOS',GMD,{size:22})],{alignment:AlignmentType.CENTER,spacing:{after:60}}),
      p([col('6 Custom Candy Types · Image-Accurate Designs · CustomPainter Rendered',GMD,{size:20})],{alignment:AlignmentType.CENTER,spacing:{after:300}}),

      // Candy type preview table
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[1560,1560,1560,1560,1560,1560],
        rows:[
          new TableRow({children:[
            candyCell('NANO Blue',   CNANO_BLUE,   CNANO_BLUE_L),
            candyCell('NANO Green',  CNANO_GREEN,  CNANO_GREEN_L),
            candyCell('NANO Pink',   CNANO_PINK,   CNANO_PINK_L),
            candyCell('NANO Purple', CNANO_PURPLE, CNANO_PURPLE_L),
            candyCell('Lollipop',    CLOLLY,       CLOLLY_L),
            candyCell('Sparkle Star',CSTAR,        CSTAR_L),
          ]}),
          new TableRow({children:[
            dc([p([col('3D rounded block\n"nano" lettering\nPearl side dots',GD,{size:16})])],CNANO_BLUE_L,1560,ab(CNANO_BLUE,2)),
            dc([p([col('Lime glow body\n"nano" text\nGlossy highlight',GD,{size:16})])],CNANO_GREEN_L,1560,ab(CNANO_GREEN,2)),
            dc([p([col('Hot pink body\n"nano" bold label\n3D ridge detail',GD,{size:16})])],CNANO_PINK_L,1560,ab(CNANO_PINK,2)),
            dc([p([col('Violet gummy\n"nano" centered\nLight pearl dots',GD,{size:16})])],CNANO_PURPLE_L,1560,ab(CNANO_PURPLE,2)),
            dc([p([col('Stick + pop circle\nSwirl stripes\nTeal arc accent',GD,{size:16})])],CLOLLY_L,1560,ab(CLOLLY,2)),
            dc([p([col('6-pt star shape\nBlue glitter dots\nSparkle tips',GD,{size:16})])],CSTAR_L,1560,ab(CSTAR,2)),
          ]}),
        ],
      }),
      sp(240,0),

      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[2340,2340,2340,2340],
        rows:[
          new TableRow({children:[
            hc('Zero DB',PU,WH,2340),hc('~8MB APK',TE,WH,2340),
            hc('100% Offline',AM,WH,2340),hc('8 Weeks',RD,WH,2340),
          ]}),
          new TableRow({children:[
            dc([p([col('RAM only — no SharedPrefs',GD,{size:17})])],PUL,2340,ab(PU,2)),
            dc([p([col('audioplayers + flutter_animate',GD,{size:17})])],TEL,2340,ab(TE,2)),
            dc([p([col('No internet needed ever',GD,{size:17})])],AML,2340,ab(AM,2)),
            dc([p([col('Play Store ready',GD,{size:17})])],RDL,2340,ab(RD,2)),
          ]}),
        ],
      }),
      sp(400,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 1. OVERVIEW
      // ══════════════════════════════════════
      ...sec('1. Project Overview'),
      p([col('Gem Crush is a Candy Crush-style match-3 puzzle game built in Flutter. Gems are custom-painted candies that match a real candy image: NANO gummy blocks (blue, green, pink, purple), a swirl lollipop, and a blue sparkle star. Players swap adjacent candies on an 8×8 grid to create matches of 3 or more. 100% offline, zero storage — all state lives in RAM.',GD,{size:20})],{spacing:{after:100}}),

      ...sub('1.1 Core Candy Types (from image)'),
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[400,1600,1800,2600,2960],
        rows:[
          new TableRow({children:[hc('#',PU,WH,400),hc('GemType',PU,WH,1600),hc('Visual',PU,WH,1800),hc('Colors',PU,WH,2600),hc('Paint technique',PU,WH,2960)]}),
          ...[
            ['1','nanoBlue',  'NANO gummy block', '#00AAFF → #0055BB','3D rounded rect, "nano" text, pearl dots, gloss highlight'],
            ['2','nanoGreen', 'NANO gummy block', '#00CC44 → #007722','Same as blue with lime gradient, green glow'],
            ['3','nanoPink',  'NANO gummy block', '#FF1493 → #AA0055','Hot pink gradient, white "nano", ridged base'],
            ['4','nanoPurple','NANO gummy block', '#9900FF → #550088','Violet gradient, pearl side accents, gloss top'],
            ['5','lollipop',  'Swirl lollipop',   '#FF2D78 + white',  'Circle with swirl wedges, teal arc, stick, crescent gloss'],
            ['6','sparkStar', 'Glitter star',     '#00AAFF → #0044CC','6-point star, 22 glitter dots, 4-pt sparkle tips, glow'],
          ].map((row,i)=>new TableRow({children:[
            dc(row[0],i%2===0?WH:GL,400),
            dc([p([bc(row[1],PU,{size:18})])],i%2===0?WH:GL,1600),
            dc(row[2],i%2===0?WH:GL,1800),
            dc(row[3],i%2===0?WH:GL,2600),
            dc(row[4],i%2===0?WH:GL,2960),
          ]})),
        ],
      }),
      sp(120,0),

      ...sub('1.2 Core gameplay loop'),
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[560,2000,6800],
        rows:[
          new TableRow({children:[hc('#',PU,WH,560),hc('Step',PU,WH,2000),hc('What happens',PU,WH,6800)]}),
          ...[
            ['1','Tap candy 1','First candy is highlighted with white border ring + 1.12× scale animation'],
            ['2','Tap candy 2','If adjacent (up/down/left/right), candies swap positions'],
            ['3','Match check','Engine scans for 3+ same-type candies in any row or column'],
            ['4','No match','Swap reverts — source gem plays shake animation via TweenSequence'],
            ['5','Match found','Matched candies flash (opacity 0), then pop. Score increases. Targets update.'],
            ['6','Gravity','Candies above fall down column-by-column (BoardEngine._applyGravity)'],
            ['7','Refill','Random new candies fall from top to fill null cells'],
            ['8','Cascade','Engine re-checks — chain combos score combo bonus (combo × 10 pts) automatically'],
            ['9','Win check','If all target candies collected → level complete overlay with star rating'],
            ['10','Lose check','If movesLeft == 0 without completing targets → fail overlay + Watch Ad for +5 moves'],
          ].map((row,i)=>new TableRow({children:row.map((t,j)=>dc(t,i%2===0?WH:GL,[560,2000,6800][j]))})),
        ],
      }),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 2. TECH STACK
      // ══════════════════════════════════════
      ...sec('2. Tech Stack'),
      ...sub('2.1 Dependencies'),
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[2800,1800,2000,2760],
        rows:[
          new TableRow({children:[hc('Package',PU,WH,2800),hc('Version',PU,WH,1800),hc('Size impact',PU,WH,2000),hc('Purpose',PU,WH,2760)]}),
          ...[
            ['flutter (SDK)','built-in','0','Core UI, animations, CustomPainter, Canvas API'],
            ['audioplayers','^5.2.1','~300KB','Match sound, win jingle, fail sound'],
            ['flutter_animate','^4.5.0','~150KB','Splash, home, result overlay animations'],
            ['google_mobile_ads','Add in Week 5','+2MB','Banner, interstitial, rewarded ads (optional)'],
          ].map((row,i)=>new TableRow({children:row.map((t,j)=>dc(
            j===3&&i===3?[p([col(t,AM,{size:18})])]:t,
            i%2===0?WH:GL,[2800,1800,2000,2760][j]
          ))})),
        ],
      }),
      sp(80,0),
      info('DESIGN NOTE','All 6 candy types are drawn using Flutter\'s CustomPainter + Canvas API. No external image assets needed for gameplay — all candy visuals are procedurally generated with gradients, paths, and paint effects, keeping the APK tiny.',TEL,TE,GD),
      sp(120,0),

      ...sub('2.2 pubspec.yaml'),
      code([
        'name: gem_crush',
        'description: Match-3 candy crush style puzzle game — offline, zero storage',
        'publish_to: none',
        'version: 1.0.0+1',
        '',
        'environment:',
        '  sdk: ">=3.0.0 <4.0.0"',
        '',
        'dependencies:',
        '  flutter:',
        '    sdk: flutter',
        '  audioplayers: ^5.2.1        # match sound, win jingle',
        '  flutter_animate: ^4.5.0     # splash + overlay animations',
        '  # google_mobile_ads: ^4.0.0 # add in Week 5 before Play Store submit',
        '',
        'dev_dependencies:',
        '  flutter_test:',
        '    sdk: flutter',
        '  flutter_lints: ^3.0.0',
        '',
        'flutter:',
        '  uses-material-design: true',
        '  assets:',
        '    - assets/sounds/',
        '    - assets/images/',
      ]),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 3. FOLDER STRUCTURE
      // ══════════════════════════════════════
      ...sec('3. Complete Folder Structure'),
      code([
        'gem_crush_app/',
        '├── lib/',
        '│   ├── main.dart                       ← App entry, lock portrait, run app',
        '│   ├── theme/',
        '│   │   └── app_theme.dart              ← Colors, dark purple theme',
        '│   ├── models/',
        '│   │   ├── gem_type.dart               ← GemType enum (6 candy types)',
        '│   │   ├── level.dart                  ← Level config (moves, targets, size)',
        '│   │   └── game_state.dart             ← In-RAM state: score, moves, collected',
        '│   ├── data/',
        '│   │   └── levels.dart                 ← All 50 levels hardcoded as constants',
        '│   ├── logic/',
        '│   │   └── board_engine.dart           ← swap, findMatches, clearAndRefill, gravity',
        '│   ├── screens/',
        '│   │   ├── splash_screen.dart          ← Animated splash with floating candies',
        '│   │   ├── home_screen.dart            ← Home with glowing PLAY button',
        '│   │   ├── level_map_screen.dart       ← 5-column level grid, unlock tracking',
        '│   │   └── game_screen.dart            ← Main gameplay + shake + cascade logic',
        '│   └── widgets/',
        '│       ├── candy_painter.dart          ← CustomPainter for all 6 candy types',
        '│       ├── gem_tile.dart               ← Animated candy tile, selection scale',
        '│       ├── gem_grid.dart               ← 8×8 interactive board with flash',
        '│       ├── score_bar.dart              ← Top bar: score, moves, lives, progress',
        '│       ├── target_panel.dart           ← Target candies with count + checkmark',
        '│       └── result_overlay.dart         ← Win/lose overlay with stars + buttons',
        '├── assets/',
        '│   ├── sounds/',
        '│   │   ├── match.mp3                  ← Gem match sound',
        '│   │   ├── win.mp3                    ← Level complete jingle',
        '│   │   └── fail.mp3                   ← Out of moves sound',
        '│   └── images/                        ← Optional sprite overrides',
        '└── pubspec.yaml',
      ]),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 4. DATA MODELS
      // ══════════════════════════════════════
      ...sec('4. Data Models'),

      ...sub('4.1 gem_type.dart — 6 candy types from image'),
      code([
        'enum GemType { nanoBlue, nanoGreen, nanoPink, nanoPurple, lollipop, sparkStar }',
        '',
        'extension GemTypeExt on GemType {',
        '  Color get primaryColor {',
        '    switch (this) {',
        '      case GemType.nanoBlue:   return const Color(0xFF00AAFF);',
        '      case GemType.nanoGreen:  return const Color(0xFF00DD55);',
        '      case GemType.nanoPink:   return const Color(0xFFFF1493);',
        '      case GemType.nanoPurple: return const Color(0xFF9B00FF);',
        '      case GemType.lollipop:   return const Color(0xFFFF2D78);',
        '      case GemType.sparkStar:  return const Color(0xFF00CCFF);',
        '    }',
        '  }',
        '',
        '  String get displayName { /* "Blue", "Green", "Pink", "Purple", "Pop", "Star" */ }',
        '  String get emoji { /* 🔵 🟢 🩷 🟣 🍭 ⭐ — used in target panel */ }',
        '}',
      ]),
      sp(120,0),

      ...sub('4.2 game_state.dart — RAM only'),
      code([
        '// NO SharedPreferences. NO database. Just a Dart class in memory.',
        'class GameState {',
        '  int currentLevel = 1;  // session — resets on app restart',
        '  int lives = 5;',
        '',
        '  int score = 0;         // level — resets on each level start',
        '  int movesLeft = 20;',
        '  Map<GemType, int> targets = {};',
        '  Map<GemType, int> collected = {};',
        '  int combo = 0;',
        '',
        '  bool get levelComplete =>',
        '    targets.entries.every((e) => (collected[e.key] ?? 0) >= e.value);',
        '',
        '  bool get outOfMoves => movesLeft <= 0;',
        '',
        '  void startLevel(Level level) {',
        '    score = 0; movesLeft = level.moves;',
        '    targets = Map.from(level.targets); collected = {}; combo = 0;',
        '  }',
        '',
        '  void recordMatch(List<GemType> gems, {bool isChain = false}) {',
        '    if (isChain) combo++; else combo = 0;',
        '    score += gems.length * 30 + combo * 10;',
        '    for (final gem in gems) collected[gem] = (collected[gem] ?? 0) + 1;',
        '  }',
        '',
        '  void useMove() => movesLeft--;',
        '}',
      ]),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 5. CANDY PAINTER (KEY FILE)
      // ══════════════════════════════════════
      ...sec('5. candy_painter.dart — Custom Candy Rendering'),
      p([col('This is the core visual file. CandyPainter extends CustomPainter and draws each candy type using Flutter\'s Canvas API. No image assets needed — every candy is drawn programmatically to match the reference image.',GD,{size:20})],{spacing:{after:120}}),

      ...sub('5.1 NANO Gummy Block technique'),
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[2400,6960],
        rows:[
          new TableRow({children:[hc('Layer',PU,WH,2400),hc('How it is drawn',PU,WH,6960)]}),
          ...[
            ['Drop shadow','Translated RRect drawn behind main body with dark color + 45% opacity'],
            ['Main body','RRect with LinearGradient (light → main → dark) — gives 3D depth'],
            ['Top gloss','Smaller RRect covering top 40% with white at 42% opacity — glossy candy look'],
            ['Bottom ridge','Small darker RRect at bottom 72%–94% — reinforces 3D underside'],
            ['Outer border','Stroke-only RRect in dark color — defines shape edge'],
            ['"nano" text','TextPainter with bold white text, centered, drop shadow from dark color'],
            ['Pearl dots','Two white circles on left/right edges — signature NANO candy detail'],
          ].map((row,i)=>new TableRow({children:[
            dc([p([bc(row[0],PU,{size:18})])],i%2===0?WH:GL,2400),
            dc(row[1],i%2===0?WH:GL,6960),
          ]})),
        ],
      }),
      sp(100,0),

      ...sub('5.2 Lollipop technique'),
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[2400,6960],
        rows:[
          new TableRow({children:[hc('Layer',PU,WH,2400),hc('How it is drawn',PU,WH,6960)]}),
          ...[
            ['Stick','Brown rounded line from pop center to bottom of tile'],
            ['Stick shine','Thin white semi-transparent line offset left — gives cylindrical look'],
            ['Pop shadow','Circle drawn 1.5px offset — dark pink, 45% opacity'],
            ['Pop base','Solid hot pink circle (#FF2D78)'],
            ['Swirl stripes','4 alternating pie wedges (Path.arcTo), every other one is white 88% — classic lollipop pattern'],
            ['Inner circle','Pink circle at 52% radius to blend swirl center'],
            ['Teal arc','Curved stroke arc in cyan — matches the teal accent in reference image'],
            ['Center dot','Small white circle — candy center detail'],
            ['Crescent gloss','Curved arc stroke off-center top-left, white 55% — glossy sphere highlight'],
          ].map((row,i)=>new TableRow({children:[
            dc([p([bc(row[0],CLOLLY,{size:18})])],i%2===0?WH:GL,2400),
            dc(row[1],i%2===0?WH:GL,6960),
          ]})),
        ],
      }),
      sp(100,0),

      ...sub('5.3 Sparkle Star technique'),
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[2400,6960],
        rows:[
          new TableRow({children:[hc('Layer',PU,WH,2400),hc('How it is drawn',PU,WH,6960)]}),
          ...[
            ['Outer glow','Blurred circle (MaskFilter.blur) in cyan at 22% opacity'],
            ['Star shadow','6-point star path translated +2,+2.5 in dark blue at 45% opacity'],
            ['Star body','6-point star (_starPath) with RadialGradient: light cyan → blue → dark blue'],
            ['Glitter dots','22 white circles at random angles/distances (seeded Random(7)) — glitter effect'],
            ['Top gloss','Second star path draw with LinearGradient top→center: white 40% → transparent'],
            ['Border','Stroke-only star path dark blue at 55% — crisp edge'],
            ['Sparkle tips','4-point star shapes at 3 outer tips — white highlights at extremities'],
          ].map((row,i)=>new TableRow({children:[
            dc([p([bc(row[0],CSTAR,{size:18})])],i%2===0?WH:GL,2400),
            dc(row[1],i%2===0?WH:GL,6960),
          ]})),
        ],
      }),
      sp(100,0),

      ...sub('5.4 candy_painter.dart — paint() entry'),
      code([
        'class CandyPainter extends CustomPainter {',
        '  final GemType type;',
        '  final bool isSelected;',
        '',
        '  const CandyPainter({required this.type, this.isSelected = false});',
        '',
        '  @override',
        '  void paint(Canvas canvas, Size size) {',
        '    switch (type) {',
        '      case GemType.nanoBlue:',
        '        _paintNanoGummy(canvas, size,',
        '          main: Color(0xFF00AAFF), light: Color(0xFF66DDFF), dark: Color(0xFF0055BB));',
        '      case GemType.nanoGreen:',
        '        _paintNanoGummy(canvas, size,',
        '          main: Color(0xFF00CC44), light: Color(0xFF66FF99), dark: Color(0xFF007722));',
        '      case GemType.nanoPink:',
        '        _paintNanoGummy(canvas, size,',
        '          main: Color(0xFFFF1493), light: Color(0xFFFF69B4), dark: Color(0xFFAA0055));',
        '      case GemType.nanoPurple:',
        '        _paintNanoGummy(canvas, size,',
        '          main: Color(0xFF9900FF), light: Color(0xFFCC66FF), dark: Color(0xFF550088));',
        '      case GemType.lollipop:  _paintLollipop(canvas, size);',
        '      case GemType.sparkStar: _paintSparkStar(canvas, size);',
        '    }',
        '    if (isSelected) _paintSelectionRing(canvas, size);',
        '  }',
        '',
        '  @override',
        '  bool shouldRepaint(CandyPainter old) =>',
        '    old.type != type || old.isSelected != isSelected;',
        '}',
      ]),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 6. BOARD ENGINE
      // ══════════════════════════════════════
      ...sec('6. Board Engine'),
      code([
        'typedef Pos = ({int r, int c});',
        '',
        'class BoardEngine {',
        '  final int rows, cols, gemTypes;',
        '  late List<List<GemType?>> board;',
        '  final _rand = Random();',
        '',
        '  BoardEngine({this.rows=8, this.cols=8, this.gemTypes=5}) { _init(); }',
        '',
        '  // Init — retry until no pre-existing matches',
        '  void _init() {',
        '    board = _freshBoard();',
        '    int attempts = 0;',
        '    while (findMatches().isNotEmpty && attempts < 100) {',
        '      board = _freshBoard(); attempts++;',
        '    }',
        '  }',
        '',
        '  // Returns matched cells, or empty list if invalid',
        '  List<Pos> trySwap(int r1, int c1, int r2, int c2) {',
        '    _swap(r1,c1,r2,c2);',
        '    final matches = findMatches();',
        '    if (matches.isEmpty) _swap(r1,c1,r2,c2); // revert',
        '    return matches;',
        '  }',
        '',
        '  // Horizontal + vertical 3+ runs',
        '  List<Pos> findMatches() { ... }',
        '',
        '  // Clear → apply gravity → fill from top → return collected counts',
        '  Map<GemType, int> clearAndRefill(List<Pos> matches) { ... }',
        '',
        '  // Column-by-column: pack non-null gems to bottom',
        '  void _applyGravity() { ... }',
        '',
        '  // Check all possible swaps — if none, board is shuffled',
        '  bool hasAnyValidMove() { ... }',
        '}',
      ]),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 7. GAME SCREEN
      // ══════════════════════════════════════
      ...sec('7. Game Screen — Key Logic'),
      code([
        'class _GameScreenState extends State<GameScreen>',
        '    with SingleTickerProviderStateMixin {',
        '  late BoardEngine engine;',
        '  late GameState state;',
        '  Pos? selected;',
        '  bool busy = false;',
        '  Set<Pos> matchedCells = {};         // flash cells before clearing',
        '',
        '  // Shake animation for invalid swaps',
        '  late AnimationController _shakeCtrl;',
        '  late Animation<double> _shakeAnim;  // TweenSequence: 0→-6→6→-4→4→0',
        '',
        '  void onGemTap(int r, int c) {',
        '    if (busy || showResult) return;',
        '    if (selected == null) { setState(() => selected=(r:r,c:c)); return; }',
        '    final s = selected!; selected = null;',
        '    if ((s.r-r).abs() + (s.c-c).abs() != 1) {   // not adjacent',
        '      setState(() => selected = (r:r,c:c)); return;',
        '    }',
        '    _doSwap(s.r, s.c, r, c);',
        '  }',
        '',
        '  Future<void> _doSwap(int r1,int c1,int r2,int c2) async {',
        '    final matches = engine.trySwap(r1,c1,r2,c2);',
        '    if (matches.isEmpty) { await _shakeCtrl.forward(from:0); return; }',
        '    busy = true; state.useMove(); setState((){});',
        '    await _processMatches(matches, isChain: false);',
        '    busy = false; setState((){}); _checkEnd();',
        '  }',
        '',
        '  Future<void> _processMatches(List<Pos> matches,{required bool isChain}) async {',
        '    setState(() => matchedCells = matches.toSet());  // flash',
        '    await Future.delayed(Duration(milliseconds: 220));',
        '    final collected = engine.clearAndRefill(matches);',
        '    collected.forEach((gem,count) =>',
        '      state.recordMatch(List.filled(count,gem), isChain: isChain));',
        '    setState(() => matchedCells = {});',
        '    await Future.delayed(Duration(milliseconds: 280));',
        '    final next = engine.findMatches();',
        '    if (next.isNotEmpty) await _processMatches(next, isChain: true); // cascade',
        '  }',
        '}',
      ]),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 8. SCREENS
      // ══════════════════════════════════════
      ...sec('8. Screens'),
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[400,1800,4360,1400,1400],
        rows:[
          new TableRow({children:[hc('#',PU,WH,400),hc('Screen',PU,WH,1800),hc('Key elements',PU,WH,4360),hc('Navigation',PU,WH,1400),hc('Status',PU,WH,1400)]}),
          ...[
            ['1','Splash','GEM CRUSH title + floating candies (all 6 types) + loading dots. 2.4s then fade to Home.','→ Home','✓ Done'],
            ['2','Home','GEM / CRUSH gradient title + 6 candy row + pulsing PLAY button (animated glow). Background decor candies.','→ Level Map','✓ Done'],
            ['3','Level Map','5-column grid of level nodes 1–50. Gold border = current level. Purple = unlocked. Gray lock = locked.','Tap → Game','✓ Done'],
            ['4','Game','ScoreBar (score + progress bar + moves + lives), TargetPanel (candies + count), 8×8 GemGrid, shake on invalid.','Win/Lose overlay','✓ Done'],
            ['5','Result overlay','Win: confetti emoji + 3 stars + score + NEXT LEVEL. Lose: sad emoji + score + RETRY + Watch Ad +5 moves.','Next/Retry','✓ Done'],
          ].map((row,i)=>new TableRow({children:[
            dc(row[0],i%2===0?WH:GL,400),
            dc([p([bc(row[1],PUD,{size:18})])],i%2===0?WH:GL,1800),
            dc(row[2],i%2===0?WH:GL,4360),
            dc(row[3],i%2===0?WH:GL,1400),
            dc([p([bc(row[4],TE,{size:18})])],i%2===0?TEL:TEL,1400,ab(TE,2)),
          ]})),
        ],
      }),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 9. LEVELS DATA — ALL 50
      // ══════════════════════════════════════
      ...sec('9. Level Data — All 50 Levels'),
      p([col('All 50 levels are Dart compile-time constants in data/levels.dart. Targets use the 6 candy GemTypes. Difficulty scales from 4 gem types + 2 targets (Easy) up to all 6 types + 4 targets (Hard).',GD,{size:20})],{spacing:{after:120}}),

      ...sub('9.1 Difficulty progression'),
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[1600,1400,1600,1800,2960],
        rows:[
          new TableRow({children:[hc('Levels',PU,WH,1600),hc('Moves',PU,WH,1400),hc('Gem types',PU,WH,1600),hc('Targets',PU,WH,1800),hc('What makes it harder',PU,WH,2960)]}),
          ...[
            {r:'1–10', m:'16–20',g:'4–5',t:'2 candy types', d:'Very easy — few targets, many moves',         c:TE, bg:TEL},
            {r:'11–20',m:'13–15',g:'5–6',t:'2–3 candy types',d:'More targets, fewer moves, all 6 types',     c:AM, bg:AML},
            {r:'21–30',m:'11–13',g:'6',  t:'3 candy types', d:'Higher counts, tighter moves',                c:AM, bg:AML},
            {r:'31–40',m:'10–12',g:'6',  t:'3–4 candy types',d:'High targets, need chain combos',            c:RD, bg:RDL},
            {r:'41–50',m:'10',   g:'6',  t:'3–4 candy types',d:'Expert — very high counts, must combo chain',c:PU, bg:PUL},
          ].map(row=>new TableRow({children:[
            dc([p([bc(row.r,row.c,{size:18})])],row.bg,1600,ab(row.c,2)),
            dc(row.m,row.bg,1400,ab(row.c,2)),
            dc(row.g,row.bg,1600,ab(row.c,2)),
            dc(row.t,row.bg,1800,ab(row.c,2)),
            dc(row.d,row.bg,2960,ab(row.c,2)),
          ]})),
        ],
      }),
      sp(100,0),

      ...sub('9.2 levels.dart sample'),
      code([
        'const List<Level> kLevels = [',
        '  // ── EASY (1–10) ─────────────────────────────────',
        '  Level(number:1,  moves:20, gemTypes:4, scoreGoal:500,',
        '    targets:{GemType.nanoBlue:12, GemType.nanoGreen:10}),',
        '',
        '  Level(number:2,  moves:20, gemTypes:4, scoreGoal:600,',
        '    targets:{GemType.nanoPink:12, GemType.nanoPurple:10}),',
        '',
        '  Level(number:5,  moves:16, gemTypes:5, scoreGoal:900,',
        '    targets:{GemType.nanoBlue:16, GemType.sparkStar:8, GemType.nanoGreen:10}),',
        '',
        '  // ── MEDIUM (11–30) ───────────────────────────────',
        '  Level(number:12, moves:14, gemTypes:6, scoreGoal:1400,',
        '    targets:{GemType.nanoPurple:20, GemType.lollipop:14, GemType.sparkStar:10}),',
        '',
        '  // ── HARD (31–50) ─────────────────────────────────',
        '  Level(number:50, moves:10, gemTypes:6, scoreGoal:5000,',
        '    targets:{GemType.nanoPurple:35, GemType.nanoGreen:32,',
        '             GemType.sparkStar:28, GemType.lollipop:24}),',
        '];',
      ]),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 10. ADMOB
      // ══════════════════════════════════════
      ...sec('10. AdMob — Add in Week 5'),
      p([col('The game launches WITHOUT ads. Add AdMob only when all gameplay is polished and ready for Play Store submission.',GD,{size:20})],{spacing:{after:120}}),

      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[1800,2600,2560,2400],
        rows:[
          new TableRow({children:[hc('Type',PU,WH,1800),hc('Trigger',PU,WH,2600),hc('Player benefit',PU,WH,2560),hc('Est. CPM India',PU,WH,2400)]}),
          ...[
            ['Banner','Home + level map bottom','Always visible, non-intrusive','₹5–15'],
            ['Interstitial','After every 3 completed levels','Natural break','₹20–60'],
            ['Rewarded video','Out of moves → +5 moves','Player CHOOSES to watch — highest earn','₹40–100'],
          ].map((row,i)=>new TableRow({children:row.map((t,j)=>dc(
            j===3?[p([bc(t,TE,{size:18})])]:t,
            i%2===0?WH:GL,[1800,2600,2560,2400][j]
          ))})),
        ],
      }),
      sp(80,0),
      info('STUB IN CODE','The "Watch Ad" button in the lose overlay already calls onWatchAd() which grants +5 moves. Replace this stub with a real rewarded ad load/show call from google_mobile_ads in Week 5.',TEL,TE,GD),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 11. BUILD TIMELINE
      // ══════════════════════════════════════
      ...sec('11. Build Timeline — 8 Weeks'),
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[1400,2200,3760,2000],
        rows:[
          new TableRow({children:[hc('Week',PU,WH,1400),hc('Phase',PU,WH,2200),hc('Tasks',PU,WH,3760),hc('Deliverable',PU,WH,2000)]}),
          ...[
            {w:'Week 1–2',ph:'Core engine ✓',t:'GemType enum (6 candy types), Level model, GameState (RAM), BoardEngine (swap+match+gravity+fill), 50 levels data',d:'Match-3 logic works',c:TE,bg:TEL},
            {w:'Week 3 ✓',  ph:'Candy visuals',t:'candy_painter.dart: NANO gummy (4 colors) + lollipop + sparkle star all drawn with Canvas API, gem_tile + gem_grid',d:'Playable with image-accurate candies',c:TE,bg:TEL},
            {w:'Week 4 ✓',  ph:'All screens',t:'Splash (floating candies + loading dots), Home (glow PLAY button), Level Map (5-col grid, unlock), Game screen (score bar, target panel, shake, cascade, result overlay)',d:'Complete app flow',c:AM,bg:AML},
            {w:'Week 5',  ph:'Polish + AdMob',t:'Add match.mp3 / win.mp3 / fail.mp3 sounds (audioplayers), haptic feedback, google_mobile_ads with test IDs, banner+interstitial+rewarded',d:'50 levels + ads',c:RD,bg:RDL},
            {w:'Week 6',  ph:'Visual polish',t:'Score pop-up animations (+30, +60), confetti on win, combo multiplier display (x2, x3), level complete celebration particles',d:'Feels like Candy Crush',c:RD,bg:RDL},
            {w:'Week 7–8',ph:'Play Store',t:'App icon (512×512), 8 screenshots, store listing, privacy policy URL, replace test AdMob IDs, flutter build appbundle',d:'Live on Play Store',c:PU,bg:PUL},
          ].map(row=>new TableRow({children:[
            dc([p([bc(row.w,WH,{size:18})])],row.c,1400,ab(row.c,2)),
            dc([p([bc(row.ph,row.c,{size:18})])],row.bg,2200,ab(row.c,2)),
            dc(row.t,row.bg,3760,ab(row.c,2)),
            dc([p([bc(row.d,row.c,{size:18})])],row.bg,2000,ab(row.c,2)),
          ]})),
        ],
      }),
      sp(160,0),
      p([new PageBreak()]),

      // ══════════════════════════════════════
      // 12. WHAT CHANGED FROM ORIGINAL SPEC
      // ══════════════════════════════════════
      ...sec('12. Changes from Original Spec'),
      new Table({
        width:{size:9360,type:WidthType.DXA},columnWidths:[2800,3080,3480],
        rows:[
          new TableRow({children:[hc('Item',PU,WH,2800),hc('Original Spec',PU,WH,3080),hc('Actual Implementation',PU,WH,3480)]}),
          ...[
            ['Gem visual','Emoji (🔴🔵🟡) rendered in Text widget','CustomPainter per type — NANO blocks, lollipop, sparkle star from image'],
            ['GemType names','red, blue, yellow, purple, green, orange','nanoBlue, nanoGreen, nanoPink, nanoPurple, lollipop, sparkStar'],
            ['Candy design source','Generic colored shapes','Matched to real candy image provided by user'],
            ['NANO gummy details','Not specified','3D gradient body, "nano" text, pearl side dots, gloss highlight, bottom ridge'],
            ['Lollipop details','Not specified','Stick + swirl circle + teal arc + center dot + crescent gloss'],
            ['Sparkle star details','Not specified','6-pt star path + 22 glitter dots + 3 sparkle tips + radial gradient + glow'],
            ['Selection feedback','White border on AnimatedContainer','White ring via _paintSelectionRing + AnimatedScale 1.12×'],
            ['Match feedback','Instant disappear','200ms opacity flash (matchedCells set) then clear + refill'],
            ['Invalid swap feedback','Shake animation described','TweenSequence 5-stage shake via AnimationController'],
            ['special_gem_logic.dart','In spec','Not yet built — Week 5 scope (striped, wrapped, bomb)'],
            ['Board shuffle','Described','Triggers when hasAnyValidMove() returns false'],
          ].map((row,i)=>new TableRow({children:[
            dc(row[0],i%2===0?WH:GL,2800),
            dc(row[1],i%2===0?WH:GL,3080),
            dc([p([bc(row[2],TE,{size:18})])],i%2===0?TEL:TEL,3480,ab(TE,2)),
          ]})),
        ],
      }),
      sp(200,0),

      // ══════════════════════════════════════
      // FOOTER
      // ══════════════════════════════════════
      p([bc('Gem Crush — Match-3 Flutter Game · Complete Project Document (Updated)',PU,{size:18})],{alignment:AlignmentType.CENTER,border:{top:bd(PUL,6)},spacing:{before:200,after:60}}),
      p([col('v2.0 · 50 Levels · 6 Image-Accurate Candy Types · Zero Storage · Zero DB · Zero Permissions · AdMob Ready',GMD,{size:16})],{alignment:AlignmentType.CENTER}),
    ],
  }],
});

Packer.toBuffer(doc).then(buf=>{
  fs.writeFileSync('/mnt/user-data/outputs/GemCrush_Project_Document.docx',buf);
  console.log('Done!');
}).catch(e=>{console.error(e);process.exit(1);});
JSEOF
node /home/claude/gem_crush_doc.js
