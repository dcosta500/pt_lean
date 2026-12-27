import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 112/2009 (regime jurídico da violência doméstica), selected articles (batch 007)

## Articles formalized
* 2 (definitions: victim, including children/youth exposed to domestic violence; especially vulnerable victim).
* 9 (consent to support: adults, ≥ 16, 12 – 15, < 12; urgency fallback; revocation; LPCJP urgency procedures).
* 20 (protection: threat condition, protective testimony, teleassistance ≤ 6 months with
  prorogation, its extinction or prorogation communicated, automatic extinction after the initial
  term plus two prorogations, hidden address on request).
* 29-A (72-hour evidence deadline after the complaint, unless avocação; referral to local support structures).
* 31 (urgent coercive measures: 48-hour pondering window, consent for the programme measure, cumulability,
  relevance of c) and d) when the victim already left the residence, communication to the MP).
* 34-B (suspended prison sentence always conditioned, always with victim-protection conduct rules).
* 37-A n.º 2, 6, 10, 11 (BDVMVD scope, who may access, quarterly anonymised communication to the CIG).
* 43-A (family-restructuring leave ≤ 10 consecutive days; only remuneration is lost; who is covered).
* 43-B (family-restructuring subsidy: 1/30 formulas, 10-day caps, IAS/30 floor, conditions, non-cumulation).
* 68 (shelter admission; ≤ 6 months unless exceptionally authorised with reasoned opinion and report).
* 83 n.º 1 (regulation within 180 days), 84 (entry into force 30 days after publication, 2009-09-16).

## Modelling choices and readings
* Ages are whole years (`Nat`). Art. 2 a) "até aos 18 anos" is read as "under 18" (`age < 18`).
* Hours are `Nat`; term lengths fixed in months are `Nat`. The teleassistance and shelter periods
  run between dates (`Law.Prazos.addMonths`, CC 279 c)): as durations, their last day counts and
  does not pass from a Sunday or holiday.
* Arts. 29-A n.º 1 and 31 n.º 1: the 72 and 48 hours are clock hours, for the law wants the fastest
  protection («no mais curto período de tempo possível sem exceder as 72 horas», «no prazo máximo de
  48 horas»). The other reading, for the 48 hours only, is CC 279 d), «sendo havido como prazo de um
  ou dois dias o designado por 24 ou 48 horas»: two days, with the end passed from a Sunday or
  holiday. It is a rule for cases of doubt, and names no 72 hours.
* Judgment facts ("ameaça séria", "imprescindível", "especial fragilidade", "circunstâncias impeçam ... em tempo
  útil", "a título excepcional") are `Bool` inputs.
* Art. 9: "representante legal, ou na sua ausência ou se este for o agente do crime, da entidade designada pela lei"
  is `guardianConsent`: the legal representative's consent if available and not the offender, else the designated
  entity's. Under 12, the child is only heard (n.º 5), so its opinion is not a condition.
* Art. 20 n.º 7: the automatic extinction point is "o prazo inicialmente determinado, acrescido de
  duas prorrogações". With nothing communicated no prorogation was ordered, so the module reads each
  of the two as long as the initial term (`teleAutoExtinctEqual`, used by `teleInForce`);
  `teleAutoExtinct` takes other lengths, for the reading that allows them.
* Art. 20 n.º 7: a communication counts from its day. An extinction ends the protection; a
  prorogation communicated by the last day of the automatic term keeps it until an extinction, and a
  later one does not revive it. How long a communicated prorogation lasts is not modelled (n.º 4
  fixes no length).
* Art. 43-A n.º 1: one leave of up to 10 days per forced departure. The article says nothing about a
  second one after a new episode; earlier leaves are not added up (nor the days of art. 43-B).
* Art. 43-B: money is in cents; to keep exact arithmetic the subsidy is computed ×30 (`subsidyTimes30`). The IAS is a
  parameter. For a) the number of days is the leave actually taken under art. 43-A.
* Art. 83 n.º 1 does not say from when the 180 days run; we take the law's entry into force (art. 84) as the trigger
  for the original text; they are a period for an act, so the end passes from a Sunday or holiday.
* The 180 days of art. 37-A n.º 9 have no start in the text and are left out. The article's present
  text is that of Lei 57/2021, in force from 2021-08-17; that law is not in the database, so whether
  the period runs from then cannot be checked.

## Findings
* `subsidy_without_leaving_home_asymmetry`: depends on the reading. Art. 43-B n.º 1 a) pays
  employees «durante o período da licença prevista no artigo anterior», and that licence is for the
  victim «que se veja obrigado a sair da sua residência» (art. 43-A n.º 1). Alíneas b) to d)
  (self-employed, members of statutory bodies, no bond) only set «um limite máximo equivalente a 10
  dias».
  - the condition is only that of a): a self-employed victim who stays at home gets 10 days of
    subsidy, and an employee in the same situation gets none;
  - the «reestruturação familiar» that the subsidy pays for supposes, for everyone, that the victim
    has to leave home: neither gets it. No defect.

## Other theorems
* `consent_cliff_at_12`: an 11-year-old can be supported over its objection (guardian consent suffices), a
  12-year-old cannot.
* `adult_or_16_only_own_consent`: from 16 the victim's own consent is necessary and sufficient.
* `subsidy_floor_dominates_d`: for d) the n.º 2 floor makes the formula exactly IAS/30 per day (n.º 2 is redundant
  there; note, not a finding).
* `subsidy_bounded`, `subsidy_mono_base`: total ≤ 10 × max(base, IAS)/30, monotone in the base.
* `tele_auto_extinct_le_18`: under the equal-prorogation reading the automatic extinction comes at most 18 months
  after the start.
* `entry_into_force_date`, `regulation_deadline_date`.

## Notes (not findings)
* Art. 9 n.º 4 says "entre os 12 e os 16 anos", overlapping n.º 2 at 16; harmless, since at 16 own consent already
  suffices.
* Art. 43-B b): "1/30 do rendimento relevante apurado na última declaração trimestral": if the declared figure
  covers a quarter, 1/30 of it is about three monthly-based daily amounts. The content of that declaration is set
  outside this article and was not read, so this is only flagged.
* Art. 31 n.º 1 b) says "programa para arguidos", art. 2 f) defines "programa para autores de crimes"; same object.

## Left out
* Art. 38 (programmatic State duty) is triaged; art. 37-A n.º 1, 3, 4, 5, 7, 8, 9 are data catalogue and
  organisational content; art. 83 n.º 2 – 5 only allocate regulatory competence.
-/

namespace Law.Acts.Lei_112_2009.P007

open Law
open Law.Prazos (addMonths fimDoPrazo)

/-! ## Art. 2 — definitions -/

/-- Facts relevant to the victim definition. -/
structure VictimFacts where
  naturalPerson : Bool
  sufferedHarm : Bool            -- physical/psychic, emotional/moral harm or material loss
  directlyCausedByDV : Bool      -- directly caused by act/omission within the art. 152 CP crime
  age : Nat
  exposedToDVContext : Bool      -- maltreatment related to exposure to domestic-violence contexts

/-- Source: Lei 112/2009 [corpo] art. 2 a) (vigor 2021-08-17). «Vítima»: natural person harmed directly by the
domestic-violence crime, including children/youth under 18 maltreated through exposure to DV contexts. -/
def isVictim (f : VictimFacts) : Bool :=
  f.naturalPerson && ((f.sufferedHarm && f.directlyCausedByDV) || (f.age < 18 && f.exposedToDVContext))

/-- Source: Lei 112/2009 [corpo] art. 2 b) (vigor 2021-08-17). Especially vulnerable victim: a victim with special
fragility from (notably) very young or advanced age, health, or serious psychological/social consequences. -/
def isEspeciallyVulnerable (f : VictimFacts) (fragileByAge fragileByHealth seriousConsequences
    otherFragility : Bool) : Bool :=
  isVictim f && (fragileByAge || fragileByHealth || seriousConsequences || otherFragility)

/-- An exposed child is a victim even without direct harm. -/
theorem exposed_child_is_victim (f : VictimFacts) (h1 : f.naturalPerson = true) (h2 : f.age < 18)
    (h3 : f.exposedToDVContext = true) : isVictim f = true := by
  simp [isVictim, h1, h2, h3]

/-! ## Art. 9 — consent -/

/-- Consent facts for a support intervention. -/
structure ConsentFacts where
  age : Nat
  victimConsents : Bool          -- free and informed consent, not revoked (n.º 6)
  repAvailableNotOffender : Bool -- legal representative present and not the offender
  repConsents : Bool
  entityConsents : Bool          -- entity designated by law
  timelyGuardianImpossible : Bool -- circumstances prevent timely receipt of the guardian's declaration (n.º 4)
  lpcjpUrgency : Bool            -- urgency procedures of arts. 91 – 92 LPCJP (n.º 7)

/-- Source: Lei 112/2009 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Guardian consent: the legal representative's,
or, if absent or the offender, the designated entity's. -/
def guardianConsent (c : ConsentFacts) : Bool :=
  if c.repAvailableNotOffender then c.repConsents else c.entityConsents

/-- Source: Lei 112/2009 [corpo] art. 9 n.º 1-7 (vigor 1900-01-01). Whether a support intervention is
legitimated by consent: ≥ 16 own consent only; 12 – 15 guardian + own, or own alone when the guardian's cannot be
obtained in time; < 12 guardian (the child is only heard); consent revocable at any time; LPCJP urgency
procedures unaffected. -/
def interventionAllowed (c : ConsentFacts) : Bool :=
  c.lpcjpUrgency ||
  (if 16 ≤ c.age then c.victimConsents
   else if 12 ≤ c.age then c.victimConsents && (guardianConsent c || c.timelyGuardianImpossible)
   else guardianConsent c)

theorem adult_or_16_only_own_consent (c : ConsentFacts) (h : 16 ≤ c.age) (hu : c.lpcjpUrgency = false) :
    interventionAllowed c = c.victimConsents := by
  simp [interventionAllowed, h, hu]

/-- Cliff at 12: below, the child's refusal does not block; from 12 (to 15) it always does. -/
theorem consent_cliff_at_12 (c : ConsentFacts) (hu : c.lpcjpUrgency = false)
    (hg : guardianConsent c = true) (hr : c.victimConsents = false) :
    (c.age < 12 → interventionAllowed c = true) ∧
    (12 ≤ c.age → interventionAllowed c = false) := by
  constructor
  · intro h
    have h1 : ¬ 16 ≤ c.age := by omega
    have h2 : ¬ 12 ≤ c.age := by omega
    simp [interventionAllowed, hu, h1, h2, hg]
  · intro h
    by_cases h16 : 16 ≤ c.age
    · simp [interventionAllowed, hu, h16, hr]
    · simp [interventionAllowed, hu, h16, h, hr]

/-! ## Art. 20 — protection, teleassistance -/

/-- Source: Lei 112/2009 [corpo] art. 20 n.º 1 (vigor 2021-08-17). Adequate protection is owed (to the victim and,
where applicable, family) when the authorities find a serious threat of reprisals, of revictimisation, or strong
indications that privacy may be disturbed. -/
def protectionOwed (threatReprisals threatRevictimisation privacyRisk : Bool) : Bool :=
  threatReprisals || threatRevictimisation || privacyRisk

/-- Source: Lei 112/2009 [corpo] art. 20 n.º 3 (vigor 2021-08-17). Especially vulnerable victims are entitled, by
judicial decision, to protective testimony conditions. -/
def protectiveTestimony (especiallyVulnerable judicialDecision : Bool) : Bool :=
  especiallyVulnerable && judicialDecision

/-- Source: Lei 112/2009 [corpo] art. 20 n.º 4 (vigor 2021-08-17). The judge (or the MP during inquérito) must order
psychosocial support and teleassistance when indispensable to protect the victim and the victim consents. -/
def teleassistanceMustBeOrdered (indispensable victimConsents : Bool) : Bool :=
  indispensable && victimConsents

/-- Source: Lei 112/2009 [corpo] art. 20 n.º 4 (vigor 2021-08-17). The initial teleassistance period, in months,
may not exceed six. -/
def teleInitialValid (months : Nat) : Bool := months ≤ 6

/-- Source: Lei 112/2009 [corpo] art. 20 n.º 4 (vigor 2021-08-17). A prorogation requires that the protection
circumstances justify it. -/
def teleProrogationAllowed (justified : Bool) : Bool := justified

/-- Months after the start at which teleassistance is extinct absent a communication: initial term
plus two prorogations, of any lengths.

Source: Lei 112/2009 [corpo] art. 20 n.º 7 (vigor 2021-08-17). -/
def teleAutoExtinct (initial prorog1 prorog2 : Nat) : Nat := initial + prorog1 + prorog2

/-- The module's reading: each of the two prorogations is as long as the initial term.

Source: Lei 112/2009 [corpo] art. 20 n.º 7 (vigor 2021-08-17). -/
def teleAutoExtinctEqual (initial : Nat) : Nat := teleAutoExtinct initial initial initial

/-- The reasoned decision sent to the teleassistance body, with the day it was communicated. -/
inductive TeleDecisao
  | extincao (comunicada : Date)
  | prorrogacao (comunicada : Date)
  deriving DecidableEq, Repr

/-- Whether teleassistance that began on `start` is in force on the day `hoje`, not before `start`.
`decisoes` are the communications made, `[]` is silence; one dated after `hoje` does not exist yet.

Source: Lei 112/2009 [corpo] art. 20 n.º 7 (vigor 2021-08-17). -/
def teleInForce (start hoje : Date) (initial : Nat) (decisoes : List TeleDecisao) : Bool :=
  let fim := addMonths start (teleAutoExtinctEqual initial)
  let extinta := decisoes.any fun
    | .extincao d => decide (d ≤ hoje)
    | .prorrogacao _ => false
  let prorrogada := decisoes.any fun
    | .prorrogacao d => decide (d ≤ fim) && decide (d ≤ hoje)
    | .extincao _ => false
  !extinta && (decide (hoje ≤ fim) || prorrogada)

/-- Six months from 2 March 2026 and silence: the protection lasts until 2 September 2027. -/
example : [2, 3].map (fun d => teleInForce ⟨2026, 3, 2⟩ ⟨2027, 9, d⟩ 6 []) = [true, false] := by
  decide +kernel

/-- An extinction communicated on 2 July 2026 ends it that day, and it stays ended. -/
example : [⟨2026, 7, 1⟩, ⟨2026, 7, 2⟩, ⟨2028, 3, 2⟩].map (fun hoje =>
    teleInForce ⟨2026, 3, 2⟩ hoje 6 [.extincao ⟨2026, 7, 2⟩]) = [true, false, false] := by
  decide +kernel

/-- A prorogation communicated on 1 September 2026 keeps it two years after the start, until an
extinction; one communicated the day after the automatic extinction does not. -/
example : teleInForce ⟨2026, 3, 2⟩ ⟨2028, 3, 2⟩ 6 [.prorrogacao ⟨2026, 9, 1⟩] = true ∧
    teleInForce ⟨2026, 3, 2⟩ ⟨2028, 3, 2⟩ 6
      [.prorrogacao ⟨2026, 9, 1⟩, .extincao ⟨2028, 3, 2⟩] = false ∧
    teleInForce ⟨2026, 3, 2⟩ ⟨2027, 9, 4⟩ 6 [.prorrogacao ⟨2027, 9, 3⟩] = false := by
  decide +kernel

theorem tele_auto_extinct_le_18 (initial : Nat) (h : teleInitialValid initial = true) :
    teleAutoExtinctEqual initial ≤ 18 := by
  simp [teleInitialValid, teleAutoExtinctEqual, teleAutoExtinct] at *
  omega

/-- Source: Lei 112/2009 [corpo] art. 20 n.º 5 (vigor 2021-08-17). The address is hidden in notifications addressed
to the suspect/arguido when the victim so requests. -/
def addressHidden (victimRequested notificationToSuspect : Bool) : Bool :=
  victimRequested && notificationToSuspect

/-! ## Art. 29-A — 72-hour deadline -/

/-- Source: Lei 112/2009 [corpo] art. 29-A n.º 1 (vigor 2015-10-03). Maximum hours, from the MP's knowledge of the
complaint, for urgent evidence acts enabling protection and coercive measures. -/
def evidenceDeadlineHours : Nat := 72

/-- Source: Lei 112/2009 [corpo] art. 29-A n.º 1 (vigor 2015-10-03). The duty applies unless the MP avocates the
case; it is met when the acts are done within 72 hours of knowledge of the complaint. -/
def evidenceDeadlineMet (avocated : Bool) (hoursSinceKnowledge : Nat) : Bool :=
  avocated || decide (hoursSinceKnowledge ≤ evidenceDeadlineHours)

/-- Source: Lei 112/2009 [corpo] art. 29-A n.º 2 (vigor 2015-10-03). With the complaint the victim is always
referred to local support structures; a safety plan is drawn there unless the police already drew one. -/
def safetyPlanAtLocalStructure (policeDrewPlan : Bool) : Bool := !policeDrewPlan

/-! ## Art. 31 — urgent coercive measures -/

/-- The measures of art. 31 n.º 1. -/
inductive UrgentMeasure
  | weapons            -- a)
  | programme          -- b)
  | leaveResidence     -- c)
  | noContact          -- d)
  | restrictParental   -- e)
  deriving DecidableEq, Repr

/-- Source: Lei 112/2009 [corpo] art. 31 n.º 1 (vigor 2021-08-17). Maximum hours after constitution as arguido
for the judge to ponder these measures. -/
def ponderDeadlineHours : Nat := 48

/-- Pondering is timely within 48 clock hours of constitution as arguido; CC 279 d) would make them
two days (see the header).

Source: Lei 112/2009 [corpo] art. 31 n.º 1 (vigor 2021-08-17). -/
def ponderTimely (hoursSinceArguido : Nat) : Bool := decide (hoursSinceArguido ≤ ponderDeadlineHours)

/-- Source: Lei 112/2009 [corpo] art. 31 n.º 1-3 (vigor 2021-08-17). Whether a measure may be imposed: general CPP
requirements met; b) needs the arguido's prior consent; c) and d) stay relevant even if the victim left the
residence (so that fact never blocks them); all are cumulable with other CPP measures. -/
def measureAllowed (m : UrgentMeasure) (cppRequirementsMet arguidoConsents _victimLeftResidence : Bool) : Bool :=
  cppRequirementsMet && (m != .programme || arguidoConsents)

theorem programme_needs_consent (cpp left : Bool) :
    measureAllowed .programme cpp false left = false := by
  cases cpp <;> rfl

/-- Source: Lei 112/2009 [corpo] art. 31 n.º 4 (vigor 2021-08-17). Measures restricting contact between parents or
with their descendants are communicated immediately to the MP for urgent parental-responsibility proceedings. -/
def mustCommunicateToMP (restrictsParentChildContact : Bool) : Bool := restrictsParentChildContact

/-! ## Art. 34-B — suspended sentence -/

/-- A suspension decision. -/
structure Suspension where
  duties : Bool
  conductRules : Bool
  probation : Bool
  victimProtectionRules : Bool   -- e.g. keeping away from victim/residence/workplace, no contact

/-- Source: Lei 112/2009 [corpo] art. 34-B n.º 1-2 (vigor 2021-08-17). A suspension for art. 152 CP is always
subject to duties, conduct rules or probation, and always includes victim-protecting conduct rules (also for
minors in art. 152 n.º 2 CP cases). -/
def suspensionValid (s : Suspension) : Bool :=
  (s.duties || s.conductRules || s.probation) && s.victimProtectionRules

theorem suspension_needs_protection (s : Suspension) (h : s.victimProtectionRules = false) :
    suspensionValid s = false := by
  simp [suspensionValid, h]

/-! ## Art. 37-A — BDVMVD -/

/-- User origin. -/
inductive DbUser
  | sgmai | criminalPolice | publicProsecutor | other
  deriving DecidableEq, Repr

/-- Source: Lei 112/2009 [corpo] art. 37-A n.º 6 (vigor 2021-08-17). Access only for users of the SGMAI, the
criminal police bodies and the Ministério Público. -/
def dbAccess : DbUser → Bool
  | .other => false
  | _ => true

/-- Source: Lei 112/2009 [corpo] art. 37-A n.º 2 (vigor 2021-08-17). Only cases in which criminal proceedings for
violence against women/domestic violence were initiated are processed. -/
def caseInScope (criminalProceedingInitiated vawOrDV : Bool) : Bool := criminalProceedingInitiated && vawOrDV

/-- Source: Lei 112/2009 [corpo] art. 37-A n.º 10 (vigor 2021-08-17). Months between communications of data and
indicators to the CIG (quarterly). -/
def cigPeriodMonths : Nat := 3

/-- Source: Lei 112/2009 [corpo] art. 37-A n.º 10-11 (vigor 2021-08-17). Any disclosure to the CIG or third parties
must be without identification of personal data. -/
def disclosureLawful (containsPersonalData : Bool) : Bool := !containsPersonalData

/-! ## Art. 43-A — leave -/

/-- Worker categories relevant to arts. 43-A / 43-B. -/
inductive WorkerKind
  | employee          -- por conta de outrem
  | publicFunctions   -- em exercício de funções públicas
  | selfEmployed      -- trabalhador independente
  | statutoryBody     -- membro de órgão estatutário de pessoa coletiva
  | unprotected       -- not covered by social security / no bond
  deriving DecidableEq, Repr

/-- Source: Lei 112/2009 [corpo] art. 43-A n.º 1 (vigor 2020-11-27). Maximum leave, in consecutive days. -/
def leaveMaxDays : Nat := 10

/-- Source: Lei 112/2009 [corpo] art. 43-A n.º 1, 3 (vigor 2020-11-27). Entitlement to the family-restructuring
leave: employee or public-functions worker (any bond), with victim status, forced to leave the residence because of
the crime. -/
def leaveEntitled (k : WorkerKind) (hasStatus forcedToLeaveHome : Bool) : Bool :=
  (k == .employee || k == .publicFunctions) && hasStatus && forcedToLeaveHome

/-- Days granted for the one leave of a forced departure, asked for `requested` days (capped at 10);
the absences lose only remuneration.

Source: Lei 112/2009 [corpo] art. 43-A n.º 1-2 (vigor 2020-11-27). -/
def leaveDays (k : WorkerKind) (hasStatus forcedToLeaveHome : Bool) (requested : Nat) : Nat :=
  if leaveEntitled k hasStatus forcedToLeaveHome then min requested leaveMaxDays else 0

/-! ## Art. 43-B — subsidy -/

/-- Inputs for the subsidy. Amounts in cents. -/
structure SubsidyCase where
  kind : WorkerKind
  hasStatus : Bool
  forcedToLeaveHome : Bool
  applicationWithStatusDoc : Bool     -- n.º 3
  receivesImmediateSSBenefit : Bool   -- n.º 4
  netBasePrevMonth : Cents            -- a), c)
  relevantIncomeLastQuarterlyDecl : Cents  -- b)
  daysRequested : Nat

/-- Source: Lei 112/2009 [corpo] art. 43-B n.º 1 a)-d) (vigor 2020-11-27). The reference amount whose 1/30 is the
daily formula amount, by category. -/
def referenceAmount (ias : Cents) (c : SubsidyCase) : Cents :=
  match c.kind with
  | .employee | .publicFunctions | .statutoryBody => c.netBasePrevMonth
  | .selfEmployed => c.relevantIncomeLastQuarterlyDecl
  | .unprotected => ias

/-- Source: Lei 112/2009 [corpo] art. 43-B n.º 1-2 (vigor 2020-11-27). Daily subsidy ×30: the formula amount, never
below IAS (i.e. daily never below IAS/30). -/
def dailyTimes30 (ias : Cents) (c : SubsidyCase) : Cents := max (referenceAmount ias c) ias

/-- Source: Lei 112/2009 [corpo] art. 43-B n.º 1 a)-d) (vigor 2020-11-27). Paid days: for a) the leave period of
art. 43-A; for b), c), d) at most 10 days. -/
def subsidyDays (c : SubsidyCase) : Nat :=
  match c.kind with
  | .employee | .publicFunctions => leaveDays c.kind c.hasStatus c.forcedToLeaveHome c.daysRequested
  | _ => min c.daysRequested 10

/-- Source: Lei 112/2009 [corpo] art. 43-B n.º 1-4 (vigor 2020-11-27). Eligibility: victim status, application with
a copy of the status document, no cumulation with immediate social-security benefits. -/
def subsidyEligible (c : SubsidyCase) : Bool :=
  c.hasStatus && c.applicationWithStatusDoc && !c.receivesImmediateSSBenefit

/-- Source: Lei 112/2009 [corpo] art. 43-B n.º 1-4 (vigor 2020-11-27). Total subsidy ×30 (exact, in cents). -/
def subsidyTimes30 (ias : Cents) (c : SubsidyCase) : Cents :=
  if subsidyEligible c then dailyTimes30 ias c * (subsidyDays c : Int) else 0

theorem subsidyDays_le_10 (c : SubsidyCase) : subsidyDays c ≤ 10 := by
  unfold subsidyDays leaveDays leaveMaxDays
  cases c.kind <;> simp <;> first | omega | (split <;> omega)

/-- Total ≤ 10 days × max(reference, IAS). -/
theorem subsidy_bounded (ias : Cents) (c : SubsidyCase) (hi : 0 ≤ ias) :
    subsidyTimes30 ias c ≤ 10 * dailyTimes30 ias c := by
  have hd := subsidyDays_le_10 c
  have hpos : ias ≤ dailyTimes30 ias c := by unfold dailyTimes30; simp only [Cents] at *; omega
  unfold subsidyTimes30
  generalize dailyTimes30 ias c = d at *
  generalize subsidyDays c = n at *
  simp only [Cents] at *
  split
  · have h10 : ((n : Nat) : Int) ≤ 10 := by omega
    have h0 : (0 : Int) ≤ d := Int.le_trans hi hpos
    have := Int.mul_le_mul_of_nonneg_left h10 h0
    rw [Int.mul_comm 10 d]
    exact this
  · omega

theorem subsidy_mono_base (ias : Cents) (c : SubsidyCase) (b : Cents) (hb : c.netBasePrevMonth ≤ b) :
    subsidyTimes30 ias c ≤ subsidyTimes30 ias { c with netBasePrevMonth := b } := by
  have hdays : subsidyDays { c with netBasePrevMonth := b } = subsidyDays c := by
    unfold subsidyDays; rfl
  have helig : subsidyEligible { c with netBasePrevMonth := b } = subsidyEligible c := rfl
  have hdaily : dailyTimes30 ias c ≤ dailyTimes30 ias { c with netBasePrevMonth := b } := by
    unfold dailyTimes30 referenceAmount
    simp only [Cents] at *
    cases c.kind <;> simp <;> omega
  unfold subsidyTimes30
  rw [hdays, helig]
  split
  · exact Int.mul_le_mul_of_nonneg_right hdaily (Int.natCast_nonneg _)
  · exact Int.le_refl 0

/-- For category d) the floor of n.º 2 coincides with the formula: the daily amount is exactly IAS/30. -/
theorem subsidy_floor_dominates_d (ias : Cents) (c : SubsidyCase) (h : c.kind = .unprotected) :
    dailyTimes30 ias c = ias := by
  simp [dailyTimes30, referenceAmount, h]

/-- Finding that depends on the reading: if only art. 43-B n.º 1 a) requires leaving home, an
employee victim who stays gets no subsidy (no leave under art. 43-A), while a self-employed one gets
10 days. No defect if the condition applies to every alínea. -/
theorem subsidy_without_leaving_home_asymmetry (ias : Cents) (hi : 0 < ias) (base : Cents) :
    let emp : SubsidyCase := ⟨.employee, true, false, true, false, base, base, 10⟩
    let self : SubsidyCase := { emp with kind := .selfEmployed }
    subsidyTimes30 ias emp = 0 ∧ 0 < subsidyTimes30 ias self := by
  simp only [subsidyTimes30, subsidyEligible, subsidyDays, leaveDays, leaveEntitled, dailyTimes30,
    referenceAmount]
  simp only [Cents] at *
  simp
  omega

/-! ## Art. 68 — shelter -/

/-- Source: Lei 112/2009 [corpo] art. 68 n.º 1 (vigor 2015-10-03). Admission to a shelter: on indication of the
technical team of the national network, or, in emergency, also of the criminal police at the victim's request,
according to the risk assessment. -/
def shelterAdmission (teamIndication emergency policeIndication victimRequest riskAssessed : Bool) : Bool :=
  riskAssessed && (teamIndication || (emergency && policeIndication && victimRequest))

/-- Source: Lei 112/2009 [corpo] art. 68 n.º 3 (vigor 2015-10-03). Normal maximum shelter stay, in months. -/
def shelterMaxMonths : Nat := 6

/-- A stay from `entrada` to `saida` (today, while it lasts) is lawful within six months, or beyond
them when exceptionally authorised on a reasoned opinion of the team with an assessment report.

Source: Lei 112/2009 [corpo] art. 68 n.º 3-4 (vigor 2015-10-03). -/
def shelterStayLawful (entrada saida : Date)
    (exceptionalAuth reasonedOpinion assessmentReport : Bool) : Bool :=
  decide (saida ≤ addMonths entrada shelterMaxMonths) ||
    (exceptionalAuth && reasonedOpinion && assessmentReport)

/-- Entry on 2 March 2026: 2 September is within the six months; six months and twenty days are not,
unless authorised. -/
example : [2, 3, 22].map (fun d =>
      shelterStayLawful ⟨2026, 3, 2⟩ ⟨2026, 9, d⟩ false false false) = [true, false, false] ∧
    shelterStayLawful ⟨2026, 3, 2⟩ ⟨2026, 9, 22⟩ true true true = true := by
  decide +kernel

/-! ## Arts. 83 – 84 — regulation and entry into force -/

/-- Source: Lei 112/2009 [corpo] art. 84 (vigor 1900-01-01). Publication date (DR n.º 180/2009, 2009-09-16) and the
30-day vacatio legis. -/
def publication : Date := ⟨2009, 9, 16⟩

/-- Source: Lei 112/2009 [corpo] art. 84 (vigor 1900-01-01). The law enters into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Regulatory acts within 180 days, counted from entry into force (our reading); the end passes
from a Sunday or holiday.

Source: Lei 112/2009 [corpo] art. 83 n.º 1 (vigor 2021-08-17). -/
def regulationDeadline (trigger : Date := entryIntoForce) : Date := fimDoPrazo trigger 180

theorem entry_into_force_date : entryIntoForce = ⟨2009, 10, 16⟩ := by decide +kernel

theorem regulation_deadline_date : regulationDeadline = ⟨2010, 4, 14⟩ := by decide +kernel

end Law.Acts.Lei_112_2009.P007
