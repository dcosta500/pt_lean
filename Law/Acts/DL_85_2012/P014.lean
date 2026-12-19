import Law.Common
import Law.Coimas.Frames
import Law.Prazos.Counting

/-!
# DL 85/2012 [anexo] (PCEDA, Aujeszky disease plan): arts. 41, 42, 44, 45, 46, 49, 51, 52, 53, 56

## Formalized
* art. 41: exceptions to compulsory vaccination (`vaccinationExempt`), the suspension request
  (`suspensionRequestComplete`), and specific vaccination programmes (`specificProgrammeApprovable`).
* art. 42: "região" (≥ 2000 km²) and the classification of zonas epidemiológicas (`isRegion`,
  `zoneIndemne`, `zoneOfficiallyIndemne`).
* art. 44: movement of pigs from A1 herds (`canMoveA1`).
* art. 45: movement of pigs from A2 herds and its two derogations (`canMoveA2`, `destStatusA2`).
* art. 46: movement of replacement pigs: serology windows, design prevalences, quarantine, origin
  status (`replacementMoveOk`, `designPrevalence`).
* art. 49: operating conditions of centros de agrupamento / entrepostos (`centreCompliant`).
* art. 51: sanitary police measures on suspicion: status change, screening deadline of 5 dias úteis,
  movement ban, lifting of the sequestro, confirmation (`onSuspicion`, `screeningDeadline`,
  `sequestroMoveAllowed`, `sequestroLifted`, `onConfirmation`).
* art. 52: coima frames, negligence halving, attempt (`frame`, `attemptAllows`, `Offence`).
* art. 53: accessory sanctions and their 2-year maximum (`maxDurationMonths`, `sanctionEndsBy`).
* art. 56: distribution of the coima proceeds (`share`, `regionalRevenue`).

## Readings and modelling choices
* Status order is art. 12 n.º 2 ("por ordem crescente" A1 < A2 < A3 < A4 < A5); A4S/A5S are outside
  that order (`rank = none`).
* art. 42 n.º 2 a) "todas as explorações adquiriram a classificação sanitária indemne": the literal
  reading (exactly A4) and the inclusive reading (A4 or A5) differ: a zone mixing A4 and A5 herds is
  neither indemne nor oficialmente indemne under the literal reading (`mixed_zone_readings`).
  The inclusive reading is used for `zoneIndemne`.
* art. 44 n.º 1 cites "o prazo de 180 dias previsto para o rastreio de avaliação", but no 180-day
  period appears in the act's DB text (art. 17 fixes the rastreio de avaliação by 30 April 2013 or
  within 30 days of notification). The start of the 180 days is therefore a parameter
  (`evalPeriodStart`). n.º 2 (from 1 Nov 2013) is read as cumulative with n.º 1.
* art. 45 n.º 2 b): the "entrada em vigor do presente Plano" is not in the DB text: parameter
  `planStart`; "dois anos" counted under CC 279 c) (`Law.Prazos.addMonths … 24`), end exclusive.
  Note (not a finding): route a) (same owner) requires DGAV authorisation and a destination in a zone
  without the indemne classification, route b) (third party, transitional) requires neither
  (`thirdParty_route_ignores_zone`). Every live movement needs DGAV authorisation anyway (art. 43
  n.º 1), so only the zone condition differs; the asymmetry is transitional and looks deliberate.
* art. 46 n.º 2 "com 21 dias de intervalo" read as at least 21 days. n.º 3/n.º 4 design prevalences
  0,1 % / 2 % at 95 %: the sample size is a statistical input (`sampleSufficient`); under the
  binomial (infinite-population) model the minimum sample is 2995 vs 149 pigs (`binomial_min_n`).
  n.º 6 lets an A3 origin supply an A4/A5 destination, which then takes the origin status
  (consistent with art. 43 n.ºs 2–3).
* art. 51: "outras classificações" in n.º 1 c) includes A1, A3 and the already suspended A4S/A5S.
  Note: n.º 1 b) says "oficialmente indemne suspeito (A5S)", n.ºs 3 and art. 12 say "suspenso":
  a drafting slip. n.º 3 does not say "respetivamente"; it is modelled pairwise (A4S→A4, A5S→A5).
  "Dias úteis" are a business-day predicate parameter (`Law.Prazos.addC`).
* art. 52: amounts in cents. The minimum 500 € is common to natural and legal persons. All frames lie
  within RGCO art. 17 (`frames_within_rgco`).
* art. 56: when the same entity instructs and decides (under art. 55 both are DGAV), it receives
  30 % (`same_instructor_decider_share`).

## Findings
None.

## Left out
art. 55 (competence; triaged organisational). Qualitative duties (quarantine measures, profilaxia,
the content of the inquérito epidemiológico, cleaning and disinfection) are Bool inputs.
-/

namespace Law.Acts.DL_85_2012.P014

open Law

/-- Herd health status (art. 12 n.º 2 labels). -/
inductive Status
  | A1 | A2 | A3 | A4 | A5 | A4S | A5S
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 12 n.º 2 (vigor 2012-10-20). Increasing order A1 < … < A5;
suspended statuses are outside the order. -/
def rank : Status → Option Nat
  | .A1 => some 1 | .A2 => some 2 | .A3 => some 3 | .A4 => some 4 | .A5 => some 5
  | .A4S => none | .A5S => none

/-- `s` is at least `t` in the art. 12 order. -/
def atLeast (s t : Status) : Bool :=
  match rank s, rank t with
  | some a, some b => b ≤ a
  | _, _ => false

/-! ## Art. 41 — exceptions to compulsory vaccination -/

structure VaxCase where
  status : Status
  /-- DGAV has authorised suspension of vaccination (n.º 1 a)). -/
  suspensionAuthorised : Bool
  /-- herd kept in an entreposto for slaughter or a centro de agrupamento (n.º 1 c)). -/
  inEntrepostoOrCentro : Bool
  /-- days between the planned vaccination date and the planned slaughter date, if any (n.º 1 d)). -/
  daysVaxToSlaughter : Option Nat

/-- Source: DL 85/2012 [anexo] art. 41 n.º 1 (vigor 2012-10-20). Exempt from compulsory vaccination:
A4 with DGAV suspension authorisation, A5, entrepostos/centros, or slaughter < 30 days after the
planned vaccination. -/
def vaccinationExempt (c : VaxCase) : Bool :=
  (c.status == .A4 && c.suspensionAuthorised) || c.status == .A5 || c.inEntrepostoOrCentro ||
  (match c.daysVaxToSlaughter with
   | some d => decide (d < 30)
   | none => false)

/-- Source: DL 85/2012 [anexo] art. 41 n.º 2 (vigor 2012-10-20). The producer's request for the
n.º 1 a) authorisation must be accompanied by the veterinarian's technical report. -/
def suspensionRequestComplete (requestFiled vetReportAttached : Bool) : Bool :=
  requestFiled && vetReportAttached

/-- Source: DL 85/2012 [anexo] art. 41 n.ºs 3-4 (vigor 2012-10-20). A specific programme proposed by
the veterinarian for epidemiological reasons may be approved (by despacho of the director-general,
n.º 4) only if it meets at least the art. 39 conditions; `lowRiskRegion` binds only under the reading
that n.º 4 restricts n.º 3 (`restrictive`). -/
def specificProgrammeApprovable (restrictive epiReasons proposedByVet meetsArt39 lowRiskRegion : Bool) :
    Bool :=
  epiReasons && proposedByVet && meetsArt39 && (!restrictive || lowRiskRegion)

/-- Suspended and lower-status herds are never exempt by their status: only c) or d) can exempt them. -/
theorem vax_exempt_low_status (c : VaxCase) (h : c.status ≠ .A4 ∧ c.status ≠ .A5) :
    vaccinationExempt c = (c.inEntrepostoOrCentro ||
      match c.daysVaxToSlaughter with | some d => decide (d < 30) | none => false) := by
  obtain ⟨s, a, e, d⟩ := c
  cases s <;> simp_all [vaccinationExempt] <;> rfl

/-- The two readings of n.º 4 differ exactly outside low-risk regions. -/
theorem programme_readings_differ (e p m l : Bool) :
    specificProgrammeApprovable true e p m l ≠ specificProgrammeApprovable false e p m l ↔
      (e && p && m && !l) = true := by
  cases e <;> cases p <;> cases m <;> cases l <;> decide

/-! ## Art. 42 — region and epidemiological zone -/

/-- Source: DL 85/2012 [anexo] art. 42 n.º 1 a) (vigor 2012-10-20). A region has at least 2000 km²,
is subject to inspection and includes at least one NUT III (mainland) or island. -/
def isRegion (areaKm2 : Nat) (inspected includesNUT3orIsland : Bool) : Bool :=
  decide (2000 ≤ areaKm2) && inspected && includesNUT3orIsland

/-- Administrative unit of a zona epidemiológica. -/
inductive ZoneUnit | freguesia | concelho
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 42 n.º 2 a) (vigor 2012-10-20). Zona indemne: every herd has the
indemne classification (inclusive reading: A4 or A5). -/
def zoneIndemne (hs : List Status) : Bool := hs.all (fun s => s == .A4 || s == .A5)

/-- Source: DL 85/2012 [anexo] art. 42 n.º 2 a) (vigor 2012-10-20). Literal reading: exactly A4. -/
def zoneIndemneLiteral (hs : List Status) : Bool := hs.all (· == .A4)

/-- Source: DL 85/2012 [anexo] art. 42 n.º 2 b) (vigor 2012-10-20). Zona oficialmente indemne: every
herd is A5. -/
def zoneOfficiallyIndemne (hs : List Status) : Bool := hs.all (· == .A5)

/-- A zone mixing A4 and A5 herds has no classification under the literal reading. -/
theorem mixed_zone_readings :
    zoneIndemneLiteral [.A4, .A5] = false ∧ zoneOfficiallyIndemne [.A4, .A5] = false ∧
      zoneIndemne [.A4, .A5] = true := by decide

/-- Under the inclusive reading an oficialmente indemne zone is also indemne. -/
theorem official_implies_indemne (hs : List Status) (h : zoneOfficiallyIndemne hs = true) :
    zoneIndemne hs = true := by
  simp only [zoneOfficiallyIndemne, zoneIndemne, List.all_eq_true] at *
  intro x hx; have := h x hx; simp_all

/-! ## Arts. 44–46 — movements -/

/-- Destination of a movement. -/
inductive Dest | matadouro | recriaAcabamento | otherFarm
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 44 n.ºs 1-2 (vigor 2012-10-20). A1 pigs move only to slaughter,
after the 180-day period of the rastreio de avaliação; from 1 Nov 2013 also only after the
epidemiological evaluation. -/
def canMoveA1 (dest : Dest) (evalPeriodStart today : Date) (evalDone : Bool) : Bool :=
  dest == .matadouro && decide (evalPeriodStart.toDays + 180 ≤ today.toDays) &&
    (decide (today < ⟨2013, 11, 1⟩) || evalDone)

structure A2Move where
  dest : Dest
  sameOwner : Bool
  dgavAuthorised : Bool
  /-- destination lies in a zone where the indemne classification is already implemented. -/
  destZoneIndemneImplemented : Bool
  date : Date

/-- Source: DL 85/2012 [anexo] art. 45 n.ºs 1-2 (vigor 2012-10-20). A2 pigs go only to the
slaughterhouse, or to a recria/acabamento farm: a) same owner, DGAV authorisation, zone not yet
classified indemne; b) another owner, within two years of the Plan's entry into force. -/
def canMoveA2 (planStart : Date) (m : A2Move) : Bool :=
  m.dest == .matadouro ||
  (m.dest == .recriaAcabamento &&
    ((m.sameOwner && m.dgavAuthorised && !m.destZoneIndemneImplemented) ||
     (!m.sameOwner && decide (m.date < Law.Prazos.addMonths planStart 24))))

/-- Source: DL 85/2012 [anexo] art. 45 n.º 2 b) (vigor 2012-10-20). Under route b) the destination
acquires the origin's status (A2). -/
def destStatusA2 (m : A2Move) (destStatus : Status) : Status :=
  if m.dest == .recriaAcabamento && !m.sameOwner then .A2 else destStatus

/-- Route b) ignores the zone condition and authorisation that route a) imposes. -/
theorem thirdParty_route_ignores_zone (p d : Date) (h : d < Law.Prazos.addMonths p 24) :
    canMoveA2 p ⟨.recriaAcabamento, false, false, true, d⟩ = true ∧
      canMoveA2 p ⟨.recriaAcabamento, true, true, true, d⟩ = false := by
  simp [canMoveA2, h]

/-- After the transitional period only route a) and slaughter remain. -/
theorem after_transition (p : Date) (m : A2Move) (h : ¬ m.date < Law.Prazos.addMonths p 24) :
    canMoveA2 p m = (m.dest == .matadouro ||
      (m.dest == .recriaAcabamento && m.sameOwner && m.dgavAuthorised &&
        !m.destZoneIndemneImplemented)) := by
  obtain ⟨de, s, a, z, d⟩ := m
  cases de <;> cases s <;> simp_all [canMoveA2] <;> rfl

/-- Source: DL 85/2012 [anexo] art. 46 n.ºs 3-4 (vigor 2012-10-20). Design prevalence (milli-percent)
for the replacement-pig serology: 0,1 %, or 2 % for total (re)population other than recria/acabamento;
confidence 95 % in both cases. -/
def designPrevalence (totalRepopulation isRecriaAcabamento : Bool) : Rate :=
  if totalRepopulation && !isRecriaAcabamento then 2000 else 100

/-- Source: DL 85/2012 [anexo] art. 46 n.ºs 3-4 (vigor 2012-10-20). Confidence level, milli-percent. -/
def confidence : Rate := 95000

/-- Binomial (infinite-population) model: `n` tested pigs detect prevalence `p` (milli-percent) with
confidence `c` iff `(1 - p)^n ≤ 1 - c`. A modelling choice, not statutory text. -/
def binomialSufficient (p c n : Nat) : Bool :=
  decide ((100000 - p) ^ n * 100000 ≤ (100000 - c) * 100000 ^ n)

/-- Minimum samples under the binomial model: 2995 pigs at 0,1 %, 149 at 2 %. -/
theorem binomial_min_n :
    binomialSufficient 100 95000 2995 = true ∧ binomialSufficient 100 95000 2994 = false ∧
    binomialSufficient 2000 95000 149 = true ∧ binomialSufficient 2000 95000 148 = false := by
  decide +kernel

structure ReplacementMove where
  destStatus : Status
  originStatus : Status
  originIsSelectionOrMultiplication : Bool
  moveDay : Date
  /-- days of negative serological controls: origin control, destination control. -/
  originControl : Option Date
  destControl : Option Date
  /-- tested sample suffices for the n.º 3/4 design prevalence (statistical input). -/
  sampleSufficient : Bool
  quarantineDone : Bool

/-- Source: DL 85/2012 [anexo] art. 46 n.ºs 1-2, 5-6 (vigor 2012-10-20). To an A3 herd: negative
control in the 15 days before the move; to A4/A5: two negative controls ≥ 21 days apart, at origin
and destination; always quarantine, origin a selection/multiplication farm of status ≥ A3. -/
def replacementMoveOk (r : ReplacementMove) : Bool :=
  let serology : Bool :=
    match r.destStatus with
    | .A3 =>
      match r.originControl with
      | some t => decide (t.toDays ≤ r.moveDay.toDays ∧ r.moveDay.toDays ≤ t.toDays + 15)
      | none => false
    | .A4 | .A5 =>
      match r.originControl, r.destControl with
      | some t1, some t2 => decide (t1.toDays + 21 ≤ t2.toDays)
      | _, _ => false
    | _ => true
  serology && r.sampleSufficient && r.quarantineDone && r.originIsSelectionOrMultiplication &&
    atLeast r.originStatus .A3

/-- Source: DL 85/2012 [anexo] art. 46 n.º 6 (vigor 2012-10-20). The destination acquires the origin
classification. -/
def replacementDestStatusAfter (r : ReplacementMove) : Status := r.originStatus

/-- The 2 % derogation is weaker than the general 0,1 % (twenty times the prevalence). -/
theorem derogation_twenty_fold :
    designPrevalence true false = 20 * designPrevalence false false := by decide

/-! ## Art. 49 — centros de agrupamento and entrepostos -/

/-- Source: DL 85/2012 [anexo] art. 49 a)-c) (vigor 2012-10-20). Veterinarian ensuring no contact
between herds of different status (except slaughter animals), admission only of identified animals from
unrestricted herds (or DL 142/2006 slaughter animals) with checks on admission, and RED kept ≥ 3 years. -/
def centreCompliant (vetEnsuresSeparation admitsOnlyEligible checksOnAdmission : Bool)
    (redRetentionYears : Nat) : Bool :=
  vetEnsuresSeparation && admitsOnlyEligible && checksOnAdmission && decide (3 ≤ redRetentionYears)

/-! ## Art. 51 — sanitary police measures -/

/-- Source: DL 85/2012 [anexo] art. 51 n.º 1 b)-c) (vigor 2012-10-20). Status acquired at once on
suspicion: A4 → A4S, A5 → A5S, every other status → A2. -/
def onSuspicion : Status → Status
  | .A4 => .A4S
  | .A5 => .A5S
  | _ => .A2

/-- Source: DL 85/2012 [anexo] art. 51 n.º 1 b)-c) (vigor 2012-10-20). Screening ordered: additional
(arts. 27-32) for A4/A5, art. 33 serology otherwise. -/
def additionalScreening (s : Status) : Bool := s == .A4 || s == .A5

/-- Source: DL 85/2012 [anexo] art. 51 n.º 1 b)-c) (vigor 2012-10-20). The screening must be done
within five dias úteis after the suspicion (day numbers; `biz` = dia útil). -/
def screeningDeadline (biz : Nat → Bool) (suspicionDay : Nat) : Nat :=
  Law.Prazos.addC biz suspicionDay 5

/-- Source: DL 85/2012 [anexo] art. 51 n.º 1 d) (vigor 2012-10-20). No movement to or from the herd,
except to the slaughterhouse. -/
def sequestroMoveAllowed (d : Dest) : Bool := d == .matadouro

/-- Source: DL 85/2012 [anexo] art. 51 n.ºs 3-4 (vigor 2012-10-20). The sequestro is lifted when
A4S/A5S regain A4/A5, or an A2 herd reaches A3. -/
def sequestroLifted (underSequestro now : Status) : Bool :=
  match underSequestro with
  | .A4S => now == .A4
  | .A5S => now == .A5
  | .A2 => now == .A3
  | _ => false

/-- Source: DL 85/2012 [anexo] art. 51 n.º 5 (vigor 2012-10-20). Virus confirmed: the herd keeps or
acquires A2. -/
def onConfirmation (_ : Status) : Status := .A2

/-- Every herd under suspicion is in a status from which n.ºs 3-4 provide a way out. -/
theorem suspicion_has_exit (s : Status) :
    ∃ t, sequestroLifted (onSuspicion s) t = true := by
  cases s <;> first
    | exact ⟨.A3, rfl⟩ | exact ⟨.A4, rfl⟩ | exact ⟨.A5, rfl⟩

/-- A herd one step below indemne (A3) drops to A2 on mere suspicion, while A4 only becomes A4S. -/
theorem suspicion_asymmetry : onSuspicion .A3 = .A2 ∧ onSuspicion .A4 = .A4S := ⟨rfl, rfl⟩

/-- The screening deadline is at least 5 and at most 5·65 days after the suspicion. -/
theorem screening_deadline_bounds (biz : Nat → Bool) (s : Nat) :
    s + 5 ≤ screeningDeadline biz s ∧ screeningDeadline biz s ≤ s + 5 * (Law.Prazos.W + 1) :=
  ⟨Law.Prazos.addC_ge biz s 5, Law.Prazos.addC_le biz s 5⟩

/-! ## Art. 52 — contra-ordenações -/

/-- The offences of n.º 1 a)-q). -/
inductive Offence
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 52 n.º 1 (vigor 2012-10-20). Articles of the Plan whose breach
each alínea punishes (q: obstruction of DGAV measures, none). -/
def citedArticles : Offence → List String
  | .a => ["10"] | .b => ["11"] | .c => ["15", "16", "16-A"] | .d => ["17", "18"]
  | .e => ["19", "20"] | .f => ["21", "22"] | .g => ["23", "24", "25", "26"]
  | .h => ["27", "28", "29", "30", "31", "32"] | .i => ["33", "34", "35", "36", "37"]
  | .j => ["38"] | .k => ["39"] | .l => ["41-A"] | .m => ["43", "44", "45", "46", "47"]
  | .n => ["48"] | .o => ["49"] | .p => ["51"] | .q => []

/-- Source: DL 85/2012 [anexo] art. 52 n.ºs 1-2 (vigor 2012-10-20). Frame (min, max) in cents:
500 € to 3740 € (natural) or 44 891 € (legal person); negligence halves both limits. -/
def frame (legalPerson negligent : Bool) : Nat × Nat :=
  let lo := 50000
  let hi := if legalPerson then 4489100 else 374000
  if negligent then (lo / 2, hi / 2) else (lo, hi)

/-- Source: DL 85/2012 [anexo] art. 52 n.º 3 (vigor 2012-10-20). Attempt: the consummated frame
specially attenuated (RGCO art. 18 n.º 3 halving, `Law.Coimas.attenAllows`). -/
def attemptAllows (legalPerson negligent : Bool) (c : Nat) : Prop :=
  Law.Coimas.attenAllows (frame legalPerson negligent).1 (frame legalPerson negligent).2 c

/-- All frames lie within the RGCO art. 17 defaults. -/
theorem frames_within_rgco :
    Law.Coimas.rgcoMinNat ≤ (frame false false).1 ∧
    (frame false false).2 ≤ Law.Coimas.rgcoMaxNat ∧ (frame true false).2 ≤ Law.Coimas.rgcoMaxLeg ∧
    (frame false true).2 ≤ Law.Coimas.rgcoNegMaxNat ∧ (frame true true).2 ≤ Law.Coimas.rgcoNegMaxLeg := by
  decide

/-- The halving is exact (no rounding) for every frame. -/
theorem negligence_exact_half (lp : Bool) :
    2 * (frame lp true).1 = (frame lp false).1 ∧ 2 * (frame lp true).2 = (frame lp false).2 := by
  cases lp <;> decide

/-! ## Art. 53 — accessory sanctions -/

inductive Sanction
  | perda | interdicao | privacaoSubsidio | privacaoFeiras | privacaoConcursos | encerramento
  | suspensaoLicencas
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Maximum duration in months for
alíneas b)-g); a) (perda) has none. -/
def maxDurationMonths : Sanction → Option Nat
  | .perda => none
  | _ => some 24

/-- Source: DL 85/2012 [anexo] art. 53 n.º 2 (vigor 1900-01-01). A sanction ending on `endDay` is
within the maximum counted from the trânsito em julgado (CC 279 c) month counting). -/
def sanctionEndsBy (s : Sanction) (transito endDay : Date) : Bool :=
  match maxDurationMonths s with
  | some k => decide (endDay ≤ Law.Prazos.addMonths transito k)
  | none => true

/-! ## Art. 56 — destination of coima proceeds -/

inductive Recipient | estado | autuante | instrutor | decisor
  deriving DecidableEq, Repr

/-- Source: DL 85/2012 [anexo] art. 56 n.º 1 (vigor 1900-01-01). Shares in milli-percent:
60 % State, 10 % entity that issued the auto, 10 % instructing entity, 20 % deciding entity. -/
def share : Recipient → Rate
  | .estado => 60000 | .autuante => 10000 | .instrutor => 10000 | .decisor => 20000

/-- Source: DL 85/2012 [anexo] art. 56 n.º 2 (vigor 1900-01-01). Coimas applied in the Regiões
Autónomas are entirely the region's own revenue (exact units of 10⁻⁵ cent). -/
def regionalRevenue (amount : Cents) (autonomousRegion : Bool) : Int :=
  if autonomousRegion then scaled amount 100000 else 0

/-- The shares exhaust the proceeds. -/
theorem shares_total :
    share .estado + share .autuante + share .instrutor + share .decisor = 100000 := by decide

/-- An entity that both instructs and decides (DGAV, under art. 55) receives 30 %, 40 % if it also
issued the auto. -/
theorem same_instructor_decider_share :
    share .instrutor + share .decisor = 30000 ∧
      share .autuante + share .instrutor + share .decisor = 40000 := by decide

end Law.Acts.DL_85_2012.P014
