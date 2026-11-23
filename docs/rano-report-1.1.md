# Sleep Like CEO 1.1: ranní report (21. 11. 2026)

⚠️ Verze 1.1 je hotová a na TestFlightu, ale vydělávat začne až po tvých čtyřech krocích.

- 📱 V telefonu máš **CEO Dev** s novým kvízem, paywallem a prvním budíkem. Nákup je jen zkušební, nic nezaplatíš.
- 🔁 **4 kola** oprav, po každém nový kritik porovnal všechny obrazovky s Wayk, Erly, Alarmy, RISE a RiseGuide. Poslední našel 3 velké chyby, všechny jsou opravené.
- 🧪 Na iPhonu jsem ověřil 1. kolo celé: nákup, obnovení nákupu, budík nastavený a hned smazaný. Kola 2 až 4 jen v simulátoru, protože spojení s telefonem v noci padalo. Čtvrtého kritika jsem už nestihl.
- 🧾 Předplatné v App Store Connect zatím nejde vytvořit, chybí podepsaná smlouva **Paid Apps**. Do té doby paywall v TestFlightu nenačte ceny.
- 🔕 Za celou noc nezazvonil žádný budík, žádný testovací budík v telefonu nezůstal.

## Co vyzkoušet v telefonu (10 minut)

1. Otevři **CEO Dev** a projdi kvíz až k paywallu.
2. Dej „Start 3-day free trial“ (zkušební nákup, nic nestojí) a nastav první budík.
3. Jeden opravdový budík: v seznamu úplně nahoře otevři **Test Wakeup** a nastav budík. Zazvoní za 2 minuty, nech ho zazvonit.
4. Pak budíky, které nechceš, vypni na jejich stránce.

## Co musíš udělat ty (v tomhle pořadí)

1. **Podepsat smlouvu Paid Apps** v App Store Connect (Business → Agreements). Pak spustím skript a předplatné vytvořím sám.
2. **Založit PostHog** (EU, zdarma) a vložit mi klíč projektu. Bez něj appka nic neměří.
3. **Zveřejnit App Privacy štítky** v App Store Connect. Text je připravený, stačí ho naklikat.
4. Pak **odeslat 1.1 ke schválení**. Verze je vyplněná, build je přiložený, jen se nic neodeslalo.

PR s obrázky před a po: https://github.com/yakubmurcek/infinitemoney-alarm/pull/34

👉 Teď: otevři appstoreconnect.apple.com → Business → podepiš „Paid Apps Agreement“.
