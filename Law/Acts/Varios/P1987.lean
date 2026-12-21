import Law.Common

/-!
# Varios batch 1987: Portarias 293/2017, 272-A/2017, 348/2017, 233/2018, 105/2018, 298/2018, 231/2019,
# 4/2019, 142-B/2021, 151-B/2022, 180/2022

## Articles formalized
* Portaria 293/2017 [corpo] 6: SVAT seal valid 24 months from attribution; renewal only on the producer's request
  through the Portal das Finanças; duty to notify the AT of an IP transfer or cessation; acquirers apply anew.
* Portaria 272-A/2017 [corpo] 7, 10: staffing of assistentes operacionais (pre-school groups; 1.º ciclo sets of
  15–30 plus additional sets of 1–44 and special-unit rooms; the 2.º/3.º ciclo and secondary formula
  N = (AG + Pav + RAO) × (1 + RF + T + L + CP_CEF) + UEE + UAE with its n.º 4 ratios and the n.º 5 adjustments;
  encarregado threshold; TEIP; residences); art. 10 the 2017/2018 pre-school formula.
* Portaria 348/2017 [corpo] 2, 3, 7: baixa tensão normal (≤ 1 kV, ≤ 41,4 kVA), the option for the regulated-
  equivalent price regime until 2025-12-31, the 10-business-day answer, the charge-free switch to the CUR,
  direct CUR contracting for new contracts; semiannual reporting 45 days after the semester.
* Portaria 233/2018 [corpo] 8, 14, 15: idoneidade of obliged entities (disqualifying grounds, non-exhaustive),
  access routes before and after a protocol; RCBE communication deadlines counted from entry into force
  (2018-10-01, art. 18 read from the DB).
* Portaria 105/2018 [decreto] 4: hunting bans by season (sedentary species in 11 concelhos in 2018-2019; fire
  areas plus 250 m in 2018/2019 and 2019/2020 except javali by espera on ordered land), fee exemptions in 2019 and
  2020 (> 50 % rule and area-proportional rule), rola-comum morning limit (2019-2020) and four days (2020-2021).
* Portaria 298/2018 [corpo] 4, 6, 7: minimum ticket offer; TAT cap max(0, IPC variation), average and per-tariff
  (1,5 × TAT) caps, the two-step rounding; the yearly calendar and when the operator may apply new tariffs.
* Portaria 231/2019 [decreto] 11: 0–20 grades, mean of the percursos, approval at 10, single repetition within
  10 days.
* Portaria 4/2019 [corpo] 3: raia curva authorisation calendar (criteria by 14 January, procedure by 15 February)
  and landing caps (one specimen per trip without authorisation unless the despacho sets another number).
* Portaria 142-B/2021 [corpo] 3, 4, 5, 7: REATIVAR DESPORTO support (50 € × practitioners × modulation factor,
  15 % low-density uplift capped at 50 € per practitioner, 300 € floor); confirmation of data and 10-business-day
  hearing; conditions and refunds; final report by 2022-05-31 and eligible expense window.
* Portaria 151-B/2022 [corpo] 4, 7, 8: 100 % State share of the maximum price for TRAg in registered pharmacies;
  in force 2022-09-01 to 2022-09-30 (extendable); follow-up report 5 days before the end.
* Portaria 180/2022 [decreto] 7, 9: poultry aid 10 € per CN with its base period per kind; pig-sector eligibility
  (December 2021 declaration, at least 2 CN).

## Triaged
None.

## Modelling choices and readings
* Day periods use `Date.toDays`. "até N dias após X" = `t ≤ X + N`; "até N dias antes de X" = `t + N ≤ X`.
  Business-day counts ("dias úteis") are inputs.
* Month periods (SVAT 24 months) add months keeping the day, clipped to the last day of the month; the seal is
  valid through the corresponding day (a reading of "contados a partir da data de atribuição").
* Portaria 272-A/2017 art. 7: quantities in the n.º 3 formula are kept in milli-assistants, before
  the rounding of art. 9 n.º 1 («são arredondados por excesso»), which no definition applies. The
  1.º ciclo increment "conjunto adicional de 1 a 44" is a started set (ceiling). The n.º 4 c)
  "conjunto de X alunos" is read exactly (n/X). Artistic-school articulated/supletivo pupils count
  at 50 % (floor of the half). n.º 5 b) has two readings: (A) compare ii)/iii) with the previous
  subalínea at the same number of pupils (`raoSameN`), (B) compare with the value the previous
  subalínea gives at its upper threshold (`raoThreshold`). Under (A) the clause always fires, so ii)
  is never applied (`sameN_ii_never_applies`); (B) is therefore the sensible reading, and the module
  uses it in `aoSecondary`.
* Portaria 348/2017 art. 3 n.º 7: an oral negative answer is not a "resposta na forma escrita" and is not a missing
  answer either; read literally it does not open the charge-free switch (modelled, noted below).
* Portaria 233/2018 art. 8 n.º 5 "exclusivamente através do código de acesso" is read as governing only the access
  through sectoral authorities; authentication by the art. 3 means stays available ("sem prejuízo", n.º 1).
* Portaria 105/2018 art. 4 n.º 6/10: "proporcionalmente aos hectares, ou fração de hectare" = the fee times
  affected hectares (fractions rounded up) over total hectares (rounded up), capped at the fee.
* Portaria 298/2018 art. 6: tariffs in thousandths of a euro, TAT in milli-percent. The average increase of n.º 3
  is weighted with caller-given weights (the text names no weighting). Without justified reasons (n.º 7) only the
  two-decimal rounding a) is applied.
* Portaria 142-B/2021 art. 3: weights in parts per million, floor division (no rounding rule in the text);
  "diretamente proporcional" = linear from 0 to the full weight at the threshold. Art. 5 n.º 4 a) "devolução
  parcial ... proporcional" = support × shortfall below the 85 % target / the 85 % target; the three refunds are
  added and capped at the support transferred ("pela respetiva ordem").
* Portaria 151-B/2022 art. 4 n.º 1: the State pays 100 % of the maximum price fixed for comparticipação (literal).
* Portaria 180/2022: the annex I conversion to CN is an input (CN in thousandths); 10 € per CN = 1 cent per
  milli-CN.

## Findings
* Portaria 272-A/2017 art. 7 n.º 5 b): the safeguard against an «efeito depreciativo no número de
  assistentes operacionais» covers only «subalíneas ii) e iii) da alínea c)» of n.º 4, not iv) and
  v), although the ratio also falls where these begin, from 1320 to 1321 pupils and from 1560 to
  1561 (`rao_cliff_1321_threshold`, `rao_cliff_1321_sameN`, `rao_cliff_1561_threshold`,
  `aoSecondary_cliff_1321`). The theorems compare values before the rounding of art. 9 n.º 1: «Os
  cálculos resultantes da aplicação das fórmulas dos artigos anteriores são arredondados por
  excesso». After it the number of assistants does not always fall. In a school with no other
  factor, 1560 and 1561 pupils both give 19, and in reading (B) 1320 and 1321 both give 18. In
  reading (A) it falls from 20 to 18 at 1321 pupils, and with some factors it also falls in reading
  (B): with one of 25 %, from 23 to 22 at 1321 and from 24 to 23 at 1561. No theorem encodes the
  rounding. All these values depend on reading "conjunto de X alunos" as n/X, rounded up only in the
  result: if each started set counts, the fall disappears at 1561 pupils and, in reading (B), at
  1321, and stays only at 1321 in reading (A).
* Portaria 348/2017 art. 7 n.º 3 requires reporting answers not given «no prazo previsto no n.º 4 do
  artigo 3.º», but art. 3 n.º 4 sets no deadline. Only the reference is wrong: the deadline is the
  10 business days of n.º 5, which art. 3 n.º 7 calls «prazo fixado no n.º 5». No theorem (pure
  cross-reference); `responseLate` encodes the n.º 5 deadline. The wording of art. 3 before Portaria
  6/2021 is not in the DB.

## Notes (not findings)
* Portaria 293/2017 art. 6 n.º 3 is printed "3 - 3 -" in the DB (artefact). Portaria 231/2019 art. 11 shows two
  paragraphs numbered 1 (old and new wording, DB artefact); the formalized rules (n.º 3–6) are unaffected.
* Portaria 272-A/2017 art. 7 n.º 2: the base set is 15–30 pupils but each further set is 1–44, so a school with
  31 pupils gets 2 assistants and one with 74 also 2. Art. 10 (2017/2018 only) gives ceil(n/30), at least 1.
* Portaria 142-B/2021 art. 3: the seven weights sum to at most 100 %, so the base never exceeds 50 € per
  practitioner and the 15 % uplift is fully absorbed by the 50 € cap when the factor is 100 % (`uplift_void_at_full`);
  the 300 € floor of n.º 5 is not subject to the cap and exceeds it for clubs with fewer than 6 practitioners
  (`floor_exceeds_cap`). Art. 5 n.º 4: the three refunds added without a cap could exceed the support
  (`uncapped_refunds_exceed_support`).
* Portaria 105/2018 art. 4 n.º 12: the four rola-comum days of 2020 are all Sundays (`rola_days_are_sundays`),
  which explains n.º 13 (tourist zones without Sunday as supplementary day).
* Portaria 298/2018 art. 6 n.º 6: the two sequential roundings equal one direct round-half-up to 5 cents
  (`two_step_rounding_eq_direct`); rounding can push a tariff above 1,5 × TAT, hence the exception in n.º 4.

## Left out
Portaria 233/2018 art. 8 n.º 4 and art. 15 n.º 3 (protocol content); Portaria 298/2018 art. 4
n.º 3-4 (optional products), art. 7 n.º 4 (harmonisation); Portaria 142-B/2021 art. 5 n.º 5-6
(publicity), art. 7 n.º 2 (documents); Portaria 151-B/2022 art. 4 n.º 3-4, art. 7 n.º 1 (procedure);
Portaria 4/2019 art. 3 n.º 3 (consultation).
-/

namespace Law.Acts.Varios.P1987

open Law

/-! ## Helpers -/

/-- Add `k` months to a date, clipping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  let y := i / 12
  let m := i % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Ceiling division on naturals. -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-! ## Portaria 293/2017 art. 6 — SVAT validity -/

/-- Source: Portaria 293/2017 [corpo] art. 6 n.º 1 (vigor 2017-10-03). Last day of validity: 24 months after attribution. -/
def svatExpiry (attributed : Date) : Date := addMonths attributed 24

/-- Source: Portaria 293/2017 [corpo] art. 6 n.º 1 (vigor 2017-10-03). The seal is valid on day `t`. -/
def svatValid (attributed t : Date) : Bool :=
  decide (attributed ≤ t) && decide (t ≤ svatExpiry attributed)

/-- Source: Portaria 293/2017 [corpo] art. 6 n.º 2 (vigor 2017-10-03). Renewal only on the producer's own
request submitted on the Portal das Finanças (the AT may first demand new tests, n.º 3). -/
def svatRenewalAdmissible (requestedByProducer viaPortalFinancas : Bool) : Bool :=
  requestedByProducer && viaPortalFinancas

/-- Source: Portaria 293/2017 [corpo] art. 6 n.º 4 (vigor 2017-10-03). Duty to notify the AT of an IP transfer or cessation. -/
def svatMustNotifyAT (transfersIP ceasesActivity : Bool) : Bool := transfersIP || ceasesActivity

/-- Source: Portaria 293/2017 [corpo] art. 6 n.º 5 (vigor 2017-10-03). An acquirer of the IP holds a seal only
after its own application under arts. 2 and 3 (the seal does not pass with the rights). -/
def svatAcquirerHoldsSeal (ownApplicationGranted : Bool) : Bool := ownApplicationGranted

/-- A seal attributed on 29 February runs to the last day of February two years later. -/
theorem svat_leap_day : svatExpiry ⟨2024, 2, 29⟩ = ⟨2026, 2, 28⟩ := by decide

/-! ## Portaria 272-A/2017 art. 7 and 10 — assistentes operacionais -/

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 1 (vigor 2021-03-31). Pre-school: one per regularly constituted group. -/
def aoPreschool (groups : Nat) : Nat := groups

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 2 (vigor 2021-03-31). 1.º ciclo base: none under 15 pupils
(they count at the school seat, n.º 7), one for 15 to 30, plus one per additional started set of 1 to 44 (a). -/
def aoFirstCycleBase (pupils : Nat) : Nat :=
  if pupils < 15 then 0 else if pupils ≤ 30 then 1 else 1 + ceilDiv (pupils - 30) 44

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 2 b) c) d) e n.º 4 h) i) (vigor 2021-03-31). A special unit
(ensino estruturado / apoio especializado) adds two, plus one per additional room. -/
def unitExtra (rooms : Nat) : Nat := if rooms = 0 then 0 else 2 + (rooms - 1)

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 2 (vigor 2021-03-31). 1.º ciclo total. -/
def aoFirstCycle (pupils ueeRooms uaeRooms : Nat) : Nat :=
  aoFirstCycleBase pupils + unitExtra ueeRooms + unitExtra uaeRooms

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 4 c) (vigor 2021-03-31). RAO in milli-assistants, without
the n.º 5 b) protection. -/
def raoRaw (n : Nat) : Nat :=
  if n ≤ 630 then n * 1000 / 90
  else if n ≤ 1000 then n * 1000 / 100
  else if n ≤ 1320 then n * 1000 / 110
  else if n ≤ 1560 then n * 1000 / 120
  else n * 1000 / 130

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 4 c) e n.º 5 b) (vigor 2021-03-31). Reading (B): ii) and iii)
never give less than the previous subalínea at its upper threshold (630 pupils → 7, 1000 pupils → 10). -/
def raoThreshold (n : Nat) : Nat :=
  if n ≤ 630 then n * 1000 / 90
  else if n ≤ 1000 then max (n * 1000 / 100) (630 * 1000 / 90)
  else if n ≤ 1320 then max (n * 1000 / 110) (1000 * 1000 / 100)
  else if n ≤ 1560 then n * 1000 / 120
  else n * 1000 / 130

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 4 c) e n.º 5 b) (vigor 2021-03-31). Reading (A): ii) and iii)
compared with the previous subalínea at the same number of pupils. -/
def raoSameN (n : Nat) : Nat :=
  if n ≤ 630 then n * 1000 / 90
  else if n ≤ 1000 then max (n * 1000 / 100) (n * 1000 / 90)
  else if n ≤ 1320 then max (n * 1000 / 110) (n * 1000 / 100)
  else if n ≤ 1560 then n * 1000 / 120
  else n * 1000 / 130

/-- Under reading (A) subalínea ii) is never applied: the clause always replaces it by i). -/
theorem sameN_ii_never_applies (n : Nat) (h1 : 630 < n) (h2 : n ≤ 1000) :
    raoSameN n = n * 1000 / 90 := by
  unfold raoSameN
  rw [if_neg (by omega), if_pos h2]
  omega

/-- Finding (no safeguard for subalínea iv)): from 1320 to 1321 pupils the ratio, before rounding,
falls (reading B). -/
theorem rao_cliff_1321_threshold : raoThreshold 1321 < raoThreshold 1320 := by decide

/-- Finding (no safeguard for subalínea iv)): from 1320 to 1321 pupils the ratio, before rounding,
falls (reading A). -/
theorem rao_cliff_1321_sameN : raoSameN 1321 < raoSameN 1320 := by decide

/-- Finding (no safeguard for subalínea v)): from 1560 to 1561 pupils the ratio, before rounding,
falls; both readings agree there. -/
theorem rao_cliff_1561_threshold :
    raoThreshold 1561 < raoThreshold 1560 ∧ raoSameN 1561 < raoSameN 1560 := by decide

/-- Under reading (B) the protected range up to 1320 pupils is monotone. -/
theorem raoThreshold_mono_to_1320 (n : Nat) (h : n < 1320) : raoThreshold n ≤ raoThreshold (n + 1) := by
  unfold raoThreshold
  repeat' split
  all_goals omega

/-- Inputs of the 2.º/3.º ciclo and secondary formula (n.º 3–5, 8). Judgement-laden conditions are `Bool`s. -/
structure SecondarySchool where
  pupilsIntegrated : Nat
  /-- n.º 5 d): articulated and supletivo pupils of artistic schools, counted at 50 %. -/
  pupilsArticulated : Nat
  pavilions : Nat
  /-- n.º 4 d) i): ≥ 25 % of classes mainly in the afternoon, with no proven conditions for the normal regime. -/
  afternoonRegime : Bool
  /-- n.º 4 d) ii): also a night regime. -/
  nightRegime : Bool
  /-- n.º 4 e): building in blocks / mixed. -/
  blockBuilding : Bool
  /-- n.º 4 g): cleaning by a contracted external firm. -/
  externalCleaning : Bool
  /-- n.º 4 f): CP/CEF/PCA day classes above 25 % of the remaining offer. -/
  vocationalOver25 : Bool
  ueeRooms : Nat
  uaeRooms : Nat
  /-- n.º 5 d): functioning on Saturdays. -/
  saturday : Bool
  /-- n.º 5 e): number of reference-school responses (vision, bilingual). -/
  referenceResponses : Nat
  /-- n.º 5 f): Physical Education facilities outside the school (2.º/3.º ciclo). -/
  externalPE : Bool
  /-- n.º 8: TEIP school seat. -/
  teipSeat : Bool

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 4 d) e) f) g) (vigor 2021-03-31). The factor
(1 + RF + T + L + CP_CEF) in milli-percent (100 % = 100000). -/
def weightFactor (s : SecondarySchool) : Nat :=
  100000 + (if s.afternoonRegime then 25000 else 0) + (if s.nightRegime then 17500 else 0)
    + (if s.blockBuilding then 25000 else 0) + (if s.vocationalOver25 then 15000 else 0)
    - (if s.externalCleaning then 25000 else 0)

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 3, 4, 5 d) e) f) e 8 (vigor 2021-03-31).
N = (AG + Pav + RAO) × factor + UEE + UAE, plus the n.º 5 and n.º 8 additions, in milli-assistants
(RAO under reading B), before the rounding up of art. 9 n.º 1. Kitchen and farm staff are not
counted (n.º 5 a), c)): they are not inputs. -/
def aoSecondary (s : SecondarySchool) : Nat :=
  let pupils := s.pupilsIntegrated + s.pupilsArticulated / 2
  let core := 6000 + 2000 * s.pavilions + raoThreshold pupils
  core * weightFactor s / 100000
    + 1000 * (unitExtra s.ueeRooms + unitExtra s.uaeRooms + (if s.saturday then 1 else 0)
      + s.referenceResponses + (if s.externalPE then 1 else 0) + (if s.teipSeat then 2 else 0))

/-- A plain school with `n` pupils and no other factor. -/
def plainSchool (n : Nat) : SecondarySchool :=
  ⟨n, 0, 0, false, false, false, false, false, 0, 0, false, 0, false, false⟩

/-- Finding (no safeguard for subalínea iv)): before rounding, the whole formula gives less for 1321
pupils than for 1320. Rounded up by art. 9 n.º 1, both give 18 assistants in this school. -/
theorem aoSecondary_cliff_1321 : aoSecondary (plainSchool 1321) < aoSecondary (plainSchool 1320) := by decide

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 6 (vigor 2021-03-31). An encarregado operacional may coordinate
where at least 10 assistants of the sector must be coordinated. -/
def encarregadoAllowed (assistantsToCoordinate : Nat) : Bool := 10 ≤ assistantsToCoordinate

/-- Source: Portaria 272-A/2017 [corpo] art. 7 n.º 9 (vigor 2021-03-31). Residences: five per residence plus one per
thirty residents, in milli-assistants (exact). -/
def aoResidence (residents : Nat) : Nat := 5000 + residents * 1000 / 30

/-- Source: Portaria 272-A/2017 [corpo] art. 10 (vigor 1900-01-01). Pre-school in 2017/2018 only: one up to 30
children, plus one per additional set of 1 to 30. -/
def aoPreschool2017 (children : Nat) : Nat :=
  if children ≤ 30 then 1 else 1 + ceilDiv (children - 30) 30

/-- Source: Portaria 272-A/2017 [corpo] art. 10 (vigor 1900-01-01). The transitional formula applies only in
the school year starting in 2017; otherwise art. 7 n.º 1 applies. -/
def aoPreschoolFor (schoolYearStart children groups : Nat) : Nat :=
  if schoolYearStart = 2017 then aoPreschool2017 children else aoPreschool groups

/-- Art. 10 is ceil(children / 30), at least one. -/
theorem preschool2017_eq_ceil (c : Nat) : aoPreschool2017 c = max 1 (ceilDiv c 30) := by
  unfold aoPreschool2017 ceilDiv
  split <;> omega

/-! ## Portaria 348/2017 art. 2, 3, 7 — regulated-equivalent electricity prices -/

/-- Source: Portaria 348/2017 [corpo] art. 2 a) (vigor 1900-01-01). Baixa tensão normal: ≤ 1 kV between phases
and contracted power ≤ 41,4 kVA. -/
def isBTN (voltsV powerVA : Nat) : Bool := voltsV ≤ 1000 && powerVA ≤ 41400

/-- Source: Portaria 348/2017 [corpo] art. 3 n.º 1 (vigor 2021-01-07). Last day to exercise the option. -/
def optionDeadline : Date := ⟨2025, 12, 31⟩

/-- Source: Portaria 348/2017 [corpo] art. 3 n.º 1 e 2 (vigor 2021-01-07). A final client (art. 2 b): buys for own
consumption) may opt for an installation it holds connected in BTN, until 2025-12-31. -/
def mayExerciseOption (ownConsumption : Bool) (voltsV powerVA : Nat) (t : Date) : Bool :=
  ownConsumption && isBTN voltsV powerVA && decide (t ≤ optionDeadline)

/-- Answers of the supplier to the request (art. 3 n.º 5–6). -/
inductive Answer
  | accepted
  | refusedWritten
  | refusedOral
  | none
  deriving DecidableEq, Repr

/-- Source: Portaria 348/2017 [corpo] art. 3 n.º 5 (vigor 2021-01-07). No answer within 10 business days. -/
def responseLate (a : Answer) (businessDaysElapsed : Nat) : Bool :=
  a == .none && 10 < businessDaysElapsed

/-- Source: Portaria 348/2017 [corpo] art. 3 n.º 6 e 7 (vigor 2021-01-07). Right to terminate and contract with
the CUR free of charges (other than metered consumption): written refusal, public statement of no offer, or no
answer within the 10 business days. -/
def freeSwitchToCUR (publiclyNoOffer : Bool) (a : Answer) (businessDaysElapsed : Nat) : Bool :=
  publiclyNoOffer || a == .refusedWritten || responseLate a businessDaysElapsed

/-- Source: Portaria 348/2017 [corpo] art. 3 n.º 9 (vigor 2021-01-07). For a new contract by an eligible client,
direct contracting with the CUR requires that no other supplier offers the regime. -/
def directCURContract (eligible noOtherSupplierOffers : Bool) : Bool :=
  !eligible || noOtherSupplierOffers

/-- Read literally, an oral refusal within the deadline opens no charge-free switch. -/
theorem oral_refusal_no_switch (d : Nat) : freeSwitchToCUR false .refusedOral d = false := by
  simp [freeSwitchToCUR, responseLate]

/-- Source: Portaria 348/2017 [corpo] art. 7 n.º 2 e 3 (vigor 1900-01-01). Semiannual report to ERSE due 45 days
after the end of the semester (`second = true`: July–December). -/
def ersReportDeadline (year : Nat) (second : Bool) : Date :=
  (if second then (⟨year, 12, 31⟩ : Date) else ⟨year, 6, 30⟩).addDays 45

/-- The deadlines are 14 August and 14 February of the following year (2018–2030). -/
theorem ers_deadlines :
    (List.range 13).all (fun i => ersReportDeadline (2018 + i) false == ⟨2018 + i, 8, 14⟩
      && ersReportDeadline (2018 + i) true == ⟨2019 + i, 2, 14⟩) = true := by decide +kernel

/-! ## Portaria 233/2018 art. 8, 14, 15 — RCBE -/

/-- Situation of an obliged entity for the idoneidade check (art. 8 n.º 3). -/
structure EntityRecord where
  misusedPurpose : Bool
  /-- Final conviction of the entity or its administrators, managers or directors, in Portugal or abroad. -/
  finalConviction : Bool
  intentionalCrime : Bool
  maxPenaltyMonths : Nat
  /-- "designadamente": other unfitness grounds judged by the sectoral authority. -/
  otherUnfitness : Bool

/-- Source: Portaria 233/2018 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Idoneidade: none of the listed grounds
(misuse of purpose; final conviction for an intentional crime punishable with more than three years) nor another. -/
def idoneous (e : EntityRecord) : Bool :=
  !e.misusedPurpose && !(e.finalConviction && e.intentionalCrime && 36 < e.maxPenaltyMonths) && !e.otherUnfitness

/-- Access routes to the RCBE for obliged entities (art. 8). -/
inductive AccessRoute
  | authentication
  | sectoralSystem
  | sectoralCertificate
  | accessCode
  deriving DecidableEq, Repr

/-- Source: Portaria 233/2018 [corpo] art. 8 n.º 1, 2, 4 e 5 (vigor 1900-01-01). Routes through a sectoral
authority need a protocol with the IRN (n.º 4) plus a secure system (n.º 1 a) or listing after a verified
idoneidade (n.º 1 b), 2); before a protocol, access through authorities is only by the access code (n.º 5). -/
def routeAvailable (protocol secureSystem idoneousListed : Bool) : AccessRoute → Bool
  | .authentication => true
  | .accessCode => true
  | .sectoralSystem => protocol && secureSystem
  | .sectoralCertificate => protocol && idoneousListed

/-- Source: Portaria 233/2018 [corpo] art. 18 (vigor 1900-01-01). Entry into force. -/
def rcbeEntryIntoForce : Date := ⟨2018, 10, 1⟩

/-- Source: Portaria 233/2018 [corpo] art. 14 n.º 1 e 2 (vigor 2018-10-01). Latest date for the communications:
a) on the FCPC registration date; b) entities already in the databases on entry into force: 30 days after it;
other entities: daily (by the day after their entry in the database). -/
def art14Deadline (alineaA : Bool) (inDatabase : Date) : Date :=
  if alineaA then inDatabase
  else if inDatabase ≤ rcbeEntryIntoForce then rcbeEntryIntoForce.addDays 30
  else inDatabase.addDays 1

/-- Source: Portaria 233/2018 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Communications of art. 22 n.º 2 c): 30 days
after entry into force. -/
def art15CommDeadline : Date := rcbeEntryIntoForce.addDays 30

/-- Source: Portaria 233/2018 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Sectoral lists: 60 days after the end of
the n.º 1 period. -/
def art15ListsDeadline : Date := art15CommDeadline.addDays 60

theorem rcbe_deadlines :
    art14Deadline false ⟨2018, 5, 1⟩ = ⟨2018, 10, 31⟩ ∧ art15CommDeadline = ⟨2018, 10, 31⟩ ∧
      art15ListsDeadline = ⟨2018, 12, 30⟩ := by decide +kernel

/-! ## Portaria 105/2018 art. 4 — hunting, transitional rules -/

/-- Source: Portaria 105/2018 [decreto] art. 4 n.º 1 (vigor 2020-06-01). Sedentary species banned in 2018-2019. -/
def sedentarySpecies : List String :=
  ["coelho-bravo", "lebre", "raposa", "saca-rabos", "perdiz-vermelha", "faisão", "pombo-da-rocha",
   "pega-rabuda", "gralha-preta"]

/-- Source: Portaria 105/2018 [decreto] art. 4 n.º 1 (vigor 2020-06-01). The eleven concelhos. -/
def banConcelhos2018 : List String :=
  ["Arganil", "Castanheira de Pera", "Figueiró dos Vinhos", "Mação", "Marinha Grande", "Mira",
   "Oliveira do Hospital", "Pampilhosa da Serra", "Pedrógão Grande", "Santa Comba Dão", "Vouzela"]

/-- Source: Portaria 105/2018 [decreto] art. 4 n.º 1 (vigor 2020-06-01). Ban, ordered or not, in season 2018-2019
(`season` = starting year). -/
def sedentaryBanned (season : Nat) (species concelho : String) : Bool :=
  season == 2018 && sedentarySpecies.contains species && banConcelhos2018.contains concelho

/-- Hunting zone kinds relevant to the exemptions. -/
inductive ZoneKind
  | associativa
  | turistica
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 105/2018 [decreto] art. 4 n.º 2 (vigor 2020-06-01). Full 2019 fee exemption for associative and
tourist zones with more than 50 % of their land in the n.º 1 concelhos (share in per mille). -/
def fullExemption2019 (year : Nat) (k : ZoneKind) (sharePerMille : Nat) : Bool :=
  year == 2019 && k != .other && 500 < sharePerMille

/-- Source: Portaria 105/2018 [decreto] art. 4 n.º 4 e 9 (vigor 2020-06-01). Ban inside the fire perimeter
(Monchique/Odemira/Portimão/Silves for 2018/2019; Mação/Sertã/Vila de Rei for 2019/2020) or within 250 m of it,
except javali by espera on ordered land. `distanceM = 0` means inside. -/
def fireAreaBanned (season : Nat) (inArea2018 inArea2019 : Bool) (distanceM : Nat)
    (javaliEspera orderedLand : Bool) : Bool :=
  ((season == 2018 && inArea2018) || (season == 2019 && inArea2019)) && distanceM ≤ 250
    && !(javaliEspera && orderedLand)

/-- Source: Portaria 105/2018 [decreto] art. 4 n.º 6, 7, 10 e 11 (vigor 2020-06-01). Area-proportional exemption
(2019 for the 2018 fire, 2020 for the 2019 fire), fractions of a hectare counted as a hectare (areas in m²,
taken on 1 January of the year). -/
def proportionalExemption (k : ZoneKind) (fee : Nat) (affectedM2 totalM2 : Nat) : Nat :=
  if k == .other || totalM2 = 0 then 0
  else min fee (fee * ceilDiv affectedM2 10000 / ceilDiv totalM2 10000)

/-- Source: Portaria 105/2018 [decreto] art. 4 n.º 8 e 12 (vigor 2020-06-01). Rola-comum: in 2019-2020 only until
13:00; in 2020-2021 only on 23 and 30 August and 6 and 13 September 2020 until 13:00 (`minute` of day). -/
def rolaAllowed (season : Nat) (d : Date) (minute : Nat) : Bool :=
  if season == 2019 then minute ≤ 780
  else if season == 2020 then
    [(⟨2020, 8, 23⟩ : Date), ⟨2020, 8, 30⟩, ⟨2020, 9, 6⟩, ⟨2020, 9, 13⟩].contains d && minute ≤ 780
  else true

/-- The four 2020 days are Sundays. -/
theorem rola_days_are_sundays :
    [(⟨2020, 8, 23⟩ : Date), ⟨2020, 8, 30⟩, ⟨2020, 9, 6⟩, ⟨2020, 9, 13⟩].all (fun d => d.weekday == 6) = true := by
  decide

/-! ## Portaria 298/2018 art. 4, 6, 7 — public transport tariffs -/

/-- Source: Portaria 298/2018 [corpo] art. 4 n.º 1 e 2 (vigor 2018-11-20). Minimum offer: occasional tickets (one trip
or a period) and monthly / 30-consecutive-day tickets with unlimited trips. -/
def minimumTicketOffer (occasional monthlyUnlimited : Bool) : Bool := occasional && monthlyUnlimited

/-- Source: Portaria 298/2018 [corpo] art. 6 n.º 2 (vigor 2018-11-20). Maximum TAT for year n: average IPC
(excluding housing) variation Oct n-2 – Sep n-1, or 0 if negative (milli-percent). -/
def tatCap (ipcVar : Int) : Int := max 0 ipcVar

/-- Source: Portaria 298/2018 [corpo] art. 6 n.º 2 (vigor 2018-11-20). TAT set by an authority within the cap. -/
def tatAdmissible (tat ipcVar : Int) : Bool := decide (tat ≤ tatCap ipcVar)

/-- Source: Portaria 298/2018 [corpo] art. 6 n.º 4 e 5 (vigor 2018-11-20). Per-tariff increase on the unrounded
tariff (thousandths of a euro) at most 1,5 × TAT. -/
def tariffIncreaseOk (tat oldMills newMills : Int) : Bool :=
  decide (newMills * 200000 ≤ oldMills * (200000 + 3 * tat))

/-- Source: Portaria 298/2018 [corpo] art. 6 n.º 3 (vigor 2018-11-20). Weighted average increase at most TAT;
items are (weight, old, new). -/
def averageIncreaseOk (tat : Int) (items : List (Int × Int × Int)) : Bool :=
  decide ((items.map (fun x => x.1 * x.2.2)).foldl (· + ·) 0 * 100000
    ≤ (items.map (fun x => x.1 * x.2.1)).foldl (· + ·) 0 * (100000 + tat))

/-- Source: Portaria 298/2018 [corpo] art. 6 n.º 6 a) (vigor 2018-11-20). Round half up to cents. -/
def roundToCents (mills : Nat) : Nat := (mills + 5) / 10

/-- Source: Portaria 298/2018 [corpo] art. 6 n.º 6 b) (vigor 2018-11-20). Nearest 5 cents. -/
def roundTo5Cents (cents : Nat) : Nat := (cents + 2) / 5 * 5

/-- Source: Portaria 298/2018 [corpo] art. 6 n.º 6 e 7 (vigor 2018-11-20). Public price in cents: both roundings
when technically justified, otherwise only the two-decimal one. -/
def publicPrice (mills : Nat) (roundingJustified : Bool) : Nat :=
  if roundingJustified then roundTo5Cents (roundToCents mills) else roundToCents mills

/-- The sequential rounding equals one direct round-half-up to 5 cents (50 thousandths). -/
theorem two_step_rounding_eq_direct (m : Nat) : roundTo5Cents (roundToCents m) * 10 = (m + 25) / 50 * 50 := by
  unfold roundTo5Cents roundToCents
  omega

/-- With TAT = 0 no tariff may rise. -/
theorem zero_tat_freezes (o n : Int) : tariffIncreaseOk 0 o n = true ↔ n ≤ o := by
  simp only [tariffIncreaseOk, decide_eq_true_eq]
  omega

/-- Rounding can exceed 1,5 × TAT (TAT 1 %: 1,025 € → max 1,040375 €, sold at 1,05 €), hence the n.º 4 exception. -/
theorem rounding_exceeds_cap :
    tariffIncreaseOk 1000 1025 1040 = true ∧ tariffIncreaseOk 1000 1025 (publicPrice 1040 true * 10) = false := by
  decide

/-- Source: Portaria 298/2018 [corpo] art. 7 n.º 1, 2, 3 e 5 (vigor 2018-11-20). Yearly calendar for year `y`:
AMT cap by 30 Oct, authorities' TAT by 15 Nov, operators' tariffs by 1 Dec, verification by 15 Dec. -/
def tariffCalendar (y : Nat) : List Date := [⟨y, 10, 30⟩, ⟨y, 11, 15⟩, ⟨y, 12, 1⟩, ⟨y, 12, 15⟩]

/-- Source: Portaria 298/2018 [corpo] art. 7 n.º 8 e 9 (vigor 2018-11-20). Tariffs enter into force on 1 January
(save a reasoned decision); operators publish them at least 10 days before. -/
def publicityInTime (published : Date) (entry : Date) : Bool := published.toDays + 10 ≤ entry.toDays

/-- With entry on 1 January the last publication day is 22 December, after the 15 December verification. -/
theorem publicity_last_day :
    (List.range 12).all (fun i => publicityInTime ⟨2019 + i, 12, 22⟩ ⟨2020 + i, 1, 1⟩
      && !publicityInTime ⟨2019 + i, 12, 23⟩ ⟨2020 + i, 1, 1⟩) = true := by decide

/-- Outcome of the authority's conformity check (art. 7 n.º 5, 6, 10). -/
inductive Verification
  | conform
  | nonconformNotified
  | noVerification
  deriving DecidableEq, Repr

/-- Source: Portaria 298/2018 [corpo] art. 7 n.º 5, 6 e 10 (vigor 2018-11-20). The operator may apply the new
tariffs on 1 January if found conform, if corrected after a notification, or (no verification or notification in
time) if computed under the portaria. -/
def mayApplyNewTariffs (v : Verification) (corrected computedPerPortaria : Bool) : Bool :=
  match v with
  | .conform => true
  | .nonconformNotified => corrected
  | .noVerification => computedPerPortaria

/-! ## Portaria 231/2019 art. 11 — CAT evaluation -/

/-- Source: Portaria 231/2019 [decreto] art. 11 n.º 3 (vigor 2022-03-31). Grades in tenths of a valor, 0 to 20. -/
def validGrade (g : Nat) : Bool := g ≤ 200

/-- Source: Portaria 231/2019 [decreto] art. 11 n.º 5 e 6 (vigor 2022-03-31). Approved iff the simple mean of the
percurso grades is at least 10 valores. -/
def catApproved (grades : List Nat) : Bool :=
  !grades.isEmpty && 100 * grades.length ≤ grades.foldl (· + ·) 0

/-- Source: Portaria 231/2019 [decreto] art. 11 n.º 4 (vigor 2022-03-31). Repetition of a percurso graded below 10,
once only, requested within 10 days of knowing the grade. -/
def mayRequestRepeat (grade : Nat) (alreadyRepeated : Bool) (daysSinceKnowledge : Nat) : Bool :=
  grade < 100 && !alreadyRepeated && daysSinceKnowledge ≤ 10

/-- A failed percurso is compensated by the mean: 8 and 12 valores approve. -/
theorem compensation : catApproved [80, 120] = true ∧ mayRequestRepeat 80 false 0 = true := by decide

/-! ## Portaria 4/2019 art. 3 — raia curva -/

/-- Source: Portaria 4/2019 [corpo] art. 3 n.º 2 (vigor 2024-01-16). Criteria despacho published by 14 January. -/
def criteriaInTime (published : Date) : Bool := decide (published ≤ ⟨published.y, 1, 14⟩)

/-- Source: Portaria 4/2019 [corpo] art. 3 n.º 4 (vigor 2024-01-16). Attribution procedure concluded by 15 February. -/
def procedureInTime (concluded : Date) : Bool := decide (concluded ≤ ⟨concluded.y, 2, 15⟩)

/-- Source: Portaria 4/2019 [corpo] art. 3 n.º 1, 5 e 6 (vigor 2024-01-16). Landing allowed: with an averbada
authorisation, within the daily cap the despacho may set; without it, one specimen per trip unless the despacho
sets another number. -/
def mayLandRaia (authorised : Bool) (dailyCap : Option Nat) (landedToday : Nat)
    (unauthorisedCap : Option Nat) (landedThisTrip : Nat) : Bool :=
  if authorised then
    match dailyCap with
    | some c => landedToday ≤ c
    | none => true
  else landedThisTrip ≤ unauthorisedCap.getD 1

/-! ## Portaria 142-B/2021 art. 3, 4, 5, 7 — REATIVAR DESPORTO -/

/-- Club data for the modulation factor (art. 3 n.º 2); seasons 2018/2019 and 2020/2021 (or 2021). -/
structure ClubData where
  practitioners1819 : Nat
  practitioners2021 : Nat
  youth1819 : Nat
  competing1819 : Nat
  qualifiedCoaches1819 : Nat
  adapted1819 : Nat
  female1819 : Nat
  /-- Average risk weight of the club's modalities, in ppm (0, 50000 or 100000 per modality). -/
  riskAvgPpm : Nat


/-- A weight that is `full` at or above the threshold and linear below it (`num / den` against 1). -/
def propWeight (full num den : Nat) : Nat := if den ≤ num then full else full * num / den

theorem propWeight_le (full num den : Nat) : propWeight full num den ≤ full := by
  unfold propWeight
  split
  · exact Nat.le_refl _
  · rename_i h
    exact Nat.div_le_of_le_mul (by
      rw [Nat.mul_comm den full]
      exact Nat.mul_le_mul_left full (by omega))

/-- Source: Portaria 142-B/2021 [corpo] art. 3 n.º 2 a) (vigor 2021-11-25). Drop of practitioners ≥ 80 %: 30 %. -/
def weightDrop (c : ClubData) : Nat :=
  propWeight 300000 (100 * (c.practitioners1819 - c.practitioners2021)) (80 * c.practitioners1819)

/-- Source: Portaria 142-B/2021 [corpo] art. 3 n.º 2 b) (vigor 2021-11-25). ≥ 75 % up to juniores: 20 %. -/
def weightYouth (c : ClubData) : Nat := propWeight 200000 (100 * c.youth1819) (75 * c.practitioners1819)

/-- Source: Portaria 142-B/2021 [corpo] art. 3 n.º 2 c) (vigor 2021-11-25). ≥ 80 % in regular competitions: 10 %. -/
def weightCompeting (c : ClubData) : Nat := propWeight 100000 (100 * c.competing1819) (80 * c.practitioners1819)

/-- Source: Portaria 142-B/2021 [corpo] art. 3 n.º 2 d) (vigor 2021-11-25). ≥ 1 qualified coach per 30: 10 %. -/
def weightCoaches (c : ClubData) : Nat := propWeight 100000 (30 * c.qualifiedCoaches1819) c.practitioners1819

/-- Source: Portaria 142-B/2021 [corpo] art. 3 n.º 2 e) (vigor 2021-11-25). Adapted sport: 0 → 0 %, 1–9 → 5 %, ≥ 10 → 10 %. -/
def weightAdapted (c : ClubData) : Nat :=
  if c.adapted1819 = 0 then 0 else if c.adapted1819 ≤ 9 then 50000 else 100000

/-- Source: Portaria 142-B/2021 [corpo] art. 3 n.º 2 f) (vigor 2021-11-25). ≥ 50 % female practitioners: 10 %. -/
def weightFemale (c : ClubData) : Nat := propWeight 100000 (2 * c.female1819) c.practitioners1819

/-- Source: Portaria 142-B/2021 [corpo] art. 3 n.º 2 g) (vigor 2021-11-25). Average SARS-CoV-2 risk weight (0/5/10 %). -/
def weightRisk (c : ClubData) : Nat := min c.riskAvgPpm 100000

/-- Source: Portaria 142-B/2021 [corpo] art. 3 n.º 2 (vigor 2021-11-25). Modulation factor (ppm): sum of the
seven weights. -/
def modulationFactor (c : ClubData) : Nat :=
  if c.practitioners1819 = 0 then 0 else
  weightDrop c + weightYouth c + weightCompeting c + weightCoaches c + weightAdapted c + weightFemale c
    + weightRisk c

/-- Source: Portaria 142-B/2021 [corpo] art. 3 n.º 1 (vigor 2021-11-25). Base support in cents: 50 € per 2018/2019
federated practitioner times the factor. -/
def baseSupport (c : ClubData) : Nat := 5000 * c.practitioners1819 * modulationFactor c / 1000000

/-- Source: Portaria 142-B/2021 [corpo] art. 3 n.º 3, 4 e 5 (vigor 2021-11-25). +15 % for low-density territories,
not beyond 50 € per practitioner; final support at least 300 €. -/
def finalSupport (c : ClubData) (lowDensity : Bool) : Nat :=
  max (if lowDensity then max (baseSupport c) (min (baseSupport c * 115 / 100) (5000 * c.practitioners1819))
       else baseSupport c) 30000

/-- The seven weights add up to at most 100 %. -/
theorem factor_le_full (c : ClubData) : modulationFactor c ≤ 1000000 := by
  have h1 := propWeight_le 300000 (100 * (c.practitioners1819 - c.practitioners2021)) (80 * c.practitioners1819)
  have h2 := propWeight_le 200000 (100 * c.youth1819) (75 * c.practitioners1819)
  have h3 := propWeight_le 100000 (100 * c.competing1819) (80 * c.practitioners1819)
  have h4 := propWeight_le 100000 (30 * c.qualifiedCoaches1819) c.practitioners1819
  have h6 := propWeight_le 100000 (2 * c.female1819) c.practitioners1819
  have h5 : weightAdapted c ≤ 100000 := by unfold weightAdapted; split <;> (try split) <;> omega
  have h7 : weightRisk c ≤ 100000 := Nat.min_le_right _ _
  unfold modulationFactor weightDrop weightYouth weightCompeting weightCoaches weightFemale
  split <;> omega

/-- Hence the base never exceeds 50 € per practitioner. -/
theorem base_le_cap (c : ClubData) : baseSupport c ≤ 5000 * c.practitioners1819 := by
  have h := factor_le_full c
  unfold baseSupport
  exact Nat.div_le_of_le_mul (by
    rw [Nat.mul_comm 1000000]
    exact Nat.mul_le_mul_left _ h)

/-- At a full factor the low-density uplift is entirely absorbed by the 50 € cap. -/
theorem uplift_void_at_full (c : ClubData) (h : modulationFactor c = 1000000) :
    finalSupport c true = finalSupport c false := by
  have hb : baseSupport c = 5000 * c.practitioners1819 := by
    unfold baseSupport; rw [h]; omega
  simp only [finalSupport, hb, if_true, Bool.false_eq_true, if_false]
  omega

/-- The 300 € floor is not capped: below 6 practitioners it exceeds 50 € per practitioner. -/
theorem floor_exceeds_cap (c : ClubData) (ld : Bool) (h : c.practitioners1819 < 6) :
    5000 * c.practitioners1819 < finalSupport c ld := by
  cases ld <;> simp only [finalSupport, Bool.false_eq_true, if_true, if_false] <;> omega

/-- Source: Portaria 142-B/2021 [corpo] art. 4 n.º 2 e 3 (vigor 1900-01-01). Data not confirmed by the federation
is not considered. -/
def consideredValue (declared : Nat) (confirmedByFederation : Bool) : Nat :=
  if confirmedByFederation then declared else 0

/-- Source: Portaria 142-B/2021 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Hearing: 10 business days from the
notice of the probable decision. -/
def hearingInTime (businessDaysElapsed : Nat) : Bool := businessDaysElapsed ≤ 10

/-- Execution data checked under art. 5 n.º 3. -/
structure Execution where
  declared1819 : Nat
  affiliatedNow : Nat
  coaches1819 : Nat
  coachesNow : Nat
  eligibleExpenses : Nat

/-- Source: Portaria 142-B/2021 [corpo] art. 5 n.º 3 a) e 4 a) (vigor 2021-11-25). Below 85 % of the 2018/19
athletes: partial refund proportional to the shortfall below the 85 % target. -/
def refundAffiliation (support : Nat) (e : Execution) : Nat :=
  if 85 * e.declared1819 ≤ 100 * e.affiliatedNow then 0
  else support * (85 * e.declared1819 - 100 * e.affiliatedNow) / (85 * e.declared1819)

/-- Source: Portaria 142-B/2021 [corpo] art. 5 n.º 3 b) e 4 b) (vigor 2021-11-25). Fewer coaches than in 2018/19: 10 %. -/
def refundCoaches (support : Nat) (e : Execution) : Nat :=
  if e.coaches1819 ≤ e.coachesNow then 0 else support / 10

/-- Source: Portaria 142-B/2021 [corpo] art. 5 n.º 3 c) e 4 c) (vigor 2021-11-25). Eligible expenses below the
support: refund of the unexecuted amount. -/
def refundExpenses (support : Nat) (e : Execution) : Nat := support - e.eligibleExpenses

/-- Source: Portaria 142-B/2021 [corpo] art. 5 n.º 4 (vigor 2021-11-25). The three refunds in order, never more
than the support transferred. -/
def refundTotal (support : Nat) (e : Execution) : Nat :=
  min support (refundAffiliation support e + refundCoaches support e + refundExpenses support e)

/-- Added without a cap, the three refunds can exceed the support (no athletes, fewer coaches, no expenses). -/
theorem uncapped_refunds_exceed_support :
    let e : Execution := ⟨100, 0, 5, 4, 0⟩
    refundAffiliation 100000 e + refundCoaches 100000 e + refundExpenses 100000 e > 100000 ∧
      refundTotal 100000 e = 100000 := by decide

/-- Source: Portaria 142-B/2021 [corpo] art. 7 n.º 1 (vigor 2021-11-25). Final report due by 2022-05-31. -/
def finalReportDeadline : Date := ⟨2022, 5, 31⟩

/-- Source: Portaria 142-B/2021 [corpo] art. 7 n.º 1 a) (vigor 2021-11-25). Eligible expenses: 2021-01-01 to 2021-12-31. -/
def eligibleExpenseDate (d : Date) : Bool := decide (⟨2021, 1, 1⟩ ≤ d) && decide (d ≤ (⟨2021, 12, 31⟩ : Date))

/-- Source: Portaria 142-B/2021 [corpo] art. 7 n.º 3 e 4 (vigor 2021-11-25). No report in time: the whole support
is refunded; otherwise the part whose execution is not shown. -/
def refundReport (support : Nat) (delivered : Option Date) (demonstrated : Nat) : Nat :=
  match delivered with
  | some d => if d ≤ finalReportDeadline then support - demonstrated else support
  | none => support

/-! ## Portaria 151-B/2022 art. 4, 7, 8 — rapid antigen tests -/

/-- Source: Portaria 151-B/2022 [corpo] art. 4 n.º 1 (vigor 1900-01-01). State share: 100 % of the maximum price. -/
def stateShare (maxPrice : Nat) : Nat := maxPrice * 100 / 100

/-- Source: Portaria 151-B/2022 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Tests in community pharmacies registered
in the SRER (ERS) and SINAVE and registered and qualified with INFARMED. -/
def pharmacyEligible (srer sinave infarmed : Bool) : Bool := srer && sinave && infarmed

/-- Source: Portaria 151-B/2022 [corpo] art. 8 (vigor 2022-09-01). In force from 2022-09-01 until the end date
(2022-09-30 unless extended). -/
def trAgEnd : Date := ⟨2022, 9, 30⟩

/-- Source: Portaria 151-B/2022 [corpo] art. 8 (vigor 2022-09-01). In force on `t` given the (possibly extended) end. -/
def trAgInForce (endDate t : Date) : Bool := decide ((⟨2022, 9, 1⟩ : Date) ≤ t) && decide (t ≤ endDate)

/-- Source: Portaria 151-B/2022 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Follow-up report at least 5 days before the
end of the vigência. -/
def trAgReportInTime (endDate sent : Date) : Bool := sent.toDays + 5 ≤ endDate.toDays

theorem trag_report_last_day :
    trAgReportInTime trAgEnd ⟨2022, 9, 25⟩ = true ∧ trAgReportInTime trAgEnd ⟨2022, 9, 26⟩ = false := by decide

/-! ## Portaria 180/2022 art. 7, 9 — poultry and pig aid -/

/-- Poultry kinds (art. 4). -/
inductive PoultryKind
  | meat
  | layer
  | breeder
  deriving DecidableEq, Repr

/-- Base of the count used for each kind (art. 7 n.º 2–4). -/
inductive CountBase
  | slaughteredQ1_2022
  | avidecFeb2022
  | salmonellaTables2021
  deriving DecidableEq, Repr

/-- Source: Portaria 180/2022 [decreto] art. 7 n.º 2, 3 e 4 (vigor 1900-01-01). Count base per kind. -/
def countBase : PoultryKind → CountBase
  | .meat => .slaughteredQ1_2022
  | .layer => .avidecFeb2022
  | .breeder => .salmonellaTables2021

/-- Source: Portaria 180/2022 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Flat aid of 10 € per CN (annex I
conversion is an input, in milli-CN); result in cents. -/
def poultryAid (milliCN : Nat) : Nat := milliCN * 1000 / 1000

/-- Source: Portaria 180/2022 [decreto] art. 9 (vigor 1900-01-01). Pig-sector eligibility: December 2021
declaration submitted to SNIRA and at least 2 CN of eligible animals in it. -/
def pigEligible (submittedDec2021 : Bool) (milliCN : Nat) : Bool := submittedDec2021 && 2000 ≤ milliCN

end Law.Acts.Varios.P1987
