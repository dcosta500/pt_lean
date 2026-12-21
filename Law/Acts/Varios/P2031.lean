import Law.Common

/-!
# Miscellaneous acts, batch Varios_2031

Articles from seven Portarias: 303/2020 (VAT relief on doubtful debts, transitional rule), 75-A/2021 (ANACOM 2019
net results), 151/2021 (housing for homeless people, shared apartments), 35/2023 (2023 medicine price revision),
198/2023 (bottom otter trawl and beam trawl), 54-P/2023 (CAP strategic plan, basic income support) and
408/2023 / 215/2023 (Navy officer recruitment: technical service class and TS class).

## Articles formalized
* Portaria 303/2020 [decreto] art. 16: certification by an independent certified accountant until 2021-02-28 for
  six-month periods ending between 2020-04-01 and the entry into force (2020-12-29, from art. 17), save where the
  period ends later.
* Portaria 75-A/2021 [corpo] art. 2: split of the 39 606 834,19 € result (Treasury / reserves / 90-10 split / the
  four transfers of n.º 2 / ERC amounts of n.º 2 d)-e)).
* Portaria 151/2021 [corpo] art. 5 (capacity 2–5, stay ≤ 12 months + one equal extension), art. 13 (complete
  application file, 10-day reply deadline, refusal as ground of exclusion).
* Portaria 35/2023 [corpo] art. 3 (+5 % below 10 €, +2 % in [10 €, 15 €], at most −5 % above 15 €), art. 5
  (submission deadlines and entry into force of new prices), art. 6 (INFARMED list within 90 days of publication).
* Portaria 198/2023 [corpo] art. 5 (licence types, landing-composition rules, sardine 15 %, hake 20 % below 70 mm,
  one mesh size per trip), art. 6 (beam ≤ 7 m, mouth ≤ 0,65 m, zones and distances), art. 7 (meshes, composition,
  TAC species ≤ 10 %, seasons, no double licence, engine power, power regulation ≤ 20 %, transfer ban,
  incompatible licences, monitoring from 2025), art. 9 (despacho effective ≥ 30 days after publication), art. 10
  (32 mm for sole until 2024-12-31).
* Portaria 54-P/2023 [decreto] art. 4: estimated expense and unit support (to 2025 / from 2026).
* Portaria 408/2023 [anexo] arts. 2, 3, 4 (admission conditions of the three competitions), art. 6 (admission
  phase, 10 working-day hearing), art. 14 (CF formulas, Ts interpolation, tie-break), art. 15 (hearing on the final
  ranking).
* Portaria 215/2023 [anexo] arts. 2, 3 (admission conditions), art. 5 (admission phase), art. 13 (CF formula).

## Modelling choices and readings
* Money in cents; marks in hundredths of a valor (20,00 = `2000`); fishing quantities in kg; distances in
  thousandths of a nautical mile; lengths in cm; power in kW.
* Portaria 303/2020 art. 16 "cujo prazo de seis meses ... decorra entre 1 de abril de 2020 e a data da entrada em
  vigor": reading A (the six-month period *ends* in that window) and reading B (the period *runs* at some point of
  the window) are both encoded (`p303CoveredA`, `p303CoveredB`). Under A the closing exception ("salvo se ... se
  concluir em data posterior") can never apply (`p303_exception_dead_readingA`); under B it can
  (`p303_exception_live_readingB`). Reading B gives the exception a purpose. Note, not a finding.
* Portaria 35/2023 art. 3: new prices kept exact in hundredths of a cent; c) is a floor of 95 % on the result of
  the ordinary revision (whose outcome, under Portaria 195-C/2015 art. 16, not read here, is an input).
* Portaria 151/2021 art. 13 n.º 2: the text does not say whether the 10 days are working days; the count is an
  input. Only refusal is stated as a ground of exclusion.
* Portaria 198/2023 art. 5 n.º 3 b) i) "cuja composição deverá incluir pelo menos 60 %": read as 60 % of the total
  landed. ii) "dos quais um máximo de 10 % de lagostim": two readings (10 % of the total landed or 10 % of the
  crustaceans), both encoded; they differ (`lagostim_readings_differ`).
* Portaria 198/2023 art. 6 n.º 3: whether the 1/4 (1/2) mile minimum also binds sole fishing inside the 1,5 mile
  band of n.º 2 is open; both readings encoded (`sole_min_distance_readings_differ`).
* Portaria 198/2023 art. 7 n.º 7, second sentence: the compensation applies to the power above 60 kW even for
  coastal vessels (cap 95 kW), read literally (`coastal_within_cap_still_compensates`).
* Portaria 408/2023 / 215/2023: "anos de serviço" converted to days at 365 days a year; "arredondado às centésimas"
  as round half up. Age "não superior a 38 anos, até 31 de dezembro do ano de abertura" = age reached on that
  31 December ≤ 38. Working days = Monday–Friday minus a holiday predicate (CPA counting not read here).
* RIPSM art. 25 (n.ºs 1, 2 and 5) not read: coverage and preference are inputs.

## Findings
* `ts_undefined_above_18_years`: the factor Ts has no bracket above 18 years of service. In Portaria
  408/2023 [anexo] art. 14 n.º 1 and Portaria 215/2023 [anexo] art. 13 n.º 1 (texts of Portarias
  74/2025/1 and 73/2025/1) the last one is «As classificações entre 18,01 e 20,00 valores são
  atribuídas aos candidatos que tenham entre 10 e 18 anos de serviço efetivo». The admission
  conditions limit the age (38 years), not the service, so the case can happen
  (`admission_does_not_bound_service`). It does not follow that such a candidate has no Ts: it is
  measured «numa escala de 10 a 20 valores», and 18 years already give the top of it. Only the
  bracket is missing.

## Notes (not findings)
* Ts: "até 6 anos" → up to 16,00, "entre 6 e 10 anos" → from 16,01. Exactly 6 years falls in both bands under an
  inclusive reading of "entre"; the readings differ by 0,01 (`ts_six_years_two_readings`). Same at 10 years.
* Portaria 35/2023 art. 3 creates an order reversal at 10 €: a 9,99 € medicine ends above a 10,00 € one
  (`price_order_reversal_at_10`). A designed cliff, not an inconsistency.
* Portaria 75-A/2021 art. 2: all the stated amounts add up exactly; the 90 % and 10 % shares are rounded to the
  cent (`anacom_split_consistent`). The articles are one-off (2019 results).
* Portaria 215/2023 art. 2 n.º 1 d) was revoked: the limited internal competition no longer requires
  authorisation, while Portaria 408/2023 art. 2 n.º 1 d) still does (`p215_limited_no_authorisation`).
* Portaria 408/2023 art. 3 n.º 1: QP sergeants and enlisted of the Navy qualify for the general internal
  competition, QP sergeants of the Army/Air Force do not (`p408_general_qp_only_navy`); deliberate design.
* Portaria 54-P/2023 art. 4 n.º 2 b) is truncated in the DB ("nas candidat"); encoded as the quotient of the
  estimated expense by the declared related outputs.
* Portaria 35/2023 arts. 3, 5, 6 are limited by their own text to 2023 (formalized anyway).

## Triaged
Portaria 35/2023 art. 7 (extraordinary revision on "custo excessivo", criteria left to despacho).

## Left out
EU regulations referred to (Reg. 2019/1241, 1224/2009, 404/2011), RIPSM, RAMMFA, the CEMA despacho on Fc, the
content of the documents of Portaria 151/2021 art. 13 n.º 1.
-/

namespace Law.Acts.Varios.P2031

open Law

/-! ### Shared helpers -/

/-- Monday–Friday and not a holiday (`weekday` 0 = Monday). -/
def isBusinessDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- The `n`-th working day after `t` (searching at most `fuel` calendar days). -/
def addBusinessDays (hol : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | fuel + 1, t, n =>
    if n = 0 then t else
    let u := t.addDays 1
    if isBusinessDay hol u then addBusinessDays hol fuel u (n - 1) else addBusinessDays hol fuel u n

/-- Working-day deadline with a generous search bound. -/
def wd (hol : Date → Bool) (t : Date) (n : Nat) : Date := addBusinessDays hol (7 * n + 60) t n

/-- Round half up of `a / b` (b > 0). -/
def roundDiv (a b : Nat) : Nat := (2 * a + b) / (2 * b)

/-! ## Portaria 303/2020 — transitional certification -/

/-- Source: Portaria 303/2020 [decreto] art. 17 (vigor 1900-01-01). Entry into force on the day after publication
(published 2020-12-28, DR n.º 250/2020). -/
def p303Publication : Date := ⟨2020, 12, 28⟩

/-- Source: Portaria 303/2020 [decreto] art. 17 (vigor 1900-01-01). Entry into force: the day after publication. -/
def p303EntryIntoForce : Date := ⟨2020, 12, 29⟩

theorem p303_entry_is_day_after : p303Publication.addDays 1 = p303EntryIntoForce := by decide +kernel

/-- Source: Portaria 303/2020 [decreto] art. 16 (vigor 1900-01-01). Reading A: the six-month period (from the
date the credits become doubtful, CIVA art. 78-A n.º 2 a)) ends between 2020-04-01 and the entry into force. -/
def p303CoveredA (periodEnd : Date) : Bool :=
  decide (⟨2020, 4, 1⟩ ≤ periodEnd) && decide (periodEnd ≤ p303EntryIntoForce)

/-- Source: Portaria 303/2020 [decreto] art. 16 (vigor 1900-01-01). Reading B: the six-month period runs at some
point between 2020-04-01 and the entry into force. -/
def p303CoveredB (periodStart periodEnd : Date) : Bool :=
  decide (⟨2020, 4, 1⟩ ≤ periodEnd) && decide (periodStart ≤ p303EntryIntoForce)

/-- Source: Portaria 303/2020 [decreto] art. 16 (vigor 1900-01-01). Deadline for certification by an independent
certified accountant: 2021-02-28, unless the six-month period ends later (then its own end). `none` if not covered. -/
def p303CertDeadline (covered : Bool) (periodEnd : Date) : Option Date :=
  if covered then some (if (⟨2021, 2, 28⟩ : Date) < periodEnd then periodEnd else ⟨2021, 2, 28⟩) else none

/-- Under reading A the "salvo se" exception never applies. -/
theorem p303_exception_dead_readingA (e : Date) (h : p303CoveredA e = true) :
    p303CertDeadline (p303CoveredA e) e = some ⟨2021, 2, 28⟩ := by
  simp only [p303CoveredA, Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 := h.2
  simp only [p303CertDeadline, p303CoveredA, h.1, h.2, decide_true, Bool.and_self, if_true]
  have : ¬ ((⟨2021, 2, 28⟩ : Date) < e) := by
    show ¬ (Date.key ⟨2021, 2, 28⟩ < e.key)
    have : e.key ≤ Date.key p303EntryIntoForce := h2
    simp [Date.key, p303EntryIntoForce] at this ⊢
    omega
  simp [this]

/-- Under reading B a period running from 2020-11-01 to 2021-05-01 is covered and keeps its own end. -/
theorem p303_exception_live_readingB :
    p303CertDeadline (p303CoveredB ⟨2020, 11, 1⟩ ⟨2021, 5, 1⟩) ⟨2021, 5, 1⟩ = some ⟨2021, 5, 1⟩ := by decide

/-! ## Portaria 75-A/2021 — ANACOM 2019 net results -/

/-- Source: Portaria 75-A/2021 [corpo] art. 2 n.º 1 (vigor 2022-02-16). Amounts of the split of ANACOM's 2019 net
result, in cents: total, a) Treasury, b) remainder, b) i) interest to reserves, b) ii) 90 %, b) iii) 10 %. -/
structure AnacomSplit where
  total : Cents := 3960683419
  treasury : Cents := 1591217477
  remainder : Cents := 2369465942
  interest : Cents := 875000
  stateShare : Cents := 2131731848
  reserveShare : Cents := 236859094

/-- Source: Portaria 75-A/2021 [corpo] art. 2 n.º 2 (vigor 2022-02-16). Use of the 90 % share: a) Portuguese
Space Agency, b) ESA, c) ICA, d) remainder to the State (which includes 1 000 000 € for ERC). -/
structure AnacomUse where
  pt_space : Cents := 150000000
  esa : Cents := 157500000
  ica : Cents := 567628650
  state : Cents := 1256603198
  erc2019 : Cents := 100000000

/-- Source: Portaria 75-A/2021 [corpo] art. 2 n.º 2 d) e e) (vigor 2022-02-16). ERC amount included in d): the
2019 1 000 000 € plus 1 000 000 € per year among 2016, 2017 and 2018 that is added (at most three). -/
def ercIncluded (extraYears : Nat) : Cents := 100000000 * (1 + (min extraYears 3 : Nat))

/-- All the stated amounts add up; the 90 % / 10 % shares are the exact percentages rounded to the cent. -/
theorem anacom_split_consistent (s : AnacomSplit := {}) (u : AnacomUse := {}) :
    s = {} → u = {} →
    s.total = s.treasury + s.remainder ∧
    (s.stateShare * 10 - 9 * (s.remainder - s.interest)).natAbs ≤ 5 ∧
    (s.reserveShare * 10 - (s.remainder - s.interest)).natAbs ≤ 5 ∧
    s.stateShare + s.reserveShare + s.interest = s.remainder ∧
    u.pt_space + u.esa + u.ica + u.state = s.stateShare := by
  intro hs hu; subst hs; subst hu; decide

/-- Even with all three earlier years, the ERC amounts fit inside the State remainder of n.º 2 d). -/
theorem erc_fits (k : Nat) : ercIncluded k ≤ (({} : AnacomUse).state) := by
  unfold ercIncluded
  have : min k 3 ≤ 3 := Nat.min_le_right k 3
  show (100000000 : Int) * (1 + ((min k 3 : Nat) : Int)) ≤ 1256603198
  omega

/-! ## Portaria 151/2021 — shared apartments for homeless people -/

/-- Source: Portaria 151/2021 [corpo] art. 5 n.º 2 (vigor 2023-03-30). Capacity between two and five people (the fit
with the rooms available and the housing standards are judgment inputs). -/
def sharedAptCapacityOk (people : Nat) (fitsRoomsAndStandards : Bool) : Bool :=
  2 ≤ people && people ≤ 5 && fitsRoomsAndStandards

/-- Source: Portaria 151/2021 [corpo] art. 5 n.º 3 (vigor 2023-03-30). Stay of at most 12 months, extendable once
for an equal period. -/
def sharedAptStayOk (months : Nat) (extended : Bool) : Bool :=
  months ≤ 12 || (extended && months ≤ 24)

theorem stay_never_beyond_24 (m : Nat) (e : Bool) (h : sharedAptStayOk m e = true) : m ≤ 24 := by
  unfold sharedAptStayOk at h; cases e <;> simp at h <;> omega

/-- Documents of Portaria 151/2021 art. 13 n.º 1. -/
structure ApplicationFile where
  managementModelValidated : Bool  -- a) validated by NPISA coordination or Rede Social opinion
  draftServiceContract : Bool       -- b)
  financialInfo : Bool              -- c)
  housingTitleNeeded : Bool         -- d) "quando aplicável"
  housingTitle : Bool
  descriptiveMemo : Bool            -- e) with i)–v)
  submittedOnPlatform : Bool

/-- Source: Portaria 151/2021 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The application is complete when submitted
on the platform with documents a) to e) (d) only when applicable). -/
def applicationComplete (f : ApplicationFile) : Bool :=
  f.submittedOnPlatform && f.managementModelValidated && f.draftServiceContract && f.financialInfo &&
  (!f.housingTitleNeeded || f.housingTitle) && f.descriptiveMemo

/-- Source: Portaria 151/2021 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Clarifications are due within 10 days of
the notification; refusal to provide them is sufficient ground for excluding the application. -/
def clarificationOnTime (daysSinceNotification : Nat) : Bool := daysSinceNotification ≤ 10

/-- Source: Portaria 151/2021 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Ground of exclusion: refusal. -/
def exclusionGround (refused : Bool) : Bool := refused

/-! ## Portaria 35/2023 — 2023 medicine price revision -/

/-- Source: Portaria 35/2023 [corpo] art. 3 (vigor 1900-01-01). New maximum PVP in hundredths of a cent, from the
maximum PVP `p` in cents: +5 % below 10 €, +2 % from 10 € to 15 €, and above 15 € the result `ordinary` of the
ordinary revision (Portaria 195-C/2015 art. 16) floored at −5 %. -/
def newMaxPvp (p ordinary : Nat) : Nat :=
  if p < 1000 then p * 105
  else if p ≤ 1500 then p * 102
  else max (ordinary * 100) (p * 95)

theorem price_never_down_more_than_5pct (p o : Nat) : p * 95 ≤ newMaxPvp p o := by
  unfold newMaxPvp
  split
  · omega
  · split
    · omega
    · exact Nat.le_max_right _ _

/-- A 9,99 € medicine ends above a 10,00 € one (order reversal at the 10 € threshold). -/
theorem price_order_reversal_at_10 (o : Nat) : newMaxPvp 1000 o < newMaxPvp 999 o := by simp [newMaxPvp]

/-- Source: Portaria 35/2023 [corpo] art. 5 a) e b) (vigor 1900-01-01). Submission deadline and entry into force of
the 2023 price lists: non-generics by 2023-02-15, in force 2023-03-01; generics by 2023-03-15, in force 2023-04-01. -/
def priceListDates (generic : Bool) : Date × Date :=
  if generic then (⟨2023, 3, 15⟩, ⟨2023, 4, 1⟩) else (⟨2023, 2, 15⟩, ⟨2023, 3, 1⟩)

/-- Source: Portaria 35/2023 [corpo] art. 5 (vigor 1900-01-01). A list is on time if submitted by the deadline. -/
def priceListOnTime (generic : Bool) (submitted : Date) : Bool := decide (submitted ≤ (priceListDates generic).1)

/-- Source: Portaria 35/2023 [corpo] art. 6 (vigor 1900-01-01). INFARMED's essential-medicines list is due within
90 days of publication (2023-01-26, DR n.º 19/2023). -/
def essentialListDeadline : Date := (⟨2023, 1, 26⟩ : Date).addDays 90

theorem essentialListDeadline_eq : essentialListDeadline = ⟨2023, 4, 26⟩ := by decide +kernel

/-! ## Portaria 198/2023 — trawling -/

inductive OtterLicence | crustaceans | fish
  deriving DecidableEq, Repr

/-- Landing of one trip, kg. -/
structure OtterLanding where
  total : Nat
  crustaceans : Nat
  cephalopodsAndFishExBlueWhiting : Nat
  lagostim : Nat
  /-- sarda, cavala, carapaus, verdinho and species not subject to catch limits -/
  smallPelagicsAndNonTac : Nat
  sardine : Nat
  hake : Nat

/-- Source: Portaria 198/2023 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Mesh sizes allowed by licence type
(transitional regime): crustaceans ≥ 55 mm; fish 65 mm or 70 mm. -/
def otterMeshOk : OtterLicence → Nat → Bool
  | .crustaceans, m => 55 ≤ m
  | .fish, m => m = 65 || m = 70

/-- Source: Portaria 198/2023 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Landing composition (transitional regime,
until the Commission implementing regulation): a) crustacean licence: not more cephalopods and fish (except blue
whiting) than crustaceans; b) i) 65 mm: crustaceans ≤ 10 % and ≥ 60 % of the listed species; ii) 70 mm:
crustaceans ≤ 30 % of which lagostim at most 10 % (`lagostimOfTotal` picks the reading: of the total or of the
crustaceans). -/
def otterCompositionOk (lic : OtterLicence) (mesh : Nat) (lagostimOfTotal : Bool) (l : OtterLanding) : Bool :=
  match lic with
  | .crustaceans => l.cephalopodsAndFishExBlueWhiting ≤ l.crustaceans
  | .fish =>
    if mesh = 65 then 100 * l.crustaceans ≤ 10 * l.total && 100 * l.smallPelagicsAndNonTac ≥ 60 * l.total
    else 100 * l.crustaceans ≤ 30 * l.total &&
      (if lagostimOfTotal then 100 * l.lagostim ≤ 10 * l.total else 100 * l.lagostim ≤ 10 * l.crustaceans)

/-- Source: Portaria 198/2023 [corpo] art. 5 n.º 4, n.º 5 e n.º 6 (vigor 1900-01-01). Sardine ≤ 15 % of the total on
board; with mesh below 70 mm, hake ≤ 20 %; only one mesh size on board per trip. -/
def otterGeneralOk (meshesOnBoard : List Nat) (l : OtterLanding) : Bool :=
  100 * l.sardine ≤ 15 * l.total &&
  (meshesOnBoard.all (· ≥ 70) || 100 * l.hake ≤ 20 * l.total) &&
  meshesOnBoard.eraseDups.length ≤ 1

/-- Source: Portaria 198/2023 [corpo] art. 5 n.º 2 e n.º 3 (vigor 1900-01-01). Whole check: once the EU
implementing regulation is in force its percentages (`euOk`) replace the transitional ones. -/
def otterTripOk (euRegInForce euOk : Bool) (lic : OtterLicence) (mesh : Nat) (lagostimOfTotal : Bool)
    (l : OtterLanding) : Bool :=
  (if euRegInForce then euOk else otterMeshOk lic mesh && otterCompositionOk lic mesh lagostimOfTotal l) &&
  otterGeneralOk [mesh] l

theorem lagostim_readings_differ :
    let l : OtterLanding := ⟨100, 20, 0, 5, 0, 0, 0⟩
    otterCompositionOk .fish 70 true l = true ∧ otterCompositionOk .fish 70 false l = false := by decide

/-- Source: Portaria 198/2023 [corpo] art. 6 n.º 1 (vigor 2024-01-19). Beam ≤ 7 m; skid or mouth height ≤ 0,65 m
(cm). -/
def beamGearOk (beamCm mouthCm : Nat) : Bool := beamCm ≤ 700 && mouthCm ≤ 65

/-- Where a beam trawler operates (n.º 2 and n.º 3 of art. 6). -/
inductive BeamZone
  | outside        -- outside the Caminha–Figueira da Foz harbour masters' areas
  | northOfSubArea -- inside, but north of the Esposende maritime delegation
  | subArea        -- Esposende delegation up to Figueira da Foz, other than Aveiro / Figueira da Foz
  | aveiroFigueira -- Aveiro and Figueira da Foz harbour masters' areas
  deriving DecidableEq, Repr

/-- Source: Portaria 198/2023 [corpo] art. 6 n.º 2 e n.º 3 (vigor 2024-01-19). Allowed zone and distance from the
coast (thousandths of a mile): ≤ 1,5 miles in the Caminha–Figueira da Foz area; sole fishing in the sub-area up to
4 miles with a minimum of 1/4 mile (1/2 mile in Aveiro and Figueira da Foz). `minAlwaysForSole` picks whether
that minimum also binds sole fishing inside the 1,5-mile band. -/
def beamZoneOk (z : BeamZone) (sole minAlwaysForSole : Bool) (dist : Nat) : Bool :=
  let general := z != .outside && dist ≤ 1500
  let minD := if z = .aveiroFigueira then 500 else 250
  let special := sole && (z = .subArea || z = .aveiroFigueira) && minD ≤ dist && dist ≤ 4000
  if sole && (z = .subArea || z = .aveiroFigueira) && minAlwaysForSole then special
  else general || special

theorem sole_min_distance_readings_differ :
    beamZoneOk .aveiroFigueira true false 100 = true ∧ beamZoneOk .aveiroFigueira true true 100 = false := by
  decide

inductive BeamTarget | shrimp | sole
  deriving DecidableEq, Repr

/-- Source: Portaria 198/2023 [corpo] art. 7 n.º 1 (vigor 2024-01-19). Minimum mesh: 20 mm shrimp, 35 mm sole.
Source: Portaria 198/2023 [corpo] art. 10 (vigor 1900-01-01). Until 2024-12-31, 32 mm allowed for sole. -/
def beamMeshOk (t : BeamTarget) (mesh : Nat) (day : Date) : Bool :=
  match t with
  | .shrimp => 20 ≤ mesh
  | .sole => 35 ≤ mesh || (32 ≤ mesh && decide (day ≤ ⟨2024, 12, 31⟩))

/-- Source: Portaria 198/2023 [corpo] art. 7 n.º 3 e n.º 4 (vigor 2024-01-19). Transitional composition: shrimp ≥
50 % shrimps and pilado; sole ≥ 90 % of the sole group; always TAC species ≤ 10 % of the total on board. -/
def beamCompositionOk (t : BeamTarget) (total targetGroup tacSpecies : Nat) : Bool :=
  (match t with
   | .shrimp => 100 * targetGroup ≥ 50 * total
   | .sole => 100 * targetGroup ≥ 90 * total) &&
  100 * tacSpecies ≤ 10 * total

/-- Source: Portaria 198/2023 [corpo] art. 7 n.º 5 (vigor 2024-01-19). Shrimp only 1 October – 31 March; sole
banned in June. -/
def beamSeasonOk (t : BeamTarget) (day : Date) : Bool :=
  match t with
  | .shrimp => day.m ≥ 10 || day.m ≤ 3
  | .sole => day.m != 6

/-- Licence and vessel facts for art. 7 n.º 6–11 and 13. -/
structure BeamVessel where
  coastal : Bool            -- pesca costeira (else pesca local)
  powerKw : Nat
  grandfathered : Bool      -- already licensed with higher power
  shrimpLicence : Bool
  soleLicence : Bool
  regulatedEngine : Bool
  maxContinuousKw : Nat
  regulatedKw : Nat
  trapOrSombreiraLicence : Bool
  monitoringInstalled : Bool

/-- Source: Portaria 198/2023 [corpo] art. 7 n.º 6, n.º 7, n.º 8, n.º 11 e n.º 13 (vigor 2024-01-19). Licensing
conditions: not both targets; power ≤ 60 kW (local) / 95 kW (coastal) unless grandfathered; regulation not
beyond 20 % of the maximum continuous power; no trap/sombreira licence; from 2025 continuous monitoring. -/
def beamLicensable (v : BeamVessel) (year : Nat) : Bool :=
  !(v.shrimpLicence && v.soleLicence) &&
  (v.grandfathered || v.powerKw ≤ (if v.coastal then 95 else 60)) &&
  (!v.regulatedEngine || 100 * (v.maxContinuousKw - v.regulatedKw) ≤ 20 * v.maxContinuousKw) &&
  !v.trapOrSombreiraLicence &&
  (year < 2025 || v.monitoringInstalled)

/-- Source: Portaria 198/2023 [corpo] art. 7 n.º 7 (vigor 2024-01-19). kW above 60 that must be compensated by
withdrawing power from other licensed or licensable vessels (literal reading). -/
def powerToCompensate (wantedKw : Nat) : Nat := wantedKw - 60

theorem coastal_within_cap_still_compensates : 80 ≤ 95 ∧ powerToCompensate 80 = 20 := by decide

/-- Source: Portaria 198/2023 [corpo] art. 7 n.º 9 e n.º 10 (vigor 2024-01-19). The gear may move to another vessel
(or the unit be replaced) only after shipwreck, or for safety with the registration cancelled by demolition or
dismantling; never with a change of home port or a move from local to coastal fishing. -/
def beamTransferAllowed (shipwreck safetyWithCancellation changesPort localToCoastal : Bool) : Bool :=
  (shipwreck || safetyWithCancellation) && !changesPort && !localToCoastal

/-- Source: Portaria 198/2023 [corpo] art. 9 (vigor 1900-01-01). A DGRM despacho on gear marking or biodegradable
materials takes effect only if published on the DGRM site at least 30 days before. -/
def dgrmDespachoEffective (published effective : Date) : Bool := decide (published.addDays 30 ≤ effective)

/-! ## Portaria 54-P/2023 — basic income support -/

/-- Source: Portaria 54-P/2023 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Estimated expense = programmed allocation
plus the (signed) surpluses or deficits of the other interventions. -/
def estimatedExpense (programmed : Int) (otherDeviations : List Int) : Int := programmed + otherDeviations.sum

/-- Source: Portaria 54-P/2023 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Unit support as an exact fraction
(numerator, denominator): to 2025 value of the entitlement × estimated / programmed; from 2026 estimated expense /
declared related outputs. -/
def unitSupport (year : Nat) (rightValue programmed expense : Int) (outputs : Nat) : Int × Int :=
  if year ≤ 2025 then (rightValue * expense, programmed) else (expense, outputs)

/-- With no deviation in the other interventions, the unit support to 2025 is the value of the entitlement. -/
theorem unit_support_no_deviation (y : Nat) (hy : y ≤ 2025) (v p : Int) (n : Nat) :
    unitSupport y v p (estimatedExpense p []) n = (v * p, p) := by
  simp [unitSupport, estimatedExpense, hy]

/-! ## Portarias 408/2023 and 215/2023 — Navy officer recruitment -/

inductive Branch | marinha | exercito | forcaAerea
  deriving DecidableEq, Repr

inductive Rank | praca | sargento | oficial
  deriving DecidableEq, Repr

/-- A candidate for the internal competitions. -/
structure MilCandidate where
  branch : Branch
  serving : Bool            -- false = citizen who served in RC (former)
  rank : Rank
  qp : Bool                 -- quadros permanentes (else RC)
  officerMasterHab : Bool   -- officer course admission habilitation was a master's degree
  ripsmCovered : Bool       -- RIPSM art. 25 n.ºs 1 e 5 (input)
  degreeInArea : Bool       -- licenciatura in an area of the vacancies (or nursing / TSDT for 215/2023)
  ageOnDec31 : Nat
  authorised : Bool

inductive Eligibility | none | main | sobrantesOnly
  deriving DecidableEq, Repr

/-- Source: Portaria 408/2023 [anexo] art. 2 n.º 1 a) (vigor 2025-03-04). Status condition for the limited internal
competition (Navy sergeant/enlisted QP or RC; Navy RC officer with sub-master habilitation; former Navy RC covered by
RIPSM). -/
def p408LimitedStatus (c : MilCandidate) : Bool :=
  c.branch = .marinha &&
  (if c.serving then c.rank != .oficial || (!c.qp && !c.officerMasterHab)
   else !c.qp && c.ripsmCovered && (c.rank != .oficial || !c.officerMasterHab))

/-- Source: Portaria 408/2023 [anexo] art. 2 n.º 1 b), c), d) e n.º 2 (vigor 2025-03-04). Limited internal
competition: status, degree, age ≤ 38 on 31 December, authorisation; RC officers with master habilitation only for
the remaining vacancies. -/
def p408Limited (c : MilCandidate) : Eligibility :=
  let common := c.degreeInArea && c.ageOnDec31 ≤ 38 && c.authorised
  if !common then .none
  else if p408LimitedStatus c then .main
  else if c.branch = .marinha && c.serving && c.rank = .oficial && !c.qp && c.officerMasterHab then .sobrantesOnly
  else .none

/-- Source: Portaria 408/2023 [anexo] art. 3 n.º 1 a), b), c) (vigor 2025-03-04). Status condition for the general
internal competition: Navy as in art. 2; Army/Air Force sergeant/enlisted in RC or RC officer with sub-master
habilitation; former RC of any branch covered by RIPSM. -/
def p408GeneralStatus (c : MilCandidate) : Bool :=
  if c.serving then
    match c.branch with
    | .marinha => c.rank != .oficial || (!c.qp && !c.officerMasterHab)
    | _ => !c.qp && (c.rank != .oficial || !c.officerMasterHab)
  else !c.qp && c.ripsmCovered && (c.rank != .oficial || !c.officerMasterHab)

/-- Source: Portaria 408/2023 [anexo] art. 3 n.º 1 d), e), f) e n.º 2 (vigor 2025-03-04). General internal
competition, with RC officers with master habilitation admitted to the remaining vacancies. -/
def p408General (c : MilCandidate) : Eligibility :=
  let common := c.degreeInArea && c.ageOnDec31 ≤ 38 && c.authorised
  if !common then .none
  else if p408GeneralStatus c then .main
  else if c.serving && c.rank = .oficial && !c.qp && c.officerMasterHab then .sobrantesOnly
  else .none

/-- Source: Portaria 408/2023 [anexo] art. 4 n.º 1 (vigor 2025-03-04). External competition: degree, age ≤ 38 on
31 December, military situation regularised and no incompatible criminal record (judgment input). -/
def p408External (degreeInArea : Bool) (ageOnDec31 : Nat) (militaryRegular noIncompatibleRecord : Bool) : Bool :=
  degreeInArea && ageOnDec31 ≤ 38 && militaryRegular && noIncompatibleRecord

/-- Source: Portaria 408/2023 [anexo] art. 2 n.º 3, art. 3 n.º 3 e art. 4 n.º 2 (vigor 2025-03-04). Special
conditions "no aplicável": minimum effective service fixed in the notice (internal only) and professional title. -/
def p408Special (minServiceDays : Option Nat) (serviceDays : Nat) (titleRequired hasTitle : Bool) : Bool :=
  (match minServiceDays with | none => true | some m => m ≤ serviceDays) && (!titleRequired || hasTitle)

/-- Source: Portaria 215/2023 [anexo] art. 2 n.º 1 e n.º 2 (vigor 2025-03-04). TS class, limited internal: Navy
military, or former Navy RC covered by RIPSM; nursing / TSDT degree; age ≤ 38 (authorisation, d), revoked). -/
def p215Limited (c : MilCandidate) : Bool :=
  c.branch = .marinha && (c.serving || (!c.qp && c.ripsmCovered)) && c.degreeInArea && c.ageOnDec31 ≤ 38

/-- Source: Portaria 215/2023 [anexo] art. 3 n.º 1 e n.º 2 (vigor 2025-03-04). TS class, general internal: military
of any branch or former RC covered by RIPSM; degree; age ≤ 38; authorisation. -/
def p215General (c : MilCandidate) : Bool :=
  (c.serving || (!c.qp && c.ripsmCovered)) && c.degreeInArea && c.ageOnDec31 ≤ 38 && c.authorised

theorem p215_limited_no_authorisation :
    let c : MilCandidate := ⟨.marinha, true, .sargento, true, false, false, true, 30, false⟩
    p215Limited c = true ∧ p408Limited c = .none := by decide

theorem p408_general_qp_only_navy :
    let navy : MilCandidate := ⟨.marinha, true, .sargento, true, false, false, true, 30, true⟩
    p408General navy = .main ∧ p408General { navy with branch := .exercito } = .none := by decide

/-- Source: Portaria 408/2023 [anexo] art. 6 n.º 2 e n.º 3 (vigor 1900-01-01). Candidates failing the general
conditions are not admitted; the non-admitted have 10 working days from notification to reply in writing.
Source: Portaria 215/2023 [anexo] art. 5 n.º 2 e n.º 3 (vigor 1900-01-01). Same rule. -/
def admissionHearingDeadline (hol : Date → Bool) (notified : Date) : Date := wd hol notified 10

/-- Source: Portaria 408/2023 [anexo] art. 6 n.º 1 e n.º 2 (vigor 1900-01-01). Admitted iff documents conform and
the general conditions hold. Source: Portaria 215/2023 [anexo] art. 5 n.º 1 e n.º 2 (vigor 1900-01-01). -/
def admitted (documentsConform generalOk : Bool) : Bool := documentsConform && generalOk

/-- Source: Portaria 408/2023 [anexo] art. 15 (vigor 1900-01-01). Hearing on the provisional final ranking: 10
working days from notification. -/
def rankingHearingDeadline (hol : Date → Bool) (notified : Date) : Date := wd hol notified 10

example : admissionHearingDeadline (fun _ => false) ⟨2025, 3, 3⟩ = ⟨2025, 3, 17⟩ := by decide +kernel

/-- Days in `y` years of service (365 days a year). -/
def yearsD (y : Nat) : Nat := 365 * y

/-- Source: Portaria 408/2023 [anexo] art. 14 n.º 1 (vigor 2025-03-04). Ts in hundredths, by
interpolation on days of effective service: 10,00–16,00 up to 6 years, 16,01–18,00 between 6 and 10
years, 18,01–20,00 between 10 and 18 years; `none` marks the missing bracket beyond 18 years.
Source: Portaria 215/2023 [anexo] art. 13 n.º 1 (vigor 2025-03-04). Same scale. -/
def tsScore (days : Nat) : Option Nat :=
  if days ≤ yearsD 6 then some (1000 + roundDiv (600 * days) (yearsD 6))
  else if days ≤ yearsD 10 then some (1601 + roundDiv (199 * (days - yearsD 6)) (yearsD 4))
  else if days ≤ yearsD 18 then some (1801 + roundDiv (199 * (days - yearsD 10)) (yearsD 8))
  else none

/-- Exactly 6 years: band 1 gives 16,00, band 2 (inclusive "entre") would give 16,01. -/
theorem ts_six_years_two_readings :
    tsScore (yearsD 6) = some 1600 ∧ 1601 + roundDiv (199 * 0) (yearsD 4) = 1601 := by decide

/-- Finding (missing bracket): the text has no bracket above 18 years of service. The candidate is
not left without a Ts, since 18 years already give the top of the scale (20,00). -/
theorem ts_undefined_above_18_years (d : Nat) (h : yearsD 18 < d) : tsScore d = none := by
  unfold tsScore; unfold yearsD at *
  rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]

/-- Finding (missing bracket): the case can happen, because the admission conditions bound only age,
not service. A 38-year-old Navy sergeant with 19 years of service meets the status and age
conditions, and no bracket names that service. -/
theorem admission_does_not_bound_service :
    let c : MilCandidate := ⟨.marinha, true, .sargento, true, false, false, true, 38, true⟩
    p408General c = .main ∧ p408Limited c = .main ∧ p215General c = true ∧ tsScore (yearsD 19) = none := by
  decide

/-- Source: Portaria 408/2023 [anexo] art. 14 n.º 1 a) (vigor 2025-03-04). CF (internal competitions), hundredths:
0,25 L + 0,05 Fc + 0,25 Ai + 0,10 Ad + 0,15 Ts + 0,20 Ep, rounded to the hundredth. Source: Portaria 215/2023
[anexo] art. 13 n.º 1 (vigor 2025-03-04). Same formula. -/
def cfInternal (l fc ai ad ts ep : Nat) : Nat := roundDiv (25 * l + 5 * fc + 25 * ai + 10 * ad + 15 * ts + 20 * ep) 100

/-- Source: Portaria 408/2023 [anexo] art. 14 n.º 1 b) (vigor 2025-03-04). CF (external): 0,50 L + 0,10 Fc +
0,40 Ep. -/
def cfExternal (l fc ep : Nat) : Nat := roundDiv (50 * l + 10 * fc + 40 * ep) 100

theorem cf_internal_le_20 (l fc ai ad ts ep : Nat) (h1 : l ≤ 2000) (h2 : fc ≤ 2000) (h3 : ai ≤ 2000)
    (h4 : ad ≤ 2000) (h5 : ts ≤ 2000) (h6 : ep ≤ 2000) : cfInternal l fc ai ad ts ep ≤ 2000 := by
  unfold cfInternal roundDiv; omega

theorem cf_external_le_20 (l fc ep : Nat) (h1 : l ≤ 2000) (h2 : fc ≤ 2000) (h3 : ep ≤ 2000) :
    cfExternal l fc ep ≤ 2000 := by
  unfold cfExternal roundDiv; omega

/-- A ranked candidate. -/
structure Ranked where
  cf : Nat
  ripsmPreferred : Bool  -- preference under RIPSM art. 25 n.º 2 (input)
  birth : Date

/-- Source: Portaria 408/2023 [anexo] art. 14 n.º 2 (vigor 2025-03-04). `a` ranks before `b`: higher CF; on a tie,
the RIPSM preference first, then the older candidate (earlier birth date). -/
def ranksBefore (a b : Ranked) : Bool :=
  a.cf > b.cf ||
  (a.cf == b.cf && ((a.ripsmPreferred && !b.ripsmPreferred) ||
    (a.ripsmPreferred == b.ripsmPreferred && decide (a.birth < b.birth))))

end Law.Acts.Varios.P2031
