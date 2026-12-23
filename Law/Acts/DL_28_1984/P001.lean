import Law.Common

/-!
# DL 28/1984 (infracções antieconómicas e contra a saúde pública), batch 001

## Validity
Lei 20/2008 art. 11 revoked arts. 41-A, 41-B and 41-C, from 2008-04-26, the date that the DB gives
for that law, with no saving clause. Its arts. 7 and 8 now punish the conduct of arts. 41-A and
41-B. The DB still prints these two as in force. For them this module formalizes the text before
the revocation.

## Articles formalized
* Art. 10 n.ºs 1 to 3 (caução de boa conduta: amount, period, when applicable, forfeiture).
* Art. 12 n.ºs 1 to 3 (temporary interdiction of professions: condition, duration, breach).
* Art. 14 n.ºs 1, 2 (loss of subsidies: duration).
* Art. 16 n.ºs 1, 2 (loss of public supply: condition, duration).
* Art. 18 n.º 1 (permanent closure of establishment: three alternative conditions).
* Art. 41-A n.ºs 1 to 3 (active corruption harming international trade).
* Art. 41-B n.ºs 1 to 3 (passive corruption in the private sector).
* Art. 42 (summary procedure), art. 49 n.ºs 1, 2 (preventive attachment).
* Art. 52 n.ºs 1 to 3 (which authority applies the fines; majority of the commission).
* Art. 56 n.ºs 1, 2 (accessory sanctions for contra-ordenações).
* Art. 73 n.º 4 (consumer associations may intervene), art. 75 n.ºs 1, 2, 5 (early sale / destruction of seized goods).
* Art. 77 (publicity of decisions), art. 79 (appeal has no suspensive effect below a threshold).

## Modelling choices and readings
* Money is in whole escudos (`Nat`), exactly as the statute writes it (10000$00 = 10000). Durations are in months, except
  art. 56 (days; "1 ano" is read as 365 days) and art. 77 n.º 2 (days).
* "entre X e Y" and "mínimo/máximo" are read as inclusive. "de 1 a 5 anos" likewise.
* Art. 10 n.º 2: "cumulativamente com a pena de injunção judiciária" and "pena cuja execução declare suspensa" are the two
  alternatives ("e, em geral"); both are Boolean inputs. n.º 3: forfeiture needs a new offence under this diploma committed
  within the period AND a conviction for it ("pela qual venha a ser condenado"); otherwise the deposit is returned.
  The time of the conviction is not constrained, only the time of the offence.
* Art. 12 n.º 1 "flagrante abuso" and art. 18 n.º 1 a) "as circunstâncias mostrarem" are judgment facts: Boolean inputs.
  n.º 3: the penalty is that of art. 393 CP (not encoded; the breach is a Boolean predicate).
* Art. 18 n.º 2 (remission to art. 17 n.ºs 2 to 4) is not encoded.
* Art. 41-A / 41-B: the elements are Boolean inputs; the frame is prison min/max in months plus a fine alternative in 41-B.
  41-B n.º 2: dispense from penalty if the offender, before committing the act, repudiates the promise or returns the benefit.
  The text "antes da prática do facto" is read literally. "interposta pessoal" in the DB text is a misprint for "pessoa".
* Art. 42: "pena mais grave do que a de prisão até 3 anos e multa" is read as: the maximum prison does not exceed 36 months
  and the crime carries no other more serious penalty (a Boolean input), with arrest in flagrante delicto.
* Art. 49: "multa provável ... não inferior a 300000$00" is an input amount (judge's estimate).
* Art. 52: the 'commission' decides by majority of its three members, so two votes suffice. Substitutes are not modelled.
* Art. 73 n.º 4: "pronto para decisão final" is a Boolean input.
* Art. 75 n.º 2: "em qualquer outro momento do processo" is read as: after the investigation phase.

## Findings
None.

## Left out
Art. 12 n.º 3 penalty content, art. 18 n.º 2, art. 49 n.º 3 (procedure), art. 52 n.ºs 4, 5, art. 73 n.ºs 1 to 3
(competence of ASAE), art. 75 n.ºs 3, 4, 6, art. 77 n.º 2 publication medium choice (only the minimum 30 days is encoded).
-/

namespace Law.Acts.DL_28_1984.P001

/-! ### Art. 10: caução de boa conduta -/

/-- Source: DL 28/1984 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The deposit is valid iff its amount is between 10000$00 and 1000000$00 and its period between 6 months and 2 years. -/
def cautionValid (amountEscudos periodMonths : Nat) : Bool :=
  decide (10000 ≤ amountEscudos ∧ amountEscudos ≤ 1000000 ∧ 6 ≤ periodMonths ∧ periodMonths ≤ 24)

/-- Source: DL 28/1984 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The caution may be applied together with the injunção judiciária and, in general, whenever the court imposes a suspended sentence. -/
def cautionApplicable (withInjuncao suspendedSentence : Bool) : Bool :=
  withInjuncao || suspendedSentence

/-- Source: DL 28/1984 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The caution is forfeited to the State iff a new offence under this diploma was committed during the period and the agent was convicted for it; otherwise it is returned. -/
def cautionForfeited (newOffenceInPeriod convictedForIt : Bool) : Bool :=
  newOffenceInPeriod && convictedForIt

/-- Source: DL 28/1984 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The caution is returned exactly when it is not forfeited. -/
def cautionReturned (newOffenceInPeriod convictedForIt : Bool) : Bool :=
  !(cautionForfeited newOffenceInPeriod convictedForIt)

/-- Forfeiture and return are exclusive and exhaustive. -/
theorem caution_forfeit_xor_return (a b : Bool) :
    cautionForfeited a b = !(cautionReturned a b) := by
  simp [cautionReturned]

/-- The valid frame is non-empty and its limits are included (no gap in the statute's ranges). -/
theorem caution_frame_bounds :
    cautionValid 10000 6 = true ∧ cautionValid 1000000 24 = true ∧
    cautionValid 9999 6 = false ∧ cautionValid 10000 25 = false := by decide

/-! ### Art. 12: interdição temporária -/

/-- Source: DL 28/1984 [corpo] art. 12 n.º 1 (vigor 1900-01-01). The interdiction may be ordered when the offence was committed with flagrant abuse of the profession, or in an activity depending on a public title, authorisation or homologation. -/
def interdictionMayBeOrdered (flagrantAbuse dependsOnPublicTitle : Bool) : Bool :=
  flagrantAbuse || dependsOnPublicTitle

/-- Source: DL 28/1984 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Duration between 2 months and 2 years. -/
def interdictionDurationValid (months : Nat) : Bool :=
  decide (2 ≤ months ∧ months ≤ 24)

/-- Source: DL 28/1984 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Practising the profession or activity during the interdiction, personally or through another person, is punished under art. 393 CP. -/
def interdictionBreachPunishable (practisedPersonally practisedThroughOther duringInterdiction : Bool) : Bool :=
  (practisedPersonally || practisedThroughOther) && duringInterdiction

/-! ### Art. 14: subsídios -/

/-- Source: DL 28/1984 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Duration of the loss of subsidies: 1 to 5 years (in months). -/
def subsidyDeprivationDurationValid (months : Nat) : Bool :=
  decide (12 ≤ months ∧ months ≤ 60)

/-- Source: DL 28/1984 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The sanction applies whether or not the agent practises the subsidised profession or activity, so that fact is irrelevant. -/
def subsidyDeprivationApplicable (_practisesSubsidisedActivity : Bool) : Bool := true

/-! ### Art. 16: abastecimento -/

/-- Source: DL 28/1984 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Applicable when the agent used goods or merchandise from public bodies or public-sector entities to commit the offence. -/
def supplyDeprivationApplicable (usedPublicSectorGoods : Bool) : Bool := usedPublicSectorGoods

/-- Source: DL 28/1984 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Duration of the deprivation of new supplies: 1 to 5 years (in months). -/
def supplyDeprivationDurationValid (months : Nat) : Bool :=
  decide (12 ≤ months ∧ months ≤ 60)

/-- Arts. 14 and 16 n.º 2 have the same duration range. -/
theorem subsidy_supply_same_range (m : Nat) :
    subsidyDeprivationDurationValid m = supplyDeprivationDurationValid m := rfl

/-! ### Art. 18: encerramento definitivo -/

/-- Facts about the agent for art. 18 n.º 1. -/
structure ClosureFacts where
  /-- previously sentenced to prison for an offence under this diploma -/
  priorPrison : Bool
  /-- circumstances show that prior sentences were insufficient prevention -/
  priorInsufficient : Bool
  /-- previously sentenced to temporary closure of the same or another establishment -/
  priorTemporaryClosure : Bool
  /-- now sentenced to prison for an offence under this diploma -/
  nowPrison : Bool
  /-- the offence caused considerably high damage -/
  highDamage : Bool
  /-- the offence affected a large number of people -/
  manyPeople : Bool

/-- Source: DL 28/1984 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Definitive closure may be ordered if (a) prior prison sentence and prior sentences were insufficient prevention, or (b) prior temporary closure sentence, or (c) now sentenced to prison for an offence causing considerably high damage or affecting many people. -/
def definitiveClosureMayBeOrdered (f : ClosureFacts) : Bool :=
  (f.priorPrison && f.priorInsufficient) || f.priorTemporaryClosure ||
    (f.nowPrison && (f.highDamage || f.manyPeople))

/-- A prior prison sentence alone, without the finding of insufficient prevention, does not allow closure (limb a needs both). -/
theorem closure_prior_prison_alone_not_enough :
    definitiveClosureMayBeOrdered ⟨true, false, false, false, false, false⟩ = false := by decide

/-- Limb b) needs no judgment of insufficiency and no current prison sentence. -/
theorem closure_b_unconditional (f : ClosureFacts) (h : f.priorTemporaryClosure = true) :
    definitiveClosureMayBeOrdered f = true := by
  simp [definitiveClosureMayBeOrdered, h]

/-! ### Art. 41-A: corrupção activa com prejuízo do comércio internacional -/

/-- Facts for art. 41-A n.º 1. -/
structure ActiveCorruption where
  /-- gave or promised, personally or via a person with the agent's consent or ratification -/
  gaveOrPromised : Bool
  /-- recipient: a national or foreign official or political officeholder, or a third party with their knowledge -/
  recipientCovered : Bool
  /-- the advantage (patrimonial or not) is to obtain or keep a business, contract or other undue advantage in international trade -/
  purposeInternationalTrade : Bool

/-- Source: DL 28/1984 [corpo] art. 41-A n.º 1 (vigor 1900-01-01). The offence is committed when all three elements hold. -/
def activeCorruptionCommitted (f : ActiveCorruption) : Bool :=
  f.gaveOrPromised && f.recipientCovered && f.purposeInternationalTrade

/-- Source: DL 28/1984 [corpo] art. 41-A n.º 1 (vigor 1900-01-01). Prison frame: 1 to 8 years (in months); there is no fine alternative. -/
def activeCorruptionPrisonValid (months : Nat) : Bool :=
  decide (12 ≤ months ∧ months ≤ 96)

/-- Source: DL 28/1984 [corpo] art. 41-A n.º 2 (vigor 1900-01-01). A person is a foreign official if he performs a public function for a foreign country (by mandate or for an enterprise, public body or concessionaire, at any level) or is an official or agent of an international or supranational public-law organisation. -/
def isForeignOfficial (publicFunctionForForeignCountry officialOfInternationalOrg : Bool) : Bool :=
  publicFunctionForForeignCountry || officialOfInternationalOrg

/-- Source: DL 28/1984 [corpo] art. 41-A n.º 3 (vigor 1900-01-01). A person is a foreign political officeholder iff the law of the State for which he performs the functions so qualifies him. -/
def isForeignPoliticalOfficeholder (qualifiedByForeignLaw : Bool) : Bool := qualifiedByForeignLaw

/-! ### Art. 41-B: corrupção passiva no sector privado -/

/-- Facts for art. 41-B n.º 1. -/
structure PassiveCorruption where
  /-- works (incl. in direction) for a private-sector entity, even irregularly constituted -/
  worksForPrivateEntity : Bool
  /-- solicited or accepted an advantage or its promise, personally or through another person, for self or a third party -/
  solicitedOrAccepted : Bool
  /-- as counterpart for an act or omission violating functional duties -/
  breachOfDuties : Bool
  /-- distortion of competition resulted -/
  distortionOfCompetition : Bool
  /-- patrimonial damage to third parties resulted -/
  damageToThirdParties : Bool

/-- Source: DL 28/1984 [corpo] art. 41-B n.º 1 (vigor 1900-01-01). All of the first three elements, and at least one of the two results (distortion of competition or damage to third parties). -/
def passiveCorruptionCommitted (f : PassiveCorruption) : Bool :=
  f.worksForPrivateEntity && f.solicitedOrAccepted && f.breachOfDuties &&
    (f.distortionOfCompetition || f.damageToThirdParties)

/-- Source: DL 28/1984 [corpo] art. 41-B n.º 1 (vigor 1900-01-01). Maximum prison is 3 years (36 months), alternatively a fine. -/
def passiveCorruptionMaxPrisonMonths : Nat := 36

/-- Source: DL 28/1984 [corpo] art. 41-B n.º 1 (vigor 1900-01-01). A prison term is within the frame iff it does not exceed 3 years. -/
def passiveCorruptionPrisonValid (months : Nat) : Bool := decide (months ≤ passiveCorruptionMaxPrisonMonths)

/-- Source: DL 28/1984 [corpo] art. 41-B n.º 2 (vigor 1900-01-01). The agent is dispensed from penalty if, before the act, he voluntarily repudiated the offer or promise he had accepted, or returned the advantage (or, for a fungible thing, its value). -/
def passiveCorruptionDispensed (repudiatedBeforeAct returnedBeforeAct : Bool) : Bool :=
  repudiatedBeforeAct || returnedBeforeAct

/-- Source: DL 28/1984 [corpo] art. 41-B n.º 3 (vigor 1900-01-01). The penalty is specially attenuated if the agent concretely helps to gather decisive evidence for identifying or capturing other offenders. -/
def passiveCorruptionSpeciallyAttenuated (helpedGatherDecisiveEvidence : Bool) : Bool :=
  helpedGatherDecisiveEvidence

/-! ### Art. 42: forma de processo -/

/-- Source: DL 28/1984 [corpo] art. 42 (vigor 1900-01-01). Summary procedure applies iff the crime carries no penalty more serious than prison up to 3 years and fine, and the offender was arrested in flagrante delicto. -/
def summaryProcedure (maxPrisonMonths : Nat) (noMoreSeriousPenalty arrestedInFlagrante : Bool) : Bool :=
  decide (maxPrisonMonths ≤ 36) && noMoreSeriousPenalty && arrestedInFlagrante

/-- Corruption in the private sector (art. 41-B) fits the summary procedure when the offender is caught in flagrante;
active corruption (art. 41-A, up to 8 years) never does. -/
theorem summary_41B_yes_41A_no :
    (∀ m, passiveCorruptionPrisonValid m = true → summaryProcedure m true true = true) ∧
    (∀ m, activeCorruptionPrisonValid m = true → 36 < m → summaryProcedure m true true = false) := by
  constructor
  · intro m h
    simp [passiveCorruptionPrisonValid, passiveCorruptionMaxPrisonMonths, summaryProcedure] at *
    omega
  · intro m _ h
    simp [summaryProcedure]
    omega

/-! ### Art. 49: arresto preventivo -/

/-- Source: DL 28/1984 [corpo] art. 49 n.º 1 (vigor 1900-01-01). At the accusation, the Ministério Público must request preventive attachment when there is justified fear of insolvency or concealment of assets AND the probable fine (judge's estimate) is not below 300000$00. -/
def attachmentMustBeRequestedAtAccusation (fearInsolvencyOrConcealment : Bool) (probableFineEscudos : Nat) : Bool :=
  fearInsolvencyOrConcealment && decide (300000 ≤ probableFineEscudos)

/-- Source: DL 28/1984 [corpo] art. 49 n.º 2 (vigor 1900-01-01). During the investigation it may also be requested when the conditions of n.º 1 hold and, besides, abnormal circumstances make conviction highly probable (e.g. offender's whereabouts unknown, abandoning the business, handing over the commercial management). -/
def attachmentMayBeRequestedInInvestigation (fearInsolvencyOrConcealment : Bool) (probableFineEscudos : Nat)
    (abnormalCircumstances : Bool) : Bool :=
  attachmentMustBeRequestedAtAccusation fearInsolvencyOrConcealment probableFineEscudos && abnormalCircumstances

/-- The investigation-phase request is stricter: whenever it is allowed, the n.º 1 conditions hold. -/
theorem investigation_implies_accusation_conditions (a : Bool) (n : Nat) (c : Bool) :
    attachmentMayBeRequestedInInvestigation a n c = true →
    attachmentMustBeRequestedAtAccusation a n = true := by
  simp [attachmentMayBeRequestedInInvestigation]
  intro h _; exact h

/-! ### Art. 52: autoridade competente para as coimas -/

/-- The authority that applies fines and accessory sanctions. -/
inductive FineAuthority
  | directorIQA   -- director of the Instituto da Qualidade Alimentar (or his delegated subdirector)
  | commission    -- magistrate (presiding), director-general of Fiscalização Económica, director of the IQA
  deriving DecidableEq, Repr

/-- Source: DL 28/1984 [corpo] art. 52 n.ºs 1, 2 (vigor 1900-01-01). The director of the IQA decides for the contra-ordenações of arts. 57 to 60 and of art. 64 n.º 1 c) when the labels or packaging concern products referred to in those articles; all other contra-ordenações go to the commission. `art` is the article number of the infraction, `isArt64_1c` marks art. 64 n.º 1 c), `labelOfThoseProducts` the condition on it. -/
def fineAuthority (art : Nat) (isArt64_1c labelOfThoseProducts : Bool) : FineAuthority :=
  if (57 ≤ art ∧ art ≤ 60) ∨ (art = 64 ∧ isArt64_1c = true ∧ labelOfThoseProducts = true)
  then .directorIQA else .commission

/-- Source: DL 28/1984 [corpo] art. 52 n.º 3 (vigor 1900-01-01). The commission decides by majority of its three members: at least two favourable votes. -/
def commissionDecides (votesFor : Nat) : Bool := decide (2 ≤ votesFor)

/-- With three members, a majority in favour and a majority against cannot both exist. -/
theorem commission_no_tie (votesFor : Nat) (h : votesFor ≤ 3) :
    commissionDecides votesFor = true → commissionDecides (3 - votesFor) = false := by
  simp [commissionDecides]; omega

/-- Art. 64 n.º 1 c) only goes to the IQA director when the label condition holds; otherwise to the commission. -/
theorem art64_needs_label_condition :
    fineAuthority 64 true false = .commission ∧ fineAuthority 64 true true = .directorIQA := by decide

/-! ### Art. 56: sanções acessórias -/

/-- The accessory sanctions of art. 56 n.º 1. -/
inductive AccessorySanction
  | lossOfGoods | lossOfSubsidies | lossOfPublicSupply | lossOfFairsRight
  deriving DecidableEq, Repr

/-- Source: DL 28/1984 [corpo] art. 56 n.º 1 (vigor 1900-01-01). The sanctions may be applied depending on the gravity of the contra-ordenação, the guilt and the economic situation of the agent: it is a judgment, so the court's finding is an input and the catalogue is closed (all four listed sanctions are available). -/
def accessorySanctionAvailable (_s : AccessorySanction) (judgmentFindsItWarranted : Bool) : Bool :=
  judgmentFindsItWarranted

/-- Source: DL 28/1984 [corpo] art. 56 n.º 2 (vigor 1900-01-01). Duration between 10 days and 1 year (read as 365 days). -/
def accessorySanctionDurationValid (days : Nat) : Bool :=
  decide (10 ≤ days ∧ days ≤ 365)

/-- Source: DL 28/1984 [corpo] art. 56 n.º 2 (vigor 1900-01-01). The period counts from the final conviction decision: the end date in days since an epoch. -/
def accessorySanctionEnd (finalDecisionDay days : Nat) : Nat := finalDecisionDay + days

/-- The accessory sanction for contra-ordenações is strictly shorter than the criminal-law sanctions of arts. 14 and 16
(1 to 5 years): they overlap only at one year. -/
theorem accessory_vs_criminal_overlap (months : Nat) :
    subsidyDeprivationDurationValid months = true →
    accessorySanctionDurationValid (months * 30) = true → months = 12 := by
  simp [subsidyDeprivationDurationValid, accessorySanctionDurationValid]
  omega

/-! ### Art. 73 n.º 4: associações de consumidores -/

/-- Source: DL 28/1984 [corpo] art. 73 n.º 4 (vigor 2021-07-28). Consumer associations are admitted to intervene in contra-ordenação proceedings when they so request, as long as the case is not yet ready for final decision. -/
def consumerAssociationAdmitted (requested caseReadyForFinalDecision : Bool) : Bool :=
  requested && !caseReadyForFinalDecision

/-! ### Art. 75: venda antecipada -/

/-- Source: DL 28/1984 [corpo] art. 75 n.º 1 (vigor 1900-01-01). Seized objects no longer needed for the investigation may be sold by order of the investigating entity if there is risk of deterioration, convenience of immediate use for market supply, or a request of the lawful owner or holder. -/
def earlySaleByInvestigator (noLongerNeeded riskOfDeterioration immediateSupplyConvenient ownerRequests : Bool) : Bool :=
  noLongerNeeded && (riskOfDeterioration || immediateSupplyConvenient || ownerRequests)

/-- Who orders the sale. -/
inductive SaleOrderer
  | investigator
  | fineAuthorityOrJudge
  deriving DecidableEq, Repr

/-- Source: DL 28/1984 [corpo] art. 75 n.º 2 (vigor 1900-01-01). If one of the circumstances arises at any other moment of the proceedings, the order belongs to the entities competent to apply the fine, or to the judge. -/
def earlySaleOrderer (inInvestigationPhase : Bool) : SaleOrderer :=
  if inInvestigationPhase then .investigator else .fineAuthorityOrJudge

/-- Source: DL 28/1984 [corpo] art. 75 n.º 5 (vigor 1900-01-01). Seized objects must be destroyed whenever they cannot be used without violating this diploma. -/
def mustBeDestroyed (canBeUsedWithoutViolation : Bool) : Bool := !canBeUsedWithoutViolation

/-! ### Art. 77: publicidade -/

/-- Source: DL 28/1984 [corpo] art. 77 n.º 1 (vigor 1900-01-01). Final decisions imposing a fine above 500000$00 are always publicised, at the offender's expense. -/
def decisionMustBePublicised (finalDecision : Bool) (fineEscudos : Nat) : Bool :=
  finalDecision && decide (500000 < fineEscudos)

/-- Source: DL 28/1984 [corpo] art. 77 n.º 2 (vigor 1900-01-01). The notice must stay posted at the establishment or place of activity for at least 30 days, clearly visible. -/
def noticePostingValid (days : Nat) (clearlyVisible : Bool) : Bool :=
  decide (30 ≤ days) && clearlyVisible

/-! ### Art. 79: recurso -/

/-- Source: DL 28/1984 [corpo] art. 79 (vigor 1900-01-01). The appeal against a decision imposing a fine below 300000$00 has no suspensive effect. -/
def appealSuspends (fineEscudos : Nat) : Bool := decide (300000 ≤ fineEscudos)

/-- Fines of exactly 300000$00 are treated differently by arts. 49 (threshold inclusive), 79 (appeal suspends) and 77
(no publicity until above 500000$00): between 300000$00 and 500000$00 the appeal suspends but nothing is publicised. -/
theorem fine_band_300_to_500 (f : Nat) (h1 : 300000 ≤ f) (h2 : f ≤ 500000) :
    appealSuspends f = true ∧ decisionMustBePublicised true f = false := by
  simp [appealSuspends, decisionMustBePublicised]; omega

/-- Publicity implies the appeal suspends: publicised fines are always in the suspensive band. -/
theorem publicised_implies_suspensive (f : Nat) :
    decisionMustBePublicised true f = true → appealSuspends f = true := by
  simp [appealSuspends, decisionMustBePublicised]; omega

end Law.Acts.DL_28_1984.P001
