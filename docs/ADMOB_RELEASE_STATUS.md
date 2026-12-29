# GridArena AdMob holati — 2026-12-28

Bu ro‘yxat source tekshiruvi, mavjud paket ro‘yxati va foydalanuvchi yuborgan
logga asoslangan. Qurilmada ishlashi yoki Google konsollaridagi tasdiqlar
bajarildi deb hisoblanmagan.

## Bajarilgan

| Qism | Dalil / holat |
|---|---|
| Rasmiy Flutter SDK | `google_mobile_ads: ^9.3.0`, lockfile va Dart package konfiguratsiyasida mavjud |
| Native plugin ro‘yxati | Android va iOS uchun `.flutter-plugins-dependencies` ichida qayd etilgan |
| Android App ID | `ca-app-pub-8502761848934138~1183219450`, asosiy manifestda |
| Android Rewarded ID | `ca-app-pub-8502761848934138/6691243148`, release uchun |
| Debug/profile | Google rasmiy test ad-unitlari; production ID ishlatilmaydi |
| SDK boshqaruvi | Home ochilgach, UMP ruxsati bilan ishga tushadi. Ilova ochilishini to‘smaydi |
| Oldindan yuklash | Home’da bitta zaxira banner, o‘yinga kirishda har ikki bonus turidan bittadan reklama tayyorlanadi. Zaxira 55 daqiqagacha saqlanadi |
| UMP | Har ishga tushishda kutmasdan refresh; ad requestdan oldin SDK ruxsati; Profile privacy options |
| Rewarded lifecycle | Bir vaqtning o‘zida bitta oqim; kechikkan load uchun dispose; bonus faqat SDK callback orqali |
| Offline | O‘yin internetsiz ishlaydi. Tayyor reklama ko‘rsatilishi SDK’ga bog‘liq. Android’da internet qaytganda yuklash qayta boshlanadi |
| Bonuslar | [Barcha faol o‘yinlardagi bonuslar](ADMOB_AD_FORMATS.md#in-game-offers) |
| Kunlik topshiriq, Profil va o‘yin bannerlari | Android: `ca-app-pub-8502761848934138/5924794684`; debugda test ID, iOS production o‘chiq |
| Interstitial | `ca-app-pub-8502761848934138/8291937728`; natijadan keyingi o‘tishda, cheklangan chastotada |
| Rewarded interstitial | `ca-app-pub-8502761848934138/1200961941`; bonus ko‘rsatilgach va foydalanuvchi tasdiqlagach |
| Native advanced | `ca-app-pub-8502761848934138/5958464605`; Home grid ichidagi aniq “Reklama” deb belgilangan qator |
| App open | `ca-app-pub-8502761848934138/9706137923`; fon holatidan qaytib, Home ochiq bo‘lgandagina |
| Android Advertising ID | Asosiy manifestda `com.google.android.gms.permission.AD_ID` mavjud |
| Developer website | `https://zafarbek708k.github.io/` |
| app-ads.txt | Domen ildizida to‘g‘ri publisher satri bilan e’lon qilingan |
| Yangi Privacy Policy | `docs/PRIVACY_POLICY.md`, developer saytidagi `/privacy-policy.html` e’lon qilingan va HTTP 200 bilan tekshirilgan |
| Ilovada policy/support | Profile sahifasida ochiq havolalar, uz/ru/en matnlar |

## Oldingi UMP konfiguratsiya xatosi

Yevropa va AQSh xabarlari publish qilingani hamda debug Rewarded reklama
ochildi, deb foydalanuvchi tasdiqlagan. Quyidagi log avvalgi holatga tegishli:

Avvalgi Android debug logidagi xato:

```text
Publisher misconfiguration: Failed to read publisher's account configuration;
no form(s) configured for the input app ID.
```

Paket yo‘q emas. Bu AdMob serveridagi **Privacy & messaging** xabari yo‘qligi.
SDK ruxsat bermaguncha production ad request yuborilmaydi.

AdMob akkauntida bajariladi:

1. **Privacy & messaging → European regulations → Create** yoki
   **Manage → Create message** ni oching.
2. **Select apps → GridArena (Android)** ni tanlang. Uning App ID’si yuqoridagiga
   mos bo‘lsin.
3. Privacy policy URL: `https://zafarbek708k.github.io/privacy-policy.html`.
4. Qo‘llab-quvvatlanadigan tillarni va kerakli tanlovlarni sozlang.
5. **Publish** bosing; faqat draft saqlash yetarli emas.
6. Auditoriyangizga tegishli boshqa message turlarini ham AdMob ko‘rsatmalariga
   ko‘ra sozlang. Bitta EU xabari butun dunyo talablarini avtomatik qoplamaydi.

Rasmiy yo‘riqnoma: https://support.google.com/admob/answer/10113207

## Play Console’da qolgan ishlar

| Maydon | Kiritiladigan ma’lumot / amal |
|---|---|
| Developer Website | `https://zafarbek708k.github.io/` — `app-ads.txt` fayl URL’i emas |
| Privacy Policy URL | `https://zafarbek708k.github.io/privacy-policy.html` |
| Contains ads | Reklama funksiyasi mavjud release uchun **Yes** |
| Data safety | Ads SDK va mavjud Firebase Analytics/Remote Config ishlatilishiga mos yangilash |
| Target audience / content rating | Haqiqiy auditoriya va reklamali release’ga mos tekshirish |
| Advertising ID | Yakuniy manifest va SDKlarning haqiqiy ishlatilishiga mos deklaratsiya |
| Yangi release | Oldin yuklangan build raqamidan katta raqam; AAB bu ish davomida yig‘ilmagan |

Data safety uchun SDK yo‘riqnomasini asos qiling. IP’dan umumiy joylashuv,
interactions, diagnostika va identifikatorlar konfiguratsiyaga qarab tegishli
bo‘lishi mumkin. Faqat o‘yinlar offline ekaniga qarab **No data collected** deb
belgilamang. Collected/shared, maqsadlar va istisnolarni haqiqiy ishlatilishga
qarab tekshiring; bu hujjat o‘rningizga deklaratsiya topshirmaydi.

- https://developers.google.com/admob/android/privacy/play-data-disclosure
- https://firebase.google.com/support/privacy

## Google tomonidan yakunlanadigan bosqichlar

- Play Marketdagi Website yangilanishi e’lon bo‘lgach, **AdMob → Verify app →
  Check for updates** orqali app-ads.txt ni qayta tekshirtirish.
- Ilovani store bilan bog‘lash, app readiness review, akkaunt/payment-profile
  tasdiqlari va amaldagi cheklovlarni AdMob ichida tekshirish.
- Shaxs, manzil, soliq va bank ma’lumotlari talab qilinsa, akkaunt egasi haqiqiy
  ma’lumotlari bilan bajaradi. Bu ma’lumotlar koddan aniqlanmaydi.

Bu sessiyada Play Console/AdMob sozlamalarini o‘zgartiradigan yoki payment
profiliga kiradigan ulangan vosita mavjud emas. U yerdagi amallar bajarildi yoki
tasdiqlandi deb ko‘rsatilmagan.

## Faqat source tekshiruvi bilan tugamaydigan ishlar

- Test reklamani jismoniy qurilmada ochish, bonus va erta yopish oqimlari.
- Internet o‘chirilganidagi oddiy gameplay.
- Release native build/manifest va ichki test.
- iOS haqiqiy App ID hamda ad unit ID: **hali berilmagan**, iOS production ads o‘chiq.
- SPM native paketlarini Xcode’ning keyingi normal buildida resolve/compile qilish.
  Hozirgi `Package.resolved` yangi Ads SDK native buildi tekshirilganiga dalil emas.

Foydalanuvchi talabi bo‘yicha run, build va test bajarilmagan. Faqat static analyze.
`dart analyze lib test` natijasi: **No issues found**. SDK paketining source va
plugin ro‘yxatida mavjudligi native build yoki reklama qurilmada tekshirilganini
anglatmaydi.
O‘yinlar, kunlik topshiriq va profil uchun banner, Android uchun interstitial, rewarded interstitial, native
advanced va app-open birliklari kodga qo‘shilgan. Oddiy interstitial natija
ekranidan keyingi o‘tish bilan cheklangan; app-open faol o‘yin ustida
ko‘rsatilmaydi. Rewarded interstitial foydalanuvchiga aniq bonus va skip
tanlovini ko‘rsatadi. Batafsil joylashuv va tekshiruv ro‘yxati
[`ADMOB_AD_FORMATS.md`](ADMOB_AD_FORMATS.md) faylida.

Bu o‘zgarishlarda run/build/test bajarilmagan. Faqat Dart static analyze
so‘ralgan; native rendering, reklama to‘lishi va AdMob/Play Console tasdiqlari
qurilma yoki konsolda alohida tekshirilishi kerak.
