import Law.Common
import Law.Prazos.Counting
import Law.Majorias.Votes

/-!
# Varios — batch 2069

## Articles formalized
* Lei 74/2014 [corpo] art. 2 a), f), h), i), m), r), w) (Casa do Douro authorisation: voluntary
  contribution to the production organisations, default equal split, equivalent reduction of the
  certification fee in the first mandate, majority in the first mandate, key dates) and art. 3
  (90-day duration of the authorisation).
* Lei 73/2017 [corpo] art. 6 (regulation within one month of publication).
* Lei 46/2021 [corpo] art. 2 n.ºs 1–4 (contest opened within 30 days; automatic permanent bond after
  more than three successive annual complete contracts) and art. 4 (regulation within 30 days, union
  negotiation mandatory).
* Lei 63/2023 [corpo] art. 3 (amendment of Portaria 166/2019 within 120 days) and art. 4 (entry into force
  30 days after publication).
* Portaria 694/1979 [corpo] art. 3 n.ºs 1–3, 5 (CPO composition and term of office: two years,
  extendable by years).
* Portaria 334/1984 [corpo] arts. 4 (special promotion conditions, all six groups), 7 (counting of
  effective service), 14 (deadline for taking office), 15 a) 1), c)–e) (substitute examination), 16
  (exemption from the complementary course for those promoted until 1979-01-16).
* Portaria 683/1993 [corpo] arts. 3 n.ºs 3–4 (CRAF meetings and one-third requests), 4 n.ºs 1–4
  (notice, quorum, majority, casting vote, voting rights by category), 7 n.ºs 4–5 (training
  programme and report deadlines).
* Portaria 310/1995 [corpo] art. 8 n.º 2 (categories of protector of the ISN: amounts).
* Portaria 1456-A/1995 [corpo] arts. 5 n.ºs 5–9 (safety-sign shapes, colours, minimum coverage), 7
  n.ºs 1–2, 7 (labelling of containers and pipes, two-day exception, storage areas), 15 n.º 1 (entry
  into force 90 days after publication).
* Portaria 356/1995 [corpo] art. 3 n.º 1 and Portaria 1142/1995 [decreto] art. 3 n.º 1 (contingents
  of vacancies).
* Portaria 261/1995 [corpo] arts. 17 n.º 3, 18 n.º 2 (meeting frequency of the conselho técnico and
  comissão médica).

## Modelling choices and readings
* Publication dates come from the DB header of each act: Lei 74/2014 2014-09-02, Lei 73/2017 2017-08-16,
  Lei 46/2021 2021-07-13, Lei 63/2023 2023-11-16, Portaria 1456-A/1995 1995-12-11. Periods "de N dias" are
  `Date.addDays pub N` (start day excluded); "um mês" uses `Law.Prazos.Counting.addMonths`.
* Lei 74/2014 has no entry-into-force article in the DB, so the start of the 90-day authorisation
  (art. 3) is a parameter. Art. 2 is an authorisation ("Estabelecer que…"); we formalize the
  computable content of alíneas a), f), h), i), m), r), w). The equal split of h) is exact only when
  divisible; the statute gives no rounding, so `defaultShare` uses integer division and
  `defaultShare_exact` states when it is exact.
* Lei 73/2017 art. 7 (entry into force on the first day of the second month after publication) is read from
  the DB and defined locally (`lei73EntryIntoForce`) only to compare with art. 6.
* Portaria 334/1984 art. 4: years of effective service are whole years in the source category; "ter 4 anos"
  is read as "at least 4 years", like the "pelo menos" items. Judgment items (psychological profile for
  chefe, tirocínio location) are `Bool`/year inputs. Art. 7: periods are day numbers; absences for sickness
  or "licença das juntas" are merged when the gap between them is under 30 days, and only the days beyond
  a cap of 12 months (a parameter in days, `cap`) are not counted; tuberculosis / service-acquired illness
  absences are never excluded and are dropped before merging (they do not bridge other absences).
  Art. 14 c) "prorrogado até ao máximo de 90 dias" has two readings: 90 days in total (A) or an extension
  of up to 90 days (B); `posse_readings_differ` shows the exact gap (days 91–120).
* Portaria 683/1993 art. 4 n.º 3 "maioria de votos dos membros presentes": reading P (plurality of votes
  cast, abstentions ignored) or reading A (absolute majority of those present, `Votes.absPresent`);
  `craf_readings_differ`. Casting vote only on an exact tie.
* Portaria 1456-A/1995 art. 5: coverage in milli-percent of the sign surface (35 % = 35000).
* Portaria 356/1995 / 1142/1995: shares in milli-percent; the number of places per contingent is
  `V * pct / 100000` with integer division (rounding unspecified).
* Portaria 261/1995 arts. 17–18: meetings given as month indices; "pelo menos, de três em três meses" means
  consecutive plenary meetings at most 3 months apart.

## Theorems
* `first_mandate_net_cost_unchanged` (Lei 74/2014 art. 2 i): in the first mandate the voluntary
  contribution costs the producer nothing: fee + contribution = original fee.
* `authorisation_ends_before_extinction` (art. 3 vs art. 2 w)) for a start on 2014-09-03.
* `lei73_regulation_before_entry` (Lei 73/2017 art. 6 vs art. 7).
* `lei46_regulation_same_day_as_contest`, `automatic_bond_independent_of_vacancies` (Lei 46/2021).
* `lei63_deadline_after_entry` (Lei 63/2023 arts. 3–4: 90 days after entry into force).
* `guarda_aux_to_chefe_min_years`, `faroleiro_aux_to_chefe_min_years`, `subinspector_via_subchefe_needs_chefe`,
  `art16_only_affects_group4_top` (Portaria 334/1984 arts. 4, 16); `gap_resets_cap`, `short_gap_merges`
  (art. 7); `posse_readings_differ`, `posse_A_le_B` (art. 14); `exam_never_worsens` (art. 15).
* `craf_readings_differ`, `same_rank_never_votes_below_coordinator`, `coordinator_votes_on_coordinators`,
  `report_deadline_leap` (Portaria 683/1993).
* `benfeitor_gap` (Portaria 310/1995 art. 8: 25 000–30 000 € qualifies at once but not in instalments).
* `prohibition_red_floor_lower` (Portaria 1456-A/1995 art. 5); `entry_into_force_1456A`.
* `contingents_356_sum`, `contingents_1142_sum`, `unallocated_1142` (finding, below).

## Findings
* `contingents_1142_sum`, `unallocated_1142`: by Portaria 1142/1995 [decreto] art. 3 n.º 1 the
  vacancies «distribuem-se pelos seguintes contingentes», but the five contingents (10 %, 60 %,
  10 %, 10 %, 5 %) add up to 95 %, so 5 % of the vacancies fixed under Portaria 239/94 belong to no
  contingent. N.º 2 only reallocates the vacancies «eventualmente não utilizadas num dos
  contingentes», which does not cover them. The parallel Portaria 356/1995 art. 3 adds up to 100 %
  (`contingents_356_sum`). The DB dates its version of art. 3 by the Declaração de Rectificação
  133/95, whose own text it does not have, and that version still adds up to 95 %.

## Notes (not findings)
* Lei 74/2014: the authorisation (90 days) is long spent; the dates of alíneas a), m), r), w), z) are all
  2014-12-31 / 2015-01-01.
* Portaria 334/1984 art. 4 group 6 f) requires "1 ano de serviço" (without "efectivo") as faroleiro-subchefe,
  unlike every other item; we treat it like the others. Art. 14 a) refers to "alínea d) do n.º 2.º"
  (aptidão física), a `Bool` input.
* Portaria 310/1995 art. 8 n.º 2 b): ≥ 25 000 € in one go vs > 30 000 € in instalments — a deliberate
  asymmetry, not a finding.
* Portaria 1456-A/1995 art. 7 n.ºs 5 and 7 refer to "n.º 5.º" points 2 and 4 (art. 5), consistent with
  art. 5's content; the quadros of the annex are "ver documento original" but not decisive for the
  percentages formalized.

## Left out
* Lei 74/2014 art. 2 b)–e), g), j)–l), n)–q), s)–v), x)–z) (constitution and statutes of the
  successor association, who sets the voluntary amount, assets, debts, supervision and staff of the
  Casa do Douro, repeals), and f) the minimum representation in the second mandate, which has no
  figure.
* Lei 46/2021 art. 2 n.º 5 (application of DL 15/2018 art. 9) and n.º 6 (negotiation "até ao final
  do ano letivo de 2020/2021", in a law published on 2021-07-13; the end date of the school year is
  not in the text).
* Portaria 694/1979 art. 3 n.ºs 4, 6 (vice-president, substitutes).
* Portaria 334/1984 art. 15 a) 2) (yearly exam) and b) (who holds the exams).
* Portaria 683/1993 art. 3 n.ºs 1, 2, 5 (organs, chair, secretary) and the composition in n.ºs 3–4;
  art. 4 n.º 5 (minutes); art. 7 n.ºs 1–3 (aims and structure of the training).
* Portaria 310/1995 art. 8 n.ºs 1, 3–6 (who can be a protector, update of the amounts, legal
  persons, naming, transition).
* Portaria 1456-A/1995 art. 5 n.ºs 1–4 (pictograms of the annex, materials, visibility); art. 7
  n.ºs 3–6, 8, 9 (form and place of the labels and signs); art. 15 n.º 2 (repeal).
* Portaria 356/1995 art. 3 n.º 2 and Portaria 1142/1995 art. 3 n.º 2 (reallocation of unused
  vacancies).
* Portaria 261/1995 art. 17 n.ºs 1, 2 and art. 18 n.ºs 1, 3 (composition and competence, by
  reference to Decreto Regulamentar 3/88; specialised commissions).
-/

namespace Law.Acts.Varios.P2069

open Law
open Law.Prazos (addMonths)

/-! ## Lei 74/2014 — Casa do Douro authorisation -/

/-- Source: Lei 74/2014 [corpo] art. 2 h) (vigor 1900-01-01). Share of a producer's voluntary contribution
received by organisation `i` (of `n` production organisations): the chosen one gets everything; without a
choice, equal parts (integer division; rounding not stated). -/
def contributionShare (amount : Cents) (n : Nat) (chosen : Option Nat) (i : Nat) : Cents :=
  match chosen with
  | some j => if i = j then amount else 0
  | none => if i < n then amount / (n : Int) else 0

/-- The default equal part. -/
def defaultShare (amount : Cents) (n : Nat) : Cents := amount / (n : Int)

/-- Source: Lei 74/2014 [corpo] art. 2 i) (vigor 1900-01-01). Certification fee due: during the first
mandate of the conselho interprofissional (starting 2015), if the producer opts to contribute, the fee is
reduced by an equivalent amount. -/
def certificationFee (baseFee contribution : Cents) (firstMandate opts : Bool) : Cents :=
  if firstMandate && opts then baseFee - contribution else baseFee

/-- Total paid by the producer (fee + voluntary contribution). -/
def producerOutlay (baseFee contribution : Cents) (firstMandate opts : Bool) : Cents :=
  certificationFee baseFee contribution firstMandate opts + (if opts then contribution else 0)

/-- Source: Lei 74/2014 [corpo] art. 2 f) (vigor 1900-01-01). In the first of the two guaranteed mandates
the successor association's representation in the IVDP conselho interprofissional must be a majority. -/
def firstMandateMajorityOk (assocSeats totalSeats : Nat) : Prop := 2 * assocSeats > totalSeats

/-- Source: Lei 74/2014 [corpo] art. 2 a), m), r), w) (vigor 1900-01-01). End of the transition (public
association, representatives on the IVDP council, extinction): 31 December 2014; private representation
from 1 January 2015. -/
def transitionEnd : Date := ⟨2014, 12, 31⟩
def privateRepresentationFrom : Date := ⟨2015, 1, 1⟩

/-- Source: Lei 74/2014 [corpo] art. 3 (vigor 1900-01-01). The authorisation lasts 90 days from its start
(entry into force; not in the DB, a parameter). -/
def authorisationValid (start t : Date) : Prop := start ≤ t ∧ t ≤ start.addDays 90

theorem first_mandate_net_cost_unchanged (fee c : Cents) :
    producerOutlay fee c true true = fee := by
  simp [producerOutlay, certificationFee]

theorem defaultShare_exact (amount : Cents) (n : Nat) (h : (n : Int) ∣ amount) :
    (n : Int) * defaultShare amount n = amount := by
  simp [defaultShare, Int.mul_ediv_cancel' h]

/-- With a start on the day after publication (2014-09-03), the authorisation expires on 2014-12-02, before
the transition end of 31 December 2014 that the decree must set up. -/
theorem authorisation_ends_before_extinction :
    Date.addDays ⟨2014, 9, 3⟩ 90 = ⟨2014, 12, 2⟩ ∧ Date.addDays ⟨2014, 9, 3⟩ 90 < transitionEnd := by
  decide +kernel

/-! ## Lei 73/2017 -/

def lei73Pub : Date := ⟨2017, 8, 16⟩

/-- Source: Lei 73/2017 [corpo] art. 6 (vigor 1900-01-01). Regulation of the work-accident part within one
month of publication. -/
def lei73RegulationDeadline : Date := addMonths lei73Pub 1

/-- Source: Lei 73/2017 [corpo] art. 7 (vigor 1900-01-01). Entry into force on the first day of the second
month after publication. -/
def lei73EntryIntoForce : Date := ⟨2017, 10, 1⟩

theorem lei73_regulation_before_entry :
    lei73RegulationDeadline = ⟨2017, 9, 16⟩ ∧ lei73RegulationDeadline < lei73EntryIntoForce := by
  decide +kernel

/-! ## Lei 46/2021 -/

def lei46Pub : Date := ⟨2021, 7, 13⟩

/-- Source: Lei 46/2021 [corpo] art. 2 n.º 1 (vigor 1900-01-01). The extraordinary contest must be opened
within the 30 days after publication. -/
def contestOpenedInTime (opened : Date) : Prop := lei46Pub < opened ∧ opened ≤ lei46Pub.addDays 30

/-- Source: Lei 46/2021 [corpo] art. 2 n.ºs 2–4 (vigor 1900-01-01). Permanent bond: through a vacancy of
the contest (vacancies fixed by portaria from permanent needs), or automatically for a teacher with more
than three successive contracts with annual and complete timetables (n.º 3, "sem prejuízo" of n.º 2). -/
def permanentBond (successiveAnnualComplete : Nat) (wonVacancy : Bool) : Prop :=
  wonVacancy = true ∨ successiveAnnualComplete > 3

/-- Source: Lei 46/2021 [corpo] art. 4 (vigor 1900-01-01). Regulation within 30 days of publication, with
mandatory negotiation with the unions. -/
def lei46RegulationOk (date : Date) (negotiated : Bool) : Prop :=
  date ≤ lei46Pub.addDays 30 ∧ negotiated = true

theorem lei46_regulation_same_day_as_contest : lei46Pub.addDays 30 = ⟨2021, 8, 12⟩ := by decide +kernel

theorem automatic_bond_independent_of_vacancies (n : Nat) (h : n ≥ 4) : permanentBond n false := by
  unfold permanentBond; omega

/-! ## Lei 63/2023 -/

def lei63Pub : Date := ⟨2023, 11, 16⟩

/-- Source: Lei 63/2023 [corpo] art. 3 (vigor 1900-01-01). The Government amends Portaria 166/2019 (post of
protected-area director) within 120 days of publication. -/
def lei63AmendmentDeadline : Date := lei63Pub.addDays 120

/-- Source: Lei 63/2023 [corpo] art. 4 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei63EntryIntoForce : Date := lei63Pub.addDays 30

theorem lei63_deadline_after_entry :
    lei63EntryIntoForce = ⟨2023, 12, 16⟩ ∧ lei63AmendmentDeadline = ⟨2024, 3, 15⟩ ∧
    lei63AmendmentDeadline.toDays = lei63EntryIntoForce.toDays + 90 := by
  decide +kernel

/-! ## Portaria 694/1979 — CPO -/

/-- Source: Portaria 694/1979 [corpo] art. 3 n.º 5 (vigor 1982-02-14). Members are appointed for two years,
extendable by successive one-year periods: a term ending after `y` years is lawful iff `y ≥ 2`. -/
def cpoTermLawful (years : Nat) : Prop := years ≥ 2

/-- Source: Portaria 694/1979 [corpo] art. 3 n.ºs 1–3 (vigor 1982-02-14). Maximum size of the CPO:
president + one per relevant ministry/secretariat (`ministries`) + Navy + Air Force + Madeira + Azores
+ six personalities of recognised merit. -/
def cpoMaxSize (ministries : Nat) : Nat := 1 + ministries + 1 + 1 + 2 + 6

/-! ## Portaria 334/1984 — QPMM promotions -/

/-- Promotion targets of art. 4. Group-4 targets cover the three parallel careers (sota-patrão/patrão,
maquinista, electricista). -/
inductive Target
  | guarda3 | guarda2 | agente2 | primeira1 | subchefe | chefe | subinspector | inspector
  | g4Second | g4First | g4Top | g4Chief
  | pratico1 | praticoMor
  | far3 | far2 | far1 | farSub | farTecSub | farChefe | farTecChefe
  deriving DecidableEq, Repr

/-- Special requirements: minimum years in the source category, a course, minimum years of tirocínio,
psychological profile. -/
structure Req where
  years : Nat
  course : Bool := false
  tirocinio : Nat := 0
  psych : Bool := false
  deriving Repr

/-- Source: Portaria 334/1984 [corpo] art. 4 (vigor 1985-12-02). Special promotion conditions per target
(subinspector and inspector are "qualquer tempo": 0 years; the subchefe route to subinspector is in
`subinspectorEligible`). -/
def req : Target → Req
  | .guarda3 => { years := 1, course := true }
  | .guarda2 => { years := 4 }
  | .agente2 => { years := 4, course := true }
  | .primeira1 => { years := 1 }
  | .subchefe => { years := 2, course := true }
  | .chefe => { years := 2, psych := true }
  | .subinspector => { years := 0 }
  | .inspector => { years := 0 }
  | .g4Second => { years := 2, course := true }
  | .g4First => { years := 4 }
  | .g4Top => { years := 1, course := true }
  | .g4Chief => { years := 2 }
  | .pratico1 => { years := 1 }
  | .praticoMor => { years := 2 }
  | .far3 => { years := 1, course := true, tirocinio := 1 }
  | .far2 => { years := 4 }
  | .far1 => { years := 1, tirocinio := 4 }
  | .farSub => { years := 2, course := true, tirocinio := 1 }
  | .farTecSub => { years := 2 }
  | .farChefe => { years := 1, tirocinio := 1 }
  | .farTecChefe => { years := 2 }

/-- A candidate's record in the source category. -/
structure Cand where
  years : Nat
  course : Bool
  tirocinio : Nat
  psych : Bool

/-- Source: Portaria 334/1984 [corpo] art. 4 (vigor 1985-12-02). The candidate meets the special conditions. -/
def meets (t : Target) (c : Cand) : Prop :=
  c.years ≥ (req t).years ∧ ((req t).course → c.course) ∧ c.tirocinio ≥ (req t).tirocinio ∧
  ((req t).psych → c.psych)

/-- Source: Portaria 334/1984 [corpo] art. 4 grupos 1-3 g) (vigor 1985-12-02). Subinspector: a chefe with
any time, or a subchefe meeting the conditions for immediate promotion (to chefe). -/
def subinspectorEligible (isChefe : Bool) (c : Cand) : Prop :=
  isChefe = true ∨ meets .chefe c

/-- Source: Portaria 334/1984 [corpo] art. 16 (vigor 1900-01-01). Exemption from the complementary course
for sota-patrões of 1st/2nd class and maquinistas/electricistas of 2nd class promoted until 1979-01-16. -/
def art16Exempt (inExemptCategory : Bool) (promotedOn : Date) : Prop :=
  inExemptCategory = true ∧ promotedOn ≤ ⟨1979, 1, 16⟩

/-- Art. 4 combined with art. 16: the course requirement for group-4 top promotion is waived when exempt. -/
def meetsWith16 (t : Target) (c : Cand) (exempt : Bool) : Prop :=
  meets t { c with course := c.course || (exempt && t == .g4Top) }

/-- Minimum years of effective service from guarda auxiliar to chefe (guarda 3.ª → 2.ª → 1.ª → subchefe →
chefe). -/
theorem guarda_aux_to_chefe_min_years :
    (req .guarda3).years + (req .guarda2).years + (req .primeira1).years + (req .subchefe).years +
      (req .chefe).years = 10 := rfl

theorem faroleiro_aux_to_chefe_min_years :
    (req .far3).years + (req .far2).years + (req .far1).years + (req .farSub).years +
      (req .farChefe).years = 9 := rfl

/-- The subchefe route to subinspector requires exactly the chefe conditions (2 years and psych profile). -/
theorem subinspector_via_subchefe_needs_chefe (c : Cand) :
    subinspectorEligible false c ↔ c.years ≥ 2 ∧ c.psych = true := by
  simp [subinspectorEligible, meets, req]

/-- Art. 16 changes the outcome only for the group-4 top promotion. -/
theorem art16_only_affects_group4_top (t : Target) (c : Cand) (e : Bool) (h : t ≠ .g4Top) :
    meetsWith16 t c e ↔ meets t c := by
  cases t <;> simp_all [meetsWith16, meets, req]

/-- Source: Portaria 334/1984 [corpo] art. 7 a) (vigor 1900-01-01). Time in category minus unlimited leave,
registered leave, unlawful absence and suspensive penalties. -/
def baseEffective (inCategory excludedA : Nat) : Nat := inCategory - excludedA

/-- A sickness / board-leave absence: start day, length in days, exempt (tuberculosis or service-acquired). -/
structure Absence where
  start : Nat
  len : Nat
  exempt : Bool

/-- Merge non-exempt absences (sorted by start) into chains: a gap under 30 days continues the chain.
Each chain is (end day, accumulated absence days). -/
def chains (as : List Absence) : List (Nat × Nat) :=
  (as.filter (fun a => !a.exempt)).foldl
    (fun acc a =>
      match acc with
      | (e, n) :: rest => if a.start < e + 30 then (a.start + a.len, n + a.len) :: rest
                          else (a.start + a.len, a.len) :: acc
      | [] => [(a.start + a.len, a.len)])
    []

/-- Source: Portaria 334/1984 [corpo] art. 7 b), c) (vigor 1900-01-01). Days not counted: for each chain of
absences joined by gaps under 30 days, the days beyond the 12-month cap (`cap` days); tuberculosis and
service-acquired illness excluded from this rule. -/
def sicknessExcluded (cap : Nat) (as : List Absence) : Nat :=
  (chains as).foldl (fun s ch => s + (ch.2 - cap)) 0

/-- Source: Portaria 334/1984 [corpo] art. 7 (vigor 1900-01-01). Effective service in the category. -/
def effectiveService (cap inCategory excludedA : Nat) (as : List Absence) : Nat :=
  baseEffective inCategory excludedA - sicknessExcluded cap as

/-- Two 200-day absences 29 days apart are one chain (cap 365 → 35 days lost)… -/
theorem short_gap_merges :
    sicknessExcluded 365 [⟨0, 200, false⟩, ⟨229, 200, false⟩] = 35 := by decide
/-- …but 30 days apart they are separate and nothing is lost; exempt illness never counts. -/
theorem gap_resets_cap :
    sicknessExcluded 365 [⟨0, 200, false⟩, ⟨230, 200, false⟩] = 0 ∧
    sicknessExcluded 365 [⟨0, 500, true⟩] = 0 := by decide

/-- Reading of art. 14 c) "prorrogado até ao máximo de 90 dias". -/
inductive PosseReading | totalNinety | extensionNinety
  deriving DecidableEq

/-- Source: Portaria 334/1984 [corpo] art. 14 b), c) (vigor 1900-01-01). Last day (counted from publication
of the appointment in the DR) to take office: 30 days; with an extension by despacho of the CEMA for
"motivos ponderosos devidamente comprovados", up to 90 days. -/
def posseLimit (r : PosseReading) (extended : Bool) : Nat :=
  if extended then (match r with | .totalNinety => 90 | .extensionNinety => 30 + 90) else 30

/-- Source: Portaria 334/1984 [corpo] art. 14 a), d) (vigor 1900-01-01). The promotion holds iff the candidate
meets aptidão física (n.º 2 d)), has no impeditive penalties, and takes office within the limit; otherwise
he is deemed to have withdrawn. -/
def promotionHolds (r : PosseReading) (physicalOk noPenalties extended : Bool) (day : Nat) : Prop :=
  physicalOk = true ∧ noPenalties = true ∧ day ≤ posseLimit r extended

theorem posse_A_le_B (e : Bool) : posseLimit .totalNinety e ≤ posseLimit .extensionNinety e := by
  cases e <;> decide

theorem posse_readings_differ (d : Nat) :
    (promotionHolds .extensionNinety true true true d ∧ ¬ promotionHolds .totalNinety true true true d)
      ↔ 90 < d ∧ d ≤ 120 := by
  simp [promotionHolds, posseLimit]; omega

/-- Source: Portaria 334/1984 [corpo] art. 15 a) 1), c) (vigor 1985-12-02). The substitute exam is held at
least 15 days after the end of the admission period, and may be repeated once only when authorised
(reconhecido interesse para o serviço). -/
def examValid (admissionEnd examDay attempts : Nat) (repeatAuthorised : Bool) : Prop :=
  examDay ≥ admissionEnd + 15 ∧ attempts ≤ (if repeatAuthorised then 2 else 1)

/-- Source: Portaria 334/1984 [corpo] art. 15 d), e) (vigor 1985-12-02). A new exam taken to improve keeps the
previous classification when it does not improve; the approval is valid for all later promotions. -/
def classificationAfter (previous new : Nat) : Nat := max previous new

theorem exam_never_worsens (p n : Nat) : classificationAfter p n ≥ p := Nat.le_max_left p n

/-! ## Portaria 683/1993 — CRAF of the IGM -/

/-- Source: Portaria 683/1993 [corpo] art. 3 n.ºs 3–4 (vigor 1900-01-01). Extraordinary meetings on the
president's initiative, (plenary) at the request of the coordinating commission, or at the request of at
least one third of the members. Plenary ordinarily twice a year, commission every two months. -/
def extraordinaryMeeting (members requesters : Nat) (president commissionRequest isPlenary : Bool) : Prop :=
  president = true ∨ (isPlenary = true ∧ commissionRequest = true) ∨ 3 * requesters ≥ members

def ordinaryMeetingsPerYear (isPlenary : Bool) : Nat := if isPlenary then 2 else 6

/-- Source: Portaria 683/1993 [corpo] art. 4 n.ºs 1–2 (vigor 1900-01-01). Valid meeting: convened at least 15
days before, majority of members present. -/
def crafMeetingValid (members present noticeDays : Nat) : Prop :=
  noticeDays ≥ 15 ∧ Law.Majorias.Votes.quorumReg members present

/-- Reading of "maioria de votos dos membros presentes". -/
inductive VoteReading | plurality | absolutePresent

/-- Source: Portaria 683/1993 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Motion passes by majority of the
votes of those present; on a tie the president's casting vote decides. -/
def crafPasses (r : VoteReading) (present f a : Nat) (presidentFor : Bool) : Prop :=
  match r with
  | .plurality => Law.Majorias.Votes.plurality f a ∨ (f = a ∧ presidentFor = true)
  | .absolutePresent => Law.Majorias.Votes.absPresent present f ∨ (f = a ∧ presidentFor = true)

theorem craf_readings_differ :
    crafPasses .plurality 5 2 1 false ∧ ¬ crafPasses .absolutePresent 5 2 1 false := by
  simp [crafPasses, Law.Majorias.Votes.plurality, Law.Majorias.Votes.absPresent]

/-- Investigator categories in increasing order (estagiário 0 … coordenador 4). -/
abbrev Rank := Nat
abbrev coordinator : Rank := 4

/-- Source: Portaria 683/1993 [corpo] art. 4 n.º 4 (vigor 1900-01-01). On matters concerning investigators of
category `c`, only members of a higher category vote; for coordinators, those of equal category vote. -/
def mayVote (member c : Rank) : Prop :=
  member > c ∨ (c ≥ coordinator ∧ member ≥ c)

theorem same_rank_never_votes_below_coordinator (r : Rank) (h : r < coordinator) : ¬ mayVote r r := by
  simp only [mayVote, coordinator, Rank] at *; omega

theorem coordinator_votes_on_coordinators : mayVote coordinator coordinator := by
  unfold mayVote; decide

/-- Source: Portaria 683/1993 [corpo] art. 7 n.ºs 4–5 (vigor 1900-01-01). Training programme for year `y`
due by 30 November of `y-1`; report on year `y` due by the end of February of `y+1`. -/
def programmeDeadline (y : Nat) : Date := ⟨y - 1, 11, 30⟩
def reportDeadline (y : Nat) : Date := ⟨y + 1, 2, Date.daysInMonth (y + 1) 2⟩

theorem report_deadline_leap : reportDeadline 2027 = ⟨2028, 2, 29⟩ ∧ reportDeadline 2026 = ⟨2027, 2, 28⟩ := by
  decide

/-! ## Portaria 310/1995 — protectors of the ISN -/

inductive Protector | honorario | benfeitor | subscritor

/-- Source: Portaria 310/1995 [corpo] art. 8 n.º 2 a)-c) (vigor 2013-11-19). Categories: honorário by
portaria de louvor; benfeitor by a single donation ≥ 25 000 € or > 30 000 € in instalments within 6 months;
subscritor with joia of 120 € and monthly quotas of at least 10 €. -/
def qualifies : Protector → (louvor : Bool) → (oneOff instalments : Cents) → (instalmentMonths : Nat) →
    (joia monthly : Cents) → Prop
  | .honorario, l, _, _, _, _, _ => l = true
  | .benfeitor, _, o, i, m, _, _ => o ≥ 2500000 ∨ (i > 3000000 ∧ m ≤ 6)
  | .subscritor, _, _, _, _, j, q => j ≥ 12000 ∧ q ≥ 1000

/-- A donor of 27 000 € qualifies as benfeitor at once, but not if paid in instalments over 6 months; and
exactly 30 000 € in instalments does not qualify. -/
theorem benfeitor_gap :
    qualifies .benfeitor false 2700000 0 0 0 0 ∧ ¬ qualifies .benfeitor false 0 2700000 6 0 0 ∧
    ¬ qualifies .benfeitor false 0 3000000 6 0 0 := by
  simp [qualifies]

/-! ## Portaria 1456-A/1995 — safety signs -/

inductive SignKind | prohibition | warning | obligation | rescue | fire
  deriving DecidableEq

inductive Shape | circle | triangle | rectangle | square
  deriving DecidableEq

/-- Source: Portaria 1456-A/1995 [corpo] art. 5 n.ºs 5-9 (vigor 1900-01-01). Admissible shapes. -/
def shapeOk : SignKind → Shape → Bool
  | .prohibition, s => s == .circle
  | .warning, s => s == .triangle
  | .obligation, s => s == .circle
  | .rescue, s => s == .rectangle || s == .square
  | .fire, s => s == .rectangle || s == .square

/-- Source: Portaria 1456-A/1995 [corpo] art. 5 n.ºs 5-9 (vigor 1900-01-01). Minimum coverage (milli-percent)
of the safety colour: red ≥ 35 % on prohibition signs; yellow / blue / green / red background ≥ 50 % on the
others. -/
def minCoverage : SignKind → Rate
  | .prohibition => 35000
  | _ => 50000

/-- Source: Portaria 1456-A/1995 [corpo] art. 5 n.ºs 5-9 (vigor 1900-01-01). A sign conforms: right shape,
enough colour, and (prohibition) a diagonal at 45°. -/
def signOk (k : SignKind) (s : Shape) (coverage : Rate) (diagonalDeg : Nat) : Prop :=
  shapeOk k s = true ∧ coverage ≥ minCoverage k ∧ (k = .prohibition → diagonalDeg = 45)

theorem prohibition_red_floor_lower (k : SignKind) : minCoverage .prohibition ≤ minCoverage k := by
  cases k <;> decide

/-- Source: Portaria 1456-A/1995 [corpo] art. 7 n.ºs 1-2 (vigor 2015-06-16). Containers and visible pipes with
hazardous substances must bear the CLP pictograms, except containers used for at most two days or whose
content varies frequently, provided alternative measures give the same protection. -/
def labelRequired (hazardous : Bool) (daysUsed : Nat) (contentVaries alternativeMeasures : Bool) : Prop :=
  hazardous = true ∧ ¬ ((daysUsed ≤ 2 ∨ contentVaries = true) ∧ alternativeMeasures = true)

/-- Source: Portaria 1456-A/1995 [corpo] art. 7 n.º 7 (vigor 2015-06-16). Storage areas need a warning sign
(or marking) unless the packaging labels already have the required dimensions. -/
def storageSignRequired (storesHazardous labelsLargeEnough : Bool) : Prop :=
  storesHazardous = true ∧ labelsLargeEnough = false

/-- Source: Portaria 1456-A/1995 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Entry into force 90 days after
publication (1995-12-11). -/
def entryIntoForce1456A : Date := Date.addDays ⟨1995, 12, 11⟩ 90

theorem entry_into_force_1456A : entryIntoForce1456A = ⟨1996, 3, 10⟩ := by decide +kernel

/-! ## Portaria 356/1995 and 1142/1995 — contingents -/

/-- Source: Portaria 356/1995 [corpo] art. 3 n.º 1 (vigor 1997-07-16). Contingents (milli-percent): teachers,
Ministry of Health nurses, Azores, other ministries, others. -/
def contingents356 : List Rate := [10000, 70000, 10000, 5000, 5000]

/-- Source: Portaria 1142/1995 [decreto] art. 3 n.º 1 (vigor 1995-10-31). Contingents (milli-percent):
teachers, Ministry of Health nurses, Autonomous Regions, other ministries, others. -/
def contingents1142 : List Rate := [10000, 60000, 10000, 10000, 5000]

/-- Places per contingent for `V` vacancies (integer division; rounding unspecified).
Source: Portaria 356/1995 [corpo] art. 3 n.º 1 (vigor 1997-07-16); Portaria 1142/1995 [decreto] art. 3 n.º 1
(vigor 1995-10-31). -/
def places (V : Int) (cs : List Rate) : List Int := cs.map (fun p => V * p / 100000)

theorem contingents_356_sum : contingents356.foldl (· + ·) 0 = 100000 := by decide

/-- Finding: the contingents of Portaria 1142/1995 add up to 95 %. -/
theorem contingents_1142_sum : contingents1142.foldl (· + ·) 0 = 95000 := by decide

/-- Finding: with 100 vacancies, 5 places belong to no contingent (n.º 2 only reallocates unused
places of a contingent). -/
theorem unallocated_1142 : 100 - (places 100 contingents1142).foldl (· + ·) 0 = 5 := by decide

/-! ## Portaria 261/1995 — Hospital de Sobral Cid -/

/-- Meetings (month indices, increasing) respect a maximum spacing `k` from month `start`. -/
def spacedAtMost (k start : Nat) : List Nat → Prop
  | [] => True
  | m :: ms => m ≤ start + k ∧ spacedAtMost k m ms

/-- Source: Portaria 261/1995 [corpo] art. 17 n.º 3 (vigor 1900-01-01). The conselho técnico meets in plenary
when convened and at least every three months. -/
def conselhoTecnicoOk (start : Nat) (meetings : List Nat) : Prop := spacedAtMost 3 start meetings

/-- Source: Portaria 261/1995 [corpo] art. 18 n.º 2 (vigor 1900-01-01). The comissão médica meets ordinarily
every six months (extraordinary meetings when convened by its president). -/
def comissaoMedicaOrdinaryOk (start : Nat) (ordinary : List Nat) : Prop := spacedAtMost 6 start ordinary

end Law.Acts.Varios.P2069
