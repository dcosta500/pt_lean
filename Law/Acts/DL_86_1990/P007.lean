import Law.Common

/-!
# DL 86/1990 (natural mineral waters), articles 5, 14, 15, 16, 26, 35, 36, 37, 38, 41, 50, 51, 53, 54, 55

## Articles formalized
* 5: caução provisória, then publication; complaints within 30 days; submission to the Minister within 90 days of
  the end of that period.
* 14: rescission by the State: the inquiry must contain notification with a defence period of at least 30 days,
  and the written defence when filed in time.
* 15: rescission by the holder: silence of the Direcção-Geral for 60 days after the declaration is tacit acceptance.
* 16: concession after prospecting: the request file (n.º 2, including the 12 monthly analyses of e)),
  complaints within 30 days, submission within 120 days, grant condition of n.º 6.
* 26: exploitation plan: works need an approved plan; revisions (only) are tacitly approved after 60 days.
* 35: rescission of the concession: the grounds of n.º 2 (non-exhaustive), the inquiry requirements of n.º 3, and
  the fate of works and immovables (n.ºs 4-7: two-year affectation, resumption, 60-day notice, expropriation).
* 36: resgate: grounds, and the indemnity (real value + five years of the three-year average net profit + interest).
* 37: occupation of private land: 10-day interpellation, court supply of consent, default rent (+20 %), caução
  capped by the rent, provisional rent and caução after 30 days, occupation from deposit.
* 38 and 41: land of public-law legal persons: 30-day decision, route to court, tacit gratuitous authorization.
* 50: coima frames (escudos) and the cap of 500000$00 for natural persons (n.º 7).
* 51: 60 % / 40 % split of the coima proceeds.
* 53, 54, 55: caução provisória (forfeiture, deemed refusal after more than 60 days' stall, restitution), caução
  definitiva (replenish within 30 days), caução eventual (60 days); linked to the ground of 35 n.º 2 b).

## Modelling choices and readings
* Days are day numbers (`Nat`), added continuously; the statute does not name a counting regime. The two-year period
  of 35 n.ºs 4-5 uses `Date` (same day and month, two years later).
* Judgment facts (whether the rescission ground is proven, "condições exigíveis", "prazo razoável", fault for the
  stall, whether a rent is "excessiva") are `Bool` inputs.
* Money in 36-37 is in `Cents`; coimas of 50 are in escudos (`Nat`). Where the statute gives no rounding (36 average,
  37 +20 %, 36 interest), integer division rounds down; this is a modelling choice.
* 36 n.º 5 b) gives only the rate (Banco de Portugal discount rate, a parameter); the base (n.º 4 amount plus n.º 5 a))
  and simple interest on a 365-day year are modelling choices.
* 36 n.º 5 a): with a negative three-year average the literal "quantia equivalente aos lucros" is negative;
  `resgateLostProfits` follows the literal text, `resgateLostProfitsFloor` floors at zero;
  `lost_profit_readings_differ` shows they differ exactly when the sum of the three years is negative.
* 50 n.º 7 is read as capping only the maximum; the minima of n.ºs 1-5 are untouched.

## Findings
* `individual_frame_n1_empty`, `individual_frames_other_nonempty`: depends on the reading. Art. 50
  n.º 1 sets a «coima de 1000000$00 a 6000000$00», and n.º 7 says that «O limite máximo das
  coimas a aplicar a pessoas singulares, nos termos do presente artigo, é de 500000$00».
  - n.º 7 lowers only the maximum, and the minimum of n.º 1 also binds natural persons: their frame
    is empty, because the minimum is above the maximum. The other frames stay non-empty;
  - the minimum of n.º 1 is only for legal persons, and natural persons have the general minimum of
    DL 433/1982 art. 17 n.º 1 («Se o contrário não resultar de lei»), up to 500000$00. No defect. No
    theorem encodes this reading.

  Lei 54/2015 is not in the DB, so whether it affected this regime was not checked.

## Notes
* 35 n.º 2 cites "Decreto-Lei 90/90, de 15 de Março" while n.º 1 says "de 16 de Março": drafting slip, no effect.
* 41 makes silence by a public-law entity (38) a gratuitous authorization, so silence is never worse for the holder
  than an express consent with a rent (`tacit_authorization_free`). Deliberate rule, not a finding.
* 26 n.º 5 covers only revisions: an initial plan is never tacitly approved (`initial_plan_never_tacit`).

## Left out
The content lists of 16 n.º 1 and 26 n.º 2 (no decidable condition beyond presence), 16 n.º 2 k) (open), the
competence rules of 14 n.º 1, 36 n.º 2, 51 n.ºs 1-2, and the means of providing cauções (53 n.º 1, 54 n.º 1).
-/

namespace Law.Acts.DL_86_1990.P007

open Law

/-! ## Article 5 -/

/-- Source: DL 86/1990 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Publication of the notices may happen only once the
caução provisória has been provided (and the art. 4 n.º 2 rejection has not been proposed). -/
def mayPublishNotices (rejectionProposed cautionProvided : Bool) : Bool := !rejectionProposed && cautionProvided

/-- Source: DL 86/1990 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Last day for complaints: 30 days after publication. -/
def art5ComplaintDeadline (publicationDay : Nat) : Nat := publicationDay + 30

/-- Source: DL 86/1990 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Last day for the Direcção-Geral to submit the request
with its opinion to the Minister: 90 days after the end of the complaint period of n.º 1. -/
def art5SubmissionDeadline (publicationDay : Nat) : Nat := art5ComplaintDeadline publicationDay + 90

/-- Source: DL 86/1990 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Clarifications may be requested only after the
complaint period has ended. -/
def mayRequestClarification (publicationDay today : Nat) : Bool := art5ComplaintDeadline publicationDay < today

theorem art5_total_120 (p : Nat) : art5SubmissionDeadline p = p + 120 := by
  unfold art5SubmissionDeadline art5ComplaintDeadline; omega

/-! ## Article 14 -/

/-- Source: DL 86/1990 [corpo] art. 14 n.º 2 (vigor 1900-01-01). The inquiry supports the rescission proposal only if
the holder was notified of the obligations breached with a defence period of not less than 30 days, and the written
defence, if filed within that period, is included. -/
def art14InquiryValid (notified obligationsIndicated : Bool) (defencePeriod : Nat)
    (defenceFiledDay : Option Nat) (notifiedDay : Nat) (defenceIncluded : Bool) : Bool :=
  notified && obligationsIndicated && decide (30 ≤ defencePeriod) &&
  (match defenceFiledDay with
   | some d => if d ≤ notifiedDay + defencePeriod then defenceIncluded else true
   | none => true)

theorem art14_short_period_invalid (n o : Bool) (p : Nat) (f : Option Nat) (nd : Nat) (i : Bool)
    (h : p < 30) : art14InquiryValid n o p f nd i = false := by
  have : decide (30 ≤ p) = false := by simp; omega
  simp [art14InquiryValid, this]

/-! ## Article 15 -/

/-- Source: DL 86/1990 [corpo] art. 15 n.ºs 3-4 (vigor 1900-01-01). The proof offered with the rescission declaration
counts as accepted unless the Direcção-Geral communicated, within 60 days of the declaration, that it is not proven.
-/
def art15ProofAccepted (declarationDay : Nat) (rejectionCommunicatedDay : Option Nat) : Bool :=
  match rejectionCommunicatedDay with
  | some c => decide (declarationDay + 60 < c)
  | none => true

theorem art15_late_rejection_ineffective (d c : Nat) (h : d + 60 < c) :
    art15ProofAccepted d (some c) = true := by simp [art15ProofAccepted, h]

/-! ## Article 16 -/

/-- Documents of art. 16 n.º 2 a)-j) (k is open-ended). -/
structure Art16File where
  constitutiveAct : Bool
  technicalDirectorTerm : Bool
  topographicPlan : Bool
  hydrogeologicalStudy : Bool
  analysisMonths : List Nat   -- month indices of the physico-chemical/bacteriological analyses
  fullChemicalAnalysis : Bool
  radioactivityStudy : Bool
  art3n4Opinion : Bool
  catchmentProject : Bool
  economicMemo : Bool

/-- Consecutive monthly spacing of sample months. -/
def monthlySpaced : List Nat → Bool
  | a :: b :: t => b == a + 1 && monthlySpaced (b :: t)
  | _ => true

/-- Source: DL 86/1990 [corpo] art. 16 n.º 2 e) (vigor 1900-01-01). Twelve analyses from samples taken at regular
one-month intervals. -/
def analysesOk (ms : List Nat) : Bool := ms.length == 12 && monthlySpaced ms

/-- Source: DL 86/1990 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The request file carries every document of a)-j). -/
def art16FileComplete (f : Art16File) : Bool :=
  f.constitutiveAct && f.technicalDirectorTerm && f.topographicPlan && f.hydrogeologicalStudy &&
  analysesOk f.analysisMonths && f.fullChemicalAnalysis && f.radioactivityStudy && f.art3n4Opinion &&
  f.catchmentProject && f.economicMemo

/-- Source: DL 86/1990 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Last day for complaints: 30 days after the notice. -/
def art16ComplaintDeadline (noticeDay : Nat) : Nat := noticeDay + 30

/-- Source: DL 86/1990 [corpo] art. 16 n.º 5 (vigor 1900-01-01). Last day to submit to the Minister: at most 120 days
after the end of the complaint period of n.º 3. -/
def art16SubmissionDeadline (noticeDay : Nat) : Nat := art16ComplaintDeadline noticeDay + 120

/-- Source: DL 86/1990 [corpo] art. 16 n.º 6 (vigor 1900-01-01). The Minister grants the concession (by
administrative contract) when the resource is recognised as natural mineral water and all required conditions are
met. -/
def art16Grant (recognisedMineralWater conditionsMet : Bool) : Bool := recognisedMineralWater && conditionsMet

/-- Twelve consecutive monthly samples starting at any month satisfy n.º 2 e). -/
theorem analyses_span (m : Nat) :
    analysesOk ((List.range 12).map (· + m)) = true := by
  simp [analysesOk, List.range, List.range.loop, monthlySpaced]; omega

theorem art16_total_150 (n : Nat) : art16SubmissionDeadline n = n + 150 := by
  unfold art16SubmissionDeadline art16ComplaintDeadline; omega

/-! ## Article 26 -/

inductive PlanKind | initial | revision deriving DecidableEq, Repr

/-- Source: DL 86/1990 [corpo] art. 26 n.ºs 1, 3, 5 (vigor 1900-01-01). A plan (initial or revision) is approved if
expressly approved; a revision is also tacitly approved when the Direcção-Geral has not pronounced within 60 days of
submission. -/
def planApproved (k : PlanKind) (expresslyApproved : Bool) (submittedDay : Nat)
    (pronouncedDay : Option Nat) (today : Nat) : Bool :=
  expresslyApproved ||
  (k == .revision && decide (submittedDay + 60 < today) &&
    (match pronouncedDay with | some p => decide (submittedDay + 60 < p) | none => true))

/-- Source: DL 86/1990 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Exploitation works are lawful only under an
approved plan. -/
def worksLawful (approvedPlan : Bool) : Bool := approvedPlan

theorem initial_plan_never_tacit (s : Nat) (p : Option Nat) (t : Nat) :
    planApproved .initial false s p t = false := by simp [planApproved]

/-! ## Articles 54, 55 (needed by 35) -/

/-- Source: DL 86/1990 [corpo] art. 54 n.º 3 (vigor 1900-01-01). The caução definitiva must be restored to its
original value within 30 days of any payment made from it. -/
def art54ReplenishDeadline (paymentDay : Nat) : Nat := paymentDay + 30

/-- Source: DL 86/1990 [corpo] art. 55 (vigor 1900-01-01). When the caução definitiva is insufficient, the holder must
provide the caução eventual fixed by the Direcção-Geral within 60 days. -/
def art55EventualDeadline (insufficiencyNoticeDay : Nat) : Nat := insufficiencyNoticeDay + 60

/-- Source: DL 86/1990 [corpo] art. 54 n.º 2 (vigor 1900-01-01). Liabilities the caução definitiva answers for. -/
inductive CautionLiability | obligations | coimas | indemnities | unexecutedWorks deriving DecidableEq, Repr

/-- Whether a duty with deadline `deadline` was met by `doneDay`. -/
def metBy (deadline : Nat) (doneDay : Option Nat) : Bool :=
  match doneDay with | some d => decide (d ≤ deadline) | none => false

/-! ## Article 35 -/

/-- Source: DL 86/1990 [corpo] art. 35 n.º 2 (vigor 1900-01-01). Breach of the concessionaire's obligations
justifying rescission: a) ordered measures not adopted in time; b) caução definitiva not restored (54 n.º 3) or caução
eventual not provided (55) in time; c) works not started in time; d) unlawful suspension; or any other breach
("nomeadamente"). -/
def art35Breach (measureDeadline : Option Nat) (measureDone : Option Nat)
    (replenish : Option (Nat × Option Nat)) (eventual : Option (Nat × Option Nat))
    (worksNotStarted unlawfulSuspension otherBreach : Bool) : Bool :=
  (match measureDeadline with | some dl => !metBy dl measureDone | none => false) ||
  (match replenish with | some (pay, done) => !metBy (art54ReplenishDeadline pay) done | none => false) ||
  (match eventual with | some (n, done) => !metBy (art55EventualDeadline n) done | none => false) ||
  worksNotStarted || unlawfulSuspension || otherBreach

theorem replenish_day31_is_ground (pay : Nat) :
    art35Breach none none (some (pay, some (pay + 31))) none false false false = true := by
  simp [art35Breach, metBy, art54ReplenishDeadline]

/-- Source: DL 86/1990 [corpo] art. 35 n.º 3 (vigor 1900-01-01). The inquiry must contain notification with a
reasoned reasonable defence period, and the written defence if filed in time. -/
def art35InquiryValid (notified periodReasonable : Bool) (defenceFiledInTime defenceIncluded : Bool) : Bool :=
  notified && periodReasonable && (!defenceFiledInTime || defenceIncluded)

/-- Fate of an immovable/work after rescission. -/
inductive AssetFate
  | ownerUnaffected          -- n.º 4: no continuation ordered; property unaffected
  | fullOwnershipOfTitular   -- n.ºs 4, 7: passes to full ownership of its titular
  | sameSituation            -- n.º 5: kept in the same legal situation
  | expropriatedToNew        -- n.º 5: expropriated in favour of the new concessionaire
  | acquiredOrLeased         -- n.º 5: agreement on acquisition or lease
  deriving DecidableEq, Repr

/-- Source: DL 86/1990 [corpo] art. 35 n.º 4 (vigor 1900-01-01). End of the two-year affectation period. -/
def twoYearsAfter (t : Date) : Date := ⟨t.y + 2, t.m, t.d⟩

/-- Source: DL 86/1990 [corpo] art. 35 n.ºs 4-7 (vigor 1900-01-01). Fate of a work or immovable after rescission:
without a ministerial continuation order nothing changes; with one, it stays affected for two years; without
resumption it passes to the full ownership of its titular; on resumption it keeps its situation, except the
concessionaire's own property, which the new concessionaire must say within 60 days of its contract whether it wants
to keep using (silence: full ownership of the titular), and which is expropriated if it wants to and there is no
agreement. -/
def art35AssetFate (continuationOrdered : Bool) (rescission : Date) (resumption : Option Date)
    (ownedByConcessionaire : Bool) (newContractDay : Nat) (newInformedDay : Option Nat)
    (wantsToUse agreement : Bool) : AssetFate :=
  if !continuationOrdered then .ownerUnaffected else
  match resumption with
  | none => .fullOwnershipOfTitular
  | some r =>
    if twoYearsAfter rescission < r then .fullOwnershipOfTitular
    else if !ownedByConcessionaire then .sameSituation
    else if !metBy (newContractDay + 60) newInformedDay then .fullOwnershipOfTitular
    else if !wantsToUse then .fullOwnershipOfTitular
    else if agreement then .acquiredOrLeased else .expropriatedToNew

/-- Expropriation needs a timely notice by the new concessionaire. -/
theorem expropriation_needs_notice (c : Bool) (r : Date) (res : Option Date) (o : Bool) (n : Nat)
    (i : Option Nat) (w a : Bool) (h : art35AssetFate c r res o n i w a = .expropriatedToNew) :
    metBy (n + 60) i = true := by
  unfold art35AssetFate at h
  split at h
  · cases h
  · split at h
    · cases h
    · split at h; · cases h
      split at h; · cases h
      split at h
      · cases h
      · simp_all

/-! ## Article 36 -/

/-- Source: DL 86/1990 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Grounds for resgate: public utility, or coercive
integration of concessions under art. 25. -/
def resgateAllowed (publicUtility coerciveIntegration : Bool) : Bool := publicUtility || coerciveIntegration

/-- Source: DL 86/1990 [corpo] art. 36 n.º 5 a) (vigor 1900-01-01). Five years of net profit at the average of the
last three years (literal reading; can be negative). -/
def resgateLostProfits (p1 p2 p3 : Cents) : Cents := 5 * (p1 + p2 + p3) / 3

/-- Source: DL 86/1990 [corpo] art. 36 n.º 5 a) (vigor 1900-01-01). Alternative reading: the added sum is never
negative. -/
def resgateLostProfitsFloor (p1 p2 p3 : Cents) : Cents := max 0 (resgateLostProfits p1 p2 p3)

/-- Source: DL 86/1990 [corpo] art. 36 n.º 5 b) (vigor 1900-01-01). Interest at the Banco de Portugal discount rate
(`rate`, milli-percent per year) from loss of the concession to payment, simple interest on 365 days. -/
def resgateInterest (base : Cents) (rate : Rate) (lossDay payDay : Nat) : Cents :=
  base * rate * ((payDay - lossDay : Nat) : Int) / (365 * 100000)

/-- Source: DL 86/1990 [corpo] art. 36 n.ºs 4-5 (vigor 1900-01-01). Indemnity: real value of the assets at the date
of resgate (any overvaluation in a previous transfer price excluded, so `realValue` is an input), plus the lost
profits of n.º 5 a), plus interest of n.º 5 b). -/
def resgateIndemnity (realValue p1 p2 p3 : Cents) (rate : Rate) (lossDay payDay : Nat) : Cents :=
  let base := realValue + resgateLostProfits p1 p2 p3
  base + resgateInterest base rate lossDay payDay

theorem lost_profit_readings_differ (p1 p2 p3 : Cents) :
    resgateLostProfits p1 p2 p3 ≠ resgateLostProfitsFloor p1 p2 p3 ↔ p1 + p2 + p3 < 0 := by
  unfold resgateLostProfitsFloor resgateLostProfits
  simp only [Cents] at *
  rw [Int.max_def]; split <;> constructor <;> intro h <;> omega

/-! ## Article 37 -/

/-- Source: DL 86/1990 [corpo] art. 37 n.ºs 2-3 (vigor 1900-01-01). The holder may apply to court for supply of
consent once it has the owner's reply, or when the owner did not reply within 10 days of the interpellation. -/
def mayApplyToCourt (interpellationDay : Nat) (replied : Bool) (today : Nat) : Bool :=
  replied || decide (interpellationDay + 10 < today)

/-- Source: DL 86/1990 [corpo] art. 37 n.º 6 (vigor 1900-01-01). Default annual rent absent agreement: probable net
income of the most remunerative crop plus 20 %; the judge may instead weigh other uses (`judgeRent`). -/
def art37Rent (netIncome : Cents) (judgeRent : Option Cents) : Cents :=
  match judgeRent with | some r => r | none => netIncome * 120 / 100

/-- Source: DL 86/1990 [corpo] art. 37 n.º 5 (vigor 1900-01-01). The caução for damage may not exceed the annual rent.
-/
def art37CautionOk (caution rent : Cents) : Bool := decide (caution ≤ rent)

/-- Source: DL 86/1990 [corpo] art. 37 n.º 7 (vigor 1900-01-01). If no judgment is possible 30 days after the
request for supply of consent, the judge must, on the holder's request, fix provisional rent and caução. -/
def mustFixProvisional (requestDay today : Nat) (judgmentGiven holderRequests : Bool) : Bool :=
  !judgmentGiven && holderRequests && decide (requestDay + 30 < today)

/-- Source: DL 86/1990 [corpo] art. 37 n.ºs 1, 5, 8 (vigor 1900-01-01). Occupation is lawful with the owner's
consent, with the judicial supply of consent, or, once provisional rent and caução were fixed, from the deposit of the
first provisional rent and constitution of the provisional caução. -/
def mayOccupy (ownerConsent judgmentSupply provisionalFixed firstRentDeposited cautionConstituted : Bool) : Bool :=
  ownerConsent || judgmentSupply || (provisionalFixed && firstRentDeposited && cautionConstituted)

theorem default_caution_cap (n c : Cents) (h : art37CautionOk c (art37Rent n none) = true) :
    c ≤ n * 120 / 100 := by simpa [art37CautionOk, art37Rent] using h

/-! ## Articles 38 and 41 -/

/-- Source: DL 86/1990 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Deadline for the public-law entity's decision. -/
def art38DecisionDeadline (requestDay : Nat) : Nat := requestDay + 30

/-- Outcome of a request to a public-law entity. -/
inductive PublicOutcome
  | consentWithRent (r : Cents)
  | tacitFree            -- art. 41 n.º 1
  | denied
  deriving DecidableEq, Repr

/-- Source: DL 86/1990 [corpo] art. 41 n.º 1 (vigor 1900-01-01). Silence for 30 days on a request under arts. 38-40
counts as authorization, free of charge. -/
def art41Outcome (requestDay : Nat) (response : Option (Nat × Option Cents)) : PublicOutcome :=
  match response with
  | some (d, ans) =>
    if d ≤ art38DecisionDeadline requestDay then
      (match ans with | some r => .consentWithRent r | none => .denied)
    else .tacitFree
  | none => .tacitFree

/-- Source: DL 86/1990 [corpo] art. 38 n.º 3 (vigor 1900-01-01). With a favourable Direcção-Geral opinion, denial or a
rent the holder deems excessive opens the court route of art. 37 n.ºs 3 ff. -/
def art38CourtRoute (favourableOpinion : Bool) (o : PublicOutcome) (rentExcessive : Bool) : Bool :=
  favourableOpinion &&
  (match o with
   | .denied => true
   | .consentWithRent _ => rentExcessive
   | .tacitFree => false)

/-- Source: DL 86/1990 [corpo] art. 41 n.º 2 (vigor 1900-01-01). Rent due under each outcome (tacit authorization is
free; the authorization, express or tacit, is a constitutive act). -/
def outcomeRent : PublicOutcome → Option Cents
  | .consentWithRent r => some r
  | .tacitFree => some 0
  | .denied => none

theorem tacit_authorization_free (q : Nat) (d : Nat) (a : Option Cents) (h : art38DecisionDeadline q < d) :
    outcomeRent (art41Outcome q (some (d, a))) = some 0 := by
  have : ¬ d ≤ art38DecisionDeadline q := by omega
  simp [art41Outcome, this, outcomeRent]

/-! ## Article 50 (escudos) -/

/-- Infraction classes of art. 50 n.ºs 1-5. -/
inductive Coima50 | n1 | n2 | n3 | n4 | n5 deriving DecidableEq, Repr

/-- Source: DL 86/1990 [corpo] art. 50 n.ºs 1-5 (vigor 1900-01-01). Coima frames in escudos (negligence always
punishable, n.º 6). -/
def frame50 : Coima50 → Nat × Nat
  | .n1 => (1000000, 6000000)
  | .n2 => (250000, 3000000)
  | .n3 => (100000, 3000000)
  | .n4 => (400000, 2000000)
  | .n5 => (75000, 1000000)

/-- Source: DL 86/1990 [corpo] art. 50 n.º 7 (vigor 1900-01-01). Maximum coima for natural persons: 500000$00. -/
def individualCap : Nat := 500000

/-- Source: DL 86/1990 [corpo] art. 50 n.ºs 1-7 (vigor 1900-01-01). Frame applicable to the offender: natural
persons have the maximum capped by n.º 7. -/
def frameFor (c : Coima50) (naturalPerson : Bool) : Nat × Nat :=
  let (lo, hi) := frame50 c
  if naturalPerson then (lo, min hi individualCap) else (lo, hi)

/-- Source: DL 86/1990 [corpo] art. 50 n.º 6 (vigor 1900-01-01). A coima `x` is lawful when it lies in the frame;
negligent conduct is covered too (no separate frame). -/
def coimaLawful (c : Coima50) (naturalPerson _negligent : Bool) (x : Nat) : Bool :=
  let (lo, hi) := frameFor c naturalPerson
  decide (lo ≤ x ∧ x ≤ hi)

/-- Finding that depends on the reading: if the minimum of n.º 1 also binds natural persons, no
coima is lawful for them under n.º 1, because of the maximum of n.º 7. No defect if that minimum is
only for legal persons and the general one of DL 433/1982 art. 17 n.º 1 applies. -/
theorem individual_frame_n1_empty (neg : Bool) (x : Nat) : coimaLawful .n1 true neg x = false := by
  simp [coimaLawful, frameFor, frame50, individualCap]; omega

/-- The same reading leaves values in every other frame of art. 50 for natural persons. -/
theorem individual_frames_other_nonempty :
    ∀ c, c ≠ Coima50.n1 → (frameFor c true).1 ≤ (frameFor c true).2 := by
  intro c; cases c <;> decide

theorem collective_frames_nonempty : ∀ c, (frameFor c false).1 ≤ (frameFor c false).2 := by
  intro c; cases c <;> decide

/-! ## Article 51 -/

/-- Source: DL 86/1990 [corpo] art. 51 n.º 3 (vigor 1900-01-01). Proceeds of coimas: 60 % to the State and 40 % to the
Direcção-Geral, in hundredths of the amount (exact). -/
def proceedsSplit100 (amount : Nat) : Nat × Nat := (60 * amount, 40 * amount)

theorem proceeds_exhaust (a : Nat) : (proceedsSplit100 a).1 + (proceedsSplit100 a).2 = 100 * a := by
  simp [proceedsSplit100]; omega

/-! ## Article 53 -/

/-- Source: DL 86/1990 [corpo] art. 53 n.º 2 (vigor 1900-01-01). Refusal: express refusal of the rights and
obligations granted on the proposed terms, or the process standing still by the applicant's fault for more than
60 days. -/
def art53Refusal (expressRefusal : Bool) (stallDaysByFault : Nat) : Bool :=
  expressRefusal || decide (60 < stallDaysByFault)

/-- Outcome for the caução provisória. -/
inductive ProvisionalCaution | forfeited | restituted | held deriving DecidableEq, Repr

/-- Source: DL 86/1990 [corpo] art. 53 n.ºs 2-3 (vigor 1900-01-01). The caução is collected by the State on refusal
and restituted as soon as the rights are attributed. -/
def art53Outcome (rightsAttributed expressRefusal : Bool) (stallDaysByFault : Nat) : ProvisionalCaution :=
  if rightsAttributed then .restituted
  else if art53Refusal expressRefusal stallDaysByFault then .forfeited else .held

theorem stall_60_not_refusal : art53Refusal false 60 = false := by decide

end Law.Acts.DL_86_1990.P007
