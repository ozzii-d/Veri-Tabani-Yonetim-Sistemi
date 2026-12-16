const rawDB = sessionStorage.getItem('ucus_db');
const DB = rawDB ? JSON.parse(rawDB) : null;

if (!DB) {
  window.location.href = 'ucus_sistemi.html';
}

const all = n => (DB && DB[n]) ? DB[n].r.map(r => Object.fromEntries(DB[n].c.map((c, i) => [c, r[i]]))) : [];
const get = (n, k, v) => all(n).find(x => x[k] === v);

const havayoluSel = document.getElementById('havayolu');
const neredenSel = document.getElementById('nereden');
const nereyeSel = document.getElementById('nereye');
const kabinSel = document.getElementById('kabin');
const koltukSel = document.getElementById('koltukNo');
const dogumInput = document.getElementById('dogumTarihi');
const yasErr = document.getElementById('yasErr');
const pasaportErr = document.getElementById('pasaportErr');
const hasPassport = document.getElementById('hasPassport');
const passportFields = document.getElementById('passportFields');
const hasBaggage = document.getElementById('hasBaggage');
const baggageFields = document.getElementById('baggageFields');
const bagajAgirlikInput = document.getElementById('bagajAgirlik');
const pasaportNoInput = document.getElementById('pasaportNo');
const pasaportSonTarihInput = document.getElementById('pasaportSonTarih');
const bagajYeriSelect = document.getElementById('bagajYeri');
const bagajErr = document.getElementById('bagajErr');
const statusMsg = document.getElementById('statusMsg');

const TASLAK_KEY = 'misafir_taslak';
const ODEME_BITTI_KEY = 'odeme_tamamlandi';

function firmaUcuslariniGetir(firmaAdi = havayoluSel.value) {
  if (!firmaAdi) return [];
  const firmaKuyruklar = new Set(
    all('ucak').filter(u => u.havayolu_ad === firmaAdi).map(u => u.kuyruk_kodu)
  );
  return all('ucus_bilgileri').filter(f => firmaKuyruklar.has(f.kuyruk_kodu));
}

function havalimaniEtiketi(kod) {
  const h = get('havalimani', 'havalimani_kod', kod);
  return h ? `${kod} (${h.havalimani_ad})` : kod;
}

function neredenDoldur(firmaAdi) {
  neredenSel.innerHTML = '<option value="">Seçiniz...</option>';
  nereyeSel.innerHTML = '<option value="">Önce kalkış noktası seçiniz...</option>';
  koltukSel.innerHTML = '<option value="">Önce rota ve kabin seçiniz...</option>';

  if (!firmaAdi) {
    neredenSel.innerHTML = '<option value="">Önce havayolu seçiniz...</option>';
    return;
  }

  const kalkisKodlari = [...new Set(firmaUcuslariniGetir(firmaAdi).map(f => f.kalkis_havalimani_kod))];
  kalkisKodlari.forEach(kod => {
    const opt = document.createElement('option');
    opt.value = kod;
    opt.textContent = havalimaniEtiketi(kod);
    neredenSel.appendChild(opt);
  });
}

function nereyeDoldur(firmaAdi, kalkisKod) {
  nereyeSel.innerHTML = '<option value="">Seçiniz...</option>';
  koltukSel.innerHTML = '<option value="">Önce rota ve kabin seçiniz...</option>';

  if (!firmaAdi || !kalkisKod) {
    nereyeSel.innerHTML = '<option value="">Önce kalkış noktası seçiniz...</option>';
    return;
  }

  const varisKodlari = [...new Set(
    firmaUcuslariniGetir(firmaAdi)
      .filter(f => f.kalkis_havalimani_kod === kalkisKod)
      .map(f => f.varis_havalimani_kod)
  )];

  varisKodlari.forEach(kod => {
    const opt = document.createElement('option');
    opt.value = kod;
    opt.textContent = havalimaniEtiketi(kod);
    nereyeSel.appendChild(opt);
  });
}

function secilenUcusBul() {
  const firmaAdi = havayoluSel.value;
  const kalkis = neredenSel.value;
  const varis = nereyeSel.value;
  if (!firmaAdi || !kalkis || !varis) return null;

  return firmaUcuslariniGetir(firmaAdi).find(
    f => f.kalkis_havalimani_kod === kalkis && f.varis_havalimani_kod === varis
  ) || null;
}

function taslagiKaydet() {
  const secilenServisler = Array.from(
    document.querySelectorAll('input[name="ozelServis"]:checked')
  ).map(cb => cb.value);

  const taslak = {
    havayolu: havayoluSel.value,
    nereden: neredenSel.value,
    nereye: nereyeSel.value,
    kabin_id: kabinSel.value,
    koltuk_no: koltukSel.value,
    ad: document.getElementById('ad').value,
    soyad: document.getElementById('soyad').value,
    dogum_tarihi: dogumInput.value,
    cinsiyet: document.getElementById('cinsiyet').value,
    uyruk: document.getElementById('uyruk').value,
    kimlik_no: document.getElementById('kimlikNo').value,
    eposta: document.getElementById('eposta').value,
    telefon_no: document.getElementById('telefon').value,
    hasPassport: hasPassport.checked,
    pasaport_no: pasaportNoInput.value,
    pasaport_ulke: document.getElementById('pasaportUlke').value,
    pasaport_son_tarih: pasaportSonTarihInput.value,
    pasaport_tur: document.getElementById('pasaportTur').value,
    hasBaggage: hasBaggage.checked,
    bagaj_agirlik: bagajAgirlikInput.value,
    bagaj_yeri: bagajYeriSelect.value,
    ozel_servisler: secilenServisler
  };

  sessionStorage.setItem(TASLAK_KEY, JSON.stringify(taslak));
}

function taslagiYukle() {
  if (sessionStorage.getItem(ODEME_BITTI_KEY) === '1') {
    sessionStorage.removeItem(ODEME_BITTI_KEY);
    sessionStorage.removeItem(TASLAK_KEY);
    return;
  }

  const rawTaslak = sessionStorage.getItem(TASLAK_KEY);
  if (!rawTaslak) return;

  const t = JSON.parse(rawTaslak);

  if (t.havayolu) {
    const eslesenFirma = Array.from(havayoluSel.options).find(opt => opt.value === t.havayolu);
    if (eslesenFirma) {
      havayoluSel.value = eslesenFirma.value;
      neredenDoldur(eslesenFirma.value);
    }
  }

  if (t.nereden && havayoluSel.value) {
    neredenSel.value = t.nereden;
    nereyeDoldur(havayoluSel.value, t.nereden);
  }

  if (t.nereye) {
    nereyeSel.value = t.nereye;
  }

  if (t.kabin_id) {
    kabinSel.value = t.kabin_id;
  }

  guncelleBosKoltuklar();
  if (t.koltuk_no) {
    koltukSel.value = t.koltuk_no;
  }

  document.getElementById('ad').value = t.ad || '';
  document.getElementById('soyad').value = t.soyad || '';
  dogumInput.value = t.dogum_tarihi || '';
  document.getElementById('cinsiyet').value = t.cinsiyet || '';
  document.getElementById('uyruk').value = t.uyruk || '';
  document.getElementById('kimlikNo').value = t.kimlik_no || '';
  document.getElementById('eposta').value = t.eposta || '';
  document.getElementById('telefon').value = t.telefon_no || '';

  hasPassport.checked = Boolean(t.hasPassport);
  passportFields.classList.toggle('active', hasPassport.checked);
  pasaportNoInput.value = t.pasaport_no || '';
  document.getElementById('pasaportUlke').value = t.pasaport_ulke || '';
  pasaportSonTarihInput.value = t.pasaport_son_tarih || '';
  document.getElementById('pasaportTur').value = t.pasaport_tur || '';

  hasBaggage.checked = Boolean(t.hasBaggage);
  baggageFields.classList.toggle('active', hasBaggage.checked);
  bagajAgirlikInput.value = t.bagaj_agirlik || '';
  bagajYeriSelect.value = t.bagaj_yeri || '';

  if (Array.isArray(t.ozel_servisler)) {
    const setServis = new Set(t.ozel_servisler);
    document.querySelectorAll('input[name="ozelServis"]').forEach(cb => {
      cb.checked = setServis.has(cb.value);
    });
  }
}

document.getElementById('btnAnaDonus').addEventListener('click', () => {
  sessionStorage.removeItem(TASLAK_KEY);
  sessionStorage.removeItem(ODEME_BITTI_KEY);
});

['kimlikNo', 'telefon'].forEach(id => {
  const el = document.getElementById(id);
  el.addEventListener('input', () => {
    el.value = el.value.replace(/\D/g, '');
  });
});

pasaportNoInput.addEventListener('input', () => {
  pasaportNoInput.value = pasaportNoInput.value.replace(/\s+/g, '').toUpperCase();
});

function yasHesapla(dogumStr) {
  if (!dogumStr) return null;
  const d = new Date(dogumStr + 'T00:00:00');
  if (Number.isNaN(d.getTime())) return null;
  const bugun = new Date();
  let yas = bugun.getFullYear() - d.getFullYear();
  const ayFark = bugun.getMonth() - d.getMonth();
  if (ayFark < 0 || (ayFark === 0 && bugun.getDate() < d.getDate())) {
    yas--;
  }
  return yas;
}

function bugunTarihStr() {
  const now = new Date();
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, '0');
  const d = String(now.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

function bagajDurumuKontrol() {
  bagajErr.textContent = '';
  if (!hasBaggage.checked) return { gecerli: true };

  const agirlik = Number(bagajAgirlikInput.value);
  const secilenYer = bagajYeriSelect.value;

  if (!bagajAgirlikInput.value || Number.isNaN(agirlik) || agirlik <= 0) {
    bagajErr.textContent = 'Lütfen geçerli bir bagaj ağırlığı girin.';
    return { gecerli: false, odak: bagajAgirlikInput };
  }

  if (agirlik > 32) {
    bagajErr.textContent = 'Bagaj ağırlığı 32 kg sınırını aştığı için alınamaz.';
    return { gecerli: false, odak: bagajAgirlikInput };
  }

  if (agirlik > 8 && secilenYer === 'Kabin') {
    bagajErr.textContent = 'Bagaj ağırlığı 8 kg üzerinde olduğu için kabinden uçak altına geçilmesi gerekiyor.';
    return { gecerli: false, odak: bagajYeriSelect };
  }

  if (!secilenYer) {
    bagajErr.textContent = 'Lütfen bagajın bulunacağı yeri (Kabin veya Uçak Altı) seçin.';
    return { gecerli: false, odak: bagajYeriSelect };
  }

  return { gecerli: true };
}

bagajAgirlikInput.addEventListener('input', bagajDurumuKontrol);
bagajYeriSelect.addEventListener('change', bagajDurumuKontrol);

const YURTICI_KODLAR = new Set(['IST', 'SAW', 'ESB', 'ADB']);
function yurtdisiMi(ucusObj) {
  if (!ucusObj) return false;
  return !YURTICI_KODLAR.has(ucusObj.kalkis_havalimani_kod) || !YURTICI_KODLAR.has(ucusObj.varis_havalimani_kod);
}

function fiyatHesapla({ ucus, kabin, havayolu, bagajVarMi, bagajAgirlik }) {
  let tutar = 1200;

  if (ucus && yurtdisiMi(ucus)) {
    tutar += 2500;
  } else if (ucus) {
    tutar += (ucus.mesafe_km || 0) * 1.5;
  }

  if (kabin && kabin.kabin_sinifi === 'Business') {
    tutar *= 1.8;
  }

  if (havayolu === 'Türk Havayolları') {
    tutar += 350;
  } else if (havayolu === 'Pegasus') {
    tutar += 150;
  }

  if (bagajVarMi) {
    const kg = Number(bagajAgirlik) || 0;
    tutar += kg * 45;
  }

  return Math.round(tutar * 100) / 100;
}

const havayollari = [...new Set(all('ucak').map(u => u.havayolu_ad))];
havayollari.forEach(ad => {
  const opt = document.createElement('option');
  opt.value = ad;
  opt.textContent = ad;
  havayoluSel.appendChild(opt);
});

all('kabin').forEach(k => {
  const opt = document.createElement('option');
  opt.value = k.kabin_id;
  opt.textContent = `${k.kabin_sinifi} — ${k.paket_adi}`;
  kabinSel.appendChild(opt);
});

function guncelleBosKoltuklar() {
  const ucusObj = secilenUcusBul();
  const ucusNo = ucusObj ? ucusObj.ucus_no : '';
  const kabinId = Number(kabinSel.value);
  koltukSel.innerHTML = '<option value="">Seçiniz...</option>';

  if (!ucusNo || !kabinId) {
    koltukSel.innerHTML = '<option value="">Önce rota ve kabin seçiniz...</option>';
    return;
  }

  const doluKoltuklar = new Set(
    all('bilet_bilgileri')
      .filter(b => b.ucus_no === ucusNo && !['CANCELLED', 'REFUNDED'].includes(b.bilet_status))
      .map(b => b.koltuk_no)
  );

  const bosKoltuklar = all('koltuk').filter(
    k => Number(k.kabin_id) === kabinId && !doluKoltuklar.has(k.koltuk_no)
  );

  if (bosKoltuklar.length === 0) {
    koltukSel.innerHTML = '<option value="">Bu kabinde boş koltuk bulunamadı</option>';
    return;
  }

  bosKoltuklar.forEach(k => {
    const opt = document.createElement('option');
    opt.value = k.koltuk_no;
    opt.textContent = `${k.koltuk_no} (${k.koltuk_hiza} — ${k.koltuk_secim_durumu})`;
    koltukSel.appendChild(opt);
  });
}

havayoluSel.addEventListener('change', () => {
  neredenDoldur(havayoluSel.value);
});

neredenSel.addEventListener('change', () => {
  nereyeDoldur(havayoluSel.value, neredenSel.value);
});

nereyeSel.addEventListener('change', () => {
  pasaportErr.textContent = '';
  guncelleBosKoltuklar();
});

kabinSel.addEventListener('change', guncelleBosKoltuklar);

hasPassport.addEventListener('change', () => {
  passportFields.classList.toggle('active', hasPassport.checked);
  if (hasPassport.checked) pasaportErr.textContent = '';
});

hasBaggage.addEventListener('change', () => {
  baggageFields.classList.toggle('active', hasBaggage.checked);
});

dogumInput.addEventListener('change', () => {
  yasErr.textContent = '';
});

taslagiYukle();

const form = document.getElementById('guestForm');

form.addEventListener('submit', (e) => {
  e.preventDefault();
  statusMsg.className = 'status-msg';
  statusMsg.textContent = '';
  yasErr.textContent = '';
  pasaportErr.textContent = '';

  const zorunluAlanlar = [
    'havayolu', 'nereden', 'nereye',
    'ad', 'soyad', 'dogumTarihi', 'cinsiyet',
    'uyruk', 'kimlikNo', 'eposta', 'telefon',
    'kabin', 'koltukNo'
  ];

  for (const id of zorunluAlanlar) {
    const el = document.getElementById(id);
    if (!el.value.trim()) {
      statusMsg.textContent = 'Lütfen zorunlu (*) alanların tamamını doldurun.';
      statusMsg.classList.add('error-msg');
      el.focus();
      return;
    }
  }

  const secilenUcus = secilenUcusBul();
  if (!secilenUcus) {
    statusMsg.textContent = 'Seçilen güzergâh için uygun uçuş bulunamadı.';
    statusMsg.classList.add('error-msg');
    nereyeSel.focus();
    return;
  }

  const yas = yasHesapla(dogumInput.value);
  if (yas === null || yas < 12) {
    yasErr.textContent = 'Minimum yaş sınırı (12+) karşılanmıyor.';
    statusMsg.textContent = 'Yaş sınırı nedeniyle ödemeye geçilemiyor.';
    statusMsg.classList.add('error-msg');
    dogumInput.focus();
    return;
  }

  const yurtdisi = yurtdisiMi(secilenUcus);
  if (yurtdisi && !hasPassport.checked) {
    pasaportErr.textContent = 'Yurtdışı seyahatleri için pasaport gereklidir';
    statusMsg.textContent = 'Yurtdışı uçuşu için pasaport bilgisini girmeniz gerekiyor.';
    statusMsg.classList.add('error-msg');
    hasPassport.focus();
    return;
  }

  if (hasPassport.checked) {
    const pNo = pasaportNoInput.value.trim();
    const pTarih = pasaportSonTarihInput.value;
    const bugun = bugunTarihStr();
    const ucusTarihi = secilenUcus && secilenUcus.planlanan_kalkis
      ? secilenUcus.planlanan_kalkis.slice(0, 10)
      : null;

    if (pNo.length !== 9) {
      pasaportErr.textContent = 'Pasaport numarası tam 9 haneli olmalıdır.';
      statusMsg.textContent = 'Pasaport numarası kısıtı sağlanamıyor.';
      statusMsg.classList.add('error-msg');
      pasaportNoInput.focus();
      return;
    }

    if (!pTarih) {
      pasaportErr.textContent = 'Pasaport son geçerlilik tarihi zorunludur.';
      statusMsg.textContent = 'Pasaport geçerlilik tarihi eksik.';
      statusMsg.classList.add('error-msg');
      pasaportSonTarihInput.focus();
      return;
    }

    if (pTarih < bugun) {
      pasaportErr.textContent = 'Pasaport belgesi son geçerlilik tarihi bugünden önce olamaz.';
      statusMsg.textContent = 'Geçersiz pasaport son geçerlilik tarihi.';
      statusMsg.classList.add('error-msg');
      pasaportSonTarihInput.focus();
      return;
    }

    if (ucusTarihi && pTarih < ucusTarihi) {
      pasaportErr.textContent = `Pasaport son geçerlilik tarihi uçuş tarihinden (${ucusTarihi}) ileri bir tarihte olmalıdır.`;
      statusMsg.textContent = 'Pasaport geçerlilik süresi uçuş tarihini kapsamıyor.';
      statusMsg.classList.add('error-msg');
      pasaportSonTarihInput.focus();
      return;
    }
  }

  const bagajKontrol = bagajDurumuKontrol();
  if (!bagajKontrol.gecerli) {
    statusMsg.textContent = bagajErr.textContent;
    statusMsg.classList.add('error-msg');
    if (bagajKontrol.odak) bagajKontrol.odak.focus();
    return;
  }

  const secilenKabin = get('kabin', 'kabin_id', Number(kabinSel.value));
  const hesaplananTutar = fiyatHesapla({
    ucus: secilenUcus,
    kabin: secilenKabin,
    havayolu: havayoluSel.value,
    bagajVarMi: hasBaggage.checked,
    bagajAgirlik: bagajAgirlikInput.value
  });

  const secilenServisler = Array.from(
    document.querySelectorAll('input[name="ozelServis"]:checked')
  ).map(cb => cb.value);

  const siparisVerisi = {
    havayolu: havayoluSel.value,
    ucus_no: secilenUcus.ucus_no,
    nereden: neredenSel.value,
    nereye: nereyeSel.value,
    kabin_id: Number(kabinSel.value),
    koltuk_no: koltukSel.value,
    kisisel: {
      kimlik_no: document.getElementById('kimlikNo').value.trim(),
      ad: document.getElementById('ad').value.trim(),
      soyad: document.getElementById('soyad').value.trim(),
      dogum_tarihi: dogumInput.value,
      cinsiyet: document.getElementById('cinsiyet').value,
      uyruk: document.getElementById('uyruk').value.trim().toUpperCase(),
      eposta: document.getElementById('eposta').value.trim(),
      telefon_no: document.getElementById('telefon').value.trim()
    },
    pasaport: hasPassport.checked ? {
      pasaport_no: pasaportNoInput.value.trim(),
      belgeyi_veren_ulke: document.getElementById('pasaportUlke').value.trim().toUpperCase(),
      belge_son_gecerlilik_tarihi: pasaportSonTarihInput.value,
      pasaport_turu: document.getElementById('pasaportTur').value
    } : null,
    bagaj: hasBaggage.checked ? {
      bagaj_agirligi: Number(bagajAgirlikInput.value),
      bagaj_yeri: bagajYeriSelect.value
    } : null,
    ozel_servisler: secilenServisler,
    toplam_fiyat: hesaplananTutar
  };

  sessionStorage.setItem('misafir_siparis', JSON.stringify(siparisVerisi));
  taslagiKaydet();
  window.location.href = 'odeme.html';
});