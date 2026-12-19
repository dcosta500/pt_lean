import Law.Common

/-!
# DL 28-A/2020 (landscape reordering and management: PRGP, AIGP, OIGP), batch 007

## Articles formalized
2 (vulnerable territories: the 40 % hazard criterion, enclosed freguesias, the 200 km² exclusion, ICNF-initiated AIGP
outside the delimitation), 10 (public discussion of a PRGP proposal: 5-day notice, at least 20 days, final version within
30 days extendable once), 14 (constitution of an AIGP and its caducity after three years without an approved OIGP),
15 (who may be entidade gestora; 30-day designation deadline), 15-A (empresa local only with a rural-development object;
25-year look-back in place of three years), 21 (OIGP proposal: at least 15 days of consultation, ICNF parecer in 15 days,
suspension, tacit approval, missing pareceres do not block), 24 (notification of owners: personal or by edital, at least 30
days to adhere, mandatory contents), 24-A (adhesion modalities, presumed adhesion, 30-day contract deadline with 10 days'
notice), 25 (OIGP term: 25 years, extensions up to 50 in all), 25-A (transitional regime for PRR-financed OIGP approved
until 31 December 2026).

## Modelling choices and readings
* Areas are in hectares (`Nat`); 1 km² = 100 ha, so 200 km² = 20 000 ha. "Mais de 40 %" is strict:
  `100 · hazard > 40 · area`.
* Art. 2 n.º 2: the "área global" of the isolated or contiguous group of freguesias above 40 % is an input
  (`clusterAreaHa`), computed from the map. The exclusion bites only freguesias that meet criterion a) (the text says
  "freguesias com mais de 40 %"), not freguesias enclosed under b). "Continuidade territorial" (n.º 1) is a judgment
  input.
* Day periods (arts. 10, 15, 21, 24, 24-A) are compared as counted days on an abstract day line (`Nat`): the decree gives
  no counting rule of its own, so the caller supplies days already counted under the applicable regime.
* "Com a antecedência de cinco dias" (art. 10 n.º 1) and "antecedência mínima de 10 dias" (art. 24-A n.º 4) are read as
  "at least".
* Art. 21 n.º 7: the suspension of the ICNF period lasts while the prior authorization or parecer is pending, but at most
  until its own 15-day deadline (after which n.º 8 makes an authorization tacitly granted and n.º 9 makes a parecer
  dispensable). With several prior bodies the latest one counts.
* Year periods (arts. 14, 25) add calendar years, clamping 29 February to 28 February (modelling choice).

## Notes (not findings)
* Art. 2 n.º 2 vs n.º 1 b): a freguesia wholly enclosed by freguesias above 40 % still meets b) when the enclosing group is
  excluded under n.º 2 for being under 200 km² (`enclave_survives_exclusion`). Only the judgment of "continuidade
  territorial" in n.º 1 keeps such an isolated enclave out; not a finding.
* Art. 2 n.º 5 writes "PRPG" for "PRGP": typo.
* Art. 21 n.º 7, read literally, leaves the ICNF period suspended for as long as a prior parecer is missing; n.º 9 removes
  the practical effect (the final decision can be taken anyway). Under the capped reading the ICNF parecer is due at most
  30 counted days after submission (`icnf_deadline_le_30`).
* Art. 25 and art. 15-A n.º 2 both use 25 years: an empresa local gestora is measured on a 25-year window equal to the
  initial OIGP term, while the OIGP may be extended to 50 years. Lei 50/2012 [corpo] art. 62 n.º 15 (read this session,
  vigor 2025-01-01) already exempts companies in silvicultura from art. 62 n.º 1 altogether.
* Art. 15 n.º 4 points to "contrato previsto n.º 3 do artigo 18.º"; art. 18 n.º 3 (read this session) is the contract
  awarding public support. Not a wrong reference.
* Art. 25-A n.º 3 punishes non-conformity "com o disposto no número anterior" (n.º 2, the duty to complete arts. 7 and 8 of
  DL 96/2013) by reference to art. 15 of DL 96/2013; the frame is not reproduced here.

## Findings
None.

## Left out
Art. 2 n.os 3 and 4 (portaria approving the delimitation, guidelines); art. 10 n.º 3 (weighing results); art. 14 n.os 2 to
4 (basis and publicity of the act); art. 21 n.os 1, 2, 5 and 10 (meeting procedure, compromise declarations, forwarding);
art. 24 n.º 1 reference to CPA arts. 110 ff.; art. 25-A n.º 4 (choice of simplified procurement regimes, only a flag).
-/

namespace Law.Acts.DL_28_A_2020.P007

open Law

/-! ## Art. 2 — vulnerable territories -/

/-- One km² in hectares. -/
def haPerKm2 : Nat := 100

structure Freguesia where
  continental : Bool
  areaHa : Nat
  /-- Area under high and very high rural-fire hazard (latest hazard map), in ha. -/
  hazardHa : Nat
  deriving DecidableEq, Repr

/-- Source: DL 28-A/2020 [decreto] art. 2 n.º 1 a) (vigor 2026-03-10). Mainland freguesia with more than 40 % of its
territory under high and very high rural-fire hazard. -/
def critA (f : Freguesia) : Bool :=
  f.continental && decide (40 * f.areaHa < 100 * f.hazardHa)

/-- Source: DL 28-A/2020 [decreto] art. 2 n.º 1 b) (vigor 2026-03-10). Mainland freguesia wholly surrounded by
freguesias meeting criterion a) (`neighbours` is the full, non-empty list of bordering freguesias). -/
def critB (f : Freguesia) (neighbours : List Freguesia) : Bool :=
  f.continental && !neighbours.isEmpty && neighbours.all critA

/-- Source: DL 28-A/2020 [decreto] art. 2 n.º 2 (vigor 2026-03-10). Exclusion of freguesias above 40 % whose isolated or
contiguous group has a global area below 200 km². -/
def excluded (f : Freguesia) (clusterAreaHa : Nat) : Bool :=
  critA f && decide (clusterAreaHa < 200 * haPerKm2)

/-- Source: DL 28-A/2020 [decreto] art. 2 n.os 1 and 2 (vigor 2026-03-10). A freguesia may be delimited as vulnerable
(subject to the judgment of territorial continuity). -/
def vulnerable (f : Freguesia) (neighbours : List Freguesia) (clusterAreaHa : Nat) (continuity : Bool) : Bool :=
  continuity && ((critA f && !excluded f clusterAreaHa) || critB f neighbours)

/-- Source: DL 28-A/2020 [decreto] art. 2 n.os 5 and 6 (vigor 2026-03-10). An AIGP may be constituted in a place: within
a PRGP is only preferential (n.º 5); an ICNF initiative may be anywhere on the mainland, free of n.os 1 to 5 (n.º 6). -/
def aigpLocationAllowed (icnfInitiative continental : Bool) : Bool :=
  if icnfInitiative then continental else true

/-- An enclosed freguesia remains vulnerable while every freguesia around it is excluded under n.º 2. -/
theorem enclave_survives_exclusion :
    let ring : Freguesia := ⟨true, 1000, 500⟩
    let inner : Freguesia := ⟨true, 500, 0⟩
    excluded ring 4500 = true ∧ vulnerable ring [inner] 4500 true = false ∧
    vulnerable inner [ring, ring, ring] 0 true = true := by decide

/-- The exclusion never touches a freguesia that does not itself exceed 40 %. -/
theorem excluded_only_critA (f : Freguesia) (c : Nat) (h : critA f = false) : excluded f c = false := by
  simp [excluded, h]

/-- Exactly 40 % does not qualify under a). -/
theorem forty_percent_not_enough (a : Nat) : critA ⟨true, 5 * a, 2 * a⟩ = false := by
  simp [critA]; omega

/-! ## Art. 10 — public discussion of a PRGP proposal -/

/-- Source: DL 28-A/2020 [decreto] art. 10 n.os 1 and 2 (vigor 2022-01-15). The notice precedes the opening by at least
five days and the discussion lasts at least 20 days. -/
def discussionValid (noticeDay openDay closeDay : Nat) : Bool :=
  decide (noticeDay + 5 ≤ openDay) && decide (openDay + 20 ≤ closeDay)

/-- Source: DL 28-A/2020 [decreto] art. 10 n.º 4 (vigor 2022-01-15). Last day for the final version, counted from the
close of the discussion: 30 days, extendable once by 30; `none` when a reasoned motive justifies a different period. -/
def finalVersionDeadline (closeDay : Nat) (extended reasonedMotive : Bool) : Option Nat :=
  if reasonedMotive then none else some (closeDay + if extended then 60 else 30)

/-- Without a reasoned motive the final version is due within 60 days of the close at the latest. -/
theorem finalVersion_le_60 (c : Nat) (e : Bool) (d : Nat) (h : finalVersionDeadline c e false = some d) :
    d ≤ c + 60 := by
  cases e <;> simp [finalVersionDeadline] at h <;> omega

/-- From notice to the earliest possible final-version deadline there are at least 25 days. -/
theorem notice_to_close_ge_25 (n o c : Nat) (h : discussionValid n o c = true) : n + 25 ≤ c := by
  simp [discussionValid] at h; omega

/-! ## Year arithmetic (arts. 14 and 25) -/

/-- Add `k` years, clamping 29 February to 28 February (modelling choice). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ## Art. 14 — constitution of an AIGP -/

inductive AigpAct | prgpDeliberation | ministerialOrder
  deriving DecidableEq, Repr

/-- Source: DL 28-A/2020 [decreto] art. 14 n.os 1 and 2 (vigor 2026-03-10). An AIGP is constituted by the PRGP approval
deliberation, or by order of the forestry minister based on ICNF's proposed eligibility criteria. -/
def aigpConstitutionValid (act : AigpAct) (basedOnIcnfCriteria : Bool) : Bool :=
  match act with
  | .prgpDeliberation => true
  | .ministerialOrder => basedOnIcnfCriteria

/-- Source: DL 28-A/2020 [decreto] art. 14 n.º 5 (vigor 2026-03-10). The approval of the AIGP has lapsed at `t` when no
OIGP was approved within three years of the constitution. -/
def aigpLapsed (constitution : Date) (oigpApproval : Option Date) (t : Date) : Bool :=
  let limit := addYears constitution 3
  decide (limit ≤ t) &&
    match oigpApproval with
    | none => true
    | some a => decide (limit < a)

/-- An OIGP approved before the three-year limit prevents lapse forever. -/
theorem approved_in_time_never_lapses (c a t : Date) (h : a ≤ addYears c 3) :
    aigpLapsed c (some a) t = false := by
  simp only [aigpLapsed, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right; exact Nat.not_lt.mpr h

/-! ## Arts. 15 and 15-A — entidade gestora -/

inductive Modality
  | unidadeGestaoFlorestal | entidadeGestaoFlorestal | gestoraZIF | gestoraBaldio
  | empresaLocal | autarquia | other
  deriving DecidableEq, Repr

/-- Source: DL 28-A/2020 [decreto] art. 15-A n.º 1 (vigor 2022-01-15). An empresa local de promoção do desenvolvimento
local e regional may be entidade gestora only when its object is the promotion of rural development. -/
def empresaLocalAdmissible (ruralDevelopmentObject : Bool) : Bool := ruralDevelopmentObject

/-- Source: DL 28-A/2020 [decreto] art. 15 n.os 1 and 6 (vigor 2026-03-10). Admissible forms of entidade gestora: the four
forest-management forms, an empresa local (subject to art. 15-A), or the territorially competent autarquias (n.º 6). -/
def gestoraAdmissible (m : Modality) (ruralDevelopmentObject : Bool) : Bool :=
  match m with
  | .unidadeGestaoFlorestal | .entidadeGestaoFlorestal | .gestoraZIF | .gestoraBaldio | .autarquia => true
  | .empresaLocal => empresaLocalAdmissible ruralDevelopmentObject
  | .other => false

/-- Source: DL 28-A/2020 [decreto] art. 15 n.º 5 (vigor 2026-03-10). The promoting entity may itself be entidade gestora
when it meets the requirements of n.º 1. -/
def promotoraCanManage (m : Modality) (ruralDevelopmentObject : Bool) : Bool :=
  gestoraAdmissible m ruralDevelopmentObject

/-- Source: DL 28-A/2020 [decreto] art. 15 n.º 4 (vigor 2026-03-10). When no gestora was indicated on submission of the
AIGP proposal, the promotora must designate it within 30 days of signing the art. 18 n.º 3 contract (ICNF heard);
`none` when it was indicated (no deadline). -/
def designationDeadline (indicatedOnSubmission : Bool) (contractDay : Nat) : Option Nat :=
  if indicatedOnSubmission then none else some (contractDay + 30)

/-- Source: DL 28-A/2020 [decreto] art. 15-A n.º 2 (vigor 2022-01-15). Look-back period, in years, of Lei 50/2012 art. 62
n.º 1 a) to d) for an empresa local acting as OIGP gestora (25 instead of the "últimos três anos" of that article). -/
def dissolutionLookbackYears (isOigpGestora : Bool) : Nat :=
  if isOigpGestora then 25 else 3

theorem empresaLocal_needs_rural_object : gestoraAdmissible .empresaLocal false = false := rfl

/-! ## Art. 21 — OIGP proposal -/

/-- Source: DL 28-A/2020 [decreto] art. 21 n.os 3 and 4 (vigor 2026-03-10). The joint approval meeting may take place only
after the proposal has been available for at least 15 days. -/
def approvalMeetingAllowed (availableFrom meetingDay : Nat) : Bool :=
  decide (availableFrom + 15 ≤ meetingDay)

/-- Source: DL 28-A/2020 [decreto] art. 21 n.º 7 (vigor 2026-03-10). Days the ICNF period is suspended: while the prior
authorizations/pareceres are pending, each capped at its own 15-day deadline (`issued` gives, per body, the counted days
until issue, `none` if never issued). -/
def suspensionDays (issued : List (Option Nat)) : Nat :=
  issued.foldl (fun acc o => max acc (match o with | some d => min d 15 | none => 15)) 0

/-- Source: DL 28-A/2020 [decreto] art. 21 n.os 6 and 7 (vigor 2026-03-10). Last day for the ICNF parecer: 15 days from
submission plus the suspension. -/
def icnfDeadline (submission : Nat) (issued : List (Option Nat)) : Nat :=
  submission + 15 + suspensionDays issued

/-- Source: DL 28-A/2020 [decreto] art. 21 n.º 8 (vigor 2026-03-10). A prior authorization not issued within 15 days is
tacitly granted. -/
def authorizationGranted (expressGrant : Bool) (issuedOnDay : Option Nat) : Bool :=
  match issuedOnDay with
  | some d => if d ≤ 15 then expressGrant else true
  | none => true

/-- Source: DL 28-A/2020 [decreto] art. 21 n.º 9 (vigor 2026-03-10). The final decision may be taken once the pareceres
are issued or their deadlines have passed: missing pareceres (ICNF's included) do not block it. -/
def finalDecisionAllowed (today icnfDue : Nat) (icnfIssued : Bool) : Bool :=
  icnfIssued || decide (icnfDue < today)

theorem foldl_max_le (l : List (Option Nat)) (a : Nat) (ha : a ≤ 15) :
    l.foldl (fun acc o => max acc (match o with | some d => min d 15 | none => 15)) a ≤ 15 := by
  induction l generalizing a with
  | nil => simpa using ha
  | cons x xs ih =>
    apply ih
    cases x <;> simp <;> omega

/-- Under the capped reading of n.º 7 the ICNF parecer is due at most 30 counted days after submission. -/
theorem icnf_deadline_le_30 (s : Nat) (l : List (Option Nat)) : icnfDeadline s l ≤ s + 30 := by
  have := foldl_max_le l 0 (by omega)
  simp only [icnfDeadline, suspensionDays]; omega

/-- A late express refusal does not prevent tacit approval. -/
theorem late_refusal_tacit (d : Nat) (h : 15 < d) : authorizationGranted false (some d) = true := by
  simp [authorizationGranted]; omega

/-! ## Art. 24 — notification of owners -/

structure Notification where
  personal : Bool
  /-- Edital under the CPA (used when personal notification is impossible). -/
  edital : Bool
  editalOnProperty : Bool
  sentToMNE : Bool
  adhesionDays : Nat
  actions : Bool
  executionPeriod : Bool
  funding : Bool
  availability : Bool
  adhesionMeans : Bool
  deriving DecidableEq, Repr

/-- Source: DL 28-A/2020 [decreto] art. 24 n.os 1 to 4 (vigor 1900-01-01). A notification is valid: personal when
possible, otherwise by CPA edital plus an edital on the property and dissemination via the MNE; at least 30 days for
voluntary adhesion; all contents a) to e). -/
def notificationValid (personalPossible : Bool) (n : Notification) : Bool :=
  let mode := if personalPossible then n.personal else n.edital && n.editalOnProperty && n.sentToMNE
  mode && decide (30 ≤ n.adhesionDays) && n.actions && n.executionPeriod && n.funding && n.availability && n.adhesionMeans

/-! ## Art. 24-A — adhesion -/

inductive Execution | byOwner | byGestora
  deriving DecidableEq, Repr

/-- Source: DL 28-A/2020 [decreto] art. 24-A n.os 1 and 2 (vigor 2026-03-10). Adhesion modality: the one communicated
within the notification period, otherwise presumed execution by the entidade gestora. -/
def adhesion (response : Option (Execution × Nat)) (periodEnd : Nat) : Execution :=
  match response with
  | some (e, day) => if day ≤ periodEnd then e else .byGestora
  | none => .byGestora

/-- Source: DL 28-A/2020 [decreto] art. 24-A n.º 4 (vigor 2026-03-10). The adhesion contract is signed at most 30 days
after the end of the notification period, on a date announced by the gestora at least 10 days ahead. -/
def contractTimely (periodEnd announceDay contractDay : Nat) : Bool :=
  decide (contractDay ≤ periodEnd + 30) && decide (announceDay + 10 ≤ contractDay)

/-- Silence or a late answer always leads to execution by the gestora. -/
theorem late_answer_gestora (e : Execution) (d p : Nat) (h : p < d) :
    adhesion (some (e, d)) p = .byGestora := by
  simp [adhesion]; omega

/-- A timely contract date must be announced no later than 20 days after the end of the notification period. -/
theorem announce_by_20 (p a c : Nat) (h : contractTimely p a c = true) : a ≤ p + 20 := by
  simp [contractTimely] at h; omega

/-! ## Art. 25 — OIGP term -/

/-- Source: DL 28-A/2020 [decreto] art. 25 (vigor 1900-01-01). A schedule of reasoned extensions (in years) is admissible
when the total term, 25 years plus the extensions, does not exceed 50 years. -/
def extensionsAdmissible (ext : List (Nat × Bool)) : Bool :=
  ext.all (fun e => e.2) && decide (25 + (ext.map Prod.fst).sum ≤ 50)

/-- Source: DL 28-A/2020 [decreto] art. 25 (vigor 1900-01-01). End of the OIGP term. -/
def oigpEnd (approval : Date) (ext : List (Nat × Bool)) : Date :=
  addYears approval (25 + (ext.map Prod.fst).sum)

theorem oigp_term_le_50 (a : Date) (ext : List (Nat × Bool)) (h : extensionsAdmissible ext = true) :
    (oigpEnd a ext).y ≤ a.y + 50 := by
  simp [extensionsAdmissible] at h
  simp [oigpEnd, addYears]; omega

/-! ## Art. 25-A — transitional regime -/

/-- Source: DL 28-A/2020 [decreto] art. 25-A n.º 1 (vigor 2026-03-10). Cut-off date for OIGP approval. -/
def transitionalCutoff : Date := ⟨2026, 12, 31⟩

/-- Source: DL 28-A/2020 [decreto] art. 25-A n.os 1 and 4 (vigor 2026-03-10). The transitional regime covers
(re)afforestation in an OIGP approved by 31 December 2026 whose execution is financed by the PRR. -/
def transitionalApplies (oigpApproval : Date) (prrFinanced afforestation : Bool) : Bool :=
  decide (oigpApproval ≤ transitionalCutoff) && prrFinanced && afforestation

/-- Source: DL 28-A/2020 [decreto] art. 25-A n.º 1 (vigor 2026-03-10). Under the transitional regime the prior
communication (DL 96/2013 arts. 5 and 7) counts as made on the OIGP approval, with no minimum lead time, and is valid
until the end of the contracted PRR execution period. -/
def communicationValidOn (oigpApproval prrEnd t : Date) (prrFinanced afforestation : Bool) : Bool :=
  transitionalApplies oigpApproval prrFinanced afforestation && decide (oigpApproval ≤ t) && decide (t ≤ prrEnd)

/-- Source: DL 28-A/2020 [decreto] art. 25-A n.os 2 and 3 (vigor 2026-03-10). Afforestation under the transitional regime
is a contraordenação (punished under DL 96/2013 art. 15) when the arts. 7 and 8 procedure is not completed by the end of
the contracted PRR period. -/
def transitionalOffence (applies : Bool) (completedOn : Option Date) (prrEnd : Date) : Bool :=
  applies && match completedOn with
    | none => true
    | some d => decide (prrEnd < d)

/-- An OIGP approved on 1 January 2027 is outside the transitional regime. -/
theorem after_cutoff_excluded (p a : Bool) : transitionalApplies ⟨2027, 1, 1⟩ p a = false := by
  have : decide ((⟨2027, 1, 1⟩ : Date) ≤ transitionalCutoff) = false := by decide
  simp [transitionalApplies, this]

end Law.Acts.DL_28_A_2020.P007
