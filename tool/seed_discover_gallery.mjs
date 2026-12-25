// VarDrop — MobilGaleri kaynaklı 34 onaylı Keşfet Lookbook gönderisi yükleyici.
// Çalıştırma: node tool/seed_discover_gallery.mjs

const PROJECT_ID = 'vardrop-74854';
const API_KEY = 'AIzaSyD2oZTh6gIVpIYuLDnrMxDUhHj_k_b7FJA';
const DEFAULT_PASS = 'VarDrop123!';

const AUTH_BASE = 'https://identitytoolkit.googleapis.com/v1/accounts';
const FS_BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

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

async function signIn(email, password) {
  const res = await fetch(`${AUTH_BASE}:signInWithPassword?key=${API_KEY}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password, returnSecureToken: true }),
  });
  const data = await res.json();
  if (!res.ok) throw new Error(`Auth error (${email}): ${JSON.stringify(data)}`);
  return { uid: data.localId, idToken: data.idToken };
}

async function fsSet(docPath, data, idToken) {
  const fields = {};
  for (const [k, v] of Object.entries(data)) {
    fields[k] = toFsValue(v);
  }
  const res = await fetch(`${FS_BASE}/${docPath}`, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${idToken}`,
    },
    body: JSON.stringify({ fields }),
  });
  if (!res.ok) {
    throw new Error(`Firestore PATCH ${docPath} failed: ${await res.text()}`);
  }
}

const TEMPLATES = [
  { title: 'Minimalist Şehir Şıklığı', desc: 'Temiz kesimler ve nötr tonlarla zahmetsiz günlük görünüm.', occ: 'occ_daily', season: 'autumn', cat: 'cat_outerwear', slot: 'outerwear', col: 'col_beige', brand: 'Zara' },
  { title: 'Modern Ofis Silüeti', desc: 'Klasik blazer ve keskin hatlarla profesyonel ofis stili.', occ: 'occ_office', season: 'autumn', cat: 'cat_outerwear', slot: 'outerwear', col: 'col_black', brand: 'Massimo Dutti' },
  { title: 'Hafta Sonu Kahve Kombini', desc: 'Rahat triko ve günlük dokularla sıcak hafta sonu tarzı.', occ: 'occ_daily', season: 'spring', cat: 'cat_knit', slot: 'top', col: 'col_cream', brand: 'H&M' },
  { title: 'Kampüs & Okul Rahatlığı', desc: 'Gün boyu konfor sunan modern ve dinamik katmanlı stil.', occ: 'occ_school', season: 'autumn', cat: 'cat_tshirt', slot: 'top', col: 'col_navy', brand: 'Pull&Bear' },
  { title: 'Akşam Yemeği Zarafeti', desc: 'Koyu tonlar ve minimal aksesuarlarla sofistike akşam stili.', occ: 'occ_dinner', season: 'winter', cat: 'cat_dress', slot: 'fullbody', col: 'col_black', brand: 'Mango' },
  { title: 'Sonbahar Toprak Tonları', desc: 'Acı kahve, camel ve ekru uyumuyla sıcak mevsim geçişi.', occ: 'occ_daily', season: 'autumn', cat: 'cat_outerwear', slot: 'outerwear', col: 'col_brown', brand: 'COS' },
  { title: 'Editoryal Davet Görünümü', desc: 'Özel akşamlar için abartısız ama etkileyici modern çizgi.', occ: 'occ_event', season: 'spring', cat: 'cat_shirt', slot: 'top', col: 'col_burgundy', brand: 'Network' },
  { title: 'Spor & Aktif Şehir Stili', desc: 'Yürüyüş ve günlük koşturmaca için hafif sportif kombin.', occ: 'occ_sport', season: 'spring', cat: 'cat_shoes', slot: 'shoes', col: 'col_white', brand: 'Nike' },
  { title: 'Monokrom Siyah Duruş', desc: 'Baştan aşağı siyah dokularla zamansız editoryal silüet.', occ: 'occ_dinner', season: 'winter', cat: 'cat_pants', slot: 'bottom', col: 'col_black', brand: 'Zara' },
  { title: 'Yumuşak Triko Katmanı', desc: 'Serin günlerde sıcak tutan hafif dokulu triko kombini.', occ: 'occ_daily', season: 'winter', cat: 'cat_knit', slot: 'top', col: 'col_grey', brand: 'H&M' },
  { title: 'İlkbahar Pastel Esintisi', desc: 'Açık tonlar ve ferah kumaşlarla bahar enerjisi.', occ: 'occ_daily', season: 'spring', cat: 'cat_shirt', slot: 'top', col: 'col_cream', brand: 'Mango' },
  { title: 'Smart Casual Toplantı', desc: 'Ne çok resmi ne çok spor — dengeli toplantı kombini.', occ: 'occ_office', season: 'spring', cat: 'cat_pants', slot: 'bottom', col: 'col_beige', brand: 'Massimo Dutti' },
  { title: 'Kışlık Katmanlı Palto', desc: 'Soğuk havalarda stilinden ödün vermeyen sıcak katmanlar.', occ: 'occ_daily', season: 'winter', cat: 'cat_outerwear', slot: 'outerwear', col: 'col_brown', brand: 'COS' },
  { title: 'Zamansız Denim Uyumu', desc: 'Klasik denim ve sade üstlerle her ortama uyan kombin.', occ: 'occ_school', season: 'spring', cat: 'cat_jeans', slot: 'bottom', col: 'col_blue', brand: 'Levi\'s' },
  { title: 'Yaz Akşamı Minimalizmi', desc: 'Nefes alan dokularla sıcak yaz akşamları için şık seçim.', occ: 'occ_dinner', season: 'summer', cat: 'cat_skirt', slot: 'bottom', col: 'col_white', brand: 'Zara' },
  { title: 'Haki & Nötr Sokak Stili', desc: 'Haki tonları ve krem detaylarla modern şehir görünümü.', occ: 'occ_daily', season: 'autumn', cat: 'cat_outerwear', slot: 'outerwear', col: 'col_khaki', brand: 'Bershka' },
  { title: 'Klasik Loafer & Pantolon', desc: 'İnce kesim pantolon ve klasik ayakkabıyla keskin stil.', occ: 'occ_office', season: 'autumn', cat: 'cat_shoes', slot: 'shoes', col: 'col_black', brand: 'Massimo Dutti' },
];

async function main() {
  console.log('Admin ve Stylist oturumları açılıyor...');
  const admin = await signIn('admin@vardrop.app', DEFAULT_PASS);
  const s1 = await signIn('stylist1@vardrop.app', DEFAULT_PASS);
  const s2 = await signIn('stylist2@vardrop.app', DEFAULT_PASS);

  const authors = [
    { uid: s1.uid, name: 'Selin Aksoy', role: 'stylist' },
    { uid: s2.uid, name: 'Mert Karahan', role: 'stylist' },
  ];

  const now = Date.now();
  const total = 34;

  for (let i = 1; i <= total; i++) {
    const pad = String(i).padStart(2, '0');
    const id = `gallery_post_${pad}`;
    const tpl = TEMPLATES[(i - 1) % TEMPLATES.length];
    const author = authors[(i - 1) % authors.length];
    const ts = new Date(now - i * 3600 * 1000);

    await fsSet(
      `discover_posts/${id}`,
      {
        authorId: author.uid,
        authorName: author.name,
        authorRole: author.role,
        title: i > TEMPLATES.length ? `${tpl.title} #${Math.ceil(i / TEMPLATES.length)}` : tpl.title,
        description: tpl.desc,
        imageUrl: `assets/discover/look_${pad}.jpg`,
        imagePublicId: null,
        occasionId: tpl.occ,
        season: tpl.season,
        status: 'approved',
        moderationNote: null,
        likeCount: 8 + ((i * 7) % 35),
        saveCount: 3 + ((i * 5) % 19),
        createdAt: ts,
        updatedAt: ts,
      },
      admin.idToken,
    );

    // Not: Toplu galeri fotoğraflarına uydurma parça kırılımı eklenmez;
    // "Parçaları Gör" yalnızca stilistlerin gerçek parça girdiği kombinlerde görünür.
  }

  console.log(`Başarılı! ${total} yeni Keşfet Lookbook gönderisi Firestore'a yüklendi.`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
