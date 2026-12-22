import Law.Common

/-!
# Varios batch 2002: Portaria 318-B/2023, Portaria 88/2024, Portaria 110/2025, Regulamento 363/2023

## Articles formalized
* Portaria 318-B/2023 (portal BASE): art. 6 (10-year free public visibility, then authorisation + fee; free
  extraction; API subject to registration and authorisation), art. 7 (which of the 20 data blocks a)-t) apply to
  each kind of contract, n.os 5-9), art. 8 (timing of each block, late-filing report to auditors and its
  interoperability exception, 10-year edit lock), art. 13 (certified user, 10 working days to correct, then report),
  art. 14 (authorised correction within 10 working days; automatic validation of rectification notices and platform
  changes), art. 20 (entry into force three months after publication on 2023-10-25, i.e. 2024-01-25).
* Portaria 88/2024 (physical medicine / therapy units): art. 8 (five-year minimum retention unless the law sets
  longer), art. 12 (identity document by owner type, 30-day deadline for the staff list), art. 14 (clinical director
  or service director, MFR specialist, four hours daily presence, 30-day replacement), art. 15 (technical head by
  profession, at least four hours, 30-day replacement), art. 18 (2,40 m minimum ceiling height in listed areas, lift
  requirement and minimum cabin, anti-slip hydrotherapy floor, medicine storage), art. 24 (five years from entry into
  force, which art. 26 sets on the day after publication 2024-03-11, i.e. 2024-03-12).
* Portaria 110/2025 (aid for farms hit by 2024/2025 adverse events): art. 6 (beneficiary eligibility, notification by
  2025-01-31), art. 7 (operation eligibility: loss of at least 30 % in maize, apple, chestnut or bluetongue sheep),
  art. 8 (fixed amount, 42 000 euro cap, proportional reduction, deduction of insurance indemnities), art. 10 (20 working
  days for the opinion, approval by 2025-06-30, 5 working days to communicate), art. 11 (30 working days to accept, or
  the approval lapses), art. 13 (payment requests by 2025-09-30), art. 15 (payments by 2025-12-31 to the IB account).
* Regulamento 363/2023 (magistrates' travel allowances): art. 11 (90 consecutive days limit), art. 12 n.os 1, 4-6
  (daily-trip percentages 25/25/50, in-kind exclusion, lodging only without public transport back by 22:00,
  successive-day regime only above 24 hours), art. 13 n.º 2 (20 % cross-border flat rate), art. 15 (meal-allowance
  deduction, monthly filing, 120-day no-guarantee rule).

## Modelling choices and readings
* "Dias úteis" are counted with a working-day calendar parameter `wd : Date → Bool`. A filing "até k dias úteis após"
  the trigger is on time when fewer than `k` working days lie strictly between trigger and filing (so the k-th working
  day itself is the last good day). Calendar days compare `Date.toDays`.
* "N anos / meses" keep the day number, clamped to the end of the target month. A period of 10 years "findo os
  quais" ends on the anniversary day (included).
* Portaria 318-B/2023 art. 7 n.º 5: the four alíneas are tried in order a), b), c), d) (the procedure-based a) and b)
  treated as special against the contract-type c) and d)). "cujo valor do contrato seja inferior a 5000" in a) is read
  as qualifying both simplified direct award and excluded contracting. n.º 6 (block b) always), n.º 7 (block l) on
  non-conclusion), n.º 8 (block n) only for works lasting more than a year) and n.º 9 (block q) only for mandatory
  communications) are applied on top of the list.
* Portaria 88/2024 art. 18 n.º 9 is read as (no level access OR more than one storey) AND stretchers/beds foreseen.
  Lengths are in centimetres.
* Portaria 110/2025 art. 8: indemnities are deducted first (floored at 0; the franchise is not deducted, n.º 5 in
  fine), then the 42 000 euro cap, then the proportional reduction (integer division, rounding not stated).
  Annex II amounts, the budget (art. 3) and the art. 5 / DL 159/2014 art. 13 conditions are parameters.
* Regulamento 363/2023 art. 12 n.º 1: the three percentages are cumulative. Rates in milli-percent.
* Judgment inputs ("casos excecionais", "fundamentadamente", "condicionantes técnicas", "se aplicável") are Bool inputs.

## Findings
* Portaria 88/2024 art. 15 n.º 2 has a writing error. It orders the presence of the technical head
  «por um período não inferior a quatro horas diárias» in the «unidades de fisioterapia, terapia da
  fala e saúde ocupacional», and the last word should be «terapia ocupacional»: n.º 1 has «As
  unidades de fisioterapia, de terapia da fala e de terapia ocupacional», the heading of the article
  is «Direção das unidades de fisioterapia, terapia da fala e terapia ocupacional», and the act has
  no units of «saúde ocupacional». The four hours apply to occupational-therapy units all the same.
  `art15_readings_differ_on_occupational_therapy` only shows what the wrong word would leave out.

## Notes
* Portaria 318-B/2023 art. 7 n.º 5: a) and c) overlap for public works awarded by simplified direct award (or
  excluded) under 5 000 euro: a) gives only block o) (execution report), c) excludes o) for works
  (`art7_a_c_overlap_on_o`). Resolved here by taking a) as special; a note, not a finding.
* art. 7 n.º 5 a) lists only block o), but n.º 6 makes block b) apply to every procedure (`art7_profile_always`).
* art. 7 n.º 5 a) and art. 8 n.º 1 b) agree: no "procedimento" block for small simplified/excluded contracts
  (`art7_art8_small_no_procedure_block`).
* art. 8 n.º 1 l) (modification report) is the only deadline in plain days ("até cinco dias"), the others are working
  days; a filing within 5 calendar days always meets 5 working days (`calendar_within_meets_working`).
* Portaria 88/2024 art. 14 n.º 3 says «por um período quatro horas diárias» (no "não inferior a", unlike art. 15 n.º 2);
  read as a minimum. The exact-four reading would differ (`art14_readings_differ`).
* Portaria 110/2025 art. 6 n.º 1 a) is disjunctive (affected farm «ou» farm in annex I), art. 7 n.º 1 a) conjunctive
  («bem como»): the annex-only branch of art. 6 can never yield aid (`art6_annex_branch_blocked_by_art7`).
  Regulamento 363/2023 art. 12 n.º 2 and art. 13 n.º 1 tables are "ver documento original" (parameters).

## Left out
Portaria 318-B/2023 art. 7 n.os 3, 4, 10, 11 (form/interoperability), art. 13 n.os 2-4, 6-7; Portaria 88/2024
art. 8 n.º 1 and art. 12 n.º 2 lists (kept as a generic retention/document flag), art. 14 n.º 5 and art. 15 n.º 4
duty lists; Regulamento 363/2023 art. 8 (triaged reference-only), art. 12 n.os 2-3 and art. 13 n.º 1 tables.
-/

namespace Law.Acts.Varios.P2002

open Law

/-! ## Date helpers -/

/-- Add `k` calendar years, clamping 29 February. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Number of working days (per calendar `wd`) strictly between `a` and `b`. -/
def wdBetween (wd : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays - 1)).filter (fun i => wd (Date.ofDays (a.toDays + 1 + i)))).length

/-- Filing on `sub` is within `k` working days after `trig`. -/
def withinWorkingDays (wd : Date → Bool) (k : Nat) (trig sub : Date) : Bool :=
  trig.toDays ≤ sub.toDays && wdBetween wd trig sub < k

/-- Filing on `sub` is within `k` calendar days after `trig`. -/
def withinDays (k : Nat) (trig sub : Date) : Bool :=
  trig.toDays ≤ sub.toDays && sub.toDays ≤ trig.toDays + k

theorem wdBetween_le (wd : Date → Bool) (a b : Date) :
    wdBetween wd a b ≤ b.toDays - a.toDays - 1 := by
  unfold wdBetween
  exact Nat.le_trans (List.length_filter_le _ _) (by simp)

/-- A filing within `k ≥ 1` calendar days always meets a `k`-working-day deadline (Portaria 318-B/2023 art. 8
n.º 1 l) "cinco dias" against p) "5 dias úteis"). -/
theorem calendar_within_meets_working (wd : Date → Bool) (k : Nat) (hk : 1 ≤ k) (trig sub : Date)
    (h : withinDays k trig sub = true) : withinWorkingDays wd k trig sub = true := by
  have hb := wdBetween_le wd trig sub
  simp only [withinDays, withinWorkingDays, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-! ## Portaria 318-B/2023 — portal BASE -/

/-- Source: Portaria 318-B/2023 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Public BASE information is freely
visible for 10 years; afterwards access needs IMPIC authorisation and payment of the regulated fee. -/
def baseFreelyVisible (published today : Date) : Bool := today ≤ addYears published 10

/-- Source: Portaria 318-B/2023 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Access after the 10 years. -/
def baseAccessAllowed (published today : Date) (impicAuthorised feePaid : Bool) : Bool :=
  baseFreelyVisible published today || (impicAuthorised && feePaid)

/-- Source: Portaria 318-B/2023 [decreto] art. 6 n.os 2-5 (vigor 1900-01-01). Extraction channels: file extraction
from the portal is free but capped at the system line limit; API bulk extraction needs registration and prior
authorisation; IMPIC may restrict aggregated extraction that endangers availability. -/
inductive Extraction | portalFile | api | otherPortal
  deriving DecidableEq, Repr

/-- Source: Portaria 318-B/2023 [decreto] art. 6 n.os 2-5 (vigor 1900-01-01). Whether an extraction request is
admissible (`lines`, `lineLimit` for portal files; `endangersPortal` is IMPIC's judgment, n.º 5). -/
def extractionAllowed (e : Extraction) (lines lineLimit : Nat) (registered authorised endangersPortal : Bool) :
    Bool :=
  !endangersPortal &&
  match e with
  | .portalFile => lines ≤ lineLimit
  | .api => registered && authorised
  | .otherPortal => true

/-- Source: Portaria 318-B/2023 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Direct database access for audit,
inspection and regulatory bodies, under a protocol with IMPIC. -/
def directDbAccess (auditOrRegulator protocol : Bool) : Bool := auditOrRegulator && protocol

/-- Source: Portaria 318-B/2023 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The 20 mandatory data blocks a)-t)
(a anúncio, b perfil, c procedimento, d bloco técnico, e convites, f-h avaliação, i habilitação, j impugnações,
k formação, l não celebração, m modificação, n sumário anual, o execução, p final de obra, q ocorrências,
r bens móveis, s pagamentos, t alteração/anulação). -/
inductive Block | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t
  deriving DecidableEq, Repr

open Block in
def allBlocks : List Block := [a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p, q, r, s, t]

/-- Source: Portaria 318-B/2023 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Facts deciding the applicable blocks. -/
structure Contract where
  simplifiedDirectAward : Bool   -- ajuste direto simplificado
  excluded : Bool                -- contratação excluída
  excludedArts5_5A_6A : Bool     -- excluded under CCP arts. 5, 5-A, 6-A (or connected law)
  specialSectors : Bool          -- water, energy, transport, postal (CCP arts. 7 to 15)
  publicWorks : Bool             -- empreitada de obras públicas (incl. concessions, design-and-build)
  value : Cents
  worksOverOneYear : Bool        -- execution lasting more than a year (n.º 8)
  mandatoryOccurrence : Bool     -- an occurrence the CCP requires to be communicated (n.º 9)
  notConcluded : Bool            -- contract not concluded (n.º 7)

/-- Source: Portaria 318-B/2023 [decreto] art. 7 n.º 5 a) (vigor 1900-01-01). -/
def caseA (x : Contract) : Bool := (x.simplifiedDirectAward || x.excluded) && x.value < 500000
/-- Source: Portaria 318-B/2023 [decreto] art. 7 n.º 5 b) (vigor 1900-01-01). -/
def caseB (x : Contract) : Bool :=
  (x.excluded && x.excludedArts5_5A_6A && x.value ≥ 500000) || x.specialSectors

open Block in
/-- Source: Portaria 318-B/2023 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Block list of each alínea, tried in
the order a), b), c) works, d) other contracts. -/
def listedBlocks (x : Contract) : List Block :=
  if caseA x then [o]
  else if caseB x then [c, e, h, k, l, m, o, s, t]
  else if x.publicWorks then allBlocks.filter (fun z => z != o && z != r)
  else allBlocks.filter (fun z => z != d && z != n && z != p && z != r)

/-- Source: Portaria 318-B/2023 [decreto] art. 7 n.os 5-9 (vigor 1900-01-01). Whether block `z` applies:
b) always (n.º 6), l) also on non-conclusion (n.º 7), n) only for works lasting more than a year (n.º 8),
q) only for mandatory communications (n.º 9); otherwise the n.º 5 list. -/
def applies (x : Contract) (z : Block) : Bool :=
  match z with
  | .b => true
  | .l => x.notConcluded || (listedBlocks x).contains .l
  | .n => x.publicWorks && x.worksOverOneYear && (listedBlocks x).contains .n
  | .q => x.mandatoryOccurrence && (listedBlocks x).contains .q
  | z => (listedBlocks x).contains z

/-- The profile block b) applies to every contract although n.º 5 a) and b) do not list it (n.º 6). -/
theorem art7_profile_always (x : Contract) : applies x .b = true := rfl

/-- For a small (< 5 000 euro) works contract by simplified direct award, n.º 5 a) lists block o) while n.º 5 c)
excludes it for works: the two alíneas conflict on o). -/
theorem art7_a_c_overlap_on_o (x : Contract) (h1 : x.simplifiedDirectAward = true) (h2 : x.value < 500000) :
    caseA x = true ∧ (listedBlocks x).contains .o = true ∧
    ((allBlocks.filter (fun z => z != Block.o && z != Block.r)).contains .o) = false := by
  simp [caseA, listedBlocks, h1, h2]

/-- Source: Portaria 318-B/2023 [decreto] art. 8 n.º 1 b) (vigor 1900-01-01). The procedure block is filed at
creation, except for simplified direct awards and excluded contracting below 5 000 euro. -/
def procedureBlockFiled (x : Contract) : Bool := !caseA x

/-- Art. 7 n.º 5 a) and art. 8 n.º 1 b) agree: no procedure block c) for small simplified/excluded contracts. -/
theorem art7_art8_small_no_procedure_block (x : Contract) (h : caseA x = true) :
    applies x .c = false ∧ procedureBlockFiled x = false := by
  simp [applies, listedBlocks, procedureBlockFiled, h]

/-- Source: Portaria 318-B/2023 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Timing rule of each block. -/
inductive Timing
  | onEvent                 -- at publication / creation / request / simultaneously with the trigger
  | workingDays (k : Nat)   -- até k dias úteis após the trigger
  | calendarDays (k : Nat)  -- até k dias após the trigger
  | periodic                -- simplified direct awards: periodicity of art. 5 n.º 2 (outside the batch)
  deriving DecidableEq, Repr

/-- Source: Portaria 318-B/2023 [decreto] art. 8 n.º 1 a)-s) (vigor 1900-01-01). Deadline per block (keyed by
the art. 7 letters). `occShort`: occurrence under CCP art. 386 n.º 2 or 405 n.º 2 (5 working days), otherwise 10;
`sda`: execution report of a simplified direct award. Triggers: f/g/h availability and opening on the platform,
j filing and decision of the challenge, k written contract or start of execution, l revocation/lapse,
m agreement/act/notice, n one year of execution, o contract close, p final account, q knowledge, r disposal,
s payment. -/
def timing (z : Block) (occShort sda : Bool) : Timing :=
  match z with
  | .a | .b | .c | .d | .e | .i | .t => .onEvent
  | .f | .g | .h | .j => .workingDays 10
  | .k | .l | .n | .p | .s => .workingDays 20
  | .m => .calendarDays 5
  | .o => if sda then .periodic else .workingDays 20
  | .q => if occShort then .workingDays 5 else .workingDays 10
  | .r => .workingDays 10

/-- Source: Portaria 318-B/2023 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A filing on `sub` for trigger `trig`
is on time (`periodicOk` decides the periodic case). -/
def onTime (wd : Date → Bool) (tm : Timing) (trig sub : Date) (periodicOk : Bool) : Bool :=
  match tm with
  | .onEvent => sub.toDays == trig.toDays
  | .workingDays k => withinWorkingDays wd k trig sub
  | .calendarDays k => withinDays k trig sub
  | .periodic => periodicOk

/-- Source: Portaria 318-B/2023 [decreto] art. 8 n.os 2-3 (vigor 1900-01-01). After the deadline, missing blocks
are reported to the audit bodies (CCP art. 454-B), unless due to interoperability or technical constraints. -/
def reportToAuditors (filedOnTime technicalImpossibility : Bool) : Bool :=
  !filedOnTime && !technicalImpossibility

/-- Source: Portaria 318-B/2023 [decreto] art. 8 n.º 4 (vigor 1900-01-01). No entry or change of data whose first
block was entered more than 10 years ago. -/
def editAllowedByAge (firstBlock today : Date) : Bool := today ≤ addYears firstBlock 10

/-- Source: Portaria 318-B/2023 [decreto] art. 13 n.os 1, 5 (vigor 1900-01-01). Direct filling only by a
certified user recognised as the awarding entity's representative; after an IMPIC notice of errors, 10 working days
to correct, then IMPIC reports to the supervising bodies. -/
def mayFillDirectly (certified recognisedRepresentative : Bool) : Bool := certified && recognisedRepresentative

/-- Source: Portaria 318-B/2023 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Report to supervisors after the
10-working-day correction window (`corrected = none`: not corrected). -/
def reportUncorrected (wd : Date → Bool) (notice today : Date) (corrected : Option Date) : Bool :=
  let windowOver := !withinWorkingDays wd 10 notice today
  match corrected with
  | some c => windowOver && !withinWorkingDays wd 10 notice c
  | none => windowOver

/-- Source: Portaria 318-B/2023 [decreto] art. 14 n.os 1-3 (vigor 1900-01-01). Correction after submission: a
reasoned request in exceptional cases, authorisation, then edit within 10 working days by a certified representative
or the originating platform. Rectification notices and platform changes are validated automatically (n.º 3). -/
def correctionAccepted (wd : Date → Bool) (automaticSource exceptionalReasoned authorised byCertifiedOrPlatform : Bool)
    (authorisedOn editedOn : Date) : Bool :=
  automaticSource ||
  (exceptionalReasoned && authorised && byCertifiedOrPlatform && withinWorkingDays wd 10 authorisedOn editedOn)

/-- Source: Portaria 318-B/2023 [decreto] art. 20 (vigor 1900-01-01). In force three months after publication
(publication 2023-10-25, from the DB header). -/
def p318bInForce : Date := addMonths ⟨2023, 10, 25⟩ 3

example : p318bInForce = ⟨2024, 1, 25⟩ := by decide

/-! ## Portaria 88/2024 — physical medicine and therapy units -/

/-- Source: Portaria 88/2024 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Quality, maintenance, waste, contract,
inspection and protocol records: at least five years, or longer if the law says so. (n.º 1: clinical records for the
legal period, a parameter.) -/
def retentionYears (legalYears : Nat) : Nat := max 5 legalYears

theorem retention_at_least_five (n : Nat) : 5 ≤ retentionYears n := Nat.le_max_left _ _

/-- Source: Portaria 88/2024 [decreto] art. 12 n.º 1 a)-b) (vigor 1900-01-01). Owner of the unit. -/
inductive Owner | privateCompany | privateIndividual | ipss | other
  deriving DecidableEq, Repr

/-- Source: Portaria 88/2024 [decreto] art. 12 n.º 1 a)-b) (vigor 1900-01-01). Identity document to keep:
commercial-register certificate (or access code), citizen card copy, IPSS registration declaration. -/
inductive IdDoc | registerCertificate | citizenCard | ipssDeclaration | none
  deriving DecidableEq, Repr

/-- Source: Portaria 88/2024 [decreto] art. 12 n.º 1 a)-b) (vigor 1900-01-01). -/
def idDocFor : Owner → IdDoc
  | .privateCompany => .registerCertificate
  | .privateIndividual => .citizenCard
  | .ipss => .ipssDeclaration
  | .other => .none

/-- Source: Portaria 88/2024 [decreto] art. 12 n.º 1 c) (vigor 1900-01-01). When only a commitment was filed, the
staff list is due at most 30 days after the licence or declaration of conformity. -/
def staffListOnTime (licence delivered : Date) : Bool := withinDays 30 licence delivered

/-- Source: Portaria 88/2024 [decreto] art. 14 n.os 1-2 (vigor 1900-01-01). Technical head of an MFR unit: the
clinical director if standalone, the service director if integrated in a multi-activity establishment; MFR specialist
either way. -/
def mfrHeadQualified (isPhysician mfrSpecialist : Bool) : Bool := isPhysician && mfrSpecialist

/-- Source: Portaria 88/2024 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Four hours daily physical presence of the
technical head (read as a minimum), with qualified substitute in absences. -/
def mfrPresenceOk (hoursPerDay : Nat) (absent substituteQualified : Bool) : Bool :=
  if absent then substituteQualified else 4 ≤ hoursPerDay

/-- The literal "por um período quatro horas" (exactly four) and the minimum reading differ above four hours. -/
theorem art14_readings_differ : mfrPresenceOk 5 false false = true ∧ (5 == 4) = false := by decide

/-- Source: Portaria 88/2024 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Replacement of the director within 30
days of impediment or permanent cessation, with notice to the competent body. -/
def mfrReplacementOk (vacancy replacedOn : Date) (notified : Bool) : Bool :=
  withinDays 30 vacancy replacedOn && notified

/-- Source: Portaria 88/2024 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Unit types. -/
inductive Unit | mfr | physiotherapy | speechTherapy | occupationalTherapy
  deriving DecidableEq, Repr

/-- Source: Portaria 88/2024 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Profession required of the technical
head of each therapy unit. -/
inductive Profession | mfrPhysician | physiotherapist | speechTherapist | occupationalTherapist
  deriving DecidableEq, Repr

/-- Source: Portaria 88/2024 [decreto] art. 15 n.º 1 (vigor 1900-01-01). -/
def requiredHead : Unit → Profession
  | .mfr => .mfrPhysician
  | .physiotherapy => .physiotherapist
  | .speechTherapy => .speechTherapist
  | .occupationalTherapy => .occupationalTherapist

/-- Source: Portaria 88/2024 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Only to compare: the units
left if «saúde ocupacional» is taken as written (no unit type has that name). -/
def art15CoversLiteral : Unit → Bool
  | .physiotherapy | .speechTherapy => true
  | _ => false

/-- Source: Portaria 88/2024 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The rule applied: all three
therapy units of n.º 1 and of the heading. -/
def art15CoversPurposive : Unit → Bool
  | .mfr => false
  | _ => true

/-- Source: Portaria 88/2024 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Presence of at least four hours daily, or
a qualified substitute in absences; units not covered (under the chosen reading) have no requirement here. -/
def therapyPresenceOk (covers : Unit → Bool) (u : Unit) (hoursPerDay : Nat) (absent substituteQualified : Bool) :
    Bool :=
  !covers u || (if absent then substituteQualified else 4 ≤ hoursPerDay)

/-- Finding (writing error): n.º 2 says «saúde ocupacional» for «terapia ocupacional». Taken as
written, the word would leave out the occupational-therapy units; the rule applies to them, as to
physiotherapy and speech therapy. (MFR units have their own rule in art. 14 n.º 3.) -/
theorem art15_readings_differ_on_occupational_therapy :
    therapyPresenceOk art15CoversLiteral .occupationalTherapy 0 false false = true ∧
    therapyPresenceOk art15CoversLiteral .physiotherapy 0 false false = false ∧
    therapyPresenceOk art15CoversLiteral .speechTherapy 0 false false = false ∧
    therapyPresenceOk art15CoversPurposive .occupationalTherapy 0 false false = false := by decide

/-- Source: Portaria 88/2024 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Replacement of the technical head within
30 days, with notice. -/
def therapyReplacementOk (vacancy replacedOn : Date) (notified : Bool) : Bool :=
  withinDays 30 vacancy replacedOn && notified

/-- Source: Portaria 88/2024 [decreto] art. 18 n.º 8 (vigor 1900-01-01). Areas with the 2,40 m minimum ceiling
height (circulations, storage, dirty/disposal, cleaning material); other areas use the general legal minimum. -/
inductive Area | circulation | storage | dirtyDisposal | cleaningMaterial | otherArea
  deriving DecidableEq, Repr

/-- Source: Portaria 88/2024 [decreto] art. 18 n.º 8 (vigor 1900-01-01). Ceiling height in cm. -/
def ceilingOk (a : Area) (heightCm generalMinCm : Nat) : Bool :=
  match a with
  | .otherArea => generalMinCm ≤ heightCm
  | _ => 240 ≤ heightCm

/-- Source: Portaria 88/2024 [decreto] art. 18 n.º 9 (vigor 1900-01-01). A lift is required when (no level access
or more than one storey) and stretchers or beds are foreseen. -/
def liftRequired (levelAccess : Bool) (storeys : Nat) (stretchers : Bool) : Bool :=
  (!levelAccess || 1 < storeys) && stretchers

/-- Source: Portaria 88/2024 [decreto] art. 18 n.º 9 (vigor 1900-01-01). Minimum inner cabin 2,40 × 1,30 × 2,10 m
(length × width × height), in cm. -/
def liftCabinOk (lengthCm widthCm heightCm : Nat) : Bool :=
  240 ≤ lengthCm && 130 ≤ widthCm && 210 ≤ heightCm

/-- Source: Portaria 88/2024 [decreto] art. 18 n.os 6, 10 (vigor 1900-01-01). Anti-slip floor in hydrotherapy
areas used by the public; medicine storage, if any, restricted, identified and with temperature/humidity monitoring. -/
def floorAndStorageOk (hydroPublic antiSlip storageExists restricted identified monitored : Bool) : Bool :=
  (!hydroPublic || antiSlip) && (!storageExists || (restricted && identified && monitored))

/-- Source: Portaria 88/2024 [decreto] art. 24 n.os 1, 3 (vigor 2025-10-07). Five years from entry into force
(art. 26: day after publication on 2024-03-11) to adapt, for licensed MFR units, therapy units in operation, IPSS,
military institutions and public bodies (n.º 1 units must also apply for the licence within that period). -/
def adaptationDeadline : Date := addYears ⟨2024, 3, 12⟩ 5

/-- Source: Portaria 88/2024 [decreto] art. 26 (vigor 1900-01-01). Entry into force on the day after publication;
used only to anchor art. 24. -/
def p88InForce : Date := ⟨2024, 3, 12⟩

example : adaptationDeadline = ⟨2029, 3, 12⟩ := by decide

/-- Source: Portaria 88/2024 [decreto] art. 24 n.os 1, 3-4 (vigor 2025-10-07). Whether a unit complies on `today`:
covered existing units have until the deadline; pending licensing files opting in (n.º 4) are judged by the new rules. -/
def compliesOn (today : Date) (existingCovered meetsNewRequirements : Bool) : Bool :=
  meetsNewRequirements || (existingCovered && today ≤ adaptationDeadline)

/-! ## Portaria 110/2025 — aid to farms hit by adverse events -/

/-- Source: Portaria 110/2025 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Beneficiary facts. -/
structure Applicant where
  otherConditions : Bool      -- art. 5 and DL 159/2014 art. 13
  affectedFarm : Bool         -- farm affected by the events recognised by Despacho 1219-C/2025
  inAnnexI : Bool             -- farm in the municipalities/parishes of annex I
  sipRegistered : Bool
  notifiedOn : Option Date    -- notification under DL 146/2002 art. 3
  dgavConfirmed : Bool
  convictedFeaderFeaga : Bool

/-- Source: Portaria 110/2025 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Beneficiary eligibility; notification by
2025-01-31, confirmed by DGAV. -/
def beneficiaryEligible (x : Applicant) : Bool :=
  x.otherConditions && (x.affectedFarm || x.inAnnexI) && x.sipRegistered &&
  (match x.notifiedOn with | some d => d ≤ ⟨2025, 1, 31⟩ | none => false) &&
  x.dgavConfirmed && !x.convictedFeaderFeaga

/-- Source: Portaria 110/2025 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Covered sectors. -/
inductive Sector | maize | apple | chestnut | sheepBluetongue | otherSector
  deriving DecidableEq, Repr

/-- Source: Portaria 110/2025 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Operation eligibility: farm in the
affected zone and in annex I, covered sector, production loss of at least 30 % (milli-percent) confirmed by the CCDR
(plant sectors) or DGAV (sheep). -/
def operationEligible (inAffectedZone inAnnexI : Bool) (s : Sector) (lossRate : Rate) (confirmed : Bool) : Bool :=
  inAffectedZone && inAnnexI && s != .otherSector && decide (30000 ≤ lossRate) && confirmed

/-- An applicant eligible only through the annex-I branch of art. 6 n.º 1 a) (farm not in the affected zone) can
never have an eligible operation under art. 7 n.º 1 a). -/
theorem art6_annex_branch_blocked_by_art7 (s : Sector) (r : Rate) (c : Bool) :
    operationEligible false true s r c = false := by simp [operationEligible]

/-- Source: Portaria 110/2025 [decreto] art. 8 n.os 1-5 (vigor 1900-01-01). Non-repayable fixed amount (annex II
amount `fixed`, cents), minus insurance/risk-tool indemnities (the franchise is supported), capped at 42 000 euro,
then reduced proportionally (`budget`/`totalEligible`) if eligible applications exceed the art. 3 budget. -/
def aid (fixed indemnities budget totalEligible : Nat) : Nat :=
  let capped := min (fixed - indemnities) 4200000
  if budget < totalEligible then capped * budget / totalEligible else capped

theorem aid_le_cap (f i b t : Nat) : aid f i b t ≤ 4200000 := by
  unfold aid
  split
  · have hc : min (f - i) 4200000 ≤ 4200000 := Nat.min_le_right _ _
    have hm : min (f - i) 4200000 * b ≤ t * min (f - i) 4200000 := by
      rw [Nat.mul_comm t]; exact Nat.mul_le_mul_left _ (by omega)
    exact Nat.le_trans (Nat.div_le_of_le_mul hm) hc
  · exact Nat.min_le_right _ _

/-- Source: Portaria 110/2025 [decreto] art. 10 n.os 2-4 (vigor 1900-01-01). Opinion within 20 working days of the
application deadline; approval by 2025-06-30; communication within 5 working days of the decision. -/
def decisionTimely (wd : Date → Bool) (applicationDeadline opinion approval communicated : Date) : Bool :=
  withinWorkingDays wd 20 applicationDeadline opinion && approval ≤ ⟨2025, 6, 30⟩ &&
  withinWorkingDays wd 5 approval communicated

/-- Source: Portaria 110/2025 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The approval lapses unless the acceptance
term is submitted within 30 working days (counted here from notice of the decision). -/
def approvalLapses (wd : Date → Bool) (notified : Date) (accepted : Option Date) (today : Date) : Bool :=
  match accepted with
  | some a => !withinWorkingDays wd 30 notified a
  | none => !withinWorkingDays wd 30 notified today

/-- Source: Portaria 110/2025 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Payment requests by 2025-09-30 (the date
of electronic submission counts, n.º 1). -/
def paymentRequestTimely (submitted : Date) : Bool := submitted ≤ ⟨2025, 9, 30⟩

/-- Source: Portaria 110/2025 [decreto] art. 15 n.os 1, 3 (vigor 1900-01-01). IFAP pays by 2025-12-31, by transfer
to the account in the beneficiary's IB record. -/
def paymentRegular (paid : Date) (toIbAccount : Bool) : Bool := paid ≤ ⟨2025, 12, 31⟩ && toIbAccount

/-! ## Regulamento 363/2023 — magistrates' travel allowances -/

/-- Source: Regulamento 363/2023 [anexo] art. 11 (vigor 1900-01-01). No allowance beyond 90 consecutive days of
travel, save the DL 106/98 art. 12 n.º 2 exception (a flag). -/
def paidDays (days : Nat) (exception : Bool) : Nat := if exception then days else min days 90

/-- Source: Regulamento 363/2023 [anexo] art. 12 n.os 1, 4, 5 (vigor 1900-01-01). Daily trip facts. -/
structure DailyTrip where
  distanceKm : Nat
  covers13to14 : Bool
  covers20to21 : Bool
  lodging : Bool
  lunchInKind : Bool
  dinnerInKind : Bool
  lodgingInKind : Bool
  noTransportBackBy22 : Bool

/-- Source: Regulamento 363/2023 [anexo] art. 12 n.os 1, 4, 5 (vigor 1900-01-01). Percentage of the daily
allowance (milli-percent) for daily trips beyond 20 km: 25 % lunch period, 25 % dinner period, 50 % lodging;
nothing for items given in kind; lodging counts only without public transport back by 22:00. -/
def dailyPct (t : DailyTrip) : Rate :=
  if t.distanceKm ≤ 20 then 0 else
    (if t.covers13to14 && !t.lunchInKind then 25000 else 0) +
    (if t.covers20to21 && !t.dinnerInKind then 25000 else 0) +
    (if t.lodging && t.noTransportBackBy22 && !t.lodgingInKind then 50000 else 0)

theorem dailyPct_le_full (t : DailyTrip) : dailyPct t ≤ 100000 ∧ 0 ≤ dailyPct t := by
  unfold dailyPct; split <;> (repeat' split) <;> decide

/-- Source: Regulamento 363/2023 [anexo] art. 12 n.os 2, 6 (vigor 1900-01-01). The successive-days regime applies
only to trips lasting more than 24 hours (its table, beyond 50 km, is not in the DB text). -/
def successiveDaysRegime (hours distanceKm : Nat) : Bool := 24 < hours && 50 < distanceKm

/-- Source: Regulamento 363/2023 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Cross-border daily trips to Spain:
20 % of the daily allowance if no meal period is covered or meals are given in kind; otherwise the n.º 1 table
(`tablePct`, not in the DB text). -/
def crossBorderPct (coversMealPeriod mealsInKind : Bool) (tablePct : Rate) : Rate :=
  if !coversMealPeriod || mealsInKind then 20000 else tablePct

/-- Source: Regulamento 363/2023 [anexo] art. 15 n.º 2 e) (vigor 1900-01-01). Allowance paid after deducting the
meal subsidy when the lunch period falls on a working day. -/
def netAllowance (gross mealSubsidy : Cents) (lunchPeriod workingDay : Bool) : Cents :=
  if lunchPeriod && workingDay then gross - mealSubsidy else gross

/-- Source: Regulamento 363/2023 [anexo] art. 15 n.os 2 g), 3 (vigor 1900-01-01). Itineraries are normally filed the
month after the trips; DGAJ does not guarantee reimbursement in the same financial year when filed more than 120 days
after the trip. -/
def sameYearGuaranteeLost (trip filed : Date) : Bool := !withinDays 120 trip filed

end Law.Acts.Varios.P2002
