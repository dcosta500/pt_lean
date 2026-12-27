import Law.Prazos.Auxiliares

/-!
# Lei 67/2013 (lei-quadro das entidades reguladoras), decreto arts. 3, 5 and anexo arts. 17–45 (batch 007)

## Articles formalized
* decreto 3: 90-day deadline to adapt the statutes; their entry into force on the 1st day of the month after
  publication; 30-day deadline for the draft counted from the 1st business day after publication of the law; the
  recognized regulators (n.º 3) and the excluded Banco de Portugal / ERC (n.º 4); old regime until the new statutes
  (n.º 5); pay follows the general annual change (n.º 6); option to keep the public-employment bond (n.os 7–8).
* decreto 5: mandates do not cease; definitive holders keep the original term without renewal; new
  incompatibilities only for holders designated under the framework; six months to end
  incompatibilities; pay changes effective the month after determination; no increase of any
  component for incumbents (n.º 6).
* anexo 17: board composition (president, up to three vogais, optional vice-president, odd size), staggering of
  simultaneous terms by ≥ 6 months, pre-election blackout with the vacancy+urgency exception, gender rules.
* anexo 19: exclusivity (with the suspension of the SNS link, n.º 4), two-year post-mandate ban with
  compensation of ½ of monthly pay, its limit in the competition authority (n.º 3), its exclusions
  (n.os 4–5), repayment on breach (n.º 6).
* anexo 20: six-year non-renewable term, six-year gap before reappointment, grounds of cessation, dismissal only by
  RCM on "motivo justificado", holdover after expiry/renúncia, vacancy filled within 45 working
  days.
* anexo 25: representation allowance ≤ 40 % of monthly pay, monthly pay ≤ 130 % of the top TRU level, no change
  during the mandate except transversal changes, no pay for inherent functions.
* anexo 26: remuneration committee (three members, cooptation fallback), report before the hearing, review at least
  every six years, members unpaid.
* anexo 28: supervisory committee / fiscal único (ROC requirement), four-year non-renewable term,
  four-year gap, holdover (n.º 6), pay of ¼ of the board counterpart, incompatibilities (n.os 8–9).
* anexo 29: 30-day period for opinions, except imperative urgency.
* anexo 32: hiring principles of n.º 3, incompatibilities of all workers (n.º 5), two-year ban on
  directors with repayment capped at three years, its limit in the competition authority (n.º 7),
  exclusions of n.º 8.
* anexo 41: public consultation of at least 30 days (other period in the statutes, or shorter for
  urgency), checked on its first and last days.
* anexo 44: deadline set by the regulator for information requests ≤ 30 days.
* anexo 45: prior approval within 60 days, refusal only on the listed grounds, tacit approval, prior
  authorization under pain of ineffectiveness.

## Modelling choices and readings
* The calendar is `Law.Prazos.calendario`: national holidays, without the four suspended from 2013
  to 2015; regional and municipal holidays are not in it. Periods of the decreto for an act (3 n.os
  1–2, 5 n.º 4) run in consecutive days or months, and an end on a Sunday or holiday passes (Código
  Civil, arts. 279 e) and 296). Periods inside administrative procedures (20 n.º 7, 29 n.º 2, 41
  n.º 3, 44, 45 n.º 4) run in working days (CPA art. 87; anexo art. 5 n.º 2 a)). Terms of office,
  bans and gaps are durations and do not pass. Months and years use `addMonths`.
* 20 n.º 7: the 45 days are working days, as the appointment is an administrative procedure (17 n.os
  2–5). The other reading takes consecutive days (`fimDoPrazo`): a vacancy of 2 March 2026 would end
  on 16 April instead of 6 May.
* 20 n.º 2 and 28 n.º 5 "decorridos seis (quatro) anos": the anniversary day already counts. The
  other reading asks for the whole of that day to pass (Código Civil, art. 279 c)): one day later.
* 20 n.º 5: the "falta grave" is required, and "responsabilidade individual ou coletiva" says whose
  it is. The other reading takes that responsibility as a ground of its own, without a serious
  fault.
* 26 n.º 4 "antes da audição": sent on an earlier day. The other reading also takes the day of the
  hearing, before it starts.
* 26 n.º 5 "pelo menos, a cada seis anos" is a periodicity, and its date does not pass. The other
  reading takes it as the last day for an act, which would pass.
* 41 n.º 3: the urgency shortens the period and does not waive the consultation: at least one
  working day. The other reading of the 30 days takes consecutive days.
* 45 n.º 7: only a decision dated by the end of the 60 working days counts, and a later one does not
  undo the tacit approval. An express refusal without an admissible ground (n.º 6) is still a
  "decisão expressa": unlawful, but with effects until annulled (CPA art. 163 n.º 2). The other
  reading takes it as no decision, and the documents as tacitly approved after the period. The
  decision of the input is the complete one: of both members of the Government for n.º 4, of the one
  of the area for n.º 5.
* 19 n.º 6 and 32 n.º 6: the link breaches the ban if made from the day of the cessation to the last
  day of the two years. The other reading starts on the next day, the first after functions.
* 32 n.º 3 e) "O disposto no n.º 3 do artigo 4.º": art. 4 of the annex.
* The entry into force of Lei 67/2013 is not in this batch's text: it is a parameter (`entry`). The
  law sets no day: by Lei 74/98, art. 2 n.º 2, it is the fifth after publication, 2 September 2013,
  the date of the example of 5 n.º 4.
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
* Judgment facts (idoneidade, falta grave, urgência, conflito de interesses, prejuízo para o
  interesse público) are `Bool` inputs. The top TRU level (Portaria 1553-C/2008) and the general
  annual pay change are parameters.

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
The list of powers of art. 40 (triaged), the steps of the competitive procedure of 32 n.º 3, the
content of the reports, opinions and publication duties (17 n.os 3–5, 26 n.º 4, 29 n.os 1 and 3, 41
n.os 2, 4–5), the remission to DL 71/2007 (25 n.º 6) and to the regime of high public office holders
(19 n.º 8).
-/

namespace Law.Acts.Lei_67_2013.P007

open Law Law.Prazos

/-- First day of the month following date `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-! ## decreto art. 3 -/

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 1 (vigor 2017-05-03). Last day to adapt the statutes
by decree-law: 90 days after the entry into force (`entry`) of the law, passed from a Sunday or
holiday. -/
def adaptDeadline (entry : Date) : Date := fimDoPrazo entry 90

/-- 1 November 2013 was not a holiday: the 90 days end on it. -/
example : adaptDeadline ⟨2013, 8, 3⟩ = ⟨2013, 11, 1⟩ := by decide +kernel

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 1 (vigor 2017-05-03). The adapted statutes enter into force on the
1st day of the month following their publication. -/
def statutesEntry (pub : Date) : Date := firstOfNextMonth pub

/-- Source: Lei 67/2013 [decreto] art. 3 n.º 2 (vigor 2017-05-03). Last day for each regulator to
present its draft: 30 days counted from the 1st business day after publication of the law (`pub`),
passed from a Sunday or holiday. -/
def draftDeadline (pub : Date) : Date :=
  fimDoPrazo (Date.ofDays (roll calendario.biz (pub.toDays + 1))) 30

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

/-- Source: Lei 67/2013 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Workers and directors in a new
incompatibility must end it, or end their bond, within six months of the entry into force of the
law (`entry`); an end on a Sunday or holiday passes. -/
def incompatDeadline (entry : Date) : Date := passaFim (addMonths entry 6)

/-- From 2 September 2013 the six months end on Sunday, 2 March 2014. -/
example : incompatDeadline ⟨2013, 9, 2⟩ = ⟨2014, 3, 3⟩ := by decide +kernel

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

/-- Source: Lei 67/2013 [anexo] art. 19 n.os 1, 4 (vigor 2017-05-03). Exclusivity is breached by:
sovereign, regional or local office or other functions (except unpaid teaching or research); links
to or holdings in regulated entities, or colliding ones; trading in their financial instruments; in
the health regulator, an SNS link that was not suspended. -/
def exclusivityBreached (otherOffice teachingOrResearch paid regulatedLink collidingLink trading
    healthRegulator snsLinkKept : Bool) : Bool :=
  (otherOffice && !(teachingOrResearch && !paid)) || regulatedLink || collidingLink || trading ||
    (healthRegulator && snsLinkKept)

/-- Source: Lei 67/2013 [anexo] art. 19 n.º 2 (vigor 2017-05-03). Last day of the two-year
post-mandate ban: a duration, which does not pass. -/
def banEnd (cessation : Date) : Date := addMonths cessation 24

/-- Source: Lei 67/2013 [anexo] art. 19 n.os 2, 4 (vigor 2017-05-03). The ban applies, except to
SNS professionals of the health regulator returning to their original post. Which entities it
covers: `coveredEntity`. -/
def banApplies (snsReturning : Bool) : Bool := !snsReturning

/-- Whether an entity is within a ban or impediment: in the competition authority, only one that,
while the person held office, took part in proceedings or was addressed by its acts.
Source: Lei 67/2013 [anexo] art. 19 n.º 3 (vigor 2017-05-03).
Source: Lei 67/2013 [anexo] art. 32 n.º 7 (vigor 2021-01-01). -/
def coveredEntity (competitionAuthority actedOrAddressed : Bool) : Bool :=
  !competitionAuthority || actedOrAddressed

/-- A link made on a day from the cessation to the last day of a ban. -/
def linkWithin (cessation last : Date) (link : Option Date) : Bool :=
  link.any fun d => decide (cessation ≤ d) && decide (d ≤ last)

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

/-- Source: Lei 67/2013 [anexo] art. 19 n.º 6 (vigor 2017-05-03). If the ban applies to the member
and the entity (`applies`) and a link was made within it: repayment of all net pay of the term and
of the net compensation received, updated by the CPI coefficient (milli-percent, 100000 = ×1);
floors. -/
def boardRepayment (applies : Bool) (cessation : Date) (link : Option Date) (monthlyNet : Cents)
    (months : Nat) (compReceived : Cents) (cpiCoef : Rate) : Cents :=
  if applies && linkWithin cessation (banEnd cessation) link then
    (monthlyNet * months + compReceived) * cpiCoef / 100000
  else 0

/-! ## anexo art. 20 -/

/-- Source: Lei 67/2013 [anexo] art. 20 n.º 1 (vigor 2017-05-03). Six-year term (non-renewable). -/
def termEnd (start : Date) : Date := addMonths start 72

/-- Source: Lei 67/2013 [anexo] art. 20 n.os 1–2 (vigor 2017-05-03). A former member may be
appointed again once six years have passed since the previous mandate ended; the anniversary day
counts. -/
def eligibleAgain (prevCessation appointment : Date) : Bool :=
  (addMonths prevCessation 72).toDays ≤ appointment.toDays

/-- Source: Lei 67/2013 [anexo] art. 20 n.os 4–5 (vigor 2017-05-03). "Motivo justificado": a serious
fault, of individual or collective responsibility, established in an inquiry by an entity
independent of the Government, after the consultative council's opinion (if it exists) and the
hearing of the parliamentary committee. -/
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

/-- Source: Lei 67/2013 [anexo] art. 20 n.º 7 (vigor 2017-05-03). Last day to fill a vacancy: 45
working days after it occurs. -/
def vacancyDeadline (vacancy : Date) : Date := fimDiasUteis vacancy 45

/-- In 2013, 1 November was a working day. The consecutive days of the other reading end earlier. -/
example : vacancyDeadline ⟨2013, 9, 17⟩ = ⟨2013, 11, 19⟩ ∧
    vacancyDeadline ⟨2026, 3, 2⟩ = ⟨2026, 5, 6⟩ ∧
    fimDoPrazo ⟨2026, 3, 2⟩ 45 = ⟨2026, 4, 16⟩ := by
  decide +kernel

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

/-- Source: Lei 67/2013 [anexo] art. 26 n.º 4 (vigor 2017-05-03). The pay report is sent to the
Government and the Assembleia on a day before the hearing of the board members. -/
def reportInTime (reportSent hearing : Nat) : Bool := reportSent < hearing

/-- Source: Lei 67/2013 [anexo] art. 26 n.º 5 (vigor 2017-05-03). Board pay is reviewed at least
every six years: a periodicity, so the date does not pass from a Sunday or holiday. -/
def nextReviewDue (lastReview : Date) : Date := addMonths lastReview 72

/-- Source: Lei 67/2013 [anexo] art. 26 n.º 6 (vigor 2017-05-03). Committee members are unpaid. -/
def committeeMemberPay : Cents := 0

/-! ## anexo art. 28 -/

/-- Source: Lei 67/2013 [anexo] art. 28 n.os 1–2 (vigor 1900-01-01). Supervisory committee: president and two
vogais, one vogal a ROC; fiscal único: a ROC or ROC firm. -/
def committeeValid (vogalROCs : Nat) : Bool := 1 ≤ vogalROCs && vogalROCs ≤ 2
def fiscalUnicoValid (isROC isROCFirm : Bool) : Bool := isROC || isROCFirm

/-- Source: Lei 67/2013 [anexo] art. 28 n.os 4–5 (vigor 1900-01-01). Four-year non-renewable term;
reappointment once four years have passed since the previous mandate ended; the anniversary day
counts. -/
def fiscTermEnd (start : Date) : Date := addMonths start 48
def fiscEligibleAgain (prevCessation appointment : Date) : Bool :=
  (addMonths prevCessation 48).toDays ≤ appointment.toDays

/-- Source: Lei 67/2013 [anexo] art. 28 n.º 6 (vigor 1900-01-01). After the mandate ceases, the
member or fiscal único stays in office until effectively replaced (`replaced`) or until an order
ending the functions (`endOrder`). -/
def fiscHoldover (today : Date) (replaced endOrder : Option Date) : Bool :=
  !(replaced.any fun d => decide (d ≤ today)) && !(endOrder.any fun d => decide (d ≤ today))

/-- Replaced on 10 April 2026: in office on the 9th, not on the 10th. -/
example : [9, 10].map (fun d => fiscHoldover ⟨2026, 4, d⟩ (some ⟨2026, 4, 10⟩) none) =
    [true, false] := by
  decide +kernel

/-- Impediments of the fiscal body: art. 19 n.º 1 b) and c), in the competition authority only for
the entities of `coveredEntity`, and no employment with the State.
Source: Lei 67/2013 [anexo] art. 28 n.º 8 (vigor 1900-01-01).
Source: Lei 67/2013 [anexo] art. 28 n.º 9 (vigor 1900-01-01). -/
def fiscIncompatible (competitionAuthority actedOrAddressed regulatedLink collidingLink
    stateEmployment : Bool) : Bool :=
  (coveredEntity competitionAuthority actedOrAddressed && (regulatedLink || collidingLink)) ||
    stateEmployment

/-- Source: Lei 67/2013 [anexo] art. 28 n.º 7 (vigor 1900-01-01). Monthly pay (12 times a year) of ¼ of the monthly
pay of the board president (for the committee president and the fiscal único) or of a board vogal (for the vogais);
floors. -/
def fiscPay (boardCounterpartPay : Cents) : Cents := boardCounterpartPay / 4

theorem fisc_pay_cap (s a t : Cents) (h : boardPayOk s a t = true) : 400 * fiscPay s ≤ 130 * t := by
  simp [boardPayOk, fiscPay] at *; unfold Cents at *; omega

/-! ## anexo art. 29 -/

/-- Source: Lei 67/2013 [anexo] art. 29 n.º 2 (vigor 1900-01-01). Opinions are due within 30 working
days of receipt of the documents, save imperative urgency (no fixed period then). -/
def opinionDeadline (receipt : Date) (urgent : Bool) : Option Date :=
  if urgent then none else some (fimDiasUteis receipt 30)

/-! ## anexo art. 32 -/

/-- Source: Lei 67/2013 [anexo] art. 32 n.º 3 a)–e) (vigor 2021-01-01). Recruitment by competitive
procedure with publication on the regulator's site and the BEP, equal opportunities, objective
methods, reasoned decision and the efficient use of resources of art. 4 n.º 3. -/
def recruitmentOk (publishedSite publishedBEP equal objective reasoned efficient : Bool) : Bool :=
  publishedSite && publishedBEP && equal && objective && reasoned && efficient

/-- Source: Lei 67/2013 [anexo] art. 32 n.º 5 (vigor 2021-01-01). All workers, and the service
providers who may have a conflict of interests, are subject to art. 19 n.º 1 b)–d). -/
def staffIncompatible (worker providerWithPossibleConflict regulatedLink collidingLink
    trading : Bool) : Bool :=
  (worker || providerWithPossibleConflict) && (regulatedLink || collidingLink || trading)

/-- Source: Lei 67/2013 [anexo] art. 32 n.º 8 (vigor 2021-01-01). Directors' ban of n.os 6–7 excluded when
functions end by expiry of a fixed-term contract, end of a comissão de serviço with return to the original post,
or at the regulator's initiative. -/
def directorBanApplies (fixedTermExpiry returnToOrigin regulatorInitiative : Bool) : Bool :=
  !(fixedTermExpiry || returnToOrigin || regulatorInitiative)

/-- Source: Lei 67/2013 [anexo] art. 32 n.º 6 (vigor 2021-01-01). Last day of the two-year ban on a
director whose functions ceased: a duration, which does not pass. -/
def directorBanEnd (cessation : Date) : Date := addMonths cessation 24

/-- Source: Lei 67/2013 [anexo] art. 32 n.º 6 (vigor 2021-01-01). If the ban applies to the director
and the entity (`applies`) and a link was made within it: repayment of the net pay received, up to
three years, CPI-updated (coefficient in milli-percent); floors. -/
def directorRepayment (applies : Bool) (cessation : Date) (link : Option Date) (monthlyNet : Cents)
    (months : Nat) (cpiCoef : Rate) : Cents :=
  if applies && linkWithin cessation (directorBanEnd cessation) link then
    monthlyNet * (min months 36 : Nat) * cpiCoef / 100000
  else 0

/-- Ceased on 1 March 2024: the ban ends on Sunday, 1 March 2026, and does not pass to the 2nd. -/
example : [1, 2].map (fun d => directorRepayment (directorBanApplies false false false)
      ⟨2024, 3, 1⟩ (some ⟨2026, 3, d⟩) 100000 40 100000) = [3600000, 0] ∧
    directorRepayment (directorBanApplies true false false)
      ⟨2024, 3, 1⟩ (some ⟨2025, 3, 1⟩) 100000 40 100000 = 0 := by
  decide +kernel

theorem board_repays_more (net : Cents) (c : Date) (link : Option Date)
    (h : linkWithin c (banEnd c) link = true) :
    boardRepayment true c link net 72 0 100000 =
      2 * directorRepayment true c link net 72 100000 := by
  have hd : linkWithin c (directorBanEnd c) link = true := h
  simp [boardRepayment, directorRepayment, h, hd]; unfold Cents at *; omega

/-! ## anexo art. 41 -/

/-- Source: Lei 67/2013 [anexo] art. 41 n.º 3 (vigor 1900-01-01). A public consultation open from
`start` to `finish` lasts at least 30 working days, or the period of the statutes; duly reasoned
urgency justifies a shorter one, of at least one working day. -/
def consultationOk (start finish : Date) (statutePeriod : Option Nat)
    (urgentReasoned : Bool) : Bool :=
  let days := if urgentReasoned then 1 else statutePeriod.getD 30
  decide (fimDiasUteis start days ≤ finish)

/-- Opened on 2 March 2026: 30 consecutive days, to 1 April, are not enough; 30 working days end on
14 April. The urgency does not waive the consultation. -/
example : [(4, 1), (4, 14)].map (fun (m, d) =>
      consultationOk ⟨2026, 3, 2⟩ ⟨2026, m, d⟩ none false) = [false, true] ∧
    [2, 3].map (fun d => consultationOk ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ none true) = [false, true] := by
  decide +kernel

/-! ## anexo art. 44 -/

/-- Source: Lei 67/2013 [anexo] art. 44 (vigor 1900-01-01). The deadline set by the regulator for information and
documents cannot exceed 30 days. -/
def infoDeadlineValid (days : Nat) : Bool := days ≤ 30

/-- Source: Lei 67/2013 [anexo] art. 44 (vigor 1900-01-01). Last day to supply requested
information. -/
def infoDue (request : Date) (days : Nat) : Option Date :=
  if infoDeadlineValid days then some (fimDiasUteis request days) else none

/-! ## anexo art. 45 -/

inductive Approval | approved | refused | tacitlyApproved | pending deriving DecidableEq, Repr

/-- Source: Lei 67/2013 [anexo] art. 45 n.os 4–7 (vigor 1900-01-01). Status on day `today` of the
documents received on `receipt`. `decision` is the express decision and its date (true = approve):
it counts if taken by `today` and by the end of the 60 working days; after them, silence is tacit
approval. -/
def approvalStatus (receipt today : Date) (decision : Option (Date × Bool)) : Approval :=
  let limit := fimDiasUteis receipt 60
  match decision.filter fun p => decide (p.1 ≤ today) && decide (p.1 ≤ limit) with
  | some (_, true) => .approved
  | some (_, false) => .refused
  | none => if limit < today then .tacitlyApproved else .pending

/-- Received on 2 March 2026, the 60 working days end on 27 May: a refusal of 30 June is too late,
one of 27 May counts, and one dated after `today` does not exist yet. -/
example : fimDiasUteis ⟨2026, 3, 2⟩ 60 = ⟨2026, 5, 27⟩ ∧
    approvalStatus ⟨2026, 3, 2⟩ ⟨2026, 6, 30⟩ (some (⟨2026, 6, 30⟩, false)) = .tacitlyApproved ∧
    approvalStatus ⟨2026, 3, 2⟩ ⟨2026, 6, 30⟩ (some (⟨2026, 5, 27⟩, false)) = .refused ∧
    approvalStatus ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ (some (⟨2026, 4, 2⟩, false)) = .pending := by
  decide +kernel

/-- Source: Lei 67/2013 [anexo] art. 45 n.º 6 (vigor 1900-01-01). Admissible grounds of refusal. A
refusal without one is unlawful, but is still an express decision for `approvalStatus`. -/
def refusalGrounded (illegal harmful unfavourableCouncil : Bool) : Bool := illegal || harmful || unfavourableCouncil

/-- Source: Lei 67/2013 [anexo] art. 45 n.º 8 (vigor 1900-01-01). Donations/legacies, immovable property and
statutory patrimonial acts are legally ineffective without prior authorization of both ministers. -/
def patrimonialActEffective (authFinance authSector : Bool) : Bool := authFinance && authSector

/-- With no express decision dated by the end of the 60 working days, the documents are tacitly
approved once it passes: a later decision does not undo it. -/
theorem silence_is_approval (r t : Date) (decision : Option (Date × Bool))
    (h : fimDiasUteis r 60 < t) (late : ∀ p, decision = some p → fimDiasUteis r 60 < p.1) :
    approvalStatus r t decision = .tacitlyApproved := by
  have hf : (decision.filter fun p =>
      decide (p.1 ≤ t) && decide (p.1 ≤ fimDiasUteis r 60)) = none := by
    cases decision with
    | none => rfl
    | some p =>
      have : ¬ p.1 ≤ fimDiasUteis r 60 := Nat.not_le.mpr (late p rfl)
      simp [Option.filter, this]
  simp only [approvalStatus, hf, if_pos h]

end Law.Acts.Lei_67_2013.P007
