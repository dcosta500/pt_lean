import Law.Common
import Law.Prazos.Counting

/-!
# Lei 67/2013 (lei-quadro das entidades reguladoras), decreto arts. 3, 5 and anexo arts. 17–45 (batch 007)

## Articles formalized
* decreto 3: 90-day deadline to adapt the statutes; their entry into force on the 1st day of the month after
  publication; 30-day deadline for the draft counted from the 1st business day after publication of the law; the
  recognized regulators (n.º 3) and the excluded Banco de Portugal / ERC (n.º 4); old regime until the new statutes
  (n.º 5); pay follows the general annual change (n.º 6); option to keep the public-employment bond (n.os 7–8).
* decreto 5: mandates do not cease; definitive holders keep the original term without renewal; new
  incompatibilities only for holders designated under the framework; six months to end incompatibilities; pay
  changes effective the month after determination; no increase of any component for incumbents (n.º 6).
* anexo 17: board composition (president, up to three vogais, optional vice-president, odd size), staggering of
  simultaneous terms by ≥ 6 months, pre-election blackout with the vacancy+urgency exception, gender rules.
* anexo 19: exclusivity, two-year post-mandate ban with compensation of ½ of monthly pay, its exclusions
  (n.os 4–5), repayment on breach (n.º 6).
* anexo 20: six-year non-renewable term, six-year gap before reappointment, grounds of cessation, dismissal only by
  RCM on "motivo justificado", holdover after expiry/renúncia, vacancy filled within 45 days.
* anexo 25: representation allowance ≤ 40 % of monthly pay, monthly pay ≤ 130 % of the top TRU level, no change
  during the mandate except transversal changes, no pay for inherent functions.
* anexo 26: remuneration committee (three members, cooptation fallback), report before the hearing, review at least
  every six years, members unpaid.
* anexo 28: supervisory committee / fiscal único (ROC requirement), four-year non-renewable term, four-year gap,
  pay of ¼ of the board counterpart.
* anexo 29: 30-day period for opinions, except imperative urgency.
* anexo 32: workers' regime (CIT), hiring principles, two-year ban on directors with repayment capped at three years,
  exclusions of n.º 8.
* anexo 41: public consultation of at least 30 days (other period in the statutes, or shorter for urgency).
* anexo 44: deadline set by the regulator for information requests ≤ 30 days.
* anexo 45: prior approval within 60 days, refusal only on the listed grounds, tacit approval, prior authorization
  under pain of ineffectiveness.

## Modelling choices and readings
* Days are `Date.toDays` numbers. Periods of the decreto (3 n.os 1–2) and the 45-day vacancy period (20 n.º 7) use
  the Código Civil count (`ccEnd pt`). Periods inside administrative procedures before or by the regulator / the
  Government (29 n.º 2, 41 n.º 3, 44, 45 n.º 4) use the CPA count (`cpaEnd pt false`). Months/years use
  `addMonths`.
* The entry into force of Lei 67/2013 is not in this batch's text: it is a parameter (`entry`).
* 3 n.º 2 "a contar do 1.º dia útil seguinte ao da publicação": that day is taken as the dies a quo (excluded, CC 279
  b)). The other reading (counted as day 1) ends one day earlier.
* 3 n.º 1 / 5 n.º 5 "no 1.º dia do mês seguinte" / "no mês seguinte": the first day of the following month.
* 17 n.º 1 "até três vogais" admits zero vogais; the vice-president is not a vogal. 17 n.º 8 is read on the vogais in
  office: each gender ≥ 33 % of them (empty set: vacuous).
* 19 n.º 4: the n.º 2 regime (ban and compensation) does not apply to SNS professionals returning to their post.
* 19 n.º 5 c) removes the compensation but not the ban of n.º 2 for a mandate ended other than by expiry
  (`ban_without_compensation`); this is a deliberate design, recorded as a note.
* 19 n.º 6 and 32 n.º 6 repayment: constant monthly net pay; the CPI update is a coefficient in milli-percent
  (100000 = ×1). 32 n.º 6 "até ao máximo de três anos" caps the months counted at 36 (which 36 is unspecified).
* 20 n.º 3 a) speaks of "termo da comissão de serviço" for board members, who are designated for a term: drafting
  slip, read as "the period for which they were designated".
* Judgment facts (idoneidade, falta grave, urgência, conflito de interesses, prejuízo para o interesse público)
  are `Bool` inputs. The top TRU level (Portaria 1553-C/2008) and the general annual pay change are parameters.

## Findings
* `vp_one_vogal_blocked`: depends on the reading. Art. 17 n.º 1 allows a three-member board of
  president, vice-president and one vogal (`vp_one_vogal_valid`), and n.º 8 says that «o provimento
  dos vogais deve assegurar a representação mínima de 33 % de cada género».
  - The vice-president is not a vogal, and n.º 8 applies to the vogais in office whatever their
    number: no single vogal can satisfy it (`one_vogal_gender_impossible`), so that board is allowed
    by n.º 1 and barred by n.º 8.
  - The minimum only applies where there is more than one vogal, or the vice-president counts for
    it: the board can be appointed. No defect. No theorem encodes this reading.

## Notes
* decreto 3 n.os 1–2 and 5 n.os 4 and 6 are transitional rules of 2013 (the PAEF ended); they are encoded as written.
* 32 n.º 6 caps the directors' repayment at three years of pay, while 19 n.º 6 makes board members repay all pay of
  a term of up to six years (`board_repays_more`): a difference in design, not an inconsistency.

## Left out
The list of powers of art. 40 (triaged), the hiring principles of 32 n.º 3 as procedure, the content of the
reports, opinions and publication duties (17 n.os 3–5, 26 n.º 4, 29 n.os 1 and 3, 41 n.os 2, 4–5), the remission to
DL 71/2007 (25 n.º 6) and to the regime of high public office holders (19 n.º 8).
-/

namespace Law.Acts.Lei_67_2013.P007

open Law Law.Prazos

/-- First day of the month following date `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-! ## decreto art. 3 -/

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 1 (vigor 2017-05-03). Last day to adapt the statutes by decree-law:
90 days after the entry into force (`entry`, day number) of the law. -/
def adaptDeadline (entry : Nat) : Nat := ccEnd pt entry 90

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 1 (vigor 2017-05-03). The adapted statutes enter into force on the
1st day of the month following their publication. -/
def statutesEntry (pub : Date) : Date := firstOfNextMonth pub

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 2 (vigor 2017-05-03). Last day for each regulator to present its
draft: 30 days counted from the 1st business day after publication of the law (day number `pub`). -/
def draftDeadline (pub : Nat) : Nat := ccEnd pt (roll (Cal.biz pt) (pub + 1)) 30

/-- Entities named in decreto art. 3 n.os 3–4. -/
inductive Entity
  | ISP | CMVM | AdC | ERSE | ANACOM | INAC | IMT | ERSAR | ERS
  | BancoPortugal | ERC | Other
  deriving DecidableEq, Repr

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 3 (vigor 2017-05-03). Existing entities recognized as regulators
(IMT only for its regulatory and competition functions over land, river and sea transport). -/
def recognized : Entity → Bool
  | .ISP | .CMVM | .AdC | .ERSE | .ANACOM | .INAC | .IMT | .ERSAR | .ERS => true
  | _ => false

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 4 (vigor 2017-05-03). The framework does not apply to the Banco de
Portugal and the ERC (own legislation). -/
def excludedFromFramework : Entity → Bool
  | .BancoPortugal | .ERC => true
  | _ => false

theorem recognized_not_excluded : ∀ e : Entity, ¬ (recognized e = true ∧ excludedFromFramework e = true) := by
  intro e; cases e <;> decide

inductive Regime | previous | newStatutes deriving DecidableEq, Repr

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 5 (vigor 2017-05-03). Until the adapted statutes enter into force the
existing regulators keep their previous rules. -/
def applicableRegime (today : Date) (statutesPub : Option Date) : Regime :=
  match statutesPub with
  | some p => if statutesEntry p ≤ today then .newStatutes else .previous
  | none => .previous

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 6 (vigor 2017-05-03). Board pay, staff pay and payments to service
providers follow the general annual change applied transversally to all public entities (`change` in
milli-percent, may be negative); floors. -/
def updatedPay (pay : Cents) (change : Rate) : Cents := pay + pay * change / 100000

/-- Source: Lei 67/2013 [decreto] art. 3 n.os 7–8 (vigor 2017-05-03). A current worker of a recognized regulator who
opts, within the statutory period, to keep the public-employment contract stays in the staff map, in a post to be
extinguished when vacated. -/
def keepsPublicBond (e : Entity) (currentWorker optedInTime : Bool) : Bool :=
  recognized e && currentWorker && optedInTime

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 8 (vigor 2017-05-03). The post of a worker who kept the bond is
extinguished when it becomes vacant. -/
def postExtinguished (keptBond vacated : Bool) : Bool := keptBond && vacated

/-! ## decreto art. 5 -/

/-- Source: Lei 67/2013 [decreto] art. 5 n.os 1–2 (vigor 1900-01-01). Entry into force of the law or of the new
statutes does not end current mandates; holders designated or appointed definitively keep the original term
(`originalEnd`) and cannot be renewed. Returns (end of mandate, renewability: `some false` for definitive
holders, `none` where art. 5 is silent). -/
def transitionalMandate (originalEnd : Date) (definitive : Bool) : Date × Option Bool :=
  (originalEnd, if definitive then some false else none)

/-- Source: Lei 67/2013 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The framework's incompatibilities and
impediments apply to holders designated under the framework. -/
def frameworkIncompatApply (designatedUnderFramework : Bool) : Bool := designatedUnderFramework

/-- Source: Lei 67/2013 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Workers and directors in a new incompatibility
must end it, or end their bond, within six months of the entry into force of the law (`entry`). -/
def incompatDeadline (entry : Date) : Date := addMonths entry 6

/-- Source: Lei 67/2013 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Changes to the pay of board members take
effect in the month after the determination of pay under art. 25 of the framework. -/
def payChangeEffective (determination : Date) : Date := firstOfNextMonth determination

/-- Source: Lei 67/2013 [decreto] art. 5 n.º 6 (vigor 1900-01-01). For incumbents in office, while the PAEF lasts
or until the end of their mandate if later (`restricted`), no pay component may increase over its value at entry
into force. Applied per component. -/
def componentAfterChange (atEntry newValue : Cents) (incumbent restricted : Bool) : Cents :=
  if incumbent && restricted then min atEntry newValue else newValue

theorem transitional_no_increase (a n : Cents) :
    componentAfterChange a n true true ≤ a := by
  simp only [componentAfterChange, Bool.and_self, if_true]; exact Int.min_le_left a n

/-! ## anexo art. 17 -/

/-- A board composition: number of vogais and whether there is a vice-president. -/
structure Board where
  vogais : Nat
  vp : Bool
  deriving DecidableEq, Repr

def Board.size (b : Board) : Nat := 1 + b.vogais + (if b.vp then 1 else 0)

/-- Source: Lei 67/2013 [anexo] art. 17 n.º 1 (vigor 2017-05-03). President and up to three vogais, possibly a
vice-president, with an odd number of members. -/
def Board.valid (b : Board) : Bool := b.vogais ≤ 3 && b.size % 2 == 1

theorem board_sizes (b : Board) (h : b.valid = true) : b.size = 1 ∨ b.size = 3 ∨ b.size = 5 := by
  obtain ⟨v, vp⟩ := b
  cases vp <;> simp only [Board.valid, Board.size, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq,
    if_true, if_false, Bool.false_eq_true] at * <;> omega

/-- Source: Lei 67/2013 [anexo] art. 17 n.º 6 (vigor 2017-05-03). For simultaneous designations the terms must end
at least six months apart. -/
def staggerOk (end1 end2 : Date) : Bool :=
  (addMonths end1 6).toDays ≤ end2.toDays || (addMonths end2 6).toDays ≤ end1.toDays

inductive DesignationStatus | allowed | needsConfirmation | forbidden deriving DecidableEq, Repr

/-- Source: Lei 67/2013 [anexo] art. 17 n.º 7 (vigor 2017-05-03). Between the calling of elections / dismissal of
the Government and the investiture of the new Government no designation or proposal may occur, unless the post is
vacant and the designation urgent, in which case it depends on confirmation by the new Government. -/
def designationStatus (inBlackout vacancy urgent : Bool) : DesignationStatus :=
  if !inBlackout then .allowed
  else if vacancy && urgent then .needsConfirmation
  else .forbidden

inductive Gender | f | m deriving DecidableEq, Repr

/-- Source: Lei 67/2013 [anexo] art. 17 n.º 8 (vigor 2017-05-03). Successive presidents must alternate gender. -/
def presidentAlternates (previous next : Gender) : Bool := previous != next

/-- Source: Lei 67/2013 [anexo] art. 17 n.º 8 (vigor 2017-05-03). The vogais (`men`, `women`) must include at least
33 % of each gender. -/
def vogaisGenderOk (men women : Nat) : Bool :=
  33 * (men + women) ≤ 100 * men && 33 * (men + women) ≤ 100 * women

theorem vp_one_vogal_valid : (Board.mk 1 true).valid = true := by decide

theorem one_vogal_gender_impossible (men women : Nat) (h : men + women = 1) :
    vogaisGenderOk men women = false := by
  simp [vogaisGenderOk]; omega

/-- Finding that depends on the reading: the composition president + vice-president + one vogal is
allowed by n.º 1. If n.º 8 applies to a single vogal and the vice-president does not count, it can
never meet n.º 8. Otherwise there is no defect. -/
theorem vp_one_vogal_blocked :
    (Board.mk 1 true).valid = true ∧ ∀ men women, men + women = 1 → vogaisGenderOk men women = false :=
  ⟨vp_one_vogal_valid, one_vogal_gender_impossible⟩

theorem three_vogais_need_both (men women : Nat) (h : men + women = 3) :
    vogaisGenderOk men women = true ↔ (1 ≤ men ∧ 1 ≤ women) := by
  simp [vogaisGenderOk]; omega

/-! ## anexo art. 19 -/

/-- Source: Lei 67/2013 [anexo] art. 19 n.º 1 a)–d) (vigor 2017-05-03). Exclusivity is breached by: sovereign,
regional or local office or other public/professional functions (except unpaid teaching or research); links to or
holdings in regulated entities; links to entities whose activity may collide with the regulator's; trading in
financial instruments related to regulated entities. -/
def exclusivityBreached (otherOffice teachingOrResearch paid regulatedLink collidingLink trading : Bool) : Bool :=
  (otherOffice && !(teachingOrResearch && !paid)) || regulatedLink || collidingLink || trading

/-- Source: Lei 67/2013 [anexo] art. 19 n.º 2 (vigor 2017-05-03). End of the two-year post-mandate ban. -/
def banEnd (cessation : Date) : Date := addMonths cessation 24

/-- Source: Lei 67/2013 [anexo] art. 19 n.os 2, 4 (vigor 2017-05-03). The ban applies, except to SNS professionals
of the health regulator returning to their original post. -/
def banApplies (snsReturning : Bool) : Bool := !snsReturning

inductive Cessation
  | expiry | death | renuncia | incompat | conviction | prison | dissolution | extinction | falseStatement
  deriving DecidableEq, Repr

/-- Source: Lei 67/2013 [anexo] art. 19 n.os 2, 4, 5 (vigor 2017-05-03). Monthly compensation during the ban: ½ of
monthly pay, not due while other paid activity is performed, when a pension is opted for, when the mandate ended
other than by expiry, or where the ban does not apply (n.º 4). -/
def compensation (monthlyPay : Cents) (cause : Cessation) (otherPaid pensionOpted snsReturning : Bool) : Cents :=
  if banApplies snsReturning && !otherPaid && !pensionOpted && cause == .expiry then monthlyPay / 2 else 0

theorem ban_without_compensation (pay : Cents) (c : Cessation) (h : c ≠ .expiry) (o p : Bool) :
    banApplies false = true ∧ compensation pay c o p false = 0 := by
  refine ⟨rfl, ?_⟩
  simp [compensation, h]

/-- Source: Lei 67/2013 [anexo] art. 19 n.º 6 (vigor 2017-05-03). On breach of the ban, repayment of all net pay
during the term (`months` × `monthlyNet`) plus all net compensation received, updated by the CPI coefficient
(milli-percent, 100000 = ×1); floors. -/
def boardRepayment (monthlyNet : Cents) (months : Nat) (compReceived : Cents) (cpiCoef : Rate) : Cents :=
  (monthlyNet * months + compReceived) * cpiCoef / 100000

/-! ## anexo art. 20 -/

/-- Source: Lei 67/2013 [anexo] art. 20 n.º 1 (vigor 2017-05-03). Six-year term (non-renewable). -/
def termEnd (start : Date) : Date := addMonths start 72

/-- Source: Lei 67/2013 [anexo] art. 20 n.os 1–2 (vigor 2017-05-03). A former member may be appointed again only
six years after the end of the previous mandate. -/
def eligibleAgain (prevCessation appointment : Date) : Bool :=
  (addMonths prevCessation 72).toDays ≤ appointment.toDays

/-- Source: Lei 67/2013 [anexo] art. 20 n.os 4–5 (vigor 2017-05-03). "Motivo justificado": serious fault or
individual/collective responsibility established in an inquiry by an entity independent of the Government,
preceded by the consultative council's opinion (if it exists) and hearing of the parliamentary committee. -/
def motivoJustificado (seriousFault independentInquiry councilExists councilOpinion committeeHeard : Bool) : Bool :=
  seriousFault && independentInquiry && (!councilExists || councilOpinion) && committeeHeard

/-- Source: Lei 67/2013 [anexo] art. 20 n.º 4 (vigor 2017-05-03). Dissolution or dismissal only by RCM grounded
on a "motivo justificado". -/
def dismissalValid (byRCM motivo : Bool) : Bool := byRCM && motivo

/-- Source: Lei 67/2013 [anexo] art. 20 n.º 6 (vigor 2017-05-03). After expiry or renúncia the member stays in
office until effectively replaced. -/
def holdover : Cessation → Bool
  | .expiry | .renuncia => true
  | _ => false

/-- Source: Lei 67/2013 [anexo] art. 20 n.º 7 (vigor 2017-05-03). A vacancy is filled within 45 days of occurring. -/
def vacancyDeadline (vacancy : Nat) : Nat := ccEnd pt vacancy 45

/-! ## anexo art. 25 -/

/-- Source: Lei 67/2013 [anexo] art. 25 n.os 2–3 (vigor 2017-05-03). Allowance for representation ≤ 40 % of the
monthly pay; monthly pay ≤ 130 % of the top level of the TRU (`topTRU`, parameter). -/
def boardPayOk (monthlyPay allowance topTRU : Cents) : Bool :=
  0 ≤ allowance && 100 * allowance ≤ 40 * monthlyPay && 100 * monthlyPay ≤ 130 * topTRU

theorem board_monthly_cap (s a t : Cents) (h : boardPayOk s a t = true) :
    100 * (s + a) ≤ 182 * t := by
  simp [boardPayOk] at h; unfold Cents at *; omega

/-- Source: Lei 67/2013 [anexo] art. 25 n.º 5 (vigor 2017-05-03). Fixed pay is not retroactive and does not change
during the mandate, except changes applied transversally to all public entities. -/
def payChangeAllowed (duringMandate transversal retroactive : Bool) : Bool :=
  !retroactive && (!duringMandate || transversal)

/-- Source: Lei 67/2013 [anexo] art. 25 n.º 7 (vigor 2017-05-03). Inherent functions in related entities give no
additional pay. -/
def inherentFunctionPay : Cents := 0

/-! ## anexo art. 26 -/

inductive ThirdMember | indicatedByRegulator | coopted deriving DecidableEq, Repr

/-- Source: Lei 67/2013 [anexo] art. 26 n.º 2 c) (vigor 2017-05-03). The third member is indicated by the regulator
or, failing that, coopted by the two Government-indicated members. -/
def thirdMember (regulatorIndicated : Bool) : ThirdMember :=
  if regulatorIndicated then .indicatedByRegulator else .coopted

/-- Source: Lei 67/2013 [anexo] art. 26 n.º 2 (vigor 2017-05-03). Three members. -/
def committeeSize : Nat := 3

/-- Source: Lei 67/2013 [anexo] art. 26 n.º 4 (vigor 2017-05-03). The pay report is sent to the Government and the
Assembleia before the hearing of the board members. -/
def reportInTime (reportSent hearing : Nat) : Bool := reportSent < hearing

/-- Source: Lei 67/2013 [anexo] art. 26 n.º 5 (vigor 2017-05-03). Board pay is reviewed at least every six years. -/
def nextReviewDue (lastReview : Date) : Date := addMonths lastReview 72

/-- Source: Lei 67/2013 [anexo] art. 26 n.º 6 (vigor 2017-05-03). Committee members are unpaid. -/
def committeeMemberPay : Cents := 0

/-! ## anexo art. 28 -/

/-- Source: Lei 67/2013 [anexo] art. 28 n.os 1–2 (vigor 1900-01-01). Supervisory committee: president and two
vogais, one vogal a ROC; fiscal único: a ROC or ROC firm. -/
def committeeValid (vogalROCs : Nat) : Bool := 1 ≤ vogalROCs && vogalROCs ≤ 2
def fiscalUnicoValid (isROC isROCFirm : Bool) : Bool := isROC || isROCFirm

/-- Source: Lei 67/2013 [anexo] art. 28 n.os 4–5 (vigor 1900-01-01). Four-year non-renewable term; reappointment
only four years after the previous mandate ended. -/
def fiscTermEnd (start : Date) : Date := addMonths start 48
def fiscEligibleAgain (prevCessation appointment : Date) : Bool :=
  (addMonths prevCessation 48).toDays ≤ appointment.toDays

/-- Source: Lei 67/2013 [anexo] art. 28 n.º 7 (vigor 1900-01-01). Monthly pay (12 times a year) of ¼ of the monthly
pay of the board president (for the committee president and the fiscal único) or of a board vogal (for the vogais);
floors. -/
def fiscPay (boardCounterpartPay : Cents) : Cents := boardCounterpartPay / 4

theorem fisc_pay_cap (s a t : Cents) (h : boardPayOk s a t = true) : 400 * fiscPay s ≤ 130 * t := by
  simp [boardPayOk, fiscPay] at *; unfold Cents at *; omega

/-! ## anexo art. 29 -/

/-- Source: Lei 67/2013 [anexo] art. 29 n.º 2 (vigor 1900-01-01). Opinions are due within 30 days of receipt of the
documents, save imperative urgency (no fixed period then). -/
def opinionDeadline (receipt : Nat) (urgent : Bool) : Option Nat :=
  if urgent then none else some (cpaEnd pt false receipt 30)

/-! ## anexo art. 32 -/

/-- Source: Lei 67/2013 [anexo] art. 32 n.º 3 a)–d) (vigor 2021-01-01). Recruitment by competitive procedure with
publication on the regulator's site and the BEP, equal opportunities, objective methods and reasoned decision. -/
def recruitmentOk (publishedSite publishedBEP equal objective reasoned : Bool) : Bool :=
  publishedSite && publishedBEP && equal && objective && reasoned

/-- Source: Lei 67/2013 [anexo] art. 32 n.º 8 (vigor 2021-01-01). Directors' ban of n.os 6–7 excluded when
functions end by expiry of a fixed-term contract, end of a comissão de serviço with return to the original post,
or at the regulator's initiative. -/
def directorBanApplies (fixedTermExpiry returnToOrigin regulatorInitiative : Bool) : Bool :=
  !(fixedTermExpiry || returnToOrigin || regulatorInitiative)

/-- Source: Lei 67/2013 [anexo] art. 32 n.º 6 (vigor 2021-01-01). Directors breaching the two-year ban repay all net
pay received, up to three years, CPI-updated (coefficient in milli-percent); floors. -/
def directorRepayment (monthlyNet : Cents) (months : Nat) (cpiCoef : Rate) : Cents :=
  monthlyNet * (min months 36 : Nat) * cpiCoef / 100000

theorem board_repays_more (net : Cents) :
    boardRepayment net 72 0 100000 = 2 * directorRepayment net 72 100000 := by
  simp [boardRepayment, directorRepayment]; unfold Cents at *; omega

/-! ## anexo art. 41 -/

/-- Source: Lei 67/2013 [anexo] art. 41 n.º 3 (vigor 1900-01-01). Public consultation of at least 30 days, unless
the statutes set another period or duly reasoned urgency justifies a shorter one. -/
def consultationOk (days : Nat) (statutePeriod : Option Nat) (urgentReasoned : Bool) : Bool :=
  urgentReasoned || days ≥ (statutePeriod.getD 30)

theorem consultation_floor (d : Nat) (h : consultationOk d none false = true) : 30 ≤ d := by
  simpa [consultationOk] using h

/-! ## anexo art. 44 -/

/-- Source: Lei 67/2013 [anexo] art. 44 (vigor 1900-01-01). The deadline set by the regulator for information and
documents cannot exceed 30 days. -/
def infoDeadlineValid (days : Nat) : Bool := days ≤ 30

/-- Source: Lei 67/2013 [anexo] art. 44 (vigor 1900-01-01). Last day to supply requested information. -/
def infoDue (request days : Nat) : Option Nat :=
  if infoDeadlineValid days then some (cpaEnd pt false request days) else none

/-! ## anexo art. 45 -/

inductive Approval | approved | refused | tacitlyApproved | pending deriving DecidableEq, Repr

/-- Source: Lei 67/2013 [anexo] art. 45 n.os 4–7 (vigor 1900-01-01). Budgets, plans, balance and accounts (and
statutory financial acts) need prior approval within 60 days of receipt; refusal only on illegality, harm to the
regulator's aims or the public interest, or an unfavourable opinion of the consultative council; silence after the
period is tacit approval. `decision` is an express decision taken by day `today` (true = approve); a refusal
without an admissible ground is read as no valid decision, so the silence rule runs. -/
def approvalStatus (receipt today : Nat) (decision : Option Bool) (refusalGrounded : Bool) : Approval :=
  match decision with
  | some true => .approved
  | some false => if refusalGrounded then .refused
      else if cpaEnd pt false receipt 60 < today then .tacitlyApproved else .pending
  | none => if cpaEnd pt false receipt 60 < today then .tacitlyApproved else .pending

/-- Source: Lei 67/2013 [anexo] art. 45 n.º 6 (vigor 1900-01-01). Admissible grounds of refusal. -/
def refusalGrounded (illegal harmful unfavourableCouncil : Bool) : Bool := illegal || harmful || unfavourableCouncil

/-- Source: Lei 67/2013 [anexo] art. 45 n.º 8 (vigor 1900-01-01). Donations/legacies, immovable property and
statutory patrimonial acts are legally ineffective without prior authorization of both ministers. -/
def patrimonialActEffective (authFinance authSector : Bool) : Bool := authFinance && authSector

theorem silence_is_approval (r t : Nat) (h : cpaEnd pt false r 60 < t) :
    approvalStatus r t none false = .tacitlyApproved := by
  simp [approvalStatus, h]

theorem ungrounded_refusal_like_silence (r t : Nat) :
    approvalStatus r t (some false) false = approvalStatus r t none false := rfl

end Law.Acts.Lei_67_2013.P007
