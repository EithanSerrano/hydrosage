import '../models/almanac.dart';

/// Seed almanac content.
///
/// Crop parameters come from manuscript Table 2 (reference optimal parameters
/// for the target Leafy Greens). Conditions follow manuscript Table 3, plus the
/// entries shown in the redesign (Bacterial Leaf Spot, Leaf Scorch). Day counts
/// are typical NFT defaults and are meant to be edited per crop profile.
abstract final class AlmanacData {
  static const crops = <CropProfile>[
    CropProfile(
      id: 'lettuce',
      name: 'Lettuce',
      scientificName: 'Lactuca sativa',
      shortDescription:
          'Annual leaf vegetable. Member of the aster family (Asteraceae).',
      summary: 'Lettuce (Lactuca sativa) is an annual leaf vegetable of the aster family (Asteraceae).',
      overview: 'Most lettuce varieties are eaten fresh and are commonly served as the base of green salads. Lettuce is generally a rich source of vitamins K and A, though nutritional quality varies by variety.\n\nFour botanical varieties of lettuce are cultivated:',
      overviewBullets: [
        'Celtuce, or asparagus lettuce (variety augustana), with narrow leaves and a thick, succulent, edible stem',
        'Head, or cabbage, lettuce (variety capitata), with the leaves folded into a compact head',
        'Leaf, or curled, lettuce (variety crispa), with a rosette of leaves that are curled, finely cut, smooth-edged, or oak-leaved in shape',
        'Cos, or romaine, lettuce (variety longifolia), with smooth leaves that form a tall, oblong, loose head',
      ],
      overviewFooter: 'There are two classes of head lettuce: butterhead types, such as Bibb, with soft heads of thick oily-textured leaves, and crisphead types, such as iceberg, with brittle-textured leaves that form very hard heads under proper temperature conditions.',
      cultivation: [
        'Lettuce is the most common NFT crop because it has a shallow root system, a short cycle and a low, steady EC demand. Keep the solution between pH 5.5 and 6.5 and EC 0.8–1.2 mS/cm for the whole cycle.',
        'Water temperatures above 22 °C reduce dissolved oxygen and raise the risk of root rot and tipburn, so shade the reservoir and channels in warm weather. Loose-leaf and butterhead types are the most forgiving for first-time growers.',
      ],
      parameters: CropParameters(
        airTemp: Range(20, 25),
        waterTemp: Range(18, 22),
        ph: Range(5.5, 6.5),
        ecEarly: Range(0.8, 1.2),
        ecLate: Range(0.8, 1.2),
      ),
      nutrientDemand: NutrientDemand.low,
      daysGerminate: 4,
      daysTransplant: 14,
      daysHarvest: 45,
      image: 'assets/images/lettuce.jpg',
      thumbnail: 'assets/images/lettuce_thumb.jpg',
    ),
    CropProfile(
      id: 'bok_choy',
      name: 'Bok Choy',
      scientificName: 'Brassica rapa subsp. chinensis',
      shortDescription: 'Member of the mustard family (Brassicaceae) that is a variety (chinensis) of Brassica rapa.',
      summary: 'Bok choy is a member of the mustard family (Brassicaceae) and a variety (chinensis) of Brassica rapa.',
      overview: 'Bok choy forms upright clusters of smooth, dark-green leaf blades on thick, crunchy white or pale-green petioles. It does not form a head and is harvested whole or leaf-by-leaf.\n\nCommon types grown in hydroponics:',
      overviewBullets: [
        'Standard white-stemmed bok choy, with broad white petioles',
        'Shanghai or green-stemmed bok choy, with spoon-shaped pale-green petioles',
        'Baby bok choy, harvested young at 15–20 cm',
      ],
      overviewFooter: 'Bok choy tolerates a wider EC range than lettuce and develops visible symptoms quickly when nitrogen, phosphorus or potassium run low, which makes it a good subject for visual diagnosis.',
      cultivation: [
        'Start at EC 1.0–1.4 mS/cm and raise it towards 1.4–2.8 mS/cm as the plant bulks up. Keep pH between 5.5 and 6.5.',
        'Long days and heat can trigger bolting. Keep the air between 20 and 27 °C and harvest promptly once petioles are firm.',
      ],
      parameters: CropParameters(
        airTemp: Range(20, 27),
        waterTemp: Range(18, 22),
        ph: Range(5.5, 6.5),
        ecEarly: Range(1.0, 1.4),
        ecLate: Range(1.4, 2.8),
      ),
      nutrientDemand: NutrientDemand.medium,
      daysGerminate: 3,
      daysTransplant: 14,
      daysHarvest: 45,
      thumbnail: 'assets/images/bok_choy.jpg',
    ),
    CropProfile(
      id: 'spinach',
      name: 'Spinach',
      scientificName: 'Spinacia oleracea',
      shortDescription:
          'Cool-season leafy green of the amaranth family (Amaranthaceae).',
      summary: 'Spinach (Spinacia oleracea) is a cool-season leafy green of the amaranth family (Amaranthaceae).',
      overview: 'Spinach is valued for its iron, folate and vitamin content. It prefers cool conditions and bolts quickly in heat or long days.\n\nLeaf types:',
      overviewBullets: [
        'Savoy, with crinkled, curly leaves',
        'Semi-savoy, with slightly crinkled leaves that are easier to clean',
        'Flat or smooth-leaf, with broad, smooth leaves',
      ],
      overviewFooter: 'Spinach is sensitive to warm nutrient solution, so reservoir temperature control matters more than for most leafy greens.',
      cultivation: [
        'Keep air at 14–18 °C and water at 18–22 °C. pH 5.7–6.8 works well; EC starts around 1.0–1.2 and can rise to 2.6–2.8 mS/cm late in the cycle.',
        'Germination is slow and uneven above 24 °C. Pre-chill seed or germinate in a cool area before transplanting into channels.',
      ],
      parameters: CropParameters(
        airTemp: Range(14, 18),
        waterTemp: Range(18, 22),
        ph: Range(5.7, 6.8),
        ecEarly: Range(1.0, 1.2),
        ecLate: Range(2.6, 2.8),
      ),
      nutrientDemand: NutrientDemand.high,
      daysGerminate: 7,
      daysTransplant: 18,
      daysHarvest: 40,
    ),
    CropProfile(
      id: 'kale',
      name: 'Kale',
      scientificName: 'Brassica oleracea var. sabellica',
      shortDescription:
          'Hardy cabbage-family green with a robust, open canopy.',
      summary: 'Kale (Brassica oleracea var. sabellica) is a hardy member of the cabbage family grown for its edible leaves.',
      overview: 'Kale has a high EC tolerance and a sturdy canopy, which suits vision-based phenotyping and growth forecasting.\n\nPopular varieties:',
      overviewBullets: [
        'Curly kale, with tightly ruffled leaves',
        'Lacinato (Tuscan) kale, with long, blistered blue-green leaves',
        'Red Russian kale, with flat, frilled leaves and purple veins',
      ],
      overviewFooter: 'Leaves can be harvested continuously from the outside in, so a single planting stays productive for many weeks.',
      cultivation: [
        'Target pH 5.5–6.5 and EC 1.2–1.6 mS/cm early, rising to 1.6–2.5 mS/cm. Air between 15 and 22 °C gives the best leaf quality.',
        'Kale grows larger than lettuce, so space net cups wider and support tall plants in the channel.',
      ],
      parameters: CropParameters(
        airTemp: Range(15, 22),
        waterTemp: Range(18, 22),
        ph: Range(5.5, 6.5),
        ecEarly: Range(1.2, 1.6),
        ecLate: Range(1.6, 2.5),
      ),
      nutrientDemand: NutrientDemand.high,
      daysGerminate: 5,
      daysTransplant: 21,
      daysHarvest: 55,
    ),
    CropProfile(
      id: 'swiss_chard',
      name: 'Swiss Chard',
      scientificName: 'Beta vulgaris subsp. vulgaris',
      shortDescription: 'Beet relative with colourful red and yellow petioles.',
      summary: 'Swiss chard (Beta vulgaris subsp. vulgaris) is a leafy beet relative known for its brightly coloured stems.',
      overview: 'Chard\'s red, yellow and white petioles give strong visual contrast, which helps when testing image enhancement under LED lighting.\n\nCommon types:',
      overviewBullets: [
        'Fordhook Giant, with white stems and heavy, crinkled leaves',
        'Ruby or Rhubarb chard, with deep-red stems',
        'Rainbow mixes, with stems in several colours',
      ],
      overviewFooter: 'Chard tolerates a broad pH range and regrows after cut-and-come-again harvests.',
      cultivation: [
        'Keep pH between 6.0 and 7.0 and EC 1.2–1.5 mS/cm early, 1.8–2.3 mS/cm later. Air 16–24 °C.',
        'Harvest outer leaves at 20–25 cm and leave the crown intact for regrowth.',
      ],
      parameters: CropParameters(
        airTemp: Range(16, 24),
        waterTemp: Range(18, 22),
        ph: Range(6.0, 7.0),
        ecEarly: Range(1.2, 1.5),
        ecLate: Range(1.8, 2.3),
      ),
      nutrientDemand: NutrientDemand.medium,
      daysGerminate: 6,
      daysTransplant: 18,
      daysHarvest: 55,
    ),
    CropProfile(
      id: 'arugula',
      name: 'Arugula',
      scientificName: 'Eruca vesicaria',
      shortDescription:
          'Fast-cycling, peppery salad green of the mustard family.',
      summary: 'Arugula (Eruca vesicaria) is a fast-growing, peppery salad green in the mustard family.',
      overview: 'Arugula is one of the quickest NFT crops and reacts quickly to nitrogen spikes, which makes dosing responsiveness easy to see.\n\nCommon types:',
      overviewBullets: [
        'Salad (cultivated) arugula, with broad, lobed leaves',
        'Wild arugula (Diplotaxis), with narrower leaves and a stronger flavour',
      ],
      overviewFooter:
          'Heat and long days make the flavour sharper and encourage bolting.',
      cultivation: [
        'pH 6.0–6.8, EC 1.0–1.4 mS/cm early and 1.4–1.8 mS/cm later. Air 15–20 °C.',
        'Sow densely and harvest at 10–15 cm; successive sowings every two weeks keep a steady supply.',
      ],
      parameters: CropParameters(
        airTemp: Range(15, 20),
        waterTemp: Range(18, 22),
        ph: Range(6.0, 6.8),
        ecEarly: Range(1.0, 1.4),
        ecLate: Range(1.4, 1.8),
      ),
      nutrientDemand: NutrientDemand.medium,
      daysGerminate: 3,
      daysTransplant: 10,
      daysHarvest: 30,
    ),
    CropProfile(
      id: 'mustard_greens',
      name: 'Mustard Greens',
      scientificName: 'Brassica juncea',
      shortDescription:
          'Quick-growing brassica that shows nutrient stress clearly.',
      summary: 'Mustard greens (Brassica juncea) are fast-growing brassicas with pungent, often frilled leaves.',
      overview: 'Mustard greens develop foliage rapidly and show pronounced chlorosis when nutrients are out of balance.\n\nCommon types:',
      overviewBullets: [
        'Curled mustard, with frilly bright-green leaves',
        'Red giant mustard, with large purple-tinged leaves',
        'Mizuna, with finely cut, feathery leaves',
      ],
      overviewFooter: 'Their quick response to nutrient imbalance makes them a useful early-warning crop in a mixed system.',
      cultivation: [
        'pH 6.0–6.8, EC 1.2–1.5 mS/cm early and 1.5–2.4 mS/cm later. Air 15–22 °C.',
        'Harvest young for salads or let leaves mature for cooking.',
      ],
      parameters: CropParameters(
        airTemp: Range(15, 22),
        waterTemp: Range(18, 22),
        ph: Range(6.0, 6.8),
        ecEarly: Range(1.2, 1.5),
        ecLate: Range(1.5, 2.4),
      ),
      nutrientDemand: NutrientDemand.medium,
      daysGerminate: 3,
      daysTransplant: 12,
      daysHarvest: 40,
    ),
  ];

  static const healthy = CropCondition(
    id: 'healthy',
    name: 'Healthy',
    type: ConditionType.healthy,
    summary: 'No visible signs of disease, deficiency or disorder were found.',
    overview: 'A healthy leafy green has uniform colour, firm turgid leaves and no lesions, spots or deformities.',
    overviewBullets: [
      'Even green colour across the leaf blade',
      'Firm leaves with no wilting',
      'No spots, lesions or coatings',
    ],
    causes: [],
    treatment: [
      'Keep pH, EC and water temperature inside the crop profile ranges and keep scanning regularly to catch problems early.',
    ],
    couldLeadTo: ['Strong, uniform growth', 'On-time harvest'],
    treatSteps: ['Keep pH and EC in range', 'Scan again in 3–5 days'],
  );

  static const conditions = <CropCondition>[
    CropCondition(
      id: 'chlorosis',
      name: 'Chlorosis',
      type: ConditionType.disease,
      summary: 'Chlorosis is a yellowing of normally green leaves due to a lack of the pigment called chlorophyll.',
      overview: 'Many factors, singly or in combination, contribute to chlorosis. In NFT systems the most common causes include:',
      overviewBullets: [
        'Nutrient lockout from a solution pH that is too high',
        'Low nitrogen, iron or magnesium in the solution',
        'Warm, poorly oxygenated nutrient solution',
        'Root damage or root rot',
      ],
      causes: [
        'Chlorosis is most often caused by a deficiency of iron, manganese, nitrogen or magnesium. These nutrients may be present in the reservoir but unavailable to the plant when pH drifts outside the crop range.',
        'Most micronutrients are best available between pH 5.5 and 6.5. Above 7.0 they form compounds the roots cannot take up, even when EC looks correct.',
      ],
      treatment: [
        'Check and correct pH first. Bring the solution back into the crop profile range, then confirm EC. If yellowing continues on new growth, add a chelated iron supplement; if it is on older leaves, raise nitrogen or magnesium. Inspect roots for browning and replace the solution if it is old.',
      ],
      couldLeadTo: ['Stunted growth', 'Reduced yield'],
      treatSteps: ['Correct solution pH', 'Supplement chelated iron'],
      image: 'assets/images/chlorosis.jpg',
    ),
    CropCondition(
      id: 'bacterial_leaf_spot',
      name: 'Bacterial Leaf Spot',
      type: ConditionType.disease,
      summary: 'Leaf spot diseases often appear initially as small round or oval dead areas, scattered over the surface of the leaf.',
      overview: 'Bacterial leaf spot of lettuce is caused by Xanthomonas campestris pv. vitians. Typical signs include:',
      overviewBullets: [
        'Small, water-soaked angular spots on older leaves',
        'Spots that turn dark brown to black and papery',
        'Spots that merge (coalesce) into large dead patches',
        'Yellow margins around lesions',
      ],
      causes: [
        'The bacteria spread through splashing water, contaminated seed, tools and hands. Warm, humid conditions with water sitting on the leaves favour infection.',
        'Overhead misting, dense planting and poor air movement keep leaves wet for long periods and let the disease spread quickly through a channel.',
      ],
      treatment: [
        'Remove and bag infected leaves or whole plants and keep them away from the system. Avoid wetting the foliage, improve airflow and sanitise tools and channels. Copper-based bactericides can slow spread when applied according to the label. Use certified clean seed for the next cycle.',
      ],
      couldLeadTo: ['Further coalesce', 'Secondary infections'],
      treatSteps: ['Leaf Isolation', 'Applying Copper-based Bactericides'],
      image: 'assets/images/leaf_spot.jpg',
    ),
    CropCondition(
      id: 'leaf_scorch',
      name: 'Leaf Scorch',
      type: ConditionType.physiologicalDisorder,
      summary: 'Leaf scorch is a non-infectious condition where leaf margins brown and dry because the plant loses water faster than it can replace it.',
      overview:
          'Leaf scorch is a stress response rather than a disease. Look for:',
      overviewBullets: [
        'Brown, crispy leaf edges',
        'Browning that moves inwards between the veins',
        'Symptoms worst on the sunniest or hottest side of the canopy',
      ],
      causes: [
        'High air temperature, low humidity, strong light or wind increase transpiration beyond what the roots can supply. High EC makes it harder for roots to take up water and makes scorch worse.',
      ],
      treatment: [
        'Lower EC slightly, shade during the hottest hours and keep the solution flowing. Raise humidity if possible. Scorched tissue will not recover, so trim it once new growth is healthy.',
      ],
      couldLeadTo: ['Loss of marketable leaves', 'Entry point for rot'],
      treatSteps: ['Reduce EC and heat stress', 'Trim scorched tissue'],
    ),
    CropCondition(
      id: 'necrotic_tipburn',
      name: 'Necrotic Tipburn',
      type: ConditionType.nutrientDeficiency,
      summary: 'Browning, crisping and deformity on the outer tips of young leaves caused by localised calcium deficiency.',
      overview:
          'Tipburn is common in fast-growing lettuce and bok choy. Signs:',
      overviewBullets: [
        'Brown or black edges on young inner leaves',
        'Crisped, curled leaf tips',
        'Symptoms inside the head that are hard to see',
      ],
      causes: [
        'Calcium moves with water. When growth is fast and transpiration is low (high humidity, weak airflow) young leaves cannot get enough calcium even if the solution has plenty.',
      ],
      treatment: [
        'Improve airflow over the canopy, avoid very high EC, and check the calcium level of the nutrient mix. Harvest slightly earlier during hot spells.',
      ],
      couldLeadTo: ['Unmarketable heads', 'Secondary rot'],
      treatSteps: ['Increase airflow', 'Check calcium in nutrient mix'],
    ),
    CropCondition(
      id: 'nitrogen_deficiency',
      name: 'Nitrogen (N) Deficiency',
      type: ConditionType.nutrientDeficiency,
      summary: 'Uniform yellowing that starts on older, lower leaves because mobile nitrogen is moved to new growth.',
      overview: 'Nitrogen is the nutrient leafy greens use most. Signs:',
      overviewBullets: [
        'Pale green to yellow older leaves',
        'Slow, thin growth',
        'Smaller leaves overall',
      ],
      causes: [
        'The solution has been depleted by plant uptake, EC is too low, or the reservoir has not been topped up with nutrients after adding water.',
      ],
      treatment: [
        'Raise EC to the crop profile range with a balanced nutrient mix and check that dosing pumps are running.',
      ],
      couldLeadTo: ['Stunted growth', 'Early bolting'],
      treatSteps: ['Raise EC to target', 'Check nutrient pumps'],
    ),
    CropCondition(
      id: 'phosphorus_deficiency',
      name: 'Phosphorus (P) Deficiency',
      type: ConditionType.nutrientDeficiency,
      summary: 'Stunted growth with purplish or reddish pigmentation on leaf undersides.',
      overview: 'Phosphorus drives root and energy metabolism. Signs:',
      overviewBullets: [
        'Dark, dull green leaves',
        'Purple or red tint on undersides and veins',
        'Poor root development',
      ],
      causes: [
        'Uptake is inhibited by low solution temperature or pH outside the crop range, even when phosphorus is present.',
      ],
      treatment: [
        'Warm the solution to 18–22 °C, correct pH, and confirm the nutrient formula contains enough phosphorus.',
      ],
      couldLeadTo: ['Weak roots', 'Delayed harvest'],
      treatSteps: ['Warm the solution', 'Correct pH'],
    ),
    CropCondition(
      id: 'potassium_deficiency',
      name: 'Potassium (K) Deficiency',
      type: ConditionType.nutrientDeficiency,
      summary: 'Marginal leaf scorching, curling and necrotic spotting with yellow halos.',
      overview: 'Potassium controls water balance in the leaf. Signs:',
      overviewBullets: [
        'Yellow then brown leaf margins on older leaves',
        'Small dead spots with yellow halos',
        'Curling or cupping leaves',
      ],
      causes: [
        'Uptake falls behind the plant\'s needs during rapid growth, or the nutrient mix is unbalanced.',
      ],
      treatment: [
        'Refresh the nutrient solution or supplement potassium, then keep EC within range.',
      ],
      couldLeadTo: ['Leaf necrosis', 'Lower quality'],
      treatSteps: ['Supplement potassium', 'Refresh solution'],
    ),
    CropCondition(
      id: 'iron_chlorosis',
      name: 'Iron (Fe) Chlorosis',
      type: ConditionType.nutrientDeficiency,
      summary: 'Bright yellow leaf tissue with dark green veins on young, upper leaves.',
      overview: 'Iron is immobile, so symptoms appear on new growth first.',
      overviewBullets: [
        'Interveinal yellowing on youngest leaves',
        'Veins stay distinctly green',
        'Severe cases turn almost white',
      ],
      causes: ['Micronutrient lockout triggered by high pH.'],
      treatment: [
        'Lower pH into the crop range and add chelated iron (Fe-DTPA or Fe-EDDHA).',
      ],
      couldLeadTo: ['Pale, weak new growth', 'Reduced yield'],
      treatSteps: ['Lower pH', 'Add chelated iron'],
    ),
    CropCondition(
      id: 'magnesium_chlorosis',
      name: 'Magnesium (Mg) Chlorosis',
      type: ConditionType.nutrientDeficiency,
      summary: 'Interveinal yellowing that starts on older, lower leaves.',
      overview: 'Magnesium sits at the centre of the chlorophyll molecule.',
      overviewBullets: [
        'Yellowing between veins on older leaves',
        'Veins stay green',
        'Leaf edges may curl upwards',
      ],
      causes: [
        'Cation competition from excess calcium or potassium in the solution.',
      ],
      treatment: [
        'Rebalance the nutrient mix and supplement magnesium sulfate (Epsom salt) at label rates.',
      ],
      couldLeadTo: ['Lower photosynthesis', 'Premature leaf drop'],
      treatSteps: ['Add magnesium sulfate', 'Rebalance Ca/K'],
    ),
    CropCondition(
      id: 'fungal_spot_mildew',
      name: 'Fungal Spot / Mildew',
      type: ConditionType.disease,
      summary: 'Focal necrotic lesions or fuzzy white-to-grey powdery patches caused by fungal pathogens.',
      overview: 'Anthracnose, Cercospora and powdery or downy mildew are the usual culprits. Signs:',
      overviewBullets: [
        'Round brown lesions, sometimes with lighter centres',
        'White or grey powdery coating',
        'Yellow patches with fuzzy growth underneath',
      ],
      causes: [
        'High humidity, still air and leaf wetness let fungal spores germinate and spread.',
      ],
      treatment: [
        'Remove affected leaves, lower humidity, increase airflow and apply a labelled fungicide or biological control if needed.',
      ],
      couldLeadTo: ['Rapid spread', 'Crop loss'],
      treatSteps: ['Remove affected leaves', 'Improve airflow'],
    ),
    CropCondition(
      id: 'bacterial_soft_rot',
      name: 'Bacterial Soft Rot',
      type: ConditionType.disease,
      summary: 'Water-soaked, dark, mushy lesions with a foul odour and rapid canopy collapse.',
      overview: 'Caused by Pectobacterium or Erwinia species. Signs:',
      overviewBullets: [
        'Slimy, water-soaked tissue',
        'Foul smell',
        'Plants collapsing within days',
      ],
      causes: [
        'Bacteria enter through wounds and thrive in warm, wet conditions.',
      ],
      treatment: [
        'Remove infected plants immediately, sanitise channels and lower solution temperature.',
      ],
      couldLeadTo: ['Plant collapse', 'System-wide contamination'],
      treatSteps: ['Remove infected plants', 'Sanitise channels'],
    ),
    CropCondition(
      id: 'mosaic_virus',
      name: 'Mosaic Viruses / TSWV',
      type: ConditionType.disease,
      summary: 'Ring spots, mottling, leaf distortion and mosaic patches.',
      overview: 'Tomato Spotted Wilt Virus and mosaic viruses are spread by insects or contact.',
      overviewBullets: [
        'Light and dark green mosaic patterns',
        'Ring-shaped spots',
        'Twisted or distorted leaves',
      ],
      causes: [
        'Transmitted by thrips, aphids and contaminated hands or tools.',
      ],
      treatment: [
        'There is no cure. Remove infected plants, control insect vectors and sanitise tools.',
      ],
      couldLeadTo: ['Spread to healthy plants', 'Total plant loss'],
      treatSteps: ['Remove infected plants', 'Control thrips and aphids'],
    ),
    CropCondition(
      id: 'root_rot',
      name: 'Root Rot',
      type: ConditionType.disease,
      summary: 'Wilting, dull silver-grey foliage and sudden drop despite full hydration.',
      overview: 'Usually caused by the waterborne pathogen Pythium.',
      overviewBullets: [
        'Brown, slimy roots',
        'Wilting even with flowing solution',
        'Dull, greyish leaves',
      ],
      causes: [
        'Warm, low-oxygen nutrient solution lets Pythium multiply quickly.',
      ],
      treatment: [
        'Lower water temperature below 22 °C, increase aeration, remove affected plants and clean the system.',
      ],
      couldLeadTo: ['Plant death', 'Spread through shared solution'],
      treatSteps: ['Cool and aerate solution', 'Remove affected plants'],
    ),
    CropCondition(
      id: 'light_burn',
      name: 'Light Burn / Photobleaching',
      type: ConditionType.physiologicalDisorder,
      summary: 'Bleached white or pale spots on the upper canopy.',
      overview: 'Caused by too much light intensity or heat near the canopy.',
      overviewBullets: [
        'Pale or white patches on top leaves',
        'Crispy texture on exposed areas',
      ],
      causes: ['Environmental thermal stress from high-intensity lighting.'],
      treatment: [
        'Raise or dim grow lights, or add shade cloth during peak sun.',
      ],
      couldLeadTo: ['Reduced photosynthesis', 'Unmarketable leaves'],
      treatSteps: ['Raise or dim lights', 'Add shading'],
    ),
    CropCondition(
      id: 'algal_growth',
      name: 'Algal Growth',
      type: ConditionType.physiologicalDisorder,
      summary: 'Green or dark-brown buildup on exposed root zones, rockwool or channels.',
      overview: 'Algae compete with roots for oxygen and nutrients.',
      overviewBullets: [
        'Green film on media or channels',
        'Slimy deposits in the reservoir',
      ],
      causes: ['Light reaching the nutrient solution.'],
      treatment: [
        'Block light from channels and reservoir, clean surfaces and cover exposed media.',
      ],
      couldLeadTo: ['Clogged pumps', 'Low dissolved oxygen'],
      treatSteps: ['Block light to solution', 'Clean channels'],
    ),
  ];

  /// Conditions listed under "Common Diseases" in the Almanac home, in order.
  static const featuredConditionIds = [
    'chlorosis',
    'bacterial_leaf_spot',
    'leaf_scorch',
  ];

  static CropProfile? cropById(String id) {
    for (final c in crops) {
      if (c.id == id) return c;
    }
    return null;
  }

  static CropCondition conditionById(String id) {
    if (id == healthy.id) return healthy;
    for (final c in conditions) {
      if (c.id == id) return c;
    }
    return healthy;
  }
}
