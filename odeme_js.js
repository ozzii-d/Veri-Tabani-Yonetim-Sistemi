const rawSiparis = sessionStorage.getItem('misafir_siparis');
const rawDB = sessionStorage.getItem('ucus_db');

if (!rawSiparis) {
  window.location.href = 'misafir_girisi.html';
}

const siparis = JSON.parse(rawSiparis);
const DB = rawDB ? JSON.parse(rawDB) : null;
const all = n => (DB && DB[n]) ? DB[n].r.map(r => Object.fromEntries(DB[n].c.map((c, i) => [c, r[i]]))) : [];
const get = (n, k, v) => all(n).find(x => x[k] === v);

document.getElementById('ozetYolcu').textContent = `${siparis.kisisel.ad} ${siparis.kisisel.soyad}`;
document.getElementById('ozetUcus').textContent = `${siparis.havayolu} — ${siparis.ucus_no} (Koltuk: ${siparis.koltuk_no})`;
document.getElementById('ozetTutar').textContent = `${Number(siparis.toplam_fiyat).toLocaleString('tr-TR', { minimumFractionDigits: 2 })} TL`;

const kartNoInput = document.getElementById('kartNo');
const cvvInput = document.getElementById('cvv');
const sonKullanmaInput = document.getElementById('sonKullanma');
const paymentForm = document.getElementById('paymentForm');
const payStatus = document.getElementById('payStatus');
const submitBtn = paymentForm.querySelector('button[type="submit"]');
const biletModal = document.getElementById('biletModal');

let odemeTamamlandi = false;

kartNoInput.addEventListener('input', () => {
  kartNoInput.value = kartNoInput.value.replace(/\D/g, '');
});

cvvInput.addEventListener('input', () => {
  cvvInput.value = cvvInput.value.replace(/\D/g, '');
});

sonKullanmaInput.addEventListener('input', () => {
  let v = sonKullanmaInput.value.replace(/\D/g, '').slice(0, 4);
  if (v.length >= 3) v = v.slice(0, 2) + '/' + v.slice(2);
  sonKullanmaInput.value = v;
});

function kartTarihiGecerliMi(aaYy) {
  const match = /^(0[1-9]|1[0-2])\/(\d{2})$/.exec(aaYy);
  if (!match) return false;

  const ay = Number(match[1]);
  const yil = 2000 + Number(match[2]);
  const aySonu = new Date(yil, ay, 0, 23, 59, 59, 999);
  return aySonu >= new Date();
}

function benzersizBankaOnayKoduUret() {
  const mevcutKodlar = new Set(all('fiyatlandirma').map(f => String(f.banka_onay_kodu)));
  let kod;
  do {
    kod = String(Math.floor(100000 + Math.random() * 900000));
  } while (mevcutKodlar.has(kod));
  return kod;
}

function sonrakiOdemeId() {
  const mevcutIdler = all('fiyatlandirma').map(f => Number(f.odeme_id)).filter(n => !Number.isNaN(n));
  return mevcutIdler.length ? Math.max(...mevcutIdler) + 1 : 101;
}

function sistemZamani() {
  const d = new Date();
  const pad = n => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`;
}

function ucusZamaniFormatla(deger) {
  if (!deger) return '—';
  const normalized = String(deger).trim().replace(' ', 'T');
  const d = new Date(normalized);
  if (Number.isNaN(d.getTime())) return String(deger);
  return d.toLocaleString('tr-TR', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  });
}

function seferSuresiFormatla(ucusObj) {
  if (!ucusObj) return '—';

  const kalkisRaw = ucusObj.planlanan_kalkis || ucusObj.kalkis_zamani;
  const varisRaw = ucusObj.planlanan_varis || ucusObj.varis_zamani;

  let toplamDakika = null;

  if (kalkisRaw && varisRaw) {
    const t1 = new Date(String(kalkisRaw).trim().replace(' ', 'T')).getTime();
    const t2 = new Date(String(varisRaw).trim().replace(' ', 'T')).getTime();
    if (!Number.isNaN(t1) && !Number.isNaN(t2) && t2 > t1) {
      toplamDakika = Math.round((t2 - t1) / 60000);
    }
  }

  if (toplamDakika === null) {
    const hazirDakika = Number(ucusObj.sure_dk ?? ucusObj.ucus_suresi_dk ?? ucusObj.sefer_suresi_dk);
    if (!Number.isNaN(hazirDakika) && hazirDakika > 0) {
      toplamDakika = Math.round(hazirDakika);
    }
  }

  if (toplamDakika === null) return '—';

  const saat = Math.floor(toplamDakika / 60);
  const dakika = toplamDakika % 60;

  if (saat > 0 && dakika > 0) return `${saat} Saat ${dakika} Dakika`;
  if (saat > 0) return `${saat} Saat`;
  return `${dakika} Dakika`;
}

function benzersizPnrUret() {
  const mevcutPnrler = new Set([
    ...all('rezervasyon').map(r => String(r.pnr_kodu || r.pnr || '').toUpperCase()),
    ...all('bilet_bilgileri').map(b => String(b.pnr_kodu || b.pnr || '').toUpperCase())
  ]);
  const karakterler = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  let pnr = '';
  do {
    pnr = '';
    for (let i = 0; i < 6; i++) {
      pnr += karakterler[Math.floor(Math.random() * karakterler.length)];
    }
  } while (mevcutPnrler.has(pnr));
  return pnr;
}

function bagajOzetiFormatla(bagajObj) {
  if (!bagajObj || !bagajObj.bagaj_yeri) return 'Bagaj Yok';
  const agirlikMetni = bagajObj.bagaj_agirligi ? ` (${bagajObj.bagaj_agirligi} kg)` : '';
  return `${bagajObj.bagaj_yeri}${agirlikMetni}`;
}

function binisKartiPopupAc(kayitPaketi) {
  const ucus = get('ucus_bilgileri', 'ucus_no', siparis.ucus_no) || {};
  const kalkis = get('havalimani', 'havalimani_kod', ucus.kalkis_havalimani_kod) || {};
  const varis = get('havalimani', 'havalimani_kod', ucus.varis_havalimani_kod) || {};
  const ucak = get('ucak', 'kuyruk_kodu', ucus.kuyruk_kodu) || {};
  const kabin = get('kabin', 'kabin_id', Number(siparis.kabin_id)) || {};

  const ucakMetni = [ucak.ucak_model || ucak.model || ucak.kuyruk_kodu, siparis.havayolu]
    .filter(Boolean)
    .join(' • ') || '—';

  const kabinMetni = [kabin.kabin_sinifi, kabin.paket_adi]
    .filter(Boolean)
    .join(' — ') || '—';

  const gateMetni = ucus.gate || ucus.kapi_no || 'G04';

  document.getElementById('bpOnayKodu').textContent = `ONAY: ${kayitPaketi.fiyatlandirma.banka_onay_kodu}`;
  document.getElementById('bpKalkisKod').textContent = ucus.kalkis_havalimani_kod || '—';
  document.getElementById('bpKalkisAd').textContent = kalkis.havalimani_ad || kalkis.sehir || 'Kalkış';
  document.getElementById('bpVarisKod').textContent = ucus.varis_havalimani_kod || '—';
  document.getElementById('bpVarisAd').textContent = varis.havalimani_ad || varis.sehir || 'Varış';
  document.getElementById('bpAdSoyad').textContent = `${siparis.kisisel.ad} ${siparis.kisisel.soyad}`;
  document.getElementById('bpUcak').textContent = ucakMetni;
  document.getElementById('bpKabin').textContent = kabinMetni;
  document.getElementById('bpKoltuk').textContent = siparis.koltuk_no || '—';
  document.getElementById('bpGate').textContent = gateMetni;
  document.getElementById('bpUcusNo').textContent = siparis.ucus_no || '—';
  document.getElementById('bpKalkisZaman').textContent =
    `Kalkış: ${ucusZamaniFormatla(ucus.planlanan_kalkis || ucus.kalkis_zamani)}`;
  document.getElementById('bpVarisZaman').textContent =
    `Varış: ${ucusZamaniFormatla(ucus.planlanan_varis || ucus.varis_zamani)}`;
  document.getElementById('bpSure').textContent = seferSuresiFormatla(ucus);
  document.getElementById('bpPnr').textContent = kayitPaketi.pnr_kodu || '—';
  document.getElementById('bpBagaj').textContent = bagajOzetiFormatla(siparis.bagaj);

  biletModal.classList.add('open');
}

paymentForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  if (odemeTamamlandi) return;

  payStatus.className = 'status-msg';
  payStatus.textContent = '';

  const kartTipi = document.getElementById('kartTipi').value;
  const kartNo = kartNoInput.value.trim();
  const kartSahibi = document.getElementById('kartSahibi').value.trim();
  const sonKullanma = sonKullanmaInput.value.trim();
  const cvv = cvvInput.value.trim();

  if (!kartTipi || !kartNo || !kartSahibi || !sonKullanma || !cvv) {
    payStatus.textContent = 'Lütfen tüm kart alanlarını eksiksiz doldurun.';
    payStatus.classList.add('error-msg');
    return;
  }

  if (kartNo.length !== 16) {
    payStatus.textContent = 'Kart numarası 16 haneli olmalıdır.';
    payStatus.classList.add('error-msg');
    kartNoInput.focus();
    return;
  }

  if (!kartTarihiGecerliMi(sonKullanma)) {
    payStatus.textContent = 'Kartın son kullanma tarihi geçmiş veya geçersiz (sistem tarihinden ileri olmalıdır).';
    payStatus.classList.add('error-msg');
    sonKullanmaInput.focus();
    return;
  }

  if (cvv.length !== 3) {
    payStatus.textContent = 'Güvenlik numarası (CVV) 3 haneli olmalıdır.';
    payStatus.classList.add('error-msg');
    cvvInput.focus();
    return;
  }

  submitBtn.disabled = true;
  submitBtn.textContent = 'Ödeme İşleniyor...';
  submitBtn.style.opacity = '0.75';

  try {
    const res = await fetch('/api/odeme-tamamla', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        ucus_no: siparis.ucus_no,
        kabin_id: Number(siparis.kabin_id),
        koltuk_no: siparis.koltuk_no,
        toplam_fiyat: Number(siparis.toplam_fiyat),
        kisisel: siparis.kisisel,
        pasaport: siparis.pasaport || null,
        bagaj: siparis.bagaj || null,
        ozel_servisler: siparis.ozel_servisler || [],
        kart: {
          kart_no: kartNo,
          kart_tipi: kartTipi
        }
      })
    });

    const sonuc = await res.json().catch(() => ({}));
    if (!res.ok) {
      let hataMesaji = 'Ödeme kaydedilirken bir hata oluştu.';
      if (typeof sonuc.detail === 'string') {
        hataMesaji = sonuc.detail;
      } else if (Array.isArray(sonuc.detail)) {
        hataMesaji = sonuc.detail
          .map(d => `${(d.loc || []).slice(1).join('.')}: ${d.msg}`)
          .join(' | ');
      }
      throw new Error(hataMesaji);
    }

    const kayitPaketi = {
      pnr_kodu: sonuc.pnr_kodu,
      bilet_no: sonuc.bilet_no,
      kart: {
        kart_no: kartNo,
        kart_tipi: kartTipi
      },
      fiyatlandirma: {
        odeme_id: sonuc.odeme_id,
        kart_no: kartNo,
        islem_zamani: sonuc.islem_zamani,
        toplam_fiyat: siparis.toplam_fiyat,
        banka_onay_kodu: sonuc.banka_onay_kodu
      }
    };

    odemeTamamlandi = true;
    sessionStorage.removeItem('misafir_taslak');
    sessionStorage.removeItem('misafir_siparis');
    sessionStorage.setItem('odeme_tamamlandi', '1');

    submitBtn.textContent = 'Ödeme Tamamlandı';
    submitBtn.style.opacity = '0.65';
    submitBtn.style.cursor = 'not-allowed';

    binisKartiPopupAc(kayitPaketi);
  } catch (err) {
    payStatus.textContent = err.message || 'Sunucuya bağlanılamadı.';
    payStatus.classList.add('error-msg');
    submitBtn.disabled = false;
    submitBtn.textContent = 'Ödemeyi Tamamla';
    submitBtn.style.opacity = '1';
  }
});
