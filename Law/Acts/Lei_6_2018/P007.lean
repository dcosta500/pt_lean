import Law.Common

/-!
# Lei 6/2018 (Estatuto do mediador de recuperação de empresas), batch 007

Articles formalized: 3 (habilitação), 4 (incompatibilidades e impedimentos), 9 (inscrição: prazo de
decisão e caducidade), 10 (suspensão), 13 (deveres: aceitação, recusa em 5 dias, seguro), 14 (nomeação
sequencial), 16 (voluntariedade), 21 (atos vedados), 25 (molduras das coimas), 26 (negligência e
tentativa), 27 (sanções acessórias, máx. 5 anos), 28 (repartição do produto das coimas 60/40).
Triaged: art. 5 (idoneidade, wholly a judgment of the IAPMEI; n.º 6 says even a final conviction has no
necessary effect).

Modelling choices and readings:
* Judgment calls ("experiência adequada" beyond the 10-year floor, "idóneas", "tempo e meios necessários",
  "não é adequada à salvaguarda dos interesses") are `Bool` inputs.
* Day periods (art. 9 n.º 1, art. 13 n.º 3, art. 14 n.º 3) are counted as abstract days; the counting rule
  (CPA or civil) is not stated in these articles and is not modelled. Year periods use the same calendar
  day `n` years later (29 February not adjusted).
* Money in cents; the coima frames of art. 25 are halved for negligence (art. 26 n.º 2). The "especial
  atenuação" of the attempt (art. 26 n.º 3) is a parameter: its rule lies outside this act's text read here.
* Art. 4 n.º 2 is ambiguous on whether "nos três anos anteriores à nomeação" also limits the second limb
  (having been administrador de insolvência / judicial provisório). Both readings are encoded;
  `art4_2_readings_differ` gives the exact case where they part.

Notes (not findings):
* Art. 3 n.º 3 (administradores judiciais and ROC) does not repeat alíneas a), c), d) of n.º 1; the route
  waives the degree and the 10 years (`art3_n3_waives_degree_and_experience`), while incompatibility and
  idoneidade still bind through arts. 4, 5 and 25 n.º 1.
* Art. 14 n.º 5 (a mediator who refuses is not renominated until the order returns to him) adds nothing to
  the pure rotation of n.º 4: under rotation nobody is renominated earlier anyway
  (`art14_rotation_same_mediator_iff_full_cycle`). It only bites alongside the n.º 6/7 departures.
* Art. 16 n.º 2 covers the time "até ao início da negociação" and n.º 3 the time "após a assinatura do
  protocolo de negociação" (RERE). Negotiations already begun without a protocol (RERE is optional, Lei 8/2018
  [decreto] art. 6 n.º 1 "podem sujeitá-las ao RERE") fall in neither: `art16_gap_after_start_without_protocol`.
  N.º 1 ("intervenção … facultativa") arguably fills the gap, so this is recorded as a note, not a finding.
* Art. 27 n.º 1 says "Cumulativamente com as coimas previstas no artigo anterior" (art. 26), but the coimas are
  in art. 25; art. 26 only adjusts them. The slip changes no rule.
* Art. 27 n.º 2 caps "cancelamento da inscrição" at 5 years, the same span as the inscription itself (art. 9 n.º 4).

Left out: art. 4 n.º 1 (refers to the general rules for members of corporate bodies), art. 9 n.º 5 and
art. 13 n.os 5–7 (refer to art. 7, a decree-law on fees and IAPMEI-defined training/information), art. 26 n.os 4–7
(open-textured graduation factors).
-/

namespace Law.Acts.Lei_6_2018.P007

open Law

/-! ## Art. 3 — Habilitação -/

/-- Source: Lei 6/2018 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Minimum years of experience in administration/direction/management, audit or credit restructuring. -/
def minExperienceYears : Nat := 10

/-- Facts about a candidate relevant to art. 3. -/
structure Candidate where
  hasDegree : Bool                 -- licenciatura
  qualifyingExperienceYears : Nat  -- years in the functions listed in n.º 2
  otherwiseAdequate : Bool         -- judgment on "adequada" beyond the floor
  trainingPassed : Bool            -- formação com aproveitamento, entidade certificada pela DGPJ
  incompatible : Bool
  idoneo : Bool
  isAdminJudicialOrROC : Bool
  registeredWithIAPMEI : Bool      -- inscrição no IAPMEI para o efeito (n.º 3)

/-- Source: Lei 6/2018 [corpo] art. 3 n.º 1 a)-d) e n.º 2 (vigor 1900-01-01). General route: degree, ≥10 years' adequate experience, training, no incompatibility, idoneidade. -/
def eligibleGeneral (c : Candidate) : Bool :=
  c.hasDegree && decide (minExperienceYears ≤ c.qualifyingExperienceYears) && c.otherwiseAdequate
    && c.trainingPassed && !c.incompatible && c.idoneo

/-- Source: Lei 6/2018 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Administradores judiciais and ROC registered with the IAPMEI who pass the training. -/
def eligibleProfessional (c : Candidate) : Bool :=
  c.isAdminJudicialOrROC && c.registeredWithIAPMEI && c.trainingPassed

/-- Source: Lei 6/2018 [corpo] art. 3 n.º 1 e n.º 3 (vigor 1900-01-01). Eligibility to be a mediator: either route. -/
def eligible (c : Candidate) : Bool := eligibleGeneral c || eligibleProfessional c

/-- Training is required on both routes. -/
theorem eligible_requires_training (c : Candidate) : eligible c = true → c.trainingPassed = true := by
  cases c; simp [eligible, eligibleGeneral, eligibleProfessional]
  intro h; rcases h with h | h <;> simp_all

/-- On the general route, 9 years never suffice whatever else holds. -/
theorem general_needs_ten_years (c : Candidate) (h : c.qualifyingExperienceYears < 10) :
    eligibleGeneral c = false := by
  simp [eligibleGeneral, minExperienceYears]; intros; omega

/-- The n.º 3 route waives the degree and the experience: an administrador judicial without a degree and
with no qualifying years is eligible. -/
theorem art3_n3_waives_degree_and_experience :
    ∃ c : Candidate, c.hasDegree = false ∧ c.qualifyingExperienceYears = 0 ∧
      eligibleGeneral c = false ∧ eligible c = true :=
  ⟨⟨false, 0, false, true, false, true, true, true⟩, rfl, rfl, by decide, by decide⟩

/-! ## Art. 4 — Incompatibilidades e impedimentos -/

/-- Source: Lei 6/2018 [corpo] art. 4 n.º 2 e n.º 4 (vigor 1900-01-01). Look-back and cooling-off span, in years. -/
def coolingYears : Nat := 3

/-- `n` years after `d`, same calendar day. -/
def addYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-- Past ties of a mediator with the company. `lastOrganFunction` is the last day in a corporate body. -/
structure PastTies where
  lastOrganFunction : Option Date
  wasInsolvencyOrInterimAdmin : Bool
  lastAdminFunction : Option Date

/-- True if `ev` lies within the `coolingYears` years before `nom`. -/
def withinLookback (ev : Option Date) (nom : Date) : Bool :=
  match ev with
  | none => false
  | some e => decide (nom < addYears e coolingYears)

/-- Source: Lei 6/2018 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Reading A: the 3-year window limits only the corporate-body limb; having been administrador de insolvência/judicial provisório bars without time limit. -/
def impededN2ReadingA (t : PastTies) (nom : Date) : Bool :=
  withinLookback t.lastOrganFunction nom || t.wasInsolvencyOrInterimAdmin

/-- Source: Lei 6/2018 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Reading B: the 3-year window limits both limbs. -/
def impededN2ReadingB (t : PastTies) (nom : Date) : Bool :=
  withinLookback t.lastOrganFunction nom ||
    (t.wasInsolvencyOrInterimAdmin && withinLookback t.lastAdminFunction nom)

/-- Reading B never bars more than reading A. -/
theorem art4_2_readingB_le_A (t : PastTies) (nom : Date) :
    impededN2ReadingB t nom = true → impededN2ReadingA t nom = true := by
  simp [impededN2ReadingA, impededN2ReadingB]; intro h; rcases h with h | h <;> simp_all

/-- The readings differ exactly for an insolvency administrator whose functions ended more than 3 years before. -/
theorem art4_2_readings_differ :
    let t : PastTies := ⟨none, true, some ⟨2015, 1, 1⟩⟩
    impededN2ReadingA t ⟨2020, 1, 1⟩ = true ∧ impededN2ReadingB t ⟨2020, 1, 1⟩ = false := by
  decide

/-- Who owns the company (art. 4 n.º 3). Kinship degree counts in direct or collateral line, blood or affinity. -/
inductive Owner where
  | mediator
  | spouse
  | relative (degree : Nat)
  | entityQualifiedHolding (holderDegree : Option Nat)  -- `none` = mediator/spouse holds; `some k` = relative of degree k
  | unrelated

/-- Source: Lei 6/2018 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Ownership impediment: mediator, spouse, relatives/affines up to the 2nd degree, or a legal person in which they hold qualified participations. -/
def impededN3 : Owner → Bool
  | .mediator => true
  | .spouse => true
  | .relative k => decide (k ≤ 2)
  | .entityQualifiedHolding none => true
  | .entityQualifiedHolding (some k) => decide (k ≤ 2)
  | .unrelated => false

/-- Source: Lei 6/2018 [corpo] art. 4 n.º 2 e n.º 3 (vigor 1900-01-01). The mediator cannot be nominated (reading A of n.º 2). -/
def cannotBeNominated (t : PastTies) (o : Owner) (nom : Date) : Bool :=
  impededN2ReadingA t nom || impededN3 o

/-- Post-mediation activities restricted by art. 4 n.º 4. -/
inductive PostRole where
  | organMemberOrManager   -- a)
  | employeeOrContractor   -- b)
  | perOrInsolvencyAdmin   -- c)

/-- Source: Lei 6/2018 [corpo] art. 4 n.º 4 a)-c) (vigor 1900-01-01). Until 3 years after cessation, the mediator may not take any listed role in a company he assisted, personally or through another. -/
def postRoleForbidden (_r : PostRole) (cessation t : Date) (companyWasAssisted : Bool) : Bool :=
  companyWasAssisted && decide (t < addYears cessation coolingYears)

/-- Source: Lei 6/2018 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Same mediator for companies in domínio/grupo, unless IAPMEI deems it inadequate or an incompatibility/impediment/suspicion results. -/
def sameMediatorForGroupAllowed (iapmeiDeemsInadequate conflictArises : Bool) : Bool :=
  !iapmeiDeemsInadequate && !conflictArises

/-! ## Art. 9 — Inscrição -/

/-- Source: Lei 6/2018 [corpo] art. 9 n.º 1 (vigor 1900-01-01). IAPMEI decides within 30 days of submission. -/
def decisionDays : Nat := 30

/-- Source: Lei 6/2018 [corpo] art. 9 n.º 1 e n.º 2 (vigor 1900-01-01). Last day for the decision, counting from submission day `s`, extended by days of suspension (information requests or regularisation). -/
def decisionDeadline (s suspendedDays : Nat) : Nat := s + decisionDays + suspendedDays

/-- Source: Lei 6/2018 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Inscription must be renewed at the end of 5 years, or it lapses. -/
def inscriptionYears : Nat := 5

/-- Source: Lei 6/2018 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Whether an inscription made (or last renewed) on `ins` is still valid on `t`. -/
def inscriptionValid (ins t : Date) : Bool := decide (t < addYears ins inscriptionYears)

/-- Source: Lei 6/2018 [corpo] art. 9 n.º 3 (vigor 1900-01-01). No limit on the number of official lists (one per Centro de Apoio Empresarial) a candidate may join. -/
def mayJoinLists (_k : Nat) : Bool := true

/-! ## Art. 10 — Suspensão -/

/-- Source: Lei 6/2018 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Maximum suspension, in months (2 years). -/
def maxSuspensionMonths : Nat := 24

/-- Source: Lei 6/2018 [corpo] art. 10 n.º 1 (vigor 1900-01-01). A requested suspension is admissible only up to 2 years. -/
def suspensionAdmissible (months : Nat) : Bool := decide (months ≤ maxSuspensionMonths)

/-! ## Art. 13 — Deveres -/

/-- Source: Lei 6/2018 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Mediators should accept a nomination only if they have the time and means. -/
def shouldAccept (hasTime hasMeans : Bool) : Bool := hasTime && hasMeans

/-- Grounds for refusing a nomination listed in art. 13 n.º 3. -/
inductive RefusalGround where
  | noTimeOtherMediations
  | noMeans
  | impedimentOrIncompatibility
  | other

/-- Source: Lei 6/2018 [corpo] art. 13 n.º 3 (vigor 1900-01-01). The grounds that the act recognises (also used by art. 9 n.º 5 and art. 14 n.º 5). -/
def recognisedGround : RefusalGround → Bool
  | .other => false
  | _ => true

/-- Source: Lei 6/2018 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Refusal must be communicated to the IAPMEI within 5 days. -/
def refusalNoticeDays : Nat := 5

/-- Source: Lei 6/2018 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Duty met when the refusal notice is sent within 5 days of the nomination. -/
def refusalNoticeTimely (nominationDay noticeDay : Nat) : Bool :=
  decide (noticeDay ≤ nominationDay + refusalNoticeDays)

/-- Source: Lei 6/2018 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Civil-liability insurance is required unless the risk is covered by an equivalent instrument in the home Member State. -/
def insuranceDutyMet (hasInsurance coveredInHomeState : Bool) : Bool :=
  hasInsurance || coveredInHomeState

/-! ## Art. 14 — Nomeação -/

/-- Source: Lei 6/2018 [corpo] art. 14 n.º 3 (vigor 1900-01-01). IAPMEI nominates within 5 days of receiving the request. -/
def nominationDays : Nat := 5

/-- Source: Lei 6/2018 [corpo] art. 14 n.º 1 e n.º 2 (vigor 1900-01-01). Admissible request: mediator on the official lists; request with IES of the last 3 years. -/
def requestAdmissible (onOfficialList : Bool) (iesYearsAttached : Nat) : Bool :=
  onOfficialList && decide (3 ≤ iesYearsAttached)

/-- Source: Lei 6/2018 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Position on the list (of length `n`) of the `k`-th nomination after starting at `start`: sequential, wrapping to the first. -/
def rotationNominee (n start k : Nat) : Nat := (start + k) % n

/-- Under pure rotation the same mediator is nominated twice only after a full cycle; hence art. 14 n.º 5
(no renomination before the order returns) is already implied by n.º 4. -/
theorem art14_rotation_same_mediator_iff_full_cycle (n start j k : Nat) (hjk : j < k) (hk : k - j < n) :
    rotationNominee n start j ≠ rotationNominee n start k := by
  unfold rotationNominee
  intro h
  have h1 : (start + k) % n = (start + j) % n := h.symm
  have h2 := Nat.sub_mod_eq_zero_of_mod_eq h1
  have h3 : start + k - (start + j) = k - j := by omega
  rw [h3] at h2
  have := Nat.le_of_dvd (by omega) (Nat.dvd_of_mod_eq_zero h2)
  omega

/-- Source: Lei 6/2018 [corpo] art. 14 n.º 6 (vigor 1900-01-01). Departure from strict order is allowed for a large company, a group request, many creditors or special complexity, subject to art. 4 n.º 5. -/
def specialDesignationAllowed (large groupRequest manyCreditors complex groupRuleOk : Bool) : Bool :=
  (large || groupRequest || manyCreditors || complex) && groupRuleOk

/-- Source: Lei 6/2018 [corpo] art. 14 n.º 7 (vigor 1900-01-01). After a special designation the regular order resumes from the previous position, skipping the specially designated mediator(s). Returns the next position on a list of `n` (searching one full cycle). -/
def nextRegular (n p : Nat) (skipped : List Nat) : Option Nat :=
  ((List.range n).map (fun i => (p + i) % n)).find? (fun q => !skipped.contains q)

example : nextRegular 5 2 [2] = some 3 := by decide
example : nextRegular 5 2 [4] = some 2 := by decide

/-! ## Art. 16 — Voluntariedade -/

/-- Stage of the mediation. -/
inductive Stage where
  | beforeNegotiation
  | negotiatingNoProtocol
  | afterProtocol

/-- What it takes to end the mediator's intervention. -/
inductive CessationRule where
  | debtorUnilateral
  | creditorMajority
  | unregulated

/-- Source: Lei 6/2018 [corpo] art. 16 n.º 2 e n.º 3 (vigor 1900-01-01). Cessation: unilateral by the debtor until negotiation starts; after the RERE protocol, consent of protocol creditors holding a majority of the credits. -/
def cessationRule : Stage → CessationRule
  | .beforeNegotiation => .debtorUnilateral
  | .negotiatingNoProtocol => .unregulated
  | .afterProtocol => .creditorMajority

/-- Source: Lei 6/2018 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Majority of the credits represented in the protocol (strict majority). -/
def creditorMajorityConsent (consenting total : Cents) : Bool := decide (total < 2 * consenting)

/-- Source: Lei 6/2018 [corpo] art. 16 n.º 2 e n.º 3 (vigor 1900-01-01). Whether the intervention can be ended. -/
def mayCease (s : Stage) (debtorRequests : Bool) (consenting total : Cents) : Bool :=
  match cessationRule s with
  | .debtorUnilateral => debtorRequests
  | .creditorMajority => creditorMajorityConsent consenting total
  | .unregulated => debtorRequests  -- filled by n.º 1 "facultativa" (reading)

/-- Neither n.º 2 nor n.º 3 governs negotiations begun without a RERE protocol. -/
theorem art16_gap_after_start_without_protocol :
    cessationRule .negotiatingNoProtocol = .unregulated := rfl

/-- Exactly half of the credits is not a majority. -/
theorem art16_half_not_enough (x : Cents) : creditorMajorityConsent x (2 * x) = false := by
  simp [creditorMajorityConsent]

/-! ## Art. 21 — Atos vedados -/

/-- Forbidden acts. -/
inductive VedadoAct where
  | intermediation  -- a)
  | advisory        -- b)

/-- Source: Lei 6/2018 [corpo] art. 21 a) e b) (vigor 1900-01-01). Intermediation or advisory for the debtor, its creditors or related entities is barred during functions and for 3 years after cessation. -/
def actForbidden (_a : VedadoAct) (relatedParty : Bool) (cessation : Option Date) (t : Date) : Bool :=
  relatedParty && match cessation with
    | none => true
    | some c => decide (t < addYears c 3)

/-- Art. 21 and art. 4 n.º 4 use the same 3-year horizon after cessation. -/
theorem art21_matches_art4_n4 (c t : Date) (a : VedadoAct) (r : PostRole) :
    actForbidden a true (some c) t = postRoleForbidden r c t true := by
  simp [actForbidden, postRoleForbidden, coolingYears]

/-! ## Arts. 25–26 — Coimas -/

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Kinds of offence in art. 25. -/
inductive Offence where
  | breachArt4or5OrDuringSuspension  -- n.º 1
  | breachArt13n1or6                 -- n.º 2
  | informationDuty                  -- n.º 3
  | otherDuty                        -- n.º 4

/-- Source: Lei 6/2018 [corpo] art. 25 n.º 1 a n.º 4 (vigor 1900-01-01). Coima frames for each kind of offence (intentional). -/
def frame : Offence → Frame
  | .breachArt4or5OrDuringSuspension => ⟨250000, 10000000⟩
  | .breachArt13n1or6 => ⟨500000, 20000000⟩
  | .informationDuty => ⟨100000, 2500000⟩
  | .otherDuty => ⟨100000, 1000000⟩

/-- Source: Lei 6/2018 [corpo] art. 26 n.º 1 e n.º 2 (vigor 1900-01-01). Negligence is punishable with both limits halved. -/
def appliedFrame (o : Offence) (negligent : Bool) : Frame :=
  let f := frame o
  if negligent then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- Source: Lei 6/2018 [corpo] art. 26 n.º 3 (vigor 1900-01-01). Attempt: the frame of the completed offence, specially mitigated by `attenuate` (rule outside this act). -/
def attemptFrame (attenuate : Frame → Frame) (o : Offence) (negligent : Bool) : Frame :=
  attenuate (appliedFrame o negligent)

/-- Source: Lei 6/2018 [corpo] art. 25 e art. 26 n.º 2 (vigor 1900-01-01). A concrete coima is lawful iff within the applicable frame. -/
def coimaLawful (o : Offence) (negligent : Bool) (x : Cents) : Bool :=
  let f := appliedFrame o negligent
  decide (f.lo ≤ x ∧ x ≤ f.hi)

/-- Every frame is well formed, also after halving for negligence. -/
theorem frames_wellformed (o : Offence) (n : Bool) :
    (appliedFrame o n).lo ≤ (appliedFrame o n).hi := by
  cases o <;> cases n <;> decide

/-- A negligent breach of art. 13 n.º 1/6 has exactly the frame of an intentional breach of art. 4/5. -/
theorem negligent_independence_eq_intentional_incompat :
    appliedFrame .breachArt13n1or6 true = appliedFrame .breachArt4or5OrDuringSuspension false := by decide

/-- Information-duty breaches are capped higher than other duties (n.º 3 vs n.º 4), with the same floor. -/
theorem info_duty_above_other :
    (frame .informationDuty).lo = (frame .otherDuty).lo ∧
      (frame .otherDuty).hi < (frame .informationDuty).hi := by decide

/-! ## Art. 27 — Sanções acessórias -/

/-- Accessory sanctions. -/
inductive Accessory where
  | forfeiture        -- a)
  | interdiction      -- b)
  | cancellation      -- c)

/-- Source: Lei 6/2018 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Maximum duration of interdiction/cancellation, in years, counted from the final decision. -/
def maxAccessoryYears : Nat := 5

/-- Source: Lei 6/2018 [corpo] art. 27 n.º 1 e n.º 2 (vigor 1900-01-01). An accessory sanction of the given duration (years) is lawful; b) and c) are capped at 5 years. -/
def accessoryLawful : Accessory → Nat → Bool
  | .forfeiture, _ => true
  | .interdiction, y => decide (y ≤ maxAccessoryYears)
  | .cancellation, y => decide (y ≤ maxAccessoryYears)

/-! ## Art. 28 — Produto das coimas -/

/-- Source: Lei 6/2018 [corpo] art. 28 a) (vigor 1900-01-01). State share: 60 % (milli-percent). -/
def stateShare : Rate := 60000

/-- Source: Lei 6/2018 [corpo] art. 28 b) (vigor 1900-01-01). IAPMEI share: 40 % (milli-percent). -/
def iapmeiShare : Rate := 40000

/-- The shares exhaust the proceeds exactly (in 10⁻⁵ cent units). -/
theorem art28_shares_exhaust (x : Cents) :
    scaled x stateShare + scaled x iapmeiShare = scaled x 100000 := by
  simp only [scaled, stateShare, iapmeiShare]; omega

end Law.Acts.Lei_6_2018.P007
