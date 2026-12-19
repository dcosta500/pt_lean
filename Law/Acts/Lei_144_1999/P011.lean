import Law.Common

/-!
# Lei 144/1999 (corpo), batch 011: transmission and delegation of proceedings, execution of sentences, transfer of
persons, appearance abroad, controlled deliveries

## Articles formalized
art. 83 (procedure on a foreign request to take over proceedings), 90 (special conditions for delegating proceedings),
91 (delegation procedure), 96 (execution in Portugal of a foreign sentence), 100 (review and confirmation; periods),
104 (delegating execution of a Portuguese sentence), 107 (delegation procedure), 108 (periods), 118 (transfer request,
vigor 2010-04-10), 122 (transfer to Portugal), 154 (summons to appear abroad), 157 (safe conduct), 160-A (controlled
deliveries).

## Modelling choices and readings
* Periods are naturals counted from the stated trigger (days, months or hours as the text says); a period
  "no prazo de N" is met when the act is done at `elapsed <= N`. No calendar of closed days is applied (arts. 100 n.º 4
  and 108 n.º 1 make these procedures urgent and running in holidays anyway).
* Judgment facts ("interesse da boa administração da justiça", "melhor reinserção social", "princípios fundamentais",
  "circunstâncias do caso o aconselharem", "margens de segurança diminuídas sensivelmente") are `Bool` inputs. The unit
  of account (UC) is a parameter in cents.
* Thresholds of one year / 30 UC: art. 90 n.º 1 b) speaks of the maximum of the penalty ("duração máxima", "montante
  máximo"); arts. 96 n.º 1 i) and 104 n.º 1 f) of the penalty imposed in the sentence. Both are encoded by the same
  `penaltyThresholdOk` applied to the relevant figure (months, cents).
* Art. 104 n.º 1 a) and b) (condemned foreign national/resident vs Portuguese resident abroad) are alternatives: read
  conjunctively, with the other letters, no condemned person could satisfy both (`art104_a_b_exclusive`). This is a
  drafting slip, not a finding; the module uses `a || b`.
* Arts. 90 n.º 2 and 104 n.º 2 open with "Verificadas as condições do número anterior ... pode ainda": read literally,
  the n.º 2 grounds add nothing to n.º 1 (`art90n2_literal_redundant`, `art104n2_literal_redundant`). Noted, not a
  finding; the literal reading is encoded.
* Art. 96 n.º 2 ("Sem prejuízo do disposto no número anterior") is read as replacing only the nationality/residence
  condition f) when the condemned is serving another sentence in Portugal; all other letters of n.º 1 still apply.
  N.º 3 lifts g) and j) when extradition was refused; n.º 4 extends n.º 3 to cases of expulsion after the penalty, on
  agreement and after hearing the person; n.º 5 allows dispensing i) in special cases; n.º 6 dispenses all of n.º 1.
* Art. 100 n.º 6: the two-month period replaces "o prazo referido no número anterior", so it is read as applying only
  where n.º 5 applies (person detained). N.º 7 adds three months to the six-month and one month to the two-month
  period on appeal. Art. 108 has no appeal extension; this asymmetry with art. 100 n.º 7 is noted, not a finding.
* Art. 107 n.º 6: silence of the condemned counts as agreement; the text requires the warning ("disso devendo ser
  advertido"), read as a condition of the effect.
* Art. 160-A n.º 4: the 24-hour report applies only when the police intervention was not communicated beforehand.

## Findings
None.

## Left out
Competence and form without a decidable condition: art. 83 n.os 1, 3, 5 (hearing), art. 91 n.os 1, 4, art. 100 n.º 1
(reference to the CPP and art. 6 n.º 2 a), c)), art. 100 n.º 3 (information requests), art. 107 n.os 3, 7, 8,
art. 118 n.os 1, 3, art. 122 n.os 1, 2, art. 154 n.º 7 (tariffs), art. 160-A n.os 2, 5 to 9.
-/

namespace Law.Acts.Lei_144_1999.P011

open Law

/-- A period of `limit` units has run out after `elapsed` units (act done at `limit` is still in time). -/
def lapsed (limit elapsed : Nat) : Bool := decide (limit < elapsed)

/-- A penalty (as relevant to the threshold): deprivation of liberty in months, or a fine in cents. -/
inductive Penalty where
  | custodial (months : Nat)
  | fine (amount : Cents)
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 90 n.º 1 b) (vigor 1900-01-01). Custodial penalty of at least one year (12 months), or fine of at least 30 units of account (`uc` in cents). -/
def penaltyThresholdOk (uc : Cents) : Penalty → Bool
  | .custodial m => decide (12 ≤ m)
  | .fine c => decide (30 * uc ≤ c)

/-- The one-year cliff: 11 months fail, 12 pass. -/
theorem threshold_cliff (uc : Cents) :
    penaltyThresholdOk uc (.custodial 11) = false ∧ penaltyThresholdOk uc (.custodial 12) = true := by
  simp [penaltyThresholdOk]

/-! ### Art. 83: procedure on a foreign request to take over proceedings -/

/-- Source: Lei 144/1999 [corpo] art. 83 n.º 2 (vigor 1900-01-01). The file goes to court (which summons suspect and counsel) only if the Minister of Justice finds the request admissible. -/
def art83SentToCourt (ministerAdmits : Bool) : Bool := ministerAdmits

/-- Source: Lei 144/1999 [corpo] art. 83 n.º 3 (vigor 1900-01-01). On non-appearance, a court-appointed defender is named when there is no retained lawyer or the retained lawyer does not appear either. -/
def art83AppointDefender (suspectAppears hasLawyer lawyerAppears : Bool) : Bool :=
  !suspectAppears && (!hasLawyer || !lawyerAppears)

/-- Source: Lei 144/1999 [corpo] art. 83 n.º 4 (vigor 1900-01-01). Who may obtain repetition of the n.º 2 summons: the judge ex officio, or on request of the Public Prosecutor, suspect, defendant or defender. -/
inductive Art83Initiator where
  | judge | publicProsecutor | suspect | defendant | defender
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 83 n.º 6 (vigor 1900-01-01). The period the judge fixes for evidence-gathering may not exceed 30 days. -/
def art83EvidencePeriodValid (fixedDays : Nat) : Bool := decide (fixedDays ≤ 30)

/-- Source: Lei 144/1999 [corpo] art. 83 n.º 6, 7 and 8 (vigor 1900-01-01). Latest day (from the start of the evidence phase) for the decision: evidence period (capped at 30) or its earlier end, then 10 days to plead, then 8 days to decide. -/
def art83LatestDecisionDay (fixedDays evidenceDoneDay : Nat) : Nat :=
  min (min fixedDays 30) evidenceDoneDay + 10 + 8

/-- Source: Lei 144/1999 [corpo] art. 83 n.º 7 and 8 (vigor 1900-01-01). Pleadings are in time within 10 days of the end of evidence; the decision within 8 days of the end of pleadings. -/
def art83PleadingInTime (daysSinceEvidenceEnd : Nat) : Bool := !lapsed 10 daysSinceEvidenceEnd

/-- With evidence-gathering, the court phase after the hearing never exceeds 48 days. -/
theorem art83_bound (f e : Nat) : art83LatestDecisionDay f e ≤ 48 := by
  unfold art83LatestDecisionDay; omega

/-- Source: Lei 144/1999 [corpo] art. 83 n.º 9 (vigor 1900-01-01). While the request is pending the defendant is always subject to the term of identity and residence; other coercive measures are optional. -/
def art83TIRRequired (pending isDefendant : Bool) : Bool := pending && isDefendant

/-! ### Art. 90: special conditions for delegating proceedings abroad -/

/-- Facts for art. 90; letters follow the article. -/
structure Art90Facts where
  generalConditions : Bool
  crimeInBothLaws : Bool          -- n.º 1 a)
  maxPenalty : Penalty            -- n.º 1 b)
  nationalOfThatState : Bool      -- n.º 1 c)
  thirdStateOrStateless : Bool
  habitualResidenceThere : Bool
  justiceOrReinsertion : Bool     -- n.º 1 d)
  presenceOnlyAbroad : Bool       -- n.º 3
  exceptionalCircumstances : Bool -- n.º 4
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 90 n.º 1 c), n.º 3 and n.º 4 (vigor 1900-01-01). The personal connection: national of the foreign state, or third-state national/stateless habitually resident there (residence waivable exceptionally, n.º 4); nationality is irrelevant when only there can presence at trial be assured (n.º 3). -/
def art90PersonalOk (f : Art90Facts) : Bool :=
  f.nationalOfThatState ||
    (f.thirdStateOrStateless && (f.habitualResidenceThere || f.exceptionalCircumstances)) ||
    f.presenceOnlyAbroad

/-- Source: Lei 144/1999 [corpo] art. 90 n.º 1 a), b), d) (vigor 1900-01-01). Delegation of proceedings requires the general conditions, dual criminality, the one-year / 30 UC maximum, the personal connection and the justice/reinsertion interest. -/
def art90n1Ok (uc : Cents) (f : Art90Facts) : Bool :=
  f.generalConditions && f.crimeInBothLaws && penaltyThresholdOk uc f.maxPenalty && art90PersonalOk f &&
    f.justiceOrReinsertion

/-- Source: Lei 144/1999 [corpo] art. 90 n.º 2 (vigor 1900-01-01). Literal reading: "verificadas as condições do número anterior" a ground of n.º 2 (serving a heavier sentence there, extradition impossible/refused, extradited for other facts) also allows delegation. -/
def art90Admissible (uc : Cents) (f : Art90Facts) (n2Ground : Bool) : Bool :=
  art90n1Ok uc f || (art90n1Ok uc f && n2Ground)

/-- Under the literal reading n.º 2 adds no case to n.º 1. -/
theorem art90n2_literal_redundant (uc : Cents) (f : Art90Facts) (g : Bool) :
    art90Admissible uc f g = art90n1Ok uc f := by
  cases h : art90n1Ok uc f <;> simp [art90Admissible, h]

/-! ### Art. 91: delegation procedure -/

/-- Source: Lei 144/1999 [corpo] art. 91 n.º 2 (vigor 1900-01-01). The non-requesting party (Public Prosecutor or suspect/defendant) may answer within 10 days. -/
def art91AnswerInTime (isRequester : Bool) (elapsed : Nat) : Bool := !isRequester && !lapsed 10 elapsed

/-- Source: Lei 144/1999 [corpo] art. 91 n.º 2 and 3 (vigor 1900-01-01). Latest day for the decision from notification of the request: the answer (or 10 days) plus 8 days. -/
def art91LatestDecisionDay (answerDay : Nat) : Nat := min answerDay 10 + 8

theorem art91_bound (a : Nat) : art91LatestDecisionDay a ≤ 18 := by
  unfold art91LatestDecisionDay; omega

/-- Source: Lei 144/1999 [corpo] art. 91 n.º 6 (vigor 1900-01-01). A final favourable decision suspends the limitation period and the Portuguese proceedings, save urgent acts. -/
def art91Suspends (decisionFinal favourable : Bool) : Bool := decisionFinal && favourable

/-- Source: Lei 144/1999 [corpo] art. 91 n.º 6 (vigor 1900-01-01). An act in the Portuguese proceedings may be done after the suspension only if urgent. -/
def art91ActAllowed (suspended urgent : Bool) : Bool := !suspended || urgent

/-! ### Art. 96: execution in Portugal of a foreign sentence -/

/-- Facts for art. 96 n.º 1; letters follow the article. -/
structure Art96Facts where
  generalConditions : Bool
  foreignCourtsCompetent : Bool      -- a)
  inAbsentia : Bool                  -- b)
  retrialOrAppealPossible : Bool
  noContraryPrinciples : Bool        -- c)
  notProsecutedInPortugal : Bool     -- d)
  crimeInPortugueseLaw : Bool        -- e)
  portugueseOrResident : Bool        -- f)
  reinsertionOrReparation : Bool     -- g)
  extinctionGuarantee : Bool         -- h)
  imposedPenalty : Penalty           -- i)
  custodial : Bool                   -- j)
  consent : Bool
  deriving DecidableEq, Repr

/-- Waivers and special cases of art. 96 n.os 2 to 6. -/
structure Art96Waivers where
  servingOtherSentenceInPT : Bool    -- n.º 2
  extraditionRefused : Bool          -- n.º 3
  expulsionAgreementHeard : Bool     -- n.º 4
  specialCase : Bool                 -- n.º 5
  priorExtraditionOfNational : Bool  -- n.º 6 (art. 32 n.º 2)
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 96 n.º 1 a) to j) and n.os 2 to 6 (vigor 1900-01-01). Admissibility of executing a foreign sentence: all letters of n.º 1, with f) replaced by n.º 2, g) and j) lifted for custodial sentences by n.º 3/4, i) dispensable under n.º 5; n.º 6 dispenses n.º 1 entirely. -/
def art96Admissible (uc : Cents) (f : Art96Facts) (w : Art96Waivers) : Bool :=
  let liftGJ := f.custodial && (w.extraditionRefused || w.expulsionAgreementHeard)
  w.priorExtraditionOfNational ||
    (f.generalConditions && f.foreignCourtsCompetent && (!f.inAbsentia || f.retrialOrAppealPossible) &&
      f.noContraryPrinciples && f.notProsecutedInPortugal && f.crimeInPortugueseLaw &&
      (f.portugueseOrResident || w.servingOtherSentenceInPT) &&
      (f.reinsertionOrReparation || liftGJ) && f.extinctionGuarantee &&
      (penaltyThresholdOk uc f.imposedPenalty || w.specialCase) &&
      (!f.custodial || f.consent || liftGJ))

/-- Without consent, a custodial foreign sentence is executable only via extradition refusal / expulsion, or n.º 6. -/
theorem art96_no_consent (uc : Cents) (f : Art96Facts) (w : Art96Waivers)
    (hc : f.custodial = true) (hn : f.consent = false) (h : art96Admissible uc f w = true) :
    w.priorExtraditionOfNational = true ∨ w.extraditionRefused = true ∨ w.expulsionAgreementHeard = true := by
  cases f; cases w
  simp_all [art96Admissible]
  grind

/-! ### Art. 100: review and confirmation; periods -/

/-- Source: Lei 144/1999 [corpo] art. 100 n.º 2 b) and c) (vigor 1900-01-01). On confirmation the court may not convert a custodial penalty into a fine, nor aggravate the penalty: the confirmed penalty is compatible with the foreign one. -/
def art100ConfirmedOk : Penalty → Penalty → Bool
  | .custodial m, .custodial m' => decide (m' ≤ m)
  | .custodial _, .fine _ => false
  | .fine c, .fine c' => decide (c' ≤ c)
  | .fine _, .custodial _ => false

/-- Source: Lei 144/1999 [corpo] art. 100 n.º 3 (vigor 1900-01-01). With deficient facts, confirmation is refused when the information cannot be obtained. -/
def art100Refused (factsDeficient infoObtained : Bool) : Bool := factsDeficient && !infoObtained

/-- Source: Lei 144/1999 [corpo] art. 100 n.os 5, 6 and 7 (vigor 1900-01-01). Period (months from entry in court) for a detained person: 6, or 2 in the art. 96 n.º 5 custodial case; plus 3 or 1 on appeal. `none` when the person is not detained. -/
def art100DeadlineMonths (detained art96n5Custodial appeal : Bool) : Option Nat :=
  if !detained then none
  else if art96n5Custodial then some (if appeal then 3 else 2)
  else some (if appeal then 9 else 6)

/-! ### Art. 104: delegating execution of a Portuguese sentence -/

/-- Facts for art. 104 n.º 1; letters follow the article. -/
structure Art104Facts where
  generalConditions : Bool
  portuguese : Bool                  -- a) / b)
  nationalOfThatState : Bool         -- a)
  habitualResidenceThere : Bool      -- a) for third-state/stateless, b)
  extraditionNotFeasible : Bool      -- c)
  betterReinsertion : Bool           -- d)
  custodial : Bool                   -- e)
  informedConsent : Bool
  imposedPenalty : Penalty           -- f)
  specialCaseAgreed : Bool           -- f) second part
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 104 n.º 1 a) (vigor 1900-01-01). Condemned is a national of the foreign state, or a third-state national/stateless habitually resident there. -/
def art104a (f : Art104Facts) : Bool :=
  !f.portuguese && (f.nationalOfThatState || f.habitualResidenceThere)

/-- Source: Lei 144/1999 [corpo] art. 104 n.º 1 b) (vigor 1900-01-01). Condemned is Portuguese and habitually resident in the foreign state. -/
def art104b (f : Art104Facts) : Bool := f.portuguese && f.habitualResidenceThere

/-- Source: Lei 144/1999 [corpo] art. 104 n.º 1 and n.os 3, 4 (vigor 1900-01-01). Delegation of execution: general conditions, a) or b), c), d), e) for custodial sentences, f) (dispensable by agreement); d) and e) lifted for custodial sentences when the condemned is abroad and extradition impossible/refused (n.º 3) or, by agreement, on expulsion (n.º 4). -/
def art104n1Ok (uc : Cents) (f : Art104Facts) (abroadExtraditionRefused expulsionAgreed : Bool) : Bool :=
  let liftDE := f.custodial && (abroadExtraditionRefused || expulsionAgreed)
  f.generalConditions && (art104a f || art104b f) &&
    f.extraditionNotFeasible && (f.betterReinsertion || liftDE) &&
    (!f.custodial || f.informedConsent || liftDE) &&
    (penaltyThresholdOk uc f.imposedPenalty || f.specialCaseAgreed)

/-- Source: Lei 144/1999 [corpo] art. 104 n.º 2 (vigor 1900-01-01). Literal reading: "verificadas as condições do número anterior" delegation is also admissible when the condemned is serving a custodial sentence there for another fact. -/
def art104Admissible (n1 servingOtherThere : Bool) : Bool := n1 || (n1 && servingOtherThere)

theorem art104n2_literal_redundant (n1 s : Bool) : art104Admissible n1 s = n1 := by
  cases n1 <;> simp [art104Admissible]

/-- Read conjunctively like the other letters, a) and b) can never both hold, so they must be alternatives. -/
theorem art104_a_b_exclusive (f : Art104Facts) : (art104a f && art104b f) = false := by
  cases f with | mk g p n r => cases p <;> simp [art104a, art104b]

/-- Source: Lei 144/1999 [corpo] art. 104 n.º 5 (vigor 1900-01-01). The penalty applied abroad must not aggravate the Portuguese one (same comparison as art. 100 n.º 2 b), c)). -/
def art104NoAggravation (portuguese foreign : Penalty) : Bool := art100ConfirmedOk portuguese foreign

/-! ### Art. 107 and 108: delegation procedure and periods -/

/-- Source: Lei 144/1999 [corpo] art. 107 n.º 1 (vigor 1900-01-01). Who may initiate; the assistant and civil party only for the civil compensation. -/
inductive Art107Initiator where
  | foreignState | publicProsecutor | condemned | assistant | civilParty
  deriving DecidableEq, Repr

/-- Source: Lei 144/1999 [corpo] art. 107 n.º 1 (vigor 1900-01-01). The request may cover the criminal penalty only if not initiated by the assistant or civil party. -/
def art107CoversPenalty : Art107Initiator → Bool
  | .assistant | .civilParty => false
  | _ => true

/-- Source: Lei 144/1999 [corpo] art. 107 n.º 2 (vigor 1900-01-01). The Minister of Justice decides within 15 days. -/
def art107MinisterInTime (elapsed : Nat) : Bool := !lapsed 15 elapsed

/-- Source: Lei 144/1999 [corpo] art. 107 n.os 5 and 6 (vigor 1900-01-01). A condemned in Portugal who is not the requester has 10 days to answer; silence after 10 days counts as agreement if he was warned of that effect. -/
def art107DeemedAgreement (inPortugal isRequester answered warned : Bool) (elapsed : Nat) : Bool :=
  inPortugal && !isRequester && !answered && warned && lapsed 10 elapsed

/-- Source: Lei 144/1999 [corpo] art. 108 n.º 2 (vigor 1900-01-01). Custodial sentence: decision within 6 months of entry in court, or 2 months in the dispensation case of art. 104 n.º 1 f) second part. -/
def art108DeadlineMonths (custodial dispensedCase : Bool) : Option Nat :=
  if !custodial then none else if dispensedCase then some 2 else some 6

/-- Art. 108 has no appeal extension, unlike art. 100 n.º 7; with an appeal the incoming detained case allows 9
months, the outgoing case still 6. -/
theorem art100_108_appeal_asymmetry :
    art100DeadlineMonths true false true = some 9 ∧ art108DeadlineMonths true false = some 6 := by decide

/-! ### Art. 118 and 122: transfer of persons -/

/-- Source: Lei 144/1999 [corpo] art. 118 n.º 2 (vigor 2010-04-10). The transfer request may be presented only after the sentence is final and the person consents. -/
def art118RequestPresentable (sentenceFinal consent : Bool) : Bool := sentenceFinal && consent

/-- Source: Lei 144/1999 [corpo] art. 118 n.º 4 (vigor 2010-04-10). Information requested by the Minister of Justice is due within 10 days. -/
def art118InfoInTime (elapsed : Nat) : Bool := !lapsed 10 elapsed

/-- Source: Lei 144/1999 [corpo] art. 122 n.º 3 (vigor 1900-01-01). Information requested by the Minister on a transfer to Portugal is due within 10 days. -/
def art122InfoInTime (elapsed : Nat) : Bool := !lapsed 10 elapsed

/-! ### Art. 154 and 157: appearance abroad, safe conduct -/

/-- Source: Lei 144/1999 [corpo] art. 154 n.º 3 (vigor 1900-01-01). The Portuguese authority refuses the summons if it threatens sanctions or the person's safety is not assured. -/
def art154Refused (threatensSanctions safetyAssured : Bool) : Bool := threatensSanctions || !safetyAssured

/-- Source: Lei 144/1999 [corpo] art. 154 n.os 5 and 6 (vigor 1900-01-01). The summons must be received at least 50 days before the appearance, unless shortening is admitted for urgency. -/
def art154TimelyReceived (daysBeforeAppearance : Nat) (urgentShorteningAdmitted : Bool) : Bool :=
  decide (50 ≤ daysBeforeAppearance) || urgentShorteningAdmitted

/-- Source: Lei 144/1999 [corpo] art. 154 n.os 1 and 4 (vigor 1900-01-01). The summoned person must appear only with a free written consent; the summons alone does not oblige. -/
def art154BoundToAppear (writtenFreeConsent : Bool) : Bool := writtenFreeConsent

/-- Source: Lei 144/1999 [corpo] art. 157 n.º 2 (vigor 1900-01-01). Safe conduct ends after a voluntary stay of more than 45 days once presence is no longer needed, or on voluntary return. -/
def art157Ceases (voluntaryStay : Bool) (daysAfterNoLongerNeeded : Nat) (returnedVoluntarily : Bool) : Bool :=
  (voluntaryStay && lapsed 45 daysAfterNoLongerNeeded) || returnedVoluntarily

/-- Source: Lei 144/1999 [corpo] art. 157 n.º 1 and 3 (vigor 1900-01-01). Protected: no arrest/prosecution for earlier facts other than those of the request, and no compelled testimony in other proceedings, while immunity lasts. -/
def art157Protected (otherEarlierFactOrOtherProceedings ceased : Bool) : Bool :=
  otherEarlierFactOrOtherProceedings && !ceased

theorem art157_cliff : art157Ceases true 45 false = false ∧ art157Ceases true 46 false = true := by decide

/-! ### Art. 160-A: controlled deliveries -/

/-- Source: Lei 144/1999 [corpo] art. 160-A n.os 1 and 3 (vigor 1900-01-01). Authorisation only for extraditable offences, on a foreign request, with the guarantees a) (sanctions and prosecution), b) (security of goods) and c) (reporting). -/
def art160AAuthorisable (extraditable foreignRequest sanctionsAssured goodsSecured reportingCommitted : Bool) : Bool :=
  extraditable && foreignRequest && sanctionsAssured && goodsSecured && reportingCommitted

/-- Source: Lei 144/1999 [corpo] art. 160-A n.º 4 (vigor 1900-01-01). Police intervene despite the authorisation if safety margins fell sharply or arrest/seizure is endangered. -/
def art160AMustIntervene (marginsReduced arrestEndangered : Bool) : Bool := marginsReduced || arrestEndangered

/-- Source: Lei 144/1999 [corpo] art. 160-A n.º 4 (vigor 1900-01-01). An intervention not communicated beforehand must be reported in writing within 24 hours. -/
def art160AReportInTime (communicatedBefore : Bool) (hoursAfter : Nat) : Bool :=
  communicatedBefore || !lapsed 24 hoursAfter

/-- Source: Lei 144/1999 [corpo] art. 160-A n.º 6 (vigor 1900-01-01). Past breach by the foreign authorities may ground refusal of future requests (a discretion, not a duty). -/
def art160AMayRefuseFuture (pastBreach : Bool) : Bool := pastBreach

end Law.Acts.Lei_144_1999.P011
