// VarDrop — 10 Hazır Çoklu-Rol Kullanıcı ve 16 Koleksiyon HD Demo Veri Kurulum Scripti
// Çalıştırma: node tool/seed_demo_data.mjs

const PROJECT_ID = 'vardrop-74854';
const API_KEY = 'AIzaSyD2oZTh6gIVpIYuLDnrMxDUhHj_k_b7FJA';
const DEFAULT_PASS = 'VarDrop123!';

const AUTH_BASE = 'https://identitytoolkit.googleapis.com/v1/accounts';
const FS_BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

// H&M stüdyo kalitesinde yerel paketlenmiş (0ms yüklenen) kadın & erkek kıyafet görselleri
const HD = {
  // Kadın — Dış Giyim, Üst, Alt, Elbise, Ayakkabı, Çanta
  beigeTrench: 'assets/wardrobe/women/w_out_brown_trench_coat.jpg',
  whiteTee: 'assets/wardrobe/women/w_top_black_tee.jpg',
  creamKnit: 'assets/wardrobe/women/w_top_taupe_fluffy_cardigan.jpg',
  blueJeans: 'assets/wardrobe/women/w_bot_light_blue_jeans.jpg',
  blackJacket: 'assets/wardrobe/women/w_out_black_crop_jacket.jpg',
  whiteSneaker: 'assets/wardrobe/women/w_shoe_cream_sneaker.jpg',
  whiteShirt: 'assets/wardrobe/women/w_top_burgundy_draped_blouse.jpg',
  blackBlazer: 'assets/wardrobe/women/w_out_grey_blazer.jpg',
  blackTrousers: 'assets/wardrobe/women/w_bot_grey_wide_pants.jpg',
  beigeSkirt: 'assets/wardrobe/women/w_bot_cream_midi_skirt.jpg',
  blackDress: 'assets/wardrobe/women/w_full_black_knit_dress.jpg',
  leatherBoots: 'assets/wardrobe/women/w_shoe_black_ankle_boot.jpg',
  brownBag: 'assets/wardrobe/women/w_acc_taupe_suede_bag.jpg',
  navySweater: 'assets/wardrobe/women/w_top_blue_offshoulder_knit.jpg',
  denimJacket: 'assets/wardrobe/women/w_out_cream_sherpa_jacket.jpg',
  loafer: 'assets/wardrobe/women/w_shoe_black_loafer.jpg',

  // Ek Kadın Parçaları
  wPlaidBlazer: 'assets/wardrobe/women/w_out_plaid_blazer.jpg',
  wBrownBeltedJacket: 'assets/wardrobe/women/w_out_brown_belted_jacket.jpg',
  wCreamJacket: 'assets/wardrobe/women/w_out_cream_embroidered_jacket.jpg',
  wTweedCardigan: 'assets/wardrobe/women/w_top_tweed_cardigan.jpg',
  wGreenCardigan: 'assets/wardrobe/women/w_top_green_cardigan.jpg',
  wBlackKnit: 'assets/wardrobe/women/w_top_black_knit.jpg',
  wNavyTank: 'assets/wardrobe/women/w_top_navy_tank.jpg',
  wDarkJeans: 'assets/wardrobe/women/w_bot_dark_navy_jeans.jpg',
  wWhiteJeans: 'assets/wardrobe/women/w_bot_white_jeans.jpg',
  wBlackSkirt: 'assets/wardrobe/women/w_bot_black_pleated_skirt.jpg',
  wBurgundySkirt: 'assets/wardrobe/women/w_bot_burgundy_midi_skirt.jpg',
  wPlaidSkirt: 'assets/wardrobe/women/w_bot_plaid_midi_skirt.jpg',
  wCreamDress: 'assets/wardrobe/women/w_full_cream_linen_dress.jpg',
  wBurgundyDress: 'assets/wardrobe/women/w_full_burgundy_slip_dress.jpg',
  wBrownSet: 'assets/wardrobe/women/w_full_brown_co_ord_set.jpg',
  wNavySet: 'assets/wardrobe/women/w_full_navy_co_ord_set.jpg',
  wGreyDress: 'assets/wardrobe/women/w_full_grey_pleated_dress.jpg',
  wSuedeLoafer: 'assets/wardrobe/women/w_shoe_suede_loafer.jpg',
  wRedHeel: 'assets/wardrobe/women/w_shoe_red_kitten_heel.jpg',
  wBurgundySneaker: 'assets/wardrobe/women/w_shoe_burgundy_sneaker.jpg',
  wBlackBag: 'assets/wardrobe/women/w_acc_black_shoulder_bag.jpg',

  // Erkek — Dış Giyim, Üst, Alt, Ayakkabı
  mCamelJacket: 'assets/wardrobe/men/m_out_camel_suede_jacket.jpg',
  mCreamOvershirt: 'assets/wardrobe/men/m_out_cream_overshirt.jpg',
  mNavyBlazer: 'assets/wardrobe/men/m_out_navy_blazer.jpg',
  mCharcoalBlazer: 'assets/wardrobe/men/m_out_charcoal_blazer.jpg',
  mLeatherJacket: 'assets/wardrobe/men/m_out_black_leather_jacket.jpg',
  mKhakiBomber: 'assets/wardrobe/men/m_out_khaki_bomber.jpg',
  mBeigeBlazer: 'assets/wardrobe/men/m_out_beige_blazer.jpg',
  mDenimJacket: 'assets/wardrobe/men/m_out_denim_jacket.jpg',
  mBlackWoolCoat: 'assets/wardrobe/men/m_out_black_wool_jacket.jpg',
  mNavyHoodie: 'assets/wardrobe/men/m_top_navy_zip_hoodie.jpg',
  mBeigeKnit: 'assets/wardrobe/men/m_top_beige_knit.jpg',
  mBlackHoodie: 'assets/wardrobe/men/m_top_black_hoodie.jpg',
  mBrownShirt: 'assets/wardrobe/men/m_top_brown_striped_shirt.jpg',
  mSageSweat: 'assets/wardrobe/men/m_top_sage_sweatshirt.jpg',
  mStripedKnit: 'assets/wardrobe/men/m_top_striped_knit.jpg',
  mBrownTurtle: 'assets/wardrobe/men/m_top_brown_turtleneck.jpg',
  mBlackStripedKnit: 'assets/wardrobe/men/m_top_black_striped_knit.jpg',
  mBlackTrousers: 'assets/wardrobe/men/m_bot_black_trousers.jpg',
  mOliveCargo: 'assets/wardrobe/men/m_bot_olive_cargo_pants.jpg',
  mLightJeans: 'assets/wardrobe/men/m_bot_light_blue_jeans.jpg',
  mBlackDerby: 'assets/wardrobe/men/m_shoe_black_derby.jpg',
  mBrownBoot: 'assets/wardrobe/men/m_shoe_brown_suede_boot.jpg',
  mCreamSneaker: 'assets/wardrobe/men/m_shoe_cream_sneaker.jpg',

  // Keşfet Lookbook Kapakları (temiz H&M stüdyo kombin & takım çekimleri)
  lookOffice: 'assets/wardrobe/women/w_out_plaid_blazer.jpg',
  lookAutumn: 'assets/wardrobe/women/w_out_brown_trench_coat.jpg',
  lookMinimal: 'assets/wardrobe/women/w_full_brown_co_ord_set.jpg',
  lookEvening: 'assets/wardrobe/women/w_full_burgundy_slip_dress.jpg',
  lookStreet: 'assets/wardrobe/men/m_out_camel_suede_jacket.jpg',
  lookCasual: 'assets/wardrobe/women/w_out_cream_sherpa_jacket.jpg',
  lookWinter: 'assets/wardrobe/men/m_out_black_leather_jacket.jpg',
  lookSpring: 'assets/wardrobe/women/w_full_cream_linen_dress.jpg',
};

const USERS = [
  { key: 'admin', email: 'admin@vardrop.app', displayName: 'Melike Yönetici', role: 'admin', isActive: true, cityName: 'İstanbul', cityLat: 41.0082, cityLon: 28.9784, tags: ['Minimalist', 'Editoryal'] },
  { key: 'mod1', email: 'mod1@vardrop.app', displayName: 'Deniz Moderatör', role: 'moderator', isActive: true, cityName: 'Ankara', cityLat: 39.9334, cityLon: 32.8597, tags: ['Klasik', 'Şehir'] },
  { key: 'mod2', email: 'mod2@vardrop.app', displayName: 'Kerem Moderatör', role: 'moderator', isActive: true, cityName: 'İzmir', cityLat: 38.4237, cityLon: 27.1428, tags: ['Rahat', 'Modern'] },
  { key: 'stylist1', email: 'stylist1@vardrop.app', displayName: 'Selin Stilist', role: 'stylist', isActive: true, cityName: 'İstanbul', cityLat: 41.0082, cityLon: 28.9784, tags: ['Minimalist', 'Ofis', 'Kapsül'] },
  { key: 'stylist2', email: 'stylist2@vardrop.app', displayName: 'Emre Stilist', role: 'stylist', isActive: true, cityName: 'İstanbul', cityLat: 41.0082, cityLon: 28.9784, tags: ['Sokak', 'Akıllı Günlük'] },
  { key: 'user1', email: 'user1@vardrop.app', displayName: 'Zeynep Kaya', role: 'user', isActive: true, cityName: 'İstanbul', cityLat: 41.0082, cityLon: 28.9784, tags: ['Minimalist', 'Ofis', 'Zamansız'] },
  { key: 'user2', email: 'user2@vardrop.app', displayName: 'Elif Demir', role: 'user', isActive: true, cityName: 'Ankara', cityLat: 39.9334, cityLon: 32.8597, tags: ['Klasik', 'Şık'] },
  { key: 'user3', email: 'user3@vardrop.app', displayName: 'Mert Yılmaz', role: 'user', isActive: true, cityName: 'İzmir', cityLat: 38.4237, cityLon: 27.1428, tags: ['Spor', 'Günlük'] },
  { key: 'user4', email: 'user4@vardrop.app', displayName: 'Defne Arslan', role: 'user', isActive: true, cityName: 'Bursa', cityLat: 40.1885, cityLon: 29.0610, tags: ['Rahat', 'Pastel'] },
  { key: 'user5', email: 'user5@vardrop.app', displayName: 'Burak Aydın', role: 'user', isActive: false, cityName: 'İstanbul', cityLat: 41.0082, cityLon: 28.9784, tags: ['Günlük'] },
];

// Firestore REST value encoder
function toFsValue(v) {
  if (v === null || v === undefined) return { nullValue: null };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (typeof v === 'number') {
    return Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v };
  }
  if (typeof v === 'string') return { stringValue: v };
  if (v instanceof Date) return { timestampValue: v.toISOString() };
  if (Array.isArray(v)) {
    return { arrayValue: { values: v.map(toFsValue) } };
  }
  if (typeof v === 'object') {
    const fields = {};
    for (const [k, val] of Object.entries(v)) {
      fields[k] = toFsValue(val);
    }
    return { mapValue: { fields } };
  }
  return { stringValue: String(v) };
}

function toFsDoc(obj) {
  const fields = {};
  for (const [k, v] of Object.entries(obj)) {
    fields[k] = toFsValue(v);
  }
  return { fields };
}

function fromFsValue(v) {
  if (!v) return null;
  if ('stringValue' in v) return v.stringValue;
  if ('booleanValue' in v) return v.booleanValue;
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return Number(v.doubleValue);
  if ('nullValue' in v) return null;
  if ('timestampValue' in v) return v.timestampValue;
  if ('arrayValue' in v) return (v.arrayValue.values || []).map(fromFsValue);
  if ('mapValue' in v) {
    const out = {};
    for (const [k, val] of Object.entries(v.mapValue.fields || {})) out[k] = fromFsValue(val);
    return out;
  }
  return null;
}

async function authUpsert(email, password) {
  let res = await fetch(`${AUTH_BASE}:signInWithPassword?key=${API_KEY}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password, returnSecureToken: true }),
  });
  let data = await res.json();
  if (res.ok) {
    return { uid: data.localId, idToken: data.idToken, created: false };
  }
  res = await fetch(`${AUTH_BASE}:signUp?key=${API_KEY}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password, returnSecureToken: true }),
  });
  data = await res.json();
  if (!res.ok) {
    throw new Error(`Auth failed for ${email}: ${JSON.stringify(data)}`);
  }
  return { uid: data.localId, idToken: data.idToken, created: true };
}

async function fsGet(path, idToken) {
  const res = await fetch(`${FS_BASE}/${path}`, {
    headers: { Authorization: `Bearer ${idToken}` },
  });
  if (res.status === 404) return null;
  const data = await res.json();
  if (!res.ok) throw new Error(`GET ${path} failed: ${JSON.stringify(data)}`);
  const out = {};
  for (const [k, v] of Object.entries(data.fields || {})) out[k] = fromFsValue(v);
  return out;
}

async function fsSet(path, obj, idToken) {
  const res = await fetch(`${FS_BASE}/${path}`, {
    method: 'PATCH',
    headers: {
      Authorization: `Bearer ${idToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(toFsDoc(obj)),
  });
  const data = await res.json();
  if (!res.ok) throw new Error(`SET ${path} failed: ${JSON.stringify(data)}`);
  return data;
}

async function fsPatchFields(path, obj, idToken) {
  const mask = Object.keys(obj)
    .map((k) => `updateMask.fieldPaths=${encodeURIComponent(k)}`)
    .join('&');
  const res = await fetch(`${FS_BASE}/${path}?${mask}`, {
    method: 'PATCH',
    headers: {
      Authorization: `Bearer ${idToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(toFsDoc(obj)),
  });
  const data = await res.json();
  if (!res.ok) throw new Error(`PATCH ${path} failed: ${JSON.stringify(data)}`);
  return data;
}

function dateKeyOffset(daysOffset) {
  const d = new Date();
  d.setDate(d.getDate() + daysOffset);
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

async function main() {
  console.log('=== 1. Aşama: 10 Firebase Auth Kullanıcısı Oluşturuluyor / Doğrulanıyor ===');
  const sessions = {};
  const now = new Date();

  for (const u of USERS) {
    const auth = await authUpsert(u.email, DEFAULT_PASS);
    sessions[u.key] = { ...u, ...auth };
    console.log(`  [${auth.created ? 'YENİ' : 'MEVCUT'}] ${u.email} -> uid=${auth.uid}`);

    const existing = await fsGet(`users/${auth.uid}`, auth.idToken);
    if (!existing) {
      await fsSet(
        `users/${auth.uid}`,
        {
          uid: auth.uid,
          email: u.email,
          displayName: u.displayName,
          role: 'user',
          isActive: true,
          cityName: u.cityName,
          cityLat: u.cityLat,
          cityLon: u.cityLon,
          favoriteStyleTags: u.tags,
          onboardingCompleted: true,
          createdAt: now,
          updatedAt: now,
        },
        auth.idToken,
      );
      console.log(`    -> users/${auth.uid} profil belgesi oluşturuldu.`);
    }
  }

  const adminSession = sessions.admin;
  const adminDoc = await fsGet(`users/${adminSession.uid}`, adminSession.idToken);
  if (!adminDoc || adminDoc.role !== 'admin') {
    console.log(`\nNEED_ADMIN_PROMOTION:${adminSession.uid}`);
    console.log('admin@vardrop.app hesabının Firestore users/{uid}.role alanını "admin" yaptıktan sonra scripti tekrar çalıştırın.');
    return;
  }

  console.log('\n=== 2. Aşama: 10 Kullanıcının Rolleri ve Aktiflik Durumları Otomatik Atanıyor ===');
  for (const u of USERS) {
    const s = sessions[u.key];
    await fsPatchFields(
      `users/${s.uid}`,
      {
        displayName: u.displayName,
        role: u.role,
        isActive: u.isActive,
        cityName: u.cityName,
        cityLat: u.cityLat,
        cityLon: u.cityLon,
        favoriteStyleTags: u.tags,
        onboardingCompleted: true,
        updatedAt: now,
      },
      adminSession.idToken,
    );
    console.log(`  [ROL] ${u.email} => role=${u.role}, isActive=${u.isActive}`);
  }

  console.log('\n=== 3. Aşama: Sistem Katalogları (categories, colors, occasions) ===');
  const categories = [
    { id: 'cat_tshirt', name: 'Tişört', slotType: 'top', iconName: 'tshirt', sortOrder: 1, isActive: true },
    { id: 'cat_shirt', name: 'Gömlek & Bluz', slotType: 'top', iconName: 'shirt', sortOrder: 2, isActive: true },
    { id: 'cat_knit', name: 'Kazak & Triko', slotType: 'top', iconName: 'knit', sortOrder: 3, isActive: true },
    { id: 'cat_jeans', name: 'Jean', slotType: 'bottom', iconName: 'pants', sortOrder: 4, isActive: true },
    { id: 'cat_trousers', name: 'Pantolon', slotType: 'bottom', iconName: 'pants', sortOrder: 5, isActive: true },
    { id: 'cat_skirt', name: 'Etek', slotType: 'bottom', iconName: 'skirt', sortOrder: 6, isActive: true },
    { id: 'cat_dress', name: 'Elbise', slotType: 'one_piece', iconName: 'dress', sortOrder: 7, isActive: true },
    { id: 'cat_outerwear', name: 'Ceket & Trençkot', slotType: 'outerwear', iconName: 'coat', sortOrder: 8, isActive: true },
    { id: 'cat_shoes', name: 'Ayakkabı', slotType: 'shoes', iconName: 'shoes', sortOrder: 9, isActive: true },
    { id: 'cat_bag', name: 'Çanta & Aksesuar', slotType: 'accessory', iconName: 'bag', sortOrder: 10, isActive: true },
  ];
  for (const c of categories) {
    const { id, ...body } = c;
    await fsSet(`categories/${id}`, body, adminSession.idToken);
  }

  const colors = [
    { id: 'col_black', name: 'Siyah', hexCode: '#1C1C1C', colorGroup: 'neutral', compatibleColorIds: ['col_white', 'col_beige', 'col_gray', 'col_camel', 'col_burgundy', 'col_navy', 'col_red'], isActive: true },
    { id: 'col_white', name: 'Beyaz', hexCode: '#F8F8F6', colorGroup: 'neutral', compatibleColorIds: ['col_black', 'col_navy', 'col_beige', 'col_blue', 'col_olive', 'col_camel', 'col_brown'], isActive: true },
    { id: 'col_beige', name: 'Bej', hexCode: '#D8C7B2', colorGroup: 'earth', compatibleColorIds: ['col_white', 'col_black', 'col_brown', 'col_navy', 'col_olive', 'col_cream'], isActive: true },
    { id: 'col_cream', name: 'Ekru / Krem', hexCode: '#EFEADF', colorGroup: 'neutral', compatibleColorIds: ['col_black', 'col_brown', 'col_camel', 'col_navy', 'col_olive', 'col_beige'], isActive: true },
    { id: 'col_gray', name: 'Gri', hexCode: '#8E8E93', colorGroup: 'neutral', compatibleColorIds: ['col_black', 'col_white', 'col_navy', 'col_burgundy', 'col_blue'], isActive: true },
    { id: 'col_navy', name: 'Lacivert', hexCode: '#1E2D4F', colorGroup: 'cool', compatibleColorIds: ['col_white', 'col_beige', 'col_cream', 'col_camel', 'col_gray', 'col_red'], isActive: true },
    { id: 'col_blue', name: 'Denim Mavi', hexCode: '#4E709D', colorGroup: 'cool', compatibleColorIds: ['col_white', 'col_black', 'col_beige', 'col_cream', 'col_camel', 'col_navy'], isActive: true },
    { id: 'col_brown', name: 'Kahverengi', hexCode: '#6B4C3B', colorGroup: 'earth', compatibleColorIds: ['col_cream', 'col_beige', 'col_white', 'col_black', 'col_olive', 'col_blue'], isActive: true },
    { id: 'col_camel', name: 'Taba / Camel', hexCode: '#B58454', colorGroup: 'earth', compatibleColorIds: ['col_white', 'col_black', 'col_navy', 'col_cream', 'col_blue'], isActive: true },
    { id: 'col_olive', name: 'Haki / Zeytin', hexCode: '#5B6748', colorGroup: 'earth', compatibleColorIds: ['col_white', 'col_cream', 'col_beige', 'col_black', 'col_brown'], isActive: true },
    { id: 'col_burgundy', name: 'Bordo', hexCode: '#6B2431', colorGroup: 'warm', compatibleColorIds: ['col_black', 'col_cream', 'col_beige', 'col_gray', 'col_navy'], isActive: true },
    { id: 'col_red', name: 'Kırmızı', hexCode: '#B8332A', colorGroup: 'warm', compatibleColorIds: ['col_black', 'col_white', 'col_navy', 'col_beige', 'col_blue'], isActive: true },
  ];
  for (const c of colors) {
    const { id, ...body } = c;
    await fsSet(`colors/${id}`, body, adminSession.idToken);
  }

  const occasions = [
    { id: 'occ_daily', name: 'Günlük', iconName: 'daily', sortOrder: 1, isActive: true },
    { id: 'occ_office', name: 'Ofis', iconName: 'office', sortOrder: 2, isActive: true },
    { id: 'occ_school', name: 'Okul', iconName: 'school', sortOrder: 3, isActive: true },
    { id: 'occ_event', name: 'Davet', iconName: 'event', sortOrder: 4, isActive: true },
    { id: 'occ_sport', name: 'Spor', iconName: 'sport', sortOrder: 5, isActive: true },
    { id: 'occ_dinner', name: 'Akşam Yemeği', iconName: 'dinner', sortOrder: 6, isActive: true },
  ];
  for (const o of occasions) {
    const { id, ...body } = o;
    await fsSet(`occasions/${id}`, body, adminSession.idToken);
  }
  console.log('  -> 10 kategori, 12 renk, 6 gidilecek yer yüklendi.');

  console.log('\n=== 4. Aşama: Kullanıcı Gardıropları (wardrobe_items) & Giyilme Kayıtları (wear_logs) ===');
  const u1 = sessions.user1;
  const user1Items = [
    { id: 'u1_item_1', title: 'Kahverengi Kuşaklı Kaban', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_brown', seasons: ['autumn', 'winter'], occasionIds: ['occ_office', 'occ_daily', 'occ_dinner'], imageUrl: HD.beigeTrench, brand: 'H&M', price: 3299, wearCount: 14, isFavorite: true },
    { id: 'u1_item_2', title: 'Siyah Basic Tişört', categoryId: 'cat_tshirt', slotType: 'top', colorId: 'col_black', seasons: ['spring', 'summer', 'autumn'], occasionIds: ['occ_daily', 'occ_school', 'occ_sport'], imageUrl: HD.whiteTee, brand: 'H&M', price: 499, wearCount: 22, isFavorite: true },
    { id: 'u1_item_3', title: 'Vizon V Yaka Tüylü Hırka', categoryId: 'cat_knit', slotType: 'top', colorId: 'col_beige', seasons: ['autumn', 'winter'], occasionIds: ['occ_office', 'occ_daily', 'occ_school'], imageUrl: HD.creamKnit, brand: 'H&M', price: 1499, wearCount: 9, isFavorite: true },
    { id: 'u1_item_4', title: 'Açık Mavi Straight Jean', categoryId: 'cat_jeans', slotType: 'bottom', colorId: 'col_blue', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_daily', 'occ_school'], imageUrl: HD.blueJeans, brand: 'H&M', price: 1799, wearCount: 19, isFavorite: true },
    { id: 'u1_item_5', title: 'Gri Yün Kruvaze Blazer', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_gray', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_office', 'occ_dinner', 'occ_event'], imageUrl: HD.blackBlazer, brand: 'H&M', price: 2899, wearCount: 11, isFavorite: true },
    { id: 'u1_item_6', title: 'Bordo Drapeli Şık Bluz', categoryId: 'cat_shirt', slotType: 'top', colorId: 'col_burgundy', seasons: ['spring', 'summer', 'autumn'], occasionIds: ['occ_office', 'occ_dinner'], imageUrl: HD.whiteShirt, brand: 'H&M', price: 1299, wearCount: 12, isFavorite: false },
    { id: 'u1_item_7', title: 'Açık Gri Bol Paça Pantolon', categoryId: 'cat_trousers', slotType: 'bottom', colorId: 'col_gray', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_office', 'occ_dinner', 'occ_event'], imageUrl: HD.blackTrousers, brand: 'H&M', price: 1699, wearCount: 15, isFavorite: true },
    { id: 'u1_item_8', title: 'Krem Saten Midi Etek', categoryId: 'cat_skirt', slotType: 'bottom', colorId: 'col_cream', seasons: ['spring', 'summer', 'autumn'], occasionIds: ['occ_dinner', 'occ_event', 'occ_office'], imageUrl: HD.beigeSkirt, brand: 'H&M', price: 1399, wearCount: 4, isFavorite: false },
    { id: 'u1_item_9', title: 'Siyah Uzun Kollu Triko Elbise', categoryId: 'cat_dress', slotType: 'one_piece', colorId: 'col_black', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_event', 'occ_dinner'], imageUrl: HD.blackDress, brand: 'H&M', price: 2499, wearCount: 2, isFavorite: true },
    { id: 'u1_item_10', title: 'Krem Retro Sneaker', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_cream', seasons: ['spring', 'summer', 'autumn'], occasionIds: ['occ_daily', 'occ_school', 'occ_sport'], imageUrl: HD.whiteSneaker, brand: 'H&M', price: 2199, wearCount: 28, isFavorite: true },
    { id: 'u1_item_11', title: 'Siyah Klasik Deri Loafer', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_black', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_office', 'occ_dinner', 'occ_event'], imageUrl: HD.loafer, brand: 'H&M', price: 2299, wearCount: 10, isFavorite: false },
    { id: 'u1_item_12', title: 'Vizon Süet Tote Çanta', categoryId: 'cat_bag', slotType: 'accessory', colorId: 'col_beige', seasons: ['spring', 'summer', 'autumn', 'winter'], occasionIds: ['occ_office', 'occ_daily', 'occ_dinner'], imageUrl: HD.brownBag, brand: 'H&M', price: 1899, wearCount: 0, isFavorite: false },
  ];

  for (const it of user1Items) {
    const { id, ...rest } = it;
    await fsSet(
      `wardrobe_items/${id}`,
      {
        userId: u1.uid,
        ...rest,
        imagePublicId: null,
        notes: 'H&M kapsül gardırop temel parçası',
        isArchived: false,
        lastWornAt: rest.wearCount > 0 ? now : null,
        createdAt: now,
        updatedAt: now,
      },
      u1.idToken,
    );
  }

  // wear_logs for user1
  for (let i = 0; i < 4; i++) {
    await fsSet(
      `wear_logs/u1_log_${i + 1}`,
      {
        userId: u1.uid,
        itemId: user1Items[i].id,
        wornAt: new Date(Date.now() - i * 86400000),
        dateKey: dateKeyOffset(-i),
      },
      u1.idToken,
    );
  }

  // Kadın ve Erkek kullanıcı gardıropları (H&M stüdyo görselleriyle)
  const extraWardrobes = [
    {
      session: sessions.user2,
      prefix: 'u2',
      items: [
        { title: 'Ekoseli Kruvaze Blazer', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_brown', seasons: ['autumn', 'winter'], occasionIds: ['occ_office'], imageUrl: HD.wPlaidBlazer, brand: 'H&M', price: 2799, wearCount: 8, isFavorite: true },
        { title: 'Siyah İnce Triko Kazak', categoryId: 'cat_knit', slotType: 'top', colorId: 'col_black', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_office'], imageUrl: HD.wBlackKnit, brand: 'H&M', price: 1199, wearCount: 10, isFavorite: false },
        { title: 'Siyah Pileli Midi Etek', categoryId: 'cat_skirt', slotType: 'bottom', colorId: 'col_black', seasons: ['autumn', 'winter'], occasionIds: ['occ_office', 'occ_dinner'], imageUrl: HD.wBlackSkirt, brand: 'H&M', price: 1599, wearCount: 9, isFavorite: true },
        { title: 'Siyah Topuklu Deri Bot', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_black', seasons: ['autumn', 'winter'], occasionIds: ['occ_office', 'occ_dinner'], imageUrl: HD.leatherBoots, brand: 'H&M', price: 2699, wearCount: 6, isFavorite: false },
        { title: 'Krem İşlemeli Ceket', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_cream', seasons: ['spring', 'autumn'], occasionIds: ['occ_office', 'occ_event'], imageUrl: HD.wCreamJacket, brand: 'H&M', price: 2999, wearCount: 5, isFavorite: true },
        { title: 'Bordo Asimetrik Saten Elbise', categoryId: 'cat_dress', slotType: 'one_piece', colorId: 'col_burgundy', seasons: ['spring', 'autumn'], occasionIds: ['occ_event', 'occ_dinner'], imageUrl: HD.wBurgundyDress, brand: 'H&M', price: 2399, wearCount: 2, isFavorite: true },
      ],
    },
    {
      session: sessions.user3,
      prefix: 'u3',
      items: [
        { title: 'Taba Süet Gömlek Ceket', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_camel', seasons: ['spring', 'autumn'], occasionIds: ['occ_daily', 'occ_dinner'], imageUrl: HD.mCamelJacket, brand: 'H&M', price: 2899, wearCount: 12, isFavorite: true },
        { title: 'Bej Bisiklet Yaka Triko', categoryId: 'cat_knit', slotType: 'top', colorId: 'col_beige', seasons: ['autumn', 'winter'], occasionIds: ['occ_daily', 'occ_school'], imageUrl: HD.mBeigeKnit, brand: 'H&M', price: 1299, wearCount: 14, isFavorite: true },
        { title: 'Krem-Lacivert Çizgili Kazak', categoryId: 'cat_knit', slotType: 'top', colorId: 'col_cream', seasons: ['autumn', 'winter'], occasionIds: ['occ_daily', 'occ_school'], imageUrl: HD.mStripedKnit, brand: 'H&M', price: 1499, wearCount: 8, isFavorite: false },
        { title: 'Açık Mavi Straight Jean', categoryId: 'cat_jeans', slotType: 'bottom', colorId: 'col_blue', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_daily', 'occ_school'], imageUrl: HD.mLightJeans, brand: 'H&M', price: 1799, wearCount: 18, isFavorite: true },
        { title: 'Haki Kargo Pantolon', categoryId: 'cat_trousers', slotType: 'bottom', colorId: 'col_olive', seasons: ['spring', 'autumn'], occasionIds: ['occ_daily', 'occ_sport'], imageUrl: HD.mOliveCargo, brand: 'H&M', price: 1699, wearCount: 11, isFavorite: false },
        { title: 'Krem Minimal Deri Sneaker', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_cream', seasons: ['spring', 'summer', 'autumn'], occasionIds: ['occ_daily', 'occ_sport'], imageUrl: HD.mCreamSneaker, brand: 'H&M', price: 2299, wearCount: 24, isFavorite: true },
      ],
    },
    {
      session: sessions.user4,
      prefix: 'u4',
      items: [
        { title: 'Buz Mavisi Düşük Omuz Triko', categoryId: 'cat_knit', slotType: 'top', colorId: 'col_blue', seasons: ['autumn', 'winter'], occasionIds: ['occ_school', 'occ_daily'], imageUrl: HD.navySweater, brand: 'H&M', price: 1299, wearCount: 4, isFavorite: true },
        { title: 'Krem Peluş Yaka Ceket', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_cream', seasons: ['autumn', 'winter'], occasionIds: ['occ_daily', 'occ_school'], imageUrl: HD.denimJacket, brand: 'H&M', price: 2499, wearCount: 6, isFavorite: false },
        { title: 'Beyaz Düz Kesim Jean', categoryId: 'cat_jeans', slotType: 'bottom', colorId: 'col_white', seasons: ['spring', 'summer', 'autumn'], occasionIds: ['occ_daily'], imageUrl: HD.wWhiteJeans, brand: 'H&M', price: 1699, wearCount: 7, isFavorite: true },
        { title: 'Bordo Süet Sneaker', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_burgundy', seasons: ['spring', 'autumn'], occasionIds: ['occ_daily', 'occ_school'], imageUrl: HD.wBurgundySneaker, brand: 'H&M', price: 1999, wearCount: 5, isFavorite: false },
      ],
    },
    {
      session: sessions.admin,
      prefix: 'adm',
      items: [
        { title: 'Kahverengi Kemerli Ceket', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_brown', seasons: ['spring', 'autumn'], occasionIds: ['occ_office', 'occ_daily'], imageUrl: HD.wBrownBeltedJacket, brand: 'H&M', price: 2999, wearCount: 11, isFavorite: true },
        { title: 'Zümrüt Yeşili Fit Hırka', categoryId: 'cat_knit', slotType: 'top', colorId: 'col_olive', seasons: ['spring', 'autumn'], occasionIds: ['occ_office', 'occ_daily'], imageUrl: HD.wGreenCardigan, brand: 'H&M', price: 1399, wearCount: 9, isFavorite: true },
        { title: 'Koyu Lacivert Yüksek Bel Jean', categoryId: 'cat_jeans', slotType: 'bottom', colorId: 'col_navy', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_office', 'occ_daily'], imageUrl: HD.wDarkJeans, brand: 'H&M', price: 1799, wearCount: 12, isFavorite: false },
        { title: 'Siyah Minimal Omuz Çantası', categoryId: 'cat_bag', slotType: 'accessory', colorId: 'col_black', seasons: ['spring', 'summer', 'autumn', 'winter'], occasionIds: ['occ_office', 'occ_dinner'], imageUrl: HD.wBlackBag, brand: 'H&M', price: 1599, wearCount: 15, isFavorite: true },
      ],
    },
    {
      session: sessions.stylist1,
      prefix: 'sty1',
      items: [
        { title: 'Kahverengi Gömlek-Pantolon Takım', categoryId: 'cat_dress', slotType: 'one_piece', colorId: 'col_brown', seasons: ['spring', 'autumn'], occasionIds: ['occ_office', 'occ_dinner'], imageUrl: HD.wBrownSet, brand: 'H&M', price: 3299, wearCount: 7, isFavorite: true },
        { title: 'Kahve Tüvit Kısa Hırka', categoryId: 'cat_knit', slotType: 'top', colorId: 'col_brown', seasons: ['autumn', 'winter'], occasionIds: ['occ_office', 'occ_daily'], imageUrl: HD.wTweedCardigan, brand: 'H&M', price: 1899, wearCount: 10, isFavorite: true },
        { title: 'Bordo Yırtmaçlı Midi Etek', categoryId: 'cat_skirt', slotType: 'bottom', colorId: 'col_burgundy', seasons: ['spring', 'autumn'], occasionIds: ['occ_office', 'occ_dinner'], imageUrl: HD.wBurgundySkirt, brand: 'H&M', price: 1499, wearCount: 6, isFavorite: false },
        { title: 'Kırmızı Topuklu Mule', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_red', seasons: ['spring', 'summer', 'autumn'], occasionIds: ['occ_dinner', 'occ_event'], imageUrl: HD.wRedHeel, brand: 'H&M', price: 1999, wearCount: 4, isFavorite: true },
      ],
    },
    {
      session: sessions.stylist2,
      prefix: 'sty2',
      items: [
        { title: 'Siyah Deri Ceket', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_black', seasons: ['autumn', 'winter'], occasionIds: ['occ_daily', 'occ_dinner'], imageUrl: HD.mLeatherJacket, brand: 'H&M', price: 3999, wearCount: 9, isFavorite: true },
        { title: 'Acı Kahve Balıkçı Yaka Kazak', categoryId: 'cat_knit', slotType: 'top', colorId: 'col_brown', seasons: ['autumn', 'winter'], occasionIds: ['occ_office', 'occ_dinner'], imageUrl: HD.mBrownTurtle, brand: 'H&M', price: 1599, wearCount: 11, isFavorite: true },
        { title: 'Siyah Pileli Kumaş Pantolon', categoryId: 'cat_trousers', slotType: 'bottom', colorId: 'col_black', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_office', 'occ_dinner'], imageUrl: HD.mBlackTrousers, brand: 'H&M', price: 1899, wearCount: 13, isFavorite: true },
        { title: 'Kahverengi Süet Chelsea Bot', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_brown', seasons: ['autumn', 'winter'], occasionIds: ['occ_office', 'occ_daily'], imageUrl: HD.mBrownBoot, brand: 'H&M', price: 2999, wearCount: 8, isFavorite: false },
      ],
    },
    {
      session: sessions.mod1,
      prefix: 'mod1',
      items: [
        { title: 'Lacivert Şık İkili Takım', categoryId: 'cat_dress', slotType: 'one_piece', colorId: 'col_navy', seasons: ['spring', 'autumn'], occasionIds: ['occ_office', 'occ_dinner'], imageUrl: HD.wNavySet, brand: 'H&M', price: 3199, wearCount: 6, isFavorite: true },
        { title: 'Siyah Kısa Ceket', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_black', seasons: ['spring', 'autumn'], occasionIds: ['occ_office', 'occ_daily'], imageUrl: HD.blackJacket, brand: 'H&M', price: 2499, wearCount: 10, isFavorite: true },
        { title: 'Taba Süet Loafer', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_camel', seasons: ['spring', 'autumn'], occasionIds: ['occ_office', 'occ_daily'], imageUrl: HD.wSuedeLoafer, brand: 'H&M', price: 2199, wearCount: 12, isFavorite: false },
      ],
    },
    {
      session: sessions.mod2,
      prefix: 'mod2',
      items: [
        { title: 'Lacivert Klasik Blazer', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_navy', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_office', 'occ_dinner'], imageUrl: HD.mNavyBlazer, brand: 'H&M', price: 3199, wearCount: 8, isFavorite: true },
        { title: 'Krem Cepli Overshirt Ceket', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_cream', seasons: ['spring', 'autumn'], occasionIds: ['occ_daily'], imageUrl: HD.mCreamOvershirt, brand: 'H&M', price: 1999, wearCount: 7, isFavorite: false },
        { title: 'Siyah Klasik Deri Derby', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_black', seasons: ['spring', 'autumn', 'winter'], occasionIds: ['occ_office', 'occ_event'], imageUrl: HD.mBlackDerby, brand: 'H&M', price: 2799, wearCount: 11, isFavorite: true },
      ],
    },
  ];

  for (const group of extraWardrobes) {
    let idx = 1;
    for (const it of group.items) {
      await fsSet(
        `wardrobe_items/${group.prefix}_item_${idx++}`,
        {
          userId: group.session.uid,
          ...it,
          imagePublicId: null,
          notes: null,
          isArchived: false,
          lastWornAt: now,
          createdAt: now,
          updatedAt: now,
        },
        group.session.idToken,
      );
    }
  }
  console.log('  -> 29 HD kıyafet ve giyilme kaydı yüklendi.');

  console.log('\n=== 5. Aşama: Kombinler (outfits) ve Takvim Planları (outfit_schedules) ===');
  const u1Outfits = [
    { id: 'u1_outfit_1', name: 'Minimalist Ofis Şıklığı', itemIds: ['u1_item_6', 'u1_item_7', 'u1_item_1', 'u1_item_11'], occasionId: 'occ_office', season: 'autumn', source: 'manual', coverImageUrl: HD.beigeTrench, isFavorite: true, wearCount: 6 },
    { id: 'u1_outfit_2', name: 'Hafta Sonu Kahve Kombini', itemIds: ['u1_item_2', 'u1_item_4', 'u1_item_10'], occasionId: 'occ_daily', season: 'spring', source: 'swipe', coverImageUrl: HD.blueJeans, isFavorite: true, wearCount: 9 },
    { id: 'u1_outfit_3', name: 'Akşam Yemeği Siyah-Ekru', itemIds: ['u1_item_9', 'u1_item_5', 'u1_item_11'], occasionId: 'occ_dinner', season: 'autumn', source: 'suggestion', coverImageUrl: HD.blackDress, isFavorite: true, wearCount: 3 },
    { id: 'u1_outfit_4', name: 'Serin Gün Triko & Jean', itemIds: ['u1_item_3', 'u1_item_4', 'u1_item_1', 'u1_item_10'], occasionId: 'occ_daily', season: 'autumn', source: 'suggestion', coverImageUrl: HD.creamKnit, isFavorite: false, wearCount: 4 },
  ];
  for (const o of u1Outfits) {
    const { id, ...body } = o;
    await fsSet(
      `outfits/${id}`,
      { userId: u1.uid, ...body, createdAt: now, updatedAt: now },
      u1.idToken,
    );
  }

  const u1Schedules = [
    { id: 'u1_sched_1', offset: 0, outfit: u1Outfits[0], note: 'Pazartesi sunum günü', isWorn: true },
    { id: 'u1_sched_2', offset: 1, outfit: u1Outfits[3], note: 'Serin hava — trençkot ekle', isWorn: false },
    { id: 'u1_sched_3', offset: 2, outfit: u1Outfits[2], note: 'Akşam yemeği buluşması', isWorn: false },
    { id: 'u1_sched_4', offset: 4, outfit: u1Outfits[1], note: 'Hafta sonu yürüyüş', isWorn: false },
  ];
  for (const sc of u1Schedules) {
    await fsSet(
      `outfit_schedules/${sc.id}`,
      {
        userId: u1.uid,
        dateKey: dateKeyOffset(sc.offset),
        outfitId: sc.outfit.id,
        outfitName: sc.outfit.name,
        coverImageUrl: sc.outfit.coverImageUrl,
        occasionId: sc.outfit.occasionId,
        note: sc.note,
        isWorn: sc.isWorn,
        createdAt: now,
      },
      u1.idToken,
    );
  }
  console.log('  -> 4 kombin ve 4 takvim planı yüklendi.');

  console.log('\n=== 6. Aşama: Keşfet Lookbook Gönderileri (6 Onaylı + 2 Onay Bekleyen) & Parçaları ===');
  const s1 = sessions.stylist1;
  const s2 = sessions.stylist2;
  const discoverPosts = [
    {
      id: 'seed_post_1', author: s1, title: 'Minimalist Sonbahar Ofis Kombini',
      description: 'Bej trençkot, beyaz poplin gömlek ve siyah kumaş pantolon ile zahmetsiz şıklık.',
      imageUrl: HD.lookOffice, occasionId: 'occ_office', season: 'autumn', status: 'approved', likeCount: 24, saveCount: 15,
      items: [
        { title: 'Bej Kruvaze Trençkot', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_beige', brand: 'Mango', productUrl: 'https://shop.mango.com' },
        { title: 'Beyaz Poplin Gömlek', categoryId: 'cat_shirt', slotType: 'top', colorId: 'col_white', brand: 'Massimo Dutti', productUrl: 'https://www.massimodutti.com' },
        { title: 'Siyah Kumaş Pantolon', categoryId: 'cat_trousers', slotType: 'bottom', colorId: 'col_black', brand: 'COS', productUrl: 'https://www.cos.com' },
      ],
    },
    {
      id: 'seed_post_2', author: s1, title: 'Hafta Sonu Ekru Triko & Denim',
      description: 'Yumuşak ekru triko, düz kesim mavi jean ve beyaz sneaker ile gün boyu rahatlık.',
      imageUrl: HD.lookCasual, occasionId: 'occ_daily', season: 'autumn', status: 'approved', likeCount: 31, saveCount: 19,
      items: [
        { title: 'Ekru Yün Triko Kazak', categoryId: 'cat_knit', slotType: 'top', colorId: 'col_cream', brand: 'COS', productUrl: 'https://www.cos.com' },
        { title: 'Düz Kesim Mavi Jean', categoryId: 'cat_jeans', slotType: 'bottom', colorId: 'col_blue', brand: 'Levi\'s', productUrl: 'https://www.levis.com.tr' },
        { title: 'Beyaz Deri Sneaker', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_white', brand: 'Veja', productUrl: 'https://www.veja-store.com' },
      ],
    },
    {
      id: 'seed_post_3', author: s2, title: 'Akşam Yemeği Monokrom Siyah',
      description: 'Siyah blazer ve minimalist elbise ile zamansız akşam stili.',
      imageUrl: HD.lookEvening, occasionId: 'occ_dinner', season: 'autumn', status: 'approved', likeCount: 42, saveCount: 27,
      items: [
        { title: 'Siyah Oversize Blazer', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_black', brand: 'Zara', productUrl: 'https://www.zara.com' },
        { title: 'Siyah Minimalist Elbise', categoryId: 'cat_dress', slotType: 'one_piece', colorId: 'col_black', brand: 'Vakko', productUrl: null },
        { title: 'Siyah Deri Loafer', categoryId: 'cat_shoes', slotType: 'shoes', colorId: 'col_black', brand: 'Desa', productUrl: null },
      ],
    },
    {
      id: 'seed_post_4', author: s1, title: 'Editoryal Krem & Taba Uyumu',
      description: 'Toprak tonlarında sakin ve lüks görünümlü kapsül kombin.',
      imageUrl: HD.lookMinimal, occasionId: 'occ_office', season: 'spring', status: 'approved', likeCount: 19, saveCount: 12,
      items: [
        { title: 'Saten Midi Etek', categoryId: 'cat_skirt', slotType: 'bottom', colorId: 'col_beige', brand: 'İpekyol', productUrl: 'https://www.ipekyol.com.tr' },
        { title: 'Beyaz Pamuklu Tişört', categoryId: 'cat_tshirt', slotType: 'top', colorId: 'col_white', brand: 'COS', productUrl: 'https://www.cos.com' },
        { title: 'Kahverengi Omuz Çantası', categoryId: 'cat_bag', slotType: 'accessory', colorId: 'col_brown', brand: 'Polène', productUrl: null },
      ],
    },
    {
      id: 'seed_post_5', author: s2, title: 'Şehirde Sokak Stili',
      description: 'Katmanlı sonbahar yürüyüş kombini — hafif yağmur için ideal.',
      imageUrl: HD.lookStreet, occasionId: 'occ_daily', season: 'autumn', status: 'approved', likeCount: 16, saveCount: 8,
      items: [
        { title: 'Siyah Deri Ceket', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_black', brand: 'Mango', productUrl: 'https://shop.mango.com' },
        { title: 'Beyaz Basic Tişört', categoryId: 'cat_tshirt', slotType: 'top', colorId: 'col_white', brand: 'Uniqlo', productUrl: null },
      ],
    },
    {
      id: 'seed_post_6', author: s1, title: 'Bahar Davet Şıklığı',
      description: 'Hafif dokular ve nötr tonlarla zarif davet görünümü.',
      imageUrl: HD.lookSpring, occasionId: 'occ_event', season: 'spring', status: 'approved', likeCount: 28, saveCount: 21,
      items: [
        { title: 'Bej Midi Etek', categoryId: 'cat_skirt', slotType: 'bottom', colorId: 'col_beige', brand: 'Massimo Dutti', productUrl: 'https://www.massimodutti.com' },
        { title: 'Ekru Bluz', categoryId: 'cat_shirt', slotType: 'top', colorId: 'col_cream', brand: 'Zara', productUrl: null },
      ],
    },
    // 2 PENDING posts for Moderator queue!
    {
      id: 'seed_post_pending_1', author: s1, title: 'Kışlık Katmanlı Palto Kombini',
      description: 'Soğuk kış günleri için yün palto ve ekru triko uyumu (Moderatör onayı bekliyor).',
      imageUrl: HD.lookWinter, occasionId: 'occ_office', season: 'winter', status: 'pending', likeCount: 0, saveCount: 0,
      items: [
        { title: 'Ekru Yün Triko', categoryId: 'cat_knit', slotType: 'top', colorId: 'col_cream', brand: 'COS', productUrl: null },
      ],
    },
    {
      id: 'seed_post_pending_2', author: s2, title: 'Kampüs & Okul Günlük Stili',
      description: 'Denim ceket, basic tişört ve rahat sneaker ile zahmetsiz kampüs görünümü.',
      imageUrl: HD.lookAutumn, occasionId: 'occ_school', season: 'spring', status: 'pending', likeCount: 0, saveCount: 0,
      items: [
        { title: 'Denim Ceket', categoryId: 'cat_outerwear', slotType: 'outerwear', colorId: 'col_blue', brand: 'Levi\'s', productUrl: null },
      ],
    },
  ];

  for (const p of discoverPosts) {
    await fsSet(
      `discover_posts/${p.id}`,
      {
        authorId: p.author.uid,
        authorName: p.author.displayName,
        authorRole: p.author.role,
        title: p.title,
        description: p.description,
        imageUrl: p.imageUrl,
        imagePublicId: null,
        occasionId: p.occasionId,
        season: p.season,
        status: p.status,
        moderationNote: null,
        likeCount: p.likeCount,
        saveCount: p.saveCount,
        createdAt: now,
        updatedAt: now,
      },
      adminSession.idToken,
    );
    let sortOrder = 0;
    for (const item of p.items) {
      await fsSet(
        `discover_post_items/${p.id}_item_${sortOrder + 1}`,
        {
          postId: p.id,
          authorId: p.author.uid,
          title: item.title,
          categoryId: item.categoryId,
          slotType: item.slotType,
          colorId: item.colorId,
          brand: item.brand,
          productUrl: item.productUrl,
          sortOrder: sortOrder++,
        },
        adminSession.idToken,
      );
    }
  }
  console.log('  -> 8 Lookbook (6 onaylı + 2 onay bekleyen) ve parçaları yüklendi.');

  console.log('\n=== 7. Aşama: Beğeniler (post_likes), Klasörler (saved_collections) ve Öğeleri ===');
  for (const postId of ['seed_post_1', 'seed_post_2', 'seed_post_3']) {
    const post = discoverPosts.find((p) => p.id === postId);
    const likePath = `post_likes/${u1.uid}_${postId}`;
    if (!(await fsGet(likePath, u1.idToken))) {
      await fsSet(
        likePath,
        {
          userId: u1.uid,
          postId,
          postTitle: post.title,
          postImageUrl: post.imageUrl,
          createdAt: now,
        },
        u1.idToken,
      );
    }
  }

  const u1Collections = [
    {
      id: 'u1_col_office', name: 'Ofis Kombinlerim', collectionType: 'lookbook', coverImageUrl: HD.lookOffice,
      items: [
        { targetType: 'discover_post', targetId: 'seed_post_1', previewTitle: 'Minimalist Sonbahar Ofis Kombini', previewImageUrl: HD.lookOffice },
        { targetType: 'outfit', targetId: 'u1_outfit_1', previewTitle: 'Minimalist Ofis Şıklığı', previewImageUrl: HD.beigeTrench },
        { targetType: 'wardrobe_item', targetId: 'u1_item_5', previewTitle: 'Siyah Oversize Blazer', previewImageUrl: HD.blackBlazer },
      ],
    },
    {
      id: 'u1_col_weekend', name: 'Hafta Sonu İlham', collectionType: 'lookbook', coverImageUrl: HD.lookCasual,
      items: [
        { targetType: 'discover_post', targetId: 'seed_post_2', previewTitle: 'Hafta Sonu Ekru Triko & Denim', previewImageUrl: HD.lookCasual },
        { targetType: 'outfit', targetId: 'u1_outfit_2', previewTitle: 'Hafta Sonu Kahve Kombini', previewImageUrl: HD.blueJeans },
      ],
    },
    {
      id: 'u1_col_packing', name: 'Kapadokya Hafta Sonu Bavulu', collectionType: 'packing_list', coverImageUrl: HD.beigeTrench,
      items: [
        { targetType: 'wardrobe_item', targetId: 'u1_item_1', previewTitle: 'Bej Kruvaze Trençkot', previewImageUrl: HD.beigeTrench },
        { targetType: 'wardrobe_item', targetId: 'u1_item_3', previewTitle: 'Ekru Yün Triko Kazak', previewImageUrl: HD.creamKnit },
        { targetType: 'wardrobe_item', targetId: 'u1_item_4', previewTitle: 'Düz Kesim Mavi Jean', previewImageUrl: HD.blueJeans },
        { targetType: 'wardrobe_item', targetId: 'u1_item_10', previewTitle: 'Beyaz Deri Sneaker', previewImageUrl: HD.whiteSneaker },
      ],
    },
  ];
  for (const col of u1Collections) {
    await fsSet(
      `saved_collections/${col.id}`,
      {
        userId: u1.uid,
        name: col.name,
        collectionType: col.collectionType,
        coverImageUrl: col.coverImageUrl,
        itemCount: col.items.length,
        createdAt: now,
        updatedAt: now,
      },
      u1.idToken,
    );
    let idx = 1;
    for (const item of col.items) {
      await fsSet(
        `saved_collection_items/${col.id}_item_${idx++}`,
        {
          collectionId: col.id,
          userId: u1.uid,
          ...item,
          createdAt: now,
        },
        u1.idToken,
      );
    }
  }
  console.log('  -> Beğeniler, 2 klasör ve 1 bavul listesi yüklendi.');

  console.log('\n=== 8. Aşama: Stil Soruları (style_requests), Şikayetler (content_reports) ve Bildirimler ===');
  // 1 answered style request: önce user1 'open' olarak oluşturur, ardından stylist1 'answered' olarak yanıtlar (firestore.rules uyumlu)
  if (!(await fsGet('style_requests/seed_req_1', adminSession.idToken))) {
    await fsSet(
      'style_requests/seed_req_1',
      {
        userId: u1.uid,
        userName: u1.displayName,
        wardrobeItemId: 'u1_item_1',
        itemImageUrl: HD.beigeTrench,
        occasionId: 'occ_office',
        question: 'Bej trençkotumu hafta içi ofis sunumunda hangi renklerle kombinlemeliyim?',
        status: 'open',
        stylistId: null,
        stylistName: null,
        answer: null,
        recommendedColorIds: [],
        createdAt: new Date(Date.now() - 86400000),
        answeredAt: null,
      },
      u1.idToken,
    );
    await fsPatchFields(
      'style_requests/seed_req_1',
      {
        status: 'answered',
        stylistId: s1.uid,
        stylistName: s1.displayName,
        answer: 'Bej trençkotun altına beyaz poplin gömlek, siyah pileli kumaş pantolon ve siyah loafer seçerek hem sade hem güçlü bir ofis silueti yakalayabilirsin.',
        recommendedColorIds: ['col_white', 'col_black', 'col_brown'],
        answeredAt: now,
      },
      s1.idToken,
    );
  }
  // 1 open style request for stylist panel
  await fsSet(
    'style_requests/seed_req_2',
    {
      userId: u1.uid,
      userName: u1.displayName,
      wardrobeItemId: 'u1_item_8',
      itemImageUrl: HD.beigeSkirt,
      occasionId: 'occ_dinner',
      question: 'Saten midi eteğimi serin bir akşam yemeği için nasıl katmanlayabilirim?',
      status: 'open',
      stylistId: null,
      stylistName: null,
      answer: null,
      recommendedColorIds: [],
      createdAt: now,
      answeredAt: null,
    },
    u1.idToken,
  );

  // 1 open content report for moderator queue
  await fsSet(
    'content_reports/seed_report_1',
    {
      postId: 'seed_post_5',
      postTitle: 'Şehirde Sokak Stili',
      reporterId: u1.uid,
      reason: 'broken_link',
      details: 'Ceket ürün linki kontrol edilebilir mi?',
      status: 'open',
      reviewedBy: null,
      actionTaken: null,
      createdAt: now,
      reviewedAt: null,
    },
    u1.idToken,
  );

  // Notifications
  const notifications = [
    { id: 'notif_u1_1', userId: u1.uid, type: 'style_answered', title: 'Stil Danışmanı Yanıtladı', body: 'Selin Stilist, bej trençkot soruna önerisini yazdı.', relatedId: 'seed_req_1', isRead: false },
    { id: 'notif_u1_2', userId: u1.uid, type: 'system', title: 'VarDrop\'a Hoş Geldin', body: '12 parçalık kapsül gardırobun ve 4 kombinin hazır.', relatedId: null, isRead: true },
    { id: 'notif_s1_1', userId: s1.uid, type: 'post_approved', title: 'Lookbook Yayında', body: 'Minimalist Sonbahar Ofis Kombini Keşfet akışında yayınlandı.', relatedId: 'seed_post_1', isRead: false },
    { id: 'notif_m1_1', userId: sessions.mod1.uid, type: 'system', title: 'Moderasyon Kuyruğu', body: 'Onay bekleyen 2 Lookbook ve 1 açık şikayet bulunuyor.', relatedId: 'seed_post_pending_1', isRead: false },
  ];
  for (const n of notifications) {
    const { id, ...body } = n;
    await fsSet(`notifications/${id}`, { ...body, createdAt: now }, adminSession.idToken);
  }

  console.log('\n✅ TÜM 10 KULLANICI, 4 ROL VE 16 KOLEKSİYON HD VERİLERİ BAŞARIYLA YÜKLENDİ!');
}

main().catch((err) => {
  console.error('HATA:', err);
  process.exit(1);
});
