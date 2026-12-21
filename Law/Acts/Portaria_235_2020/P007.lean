import Law.Common

/-!
# Portaria 235/2020 — functional content and access requirements of seafarer categories, batch 007

Portaria n.º 235/2020 (DR I série 2020-10-08) sets, for each seafarer category of DL 166/2019 art. 16, the
functions the holder may exercise and the requirements for access to the category.

## Articles formalized ([corpo])
Deck section: 3 (capitão da marinha mercante), 4 (piloto de 1.ª classe), 5 (piloto de 2.ª classe),
6 (mestre do alto mar), 7 (mestre costeiro), 8 (mestre local), 9 (marinheiro), 10 (marinheiro praticante:
access, 3/5-year limit, minimum-manning clearance).
Engine section: 11 (maquinista-chefe), 12 (maquinista de 1.ª classe), 13 (maquinista de 2.ª classe),
14 (oficial eletrotécnico), 16–18 (maquinista prático de 1.ª, 2.ª, 3.ª classe), 20 (marinheiro maquinista).

## Modelling choices and readings
* A vessel/voyage is a record: gross tonnage, length in **centimetres**, propulsion power in kW, and Bool
  flags (fishing, registered in the local area, navio de mar, restricted waters, coastal voyage, the
  "navegação costeira nacional / rebocador costeiro / auxiliar costeira" class, internal combustion).
  Membership of the geographic areas of art. 7 n.º 1 a) i)–iii), art. 7 n.º 1 c) i)–iii) and art. 8 n.º 1 a) i)–iii)
  (including their port-of-registry conditions) is a Bool input; the coordinates are not modelled.
* `Function` lists the shipboard functions named in the articles. "Comandante" and "mestre" are kept apart,
  as the text does.
* Embarkation time is a list of `Stint`s (vessel, function, months). Each access rule sums the months of the
  stints whose vessel and function satisfy the article's condition. The stints are assumed already relevant
  under art. 2 (crew list, function of the category held or higher, time after obtaining the current
  category — "após a obtenção desta categoria"); that filter is not modelled. "Um ano" (art. 3) = 12 months.
* Art. 5 n.º 2 a)/b) have no connector; read as alternatives whose months add up.
* Art. 10 n.º 2 a) "Maior de 16 anos" read as age ≥ 16. The 3/5-year limit runs from the date the category was
  obtained (the text names no start; this is the natural one) and ends on the anniversary.
* Art. 20 n.º 1 "condução de embarcações com máquinas propulsoras de potência igual ou inferior a 350 kW" is
  modelled as a function `engineDriving` on vessels ≤ 350 kW.
* Courses, exams, certificates and "desde que certificado" are Bool inputs.

## Findings
* Art. 6–9 leave fishing vessels of exactly 12 m (not registered in the local area) with no
  mestrança category entitled to be their **mestre**: art. 8 n.º 1 a) covers «comprimento superior a
  12 metros e inferior a 24 metros», art. 7 n.º 1 a) starts above 24 m, art. 6 n.º 1 a) at 24 m, and
  art. 9 n.º 2 has only local-area vessels. Only the piloto de 1.ª classe (art. 4 n.º 1 c)) and
  capitão (art. 3) may command them. Yet art. 7 n.º 2 a) i) counts as qualifying service «Mestre em
  embarcações de pesca com comprimento igual ou superior a 12 metros», which shows the 12 m vessel
  was meant to be in the mestre local's range, and that the act writes «igual ou superior» when it
  wants the limit included. DL 166/2019 art. 17 n.º 3 (lower-category functions) does not help,
  since no mestrança category's own functions cover these vessels. Theorems
  `no_mestre_for_12m_fishing`, `art7_counts_service_no_category_may_do`.

## Notes (not findings)
* `no_mestre_for_24m_restricted`: a fishing vessel of exactly 24 m in restricted waters is outside
  the words of art. 7 n.º 1 a) («superior a 24 metros») and of art. 8 n.º 1 a) («inferior a 24
  metros»), and art. 6 n.º 1 a) names only «águas não restritas». This is not a finding: the mestre
  do alto mar already commands that length in unrestricted waters («entre 24 e 45 metros, em águas
  não restritas»), and all the more so in restricted ones.
* Threshold drift on the same quantity: art. 4 n.º 2 b) i) «arqueação bruta superior a 500» vs art. 3 n.º 2 and
  art. 5 n.º 2 a) «igual ou superior a 500»; art. 11 n.º 2 «superior a 750 kW» vs art. 12 n.º 2 b), 13, 14
  «igual ou superior a 750 kW»; art. 17 n.º 2 a)/b) «superior a 350 kW» vs art. 16 n.º 2 a), 18 n.º 2 b)/c), 20
  «igual ou superior a 350 kW» / «igual ou inferior». Each only shifts which exact-boundary vessel counts
  (`chefe_750_boundary`, `p1_500_boundary`).
* Art. 6 n.º 1 c) (OOW, GT > 500, coastal) and art. 8 n.º 1 d) (OOW, GT ≤ 500, coastal) partition the coastal
  OOW function cleanly at 500 (`oow_coastal_partition`).
* Art. 13 n.º 1 frames all functions «em embarcações com potência propulsora igual ou superior a 750 kW» and then
  says «de qualquer potência» in a): redundant.
* Art. 16 n.º 1 limits the maquinista prático de 1.ª classe to internal-combustion engines, while art. 17 n.º 1 a)
  (2.ª classe) has no such limit; DL 166/2019 art. 17 n.º 3 (lower-category functions, same section) closes this.
* Art. 7 n.º 2 a) iv) says «arqueação» (not «bruta»); read as gross tonnage. Art. 17 n.º 2 c) i) «24 eses»: typo
  for «meses».
* Art. 17/18: the chefe-de-máquinas range is inside the segundo-de-máquinas range (`mp2_chefe_implies_segundo`,
  `mp3_chefe_implies_segundo`).

## Left out
Art. 2 (relevance of embarkation time), the coordinates of the areas, art. 10 n.º 7 (DGRM declaration
procedure; only its validity term is encoded), STCW/STCW-F certification content.
-/

namespace Law.Acts.Portaria_235_2020.P007

open Law

/-! ### Vessels, functions, categories, embarkation time -/

/-- A vessel together with the voyage/area it is engaged in. -/
structure Vessel where
  gt : Nat                 -- arqueação bruta
  lengthCm : Nat           -- comprimento, centimetres
  powerKW : Nat            -- potência propulsora
  fishing : Bool           -- embarcação de pesca
  localArea : Bool         -- registada na área local (embarcação local)
  seagoing : Bool          -- navio de mar
  restricted : Bool        -- opera em águas restritas
  coastal : Bool           -- viagens costeiras
  coastalClass : Bool      -- navegação costeira nacional, rebocador costeiro or auxiliar costeira
  internalCombustion : Bool
  area7a : Bool            -- inside an area of art. 7 n.º 1 a) i)–iii) (with its registry condition)
  zone7c : Bool            -- inside the coastal zone of art. 7 n.º 1 c) i)–iii)
  area8a : Bool            -- inside an area of art. 8 n.º 1 a) i)–iii) (with its registry condition)
  distCoastNm : Nat        -- maximum distance from the coast, nautical miles
  distShelterNm : Nat      -- maximum distance from a port of shelter, nautical miles
  deriving Repr

inductive Function where
  | comandante | mestre | imediato | segundoNav | oowNav | deckService | gruas
  | chefeMaq | segundoMaq | oowMaq | oficialEletro | engineService | electroService | engineDriving
  deriving DecidableEq, Repr

/-- Engine-section functions ("secção de máquinas"). -/
def Function.engineSection : Function → Bool
  | .chefeMaq | .segundoMaq | .oowMaq | .oficialEletro | .engineService | .electroService | .engineDriving => true
  | _ => false

inductive Category where
  | capitao | piloto1 | piloto2 | praticanteOficial
  | mestreAltoMar | mestreCosteiro | mestreLocal | marinheiro | marinheiroPraticante
  | maquinistaChefe | maquinista1 | maquinista2 | oficialEletrotecnico
  | maqPratico1 | maqPratico2 | maqPratico3 | marinheiroMaquinista
  deriving DecidableEq, Repr

structure Stint where
  vessel : Vessel
  role : Function
  months : Nat

/-- Months of embarkation in stints satisfying `p`. -/
def monthsWhere (p : Stint → Bool) : List Stint → Nat
  | [] => 0
  | s :: l => (if p s then s.months else 0) + monthsWhere p l

/-- Metres to centimetres. -/
def m (metres : Nat) : Nat := metres * 100

/-! ### Art. 3 — Capitão da marinha mercante -/

/-- Source: Portaria 235/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). If certified, commander of any vessel. -/
def capitaoMay (certified : Bool) (f : Function) (_v : Vessel) : Bool :=
  certified && f == .comandante

/-- Source: Portaria 235/2020 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Vessel on which the piloto 1.ª's year counts. -/
def art3Qualifying (v : Vessel) : Bool :=
  (decide (v.gt ≥ 500) && !v.localArea) || (v.fishing && decide (v.lengthCm ≥ m 45))

/-- Source: Portaria 235/2020 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Access: piloto 1.ª + one year on qualifying vessels. -/
def capitaoAccess (cat : Category) (stints : List Stint) : Bool :=
  cat == .piloto1 && decide (monthsWhere (fun s => art3Qualifying s.vessel) stints ≥ 12)

/-! ### Art. 4 — Piloto de 1.ª classe -/

/-- Source: Portaria 235/2020 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Functions; `imediatoMonths3000` = months as
imediato on GT ≥ 3000 vessels. -/
def piloto1May (certified : Bool) (imediatoMonths3000 : Nat) (f : Function) (v : Vessel) : Bool :=
  certified &&
  ((f == .comandante && decide (v.gt < 3000)) ||
   (f == .comandante && decide (v.gt ≥ 3000) && decide (imediatoMonths3000 ≥ 12)) ||
   (f == .comandante && v.fishing) ||
   f == .imediato)

/-- Source: Portaria 235/2020 [corpo] art. 4 n.º 2 b) (vigor 1900-01-01). OOW stints that count for piloto 1.ª. -/
def art4Qualifying (s : Stint) : Bool :=
  s.role == .oowNav &&
  (decide (s.vessel.gt > 500) ||
   (s.vessel.fishing && decide (s.vessel.lengthCm ≥ m 24) && !s.vessel.restricted))

/-- Source: Portaria 235/2020 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Access: piloto 2.ª + management course + 12 months. -/
def piloto1Access (cat : Category) (managementCourse : Bool) (stints : List Stint) : Bool :=
  cat == .piloto2 && managementCourse && decide (monthsWhere art4Qualifying stints ≥ 12)

/-! ### Art. 5 — Piloto de 2.ª classe -/

/-- Source: Portaria 235/2020 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Functions of the piloto de 2.ª classe. -/
def piloto2May (certified : Bool) (f : Function) (v : Vessel) : Bool :=
  certified &&
  ((f == .comandante && v.fishing && decide (m 24 ≤ v.lengthCm) && decide (v.lengthCm ≤ m 45) && !v.restricted) ||
   (f == .imediato && decide (v.gt < 3000)) ||
   (f == .imediato && v.fishing) ||
   f == .oowNav)

/-- Source: Portaria 235/2020 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Deck-section service of the praticante that counts. -/
def art5Qualifying (s : Stint) : Bool :=
  !s.role.engineSection &&
  ((s.vessel.seagoing && decide (s.vessel.gt ≥ 500)) ||
   (s.vessel.fishing && decide (s.vessel.lengthCm ≥ m 24) && !s.vessel.restricted))

/-- Source: Portaria 235/2020 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Access: praticante (pilotagem) + 12 months. -/
def piloto2Access (cat : Category) (stints : List Stint) : Bool :=
  cat == .praticanteOficial && decide (monthsWhere art5Qualifying stints ≥ 12)

/-! ### Art. 6 — Mestre do alto mar -/

/-- Source: Portaria 235/2020 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Functions of the mestre do alto mar. -/
def mestreAltoMarMay (certified : Bool) (f : Function) (v : Vessel) : Bool :=
  certified &&
  ((f == .mestre && v.fishing && decide (m 24 ≤ v.lengthCm) && decide (v.lengthCm ≤ m 45) && !v.restricted) ||
   (f == .segundoNav && v.fishing && decide (v.lengthCm ≥ m 45)) ||
   (f == .oowNav && decide (v.gt > 500) && v.coastal) ||
   (f == .comandante && v.seagoing && decide (v.gt < 500) && v.coastal))

/-- Source: Portaria 235/2020 [corpo] art. 6 n.º 2 a) (vigor 1900-01-01). OOW stints that count for mestre do alto mar. -/
def art6Qualifying (s : Stint) : Bool :=
  s.role == .oowNav &&
  ((decide (s.vessel.gt < 500) && s.vessel.coastal) || (s.vessel.fishing && decide (s.vessel.lengthCm ≥ m 24)))

/-- Source: Portaria 235/2020 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Access: mestre costeiro + 12 months + exam. -/
def mestreAltoMarAccess (cat : Category) (exam : Bool) (stints : List Stint) : Bool :=
  cat == .mestreCosteiro && decide (monthsWhere art6Qualifying stints ≥ 12) && exam

/-! ### Art. 7 — Mestre costeiro -/

/-- Source: Portaria 235/2020 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Functions of the mestre costeiro. -/
def mestreCosteiroMay (certified : Bool) (f : Function) (v : Vessel) : Bool :=
  certified &&
  ((f == .mestre && v.fishing && decide (v.lengthCm > m 24) && decide (v.lengthCm < m 45) && v.restricted && v.area7a) ||
   (f == .segundoNav && v.fishing && decide (v.lengthCm < m 45) && !v.restricted) ||
   (f == .comandante && v.seagoing && decide (v.gt < 500) && v.coastal && v.zone7c))

/-- Source: Portaria 235/2020 [corpo] art. 7 n.º 2 a) (vigor 1900-01-01). Stints that count for mestre costeiro. -/
def art7Qualifying (s : Stint) : Bool :=
  (s.role == .mestre && s.vessel.fishing && decide (s.vessel.lengthCm ≥ m 12)) ||
  (s.role == .mestre && s.vessel.localArea) ||
  (s.role == .oowNav && s.vessel.fishing && decide (s.vessel.lengthCm > m 24) && decide (s.vessel.lengthCm < m 45)
     && s.vessel.restricted) ||
  (s.role == .oowNav && decide (s.vessel.gt < 500) && s.vessel.coastal)

/-- Source: Portaria 235/2020 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Access: mestre local + 12 months + exam. -/
def mestreCosteiroAccess (cat : Category) (exam : Bool) (stints : List Stint) : Bool :=
  cat == .mestreLocal && decide (monthsWhere art7Qualifying stints ≥ 12) && exam

/-! ### Art. 8 — Mestre local -/

/-- Source: Portaria 235/2020 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Functions of the mestre local (no certification
condition in the text). -/
def mestreLocalMay (f : Function) (v : Vessel) : Bool :=
  (f == .mestre && v.fishing && decide (v.lengthCm > m 12) && decide (v.lengthCm < m 24) && v.area8a) ||
  (f == .mestre && v.localArea) ||
  (f == .segundoNav && v.fishing && decide (v.lengthCm > m 24) && decide (v.lengthCm < m 45) && v.restricted) ||
  (f == .oowNav && v.seagoing && decide (v.gt ≤ 500) && v.coastal)

/-- Source: Portaria 235/2020 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Access: marinheiro / marinheiro maquinista
with 12 months and a progression or level 4/5 course; or maquinista prático 1.ª/2.ª with a reconversion course. -/
def mestreLocalAccess (cat : Category) (months : Nat)
    (progressionCourse level45Support reconversionCourse : Bool) : Bool :=
  ((cat == .marinheiro || cat == .marinheiroMaquinista) && decide (months ≥ 12) &&
     (progressionCourse || level45Support)) ||
  ((cat == .maqPratico1 || cat == .maqPratico2) && reconversionCourse)

/-! ### Art. 9 — Marinheiro -/

/-- Source: Portaria 235/2020 [corpo] art. 9 n.º 1-2 (vigor 1900-01-01). Functions of the marinheiro. -/
def marinheiroMay (craneCert : Bool) (f : Function) (v : Vessel) : Bool :=
  f == .deckService ||
  (f == .gruas && craneCert) ||
  (f == .mestre && v.localArea && decide (v.lengthCm < m 12) && decide (v.powerKW ≤ 150)
     && decide (v.distCoastNm ≤ 6) && decide (v.distShelterNm ≤ 12)) ||
  (f == .mestre && v.fishing && v.localArea && decide (v.lengthCm < m 9))

/-- Source: Portaria 235/2020 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Access routes to marinheiro. -/
def marinheiroAccess (cat : Option Category) (age months : Nat)
    (initialSupportCourse level45 reconversionSupport : Bool) : Bool :=
  (decide (age ≥ 18) && (initialSupportCourse || level45)) ||
  (cat == some .marinheiroPraticante && decide (months ≥ 6) && initialSupportCourse) ||
  (cat == some .maqPratico3 && reconversionSupport) ||
  (cat == some .marinheiroMaquinista && (initialSupportCourse || level45))

/-! ### Art. 10 — Marinheiro praticante -/

/-- Source: Portaria 235/2020 [corpo] art. 10 n.º 1 (vigor 2026-07-17). Deck service on fishing or local-traffic vessels. -/
def praticanteMay (f : Function) (v : Vessel) : Bool :=
  f == .deckService && (v.fishing || v.localArea)

/-- Source: Portaria 235/2020 [corpo] art. 10 n.º 2-3 (vigor 2026-07-17). Access: ≥ 16 with preparation course, or basic
safety certificate + ≥ 6 months aboard fishing vessels as non-seafarer. -/
def praticanteAccess (age : Nat) (prepCourse basicSafety : Bool) (nonSeafarerFishingMonths : Nat) : Bool :=
  (decide (age ≥ 16) && prepCourse) || (basicSafety && decide (nonSeafarerFishingMonths ≥ 6))

/-- Source: Portaria 235/2020 [corpo] art. 10 n.º 4-5 (vigor 2026-07-17). Years of permanence: 3, or 5 if only fishing. -/
def praticanteLimitYears (exclusivelyFishing : Bool) : Nat := if exclusivelyFishing then 5 else 3

/-- Source: Portaria 235/2020 [corpo] art. 10 n.º 4-5 (vigor 2026-07-17). DMar automatically cancelled once the limit ends
(anniversary of obtaining the category). -/
def dmarCancelled (obtained today : Date) (exclusivelyFishing : Bool) : Bool :=
  decide (⟨obtained.y + praticanteLimitYears exclusivelyFishing, obtained.m, obtained.d⟩ ≤ today)

/-- Source: Portaria 235/2020 [corpo] art. 10 n.º 6-7 (vigor 2026-07-17). May count in the minimum safe manning of local
and coastal fishing vessels ≤ 24 m (between perpendiculars): specific course and (STCW-F certificate or ≥ 6 months on
national fishing vessels); the DGRM declaration is valid only while the category lasts. -/
def praticanteInManning (fishingLocalOrCoastal : Bool) (lppCm : Nat) (specificCourse stcwF : Bool)
    (nationalFishingMonths : Nat) (dgrmDeclaration : Bool) (obtained today : Date) (exclusivelyFishing : Bool) : Bool :=
  fishingLocalOrCoastal && decide (lppCm ≤ m 24) && specificCourse &&
  (stcwF || decide (nationalFishingMonths ≥ 6)) && dgrmDeclaration &&
  !dmarCancelled obtained today exclusivelyFishing

/-! ### Art. 11–14 — Officers of the engine section -/

/-- Source: Portaria 235/2020 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Chief engineer at any power, if certified. -/
def maqChefeMay (certified : Bool) (f : Function) (_v : Vessel) : Bool := certified && f == .chefeMaq

/-- Source: Portaria 235/2020 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Access: maquinista 1.ª + 12 months on > 750 kW. -/
def maqChefeAccess (cat : Category) (stints : List Stint) : Bool :=
  cat == .maquinista1 && decide (monthsWhere (fun s => decide (s.vessel.powerKW > 750)) stints ≥ 12)

/-- Source: Portaria 235/2020 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Functions; `segundoMonths3000` = months as second
engineer on ≥ 3000 kW vessels. -/
def maq1May (certified : Bool) (segundoMonths3000 : Nat) (f : Function) (v : Vessel) : Bool :=
  certified &&
  ((f == .chefeMaq && decide (v.powerKW < 3000)) ||
   (f == .chefeMaq && decide (v.powerKW ≥ 3000) && decide (segundoMonths3000 ≥ 12)) ||
   f == .segundoMaq)

/-- Source: Portaria 235/2020 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Access: maquinista 2.ª + management course +
12 months as engine OOW on ships ≥ 750 kW. -/
def maq1Access (cat : Category) (managementCourse : Bool) (stints : List Stint) : Bool :=
  cat == .maquinista2 && managementCourse &&
  decide (monthsWhere (fun s => s.role == .oowMaq && decide (s.vessel.powerKW ≥ 750)) stints ≥ 12)

/-- Source: Portaria 235/2020 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Functions, only on vessels ≥ 750 kW. -/
def maq2May (certified : Bool) (oowMaqMonths : Nat) (f : Function) (v : Vessel) : Bool :=
  certified && decide (v.powerKW ≥ 750) &&
  (f == .oowMaq || (f == .segundoMaq && decide (v.powerKW < 3000) && decide (oowMaqMonths ≥ 12)))

/-- Source: Portaria 235/2020 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Access: praticante + 12 months engine section ≥ 750 kW. -/
def maq2Access (cat : Category) (stints : List Stint) : Bool :=
  cat == .praticanteOficial &&
  decide (monthsWhere (fun s => s.role.engineSection && decide (s.vessel.powerKW ≥ 750)) stints ≥ 12)

/-- Source: Portaria 235/2020 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Electro-technical officer on vessels ≥ 750 kW. -/
def eletroMay (certified : Bool) (f : Function) (v : Vessel) : Bool :=
  certified && decide (v.powerKW ≥ 750) && f == .oficialEletro

/-- Source: Portaria 235/2020 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Access: praticante + 12 months electro service ≥ 750 kW. -/
def eletroAccess (cat : Category) (stints : List Stint) : Bool :=
  cat == .praticanteOficial &&
  decide (monthsWhere (fun s => s.role == .electroService && decide (s.vessel.powerKW ≥ 750)) stints ≥ 12)

/-! ### Art. 16–18, 20 — Maquinistas práticos and marinheiro maquinista -/

/-- Source: Portaria 235/2020 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Chefe de máquinas, internal combustion only;
`segundoCoastalMonths` = months as segundo de máquinas on the coastal-class vessels. -/
def mp1May (certified : Bool) (segundoCoastalMonths : Nat) (f : Function) (v : Vessel) : Bool :=
  f == .chefeMaq && v.internalCombustion &&
  (decide (v.powerKW < 750) || v.fishing || v.localArea ||
   (certified && v.coastalClass && decide (v.powerKW < 3000) && decide (segundoCoastalMonths ≥ 12)))

/-- Source: Portaria 235/2020 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Access: mp 2.ª + 18 months on ≥ 350 kW + exam. -/
def mp1Access (cat : Category) (exam : Bool) (stints : List Stint) : Bool :=
  cat == .maqPratico2 &&
  decide (monthsWhere (fun s => decide (s.vessel.powerKW ≥ 350)) stints ≥ 18) && exam

/-- Source: Portaria 235/2020 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Functions of the maquinista prático de 2.ª classe;
`oowCoastalMonths` = months as engine OOW on the coastal-class vessels. -/
def mp2May (certified : Bool) (oowCoastalMonths : Nat) (f : Function) (v : Vessel) : Bool :=
  (f == .chefeMaq && decide (v.powerKW < 500)) ||
  (f == .chefeMaq && (v.coastalClass || v.fishing) && decide (v.powerKW < 750)) ||
  (f == .chefeMaq && v.localArea && decide (v.powerKW < 3000)) ||
  (f == .segundoMaq && (v.fishing || v.localArea)) ||
  (f == .segundoMaq && v.coastalClass && decide (v.powerKW < 3000) && decide (oowCoastalMonths ≥ 12) && certified) ||
  (f == .segundoMaq && decide (v.powerKW < 750)) ||
  (f == .oowMaq && certified && v.coastalClass && decide (v.powerKW < 3000))

/-- Source: Portaria 235/2020 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Access routes; `motorCertMonths` = months holding an
unlimited ≤ 350 kW engine certificate. -/
def mp2Access (cat : Category) (stints : List Stint) (progressionCourse level45Support exam : Bool)
    (motorCertMonths : Nat) (reconversionCourse : Bool) : Bool :=
  let mo := monthsWhere (fun s => decide (s.vessel.powerKW > 350)) stints
  (cat == .maqPratico3 && decide (mo ≥ 24) && progressionCourse) ||
  (cat == .maqPratico3 && decide (mo ≥ 12) && level45Support && exam) ||
  ((cat == .mestreAltoMar || cat == .mestreCosteiro || cat == .mestreLocal) &&
     decide (motorCertMonths ≥ 24) && reconversionCourse)

/-- Source: Portaria 235/2020 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Functions of the maquinista prático de 3.ª classe. -/
def mp3May (certified : Bool) (f : Function) (v : Vessel) : Bool :=
  (f == .chefeMaq && (v.coastalClass || v.fishing || v.localArea) && decide (v.powerKW < 500)) ||
  (f == .segundoMaq && decide (v.powerKW < 500)) ||
  (f == .segundoMaq && (v.coastalClass || v.fishing) && decide (v.powerKW < 750)) ||
  (f == .oowMaq && certified && (v.fishing || v.localArea)) ||
  (f == .oowMaq && v.coastalClass && decide (v.powerKW < 750))

/-- Source: Portaria 235/2020 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Access routes to maquinista prático de 3.ª classe. -/
def mp3Access (cat : Option Category) (age : Nat) (initialOpCourse : Bool) (stints : List Stint)
    (reconversionOp level45Support certified : Bool) : Bool :=
  let mo := monthsWhere (fun s => decide (s.vessel.powerKW ≥ 350)) stints
  (decide (age ≥ 18) && initialOpCourse) ||
  (cat == some .marinheiroMaquinista && decide (mo ≥ 12)) ||
  (cat == some .marinheiro &&
     (reconversionOp || ((initialOpCourse || level45Support) && decide (mo ≥ 12) && certified)))

/-- Source: Portaria 235/2020 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Marinheiro functions (art. 9) plus engine-watch
service and engine driving up to 350 kW. -/
def marinheiroMaqMay (craneCert : Bool) (f : Function) (v : Vessel) : Bool :=
  marinheiroMay craneCert f v || f == .engineService || (f == .engineDriving && decide (v.powerKW ≤ 350))

/-- Source: Portaria 235/2020 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Access routes to marinheiro maquinista. -/
def marinheiroMaqAccess (cat : Option Category) (age months : Nat)
    (initialSupportCourse level45 reconversionSupport : Bool) : Bool :=
  (decide (age ≥ 18) && (initialSupportCourse || level45)) ||
  (cat == some .marinheiro && reconversionSupport) ||
  (cat == some .marinheiroPraticante && decide (months ≥ 6) && initialSupportCourse)

/-! ### Theorems -/

/-- Any mestrança category (arts. 6–9), with any certification, may act as mestre of the vessel. -/
def someMestranca (v : Vessel) : Bool :=
  mestreAltoMarMay true .mestre v || mestreCosteiroMay true .mestre v || mestreLocalMay .mestre v ||
  marinheiroMay true .mestre v

/-- Finding: a non-local fishing vessel of exactly 12 m has no mestrança category entitled to be its mestre,
whatever the waters; the piloto de 1.ª classe may command it. -/
theorem no_mestre_for_12m_fishing (v : Vessel) (hf : v.fishing = true) (hl : v.localArea = false)
    (hlen : v.lengthCm = 1200) :
    someMestranca v = false ∧ piloto1May true 0 .comandante v = true := by
  simp [someMestranca, mestreAltoMarMay, mestreCosteiroMay, mestreLocalMay, marinheiroMay, piloto1May, m,
    hf, hl, hlen]

/-- By the words of arts. 6 to 8 alone, no mestrança category is mestre of a non-local fishing
vessel of exactly 24 m in restricted waters (art. 7 needs > 24 m, art. 8 < 24 m, art. 6 unrestricted
waters). Not a finding: the mestre do alto mar already commands that length in unrestricted
waters. -/
theorem no_mestre_for_24m_restricted (v : Vessel) (hf : v.fishing = true) (hl : v.localArea = false)
    (hr : v.restricted = true) (hlen : v.lengthCm = 2400) :
    someMestranca v = false := by
  simp [someMestranca, mestreAltoMarMay, mestreCosteiroMay, mestreLocalMay, marinheiroMay, m, hf, hl, hr, hlen]

/-- Finding (supporting): service as mestre on a non-local 12 m fishing vessel counts for access to mestre costeiro
(art. 7 n.º 2 a) i)), although no mestrança category may perform it. -/
theorem art7_counts_service_no_category_may_do (v : Vessel) (hf : v.fishing = true) (hl : v.localArea = false)
    (hlen : v.lengthCm = 1200) :
    art7Qualifying ⟨v, .mestre, 12⟩ = true ∧ someMestranca v = false := by
  refine ⟨?_, (no_mestre_for_12m_fishing v hf hl hlen).1⟩
  simp [art7Qualifying, m, hf, hlen]

/-- Art. 6 n.º 1 c) and art. 8 n.º 1 d) split coastal OOW on seagoing ships exactly at GT 500. -/
theorem oow_coastal_partition (v : Vessel) (hs : v.seagoing = true) (hc : v.coastal = true) :
    (mestreAltoMarMay true .oowNav v || mestreLocalMay .oowNav v) = true ∧
    (mestreAltoMarMay true .oowNav v && mestreLocalMay .oowNav v) = false := by
  by_cases h : v.gt ≤ 500
  · have : ¬ v.gt > 500 := by omega
    simp [mestreAltoMarMay, mestreLocalMay, hs, hc, h, this]
  · have : v.gt > 500 := by omega
    simp [mestreAltoMarMay, mestreLocalMay, hs, hc, h, this]

/-- Note: 12 months on a ship of exactly 750 kW qualify a maquinista 2.ª for 1.ª class (art. 12) but not a
maquinista 1.ª for maquinista-chefe (art. 11 «superior a 750 kW»). -/
theorem chefe_750_boundary (v : Vessel) (hp : v.powerKW = 750) :
    maqChefeAccess .maquinista1 [⟨v, .oowMaq, 12⟩] = false ∧
    maq1Access .maquinista2 true [⟨v, .oowMaq, 12⟩] = true := by
  simp [maqChefeAccess, maq1Access, monthsWhere, hp]

/-- Note: OOW time on a GT-500 seagoing ship does not count for piloto 1.ª (art. 4 «superior a 500»), while
the same ship counts for piloto 2.ª (art. 5 «igual ou superior a 500»). -/
theorem p1_500_boundary (v : Vessel) (hg : v.gt = 500) (hs : v.seagoing = true) (hf : v.fishing = false) :
    piloto1Access .piloto2 true [⟨v, .oowNav, 12⟩] = false ∧
    piloto2Access .praticanteOficial [⟨v, .oowNav, 12⟩] = true := by
  simp [piloto1Access, piloto2Access, art4Qualifying, art5Qualifying, monthsWhere, Function.engineSection,
    hg, hs, hf]

/-- Art. 17: whenever the maquinista prático de 2.ª classe may be chefe de máquinas, he may also be segundo. -/
theorem mp2_chefe_implies_segundo (c : Bool) (k : Nat) (v : Vessel)
    (h : mp2May c k .chefeMaq v = true) : mp2May c k .segundoMaq v = true := by
  unfold mp2May at h ⊢
  cases hc : v.coastalClass <;> cases hfi : v.fishing <;> cases hl : v.localArea <;>
    simp [hc, hfi, hl] at h ⊢ <;> omega

/-- Art. 18: whenever the maquinista prático de 3.ª classe may be chefe de máquinas, he may also be segundo. -/
theorem mp3_chefe_implies_segundo (c : Bool) (v : Vessel)
    (h : mp3May c .chefeMaq v = true) : mp3May c .segundoMaq v = true := by
  simp [mp3May] at h ⊢
  exact Or.inl h.2

/-- Art. 10 n.º 5: the fishing-only praticante keeps the category longer; the DGRM clearance (n.º 7) lapses with it. -/
theorem praticante_manning_lapses (fl : Bool) (lpp : Nat) (sc st : Bool) (n : Nat) (d : Bool) (o t : Date) (ef : Bool)
    (h : dmarCancelled o t ef = true) : praticanteInManning fl lpp sc st n d o t ef = false := by
  simp [praticanteInManning, h]

end Law.Acts.Portaria_235_2020.P007
