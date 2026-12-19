import Law.Common

/-!
# Lei 65/2003 (mandado de detenção europeu), batch 007

## Articles formalized
* [decreto] 2: issuing thresholds (max. penalty ≥ 12 months for prosecution, imposed sanction ≥ 4 months for
  enforcement, n.º 1); the 32 listed offences surrendered without double-criminality control when punishable with
  ≥ 3 years (n.º 2); double criminality required otherwise (n.º 3).
* [decreto] 7: speciality rule (n.º 1) and its exceptions a) to g) (n.º 2), with the 45-day stay of a); formal
  requirements of the renunciation of f) when Portugal issues (n.º 3); the consent of g) when Portugal executes
  (n.º 4: granted / refused / optional refusal, 30-day deadline).
* [decreto] 13: life-sentence guarantee (review on request or within 20 years, or clemency, n.º 1 a)); return
  condition only for nationals / residents sought for prosecution (n.º 1 b)).
* [decreto] 16: MP promotes execution within 48 hours (n.º 1); preliminary order within 5 days (n.º 2); order to
  arrest only when the warrant is complete and translated (n.º 5).
* [decreto] 18: hearing by the judge within 48 hours of arrest (n.º 3); counsel appointed when none (n.º 4).
* [decreto] 22: decision within 5 days of the hearing (n.º 1).
* [decreto] 24: only the two appealable decisions (n.º 1); 5-day appeal, motivation and reply periods (n.º 2-4);
  unmotivated appeal not admitted (n.º 3).
* [decreto] 25: 5 days with the rapporteur, 5 days simultaneous visto, return 3 days after res judicata.
* [decreto] 26: final decision 10 days after consent or 60 days after arrest (n.º 1, 2), extendable by 30 days
  (n.º 3).
* [decreto] 29: surrender within 10 days of the final decision (n.º 2), or of a new agreed date after force majeure
  (n.º 3) or the end of a humanitarian suspension (n.º 4, 5).
* [decreto] 30: detention ceases after 60 days without decision, 90 with appeal, 150 with appeal to the Tribunal
  Constitucional (n.º 1-3), and when the art. 29 n.º 2, 3, 5 periods expire (n.º 4).
* [decreto] 31: deferred surrender only after a decision to execute and for Portuguese proceedings or sentence
  (n.º 1); 10 days after the reasons cease (n.º 2); temporary surrender as alternative (n.º 3).

## Modelling choices and readings
* Periods are elapsed counts (days or hours) since the stated trigger; "no prazo de k" is `elapsed ≤ k`.
* Penalties in months (3 anos = 36 meses).
* Art. 2 n.º 3 "infracções não previstas no número anterior": read as "not within n.º 2", i.e. a listed offence
  punishable with less than 3 years is also subject to double criminality (`art2_listed_below_three_years_needs_dc`).
* Art. 30: n.º 1 speaks of the absence of a Relação decision; with an appeal (n.º 2, 3) the cap is read as running
  until the final decision. The three caps are cumulative, not added.
* Grounds of refusal of arts. 11, 12, 12.º-A, guarantees of art. 13, and the CPP arrest requirements are Bool inputs;
  their content is not asserted here.

## Notes (not findings)
* Art. 26 n.º 3 allows the decision deadline to run to 90 days after arrest, while art. 30 n.º 1 ends detention at day
  60 without a Relação decision (`art26_extended_deadline_outlives_detention`); n.º 1 itself allows substitution by a
  coercive measure, so this is designed, not a gap.
* The ordinary chain arts. 18 n.º 3 + 22 n.º 1 puts the Relação decision within 7 days of arrest, well inside the
  60-day caps (`art18_art22_chain_within_art30`).
* Art. 30 n.º 4 lists art. 29 n.º 2, 3, 5 but not the 10-day period of art. 31 n.º 2; during a deferral the person is
  held for Portuguese proceedings anyway, so left as a note.
* Every listed offence that qualifies under art. 2 n.º 2 also meets the n.º 1 issuing threshold
  (`art2_listed_meets_issue_threshold`).
* Art. 7 n.º 4 b) is revoked; art. 13 n.º 2 (reference to art. 12 n.º 4) is not encoded.

## Findings
None.
-/

namespace Law.Acts.Lei_65_2003.P007

/-! ## Art. 2 -/

/-- Purpose of the warrant. -/
inductive Purpose | prosecution | enforcement
  deriving DecidableEq, Repr

/-- Source: Lei 65/2003 [decreto] art. 2 n.º 1 (vigor 2015-06-03). Issuable: max. penalty ≥ 12 months for
prosecution; imposed sanction ≥ 4 months for enforcement. -/
def art2_issuable (p : Purpose) (maxPenaltyMonths imposedMonths : Nat) : Bool :=
  match p with
  | .prosecution => decide (12 ≤ maxPenaltyMonths)
  | .enforcement => decide (4 ≤ imposedMonths)

/-- Source: Lei 65/2003 [decreto] art. 2 n.º 2 (vigor 2015-06-03). The 32 offences a) to ii). -/
inductive ListedOffence
  | orgCrime | terrorism | humanTrafficking | childSexExploitation | drugTrafficking | armsTrafficking
  | corruption | fraud | moneyLaundering | counterfeitingCurrency | cybercrime | environmentalCrime
  | facilitatingIrregularEntry | murderGrievousBodilyInjury | organTrafficking | kidnapping | racismXenophobia
  | organisedArmedRobbery | culturalGoodsTrafficking | swindling | racketeeringExtortion | productPiracy
  | forgeryAdminDocuments | forgeryMeansOfPayment | hormoneTrafficking | nuclearTrafficking
  | stolenVehicleTrafficking | rape | arson | iccCrimes | hijacking | sabotage
  deriving DecidableEq, Repr

/-- Source: Lei 65/2003 [decreto] art. 2 n.º 2 (vigor 2015-06-03). No double-criminality control when the facts
are a listed offence punishable in the issuing State with ≥ 3 years (36 months). -/
def art2_noDoubleCriminality (listed : Option ListedOffence) (maxPenaltyMonths : Nat) : Bool :=
  listed.isSome && decide (36 ≤ maxPenaltyMonths)

/-- Source: Lei 65/2003 [decreto] art. 2 n.º 3 (vigor 2015-06-03). Outside n.º 2, surrender only if the facts are
punishable under Portuguese law, whatever their elements or qualification. -/
def art2_surrenderAdmissible (listed : Option ListedOffence) (maxPenaltyMonths : Nat)
    (punishableInPortugal : Bool) : Bool :=
  art2_noDoubleCriminality listed maxPenaltyMonths || punishableInPortugal

theorem art2_listed_meets_issue_threshold (o : Option ListedOffence) (m i : Nat)
    (h : art2_noDoubleCriminality o m = true) : art2_issuable .prosecution m i = true := by
  simp [art2_noDoubleCriminality, art2_issuable] at *; omega

theorem art2_listed_below_three_years_needs_dc (o : ListedOffence) (m : Nat) (h : m < 36) :
    art2_surrenderAdmissible (some o) m false = false := by
  simp [art2_surrenderAdmissible, art2_noDoubleCriminality]; omega

/-! ## Art. 7 -/

/-- Facts relevant to the speciality rule. -/
structure SpecialityFacts where
  offenceBeforeSurrender : Bool
  offenceDifferentFromWarrant : Bool
  /-- a) -/
  couldLeave : Bool
  daysSinceExtinctionStayed : Nat
  returnedAfterLeaving : Bool
  /-- b) -/
  offencePunishableWithCustody : Bool
  /-- c) -/
  procedureLeadsToRestriction : Bool
  /-- d) -/
  subjectToNonCustodialOnly : Bool
  /-- e) -/
  consentedAndWaivedBeforeSurrender : Bool
  /-- f) -/
  waivedAfterSurrenderForTheseFacts : Bool
  /-- g) -/
  executingAuthorityConsents : Bool

/-- Source: Lei 65/2003 [decreto] art. 7 n.º 2 (vigor 2015-06-03). Exceptions a) to g); a) after 45 days from the
definitive extinction of liability without leaving, or on return. -/
def art7_exception (f : SpecialityFacts) : Bool :=
  (f.couldLeave && decide (45 < f.daysSinceExtinctionStayed)) || f.returnedAfterLeaving
  || !f.offencePunishableWithCustody || !f.procedureLeadsToRestriction || f.subjectToNonCustodialOnly
  || f.consentedAndWaivedBeforeSurrender || f.waivedAfterSurrenderForTheseFacts || f.executingAuthorityConsents

/-- Source: Lei 65/2003 [decreto] art. 7 n.º 1 (vigor 2015-06-03). Protected from prosecution, conviction or
deprivation of liberty for an earlier, different offence, unless a n.º 2 exception applies. -/
def art7_protected (f : SpecialityFacts) : Bool :=
  f.offenceBeforeSurrender && f.offenceDifferentFromWarrant && !art7_exception f

theorem art7_stay_exception_not_before_day_46 (f : SpecialityFacts) (h : f.daysSinceExtinctionStayed ≤ 45) :
    (f.couldLeave && decide (45 < f.daysSinceExtinctionStayed)) = false := by
  simp; omega

/-- Source: Lei 65/2003 [decreto] art. 7 n.º 3 (vigor 2015-06-03). Portugal issuing: the f) renunciation is valid
only before the Relação of residence / location, in a signed auto showing informed, voluntary waiver, with counsel. -/
def art7_renunciationValid (beforeCompetentRelacao signedInformedAuto withDefender : Bool) : Bool :=
  beforeCompetentRelacao && signedInformedAuto && withDefender

/-- Outcome of the consent request of art. 7 n.º 2 g). -/
inductive ConsentOutcome | mustGrant | mustRefuse | mayRefuse
  deriving DecidableEq, Repr

/-- Source: Lei 65/2003 [decreto] art. 7 n.º 4 c) d) (vigor 2015-06-03). Portugal executing: refuse on art. 11
grounds; may refuse only on art. 12 / 12.º-A grounds; otherwise grant when the offence allows surrender. -/
def art7_consent (offenceAllowsSurrender art11Ground art12Ground : Bool) : Option ConsentOutcome :=
  if art11Ground then some .mustRefuse
  else if art12Ground then some .mayRefuse
  else if offenceAllowsSurrender then some .mustGrant
  else none

/-- Source: Lei 65/2003 [decreto] art. 7 n.º 4 f) (vigor 2015-06-03). Consent granted or refused within 30 days of
receipt of the request. -/
def art7_consentTimely (daysSinceReceipt : Nat) : Bool := decide (daysSinceReceipt ≤ 30)

/-! ## Art. 13 -/

/-- Source: Lei 65/2003 [decreto] art. 13 n.º 1 a) (vigor 2019-10-12). For a life penalty, surrender only if a
review is available on request or at the latest within 20 years, or clemency measures apply. -/
def art13_lifeGuaranteeOk (lifePenalty reviewOnRequest : Bool) (reviewLatestYears : Option Nat)
    (clemency : Bool) : Bool :=
  !lifePenalty || reviewOnRequest || clemency ||
    (match reviewLatestYears with | some y => decide (y ≤ 20) | none => false)

/-- Source: Lei 65/2003 [decreto] art. 13 n.º 1 b) (vigor 2019-10-12). The return condition may be attached only
when the person is sought for prosecution and is a national or resident of the executing State. -/
def art13_returnConditionAllowed (p : Purpose) (nationalOrResident : Bool) : Bool :=
  p == .prosecution && nationalOrResident

theorem art13_review_after_20_without_other_fails :
    art13_lifeGuaranteeOk true false (some 25) false = false := by decide

/-! ## Art. 16 -/

/-- Source: Lei 65/2003 [decreto] art. 16 n.º 1 (vigor 1900-01-01). MP promotes execution within 48 hours of
receipt. -/
def art16_promotionTimely (hoursSinceReceipt : Nat) : Bool := decide (hoursSinceReceipt ≤ 48)

/-- Source: Lei 65/2003 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Preliminary order within 5 days of the case
reaching the rapporteur. -/
def art16_preliminaryTimely (daysSinceConclusion : Nat) : Bool := decide (daysSinceConclusion ≤ 5)

/-- Source: Lei 65/2003 [decreto] art. 16 n.º 3 n.º 5 (vigor 1900-01-01). Arrest ordered only when the warrant has
all art. 3 information and is translated; otherwise complementary information is requested. -/
def art16_orderArrest (allArt3Info translated : Bool) : Bool := allArt3Info && translated

/-! ## Art. 18 -/

/-- Source: Lei 65/2003 [decreto] art. 18 n.º 3 (vigor 2023-08-29). Hearing by the rapporteur within 48 hours of
the arrest. -/
def art18_hearingTimely (hoursSinceArrest : Nat) : Bool := decide (hoursSinceArrest ≤ 48)

/-- Source: Lei 65/2003 [decreto] art. 18 n.º 4 (vigor 2023-08-29). A defender is appointed beforehand when the
detainee has no constituted lawyer. -/
def art18_appointDefender (hasLawyer : Bool) : Bool := !hasLawyer

/-! ## Art. 22 -/

/-- Source: Lei 65/2003 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Reasoned decision within 5 days of the hearing. -/
def art22_decisionTimely (daysSinceHearing : Nat) : Bool := decide (daysSinceHearing ≤ 5)

/-! ## Art. 24 -/

/-- Decisions taken in the procedure. -/
inductive Decision | maintainsDetention | substitutesCoerciveMeasure | finalOnExecution | other
  deriving DecidableEq, Repr

/-- Source: Lei 65/2003 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Only these decisions are appealable. -/
def art24_appealable : Decision → Bool
  | .maintainsDetention | .substitutesCoerciveMeasure | .finalOnExecution => true
  | .other => false

/-- Source: Lei 65/2003 [decreto] art. 24 n.º 2 n.º 3 (vigor 1900-01-01). Appeal within 5 days (from notification,
or from delivery for an oral decision in the minutes) and always motivated; motivation of an appeal lodged in the
minutes may follow within 5 days of lodging. -/
def art24_appealAdmitted (d : Decision) (daysToLodge : Nat) (motivated lodgedInMinutes : Bool)
    (daysToMotivation : Nat) : Bool :=
  art24_appealable d && decide (daysToLodge ≤ 5) &&
    (motivated || (lodgedInMinutes && decide (daysToMotivation ≤ 5)))

/-- Source: Lei 65/2003 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Reply within 5 days of notification. -/
def art24_replyTimely (days : Nat) : Bool := decide (days ≤ 5)

theorem art24_other_never_admitted (n m : Nat) (a b : Bool) :
    art24_appealAdmitted .other n a b m = false := rfl

/-! ## Art. 25 -/

/-- Source: Lei 65/2003 [decreto] art. 25 n.º 1 (vigor 1900-01-01). 5 days with the rapporteur, then 5 days
simultaneous visto: at most 10 days before the first session. -/
def art25_maxDaysToJudgment : Nat := 5 + 5

/-- Source: Lei 65/2003 [decreto] art. 25 n.º 2 (vigor 1900-01-01). File returns 3 days after res judicata. -/
def art25_returnTimely (daysSinceResJudicata : Nat) : Bool := decide (daysSinceResJudicata ≤ 3)

/-! ## Art. 26 -/

/-- Source: Lei 65/2003 [decreto] art. 26 n.º 1 n.º 2 n.º 3 (vigor 2023-08-29). Final-decision deadline: 10 days
from consent, otherwise 60 days from arrest; +30 days when the issuing authority is informed of the delay. -/
def art26_deadline (consented extended : Bool) : Nat :=
  (if consented then 10 else 60) + (if extended then 30 else 0)

/-! ## Art. 29 -/

/-- Source: Lei 65/2003 [decreto] art. 29 n.º 2 n.º 3 n.º 5 (vigor 2015-06-03). Surrender within 10 days of the
final decision, or of the new agreed date after force majeure or the end of a humanitarian suspension. -/
def art29_surrenderTimely (daysSinceReference : Nat) : Bool := decide (daysSinceReference ≤ 10)

/-- Source: Lei 65/2003 [decreto] art. 29 n.º 4 (vigor 2015-06-03). Temporary suspension on serious humanitarian
grounds (judgment input). -/
def art29_maySuspend (seriousHumanitarianGrounds : Bool) : Bool := seriousHumanitarianGrounds

/-! ## Art. 30 -/

/-- Appeal stage reached. -/
inductive Stage | noAppeal | appeal | constitutionalAppeal
  deriving DecidableEq, Repr

/-- Source: Lei 65/2003 [decreto] art. 30 n.º 1 n.º 2 n.º 3 (vigor 1900-01-01). Maximum detention: 60 days, 90 with
appeal, 150 with appeal to the Tribunal Constitucional. -/
def art30_cap : Stage → Nat
  | .noAppeal => 60
  | .appeal => 90
  | .constitutionalAppeal => 150

/-- Source: Lei 65/2003 [decreto] art. 30 n.º 1 n.º 4 (vigor 1900-01-01). Detention ceases when the cap passes
without decision, or when an art. 29 n.º 2 / 3 / 5 surrender period expires. -/
def art30_ceases (s : Stage) (daysDetained : Nat) (decided art29PeriodExpired : Bool) : Bool :=
  (!decided && decide (art30_cap s < daysDetained)) || art29PeriodExpired

theorem art30_cap_monotone : art30_cap .noAppeal < art30_cap .appeal ∧
    art30_cap .appeal < art30_cap .constitutionalAppeal := by decide

theorem art26_extended_deadline_outlives_detention :
    art30_cap .noAppeal < art26_deadline false true ∧
    art30_ceases .noAppeal (art26_deadline false true) false false = true := by decide

/-- Hearing within 48 h (≤ 2 days) and decision within 5 days of it keeps the Relação decision inside the 60-day
cap of art. 30 n.º 1. -/
theorem art18_art22_chain_within_art30 (hHear dDec : Nat)
    (h1 : art18_hearingTimely hHear = true) (h2 : art22_decisionTimely dDec = true) :
    (hHear + 23) / 24 + dDec ≤ 7 ∧ (hHear + 23) / 24 + dDec < art30_cap .noAppeal := by
  simp [art18_hearingTimely, art22_decisionTimely, art30_cap] at *; omega

/-! ## Art. 31 -/

/-- Source: Lei 65/2003 [decreto] art. 31 n.º 1 n.º 3 (vigor 1900-01-01). Deferral (or temporary surrender) only
after a decision to execute, for prosecution in Portugal or to serve a final Portuguese sentence. -/
def art31_mayDefer (decidedToExecute prosecutionInPT finalSentenceInPT : Bool) : Bool :=
  decidedToExecute && (prosecutionInPT || finalSentenceInPT)

/-- Source: Lei 65/2003 [decreto] art. 31 n.º 2 (vigor 1900-01-01). When the reasons cease a new date is agreed and
surrender takes place within 10 days (the text names no trigger; read as from the cessation). -/
def art31_surrenderTimely (days : Nat) : Bool := decide (days ≤ 10)

end Law.Acts.Lei_65_2003.P007
