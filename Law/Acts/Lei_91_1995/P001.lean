import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 91/1995 (AUGI): reconversion process, joint administration, assembly, licensing, court division

## Articles formalized
* 7 (legalização de construções): n.º 1 and 3 (when legalization is possible), n.º 4 (habitability condition and
  halved setbacks with a 1,5 m floor), n.º 6 (presumed date of construction), n.º 9 (standing), n.º 8 (no indemnity).
* 8 (administração conjunta): n.º 2 organs, n.º 3 who may start it, n.º 4 new constitutive assembly,
  n.º 5 single administrator for AUGI with at most 15 interested persons.
* 9 (composição da assembleia): n.º 1 and 2 who has a seat, n.º 3 certificate (30 days), n.º 7 (15 days notice of transfer).
* 11 (convocação): n.º 1 (5 % of the votes), n.º 3, 4, 5, 7 (formalities and minimum notice).
* 12 (funcionamento): n.º 2 (absolute majority), n.º 3 (written vote), n.º 6 (15 days publication), n.º 8 (60 days to challenge).
* 16 (destituição): n.º 1 and 2.
* 16-B (comissão de fiscalização): n.º 1 list of matters, n.º 2 majority with casting vote, n.º 3 (30 days, silence is approval).
* 16-C (gestão financeira): n.º 2 (start of interest), n.º 4 (no penalty clauses), n.º 1 and 5.
* 17 (cessação): n.º 1 and 2.
* 19 (apreciação liminar), 22 (vistoria), 23 (construções posteriores), 24 (deliberação sobre o loteamento),
  27 (caução), 28 (publicidade), 30 (registo predial, 15 % tolerance), 35 (alteração do processo), 41 (processo judicial
  de divisão), 43 (tornas), 44 (obrigações fiscais), 45 (loteadores ilegais), 48 (áreas insusceptíveis), 54 (medidas
  preventivas), 56-A (informação sobre os processos).

## Modelling choices and readings
* "No prazo de N dias a contar de X" is `X + N days` inclusive (`inDays`). The end passes only in
  the periods to sue; the other ends are nominal. "Seis meses" / "um ano" / "cinco anos" use
  `addMonths`, which clamps the day to the
  last day of the target month (reading: the period ends on the corresponding day, or on the month's last day).
* Arts. 12 n.º 8 and 45 n.ºs 3 and 4: the end of the period to sue passes from a Sunday, a holiday
  or the judicial holidays (Código Civil, arts. 279 e) and 296). The other reading: the application
  may be filed during the judicial holidays, so they are not equated to Sundays.
* Judgment facts ("construção em conformidade", "necessidade de demolição urgente", "elementos indispensáveis") are Bool
  inputs. Votes are counted in whole numbers of votes; art. 13 (how votes are computed) is outside the batch.
* Art. 12 n.º 1 refers to the Código Civil rule for condominium assemblies; its numbers are not in the DB text of this act,
  so that rule is an input (`ccRuleMet`).
* Art. 12 n.º 6 does not say what starts the 15 days; the assembly date is used.
* Art. 16-B n.º 2: "maioria dos membros presentes" is read as more than half of those present; the casting vote of the
  president decides an exact half.
* Art. 16-C n.º 2 cites "n.º 5 do artigo 12.º" for the publication of the deliberation; the publication is in n.º 6
  (see the finding). The definition uses the date of the n.º 6 publication.
* Art. 7 n.º 4: reduced setback is half the usual one but never less than 1,5 m (150 cm).

## Findings
* `art16C_n2_crossref_stale`: art. 16-C n.º 2 points to the publication in "n.º 5 do artigo 12.º", but art. 12 n.º 5 only
  deals with who signs the act of the assembly; the publication of the deliberations is n.º 6. Depends on reading the
  reference as a stale numbering (after n.º 5 was inserted into art. 12).

## Left out
* Art. 7 n.º 2, 5, 7, 10; art. 8 n.º 1, 6, 7; art. 9 n.º 4-6; art. 11 n.º 2, 6, 8; art. 12 n.º 1, 4, 5, 7, 9; art. 16 n.º 3;
  art. 16-C n.º 3, 6-8; art. 22 n.º 2; art. 24 n.º 3 b), c); art. 27 n.º 1, 4; art. 30 n.º 2, 3, 5-7; art. 41 n.º 1, 2, 8-13;
  art. 44 n.º 1; art. 48 n.º 4: references to other regimes, the contents of documents, or internal procedure.
-/

namespace Law.Acts.Lei_91_1995.P001

open Law
open Law.Prazos (passaFimEmJuizo)

/-- Last day of a period of `n` days counted from `start`. -/
def deadlineDays (start : Date) (n : Nat) : Date := start.addDays n

/-- `d` is within `n` days of `start` (inclusive). -/
def inDays (start : Date) (n : Nat) (d : Date) : Bool := decide (d ≤ deadlineDays start n)

/-- Add `k` months, clamping the day to the target month's length. -/
def addMonths (d : Date) (k : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + k
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- `d` is within `k` months of `start` (inclusive). -/
def inMonths (start : Date) (k : Nat) (d : Date) : Bool := decide (d ≤ addMonths start k)

/-- Strictly more than half of `total`. -/
def absoluteMajority (favour total : Nat) : Bool := decide (2 * favour > total)

/-! ## Art. 7 -/

/-- Source: Lei 91/1995 [corpo] art. 7 n.º 1 (vigor 2015-07-17). Existing constructions in an AUGI can be legalized only in conformity with, and after the entry into force of, the reconversion instrument. -/
def legalizationTimingOk (instrumentInForce conformsToInstrument : Bool) : Bool :=
  instrumentInForce && conformsToInstrument

/-- Source: Lei 91/1995 [corpo] art. 7 n.º 3 (vigor 2015-07-17). Legalization is possible only if proof is given that the reconversion charges of the lot were paid. -/
def legalizationPaymentOk (proofOfPaymentGiven : Bool) : Bool := proofOfPaymentGiven

/-- Source: Lei 91/1995 [corpo] art. 7 n.º 4 (vigor 2015-07-17). Minimum setback (cm) to a neighbouring lot after reduction: half of the art. 73 RGEU setback, never below 150 cm. -/
def reducedSetbackCm (rgeuSetbackCm : Nat) : Nat := max (rgeuSetbackCm / 2) 150

/-- Source: Lei 91/1995 [corpo] art. 7 n.º 4 (vigor 2015-07-17). A setback `actualCm` is acceptable if it is at least half of the RGEU setback (exact, no rounding) and at least 150 cm. -/
def setbackAcceptable (rgeuSetbackCm actualCm : Nat) : Bool :=
  decide (2 * actualCm ≥ rgeuSetbackCm) && decide (actualCm ≥ 150)

/-- Source: Lei 91/1995 [corpo] art. 7 n.º 4 (vigor 2015-07-17). Legalization is possible even if the rules in force when the work was done were not met, provided the minimum habitability conditions of Portaria 243/84 are met and the setbacks are acceptable. -/
def legalizableDespiteOldRules (habitabilityMet : Bool) (rgeuSetbackCm actualCm : Nat) : Bool :=
  habitabilityMet && setbackAcceptable rgeuSetbackCm actualCm

/-- Source: Lei 91/1995 [corpo] art. 7 n.º 1, 3 and 4 (vigor 2015-07-17). The legalization conditions of these numbers taken together: timing, proof of payment, and (if the work did not meet the old rules) the n.º 4 conditions. -/
def legalizationPossible (instrumentInForce conforms paid meetsOldRules habitability : Bool)
    (rgeuSetbackCm actualCm : Nat) : Bool :=
  legalizationTimingOk instrumentInForce conforms && legalizationPaymentOk paid &&
    (meetsOldRules || legalizableDespiteOldRules habitability rgeuSetbackCm actualCm)

/-- Source: Lei 91/1995 [corpo] art. 7 n.º 6 (vigor 2015-07-17). Presumed date of the construction: the date of its inscription in the matriz, unless the applicant proves another date. -/
def presumedConstructionDate (inscriptionDate : Date) (provenDate : Option Date) : Date :=
  provenDate.getD inscriptionDate

/-- Source: Lei 91/1995 [corpo] art. 7 n.º 8 (vigor 2015-07-17). Demolishing or altering a construction to comply with the reconversion instrument gives no right to indemnity (and is a charge subject to registration). -/
def demolitionIndemnityDue : Bool := false

/-- Source: Lei 91/1995 [corpo] art. 7 n.º 9 (vigor 2015-07-17). The holder of the income of a construction inscribed in the matriz may start the legalization. -/
def mayStartLegalization (holdsIncomeOfInscribedConstruction : Bool) : Bool :=
  holdsIncomeOfInscribedConstruction

/-- When the setback of art. 73 RGEU is under 3 m, the 1,5 m floor of n.º 4 exceeds half of it (and below 1,5 m exceeds the original). -/
theorem art7_floor_exceeds_original (s : Nat) (h : s < 150) : reducedSetbackCm s > s := by
  unfold reducedSetbackCm; omega

/-- The reduction is never more than half for setbacks of 3 m or more. -/
theorem art7_reduced_is_half (s : Nat) (h : 300 ≤ s) : reducedSetbackCm s = s / 2 := by
  unfold reducedSetbackCm; omega

/-! ## Art. 8 -/

/-- Organs of the joint administration (art. 8 n.º 2). -/
inductive Organ
  | assembly | administrationCommittee | supervisoryCommittee
  deriving DecidableEq, Repr

/-- Source: Lei 91/1995 [corpo] art. 8 n.º 2 (vigor 2008-02-21). The organs of the joint administration. -/
def organs : List Organ := [.assembly, .administrationCommittee, .supervisoryCommittee]

/-- Source: Lei 91/1995 [corpo] art. 8 n.º 3 (vigor 2008-02-21). The joint administration is started by any owner or co-owner, or by the câmara municipal, calling the constitutive assembly. -/
def mayStartJointAdministration (isOwnerOrCoOwner isCamara : Bool) : Bool := isOwnerOrCoOwner || isCamara

/-- Source: Lei 91/1995 [corpo] art. 8 n.º 4 (vigor 2008-02-21). Annexation or splitting of AUGI already delimited requires a new constitutive assembly to elect the committees. -/
def newConstitutiveAssemblyRequired (annexedOrSplit : Bool) : Bool := annexedOrSplit

/-- Source: Lei 91/1995 [corpo] art. 8 n.º 5 (vigor 2008-02-21). The powers of the administration committee may be given to a single administrator, by deliberation of the constitutive assembly, when at most 15 interested persons have a seat. -/
def singleAdministratorAllowed (seatedInterested : Nat) (constitutiveAssemblyDeliberated : Bool) : Bool :=
  decide (seatedInterested ≤ 15) && constitutiveAssemblyDeliberated

/-! ## Art. 9 -/

/-- Source: Lei 91/1995 [corpo] art. 9 n.º 1 and 2 (vigor 2003-08-28). Seats for one parcel: the registered owner sits unless a construction owner (construction duly reported in the matriz) or a promissory buyer with tradição exists, who take the seat in his place. -/
structure Parcel where
  registeredOwnerExists : Bool
  constructionOwnerReported : Bool
  promissoryBuyerWithTradition : Bool

/-- Source: Lei 91/1995 [corpo] art. 9 n.º 1 and 2 (vigor 2003-08-28). The registered owner has a seat only if nobody takes it in his place. -/
def registeredOwnerSeated (p : Parcel) : Bool :=
  p.registeredOwnerExists && !(p.constructionOwnerReported || p.promissoryBuyerWithTradition)

/-- Source: Lei 91/1995 [corpo] art. 9 n.º 2 (vigor 2003-08-28). The owner of a construction duly reported in the matriz has a seat. -/
def constructionOwnerSeated (p : Parcel) : Bool := p.constructionOwnerReported

/-- Source: Lei 91/1995 [corpo] art. 9 n.º 2 (vigor 2003-08-28). A promissory buyer of a parcel, if there was tradição, has a seat. -/
def promissoryBuyerSeated (p : Parcel) : Bool := p.promissoryBuyerWithTradition

/-- Source: Lei 91/1995 [corpo] art. 9 n.º 3 (vigor 2003-08-28). The registry certificate is due free of charge within 30 days of the request. -/
def certificateInTime (request issued : Date) : Bool := inDays request 30 issued

/-- Source: Lei 91/1995 [corpo] art. 9 n.º 3 (vigor 2003-08-28). Who may request the certificate: any owner, co-owner or the câmara. -/
def mayRequestCertificate (isOwner isCoOwner isCamara : Bool) : Bool := isOwner || isCoOwner || isCamara

/-- Source: Lei 91/1995 [corpo] art. 9 n.º 7 (vigor 2003-08-28). A person who transferred his right inter vivos must notify the administration committee in writing within 15 days; otherwise he answers for the damages caused. -/
def liableForOmittedNotice (transfer notice : Date) (noticeGiven : Bool) : Bool :=
  !(noticeGiven && inDays transfer 15 notice)

/-- When a parcel has a reported construction owner, the registered owner is displaced (never both seated by his own title). -/
theorem art9_registered_displaced (p : Parcel) (h : p.constructionOwnerReported = true) :
    registeredOwnerSeated p = false := by
  simp [registeredOwnerSeated, h]

/-! ## Art. 11 -/

/-- Source: Lei 91/1995 [corpo] art. 11 n.º 1 (vigor 2003-08-28). A group of owners may call the assembly if it holds at least 5 % of the total votes. -/
def groupMayConvene (groupVotes totalVotes : Nat) : Bool := decide (100 * groupVotes ≥ 5 * totalVotes)

/-- Source: Lei 91/1995 [corpo] art. 11 n.º 4 and 7 (vigor 2003-08-28). Minimum notice in days: 15, or 30 for the constitutive assembly. -/
def minNoticeDays (constitutive : Bool) : Nat := if constitutive then 30 else 15

/-- Source: Lei 91/1995 [corpo] art. 11 n.º 4 and 7 (vigor 2003-08-28). The notice is sent at least `minNoticeDays` before the meeting. -/
def noticeSufficient (constitutive : Bool) (sent meeting : Date) : Bool :=
  decide (sent.addDays (minNoticeDays constitutive) ≤ meeting)

/-- Facts of a convocation (art. 11). -/
structure Convocation where
  constitutive : Bool
  sent : Date
  meeting : Date
  byRegisteredPost : Bool
  withReceiptNotice : Bool
  postedAtJunta : Bool
  publishedNationalPaper : Bool
  statesDateTimePlaceAgenda : Bool
  statesMadeUnderThisLaw : Bool

/-- Source: Lei 91/1995 [corpo] art. 11 n.º 2, 3, 4, 5 and 7 (vigor 2003-08-28). The convocation is valid: registered post, posted at the junta and published in a national paper, minimum notice, required contents, and for the constitutive assembly also the receipt notice. -/
def convocationValid (c : Convocation) : Bool :=
  c.byRegisteredPost && c.postedAtJunta && c.publishedNationalPaper &&
  noticeSufficient c.constitutive c.sent c.meeting &&
  c.statesDateTimePlaceAgenda && c.statesMadeUnderThisLaw &&
  (!c.constitutive || c.withReceiptNotice)

/-- The constitutive assembly needs strictly more notice (30 days) than an ordinary one (15 days). -/
theorem art11_constitutive_stricter : minNoticeDays false < minNoticeDays true := by decide

/-! ## Art. 12 -/

/-- Source: Lei 91/1995 [corpo] art. 12 n.º 2 (vigor 2008-02-21). Deliberations on art. 10 n.º 2 h) and j) need an absolute majority of the total votes; others follow the Código Civil condominium rule (`ccRuleMet`, an input). -/
def deliberationApproved (isHorJ : Bool) (favour total : Nat) (ccRuleMet : Bool) : Bool :=
  if isHorJ then absoluteMajority favour total else ccRuleMet

/-- Source: Lei 91/1995 [corpo] art. 12 n.º 3 (vigor 2008-02-21). A written vote until the start of the meeting is admitted only if the convocation contains the full text of the concrete proposal and the signature is notarially recognised. -/
def writtenVoteValid (beforeStart fullTextInConvocation notarised : Bool) : Bool :=
  beforeStart && fullTextInConvocation && notarised

/-- Source: Lei 91/1995 [corpo] art. 12 n.º 6 (vigor 2008-02-21). Publication of the deliberations within 15 days (from the assembly, a reading) is compulsory unless all persons entitled to sit were present or represented. -/
def publicationRequired (allPresentOrRepresented : Bool) : Bool := !allPresentOrRepresented

/-- Source: Lei 91/1995 [corpo] art. 12 n.º 6 (vigor 2008-02-21). The publication is in time if made within 15 days of the assembly. -/
def publicationInTime (assembly publication : Date) : Bool := inDays assembly 15 publication

/-- Last day to challenge a deliberation in court: 60 days from the assembly if the challenger was
present, otherwise 60 days from the publication.
Source: Lei 91/1995 [corpo] art. 12 n.º 8 (vigor 2008-02-21). -/
def challengeDeadline (assembly publication : Date) (wasPresent : Bool) : Date :=
  passaFimEmJuizo (deadlineDays (if wasPresent then assembly else publication) 60)

/-- The sixty days end on 1 August 2025, in the judicial holidays. -/
example : challengeDeadline ⟨2025, 6, 2⟩ ⟨2025, 6, 12⟩ true = ⟨2025, 9, 1⟩ := by decide +kernel

/-- Source: Lei 91/1995 [corpo] art. 12 n.º 8 (vigor 2008-02-21). May challenge: any interested person who did not approve the deliberation, within the deadline. -/
def mayChallenge (interested approved : Bool) (assembly publication today : Date) (wasPresent : Bool) : Bool :=
  interested && !approved && decide (today ≤ challengeDeadline assembly publication wasPresent)

/-- Two disjoint groups cannot both hold an absolute majority. -/
theorem art12_majority_exclusive (f1 f2 total : Nat) (h : f1 + f2 ≤ total) :
    ¬ (absoluteMajority f1 total = true ∧ absoluteMajority f2 total = true) := by
  unfold absoluteMajority
  simp only [decide_eq_true_eq]
  omega

/-! ## Art. 16 -/

/-- Source: Lei 91/1995 [corpo] art. 16 n.º 1 and 2 (vigor 2015-07-17). The administration committee is validly dismissed if there was a breach of duties, the assembly was expressly convened for it, an absolute majority of the total votes approves, and a new committee is elected at the same act. -/
def dismissalValid (breach convenedExpressly : Bool) (favour total : Nat) (newCommitteeElected : Bool) : Bool :=
  breach && convenedExpressly && absoluteMajority favour total && newCommitteeElected

/-! ## Art. 16-B -/

/-- Matters on which the supervisory committee gives an opinion (art. 16-B n.º 1). -/
inductive Matter
  | budgetsForWorks | annualAccounts | finalAccounts | mapsAndFormulas | otherRequested
  deriving DecidableEq, Repr

/-- Source: Lei 91/1995 [corpo] art. 16-B n.º 1 (vigor 2003-08-28). The matters on which the committee gives an opinion (the last only when requested by the administration committee or the assembly). -/
def opinionMatters : List Matter :=
  [.budgetsForWorks, .annualAccounts, .finalAccounts, .mapsAndFormulas, .otherRequested]

/-- Source: Lei 91/1995 [corpo] art. 16-B n.º 2 (vigor 2003-08-28). An opinion is approved by a majority of the members present; the president has the casting vote (decides an exact half). -/
def opinionApproved (favour present : Nat) (presidentFavours : Bool) : Bool :=
  decide (2 * favour > present) || (decide (2 * favour = present) && presidentFavours)

/-- Source: Lei 91/1995 [corpo] art. 16-B n.º 3 (vigor 2003-08-28). Outcome of a request for an opinion: an opinion issued within 30 days counts as issued; if no opinion is issued by the deadline the omission is a favourable opinion; before that it is pending. -/
def opinionOutcome (request : Date) (issued : Option (Date × Bool)) (today : Date) : Option Bool :=
  match issued with
  | some (d, fav) => if inDays request 30 d then some fav else if inDays request 30 today then none else some true
  | none => if inDays request 30 today then none else some true

/-- The president's casting vote matters only when exactly half of those present are in favour. -/
theorem art16B_casting_vote_only_on_tie (favour present : Nat) (h : 2 * favour ≠ present) :
    opinionApproved favour present true = opinionApproved favour present false := by
  unfold opinionApproved
  simp [h]

/-- Silence after the deadline is favourable. -/
theorem art16B_silence_favourable (request today : Date) (h : inDays request 30 today = false) :
    opinionOutcome request none today = some true := by
  simp [opinionOutcome, h]

/-! ## Art. 16-C -/

/-- Source: Lei 91/1995 [corpo] art. 16-C n.º 1 (vigor 2015-07-17). Contributions are provisions or advances until the final accounts are approved. -/
def contributionIsProvisional (finalAccountsApproved : Bool) : Bool := !finalAccountsApproved

/-- Source: Lei 91/1995 [corpo] art. 16-C n.º 2 (vigor 2015-07-17). Interest at the legal rate runs from the delivery date fixed in the maps, but never before 30 days after the publication of the approving deliberation. -/
def interestStart (deliveryDate publication : Date) : Date :=
  if deliveryDate ≤ publication.addDays 30 then publication.addDays 30 else deliveryDate

/-- Source: Lei 91/1995 [corpo] art. 16-C n.º 2 (vigor 2015-07-17). Days of interest accrued up to `asOf`. -/
def interestDays (deliveryDate publication asOf : Date) : Nat :=
  asOf.toDays - (interestStart deliveryDate publication).toDays

/-- Source: Lei 91/1995 [corpo] art. 16-C n.º 4 (vigor 2015-07-17). Penalty clauses for non-payment of the contributions fixed by this law are not allowed. -/
def penaltyClauseAllowed : Bool := false

/-- Source: Lei 91/1995 [corpo] art. 16-C n.º 5 (vigor 2015-07-17). Interest collected is used in the reconversion and returns to all interested persons in the final accounts. -/
def interestUsedForAllInterested : Bool := true

/-- Interest never starts before the delivery date nor before publication + 30 days. -/
theorem art16C_interest_not_early (delivery publication : Date) :
    delivery ≤ interestStart delivery publication ∧ publication.addDays 30 ≤ interestStart delivery publication := by
  unfold interestStart
  by_cases h : delivery ≤ publication.addDays 30
  · rw [if_pos h]
    exact ⟨h, Nat.le_refl _⟩
  · rw [if_neg h]
    have h' : ¬ delivery.key ≤ (publication.addDays 30).key := h
    exact ⟨Nat.le_refl _, by show (publication.addDays 30).key ≤ delivery.key; omega⟩

/-- Paragraphs of art. 12 as to whether they provide for publication of the deliberations. -/
def art12ParagraphPublishesDeliberations : Nat → Bool
  | 5 => false  -- act signed by those present (approval of the division agreement)
  | 6 => true   -- publication of the deliberations within 15 days
  | _ => false

/-- Finding: art. 16-C n.º 2 refers to the publication "nos termos do n.º 5 do artigo 12.º", but n.º 5 provides no publication; n.º 6 does. -/
theorem art16C_n2_crossref_stale :
    art12ParagraphPublishesDeliberations 5 = false ∧ art12ParagraphPublishesDeliberations 6 = true := by
  decide

/-! ## Art. 17 -/

/-- Source: Lei 91/1995 [corpo] art. 17 n.º 1 (vigor 2003-08-28). The joint administration ends only after definitive reception of the works by the câmara and approval of the final accounts. -/
def jointAdministrationEnds (definitiveReception finalAccountsApproved : Bool) : Bool :=
  definitiveReception && finalAccountsApproved

/-- Source: Lei 91/1995 [corpo] art. 17 n.º 2 (vigor 2003-08-28). The documentation is kept for five years from the assembly approving the final accounts. -/
def documentationKeptUntil (approval : Date) : Date := addMonths approval 60

/-! ## Art. 19 -/

/-- Source: Lei 91/1995 [corpo] art. 19 (vigor 2015-07-17). The câmara may ask, once only and within 15 days of receipt, for missing elements that are indispensable and cannot be supplied ex officio. -/
def preliminaryRequestAllowed (receipt requestDate : Date) (previousRequests : Nat)
    (indispensable cannotSupplyExOfficio : Bool) : Bool :=
  decide (previousRequests = 0) && inDays receipt 15 requestDate && indispensable && cannotSupplyExOfficio

/-! ## Art. 22 -/

/-- Source: Lei 91/1995 [corpo] art. 22 n.º 1 (vigor 2015-07-17). The inspection may be made within 30 days of receipt of the request. -/
def inspectionInTime (receipt inspection : Date) : Bool := inDays receipt 30 inspection

/-- Source: Lei 91/1995 [corpo] art. 22 n.º 3 and 4 (vigor 2015-07-17). The inspection is made by a special commission named by the câmara, with the president of the administration committee present. -/
def inspectionValid (bySpecialCommission presidentPresent : Bool) : Bool :=
  bySpecialCommission && presidentPresent

/-! ## Art. 23 -/

/-- Source: Lei 91/1995 [corpo] art. 23 n.º 1 (vigor 2008-02-21). A construction inspected and not in conformity with the plan must be restored within 30 days of notification. -/
def restorationDeadline (notification : Date) : Date := deadlineDays notification 30

/-- Source: Lei 91/1995 [corpo] art. 23 n.º 3 (vigor 2008-02-21). Restoration is not required only if the interested person proves at the hearing that the work predates the assembly that decided on reconversion. -/
def restorationRequired (conforms : Bool) (provenConstructionDate : Option Date) (assemblyDate : Date) : Bool :=
  !conforms && !(match provenConstructionDate with
                  | some d => decide (d < assemblyDate)
                  | none => false)

/-! ## Art. 24 -/

/-- Source: Lei 91/1995 [corpo] art. 24 n.º 1 (vigor 2015-07-17). The câmara decides within 45 days of receipt of the request. -/
def decisionDeadline (receipt : Date) : Date := deadlineDays receipt 45

/-- Source: Lei 91/1995 [corpo] art. 24 n.º 2 (vigor 2015-07-17). Refusal only for breach of this law, non-conformity with the PMOT, or non-conformity with the AUGI delimitation. -/
def refusalAllowed (breachOfLaw pmotNonConformity delimitationNonConformity : Bool) : Bool :=
  breachOfLaw || pmotNonConformity || delimitationNonConformity

/-- Source: Lei 91/1995 [corpo] art. 24 n.º 3 a) and n.º 4 (vigor 2015-07-17). Term (months) for demolition/alteration must be at least 36, except for urgent demolition reasonedly recognised by the câmara. -/
def demolitionTermValid (termMonths : Nat) (urgentAndReasoned : Bool) : Bool :=
  urgentAndReasoned || decide (36 ≤ termMonths)

/-- Source: Lei 91/1995 [corpo] art. 24 n.º 5 (vigor 2015-07-17). Silence after the deadline is a deferral, with the temporary-maintenance term fixed at three years (36 months). -/
def tacitApproval (receipt : Date) (decision : Option Date) (today : Date) : Bool :=
  match decision with
  | some _ => false
  | none => decide (decisionDeadline receipt < today)

/-- Source: Lei 91/1995 [corpo] art. 24 n.º 5 (vigor 2015-07-17). Term in months fixed by tacit approval. -/
def tacitMoratoriumMonths : Nat := 36

/-- Source: Lei 91/1995 [corpo] art. 24 n.º 6 (vigor 2015-07-17). An unfavourable proposal needs prior hearing of the administration committee for at least 15 days. -/
def hearingValid (unfavourable : Bool) (hearingDays : Nat) : Bool :=
  !unfavourable || decide (15 ≤ hearingDays)

/-- Source: Lei 91/1995 [corpo] art. 24 n.º 7 (vigor 2015-07-17). A favourable proposal is subject to public consultation under municipal regulation. -/
def publicConsultationRequired (favourable : Bool) : Bool := favourable

/-- The term fixed by tacit approval satisfies the minimum of n.º 3 a). -/
theorem art24_tacit_term_meets_minimum : demolitionTermValid tacitMoratoriumMonths false = true := by decide

/-! ## Art. 27 -/

/-- Source: Lei 91/1995 [corpo] art. 27 n.º 3 (vigor 2015-07-17). Without a guarantee as per municipal regulation, the guarantee is a first legal mortgage over all lots. -/
def legalMortgageApplies (guaranteeProvided : Bool) : Bool := !guaranteeProvided

/-- Source: Lei 91/1995 [corpo] art. 27 n.º 5 (vigor 2015-07-17). Each lot answers only for the part of the guarantee fixed in the alvará. -/
def lotLiability (lotShare : Nat) : Nat := lotShare

/-- Source: Lei 91/1995 [corpo] art. 27 n.º 6 (vigor 2015-07-17). Partial reduction of the guarantee, proportional to progress (per thousand), applies only to lots whose contributions are not in arrears; lots are (share, inArrears). -/
def reducibleGuarantee (lots : List (Nat × Bool)) (progressPermille : Nat) : Nat :=
  (lots.foldl (fun acc l => if l.2 then acc else acc + l.1) 0) * progressPermille / 1000

/-- Source: Lei 91/1995 [corpo] art. 27 n.º 7 (vigor 2015-07-17). Definitive reception occurs one year after provisional reception. -/
def definitiveReceptionDate (provisional : Date) : Date := addMonths provisional 12

/-! ## Art. 28 -/

/-- Source: Lei 91/1995 [corpo] art. 28 (vigor 2015-07-17). The final deliberation is made public within 15 days by edital (property, município and junta) and announcement on two consecutive days in a national paper. -/
def publicityValid (decision editalDate : Date) (editalPlacesAll : Bool) (announce1 announce2 : Date) : Bool :=
  inDays decision 15 editalDate && editalPlacesAll && inDays decision 15 announce1 && inDays decision 15 announce2 &&
    decide (announce2.toDays = announce1.toDays + 1)

/-! ## Art. 30 -/

/-- Source: Lei 91/1995 [corpo] art. 30 n.º 1 (vigor 2008-02-21). Area rectification promoted by the administration committee needs no prior rectification of the title if the difference is at most 15 % up or down of the registered area (areas in m²). -/
def rectificationWithoutTitle (registered corrected : Nat) : Bool :=
  decide (100 * (if corrected ≥ registered then corrected - registered else registered - corrected) ≤ 15 * registered)

/-- Source: Lei 91/1995 [corpo] art. 30 n.º 4 (vigor 2008-02-21). Registration of the alvará needs the alvará and proof that a copy was delivered to the finance office. -/
def alvaraRegistrationInstructed (hasAlvara proofCopyToFinance : Bool) : Bool := hasAlvara && proofCopyToFinance

/-- The 15 % band is symmetric in effect: any corrected area in [85 %, 115 %] of the registered one passes. -/
theorem art30_band (r c : Nat) (h1 : 85 * r ≤ 100 * c) (h2 : 100 * c ≤ 115 * r) :
    rectificationWithoutTitle r c = true := by
  unfold rectificationWithoutTitle
  simp only [decide_eq_true_eq]
  split <;> omega

/-! ## Art. 35 -/

/-- Source: Lei 91/1995 [corpo] art. 35 n.º 1 (vigor 2015-07-17). Only an interested person under art. 9 may ask to change the process or modality, with proposal and justification. -/
def mayRequestChange (artNineInterested hasProposalAndJustification : Bool) : Bool :=
  artNineInterested && hasProposalAndJustification

/-- Source: Lei 91/1995 [corpo] art. 35 n.º 2 and 3 (vigor 2015-07-17). The request is tacitly refused if the câmara has not decided within 90 days. -/
def tacitRefusal (request : Date) (decision : Option Date) (today : Date) : Bool :=
  match decision with
  | some _ => false
  | none => decide (deadlineDays request 90 < today)

/-! ## Art. 41 -/

/-- Source: Lei 91/1995 [corpo] art. 41 n.º 3 (vigor 2015-07-17). Defence within 15 days of citation. -/
def defenceInTime (citation defence : Date) : Bool := inDays citation 15 defence

/-- Source: Lei 91/1995 [corpo] art. 41 n.º 3 and 7 (vigor 2015-07-17). Without a defence in time, the facts and the proposed division are admitted, whatever the form of citation or value. -/
def factsAdmitted (citation : Date) (defence : Option Date) : Bool :=
  match defence with
  | some d => !(defenceInTime citation d)
  | none => true

/-- Source: Lei 91/1995 [corpo] art. 41 n.º 4 and 6 (vigor 2015-07-17). Citation by registered post to the address in the property registry; if returned, citation by edital ex officio. -/
def citationByEdital (letterReturned : Bool) : Bool := letterReturned

/-- Source: Lei 91/1995 [corpo] art. 41 n.º 10 (vigor 2015-07-17). The appeal against the decision on contested division questions has suspensive effect. -/
def appealSuspensive : Bool := true

/-! ## Art. 43 and 44 -/

/-- Source: Lei 91/1995 [corpo] art. 43 n.º 1 (vigor 1900-01-01). Tornas are deposited at the Caixa Geral de Depósitos within 10 days of the final judgment of adjudication. -/
def tornasDepositInTime (finalJudgment deposit : Date) : Bool := inDays finalJudgment 10 deposit

/-- Source: Lei 91/1995 [corpo] art. 43 n.º 2 (vigor 1900-01-01). A mortgage over the debtor's lots is ordered if no proof of deposit is given by the deadline. -/
def mortgageOrdered (finalJudgment : Date) (proofOfDeposit : Option Date) : Bool :=
  match proofOfDeposit with
  | some d => !(tornasDepositInTime finalJudgment d)
  | none => true

/-- Source: Lei 91/1995 [corpo] art. 44 n.º 2 (vigor 2003-08-28). The sisa assessed ex officio is to be paid within 30 days of notification. -/
def sisaPaymentDeadline (notification : Date) : Date := deadlineDays notification 30

/-! ## Art. 45 -/

/-- Source: Lei 91/1995 [corpo] art. 45 n.º 1 (vigor 1999-09-19). Illegal developer: an owner or co-owner who sold parcels or undivided shares, or promised sale with authorised occupation, of AUGI land, making physical parcelling possible. -/
def illegalDeveloper (isOwnerOrCoOwner madeSaleOrPromiseWithOccupation enabledPhysicalParcelling : Bool) : Bool :=
  isOwnerOrCoOwner && madeSaleOrPromiseWithOccupation && enabledPhysicalParcelling

/-- Source: Lei 91/1995 [corpo] art. 45 n.º 2 (vigor 1999-09-19). Presumption: the illegal developer meant to put in the municipal public domain the areas used for green spaces, roads and equipment. -/
def presumedPublicDomain (areaAffectedToCollectiveUse : Bool) : Bool := areaAffectedToCollectiveUse

/-- Defendant of the action rebutting the presumption. -/
inductive Defendant
  | jointAdministration | camaraMunicipal
  deriving DecidableEq, Repr

/-- Source: Lei 91/1995 [corpo] art. 45 n.º 3 and 4 (vigor 1999-09-19). In the n.º 4 case (art. 4 n.º 1 b) with the art. 32 n.º 1 b) modality) the action is against the câmara; otherwise against the joint administration. -/
def rebuttalDefendant (municipalModality : Bool) : Defendant :=
  if municipalModality then .camaraMunicipal else .jointAdministration

/-- Source: Lei 91/1995 [corpo] art. 45 n.º 3 and 4 (vigor 1999-09-19). Last day of the six-month period: from the assembly of art. 8 n.º 3, or in the n.º 4 case from the deliberation of art. 1 n.º 4. -/
def rebuttalDeadline (municipalModality : Bool) (assembly deliberation : Date) : Date :=
  passaFimEmJuizo (addMonths (if municipalModality then deliberation else assembly) 6)

/-- The six months end on 10 August 2025, in the judicial holidays. -/
example : rebuttalDeadline false ⟨2025, 2, 10⟩ ⟨2025, 1, 10⟩ = ⟨2025, 9, 1⟩ := by decide +kernel

/-! ## Art. 48 -/

/-- Source: Lei 91/1995 [corpo] art. 48 n.º 1 (vigor 2003-08-28). The câmara's chart of areas not subject to reconversion was due by the end of 2005. -/
def chartDeadline : Date := ⟨2005, 12, 31⟩

/-- Source: Lei 91/1995 [corpo] art. 48 n.º 2 and 3 (vigor 2003-08-28). Reallocation studies and the survey of households to rehouse were due by the end of 2007. -/
def studiesAndSurveyDeadline : Date := ⟨2007, 12, 31⟩

/-- Source: Lei 91/1995 [corpo] art. 48 n.º 5 (vigor 2003-08-28). Excluded from rehousing: unproved allocation of the building to the household's permanent own home, or another residence (rented or owned) in the same or neighbouring comarca. -/
def rehousingExcluded (useProved : Bool) (otherResidenceInComarca : Bool) : Bool :=
  !useProved || otherResidenceInComarca

/-! ## Art. 54 -/

/-- Source: Lei 91/1995 [corpo] art. 54 n.º 1 (vigor 1900-01-01). Inter vivos acts creating or enlarging co-ownership of rústico property need a favourable opinion of the câmara. -/
def opinionRequired (interVivos createsOrEnlargesCoOwnership isRustic : Bool) : Bool :=
  interVivos && createsOrEnlargesCoOwnership && isRustic

/-- Source: Lei 91/1995 [corpo] art. 54 n.º 2 (vigor 1900-01-01). The opinion may be unfavourable only if the act aims at or results in physical parcelling in breach of the subdivision regime. -/
def unfavourableOpinionAllowed (physicalParcellingInBreach : Bool) : Bool := physicalParcellingInBreach

/-- Source: Lei 91/1995 [corpo] art. 54 n.º 3 (vigor 1900-01-01). The opinion is issued within 45 days; omission is a favourable opinion. -/
def opinionOutcome54 (request : Date) (issued : Option (Date × Bool)) (today : Date) : Option Bool :=
  match issued with
  | some (d, fav) => if inDays request 45 d then some fav else if inDays request 45 today then none else some true
  | none => if inDays request 45 today then none else some true

/-- Source: Lei 91/1995 [corpo] art. 54 n.º 4 (vigor 1900-01-01). Acts made without the required favourable opinion are void; the câmara may seek a declaration. -/
def actVoid (opinionIsRequired favourableOpinionObtained : Bool) : Bool :=
  opinionIsRequired && !favourableOpinionObtained

/-! ## Art. 56-A -/

/-- Source: Lei 91/1995 [corpo] art. 56-A n.º 2 (vigor 2021-11-05). Municipalities draw up the survey within 30 days of entry into force of the law (`entryIntoForce` is an input). -/
def surveyDeadline (entryIntoForce : Date) : Date := deadlineDays entryIntoForce 30

/-- Source: Lei 91/1995 [corpo] art. 56-A n.º 2 (vigor 2021-11-05). Municipalities communicate the survey within one year of the publication by the DGT of the terms and conditions. -/
def surveyCommunicationDeadline (publication : Date) : Date := addMonths publication 12

/-- Source: Lei 91/1995 [corpo] art. 56-A n.º 3 (vigor 2021-11-05). The DGT presents the AUGI report to the Assembleia da República every two years, by 1 March, with data from the end of the previous year. -/
def reportDue (firstYear year : Nat) : Bool := decide (firstYear ≤ year) && decide ((year - firstYear) % 2 = 0)

/-- Source: Lei 91/1995 [corpo] art. 56-A n.º 3 (vigor 2021-11-05). Deadline of the report of a given year. -/
def reportDeadline (year : Nat) : Date := ⟨year, 3, 1⟩

end Law.Acts.Lei_91_1995.P001
