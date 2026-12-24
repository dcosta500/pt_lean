import Law.Common
import Law.Prazos.Counting

/-!
# DL 248-A/1999, batch 020: bases of the motorway concession (anexo, Bases XXXVII to LXVIII)

## Articles formalized
* Base XXXVII: inspection (vistoria) request at least 15 days ahead; opening to traffic only with accessibility;
  provisional opening with finishing works; act of reception; final project within one year of the inspections.
* Base XXXIX: demarcation and cadastral plan (scale not below 1:2000) within one year of the inspection report.
* Base XL: at most 50 km between consecutive service areas on lanços to build, unless specific legislation allows it.
* Base XLII: fate of service-area contracts at the term (lapse; free assignment if demanded ≥ 20 working days ahead)
  and at redemption (resgate).
* Base XLIII: service areas in operation at most six months after the lanço enters service.
* Base XLIV: pavement-liability exemption of n.º 4; 90-day deadline for amending the Plano de Controlo de Qualidade.
* Base XLV: transfer of the existing lanços at 24h of the signing date, inspection within 30 days, price
  € 54 867 768,68 due on the signing date.
* Base XLVIII: class-1 eligibility of n.º 2; tariff ratio caps (class 4 ≤ 2,5 × class 1; classes 2, 3 ≤ 1,75 and
  2,25 × class 1); ascending order of classes; class-1 per-km tariffs per section.
* Base L: annual update only in January; communication of new tariffs at least 15 days before they apply.
* Base LIII: toll exemptions, exemption titles, their validity (2 years; at most 6 months for service entities).
* Base LV: 60-day tacit authorisation of the assignment of the O&M contract; 90-day deadline for amending the manual.
* Base LV-A: penalty-free lane closures up to 20 000 (day, 7h-21h) and 30 000 (night) lane × km × h per year.
* Base LIX: quarterly complaints report within 30 days after the quarter.
* Base LXII: prior approval of project contracts on pain of nullity; 30 working days, suspended by requests for
  clarification; tacit approval.
* Base LXV-B: availability (n.º 15, 22 to 24), reconciliation party (n.º 6, 11), payment calendar (n.º 10), interest
  on late payments (n.º 12 to 14), pro-rating at the term (n.º 9).
* Base LXV-BA: on-account retention of tolls; invoice by day 10 of the payment months.
* Base LXV-BB: equal sharing of operational gains, year by year.
* Base LXV-BC: 20 % of the shortfall of the Concedente's major pavement repair costs below € 49 731 080,85.
* Base LXV-C: 25 % toll-revenue remuneration when real traffic exceeds the contract's.
* Base LXV-E: 20 % of net toll revenue to EP in the extension period.
* Base LXVII: the caução must exist before the contract takes effect and last until one year after the term.
* Base LXVIII: caução amounts (initial € 2 493 989,48, 5 % reinforcement, 1 % after entry into service, floor,
  1 % of total investment updated by IPC), tacit approval in 30 working days, replenishment within one month,
  withdrawal within one year of the term.

## Modelling choices and readings
* Money in cents (`Cents`), percentages in milli-percent (`Rate`); a percentage of an amount is kept exact with
  `scaled` (10⁻⁵ cent). Per-km tariffs of Base XLVIII are in tenths of a cent (€ 0,045 = 45).
* The periods of the bases «contam-se em dias ou meses seguidos de calendário, salvo quando
  contenham a indicação de dias úteis, caso em que apenas se contam os dias em que os serviços da
  Administração Pública se encontrem abertos ao público em Lisboa» (base LXXXVI-A). "Dias úteis"
  are input counts of those days, so neither the municipal holiday of Lisboa nor a "tolerância de
  ponto" counts. The base does not say what happens to an end on a closed day, so CC arts. 279 e)
  and 296 apply, as in `P019`: the end of a period for an act, and a fixed last day, move off a
  Sunday or a holiday (`fimPrazo`; bases XXXVII n.º 8, XXXIX, XLIII, XLIV, XLV, LV n.º 7, LIX, LXV-B
  n.º 10 e), LXV-BA and LXVIII n.ºs 9 and 11). Other reading: base LXXXVI-A is the whole rule, and
  no end moves. Notices in advance (XXXVII n.º 2, L, LXV-B n.º 10 c)) and the time the caução lasts
  do not move. The 60 days of base LV n.º 2 are a count of days without dates: if the last one is a
  Sunday or a holiday, the tacit authorisation comes too early. "Um ano"/"seis meses"/"um mês" are
  calendar months added with the day clamped to the end of the target month (`addMonths`).
* Judgment conditions (accessibility "imprescindíveis", "razões atendíveis", "motivos inerentes ao serviço",
  level-of-service B, safety conditions) are `Bool` inputs.
* Base XLVIII n.º 2: the two conditions a) and b) are read as cumulative (adhesion to electronic tolling and proof of
  the requirements before its operator).
* Base LXV-B n.º 12 and 14 "após o trigésimo primeiro dia e por um período de 30 dias": the Euribor + 1 % window is
  read as days 31 to 60 of delay (reading A, `reconRateA`); a literal "after day 31" gives days 32 to 61 (reading B).
  They differ only on day 31 and day 61 (`recon_interest_readings_differ_only_at_31_61`).
* Base LXV-B n.º 11 compares "a soma dos pagamentos efetuados ... ao abrigo da alínea a) do n.º 10" with the annual
  remuneration. Base LXV-BA n.º 2 deducts the toll retentions from those a) payments. If "payments under a)" means the
  net cash payments, n.º 11 can name the wrong party relative to n.º 10 b) (which counts the retentions); read as
  including the retentions, both agree. `n11_net_reading_can_disagree` shows the case. Read with Base LXV-BA n.º 1
  (retentions are payments on account of the same remuneration) the second reading is the natural one: a note.
* Base LXVIII: the caução is the initial amount plus, per lanço, the 5 % reinforcements while under construction or
  1 % of its investment once in service, and never below the floor of n.º 3.

## Notes (not findings)
* Base XLVIII n.º 4 and n.º 5 state the same caps (1,75 and 2,25), one "a definir pelo ME", the other by the MOPTC
  (older ministry name); the duplicated paragraph changes nothing (`ratio_caps_n4_n5_same`).
* Base XLVIII n.º 1: the class table is "ver tabela no documento original"; only the ascending order is encoded.
  Base L n.º 1 update formula and Base LXV-B n.º 1 to 3, 5, 7, 21 formulas are images ("ver documento original");
  their results are inputs.
* Base LXV-B n.º 6 and n.º 11 leave equality (equal indices; payments equal to remuneration) with no increment and no
  reconciliation payment, which is the obvious outcome (`reconciliation_party_trichotomy`).
* Base LXV-B: late a) instalments bear Euribor + 1 % from the first day without limit (n.º 13), while late
  reconciliation payments bear nothing for 30 days and switch to the legal rate after day 60 (n.º 12, 14).
* Base LXVIII n.º 3 floors "o valor da caução determinado nos termos do número anterior"; n.º 4 (after full entry into
  service, 1 % of total investment updated by IPC) is literally outside n.º 3, so a value below € 2 493 989,48 is
  not excluded by the words (`full_service_caucao_not_floored_literally`); `caucaoN4Floored` gives the other reading.
  With motorway investments this never matters in practice.
* Base LXV-BB n.º 1 (studies "até ao final de 2015") is spent; the sharing rule of n.º 2 to 5 remains.
* Base LXV-BC n.º 1: updating "a dezembro de 2012, à taxa de 6,08 %" is done outside (input `updatedCosts`).

## Findings
* `caucao_withdrawable_while_required`: depends on the reading. Base LXVIII n.º 11 says that «A
  caução poderá ser levantada pela Concessionária dentro do prazo de um ano a contar da data do
  Termo da Concessão»; n.º 1 a) says that it «manter-se-á em vigor até um ano após a data do Termo
  da Concessão», and Base LXVII a) has the same term.
  - n.º 11 allows the withdrawal on any day of that year: on each of them the caução must remain in
    force and can be withdrawn, so the guarantee after the term can be removed at once;
  - n.º 11 only deals with the procedure of the withdrawal, which takes effect once the year of
    n.º 1 a) has run. No defect.

## Left out
The descriptive lists (Base XXXVII n.º 3 indispensable works, Base XL n.º 3 and 5, Base XLIV n.º 1 to 3, 7, Base LV
n.º 4, Base LXV-B n.º 19, 20 metric) and the location of the service areas (Base XL n.º 5, 6) are not computable.
-/

namespace Law.Acts.DL_248_A_1999.P020

open Law
open Law.Prazos (pt ccOpen roll)

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Last day of a period for an act: a Sunday or a holiday passes to the next open day.

Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def fimPrazo (d : Date) : Date := Date.ofDays (roll (ccOpen pt) d.toDays)

/-- `a` on or before `b`. -/
def onOrBefore (a b : Date) : Bool := decide (a ≤ b)

example : addMonths ⟨2024, 8, 31⟩ 6 = ⟨2025, 2, 28⟩ := by decide
example : addMonths ⟨2024, 2, 29⟩ 12 = ⟨2025, 2, 28⟩ := by decide

/-! ## Base XXXVII — entry into service of the built motorways -/

/-- Source: DL 248-A/1999 [anexo] art. Base XXXVII n.º 2 (vigor 2015-06-19). The inspection request reaches the
Concedente at least 15 days before the intended start of the inspection. -/
def inspectionRequestTimely (received intendedStart : Date) : Bool :=
  onOrBefore (received.addDays 15) intendedStart

/-- Outcome of the inspection of a lanço. -/
inductive OpeningOutcome
  | refused          -- unfavourable inspection, or accessibility not ensured
  | definitive       -- favourable, no finishing works
  | provisional      -- favourable with finishing works: provisional opening by despacho, new inspection
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] art. Base XXXVII n.º 4 (vigor 2015-06-19). Opening to traffic: only with the
accessibility conditions ensured (n.º 4); favourable inspection with finishing works gives a provisional authorisation
and a new inspection (n.º 5, 6). -/
def openingOutcome (favourable accessibilityEnsured finishingWorks : Bool) : OpeningOutcome :=
  if !(favourable && accessibilityEnsured) then .refused
  else if finishingWorks then .provisional else .definitive

/-- Source: DL 248-A/1999 [anexo] art. Base XXXVII n.º 7 (vigor 2015-06-19). Act of reception: the homologated
favourable inspection report, or, with finishing works, the report after their inspection declaring the work
receivable. -/
def receptionAct (favourableHomologated finishingWorks finishingReportReceivable : Bool) : Bool :=
  favourableHomologated && (!finishingWorks || finishingReportReceivable)

/-- Source: DL 248-A/1999 [anexo] art. Base XXXVII n.º 8 (vigor 2015-06-19). Final written and drawn project
delivered within one year of the inspections. -/
def finalProjectTimely (inspection delivered : Date) : Bool :=
  onOrBefore delivered (fimPrazo (addMonths inspection 12))

theorem no_opening_without_accessibility (f w : Bool) :
    openingOutcome f false w = .refused := by
  cases f <;> cases w <;> rfl

/-! ## Base XXXIX — demarcation and cadastral plan -/

/-- Source: DL 248-A/1999 [anexo] art. Base XXXIX n.º 1 (vigor 2015-06-19). Scale "não inferior a 1:2000": a
scale 1:`denominator` is admissible iff `denominator ≤ 2000`. -/
def cadastralScaleOk (denominator : Nat) : Bool := 0 < denominator && denominator ≤ 2000

/-- Source: DL 248-A/1999 [anexo] art. Base XXXIX n.º 2 (vigor 2015-06-19). Demarcation and plan concluded within one
year of the inspection report on the entry into service of each lanço. -/
def demarcationTimely (inspectionReport concluded : Date) : Bool :=
  onOrBefore concluded (fimPrazo (addMonths inspectionReport 12))

/-! ## Base XL — service areas -/

/-- Source: DL 248-A/1999 [anexo] art. Base XL n.º 4 (vigor 2015-06-19). Distance (metres) between consecutive service
areas on lanços to build: at most 50 km, unless specific legislation allows more. -/
def serviceAreaSpacingOk (distanceM : Nat) (specificLegislationAllows : Bool) : Bool :=
  distanceM ≤ 50000 || specificLegislationAllows

/-! ## Base XLII — extinction of service-area contracts -/

/-- How the concession ends. -/
inductive ConcessionEnd | term | redemption
  deriving DecidableEq, Repr

/-- Fate of a service-area contract with a third party. -/
inductive ContractFate
  | lapses              -- caducidade, at the concessionaire's risk (n.º 1)
  | assignedFree        -- position assigned free of charge to the Concedente (n.º 2)
  | assumedByConcedente -- resgate (n.º 3)
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] art. Base XLII n.º 2 (vigor 2015-06-19). At the term, contracts lapse unless the
Concedente demanded the free assignment at least 20 working days before the term; at redemption the Concedente takes
them over. `demandWorkingDaysBefore = none` means no demand. -/
def serviceAreaContractFate (e : ConcessionEnd) (demandWorkingDaysBefore : Option Nat) : ContractFate :=
  match e with
  | .redemption => .assumedByConcedente
  | .term =>
    match demandWorkingDaysBefore with
    | some k => if 20 ≤ k then .assignedFree else .lapses
    | none => .lapses

/-! ## Base XLIII — service areas in operation -/

/-- Source: DL 248-A/1999 [anexo] art. Base XLIII (vigor 1900-01-01). The service area starts operating at the latest
six months after the entry into service of its lanço. -/
def serviceAreaOperatingTimely (lancoInService operating : Date) : Bool :=
  onOrBefore operating (fimPrazo (addMonths lancoInService 6))

/-! ## Base XLIV — maintenance -/

/-- Source: DL 248-A/1999 [anexo] art. Base XLIV n.º 4 (vigor 2015-06-19). The concessionaire answers for
non-conformity with the quality standards, except for pavement standards proven affected by a major pavement repair
borne by the Concedente that was needed and not done in time for a cause attributable to the Concedente. -/
def liableForStandard (nonConform pavementStandard provenAffectedByGRP grpBorneByConcedente grpNeeded
    lateByConcedente : Bool) : Bool :=
  nonConform &&
    !(pavementStandard && provenAffectedByGRP && grpBorneByConcedente && grpNeeded && lateByConcedente)

/-- Source: DL 248-A/1999 [anexo] art. Base XLIV n.º 9 (vigor 2015-06-19). Agreement amending the Plano de Controlo
de Qualidade after a change of law: within 90 days of its entry into force, unless the law sets another period. -/
def pcqAmendmentDeadline (lawInForce : Date) (lawPeriod : Option Nat) : Date :=
  fimPrazo (lawInForce.addDays (lawPeriod.getD 90))

/-! ## Base XLV — transfer of the existing lanços -/

/-- Source: DL 248-A/1999 [anexo] art. Base XLV n.º 6 (vigor 2015-06-19). Global price paid by the concessionaire for
the transfer of the existing lanços, due on the signing date (cents). -/
def transferPrice : Cents := 5486776868

/-- Source: DL 248-A/1999 [anexo] art. Base XLV n.º 3 (vigor 2015-06-19). The joint ad perpetuam rei memoriam
inspection takes place within 30 days of the signing date. -/
def transferInspectionTimely (signing inspection : Date) : Bool :=
  onOrBefore signing inspection && onOrBefore inspection (fimPrazo (signing.addDays 30))

/-- Source: DL 248-A/1999 [anexo] art. Base XLV n.º 1 (vigor 2015-06-19). Exploitation and conservation of the
existing lanços are the concessionaire's from 24h of the signing date (read: from the next day), and toll collection
may start from that date. -/
def concessionaireResponsible (signing d : Date) : Bool := decide (signing < d)

/-! ## Base XLVIII — toll tariffs -/

/-- Vehicle data relevant to Base XLVIII n.º 2. -/
structure Vehicle where
  lightPassengerOrMixed : Bool
  axles : Nat
  grossWeightKg : Nat
  seats : Nat
  heightFirstAxleCm : Nat
  fourWheelDrive : Bool   -- permanent or selectable
  deriving Repr

/-- Source: DL 248-A/1999 [anexo] art. Base XLVIII n.º 2 (vigor 2015-06-19). Vehicles paying the class-1 tariff:
light passenger or mixed, two axles, 2300 kg < gross weight ≤ 3500 kg, at least five seats, height at the first axle
in [1,1 m; 1,3 m), no four-wheel drive, with the user adhering to electronic tolling and having proved the
requirements (a and b read as cumulative). -/
def paysClass1 (v : Vehicle) (electronicTolling provedRequirements : Bool) : Bool :=
  v.lightPassengerOrMixed && v.axles == 2 && 2300 < v.grossWeightKg && v.grossWeightKg ≤ 3500 && 5 ≤ v.seats &&
    110 ≤ v.heightFirstAxleCm && v.heightFirstAxleCm < 130 && !v.fourWheelDrive &&
    electronicTolling && provedRequirements

/-- Source: DL 248-A/1999 [anexo] art. Base XLVIII n.º 3 (vigor 2015-06-19). Tariffs per class (any unit) are
admissible iff ascending by class (n.º 1), class 4 ≤ 2,5 × class 1 (n.º 3) and classes 2 and 3 ≤ 1,75 and 2,25 ×
class 1 (n.º 4 and 5). -/
def tariffsAdmissible (t1 t2 t3 t4 : Nat) : Bool :=
  t1 ≤ t2 && t2 ≤ t3 && t3 ≤ t4 && 10 * t4 ≤ 25 * t1 && 100 * t2 ≤ 175 * t1 && 100 * t3 ≤ 225 * t1

/-- Source: DL 248-A/1999 [anexo] art. Base XLVIII n.º 5 (vigor 2015-06-19). The caps of n.º 5 (MOPTC), identical to
n.º 4 (ME). -/
def capsN5 (t1 t2 t3 : Nat) : Bool := 100 * t2 ≤ 175 * t1 && 100 * t3 ≤ 225 * t1

theorem ratio_caps_n4_n5_same (t1 t2 t3 t4 : Nat) (h : t1 ≤ t2 ∧ t2 ≤ t3 ∧ t3 ≤ t4 ∧ 10 * t4 ≤ 25 * t1) :
    tariffsAdmissible t1 t2 t3 t4 = capsN5 t1 t2 t3 := by
  obtain ⟨a, b, c, d⟩ := h
  simp [tariffsAdmissible, capsN5, a, b, c, d]

/-- A flat tariff (all classes equal) always satisfies the caps: the order and ratio rules never conflict. -/
theorem flat_tariff_admissible (t : Nat) : tariffsAdmissible t t t t = true := by
  simp [tariffsAdmissible]; omega

/-- Sections of the class-1 table. -/
inductive Section | en14Famalicao | famalicaoCeide | ceideAve | aveGuimaraes
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] art. Base XLVIII (vigor 2015-06-19). Class-1 tariff per km, tenths of a cent
(€ 0,045/km = 45). -/
def class1PerKm : Section → Nat
  | .en14Famalicao => 45
  | .famalicaoCeide => 46
  | .ceideAve => 50
  | .aveGuimaraes => 54

/-! ## Base L — tariff updates -/

/-- Source: DL 248-A/1999 [anexo] art. Base L n.º 1 (vigor 2015-06-19). Tariffs may be updated once a year, in
January, by despacho; `updatesThisYear` counts updates already made in the year. The IPC formula is an image. -/
def tariffUpdateAllowed (d : Date) (updatesThisYear : Nat) : Bool := d.m == 1 && updatesThisYear == 0

/-- Source: DL 248-A/1999 [anexo] art. Base L n.º 2 (vigor 2015-06-19). EP communicates the new tariffs (after IGF
opinion) at least 15 days before they enter into force. -/
def tariffNoticeTimely (communicated inForce : Date) : Bool :=
  onOrBefore (communicated.addDays 15) inForce

/-! ## Base LIII — toll exemptions -/

/-- The exempt entities of Base LIII n.º 1 a) to k). -/
inductive ExemptCategory
  | a | b | c | d | e | f | g | h | i_concessionaire | i_service | j | k
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] art. Base LIII n.º 2 (vigor 2015-06-19). A passage is exempt iff the vehicle falls
in n.º 1 and, except for h) (columns), carries a valid exemption title (n.º 3: an electronic device registered as
exempt); an exempt passage is not a Transaction (n.º 8). -/
def exemptPassage (cat : ExemptCategory) (validTitle : Bool) : Bool :=
  cat == .h || validTitle

/-- Source: DL 248-A/1999 [anexo] art. Base LIII n.º 4 (vigor 2015-06-19). Maximum validity (months) of an exemption
title: two years, renewable; for entities in the concessionaire's activity or service under i), at most six months
(n.º 5). -/
def titleMaxMonths : ExemptCategory → Nat
  | .i_service => 6
  | _ => 24

/-- Source: DL 248-A/1999 [anexo] art. Base LIII n.º 7 (vigor 2015-06-19). An exemption outside n.º 1 granted by the
concessionaire is lawful only for reasons inherent to the motorway service and with prior authorisation. -/
def extraExemptionLawful (serviceReason priorAuthorisation : Bool) : Bool := serviceReason && priorAuthorisation

/-! ## Base LV — operation and maintenance -/

/-- Source: DL 248-A/1999 [anexo] art. Base LV n.º 2 (vigor 2015-06-19). Assignment of the operator's position:
authorised if the Concedente authorises, or tacitly if silent for 60 days. -/
def operatorAssignmentAuthorised (decision : Option Bool) (daysSinceRequest : Nat) : Bool :=
  match decision with
  | some b => b
  | none => 60 < daysSinceRequest

/-- Source: DL 248-A/1999 [anexo] art. Base LV n.º 7 (vigor 2015-06-19). Agreement amending the Manual de Operação e
Manutenção after a change of law: within 90 days of its entry into force, unless the law sets another period. -/
def manualAmendmentDeadline (lawInForce : Date) (lawPeriod : Option Nat) : Date :=
  fimPrazo (lawInForce.addDays (lawPeriod.getD 90))

/-! ## Base LV-A — lane closures -/

/-- A closure, in lane × km × hour units, with its cause. -/
structure Closure where
  units : Nat
  daytime : Bool          -- between 7h and 21h
  thirdPartyWorks : Bool  -- works of third parties of Base LXV (a)
  forceMajeure : Bool     -- (b)(i)
  authorityOrder : Bool   -- (b)(ii)
  blockingAccident : Bool -- (b)(iii)
  deriving Repr

/-- Source: DL 248-A/1999 [anexo] art. Base LV-A n.º 1 (vigor 1900-01-01). Closures in a) and b) are not closures
for penalty purposes. -/
def countsForPenalty (c : Closure) : Bool :=
  !(c.thirdPartyWorks || c.forceMajeure || c.authorityOrder || c.blockingAccident)

/-- Daytime hour: from 7h up to 21h. -/
def isDaytimeHour (h : Nat) : Bool := 7 ≤ h && h < 21

/-- Source: DL 248-A/1999 [anexo] art. Base LV-A n.º 1 (vigor 1900-01-01). Lane × km × h of the year exceeding the
penalty-free allowance: 20 000 by day, 30 000 by night. -/
def closureExcess (cs : List Closure) : Nat × Nat :=
  let counted := cs.filter countsForPenalty
  let day := (counted.filter (·.daytime)).foldl (fun s c => s + c.units) 0
  let night := (counted.filter (!·.daytime)).foldl (fun s c => s + c.units) 0
  (day - 20000, night - 30000)

/-- Excluded closures never add to the excess. -/
theorem excluded_closure_irrelevant (c : Closure) (cs : List Closure) (h : countsForPenalty c = false) :
    closureExcess (c :: cs) = closureExcess cs := by
  unfold closureExcess
  rw [List.filter_cons_of_neg (by simp [h])]

/-! ## Base LIX — complaints -/

/-- Last day of quarter `q` (1 to 4). -/
def quarterEnd (y q : Nat) : Date :=
  match q with
  | 1 => ⟨y, 3, 31⟩
  | 2 => ⟨y, 6, 30⟩
  | 3 => ⟨y, 9, 30⟩
  | _ => ⟨y, 12, 31⟩

/-- Source: DL 248-A/1999 [anexo] art. Base LIX n.º 2 (vigor 2015-06-19). Quarterly complaints report sent within the
30 days following the end of the quarter. -/
def complaintsReportTimely (y q : Nat) (sent : Date) : Bool :=
  onOrBefore sent (fimPrazo ((quarterEnd y q).addDays 30))

example : (quarterEnd 2026 4).addDays 30 = ⟨2027, 1, 30⟩ := by decide +kernel

/-- For the last quarter of 2027 the 30th day is Sunday, 30 January 2028. -/
example : complaintsReportTimely 2027 4 ⟨2028, 1, 31⟩ = true ∧
    complaintsReportTimely 2027 4 ⟨2028, 2, 1⟩ = false := by decide +kernel

/-! ## Base LXII — project contracts -/

/-- Status of a request for approval of a project contract act. -/
inductive ApprovalStatus | approved | refused | pending
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] art. Base LXII n.º 2 (vigor 2015-06-19). The Concedente decides within 30 working
days of the complete request; the period is suspended by its requests for clarification; once it runs out, approval
is tacit (n.º 3). -/
def projectContractApproval (decision : Option Bool) (workingDaysElapsed suspendedWorkingDays : Nat) :
    ApprovalStatus :=
  match decision with
  | some true => .approved
  | some false => .refused
  | none => if 30 < workingDaysElapsed - suspendedWorkingDays then .approved else .pending

/-- Source: DL 248-A/1999 [anexo] art. Base LXII n.º 1 (vigor 2015-06-19). Substituting, modifying, terminating or
newly concluding a project contract without prior approval is null, except contracts for major pavement repairs
(governed by Base XXXIII-A). -/
def projectContractActNull (approvedBefore grpContract : Bool) : Bool := !grpContract && !approvedBefore

/-! ## Base LXV-B — availability remuneration -/

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 15 (vigor 2015-06-19). A sublanço is available when access,
safety (legal compliance and no extra risk) and circulation (level of service B) conditions all hold. -/
def sublancoAvailable (access legalCompliance noExtraRisk levelB : Bool) : Bool :=
  access && legalCompliance && noExtraRisk && levelB

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 23 (vigor 2015-06-19). Pavement-parameter breaches are deemed
fully available: a) GRP by the Concedente after localised monitoring, concessionaire not in O&M breach; b) GRP by the
Concedente after a campaign, partial deadlines met; c) GRP not borne by the Concedente, within 90 days of notification
of the final report (plus any extension granted). -/
def pavementBreachDeemedAvailable (grpByConcedente localised omCompliant partialDeadlinesMet : Bool)
    (daysSinceReport extensionDays : Nat) (worksOngoing : Bool) : Bool :=
  if grpByConcedente then worksOngoing && (if localised then omCompliant else partialDeadlinesMet)
  else daysSinceReport ≤ 90 + extensionDays

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 24 (vigor 2015-06-19). An unavailability is an availability
failure unless it is a penalty-free closure of Base LV-A n.º 1 or a deemed-available pavement breach (n.º 22, 23). -/
def availabilityFailure (available penaltyFreeClosure deemedAvailable : Bool) : Bool :=
  !available && !penaltyFreeClosure && !deemedAvailable

/-- Who pays the reconciliation payment. -/
inductive Payer | concessionaire | concedente | nobody
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 11 (vigor 2015-06-19). Reconciliation payer: on-account
payments above the annual remuneration → concessionaire pays back; below → Concedente pays. -/
def reconciliationPayer (onAccount remuneration : Cents) : Payer :=
  if remuneration < onAccount then .concessionaire
  else if onAccount < remuneration then .concedente else .nobody

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 10 b) (vigor 2015-06-19). Reconciliation amount (positive:
owed to the concessionaire) = remuneration due minus the on-account payments of a) and of Base LXV-BA. Under d), if
the maps were not given in time, the due amount ignores availability deductions (`remWithoutDeductions`). -/
def reconciliationAmount (rem remWithoutDeductions paidA retained : Cents) (mapsOnTime : Bool) : Cents :=
  (if mapsOnTime then rem else remWithoutDeductions) - (paidA + retained)

theorem reconciliation_party_trichotomy (p r : Cents) :
    (reconciliationPayer p r = .nobody ↔ p = r) := by
  unfold reconciliationPayer
  simp only [Cents] at *
  constructor
  · intro h
    by_cases h1 : r < p
    · simp [h1] at h
    · by_cases h2 : p < r
      · simp [h1, h2] at h
      · exact Int.le_antisymm (Int.not_lt.mp h1) (Int.not_lt.mp h2)
  · intro h
    subst h
    simp

/-- n.º 11 read on net a)-payments (after the Base LXV-BA deduction) can name the Concedente as payer while the
n.º 10 b) amount is owed by the concessionaire. -/
theorem n11_net_reading_can_disagree :
    reconciliationPayer 80 100 = .concedente ∧ reconciliationAmount 100 100 80 30 true < 0 := by decide

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 10 a) (vigor 2015-06-19). On-account payments due by the end
of February, April, June, August, October and December, in equal instalments totalling 80 % of the annual
remuneration forecast (total in 10⁻⁵ cent; each instalment is a sixth). -/
def onAccountMonths : List Nat := [2, 4, 6, 8, 10, 12]

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 10 a) (vigor 2015-06-19). Total of the six instalments. -/
def onAccountTotal (forecast : Cents) : Int := scaled forecast 80000

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 10 c) (vigor 2015-06-19). The Concedente gives the calculation
maps at least 15 days before the end of February (deadline of b)). -/
def mapsDeadline (y : Nat) : Date := ⟨y, 2, Date.daysInMonth y 2 - 15⟩

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 10 e) (vigor 2015-06-19). The concessionaire may complain of
the reconciliation amount within 30 days of receiving the maps. -/
def reconciliationComplaintTimely (mapsReceived complaint : Date) : Bool :=
  onOrBefore complaint (fimPrazo (mapsReceived.addDays 30))

example : mapsDeadline 2028 = ⟨2028, 2, 14⟩ ∧ mapsDeadline 2027 = ⟨2027, 2, 13⟩ := by decide

/-- Interest regime applicable on a day of delay. -/
inductive InterestRate | none | euriborPlus1 | legal
  deriving DecidableEq, Repr

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 12 (vigor 2015-06-19). Late reconciliation payment (by the
Concedente; n.º 14 identical for the concessionaire): on day `k` of delay, nothing for days 1-30, Euribor 3M + 1 %
for days 31-60, legal rate after (reading A). -/
def reconRateA (k : Nat) : InterestRate :=
  if k ≤ 30 then .none else if k ≤ 60 then .euriborPlus1 else .legal

/-- Reading B: "após o trigésimo primeiro dia" taken literally (days 32-61). -/
def reconRateB (k : Nat) : InterestRate :=
  if k ≤ 31 then .none else if k ≤ 61 then .euriborPlus1 else .legal

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 14 (vigor 2015-06-19). Late reconciliation by the
concessionaire: same regime as n.º 12. -/
def reconRateConcessionaire (k : Nat) : InterestRate := reconRateA k

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 13 (vigor 2015-06-19). Late on-account instalment: Euribor 3M
+ 1 % from the first day of delay. -/
def instalmentRate (k : Nat) : InterestRate := if k = 0 then .none else .euriborPlus1

/-- Annual rate (milli-percent) for a regime, given Euribor 3M and the legal rate. -/
def rateValue (euribor legal : Rate) : InterestRate → Rate
  | .none => 0
  | .euriborPlus1 => euribor + 1000
  | .legal => legal

theorem recon_interest_readings_differ_only_at_31_61 (k : Nat) :
    reconRateA k ≠ reconRateB k ↔ (k = 31 ∨ k = 61) := by
  unfold reconRateA reconRateB
  by_cases h1 : k ≤ 30 <;> by_cases h2 : k ≤ 31 <;> by_cases h3 : k ≤ 60 <;> by_cases h4 : k ≤ 61 <;>
    simp [h1, h2, h3, h4] <;> omega

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 9 (vigor 2015-06-19). If the term falls in a month other than
December, premiums and fines are pro-rated by the whole months from January to the term (exact, 10⁻⁵ cent ×12). -/
def proRated12 (annualAmount : Cents) (wholeMonths : Nat) : Int := annualAmount * min wholeMonths 12

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-B n.º 6 (vigor 2015-06-19). Accident index of the concession below the
weighted index → increment; above → deduction; equal → neither. -/
def accidentAdjustment (isConc isWeighted : Int) : Int :=
  if isConc < isWeighted then 1 else if isWeighted < isConc then -1 else 0

/-! ## Base LXV-BA — on-account retentions -/

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-BA n.º 3 (vigor 1900-01-01). The invoice with the accumulated
retentions is sent by day 10 of each payment month of Base LXV-B n.º 10 a). -/
def retentionInvoiceTimely (y m : Nat) (sent : Date) : Bool :=
  onAccountMonths.contains m && onOrBefore sent (fimPrazo ⟨y, m, 10⟩)

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-BA n.º 2 (vigor 1900-01-01). Cash still owed by the Concedente on an
instalment after deducting the retained tolls. -/
def netInstalment (instalment retained : Cents) : Cents := instalment - retained

/-! ## Base LXV-BB — sharing of operational gains -/

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-BB n.º 2 (vigor 1900-01-01). Each party's share of the gains (yearly
differences of shareholders' free cash flow between the post- and pre-optimisation base cases, n.º 4): equal halves,
in 10⁻⁵ cent. -/
def gainSharePerYear (pre post : List Cents) : List Int :=
  (List.zipWith (fun a b => b - a) pre post).map (fun d => scaled d 50000)

/-! ## Base LXV-BC — sharing of cost reductions -/

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-BC n.º 1 (vigor 1900-01-01). Reference amount (cents, Dec 2012 values). -/
def grpReference : Cents := 4973108085

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-BC n.º 2 (vigor 1900-01-01). Update rate to December 2012: 6,08 %. -/
def grpUpdateRate : Rate := 6080

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-BC n.º 1 (vigor 1900-01-01). The concessionaire gets 20 % of the
shortfall of the Concedente's updated major pavement repair costs below the reference (10⁻⁵ cent). -/
def costReductionBenefit (updatedCosts : Cents) : Int :=
  if updatedCosts < grpReference then scaled (grpReference - updatedCosts) 20000 else 0

theorem cost_benefit_bounds (c : Cents) (h : 0 ≤ c) :
    0 ≤ costReductionBenefit c ∧ costReductionBenefit c ≤ scaled grpReference 20000 := by
  unfold costReductionBenefit scaled grpReference
  simp only [Cents] at *
  split <;> constructor <;> omega

theorem cost_benefit_antitone (c d : Cents) (h : c ≤ d) :
    costReductionBenefit d ≤ costReductionBenefit c := by
  unfold costReductionBenefit scaled grpReference
  simp only [Cents] at *
  split <;> split <;> omega

/-! ## Base LXV-C and LXV-E — toll revenue -/

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-C n.º 3 (vigor 2015-06-19). If real traffic exceeds the contract's,
the concessionaire earns 25 % of the toll revenue (10⁻⁵ cent); otherwise the revenue is EP's (n.º 2). -/
def excessTrafficRemuneration (realTraffic contractTraffic : Nat) (tollRevenue : Cents) : Int :=
  if contractTraffic < realTraffic then scaled tollRevenue 25000 else 0

/-- Source: DL 248-A/1999 [anexo] art. Base LXV-E n.º 1 (vigor 1900-01-01). In the extension of Base IX n.º 3 the
tolls are the concessionaire's, which pays EP 20 % of net toll revenue (10⁻⁵ cent). -/
def extensionPaymentToEP (netTollRevenue : Cents) : Int := scaled netTollRevenue 20000

/-! ## Base LXVII and LXVIII — guarantees -/

/-- Source: DL 248-A/1999 [anexo] art. Base LXVII (vigor 2015-06-19). The caução must be constituted before the
contract takes effect (start not modelled: input date `d` is any day of the concession) and stay in force until one
year after the term (also Base LXVIII n.º 1 a). -/
def caucaoRequired (term d : Date) : Bool := onOrBefore d (addMonths term 12)

/-- Source: DL 248-A/1999 [anexo] art. Base LXVIII n.º 2 a) (vigor 2015-06-19). Initial caução and floor of n.º 3
(cents). -/
def caucaoFloor : Cents := 249398948

/-- A lanço for caução purposes. -/
structure LancoCaucao where
  inService : Bool
  yearlyBudgets : List Cents   -- budget of the works of the lanço for each January while under construction
  investmentFBCF : Cents       -- gross fixed capital formation once in service
  deriving Repr

/-- Source: DL 248-A/1999 [anexo] art. Base LXVIII n.º 2 b) (vigor 2015-06-19). Component of a lanço (10⁻⁵ cent):
5 % of each year's works budget while under construction; 1 % of the investment once in service (c). -/
def lancoComponent (l : LancoCaucao) : Int :=
  if l.inService then scaled l.investmentFBCF 1000
  else (l.yearlyBudgets.map (fun b => scaled b 5000)).foldl (· + ·) 0

/-- Source: DL 248-A/1999 [anexo] art. Base LXVIII n.º 3 (vigor 2015-06-19). Caução under n.º 2 (10⁻⁵ cent): initial
amount plus lanço components, never below € 2 493 989,48. -/
def caucaoN2 (ls : List LancoCaucao) : Int :=
  max (scaled caucaoFloor 100000) (scaled caucaoFloor 100000 + (ls.map lancoComponent).foldl (· + ·) 0)

/-- Source: DL 248-A/1999 [anexo] art. Base LXVIII n.º 4 (vigor 2015-06-19). From the year after full entry into
service: 1 % of total investment (approved balance), updated yearly by IPC (`ipcFactor` in milli-percent, 100 % =
100000), 10⁻¹⁰ cent. Literal reading: no floor. -/
def caucaoN4 (totalFBCF : Cents) (ipcFactor : Rate) : Int := scaled totalFBCF 1000 * ipcFactor

/-- Other reading: the n.º 3 floor also binds the n.º 4 value. -/
def caucaoN4Floored (totalFBCF : Cents) (ipcFactor : Rate) : Int :=
  max (scaled caucaoFloor 100000 * 100000) (caucaoN4 totalFBCF ipcFactor)

theorem full_service_caucao_not_floored_literally :
    caucaoN4 100000000 100000 < scaled caucaoFloor 100000 * 100000 := by decide

/-- Source: DL 248-A/1999 [anexo] art. Base LXVIII n.º 6 (vigor 2015-06-19). Approval of the terms of the caução (and,
n.º 7, of the shareholders' guarantees): express, or tacit if not refused in writing within 30 working days. -/
def guaranteeChangeApproved (writtenRefusal expressApproval : Bool) (workingDays : Nat) : Bool :=
  expressApproval || (!writtenRefusal && 30 < workingDays)

/-- Source: DL 248-A/1999 [anexo] art. Base LXVIII n.º 9 (vigor 2015-06-19). After the caução is used, its full
amount is restored within one month of the notification of the despacho. -/
def caucaoRestoredTimely (notified restored : Date) : Bool :=
  onOrBefore restored (fimPrazo (addMonths notified 1))

/-- Source: DL 248-A/1999 [anexo] art. Base LXVIII n.º 11 (vigor 2015-06-19). The caução may be withdrawn within one
year of the term. -/
def caucaoWithdrawable (term d : Date) : Bool :=
  onOrBefore term d && onOrBefore d (fimPrazo (addMonths term 12))

/-- Finding that depends on the reading: if Base LXVIII n.º 11 allows the withdrawal on any day of
the year, on the term date itself and on the other dates tested up to the end of that year the
caução is both required to be in force (n.º 1 a), Base LXVII a)) and withdrawable by the
concessionaire. No defect if the withdrawal takes effect only after the year. -/
theorem caucao_withdrawable_while_required :
    ∀ d ∈ [(⟨2030, 7, 6⟩ : Date), ⟨2030, 12, 31⟩, ⟨2031, 7, 6⟩],
      caucaoRequired ⟨2030, 7, 6⟩ d = true ∧ caucaoWithdrawable ⟨2030, 7, 6⟩ d = true := by
  decide +kernel

end Law.Acts.DL_248_A_1999.P020
