import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 55/2015 (support for endangered autochthonous breeds) — batch 007

Articles formalized (text from `data/dre.sqlite3`):
* art. 3 i), l), m) — pure-line breeding female, retention period, permanent pasture
  (`pureLineFemale`, `inRetention`, `permanentPasture`). The other alíneas are pure vocabulary.
* art. 5 — 5-year commitment, extension up to 2 years on request + decision, annual periods from
  1 January of the application year (`commitmentYears`, `commitmentStart`, `commitmentEnd`).
* art. 10 n.º 1 b)–d) — stocking-density ceilings (3 CN/ha SA up to 2 ha; 2 CN/ha SA in mountain
  zones above 2 ha; 2 CN/ha forage area elsewhere above 2 ha; Serrana goat exempt), keeping the
  declared CN during retention, the minimum breeder outside retention (`densityCap`, `densityOk`,
  `art10Ok`). Judgment-based duties (a, e–h) are `Bool` inputs.
* art. 12 n.º 2 — which females count for the support calculation (`countedForSupport`).
* art. 16 n.ºs 2–7 — free herd reductions (25 %, or 50 % below 4 CN), force-majeure reductions,
  increases for young farmers and for restocking after drought/calamity.
* art. 17 — extinction without repayment (n.ºs 1, 2, 5), notification within 15 dias úteis
  (n.º 3), full payment of the year (n.º 4).
* art. 19 n.º 2 — total repayment and extinction; n.º 4 deadline for the own diploma.
* art. 20 — transitional application to 2011 commitments (≤ 10 % herd reduction, PU 2015 request).

Units: CN in hundredths (`centiCN`), areas in ares (1/100 ha), ages in whole months,
rates in milli-percent as in `Law.Common`.

Readings / modelling choices:
* art. 3 l): "1 de janeiro e 30 de abril" — a valid date is in retention iff its month ≤ 4
  (bovines, ovines, caprines) or always (others).
* art. 10 n.º 1 d): the clause "no caso de efetivos constituídos exclusivamente por um máximo de dois
  machos reprodutores" is read as qualifying only "ou um macho reprodutor": a herd of only ≤ 2 males
  must keep one male, any other herd one pure-line female.
* art. 12 n.º 2: "nascido nos últimos N meses" is read as fewer than N whole months elapsed; the
  reference date for ages is a parameter (the text does not fix it).
* art. 16 n.º 3 "pode o mesmo ser reduzido em 50 %" is read as "up to 50 %", replacing the 25 %
  ceiling of n.º 2 ("Salvo o disposto no número seguinte"). n.º 7 "repor o efetivo reduzido" is read
  as bounding the increase by the earlier reduction.
* art. 17 n.º 3: dias úteis are counted with `Law.Prazos.addC` over a calendar parameter `C`
  (no counting regime is named in the article); the start day is excluded.
* art. 19 n.º 4: the 45 days run from publication (DR of 2015-02-27, from the act header), counted
  as calendar days; the deadline (2015-04-13) is spent.

Properties proved (no findings):
* `outside_retention_only_ruminants`: 10 n.º 1 d) ("fora do período de retenção") can only bite on
  bovines, ovines and caprines — for the other species retention is the whole year (consistent with
  art. 18 n.º 1 "salvo se este último tiver duração anual").
* `density_cliff_mountain`: crossing 2 ha in a mountain zone lowers the absolute CN ceiling
  (6 CN at 2 ha, < 6 CN for every area strictly between 2 and 3 ha) — a design cliff, noted.
* `poultry_never_counted` vs `poultry_pure_line`: galináceos / other poultry can be pure-line
  females (art. 3 i)) and are in the density rule, but art. 12 n.º 2 lists no window for them, so
  no poultry female is ever "counted" for the support. Anexo III (amounts) is "ver documento
  original" in the DB, so whether poultry are paid differently cannot be checked: a note, not a
  finding.
* `equid_gap`: an equid that has not reproduced, aged 12–18 months, is a pure-line female (3 i))
  but not counted for support (12 n.º 2 b) i) "Mais de 18 meses") — a deliberate difference
  ("para efeitos de cálculo do apoio").
* `reduction_floor_cliff`: under 16 n.ºs 2–3 a herd of 3,99 CN may drop to 2 CN, but any herd of
  ≥ 4 CN must keep ≥ 3/4 of itself, so ≥ 3 CN.
* `transition_vs_free_reduction`: a reduction allowed by 16 n.º 2 (up to 25 %) can exceed the 10 %
  limit in art. 20 n.º 1; harmless if the 10 % test is read at transition only (the natural
  reading), so noted, not a finding.

Notes: art. 16 n.º 6 refers to "o compromisso previsto na alínea c) do n.º 1 do artigo 10.º"
(keeping the declared CN) as the transmitted commitment; transmission itself is art. 18. Read
literally it still identifies transmitted commitments, so no rule changes. Anexo II (CN conversion
table) is missing from the DB; CN totals are inputs. Left out: art. 19 n.º 3 (refers to EU and
national conditionality law), the communication periods of Portaria 58/2017 (an input flag).
-/

namespace Law.Acts.Portaria_55_2015.P007
open Law

inductive Species
  | equideo | bovino | ovino | caprino | suino | galinaceo | outraAve
  deriving DecidableEq, Repr

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 55/2015 [decreto] art. 3 l) (vigor 2017-01-01). Last month of the retention
period: 30 April for bovines, ovines and caprines, 31 December for the rest (start 1 January). -/
def retentionEndMonth : Species → Nat
  | .bovino | .ovino | .caprino => 4
  | _ => 12

/-- Source: Portaria 55/2015 [decreto] art. 3 l) (vigor 2017-01-01). A valid date lies in the
retention period of the species. -/
def inRetention (s : Species) (t : Date) : Bool :=
  t.valid && decide (t.m ≤ retentionEndMonth s)

/-- Source: Portaria 55/2015 [decreto] art. 3 i) (vigor 2017-01-01). Minimum age (months) at the
start of retention for a not-yet-reproduced female: 12 (equids, bovines, ovines, caprines), 6 (pigs,
poultry). -/
def minAgePureLine : Species → Nat
  | .equideo | .bovino | .ovino | .caprino => 12
  | _ => 6

structure Female where
  species : Species
  inAdultBook : Bool
  hasReproduced : Bool
  /-- the last birth is of offspring registered in the herd-book / founder register -/
  lastBirthRegistered : Bool
  /-- whole months since the birth of the youngest offspring registered in the Livro de Nascimentos -/
  youngestRegisteredOffspring : Option Nat
  ageAtRetentionStart : Nat
  /-- age (months) at the reference date of the support calculation -/
  ageAtReference : Nat

/-- Source: Portaria 55/2015 [decreto] art. 3 i) (vigor 2017-01-01). «Fêmea reprodutora explorada
em linha pura»: in the adults book and either last birth registered, or not yet reproduced and old
enough at the start of retention. -/
def pureLineFemale (f : Female) : Bool :=
  f.inAdultBook &&
    (if f.hasReproduced then f.lastBirthRegistered
     else decide (minAgePureLine f.species ≤ f.ageAtRetentionStart))

/-- Source: Portaria 55/2015 [decreto] art. 3 m) (vigor 2017-01-01). Permanent meadow/pasture:
herbaceous forage for ≥ 5 years outside the rotation, or shrub vegetation. -/
def permanentPasture (yearsUnderGrass : Nat) (inRotation shrub : Bool) : Bool :=
  (decide (5 ≤ yearsUnderGrass) && !inRotation) || shrub

theorem outside_retention_only_ruminants (s : Species) (t : Date) (hv : t.valid = true)
    (h : inRetention s t = false) : s = .bovino ∨ s = .ovino ∨ s = .caprino := by
  have hm : t.m ≤ 12 := by
    simp [Date.valid] at hv; omega
  cases s <;> simp_all [inRetention, retentionEndMonth]

/-! ## Art. 5 — duration -/

/-- Source: Portaria 55/2015 [decreto] art. 5 n.ºs 1–2 (vigor 1900-01-01). Number of annual
commitment periods: 5, extendable by up to 2 years only on request and decision of the managing
authority; `none` if the requested extension is not admissible. -/
def commitmentYears (ext : Nat) (requested decided : Bool) : Option Nat :=
  if ext = 0 then some 5
  else if requested && decided && ext ≤ 2 then some (5 + ext) else none

/-- Source: Portaria 55/2015 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Effects from 1 January of
the application year. -/
def commitmentStart (appYear : Nat) : Date := ⟨appYear, 1, 1⟩

/-- Source: Portaria 55/2015 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Each annual period ends on
31 December; the commitment ends on 31 December of its last year. -/
def commitmentEnd (appYear n : Nat) : Date := ⟨appYear + n - 1, 12, 31⟩

theorem commitment_at_most_seven (ext : Nat) (r d : Bool) (n : Nat)
    (h : commitmentYears ext r d = some n) : 5 ≤ n ∧ n ≤ 7 := by
  unfold commitmentYears at h
  split at h
  · cases h; omega
  · split at h
    · rename_i hc; cases h; simp at hc; omega
    · cases h

/-! ## Art. 10 — commitments -/

structure Farm where
  agriAres : Nat     -- superfície agrícola, in ares
  forageAres : Nat   -- superfície forrageira, in ares
  mountain : Bool    -- zona de montanha (Portaria 22/2015, input)
  grazingCN : Nat    -- grazing livestock during retention, centi-CN (anexo II conversion: input)

/-- Source: Portaria 55/2015 [decreto] art. 10 n.º 1 b) (vigor 2017-01-01). Ceiling in centi-CN:
3 CN/ha of SA if SA ≤ 2 ha; 2 CN/ha of SA in mountain zones above 2 ha; 2 CN/ha of forage area
elsewhere above 2 ha. (3 CN/ha = 3 centi-CN per are.) -/
def densityCap (f : Farm) : Nat :=
  if f.agriAres ≤ 200 then 3 * f.agriAres
  else if f.mountain then 2 * f.agriAres
  else 2 * f.forageAres

/-- Source: Portaria 55/2015 [decreto] art. 10 n.º 1 b) (vigor 2017-01-01). Density respected
(the Serrana goat breed is exempt). -/
def densityOk (serrana : Bool) (f : Farm) : Bool :=
  serrana || decide (f.grazingCN ≤ densityCap f)

/-- Source: Portaria 55/2015 [decreto] art. 10 n.º 1 d) (vigor 2017-01-01). Outside retention
keep at least one pure-line female, or one breeding male if the herd is only ≤ 2 breeding males. -/
def minBreederOk (onlyMalesUpTo2 : Bool) (femalesKept malesKept : Nat) : Bool :=
  if onlyMalesUpTo2 then decide (1 ≤ malesKept) else decide (1 ≤ femalesKept)

structure Art10Inputs where
  eligible : Bool               -- a)
  serrana : Bool
  farm : Farm                   -- b)
  declaredCN : Nat              -- c), centi-CN
  heldCNMinDuringRetention : Nat
  onlyMalesUpTo2 : Bool         -- d)
  femalesKeptOutside : Nat
  malesKeptOutside : Nat
  participates : Bool           -- e)
  communicatesChanges : Bool    -- f)
  followsBookRules : Bool       -- g)
  allowsCollection : Bool       -- h)

/-- Source: Portaria 55/2015 [decreto] art. 10 n.º 1 (vigor 2017-01-01). All yearly commitments
a)–h) (art. 6 conditionality is separate). -/
def art10Ok (i : Art10Inputs) : Bool :=
  i.eligible && densityOk i.serrana i.farm &&
  decide (i.declaredCN ≤ i.heldCNMinDuringRetention) &&
  minBreederOk i.onlyMalesUpTo2 i.femalesKeptOutside i.malesKeptOutside &&
  i.participates && i.communicatesChanges && i.followsBookRules && i.allowsCollection

/-- Crossing 2 ha in a mountain zone lowers the absolute ceiling below the 6 CN allowed at 2 ha. -/
theorem density_cliff_mountain (f : Farm) (hm : f.mountain = true)
    (h1 : 200 < f.agriAres) (h2 : f.agriAres < 300) :
    densityCap f < densityCap { f with agriAres := 200 } := by
  have : ¬ f.agriAres ≤ 200 := by omega
  simp [densityCap, hm, this]; omega

/-! ## Art. 12 n.º 2 — females counted for the support -/

/-- Source: Portaria 55/2015 [decreto] art. 12 n.º 2 a) (vigor 2015-10-21). Window (months) for
the birth of a registered offspring: 36 equids, 24 bovines, 18 ovines/caprines, 16 pigs. -/
def offspringWindow : Species → Option Nat
  | .equideo => some 36
  | .bovino => some 24
  | .ovino | .caprino => some 18
  | .suino => some 16
  | _ => none

/-- Source: Portaria 55/2015 [decreto] art. 12 n.º 2 b) (vigor 2015-10-21). Age band (exclusive)
for females not yet reproduced: 18–54 equids, 12–36 bovines, 12–27 ovines/caprines, 6–24 pigs. -/
def nulliparousBand : Species → Option (Nat × Nat)
  | .equideo => some (18, 54)
  | .bovino => some (12, 36)
  | .ovino | .caprino => some (12, 27)
  | .suino => some (6, 24)
  | _ => none

/-- Source: Portaria 55/2015 [decreto] art. 12 n.º 2 (vigor 2015-10-21). Female counted for the
support: in the adults book and a) a registered offspring born within the window, or b) not yet
reproduced and strictly inside the age band. -/
def countedForSupport (f : Female) : Bool :=
  f.inAdultBook &&
    (if f.hasReproduced then
      match offspringWindow f.species, f.youngestRegisteredOffspring with
      | some w, some m => decide (m < w)
      | _, _ => false
    else
      match nulliparousBand f.species with
      | some (lo, hi) => decide (lo < f.ageAtReference ∧ f.ageAtReference < hi)
      | none => false)

theorem poultry_never_counted (f : Female)
    (h : f.species = .galinaceo ∨ f.species = .outraAve) : countedForSupport f = false := by
  rcases h with h | h <;>
    simp [countedForSupport, h, offspringWindow, nulliparousBand] <;> split <;> simp

theorem poultry_pure_line :
    pureLineFemale ⟨.galinaceo, true, false, false, none, 6, 6⟩ = true ∧
    countedForSupport ⟨.galinaceo, true, false, false, none, 6, 6⟩ = false := by decide

/-- Equids not yet reproduced aged 12–18 months are pure-line females but are not counted. -/
theorem equid_gap (f : Female) (hs : f.species = .equideo) (hb : f.inAdultBook = true)
    (hr : f.hasReproduced = false) (ha : f.ageAtRetentionStart = f.ageAtReference)
    (h1 : 12 ≤ f.ageAtReference) (h2 : f.ageAtReference ≤ 18) :
    pureLineFemale f = true ∧ countedForSupport f = false := by
  simp [pureLineFemale, countedForSupport, hs, hb, hr, ha, minAgePureLine, nulliparousBand]
  omega

/-! ## Art. 16 — alteration of the application -/

/-- Source: Portaria 55/2015 [decreto] art. 16 n.ºs 2–3 (vigor 2018-05-22). Ceiling on the free
reduction (milli-percent): 50 % if the supported herd is under 4 CN, else 25 %. -/
def freeReductionRate (herdCN : Nat) : Nat := if herdCN < 400 then 50000 else 25000

/-- Source: Portaria 55/2015 [decreto] art. 16 n.ºs 2–3 (vigor 2018-05-22). Reduction `r`
(centi-CN) in the annual payment request, without repayment. -/
def freeReductionOk (herdCN r : Nat) : Bool :=
  decide (r * 100000 ≤ herdCN * freeReductionRate herdCN)

inductive Cause16
  | consolidation | expropriation | catastrophe | facilitiesDestroyed | epizootic | theftOrNatural

/-- Source: Portaria 55/2015 [decreto] art. 16 n.º 4 (vigor 2018-05-22). Total or partial
reduction without repayment: keeping or replacing the animals impossible, one of the causes a)–f)
(each with its qualifying conditions judged into `causeQualifies`), communicated in time. -/
def forceMajeureReductionOk (herdCN r : Nat) (cause : Option Cause16)
    (causeQualifies impossibleKeepOrReplace communicatedInTime : Bool) : Bool :=
  cause.isSome && causeQualifies && impossibleKeepOrReplace && communicatedInTime &&
    decide (r ≤ herdCN)

/-- Source: Portaria 55/2015 [decreto] art. 16 n.ºs 5–6 (vigor 2018-05-22). Increase allowed to
holders of a signed acceptance term in Ação 3.1 meeting eligibility, unless they transmitted the
commitment of art. 10 n.º 1 c). -/
def youngFarmerIncreaseOk (termSigned eligible transmitted : Bool) : Bool :=
  termSigned && eligible && !transmitted

/-- Source: Portaria 55/2015 [decreto] art. 16 n.º 7 (vigor 2018-05-22). Restocking after extreme
or severe drought or recognised calamity, bounded by the earlier reduction (reading). -/
def restockOk (reducedByCalamity : Bool) (earlierReduction increase : Nat) : Bool :=
  reducedByCalamity && decide (increase ≤ earlierReduction)

/-- A herd of 3,99 CN may fall to 2 CN, but a herd of ≥ 4 CN must keep ≥ 3/4 (so ≥ 3 CN). -/
theorem reduction_floor_cliff :
    freeReductionOk 399 199 = true ∧
    ∀ h r, 400 ≤ h → freeReductionOk h r = true → 3 * h ≤ 4 * (h - r) ∧ 300 ≤ h - r := by
  refine ⟨by decide, ?_⟩
  intro h r hh hr
  have : ¬ h < 400 := by omega
  simp [freeReductionOk, freeReductionRate, this] at hr
  omega

/-! ## Art. 17 — extinction of the commitments -/

inductive FM17
  | deathBeneficiary
  | incapacityBeneficiary (months : Nat)
  | familyMember (death : Bool) (incapacityMonths : Nat) (cohabits significantWork familyFarm : Bool)
  | expropriation (significant unforeseeable : Bool)
  | catastrophe (significant : Bool)
  | facilitiesDestroyed (notImputable : Bool)
  | epizootic (notNegligence : Bool)
  | theftOrNatural (notImputable : Bool)
  | other (accepted : Bool)   -- "nomeadamente": open list

/-- Source: Portaria 55/2015 [decreto] art. 17 n.º 2 (vigor 2017-03-02). Force-majeure cases a)–h)
with their conditions (incapacity "superior a três meses"); other cases only if accepted. -/
def FM17.qualifies : FM17 → Bool
  | .deathBeneficiary => true
  | .incapacityBeneficiary m => decide (3 < m)
  | .familyMember d m c w ff => (d || decide (3 < m)) && c && w && ff
  | .expropriation s u => s && u
  | .catastrophe s => s
  | .facilitiesDestroyed n => n
  | .epizootic n => n
  | .theftOrNatural n => n
  | .other a => a

/-- Source: Portaria 55/2015 [decreto] art. 17 n.ºs 1–2 (vigor 2017-03-02). Extinction without
repayment: full land consolidation when alteration under art. 16 n.º 4 is impossible, or a
qualifying force-majeure case making keeping/replacing the animals impossible. -/
def extinctWithoutRepayment (fullConsolidation alteration16_4Possible : Bool)
    (fm : Option FM17) (impossibleKeepOrReplace : Bool) : Bool :=
  (fullConsolidation && !alteration16_4Possible) ||
  (match fm with | some c => c.qualifies | none => false) && impossibleKeepOrReplace

/-- Source: Portaria 55/2015 [decreto] art. 17 n.º 3 (vigor 2017-03-02). Last day to notify IFAP:
15 dias úteis after the occurrence (day numbers, calendar `C`). -/
def notifyDeadline (C : Prazos.Cal) (occurrence : Nat) : Nat := Prazos.addC C.biz occurrence 15

/-- Source: Portaria 55/2015 [decreto] art. 17 n.º 3 (vigor 2017-03-02). Notification is timely,
or late but duly justified and accepted by IFAP. -/
def notifyOk (C : Prazos.Cal) (occurrence day : Nat) (justified accepted : Bool) : Bool :=
  decide (day ≤ notifyDeadline C occurrence) || (justified && accepted)

/-- Source: Portaria 55/2015 [decreto] art. 17 n.º 4 (vigor 2017-03-02). Full payment of the year
of the event, if the payment request was submitted. -/
def fullPaymentOfYear (caseN1orN2 paymentRequested : Bool) : Bool :=
  caseN1orN2 && paymentRequested

/-- Source: Portaria 55/2015 [decreto] art. 17 n.º 5 (vigor 2017-03-02). On a change of mandatory
rules (art. 48 Reg. 1305/2013) the beneficiary may refuse the adaptation: commitments cease, no
repayment for the years complied (returns the years whose payments are not reclaimed). -/
def ceaseOnRefusal (refusesAdaptation : Bool) (yearsComplied : Nat) : Option Nat :=
  if refusesAdaptation then some yearsComplied else none

/-! ## Art. 19 — reductions and exclusions -/

/-- Two consecutive years without payment request (list of yearly "request submitted" flags). -/
def missedTwoConsecutive : List Bool → Bool
  | false :: false :: _ => true
  | _ :: rest => missedTwoConsecutive rest
  | [] => false

/-- Source: Portaria 55/2015 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Total repayment and
extinction: any eligibility criterion breached, or no payment request in two consecutive years. -/
def totalRepayment (ineligible : Bool) (requests : List Bool) : Bool :=
  ineligible || missedTwoConsecutive requests

/-- Source: Portaria 55/2015 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Deadline for the diploma
on commitment breaches: 45 days from publication (DR of 2015-02-27). -/
def ownDiplomaDeadline : Date := Date.addDays ⟨2015, 2, 27⟩ 45

theorem ownDiplomaDeadline_eq : ownDiplomaDeadline = ⟨2015, 4, 13⟩ := by decide

/-! ## Art. 20 — transition -/

/-- Source: Portaria 55/2015 [decreto] art. 20 n.º 1 (vigor 1900-01-01). The portaria applies to
2011 commitments under action 2.2.2 if the herd reduction is ≤ 10 % and the request is in PU 2015. -/
def transitionApplies (commitYear : Nat) (action222 : Bool) (herdCN reduction : Nat)
    (requestPU2015 : Bool) : Bool :=
  decide (commitYear = 2011) && action222 && decide (reduction * 10 ≤ herdCN) && requestPU2015

/-- Source: Portaria 55/2015 [decreto] art. 20 n.º 2 (vigor 1900-01-01). No request in PU 2015:
the 2011 commitments cease without repayment. -/
def transitionCeasesWithoutRepayment (commitYear : Nat) (action222 requestPU2015 : Bool) : Bool :=
  decide (commitYear = 2011) && action222 && !requestPU2015

/-- A free reduction under 16 n.º 2 can exceed the 10 % of art. 20 n.º 1. -/
theorem transition_vs_free_reduction :
    freeReductionOk 1000 250 = true ∧ transitionApplies 2011 true 1000 250 true = false := by
  decide

end Law.Acts.Portaria_55_2015.P007
