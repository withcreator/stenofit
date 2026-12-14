import 'records.dart';

const catalogVersion = 2;
const equipment = {
  'db': 'Dumbbells',
  'bb': 'Barbell',
  'bench': 'Fixed bench',
  'incline': 'Adjustable bench',
  'rack': 'Squat rack',
  'cable': 'Cable machine',
  'band': 'Resistance bands',
  'kb': 'Kettlebell',
  'bar': 'Pull-up bar',
  'dip': 'Dip bars',
  'leg': 'Leg press',
  'ext': 'Leg extension',
  'curl': 'Leg curl',
  'chest': 'Chest press',
  'pulley': 'Lat pulldown',
  'assist': 'Assisted pull-up',
  'add': 'Adductor machine',
  'seat': 'Stable chair',
  'mat': 'Mat',
};
final presets = <Json>[
  {'id': 'gym', 'title': 'Commercial gym', 'gear': equipment.keys.toList()},
  {
    'id': 'home',
    'title': 'Home gym',
    'gear': ['db', 'bench', 'band', 'seat', 'mat'],
  },
  {
    'id': 'travel',
    'title': 'Travel',
    'gear': ['band'],
  },
  {'id': 'body', 'title': 'Bodyweight only', 'gear': <String>[]},
];

const demos = {'curl', 'press', 'squat', 'row', 'push'};

// Stable IDs keep access independent of catalog order, equipment and search.
const freeExerciseIds = {
  'squat',
  'knees',
  'bridge',
  'bird',
  'push',
  'prone',
  'curl',
  'lunge',
  'calf',
  'goblet',
  'floor',
  'row',
  'press',
  'plank',
  'bandrow',
  'pull',
};

class Exercise {
  Exercise(String line) : fields = line.split('|');
  final List<String> fields;
  String get id => fields[0];
  String get name => fields[1];
  List<String> get targets => fields[2].split(' ');
  String get primary => targets.first;
  List<String> get gear => fields[3].isEmpty ? [] : fields[3].split(' ');
  String get category => fields[4];
  String get level => fields[5] == '1' ? 'Beginner' : 'Intermediate';
  String get type => fields[6];
  String get setup => fields[7];
  String get action => fields[8];
  String get mistake => fields[9];
  String get alias => fields.last;
  bool get pro => !freeExerciseIds.contains(id);
  bool availableTo(bool premium) => premium || !pro;
  String? get animation => demos.contains(id) ? id : null;
  String get kit =>
      gear.isEmpty ? 'Bodyweight' : gear.map((g) => equipment[g]).join(' + ');
  bool fits(Set<String> available) => gear.every(
    (g) =>
        available.contains(g) || g == 'bench' && available.contains('incline'),
  );
  bool matches({
    String query = '',
    String? muscle,
    String? difficulty,
    String? movement,
    Set<String>? available,
  }) =>
      (available == null || fits(available)) &&
      (muscle == null || targets.contains(muscle)) &&
      (difficulty == null || difficulty == level) &&
      (movement == null || movement == category) &&
      '$name $alias $kit'.toLowerCase().contains(query.toLowerCase().trim());
}

final catalog = {
  for (final line in _source.trim().split('\n'))
    line.split('|').first: Exercise(line),
};
const _source = """
curl|Dumbbell biceps curl|bi arm|db|Pull|1|load|Stand tall with palms forward.|Bend your elbows and lower slowly.|Swinging through the hips|arm curl
squat|Bodyweight squat|quad glute inner||Squat|1|reps|Set feet about shoulder width apart.|Sit down between your hips and stand through your whole foot.|Heels lifting|air squat
push|Push-up|pec tri delt||Push|1|reps|Place palms just outside shoulder width.|Lower your body as one unit and press the floor away.|Sagging hips|press up
press|Dumbbell shoulder press|delt tri|db|Push|1|load|Hold bells at shoulder height.|Press up with ribs stacked above hips, then lower.|Arching your back|overhead press
row|Dumbbell bent-over row|upper lat bi|db|Pull|2|load|Hinge with soft knees and a long spine.|Draw elbows toward your hips and lower.|Jerking the torso|db row
plank|Forearm plank|abs side||Core|1|time|Set elbows below shoulders.|Maintain a straight line and breathe evenly.|Holding your breath|front bridge
side|Side plank|side abs||Core|2|time|Lie sideways with elbow below shoulder.|Lift hips and hold, then repeat on the other side.|Rolling forward|lateral hold
bridge|Glute bridge|glute ham||Hinge|1|reps|Lie face up with knees bent.|Drive through feet to raise hips, then lower.|Overextending your back|hip lift
lunge|Reverse lunge|quad glute||Squat|1|reps|Stand tall, feet hip width apart.|Step back and lower both knees, then return and alternate.|Front knee falling inward|back lunge
calf|Standing calf raise|calf||Isolation|1|reps|Stand near support.|Rise onto the balls of your feet, then lower slowly.|Bouncing|heel raise
deadbug|Dead bug|abs side||Core|1|reps|Lie face up with knees above hips.|Extend opposite arm and leg, return and alternate.|Back lifting from the floor|alternating reach
bird|Bird dog|lower glute abs||Core|1|reps|Start on hands and knees.|Reach opposite limbs away, return and switch.|Twisting your hips|quadruped reach
knees|Knee push-up|pec tri||Push|1|reps|Support your weight on palms and knees.|Lower chest between hands and press back up.|Bending at the waist|modified push up
wall|Wall sit|quad glute||Squat|1|time|Lean against a stable wall with feet forward.|Slide down to a comfortable height and hold.|Feet sliding|wall squat
prone|Prone W raise|upper trap delt||Pull|1|reps|Lie face down with elbows bent like a W.|Lift arms slightly and draw shoulder blades together.|Lifting the chin|floor w
sumo|Wide squat|inner quad glute||Squat|1|reps|Take a wide stance with toes slightly out.|Bend knees in line with toes and stand.|Forcing depth|sumo squat
goblet|Goblet squat|quad glute|db|Squat|1|load|Cup one dumbbell against your chest.|Lower between hips and push up evenly.|Rounding forward|db squat
rdl|Dumbbell Romanian deadlift|ham glute lower|db|Hinge|2|load|Stand with bells close to thighs.|Push hips back to a comfortable stretch and return.|Rounding your back|db rdl
floor|Dumbbell floor press|pec tri|db|Push|1|load|Lie down with bells above chest.|Lower until upper arms touch down gently and press.|Elbows flaring|floor bench
raise|Lateral raise|delt trap|db|Isolation|1|load|Hold light bells by your sides.|Raise arms out to shoulder height and lower.|Shrugging|side raise
hammer|Hammer curl|bi arm|db|Pull|1|load|Hold bells with palms facing inward.|Bend elbows without rotating wrists and lower.|Swinging|neutral curl
shrug|Dumbbell shrug|trap arm|db|Pull|1|load|Stand with weights at sides.|Lift shoulders straight up and release.|Rolling shoulders|shrugs
wrist|Wrist curl|arm bi|db seat|Isolation|1|load|Sit with forearms supported on thighs, palms up.|Curl wrists through a comfortable arc.|Moving elbows|forearm curl
dbbench|Dumbbell bench press|pec tri delt|db bench|Push|2|load|Lie on a flat bench with feet planted.|Lower bells beside chest and press up.|Dropping weights|flat press
incline|Incline dumbbell press|pec delt tri|db incline|Push|2|load|Set a shallow incline and plant your feet.|Press from upper chest then lower under control.|Excessive arch|incline bench
bench|Barbell bench press|pec tri delt|bb bench rack|Push|2|load|Set safeties and use a spotter.|Lower toward mid chest and press back over shoulders.|Bouncing the bar|flat bench
back|Back squat|quad glute lower|bb rack|Squat|2|load|Set safety arms and rest bar across upper back.|Sit between hips and stand with feet planted.|Knees collapsing|barbell squat
dead|Barbell deadlift|glute ham lower|bb|Hinge|2|load|Set bar over midfoot and brace before lifting.|Stand with the bar close and hinge to return.|Yanking from the floor|conventional deadlift
barrow|Barbell row|lat upper bi|bb|Pull|2|load|Hinge and grip just outside legs.|Draw bar toward abdomen and lower slowly.|Standing up each rep|bent row
barcurl|Barbell curl|bi arm|bb|Pull|1|load|Take a shoulder width underhand grip.|Curl toward chest then lower steadily.|Leaning back|straight curl
pull|Pull-up|lat bi upper|bar|Pull|2|reps|Use a secure bar and overhand grip.|Pull chest toward bar then descend with control.|Kipping|pull up
assist|Assisted pull-up|lat bi|assist|Pull|1|assist|Set assistance before stepping onto the pad.|Pull up smoothly and descend before dismounting carefully.|Releasing the pad suddenly|machine pull
dip|Parallel bar dip|tri pec|dip|Push|2|reps|Support yourself over stable handles.|Bend elbows to a comfortable depth and press back.|Sinking too low|dips
bandrow|Seated band row|upper lat bi|band|Pull|1|reps|Secure an intact band around both shod midfeet.|Pull elbows back and release slowly.|Letting band slip|resistance row
apart|Band pull-apart|upper delt trap|band|Pull|1|reps|Hold an intact band at chest height.|Spread hands apart and return smoothly.|Snapping back|reverse fly
bandcurl|Band curl|bi arm|band|Pull|1|reps|Stand securely on the middle of an intact band.|Curl hands toward shoulders and return.|Moving elbows forward|elastic curl
bandpress|Band chest press|pec tri|band|Push|1|reps|Pass an intact band behind upper back below shoulders.|Press forward and return slowly.|Band riding toward neck|elastic press
kb|Kettlebell deadlift|glute ham|kb|Hinge|1|load|Stand over the handle and hinge down.|Push through the floor to stand and reverse.|Rounding your spine|bell hinge
kbsquat|Kettlebell goblet squat|quad glute|kb|Squat|1|load|Grip the horns close to chest.|Lower smoothly and stand tall.|Weight drifting forward|bell squat
leg|Leg press|quad glute|leg|Squat|1|load|Adjust seat to keep hips supported.|Press the platform away and bend knees smoothly.|Locking knees forcefully|sled press
ext|Leg extension|quad|ext|Isolation|1|load|Align knees with the machine pivot.|Straighten legs and return slowly.|Kicking|knee extension
ham|Seated leg curl|ham|curl|Isolation|1|load|Align knees with pivot and secure thigh pad.|Draw heels down and return smoothly.|Lifting hips|hamstring curl
machine|Machine chest press|pec tri|chest|Push|1|load|Adjust handles to mid chest.|Push away and return until comfortable.|Shoulders rolling forward|seated press
pulley|Lat pulldown|lat bi upper|pulley|Pull|1|load|Secure thighs and grip overhead.|Pull toward upper chest and return slowly.|Pulling behind neck|pulldown
add|Hip adduction|inner|add|Isolation|1|load|Choose a comfortable starting width.|Draw thighs together then open slowly.|Forcing the stretch|adductor
rope|Cable pushdown|tri|cable|Push|1|load|Grip a high pulley attachment with elbows at sides.|Straighten elbows and return slowly.|Swinging shoulders|triceps extension
cablecurl|Cable curl|bi arm|cable|Pull|1|load|Face a low pulley with palms up.|Curl toward shoulders then lower.|Rocking backward|low curl
proface|Face pull|upper delt trap|cable|Pull|2|load|Set rope near eye level and step back.|Draw rope ends beside cheeks and release.|Pushing head forward|high row
profly|Cable fly|pec delt|cable|Push|2|load|Stand between two pulleys with soft elbows.|Bring hands together in a smooth arc.|Overstretching shoulders|crossover
procarry|Suitcase hold|arm side trap|kb|Core|2|time|Pick up one bell using a controlled hinge.|Hold at your side without tilting, then switch.|Leaning away|offset hold
""";
