# Detektion – SSH Brute Force

**Ansvarig:** Gabriel  
**Server:** elev-44  
**Datum:** 2026-12-02  
**MITRE ATT&CK:** T1110 – Brute Force

## 1. Syfte

Upptäcka upprepade misslyckade SSH-inloggningar
mot Adminservern.

## 2. Loggkälla

- SSH-autentiseringsloggar.
- Central loggning via TLS.
- Index: wazuh-alerts-*.

## 3. Monitor i Wazuh

| Inställning | Värde |
|---|---|
| Namn | U9.3-T1110-SSH-BruteForce-elev44 |
| Regel-ID | 5710 och 5712 |
| Tidsfönster | 5 minuter |
| Kontrollintervall | 1 minut |
| Larmgräns | Minst 8 matchande loggposter |
| Severity | 1 |
| Avgränsning | Endast elev-44 |

## 4. Verifiering

| Test | Resultat |
|---|---|
| Sökning utan aktuella testhändelser | 0 träffar |
| U9.3 – Detektion | Godkänd |
| U9.4 – Hela säkerhetskedjan | Godkänd |

Monitorn genererade larm under kursens test.
Segmentering, TLS-loggning och detektion verifierades
tillsammans inom tio minuter i U9.4.

## 5. Playbook

1. Undersök larmet i Wazuh.
2. Kontrollera källadress, användarnamn och tidpunkt.
3. Kontrollera om någon inloggning lyckades.
4. Eskalera misstänkt aktivitet till säkerhetsansvarig.
5. Dokumentera händelsen och vidta godkända åtgärder.

## 6. Begränsningar

Misslyckade inloggningar behöver inte alltid betyda
att ett angrepp pågår. Larmet behöver därför undersökas.

## 7. Slutsats

Detektionen fungerar och har verifierats genom
CTF-uppgifterna U9.3 och U9.4.
