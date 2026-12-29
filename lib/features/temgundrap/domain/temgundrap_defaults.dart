const defaultTemgundrapUnitTitle = 'KOVANCILAR J.KOMD.ÖZ.HRK.TB.K.LIĞI';
const defaultTemgundrapIssuingUnit = 'ELAZIĞ İL J.K.LIĞI\nJ.KOMD.ÖZ.HRK.K.LIĞI';
const legacyTemgundrapIssuingUnit = 'ELAZIĞ İL J.K.LIĞI\nJ.KOMD.ÖZ.K.LIĞI';

const defaultTemgundrapPurposes = <String>[
  'GÖREVLENDİRME',
  'TERÖRLE MÜCADELE HAREKATI KAPSAMINDA\nKEŞİF/GÖZETLEME',
  'KIŞLA EMNİYETİ',
  'ASAYİŞ',
  'YOL EMNİYETİ',
  'ARAMA / TARAMA',
  'DEVRİYE',
  'KORUMA',
  'NAKİL EMNİYETİ',
  'KONTROL NOKTASI',
  'DİĞER',
];

const customTemgundrapOperationArea = 'ELLE EKLE';

const defaultTemgundrapOperationAreas = <String>[
  'ELAZIĞ İL J.K.LIĞI',
  'GÜLÜŞKÜR J.KRK.K.LIĞI\nBİNGÖL/BAŞYURT J.KRK.K.LIĞI ARASI',
  'KOVANCILAR-HEYBET TEPE BÖLGESİ',
  'KOVANCILAR J.KOMD.ÖZ.HRK.TB.K.LIĞI',
  'KOVANCILAR AÜB.',
  'GÜLÜŞKÜR J.KRK.K.LIĞI',
  'ELAZIĞ İL MERKEZ',
  'GÜLÜŞKÜR J.KRK.K.LIĞI TUNCELİ/ELMALIK J.KRK.K.LIĞI ARASI',
  'AĞIN İLÇE J.K.LIĞI',
  'ALACAKAYA İLÇE J.K.LIĞI',
  'ARICAK İLÇE J.K.LIĞI',
  'BASKİL İLÇE J.K.LIĞI',
  'KARAKOÇAN İLÇE J.K.LIĞI',
  'KEBAN İLÇE J.K.LIĞI',
  'KOVANCILAR İLÇE J.K.LIĞI',
  'MADEN İLÇE J.K.LIĞI',
  'PALU İLÇE J.K.LIĞI',
  'SİVRİCE İLÇE J.K.LIĞI',
  customTemgundrapOperationArea,
];

const kTemgundrapDescGuluskurBasyurt =
    'GÜLÜŞKÜR J.KRK.K.LIĞI BİNGÖL/BAŞYURT J.KRK.K.LIĞI ARASI\n'
    'ŞÜPHELİ CİSİM VE MAYIN/EYP KONTROLÜ YAPMAK ÜZERE GÖREVLENDİRİLDİLER.';
const kTemgundrapDescHeybetTepe =
    'ELAZIĞ J.KOMD.ÖZ.HRK.TB.K.LIĞI HEYBET TEPE BÖLGESİNDE PUSU/DİNLEME '
    'VE YAKIN EMNİYET GÖREVİ İCRA EDECEKTİR.';
const kTemgundrapDescKislaEmniyeti =
    'ANA ÜS BÖLGESİNİN GÜVENLİĞİ VE BÖLGEMİZDE MEYDANA GELEBİLECEK '
    'OLAYLARA MÜDAHALE AMACI İLE KIŞLA EMNİYETİ (HAZIR KITA) OLARAK '
    'GÖREVLENDİRİLMİŞTİR.';
const kTemgundrapDescGuluskurTakviye =
    'GÜLÜŞKÜR J.KRK.K.LIĞINA 1 JÖH TİM UNSURU TAKVİYE İÇİN '
    'GÖREVLENDİRİLMİŞTİR.';
const kTemgundrapDescGuluskurElmalik =
    'GÜLÜŞKÜR J.KRK.K.LIĞI TUNCELİ/ELMALIK J.KRK.K.LIĞI ARASI\n'
    'ŞÜPHELİ CİSİM VE MAYIN/EYP KONTROLÜ YAPMAK ÜZERE GÖREVLENDİRİLDİLER.';

/// Built-in operation description templates shown in the TEMGÜNDRAP editor
/// alongside any user-saved templates.
const defaultTemgundrapDescriptionTemplates = <({String label, String text})>[
  (label: 'Gülüşkür - Başyurt (Mayın/EYP)', text: kTemgundrapDescGuluskurBasyurt),
  (label: 'Heybet Tepe (Pusu/Dinleme)', text: kTemgundrapDescHeybetTepe),
  (label: 'Kışla Emniyeti (Hazır Kıta)', text: kTemgundrapDescKislaEmniyeti),
  (label: 'Gülüşkür J.Krk. (Takviye)', text: kTemgundrapDescGuluskurTakviye),
  (label: 'Gülüşkür - Elmalık (Mayın/EYP)', text: kTemgundrapDescGuluskurElmalik),
];

const defaultTemgundrapVehicleCatalog = <String, List<String>>{
  'TRANSİT': [],
  'DOBLO': [],
  'RANGER': [],
  'AMAROK': [],
  'KOBRA': [],
  'KİRPİ': [],
  'KAMYON': [],
  'HILUX': [],
  'TOURNUE': [],
  'MİNİBÜS': [],
  'OTOMOBİL': [],
};
