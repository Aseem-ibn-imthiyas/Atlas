
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

const serviceAccount = require('./serviceAccountKey.json');

initializeApp({
  credential: cert(serviceAccount),
});

const db = getFirestore();

const destinations = [
  {
    id: 'temple_of_the_tooth',
    name: 'Temple of the Tooth',
    location: 'Kandy, Sri Lanka',
    category: 'Culture',
    imageUrl: 'https://res.cloudinary.com/ei5buurs/image/upload/v1796721166/Dalada_Maligawa.png',
    rating: 4.9,
    isFeatured: false,
    isPopular: false,
    description: 'The Temple of the Sacred Tooth Relic is one of Sri Lanka’s most important Buddhist religious sites, located in the historic city of Kandy.',
    visitInfo: {
      visitTime: '1–2 hours',
      experience: 'Cultural',
      difficulty: 'Easy',
      bestFor: 'History & Culture',
    },
    gallery: [],
    thingsToSee: [
      {
        title: 'Shrine of the Sacred Tooth',
        subtitle: 'Explore the sacred shrine within the temple complex',
        time: '30 mins',
      },
      {
        title: 'Royal Palace Complex',
        subtitle: 'Discover the historic royal surroundings',
        time: '30 mins',
      },
      {
        title: 'Temple Architecture',
        subtitle: 'Admire traditional Kandyan architecture',
        time: '30 mins',
      },
    ],
    thingsToDo: [
      { icon: 'account_balance', title: 'Cultural Discovery', subtitle: 'Explore Buddhist heritage' },
      { icon: 'camera', title: 'Photography', subtitle: 'Capture historic architecture' },
      { icon: 'history', title: 'Learn History', subtitle: 'Discover the temple story' },
      { icon: 'self_improvement', title: 'Quiet Reflection', subtitle: 'Experience the peaceful setting' },
    ],
    bestSeason: {
      title: 'Best Season: Year Round',
      description: 'The temple can be visited throughout the year. Check local weather and religious event schedules before travelling.',
    },
    planYourVisit: {
      location: 'Sri Dalada Veediya, Kandy, Sri Lanka',
      gettingThere: 'Located in central Kandy and accessible by local transport, taxi, or on foot from nearby city attractions.',
      entryFee: 'Check current admission requirements and fees before visiting.',
      openingHours: 'Check official visitor information for current visiting hours.',
    },
    mapArea: 'Kandy District',
    nearbyPlaces: [
      { name: 'Kandy Lake', subtitle: 'Scenic city lake' },
      { name: 'Royal Palace Park', subtitle: 'Historic garden area' },
      { name: 'Kandy City Centre', subtitle: 'Shopping and dining' },
    ],
    travelTips: [
      'Wear modest clothing that covers your shoulders and knees.',
      'Remove footwear before entering designated sacred areas.',
      'Respect worshippers and follow photography restrictions.',
    ],
  },

  {
    id: 'ella',
    name: 'Ella',
    location: 'Badulla, Sri Lanka',
    category: 'Nature',
    imageUrl: 'https://res.cloudinary.com/ei5buurs/image/upload/v1796721174/Elle.png',
    rating: 4.9,
    isFeatured: true,
    isPopular: false,
    description: 'Ella is a scenic mountain town surrounded by green hills, tea plantations, waterfalls, and spectacular viewpoints in Sri Lanka’s hill country.',
    visitInfo: {
      visitTime: '1–2 days',
      experience: 'Nature & Adventure',
      difficulty: 'Moderate',
      bestFor: 'Hiking & Relaxation',
    },
    gallery: [],
    thingsToSee: [
      { title: 'Nine Arch Bridge', subtitle: 'Famous railway bridge surrounded by greenery', time: '1 hour' },
      { title: 'Little Adam’s Peak', subtitle: 'Enjoy panoramic mountain views', time: '2 hours' },
      { title: 'Ravana Falls', subtitle: 'Visit a scenic roadside waterfall', time: '30 mins' },
    ],
    thingsToDo: [
      { icon: 'hiking', title: 'Hiking', subtitle: 'Explore mountain trails' },
      { icon: 'camera', title: 'Photography', subtitle: 'Capture scenic viewpoints' },
      { icon: 'train', title: 'Train Journey', subtitle: 'Enjoy the hill country railway' },
      { icon: 'landscape', title: 'Sightseeing', subtitle: 'Discover natural attractions' },
    ],
    bestSeason: {
      title: 'Best Season: January – April',
      description: 'These months are generally favourable for outdoor activities. Weather can change quickly in the hill country, so check local forecasts.',
    },
    planYourVisit: {
      location: 'Ella, Badulla District, Sri Lanka',
      gettingThere: 'Reach Ella by train, bus, or private vehicle from major hill country towns.',
      entryFee: 'Fees vary by attraction. Check individual attraction information.',
      openingHours: 'Opening hours vary by attraction. Check before visiting.',
    },
    mapArea: 'Badulla District',
    nearbyPlaces: [
      { name: 'Nine Arch Bridge', subtitle: 'Historic railway landmark' },
      { name: 'Little Adam’s Peak', subtitle: 'Mountain viewpoint' },
      { name: 'Ravana Falls', subtitle: 'Natural waterfall' },
    ],
    travelTips: [
      'Carry comfortable footwear for walking and hiking.',
      'Bring a light jacket because mountain weather can become cool.',
      'Check train schedules before planning railway activities.',
    ],
  },

  {
    id: 'galle_fort',
    name: 'Galle Fort',
    location: 'Galle, Sri Lanka',
    category: 'Heritage',
    imageUrl: 'https://res.cloudinary.com/ei5buurs/image/upload/v1796721160/Galle_Fort.png',
    rating: 4.8,
    isFeatured: false,
    isPopular: true,
    description: 'Galle Fort is a historic coastal fortification featuring colonial-era architecture, narrow streets, historic buildings, and ocean views.',
    visitInfo: {
      visitTime: '3–4 hours',
      experience: 'Heritage & Sightseeing',
      difficulty: 'Easy',
      bestFor: 'History & Photography',
    },
    gallery: [],
    thingsToSee: [
      { title: 'Galle Lighthouse', subtitle: 'Historic lighthouse beside the ocean', time: '30 mins' },
      { title: 'Fort Ramparts', subtitle: 'Walk along the historic fort walls', time: '1 hour' },
      { title: 'Dutch Reformed Church', subtitle: 'Explore historic colonial architecture', time: '30 mins' },
    ],
    thingsToDo: [
      { icon: 'camera', title: 'Photography', subtitle: 'Capture coastal architecture' },
      { icon: 'directions_walk', title: 'Walking Tour', subtitle: 'Explore historic streets' },
      { icon: 'shopping_bag', title: 'Shopping', subtitle: 'Visit local boutiques' },
      { icon: 'restaurant', title: 'Food & Dining', subtitle: 'Discover local cafés' },
    ],
    bestSeason: {
      title: 'Best Season: December – April',
      description: 'The southern coast is generally more suitable for outdoor exploration during these months. Check the weather before travelling.',
    },
    planYourVisit: {
      location: 'Galle Fort, Galle, Sri Lanka',
      gettingThere: 'Accessible by train, bus, taxi, or private vehicle from other southern coastal towns.',
      entryFee: 'Walking around the public fort area is generally free. Individual attractions may charge fees.',
      openingHours: 'Public areas are accessible throughout the day. Individual attractions have their own hours.',
    },
    mapArea: 'Galle District',
    nearbyPlaces: [
      { name: 'Galle Lighthouse', subtitle: 'Coastal landmark' },
      { name: 'Unawatuna Beach', subtitle: 'Popular southern beach' },
      { name: 'Jungle Beach', subtitle: 'Coastal nature spot' },
    ],
    travelTips: [
      'Wear comfortable shoes for walking on historic streets.',
      'Carry water and sun protection when exploring the ramparts.',
      'Respect historic buildings and restricted heritage areas.',
    ],
  },

  {
    id: 'horton_plains',
    name: 'Horton Plains',
    location: 'Nuwara Eliya, Sri Lanka',
    category: 'Nature',
    imageUrl: 'https://res.cloudinary.com/ei5buurs/image/upload/v1796721161/Horton_Plains.png',
    rating: 4.9,
    isFeatured: false,
    isPopular: true,
    description: 'Horton Plains National Park is a high-altitude protected area known for grasslands, cloud forests, mountain scenery, and the famous World’s End viewpoint.',
    visitInfo: {
      visitTime: '3–4 hours',
      experience: 'Nature & Hiking',
      difficulty: 'Moderate',
      bestFor: 'Nature Lovers',
    },
    gallery: [],
    thingsToSee: [
      { title: 'World’s End', subtitle: 'Famous escarpment and viewpoint', time: '1 hour' },
      { title: 'Baker’s Falls', subtitle: 'Waterfall surrounded by forest', time: '30 mins' },
      { title: 'Cloud Forest', subtitle: 'Explore the unique highland ecosystem', time: '1 hour' },
    ],
    thingsToDo: [
      { icon: 'hiking', title: 'Nature Hiking', subtitle: 'Walk the park trail' },
      { icon: 'camera', title: 'Photography', subtitle: 'Capture mountain scenery' },
      { icon: 'binoculars', title: 'Bird Watching', subtitle: 'Observe local birdlife' },
      { icon: 'park', title: 'Nature Discovery', subtitle: 'Explore cloud forests' },
    ],
    bestSeason: {
      title: 'Best Season: January – March',
      description: 'Early mornings often provide clearer views. Mist and rain can occur, so check the forecast before your visit.',
    },
    planYourVisit: {
      location: 'Horton Plains National Park, Nuwara Eliya, Sri Lanka',
      gettingThere: 'Usually reached by vehicle from Nuwara Eliya or Ohiya. Visitors must follow park entry procedures.',
      entryFee: 'National park entrance fees apply. Check current Department of Wildlife Conservation rates.',
      openingHours: 'Check current park opening and entry arrangements before travelling.',
    },
    mapArea: 'Nuwara Eliya District',
    nearbyPlaces: [
      { name: 'Ohiya', subtitle: 'Hill country village' },
      { name: 'Nuwara Eliya', subtitle: 'Highland town' },
      { name: 'Ambewela', subtitle: 'Scenic countryside' },
    ],
    travelTips: [
      'Start early to improve your chances of seeing clear viewpoints.',
      'Carry warm clothing, rain protection, and sufficient drinking water.',
      'Stay on marked trails and do not leave litter inside the park.',
    ],
  },

  {
    id: 'nuwara_eliya',
    name: 'Nuwara Eliya',
    location: 'Central Province, Sri Lanka',
    category: 'Nature',
    imageUrl: 'https://res.cloudinary.com/ei5buurs/image/upload/v1796721173/Nuwareliya.png',
    rating: 4.8,
    isFeatured: false,
    isPopular: true,
    description: 'Nuwara Eliya is a picturesque hill country destination known for its cool climate, tea plantations, colonial-era buildings, and scenic landscapes.',
    visitInfo: {
      visitTime: '1–2 days',
      experience: 'Nature & Relaxation',
      difficulty: 'Easy',
      bestFor: 'Family Trips',
    },
    gallery: [],
    thingsToSee: [
      { title: 'Gregory Lake', subtitle: 'Enjoy the scenic lakeside surroundings', time: '1 hour' },
      { title: 'Victoria Park', subtitle: 'Explore a landscaped public garden', time: '1 hour' },
      { title: 'Tea Plantations', subtitle: 'Discover the region’s tea-growing landscape', time: '2 hours' },
    ],
    thingsToDo: [
      { icon: 'directions_boat', title: 'Lake Activities', subtitle: 'Enjoy lakeside recreation' },
      { icon: 'camera', title: 'Photography', subtitle: 'Capture hill country views' },
      { icon: 'local_cafe', title: 'Tea Experience', subtitle: 'Explore local tea culture' },
      { icon: 'park', title: 'Garden Visits', subtitle: 'Relax in green spaces' },
    ],
    bestSeason: {
      title: 'Best Season: February – April',
      description: 'These months are often popular for exploring the hill country. Temperatures remain relatively cool throughout the year.',
    },
    planYourVisit: {
      location: 'Nuwara Eliya, Central Province, Sri Lanka',
      gettingThere: 'Accessible by bus, taxi, or private vehicle from Kandy and other hill country towns.',
      entryFee: 'Fees depend on the attraction. Check individual visitor information.',
      openingHours: 'Opening hours vary across attractions.',
    },
    mapArea: 'Nuwara Eliya District',
    nearbyPlaces: [
      { name: 'Gregory Lake', subtitle: 'Scenic lake' },
      { name: 'Hakgala Botanical Garden', subtitle: 'Botanical attraction' },
      { name: 'Ambewela', subtitle: 'Highland countryside' },
    ],
    travelTips: [
      'Bring warm clothing because evenings can be cold.',
      'Carry rain protection when exploring outdoor attractions.',
      'Plan travel time carefully because hill country roads can be winding.',
    ],
  },

  {
    id: 'sigiriya',
    name: 'Sigiriya',
    location: 'Matale, Sri Lanka',
    category: 'Heritage',
    imageUrl: 'https://res.cloudinary.com/ei5buurs/image/upload/v1796721172/Sigiriya.png',
    rating: 4.9,
    isFeatured: false,
    isPopular: true,
    description: 'Sigiriya is an iconic ancient rock fortress in Sri Lanka, famous for its archaeological remains, landscaped gardens, frescoes, and impressive rock summit.',
    visitInfo: {
      visitTime: '3–4 hours',
      experience: 'Sightseeing',
      difficulty: 'Moderate',
      bestFor: 'History & Adventure',
    },
    gallery: [],
    thingsToSee: [
      { title: 'Lion Rock Citadel', subtitle: 'Explore the ancient rock fortress and summit', time: '2.5 hrs' },
      { title: 'Royal Water Gardens', subtitle: 'Discover historic landscaped gardens', time: '45 mins' },
      { title: 'Sigiriya Frescoes', subtitle: 'View the famous ancient paintings', time: '30 mins' },
    ],
    thingsToDo: [
      { icon: 'camera', title: 'Photography', subtitle: 'Capture panoramic views' },
      { icon: 'hiking', title: 'Hiking & Climbing', subtitle: 'Explore the rock fortress' },
      { icon: 'account_balance', title: 'Cultural Discovery', subtitle: 'Discover ancient architecture' },
      { icon: 'park', title: 'Nature Watching', subtitle: 'Explore surrounding landscapes' },
    ],
    bestSeason: {
      title: 'Best Season: January – April',
      description: 'These months are generally suitable for outdoor exploration. Starting early can help avoid the midday heat.',
    },
    planYourVisit: {
      location: 'Sigiriya, Dambulla 21112, Sri Lanka',
      gettingThere: 'Reach Sigiriya by road from Dambulla or other major towns in the Cultural Triangle.',
      entryFee: 'Check current admission prices through official visitor information.',
      openingHours: 'Check current opening hours before planning your visit.',
    },
    mapArea: 'Matale District',
    nearbyPlaces: [
      { name: 'Pidurangala Rock', subtitle: 'Nature and sunrise viewpoint' },
      { name: 'Dambulla Cave Temple', subtitle: 'Historic cave temple' },
      { name: 'Minneriya National Park', subtitle: 'Wildlife experience' },
    ],
    travelTips: [
      'Carry drinking water and wear comfortable walking shoes.',
      'Start climbing early to avoid the hottest part of the day.',
      'Follow visitor instructions and respect protected archaeological areas.',
    ],
  },

  {
    id: 'unawatuna',
    name: 'Unawatuna',
    location: 'Galle, Sri Lanka',
    category: 'Beach',
    imageUrl: 'https://res.cloudinary.com/ei5buurs/image/upload/v1796721162/Unawattuna.png',
    rating: 4.8,
    isFeatured: false,
    isPopular: true,
    description: 'Unawatuna is a popular southern coastal destination known for its sandy beach, tropical surroundings, swimming spots, and relaxed seaside atmosphere.',
    visitInfo: {
      visitTime: 'Half day – Full day',
      experience: 'Beach & Relaxation',
      difficulty: 'Easy',
      bestFor: 'Beach Lovers',
    },
    gallery: [],
    thingsToSee: [
      { title: 'Unawatuna Beach', subtitle: 'Relax along the tropical coastline', time: '2 hours' },
      { title: 'Jungle Beach', subtitle: 'Discover a quieter coastal setting', time: '1 hour' },
      { title: 'Japanese Peace Pagoda', subtitle: 'Visit the peaceful hilltop pagoda', time: '45 mins' },
    ],
    thingsToDo: [
      { icon: 'beach_access', title: 'Beach Relaxation', subtitle: 'Enjoy the sandy coastline' },
      { icon: 'pool', title: 'Swimming', subtitle: 'Enjoy suitable swimming areas' },
      { icon: 'camera', title: 'Photography', subtitle: 'Capture coastal scenery' },
      { icon: 'restaurant', title: 'Food & Dining', subtitle: 'Explore seaside restaurants' },
    ],
    bestSeason: {
      title: 'Best Season: December – April',
      description: 'The southern coast is generally popular during these months. Always check sea conditions before swimming.',
    },
    planYourVisit: {
      location: 'Unawatuna, Galle District, Sri Lanka',
      gettingThere: 'Accessible by train, bus, taxi, or private vehicle from Galle and other southern coastal towns.',
      entryFee: 'Public beach access is generally free. Some activities and attractions may charge fees.',
      openingHours: 'Beach access is generally available throughout the day. Individual businesses have their own hours.',
    },
    mapArea: 'Galle District',
    nearbyPlaces: [
      { name: 'Galle Fort', subtitle: 'Historic coastal fort' },
      { name: 'Jungle Beach', subtitle: 'Quiet coastal beach' },
      { name: 'Dalawella Beach', subtitle: 'Popular coastal spot' },
    ],
    travelTips: [
      'Check sea conditions and local safety advice before swimming.',
      'Use sunscreen and stay hydrated during beach activities.',
      'Keep the beach clean and respect the local environment.',
    ],
  },

  {
    id: 'yala',
    name: 'Yala National Park',
    location: 'Southern Province, Sri Lanka',
    category: 'Wildlife',
    imageUrl: 'https://res.cloudinary.com/ei5buurs/image/upload/v1796721163/Yala_National_Park.png',
    rating: 4.8,
    isFeatured: false,
    isPopular: true,
    description: 'Yala National Park is a major wildlife destination in Sri Lanka, known for its diverse habitats, elephants, birds, and opportunities to observe wildlife.',
    visitInfo: {
      visitTime: 'Half day',
      experience: 'Wildlife Safari',
      difficulty: 'Easy',
      bestFor: 'Wildlife Lovers',
    },
    gallery: [],
    thingsToSee: [
      { title: 'Wildlife Habitats', subtitle: 'Explore diverse natural environments', time: '2 hours' },
      { title: 'Coastal Landscapes', subtitle: 'Discover the park’s coastal scenery', time: '1 hour' },
      { title: 'Birdlife', subtitle: 'Observe different bird species', time: '1 hour' },
    ],
    thingsToDo: [
      { icon: 'directions_car', title: 'Jeep Safari', subtitle: 'Explore the park with a guide' },
      { icon: 'binoculars', title: 'Wildlife Watching', subtitle: 'Observe animals in nature' },
      { icon: 'camera', title: 'Photography', subtitle: 'Capture wildlife moments' },
      { icon: 'park', title: 'Nature Discovery', subtitle: 'Learn about natural habitats' },
    ],
    bestSeason: {
      title: 'Best Season: February – July',
      description: 'The dry season is generally favourable for wildlife viewing. Park conditions and access can vary, so check current park notices.',
    },
    planYourVisit: {
      location: 'Yala National Park, Sri Lanka',
      gettingThere: 'Common access routes include Tissamaharama and Kirinda. Safari vehicles are used for park exploration.',
      entryFee: 'Park entrance and safari charges apply. Confirm current rates with authorised operators.',
      openingHours: 'Park access and safari sessions follow official park schedules. Check before visiting.',
    },
    mapArea: 'Southern Province',
    nearbyPlaces: [
      { name: 'Tissamaharama', subtitle: 'Nearby town' },
      { name: 'Kirinda', subtitle: 'Coastal village' },
      { name: 'Kataragama', subtitle: 'Religious destination' },
    ],
    travelTips: [
      'Book safari arrangements with a responsible and authorised operator.',
      'Do not feed, approach, or disturb wild animals.',
      'Follow park rules and remain inside the safari vehicle when instructed.',
    ],
  },

  {
    id: 'diyaluma',
    name: 'Diyaluma Falls',
    location: 'Badulla, Sri Lanka',
    category: 'Adventure',
    imageUrl: 'https://res.cloudinary.com/ei5buurs/image/upload/v1796721168/Diyaluma_Falls.png',
    rating: 4.9,
    isFeatured: false,
    isPopular: true,
    description: 'Diyaluma Falls is one of Sri Lanka’s notable waterfalls, surrounded by mountain scenery and natural landscapes in the Badulla District.',
    visitInfo: {
      visitTime: '2–4 hours',
      experience: 'Nature & Adventure',
      difficulty: 'Moderate',
      bestFor: 'Adventure Lovers',
    },
    gallery: [],
    thingsToSee: [
      { title: 'Upper Diyaluma', subtitle: 'Explore the upper waterfall area', time: '1 hour' },
      { title: 'Waterfall Viewpoints', subtitle: 'Enjoy views of the cascading waterfall', time: '30 mins' },
      { title: 'Natural Landscapes', subtitle: 'Discover the surrounding mountain scenery', time: '1 hour' },
    ],
    thingsToDo: [
      { icon: 'hiking', title: 'Hiking', subtitle: 'Explore surrounding trails' },
      { icon: 'camera', title: 'Photography', subtitle: 'Capture waterfall scenery' },
      { icon: 'landscape', title: 'Sightseeing', subtitle: 'Enjoy mountain views' },
      { icon: 'pool', title: 'Water Activities', subtitle: 'Only where locally confirmed safe' },
    ],
    bestSeason: {
      title: 'Best Season: January – April',
      description: 'Drier periods can be more suitable for visiting. Water levels and access conditions change with rainfall.',
    },
    planYourVisit: {
      location: 'Diyaluma Falls, Koslanda, Badulla District, Sri Lanka',
      gettingThere: 'Reach the waterfall area by road from Koslanda or nearby towns. Local guidance may be useful for upper waterfall access.',
      entryFee: 'Check current local access arrangements and any applicable charges.',
      openingHours: 'Check local access conditions before travelling.',
    },
    mapArea: 'Badulla District',
    nearbyPlaces: [
      { name: 'Koslanda', subtitle: 'Nearby town' },
      { name: 'Ella', subtitle: 'Hill country destination' },
      { name: 'Poonagala', subtitle: 'Scenic highland area' },
    ],
    travelTips: [
      'Avoid swimming near waterfalls unless local authorities confirm the area is safe.',
      'Wear suitable footwear and take extra care on slippery paths.',
      'Avoid visiting during heavy rain or unsafe water conditions.',
    ],
  },
];

async function seedDestinations() {
  const batch = db.batch();

  for (const destination of destinations) {
    const { id, ...data } = destination;

    // Use the main destination image as the initial gallery image.
    data.gallery = [
      {
        imageUrl: data.imageUrl,
        caption: data.name,
      },
    ];

    // Add the main destination image to attraction and nearby cards
    // when no separate image has been provided.
    data.thingsToSee = data.thingsToSee.map((item) => ({
      ...item,
      imageUrl: data.imageUrl,
    }));

    data.nearbyPlaces = data.nearbyPlaces.map((item) => ({
      ...item,
      imageUrl: data.imageUrl,
      distance: 'Nearby',
    }));

    const ref = db.collection('destinations').doc(id);
    batch.set(ref, data, { merge: true });
  }

  await batch.commit();

  console.log(`Successfully seeded ${destinations.length} destinations.`);
}

seedDestinations()
  .catch((error) => {
    console.error('Seeding failed:', error);
    process.exitCode = 1;
  });
