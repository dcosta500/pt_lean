import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 2045 — Portarias 376/2023, 367/2023, 364/2023, 454-B/2023, 324-A/2023, 13/2024, 90/2024

## Articles formalized (text read from `data/dre.sqlite3`)
* `Portaria 376/2023 [corpo]` (fuel-price aid to agricultural cooperatives and producer organisations):
  art. 3 beneficiaries (`isBeneficiary376`, "mais de 50 %" strict); art. 4 eligibility
  (`eligible376`: diesel consumption in 2021 and/or 2022 with the credential for that year by
  2023-12-15, IB registration or registration within 10 days of entry into force, no aid under
  DL 79/2022 or Portaria 120-B/2023 chap. I); art. 5 amount 7 % of the 2021 and 7,7 % of the 2022
  diesel spend (`aid376`); art. 7 30-day application window (`applicationTimely376`).
* `Portaria 367/2023 [anexo]` art. 7 (annual periodic verification, valid one year, same tests and
  EMA as first verification: `periodicValid`, `periodicPasses`) and art. 10 (instruments in use may
  stay in use if in good state, within EMA and first verification requested within 180 days of
  entry into force: `mayRemainInUse367`).
* `Portaria 364/2023 [anexo]` (opacimeters) art. 7 (first verification triggers, dispensation of
  the periodic one that year, EMA ±2 % opacity: `firstVerifRequired364`, `periodicDueThisYear364`,
  `withinEMA364`) and art. 8 (periodic = first-verification tests and EMA: `periodicPasses364`).
* `Portaria 454-B/2023 [decreto]` (vineyard harvest insurance aid): art. 4 eligible area
  (`eligibleArea`); art. 7 covered risks with their numeric triggers (`Peril.qualifies`);
  art. 9 contract conditions (group ≥ 9 producers, 20 % franchise for catastrophe cover, pest-loss
  indemnity conditions, one supported insurance per parcel, expiry at the end of harvest);
  art. 10 expected production (3-year average or 5-year average without max and min; annex I cap)
  and the 20 % price-proof trigger; art. 11 aid ceilings 75/80/50 % and the 20 % catastrophe line;
  art. 13 decision in 45 business days, communication in 5 business days, ordering by date of the
  complete file; art. 16 payment target 30 September, payment in submission order within budget.
* `Portaria 324-A/2023 [anexo]` art. 2 (AIMA): caps of 26 services, 40 units (Lojas AIMA and AIMA
  Spot counted within them) and 5 multidisciplinary teams (`aimaStructureValid`).
* `Portaria 13/2024 [decreto]` art. 3: entry into force 30 days after publication (2024-01-22),
  applies to procedures started from then (`appliesTo13`).
* `Portaria 90/2024 [decreto]` (inpatient health units): art. 2 definition (> 24 h stay) and
  extension to clinics etc.; art. 7 n.º 2 minimum 5-year retention; art. 8 documents by entity type
  and 30-day staff-list deadline; art. 10 clinical director (physician; 30-day replacement;
  physician present throughout patients' stay); art. 11 nurse director (specialist; 30-day
  replacement); art. 15 dimensional requirements; art. 22 five-year adaptation period.

## Modelling choices
* Days are `Date.toDays` numbers; "no prazo de N dias a contar de X" excludes X (end = X + N).
  "Dias úteis" use `Law.Prazos.addC C.biz` for an arbitrary holiday calendar `C`.
* Entry into force "no dia seguinte ao da sua publicação": publication dates from the DB headers
  (376/2023: 2023-11-16; 367/2023: 2023-11-15; 90/2024: 2024-03-11), read in this session from
  `Portaria 376/2023 [corpo] art. 18`, `Portaria 367/2023 [decreto] art. 2`,
  `Portaria 90/2024 [decreto] art. 24`.
* Year periods ("um ano", "cinco anos") end on the corresponding calendar day
  (`Law.Prazos.addMonths`); validity is read as inclusive of that day.
* Percentages of production / loss in per mille; money in cents; rates in milli-percent
  (7 % = 7000); lengths in centimetres; opacity errors in tenths of a percentage point.
* Judgment calls (good state of conservation, "acidente climático adverso", attestation by the
  services, IVV recognition) are `Bool` inputs.
* Portaria 376/2023 art. 5 is read together with art. 4 a): each year's percentage is due only for
  a year whose consumption is recorded and whose credential was obtained by 2023-12-15.

## Theorems
* `aid376_le`: the aid never exceeds 7,7 % of the total 2021+2022 diesel spend.
* `ibDeadline376_value`, `firstVerifDeadline367_value`, `adaptDeadline90_value`,
  `entry13_value`, `entry13_alt`: the concrete deadlines.
* `cloudburst_threshold`, `tornado_wind_strict`, `pests_threshold_strict`: boundary behaviour of
  the art. 7 triggers.
* `group_min_nine`: a group contract with 8 producers is not valid.
* `aidCeiling_cat_gt`: catastrophe-only cover gets a higher ceiling (75/80 %) than any other cover;
  `aidCeiling_mixed`: adding any non-catastrophe or pest risk drops it to 50 %.
* `exact20_indemnifiable_not_catastrophe` (finding, below).
* `communication_by_50`: the decision (≤ 45 business days) plus communication (≤ 5 business days)
  always reach the insurer and policyholder within 50 business days of the complete file, for every
  holiday calendar.
* `paidTotal_le_budget`: payments in submission order never exceed the budget.
* `aima_lojas_bounded`: Lojas AIMA + AIMA Spot ≤ 40 − third-degree units.
* `corridor_bays_lt`, `corridor_order`: n.º 12 widths.

## Notes (not findings)
* Portaria 376/2023 art. 5 b) reads "(euro)7,7 %": the "(euro)" is a DB/drafting artefact; read as
  7,7 %. Art. 8 n.º 2 (rateio if applications exceed the € 2 500 000 of art. 6) is outside the batch
  and not encoded.
* Portaria 367/2023 art. 7 and 364/2023 art. 8 are textually identical; the EMA values of 367/2023
  are in its annex (not in this batch), so they are a parameter.
* Portaria 454-B/2023 art. 13 n.º 2 and art. 16 n.º 3 order by date; ties on the same date are not
  resolved by the text. Art. 16 "de acordo com a disponibilidade orçamental" is modelled as paying
  in order and stopping at the first request the remaining budget cannot cover (a "skip" reading is
  also possible). The 30 September date is "preferencialmente", so it is only a target flag.
* Portaria 13/2024 art. 3: 30 days after 2024-01-22 gives 2024-02-21 (start day excluded) or
  2024-02-20 (included); the DB's `vigor` 2024-02-01 for this article matches neither and is
  treated as a DB date artefact. Its art. 4 (now revoked) gave retroactive effects from 2023-10-29.
* Portaria 324-A/2023 art. 2 n.º 4 says the territorial units obey "os limites estabelecidos na
  alínea b)", read as counting within the 40-unit cap.
* Portaria 90/2024 art. 15 n.º 15 b) requires 0,60 m between "uma das camas" and the side wall:
  read literally, only one bed per room must meet it.

## Findings
* `exact20_indemnifiable_not_catastrophe` (depends on the reading): by Portaria 454-B/2023 art. 9
  n.º 4, under catastrophe-equivalent cover, «Não são indemnizáveis os prejuízos resultantes de
  sinistros cujo montante seja inferior a 20 % da produção segura». By art. 11 n.º 2 b), a loss
  «igual ou inferior a 20 % da produção de uvas esperada» is not catastrophe-equivalent, and the
  75 %/80 % ceiling of art. 11 n.º 1 a) i) / b) i) requires a policy that covers «exclusivamente»
  catastrophe-equivalent risks. If the «produção segura» and the «produção de uvas esperada» are
  the same quantity, and the cover of art. 9 n.º 4 is the one of art. 11 n.º 1 i), a loss of
  exactly 20 % is not excluded from the indemnity and yet is not catastrophe-equivalent. If the two
  measure different things, the insured production in the contract and the expected production in
  the support, the exact 20 % follow art. 11 n.º 2 b), which puts them among the phenomena not
  equated to natural catastrophes, and the defect disappears. No paragraph says which expressly.
  Art. 9 n.º 1 points to the same quantity: the contract is «sobre a produção de uvas efetivamente
  esperada», and art. 11 n.º 2 a) calculates the expected production by art. 10 n.º 3, the rule for
  the insured capital. Art. 9 n.º 4 only excludes: that a loss of exactly 20 % is indemnified is
  inferred a contrario.

## Left out
Purely documentary lists (Portaria 90/2024 art. 7 n.ºs 1 and 3; art. 8 d)–h)), the competences of
art. 10 n.º 6 and art. 11 n.º 3 other than the physician-presence rule, the qualitative definitions
of the art. 7 perils of Portaria 454-B/2023, the internal departments of AIMA.
-/

namespace Law.Acts.Varios.P2045

open Law Law.Prazos

/-! ## Portaria 376/2023 — fuel aid to agricultural cooperatives -/

/-- Applicant profile for Portaria 376/2023 chap. II. -/
structure Applicant376 where
  agriCooperative : Bool          -- cooperativa agrícola or multissectorial agrícola
  /-- share (per mille), direct or indirect, held by CASES-accredited cooperatives -/
  coopSharePermille : Nat
  agriActivity : Bool
  recognizedPO : Bool             -- OP or association recognised under Portaria 298/2019
  deriving Repr

/-- Source: Portaria 376/2023 [corpo] art. 3 (vigor 1900-01-01). Beneficiaries: agricultural
cooperatives, firms held in "mais de 50 %" by CASES-accredited cooperatives (agricultural activity),
recognised producer organisations and their associations. -/
def isBeneficiary376 (a : Applicant376) : Bool :=
  a.agriCooperative || (decide (a.coopSharePermille > 500) && a.agriActivity) || a.recognizedPO

/-- Entry into force of Portaria 376/2023: day after publication (2023-11-16).
Source: Portaria 376/2023 [corpo] art. 18 (vigor 1900-01-01). "Entra em vigor no dia seguinte ao da
sua publicação". -/
def entry376 : Date := ⟨2023, 11, 17⟩

/-- Credential deadline of art. 4 n.º 1 a). -/
def credentialDeadline376 : Date := ⟨2023, 12, 15⟩

/-- Data for one year (2021 or 2022). -/
structure YearData where
  dieselRecorded : Bool
  credentialDate : Option Date    -- credential / recognition for that year, if obtained
  dieselSpend : Cents             -- accounting records
  deriving Repr

/-- Art. 4 n.º 1 a) for one year: consumption recorded and credential for that year by 2023-12-15. -/
def yearOk (y : YearData) : Bool :=
  y.dieselRecorded &&
    match y.credentialDate with
    | some d => decide (d.toDays ≤ credentialDeadline376.toDays)
    | none => false

/-- IB registration deadline: 10 days from entry into force (start day excluded). -/
def ibDeadline376 : Nat := entry376.toDays + 10

/-- Source: Portaria 376/2023 [corpo] art. 4 (vigor 1900-01-01). Eligibility: beneficiary of art. 3;
a) diesel consumption in 2021 "e/ou" 2022 with credential for that year by 2023-12-15; b) in the IB
database, or registered within 10 days of entry into force; c) no aid under DL 79/2022 or chap. I of
Portaria 120-B/2023. -/
def eligible376 (a : Applicant376) (y21 y22 : YearData) (ibRegisteredDay : Option Nat)
    (aidDL79 aid120B : Bool) : Bool :=
  isBeneficiary376 a && (yearOk y21 || yearOk y22) &&
    (match ibRegisteredDay with
     | some d => decide (d ≤ ibDeadline376)
     | none => false) &&
    !aidDL79 && !aid120B

/-- 7 % and 7,7 % in milli-percent. -/
def rate2021 : Rate := 7000
def rate2022 : Rate := 7700

/-- Source: Portaria 376/2023 [corpo] art. 5 (vigor 1900-01-01). Aid = 7 % of the 2021 diesel spend
plus 7,7 % of the 2022 diesel spend (each only for a year satisfying art. 4 n.º 1 a)). -/
def aid376 (y21 y22 : YearData) : Cents :=
  (if yearOk y21 then scaled y21.dieselSpend rate2021 / 100000 else 0) +
  (if yearOk y22 then scaled y22.dieselSpend rate2022 / 100000 else 0)

/-- Source: Portaria 376/2023 [corpo] art. 7 (vigor 1900-01-01). The application must be submitted
within 30 days after IFAP makes the application form available. -/
def applicationTimely376 (formAvailableDay submittedDay : Nat) : Bool :=
  decide (formAvailableDay ≤ submittedDay ∧ submittedDay ≤ formAvailableDay + 30)

theorem ibDeadline376_value : Date.ofDays ibDeadline376 = ⟨2023, 11, 27⟩ := by decide +kernel

theorem aid376_le (y21 y22 : YearData) (h1 : 0 ≤ y21.dieselSpend) (h2 : 0 ≤ y22.dieselSpend) :
    aid376 y21 y22 ≤ (y21.dieselSpend + y22.dieselSpend) * 7700 / 100000 := by
  have key : ∀ x : Int, 0 ≤ x → x * 7000 / 100000 ≤ x * 7700 / 100000 := by
    intro x hx; exact Int.ediv_le_ediv (by decide) (by omega)
  have add : ∀ x y : Int, 0 ≤ x → 0 ≤ y →
      x * 7700 / 100000 + y * 7700 / 100000 ≤ (x + y) * 7700 / 100000 := by
    intro x y hx hy; omega
  have nn : ∀ x : Int, 0 ≤ x → 0 ≤ x * 7700 / 100000 := by intro x hx; omega
  have nn' : ∀ x : Int, 0 ≤ x → 0 ≤ x * 7000 / 100000 := by intro x hx; omega
  unfold aid376 scaled rate2021 rate2022
  unfold Cents Rate at *
  have k1 := key _ h1
  have a := add _ _ h1 h2
  have n1 := nn _ h1; have n2 := nn _ h2; have n1' := nn' _ h1
  by_cases c1 : yearOk y21 = true <;> by_cases c2 : yearOk y22 = true <;> simp only [c1, c2] <;>
    simp <;> omega

/-! ## Portaria 367/2023 [anexo] and 364/2023 [anexo] — metrological verification -/

/-- Source: Portaria 367/2023 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Periodic verification is
annual and valid for one year after it is performed (inclusive reading of the last day). -/
def periodicValid (done t : Date) : Bool :=
  decide (done.toDays ≤ t.toDays ∧ t.toDays ≤ (addMonths done 12).toDays)

/-- Source: Portaria 367/2023 [anexo] art. 7 n.ºs 2–3 (vigor 1900-01-01). The periodic verification
uses the first-verification tests and maximum permissible errors (`ema`, from the annex). -/
def periodicPasses (ema : Nat) (absError : Nat) : Bool := decide (absError ≤ ema)

/-- Entry into force of Portaria 367/2023 (published 2023-11-15).
Source: Portaria 367/2023 [decreto] art. 2 (vigor 1900-01-01). Day after publication. -/
def entry367 : Date := ⟨2023, 11, 16⟩

def firstVerifDeadline367 : Nat := entry367.toDays + 180

/-- Source: Portaria 367/2023 [anexo] art. 10 n.ºs 1–2 (vigor 1900-01-01). Instruments already in use
may stay in use while in good state, if their errors in verification do not exceed the EMA, provided
the first verification was requested from IPQ within 180 days of entry into force. -/
def mayRemainInUse367 (goodState : Bool) (ema absError : Nat) (requestDay : Option Nat) : Bool :=
  goodState && decide (absError ≤ ema) &&
    match requestDay with
    | some d => decide (d ≤ firstVerifDeadline367)
    | none => false

theorem firstVerifDeadline367_value : Date.ofDays firstVerifDeadline367 = ⟨2024, 5, 14⟩ := by
  decide +kernel

/-- Events relevant to first verification (opacimeters). -/
inductive Event364 | placingOnMarket | repair | sealBreach | other
  deriving DecidableEq, Repr

/-- Source: Portaria 364/2023 [anexo] art. 7 n.º 1 (vigor 1900-01-01). First verification before
placing on the market, after repair and whenever the sealing is violated. -/
def firstVerifRequired364 : Event364 → Bool
  | .other => false
  | _ => true

/-- Source: Portaria 364/2023 [anexo] art. 7 n.º 1 and art. 8 n.º 1 (vigor 1900-01-01). A first
verification in a year dispenses the periodic (annual) verification in that year. -/
def periodicDueThisYear364 (firstVerifThisYear : Bool) : Bool := !firstVerifThisYear

/-- Source: Portaria 364/2023 [anexo] art. 7 n.º 3 (vigor 1900-01-01). EMA ±2 % opacity; error in
tenths of a percentage point of opacity. -/
def withinEMA364 (errTenths : Int) : Bool := decide (-20 ≤ errTenths ∧ errTenths ≤ 20)

/-- Source: Portaria 364/2023 [anexo] art. 8 n.ºs 1–3 (vigor 1900-01-01). Periodic verification:
annual, valid one year, same tests and EMA as the first verification. -/
def periodicPasses364 (done t : Date) (errTenths : Int) : Bool :=
  periodicValid done t && withinEMA364 errTenths

/-! ## Portaria 454-B/2023 — vineyard harvest insurance -/

/-- Source: Portaria 454-B/2023 [decreto] art. 4 (vigor 1900-01-01). Eligible area: vineyard for wine,
planted at least three years, in the IFAP SIP and with legal framework confirmed in SIvv. -/
def eligibleArea (forWine : Bool) (ageYears : Nat) (inSIP sivvOk : Bool) : Bool :=
  forWine && decide (ageYears ≥ 3) && inSIP && sivvOk

/-- Perils of art. 7 n.º 1 with the data their definitions turn on. -/
inductive Peril
  | lightning (permanentDamage : Bool)
  | persistentRain (generalisedInMunicipality : Bool) (listedConsequence : Bool)
  | coulure (adverseClimaticAccident : Bool)
  | scald
  | frost
  | hail
  | fire (climaticOrigin : Bool)
  /-- adverse climate, not technically controllable, attested; average municipal loss (per mille of
  expected production) -/
  | pests (adverseClimate uncontrollable attested : Bool) (lossPermille : Nat)
  | snow
  /-- instantaneous wind (km/h); trees destroyed or felled within 5 km (distance in metres) -/
  | tornado (windKmh : Nat) (treesDownWithinM : Option Nat)
  /-- rainfall in ten minutes (tenths of mm), and local origin of any flood -/
  | cloudburst (rainTenthMm10min : Nat) (localRain : Bool)
  /-- other climatic risk, defined in the contract, previously recognised by IVV (n.º 2) -/
  | other (ivvRecognised : Bool)
  deriving Repr

/-- Source: Portaria 454-B/2023 [decreto] art. 7 (vigor 2025-03-11). Whether an event falls under a
covered risk: pests need average municipal losses "superiores a 20 %"; tornado wind "superior a 80
km por hora" or trees down within 5 km; tromba d'água "igual ou superior a 10 mm em dez minutos". -/
def Peril.qualifies : Peril → Bool
  | .lightning p => p
  | .persistentRain g c => g && c
  | .coulure a => a
  | .scald | .frost | .hail | .snow => true
  | .fire c => c
  | .pests a u t l => a && u && t && decide (l > 200)
  | .tornado w trees =>
      decide (w > 80) || (match trees with | some m => decide (m ≤ 5000) | none => false)
  | .cloudburst r l => decide (r ≥ 100) && l
  | .other r => r

theorem cloudburst_threshold : (Peril.cloudburst 100 true).qualifies = true ∧
    (Peril.cloudburst 99 true).qualifies = false := by decide
theorem tornado_wind_strict : (Peril.tornado 80 none).qualifies = false ∧
    (Peril.tornado 81 none).qualifies = true := by decide
theorem pests_threshold_strict : (Peril.pests true true true 200).qualifies = false ∧
    (Peril.pests true true true 201).qualifies = true := by decide

/-- Contract kind. -/
inductive Kind | individual | group
  deriving DecidableEq, Repr

/-- Source: Portaria 454-B/2023 [decreto] art. 9 n.ºs 1–2 (vigor 1900-01-01). Individual: one
producer; group: a legal person acting for "pelo menos nove produtores aderentes". -/
def contractValid : Kind → (legalPerson : Bool) → (producers : Nat) → Bool
  | .individual, _, n => n == 1
  | .group, lp, n => lp && decide (n ≥ 9)

theorem group_min_nine : contractValid .group true 8 = false ∧ contractValid .group true 9 = true := by
  decide

/-- Source: Portaria 454-B/2023 [decreto] art. 9 n.º 4 (vigor 1900-01-01). With catastrophe-equivalent
cover, losses "inferior a 20 % da produção segura" are not indemnifiable (loss in per mille). -/
def indemnifiable9 (catastropheCover : Bool) (lossPermilleInsured : Nat) : Bool :=
  !catastropheCover || decide (lossPermilleInsured ≥ 200)

/-- Source: Portaria 454-B/2023 [decreto] art. 9 n.ºs 5–6 (vigor 1900-01-01). Pest losses are
indemnified only with correct phytosanitary records and compliance with the national warning
service's recommendations, unless compliance was impossible (persistent rain making treatment
ineffective, or waterlogging preventing machines). -/
def pestIndemnity (recordsKept followedAdvice rainIneffective waterlogged : Bool) : Bool :=
  recordsKept && (followedAdvice || rainIneffective || waterlogged)

/-- Source: Portaria 454-B/2023 [decreto] art. 9 n.º 7 (vigor 1900-01-01). A parcel/crop may carry
only one State- or EU-supported insurance per campaign. -/
def exclusivityOk (supportedPoliciesSameParcelCampaign : Nat) : Bool :=
  decide (supportedPoliciesSameParcelCampaign ≤ 1)

/-- Source: Portaria 454-B/2023 [decreto] art. 9 n.º 10 (vigor 1900-01-01). The contract lapses at
the latest at the end of harvest (or earlier per the policy). -/
def expiryDay (policyEnd harvestEnd : Nat) : Nat := min policyEnd harvestEnd

/-- Source: Portaria 454-B/2023 [decreto] art. 10 n.º 3 a) (vigor 1900-01-01). Average productivity
of the last three years. -/
def avg3 (a b c : Nat) : Nat := (a + b + c) / 3

/-- Source: Portaria 454-B/2023 [decreto] art. 10 n.º 3 a) (vigor 1900-01-01). Average of the last
five years excluding the highest and the lowest value. -/
def avg5Olympic (a b c d e : Nat) : Nat :=
  let s := a + b + c + d + e
  let mx := max a (max b (max c (max d e)))
  let mn := min a (min b (min c (min d e)))
  (s - mx - mn) / 3

/-- Options of art. 10 n.º 3. -/
inductive ProdOption
  | hist3 (a b c : Nat)
  | hist5 (a b c d e : Nat)
  /-- declared value, capped by the annex I expected productivity -/
  | annex (declared annexCap : Nat)

/-- Source: Portaria 454-B/2023 [decreto] art. 10 n.ºs 2–3 (vigor 1900-01-01). Expected production
(per unit area) under the option chosen; the historical options require a history and supporting
documents. -/
def expectedProduction (hasHistoryDocs : Bool) : ProdOption → Option Nat
  | .hist3 a b c => if hasHistoryDocs then some (avg3 a b c) else none
  | .hist5 a b c d e => if hasHistoryDocs then some (avg5Olympic a b c d e) else none
  | .annex v cap => some (min v cap)

/-- Source: Portaria 454-B/2023 [decreto] art. 10 n.º 4 (vigor 1900-01-01). A declared price more
than 20 % above the annex I value requires supporting documents. -/
def priceProofNeeded (declared annexPrice : Nat) : Bool := decide (5 * declared > 6 * annexPrice)

/-- Source: Portaria 454-B/2023 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Catastrophe-equivalent:
destroys "mais de 20 %" of expected production; otherwise (≤ 20 %) not. -/
def catastropheEquivalent (lossPermilleExpected : Nat) : Bool := decide (lossPermilleExpected > 200)

/-- Source: Portaria 454-B/2023 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Aid ceiling in % of the
eligible amount: catastrophe-equivalent risks only → 75 % (individual) / 80 % (group); cover of
non-catastrophe climatic risks or of pests → 50 %. -/
def aidCeiling (k : Kind) (cat nonCat pests : Bool) : Nat :=
  if cat && !nonCat && !pests then (match k with | .individual => 75 | .group => 80)
  else if nonCat || pests then 50 else 0

theorem aidCeiling_cat_gt (k : Kind) (c n p : Bool) (h : aidCeiling k c n p ≠ aidCeiling k true false false) :
    aidCeiling k c n p < aidCeiling k true false false := by
  cases k <;> cases c <;> cases n <;> cases p <;> simp [aidCeiling] at *

theorem aidCeiling_mixed (k : Kind) (c n p : Bool) (h : n = true ∨ p = true) :
    aidCeiling k c n p = 50 := by
  cases k <;> cases c <;> cases n <;> cases p <;> simp_all [aidCeiling]

/-- Finding (depends on the reading): a loss of exactly 20 % is not excluded by art. 9 n.º 4 and is
not catastrophe-equivalent by art. 11 n.º 2 b), although the 75/80 % ceiling needs a cover that is
«exclusivamente» catastrophe-equivalent. There is no defect if the «produção segura» of art. 9 and
the «produção de uvas esperada» of art. 11 are different quantities. -/
theorem exact20_indemnifiable_not_catastrophe :
    indemnifiable9 true 200 = true ∧ catastropheEquivalent 200 = false ∧
    aidCeiling .individual true false false = 75 := by decide

/-- Source: Portaria 454-B/2023 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Decision within 45
business days of the complete file. -/
def decisionDeadline (C : Cal) (fileDay : Nat) : Nat := addC C.biz fileDay 45

/-- Source: Portaria 454-B/2023 [decreto] art. 13 n.º 3 (vigor 1900-01-01). The decision is
communicated within five business days of the decision date. -/
def communicationDeadline (C : Cal) (decisionDay : Nat) : Nat := addC C.biz decisionDay 5

/-- Source: Portaria 454-B/2023 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Applications are ranked
by the date the complete file enters IFAP. -/
def rankedBefore (fileDayA fileDayB : Nat) : Bool := decide (fileDayA < fileDayB)

theorem communication_by_50 (C : Cal) (fileDay decisionDay : Nat)
    (h : decisionDay ≤ decisionDeadline C fileDay) :
    communicationDeadline C decisionDay ≤ addC C.biz fileDay 50 := by
  have : addC C.biz fileDay 50 = addC C.biz (addC C.biz fileDay 45) 5 := addC_add _ _ 45 5
  rw [this]
  exact addC_mono_s _ h 5

/-- Source: Portaria 454-B/2023 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Payment through the
insurer, preferably by 30 September of the contract year, if financially framed and all requirements
met (the date is a target, not a binding deadline). -/
def paymentOnTarget (contractYear : Nat) (framed requirementsMet : Bool) (payDate : Date) : Bool :=
  framed && requirementsMet && decide (payDate.toDays ≤ (Date.mk contractYear 9 30).toDays)

/-- Source: Portaria 454-B/2023 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Payments in order of
submission date and according to the available budget: requests (already sorted by submission date)
are paid while the remaining budget covers them. -/
def paidInOrder : (budget : Nat) → List Nat → List Nat
  | _, [] => []
  | b, x :: xs => if x ≤ b then x :: paidInOrder (b - x) xs else []

theorem paidTotal_le_budget (b : Nat) (xs : List Nat) : (paidInOrder b xs).sum ≤ b := by
  induction xs generalizing b with
  | nil => simp [paidInOrder]
  | cons x xs ih =>
    simp only [paidInOrder]
    split
    · have := ih (b - x); simp only [List.sum_cons]; omega
    · simp

/-! ## Portaria 324-A/2023 [anexo] — AIMA -/

/-- Source: Portaria 324-A/2023 [anexo] art. 2 n.ºs 3, 4 and 7 (vigor 1900-01-01). At most 26
services (2nd degree), at most 40 units (3rd degree) — Lojas AIMA and AIMA Spot counted within that
limit — and at most five multidisciplinary teams. -/
def aimaStructureValid (services units lojas spots teams : Nat) : Bool :=
  decide (services ≤ 26 ∧ units + lojas + spots ≤ 40 ∧ teams ≤ 5)

theorem aima_lojas_bounded (s u l p t : Nat) (h : aimaStructureValid s u l p t = true) :
    l + p ≤ 40 - u := by
  simp [aimaStructureValid] at h; omega

/-! ## Portaria 13/2024 -/

/-- Publication date of Portaria 13/2024 (DR n.º 15/2024, 2024-01-22). -/
def pub13 : Date := ⟨2024, 1, 22⟩

/-- Source: Portaria 13/2024 [decreto] art. 3 (vigor 2024-02-01). Entry into force 30 days after
publication (start day excluded); applies to procedures started from that date. -/
def entry13 : Nat := pub13.toDays + 30

def appliesTo13 (procedureStartDay : Nat) : Bool := decide (entry13 ≤ procedureStartDay)

theorem entry13_value : Date.ofDays entry13 = ⟨2024, 2, 21⟩ := by decide +kernel
/-- Counting the publication day as day 1 gives one day earlier. -/
theorem entry13_alt : Date.ofDays (pub13.toDays + 29) = ⟨2024, 2, 20⟩ := by decide +kernel

/-! ## Portaria 90/2024 — inpatient health units -/

/-- Source: Portaria 90/2024 [decreto] art. 2 n.ºs 1–2 (vigor 2025-04-12). An inpatient unit allows
stays between admission and discharge of more than 24 hours (minutes); the technical requirements also
apply to clinics, medical offices, nursing centres and ambulatory surgery units with an inpatient
unit. -/
def isInpatientUnit (maxStayMinutes : Nat) : Bool := decide (maxStayMinutes > 24 * 60)

def requirementsApply90 (isClinicLike hasInpatientUnit : Bool) (maxStayMinutes : Nat) : Bool :=
  isInpatientUnit maxStayMinutes || (isClinicLike && hasInpatientUnit)

/-- Source: Portaria 90/2024 [decreto] art. 7 n.º 2 (vigor 2025-10-07). Listed documents are kept at
least five years, unless the law sets a longer period. -/
def retentionYears (lawYears : Option Nat) : Nat :=
  match lawYears with
  | some y => max 5 y
  | none => 5

def retentionUntil (docDate : Date) (lawYears : Option Nat) : Date :=
  addMonths docDate (12 * retentionYears lawYears)

/-- Entity type of the applicant. -/
inductive Entity90 | privateCompany | privateIndividual | ipss | other
  deriving DecidableEq, Repr

/-- Source: Portaria 90/2024 [decreto] art. 8 a)–b) (vigor 1900-01-01). Identity document required:
commercial registry certificate (company), citizen card copy (individual), IPSS declaration (IPSS). -/
def identityDoc : Entity90 → Option String
  | .privateCompany => some "certidão do registo comercial"
  | .privateIndividual => some "cópia do cartão de cidadão"
  | .ipss => some "declaração de inscrição como IPSS"
  | .other => none

/-- Source: Portaria 90/2024 [decreto] art. 8 c) (vigor 1900-01-01). With a commitment declaration,
the staff list is delivered within 30 days of the licence / declaration of conformity. -/
def staffListTimely (licenceDay deliveryDay : Nat) : Bool := decide (deliveryDay ≤ licenceDay + 30)

/-- Source: Portaria 90/2024 [decreto] art. 10 n.ºs 1–3, 5 and 6 h) (vigor 2025-04-12). Technical
direction by a physician (clinical director, or service director when the unit is part of a
multi-typology establishment); replacement within 30 days of impediment or permanent cessation; a
physician physically present whenever patients are in the unit. -/
def directionOk (directorIsPhysician : Bool) (physicianPresentWhilePatients : Bool)
    (vacancyDay : Option Nat) (replacedDay : Option Nat) : Bool :=
  directorIsPhysician && physicianPresentWhilePatients &&
    match vacancyDay with
    | none => true
    | some v => match replacedDay with
      | some r => decide (r ≤ v + 30)
      | none => false

/-- Source: Portaria 90/2024 [decreto] art. 11 n.ºs 1–2 (vigor 1900-01-01). The nurse director is a
specialist nurse; replacement within 30 days of impediment or permanent cessation. -/
def nurseDirectorOk (isSpecialist : Bool) (vacancyDay : Option Nat) (replacedDay : Option Nat) : Bool :=
  isSpecialist &&
    match vacancyDay with
    | none => true
    | some v => match replacedDay with
      | some r => decide (r ≤ v + 30)
      | none => false

/-- Source: Portaria 90/2024 [decreto] art. 15 n.º 9 (vigor 2025-04-12). Minimum clear ceiling height
2,40 m in circulations, storage, dirty/disposal and cleaning rooms (cm). -/
def ceilingOk (cm : Nat) : Bool := decide (cm ≥ 240)

/-- Source: Portaria 90/2024 [decreto] art. 15 n.ºs 10 and 18 (vigor 2025-04-12). Doors for stretchers
and beds, and stairs where stretchers must pass in emergencies: at least 1,40 m. -/
def stretcherPassageOk (cm : Nat) : Bool := decide (cm ≥ 140)

/-- Source: Portaria 90/2024 [decreto] art. 15 n.º 11 (vigor 2025-04-12). A stretcher lift (interior
≥ 2,40 × 1,30 × 2,10 m) is needed when stretchers/beds are used and the unit lacks level access or
has more than one floor. -/
def liftRequired (levelAccess : Bool) (floors : Nat) (usesStretchers : Bool) : Bool :=
  usesStretchers && (!levelAccess || decide (floors > 1))

def liftOk (lengthCm widthCm heightCm : Nat) : Bool :=
  decide (lengthCm ≥ 240 ∧ widthCm ≥ 130 ∧ heightCm ≥ 210)

/-- Corridor use. -/
inductive Corridor | bedsAndStretchers (passingBays : Bool) | stretchersOnly
  deriving Repr

/-- Source: Portaria 90/2024 [decreto] art. 15 n.º 12 (vigor 2025-04-12). Minimum corridor width:
2,20 m; 1,80 m with bays for beds to pass; 1,40 m for stretchers only. -/
def corridorMin : Corridor → Nat
  | .bedsAndStretchers false => 220
  | .bedsAndStretchers true => 180
  | .stretchersOnly => 140

theorem corridor_order :
    corridorMin .stretchersOnly < corridorMin (.bedsAndStretchers true) ∧
    corridorMin (.bedsAndStretchers true) < corridorMin (.bedsAndStretchers false) := by decide

theorem corridor_bays_lt (w : Nat) (h1 : 180 ≤ w) (h2 : w < 220) :
    decide (w ≥ corridorMin (.bedsAndStretchers true)) = true ∧
    decide (w ≥ corridorMin (.bedsAndStretchers false)) = false := by
  simp [corridorMin]; omega

/-- Source: Portaria 90/2024 [decreto] art. 15 n.º 15 (vigor 2025-04-12). Multi-bed rooms: ≥ 0,90 m
between beds, ≥ 0,60 m between one of the beds and the side wall, and a free circle of 1,50 m
diameter between the foot of the bed and the front wall (cm). -/
def multiBedRoomOk (betweenBeds bedToWall freeCircleDiam : Nat) : Bool :=
  decide (betweenBeds ≥ 90 ∧ bedToWall ≥ 60 ∧ freeCircleDiam ≥ 150)

/-- Source: Portaria 90/2024 [decreto] art. 15 n.º 16 (vigor 2025-04-12). In psychiatric units doors of
rooms usable by patients must not lock from the inside. -/
def psychDoorOk (psychiatric lockableInside : Bool) : Bool := !(psychiatric && lockableInside)

/-- Entry into force of Portaria 90/2024 (published 2024-03-11).
Source: Portaria 90/2024 [decreto] art. 24 (vigor 1900-01-01). Day after publication. -/
def entry90 : Date := ⟨2024, 3, 12⟩

/-- Who is covered by art. 22. -/
inductive Status90 | licensed | ipssMilitaryPublic | pendingProcess | newUnit
  deriving DecidableEq, Repr

/-- Source: Portaria 90/2024 [decreto] art. 22 n.ºs 1, 3 and 4 (vigor 1900-01-01). Licensed units and
IPSS / military / public bodies in operation have five years from entry into force to adapt; pending
processes may opt into the new requirements; others have no adaptation period. -/
def adaptDeadline90 : Status90 → Option Date
  | .licensed | .ipssMilitaryPublic => some (addMonths entry90 60)
  | _ => none

theorem adaptDeadline90_value : adaptDeadline90 .licensed = some ⟨2029, 3, 12⟩ := by decide

end Law.Acts.Varios.P2045
