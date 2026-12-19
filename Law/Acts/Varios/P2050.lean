import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 2050: small acts (dissolution of CN SGPS, superior courts, revision of military careers, IGAE
# database, wildfire credit line 2003, tax liquidating courts, post-operative drug dispensing, CCCM, Universidade
# Europeia)

## Articles formalized
* DL 241/1995 art. 1 (dissolution without public deed, registration within 5 working days of entry into force),
  art. 5 (liquidators after that period, liquidation closed by 1995-12-31).
* DL 177/2000 art. 7 (decree-law adapting support services within 120 days).
* DL 197/2000 art. 3 (substantive proof condition, 20-day reply to a request for complementary proof), art. 5
  (one-year mandate, extendable by an equal period), art. 10 (all members present, three-quarters majority).
* DL 236/2000 art. 4 (biennial update of internal-management data, lawful sources of personal data), art. 8
  (retention 6 / 15 years, review every 2 / 5 years, immediate deletion if unfounded, deletion on extinction unless
  kept for investigation for at most 3 years).
* DL 253/2003 art. 5 (IAPMEI guarantee up to 66,7 %), art. 6 (loan = min(90 %, eligible − indemnities), cap
  500 000 €, 7 years with 2 years grace, rate ≤ EURIBOR 180d + 100 bp, 50 % subsidy), art. 7 (lists within 10 working
  days, minimum content a)–h), weekly updates), art. 8–10 (working-day deadlines of the instruction chain).
* DL 182/2007 art. 4 (period of at most two years unless extended, ranking by classification then seniority, return
  to the original post), art. 5 (transfer of pending tax cases entered up to 2005-12-31).
* DL 13/2009 art. 1 (definition of ambulatory surgery), art. 2 (which drugs may be dispensed, 7-day ceiling, at
  discharge, free of charge in the network), art. 3 (despacho within 30 days of publication).
* DL 20/2012 art. 6 (membership of the conselho científico, election by simple majority, 3-year term, unpaid),
  art. 7 (five external members, at least two abroad whenever possible, 3-year renewable term, unpaid).
* DL 87/2013 art. 5 (teaching only in Lisboa and Loures, in premises approved by despacho), art. 7 (installation
  regime for at most five academic years from 2013-2014).

## Modelling choices and readings
* Working days are a caller-supplied predicate on day numbers, counted with `Law.Prazos.addC` (trigger day excluded).
  Calendar-day periods ("120 dias", "20 dias", "30 dias") are counted on day numbers / `Date.addDays`, trigger excluded;
  none of these articles says how to count.
* Entry-into-force dates of DL 241/1995, DL 177/2000 and DL 253/2003 are parameters (the articles only say "a contar da
  data de entrada em vigor"). Publication dates (DL 13/2009: 2009-01-12) come from the DB header of the article.
* Years are added on the calendar label (`plusYears`), compared by `Date.key`; the 29 February edge is not treated.
* DL 253/2003 art. 6: 90 % and the 50 % subsidy are floored to the cent / milli-percent (the text does not round);
  indemnities above the eligible expenses give a loan of 0. 100 p.b. = 1 % = 1000 milli-percent.
* DL 253/2003 art. 10 n.º 2 gives no trigger for the 2 working days; it is read as running from the receipt of the
  last of the elements named in n.º 1 (insurer's evaluation, pro-forma invoices, quotes).
* DL 197/2000 art. 10: the CA has 8 members (Lei 43/1999 art. 5 n.º 1: one general officer and seven vogais); with
  everyone present, "três quartos dos votos" is read as favourable votes × 4 ≥ 3 × votes cast.
* DL 197/2000 art. 5 n.º 2 "prorrogável, por igual período": read as a single extension (max 2 years); the
  repeatable reading is also defined and `mandate_readings_differ` gives the case where they part.
* DL 20/2012 art. 6 n.º 2 "maioria simples dos votos expressos" is read as a plurality (strictly more votes than
  every other candidate); `plurality_not_absolute` shows it differs from an absolute majority.
* DL 13/2009 art. 2 n.º 3 ("São ainda dispensados analgésicos estupefacientes") is read as adding a group to n.º 2,
  so the route/form limits of n.º 2 still apply to tramadol and codeine.
* Judgment inputs (Bool): necessity and legal habilitation (DL 236/2000), the causal link of the military's career
  change (DL 197/2000 art. 3 n.º 3), clinical necessity and expected pain (DL 13/2009), competence and "sempre que
  possível" (DL 20/2012 art. 7), adequacy of premises (DL 87/2013 art. 5).

## Notes (not findings)
* DL 236/2000 art. 8 n.º 3 allows investigative retention for "o prazo máximo de três anos" after extinction etc.,
  without saying whether this may run past the 6-year ceiling of n.º 2 a). Both readings are defined;
  `retention_readings_differ` gives the case (extinction in year 5, data kept in year 7). The text does not settle it,
  but neither reading empties a rule, so it is left as a note.
* DL 236/2000 art. 4 n.º 2 (update of internal-management information every 2 years) and art. 8 n.º 2 b) (review of
  the need to keep it every 5 years) are different duties, not a conflict.
* DL 13/2009 art. 2 n.º 2: the route "tópica" is admitted, but the closed list of formulations has no topical form
  other than colírios, so creams or ointments can never be dispensed (`topical_only_eyedrops`).
* DL 241/1995 art. 5 n.º 2 and DL 87/2013 art. 7 are fixed-date rules now spent (1995; 2017-2018), still formalized.

## Findings
None.

## Left out
DL 197/2000 art. 3 n.º 1-2 (means of proof, documents the CA may request), DL 236/2000 art. 4 n.º 1, 3 (data
quality, open-textured), DL 253/2003 art. 6 n.º 3 and art. 9 n.º 1, 4 (protocols), DL 182/2007 art. 4 n.º 1-2, 4
(creation, installation and extinction by portaria), DL 20/2012 art. 6 n.º 3-6 and art. 7 n.º 2-3 (competences).
DL 20/2012 art. 4 (list of organs) is triaged.
-/

namespace Law.Acts.Varios.P2050

open Law
open Law.Prazos

/-- Same calendar label `k` years later (29 February not treated). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-! ## DL 241/1995 (dissolution of CN - Comunicações Nacionais, SGPS) -/

/-- Source: DL 241/1995 [corpo] art. 1 n.º 2 (vigor 1900-01-01). The registration of the dissolution is promoted
ex officio "no prazo de cinco dias úteis a contar da data de entrada em vigor": last day for registration, given the
entry-into-force day `e` and a working-day predicate `wd`. -/
def cnRegistrationDeadline (wd : Nat → Bool) (e : Nat) : Nat := addC wd e 5

/-- Source: DL 241/1995 [corpo] art. 1 n.º 1 e 2 (vigor 1900-01-01). The dissolution is valid without public deed;
the registration is timely iff made within the 5 working days. -/
def cnDissolutionRegular (wd : Nat → Bool) (e registrationDay : Nat) (_publicDeed : Bool) : Bool :=
  e ≤ registrationDay && registrationDay ≤ cnRegistrationDeadline wd e

/-- Source: DL 241/1995 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Once the period of art. 1 n.º 2 has elapsed, a
member of the board of directors is liquidator iff in office and with executive functions. -/
def cnIsLiquidator (wd : Nat → Bool) (e day : Nat) (inOffice executive : Bool) : Bool :=
  decide (cnRegistrationDeadline wd e < day) && inOffice && executive

/-- Source: DL 241/1995 [corpo] art. 5 n.º 2 (vigor 1900-01-01). The liquidation must be closed by 1995-12-31. -/
def cnLiquidationTimely (closed : Date) : Bool := decide (closed ≤ (⟨1995, 12, 31⟩ : Date))

/-- Nobody is liquidator during the registration period: the liquidators only take over after the 5th working day. -/
theorem cn_no_liquidator_before_deadline (wd : Nat → Bool) (e day : Nat) (b c : Bool)
    (h : day ≤ cnRegistrationDeadline wd e) : cnIsLiquidator wd e day b c = false := by
  simp [cnIsLiquidator]; omega

/-! ## DL 177/2000 -/

/-- Source: DL 177/2000 [corpo] art. 7 (vigor 1900-01-01). The decree-law adapting the support services of the
superior courts to the autonomy regime must be approved "no prazo de 120 dias" (calendar days from entry into force
`e`). -/
def supportServicesDecreeTimely (e approvalDay : Nat) : Bool :=
  e ≤ approvalDay && approvalDay ≤ e + 120

/-! ## DL 197/2000 (revision of military careers, Lei 43/1999) -/

/-- Source: DL 197/2000 [corpo] art. 3 n.º 3 (vigor 1900-01-01). The proof must show (i) that the military was
removed, left, or had the career interrupted or anomalously altered, (ii) as a consequence of direct participation in
the transition to democracy of 25 April 1974 or of involvement in its development. -/
def proofSuffices (removedOrLeft careerInterruptedOrAltered : Bool)
    (directParticipation involvement : Bool) (causalLink : Bool) : Bool :=
  (removedOrLeft || careerInterruptedOrAltered) && (directParticipation || involvement) && causalLink

/-- Source: DL 197/2000 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Complementary information or proof requested from
an applicant is due in writing "no prazo de 20 dias" from the notification. -/
def complementaryProofTimely (notifiedDay replyDay : Nat) (inWriting : Bool) : Bool :=
  inWriting && notifiedDay ≤ replyDay && replyDay ≤ notifiedDay + 20

/-- Source: DL 197/2000 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Mandate of one year, "prorrogável, por igual
período" by the Council of Ministers: end of the mandate under the single-extension reading. -/
def caMandateEnd (start : Date) (extended : Bool) : Date :=
  plusYears start (if extended then 2 else 1)

/-- Source: DL 197/2000 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Repeatable reading: each extension adds one year. -/
def caMandateEndRepeatable (start : Date) (extensions : Nat) : Date :=
  plusYears start (1 + extensions)

/-- The two readings of "prorrogável, por igual período" coincide up to one extension and part at the second. -/
theorem mandate_readings_differ (s : Date) :
    caMandateEndRepeatable s 1 = caMandateEnd s true ∧ caMandateEndRepeatable s 0 = caMandateEnd s false ∧
    caMandateEndRepeatable s 2 ≠ caMandateEnd s true := by
  simp [caMandateEndRepeatable, caMandateEnd, plusYears]

/-- Source: Lei 43/1999 [decreto] art. 5 n.º 1 (vigor 1999-06-11). The commission is one general officer (president)
and seven vogais: 8 members. -/
def caMembers : Nat := 1 + 7

/-- Source: DL 197/2000 [corpo] art. 10 (vigor 2001-02-20). The CA works only with all members present and decides by
a three-quarters majority of the votes. -/
def caDecides (present votesCast favour : Nat) : Bool :=
  present == caMembers && favour ≤ votesCast && 3 * votesCast ≤ 4 * favour

/-- With all 8 members voting, a decision needs at least 6 favourable votes. -/
theorem ca_needs_six : ∀ f, f ≤ 8 → (caDecides 8 8 f = true ↔ 6 ≤ f) := by decide

/-- One absent member blocks any decision, even if all others agree. -/
theorem ca_absence_blocks (v f : Nat) : caDecides 7 v f = false := by
  simp [caDecides, caMembers]

/-! ## DL 236/2000 (GESTIGAE database of the IGAE) -/

/-- Source: DL 236/2000 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Other information on internal management is updated
every two years: an update is due no later than two years after the last one. -/
def internalInfoUpToDate (lastUpdate today : Date) : Bool :=
  decide (today.key ≤ (plusYears lastUpdate 2).key)

/-- Sources of personal data in GESTIGAE (art. 4 n.º 4 and 5). -/
inductive DataSource
  | processDocument   -- n.º 4: documents in the processes or loose documents entering the IGAE
  | otherBody         -- n.º 5: information received/known from other police bodies or public services
  deriving DecidableEq, Repr

/-- Source: DL 236/2000 [corpo] art. 4 n.º 4 e 5 (vigor 1900-01-01). Collection from process documents is always
allowed; collection from other bodies requires that it be obtained in the exercise of IGAE's functions, that it be
necessary, and that a legal habilitation exist. -/
def collectionLawful (src : DataSource) (inExercise necessary legalHabilitation : Bool) : Bool :=
  match src with
  | .processDocument => true
  | .otherBody => inExercise && necessary && legalHabilitation

/-- Categories of data with their own retention period (art. 8 n.º 2). -/
inductive DataCat | illicit | internal
  deriving DecidableEq, Repr

/-- Source: DL 236/2000 [corpo] art. 8 n.º 2 a) e b) (vigor 1900-01-01). Retention ceiling (years) and review
interval (years): illicit activities 6 / 2, internal management 15 / 5. -/
def retention : DataCat → Nat × Nat
  | .illicit => (6, 2)
  | .internal => (15, 5)

/-- Events of art. 8 n.º 3 (extinction of the proceedings, prescription, serving of the sentence, amnesty,
acquittal), with the date on which the first occurred. -/
structure Extinction where
  date : Date
  keptForInvestigation : Bool   -- conservation "justificada para fins investigatórios"
  reasonRecorded : Bool         -- the reason for keeping is recorded
  deriving Repr

/-- Source: DL 236/2000 [corpo] art. 8 n.º 1 a 3 (vigor 1900-01-01). May personal data registered on `reg` still be
kept on `today`? Only while strictly necessary (n.º 1); within the category ceiling (n.º 2); illicit-activity data are
erased at once if the grounds prove unfounded (n.º 2 a)); after an n.º 3 event, only if kept for investigation with
the reason recorded, for at most 3 years from the event. Main reading: the n.º 3 window stays inside the n.º 2
ceiling. -/
def mayKeep (cat : DataCat) (reg today : Date) (necessary unfounded : Bool) (ext : Option Extinction) : Bool :=
  necessary && !(cat == .illicit && unfounded) &&
  decide (today.key < (plusYears reg (retention cat).1).key) &&
  match ext with
  | none => true
  | some x => decide (today.key < x.date.key) ||
      (x.keptForInvestigation && x.reasonRecorded && decide (today.key < (plusYears x.date 3).key))

/-- Source: DL 236/2000 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Alternative reading: after an n.º 3 event the
3-year investigative window applies on its own, even past the n.º 2 ceiling. -/
def mayKeepExtended (cat : DataCat) (reg today : Date) (necessary unfounded : Bool) (ext : Option Extinction) : Bool :=
  necessary && !(cat == .illicit && unfounded) &&
  match ext with
  | none => decide (today.key < (plusYears reg (retention cat).1).key)
  | some x =>
      (decide (today.key < x.date.key) && decide (today.key < (plusYears reg (retention cat).1).key)) ||
      (x.keptForInvestigation && x.reasonRecorded && decide (today.key < (plusYears x.date 3).key))

/-- Source: DL 236/2000 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Dates on which the need to keep the data must be
reassessed: every review interval within the ceiling. -/
def reviewDates (cat : DataCat) (reg : Date) : List Date :=
  let (cap, step) := retention cat
  (List.range (cap / step)).map (fun k => plusYears reg (step * (k + 1)))

/-- Illicit-activity data are reviewed at 2, 4 and 6 years; internal data at 5, 10 and 15 years. -/
theorem review_schedule (reg : Date) :
    reviewDates .illicit reg = [plusYears reg 2, plusYears reg 4, plusYears reg 6] ∧
    reviewDates .internal reg = [plusYears reg 5, plusYears reg 10, plusYears reg 15] := by
  simp [reviewDates, retention, List.range, List.range.loop]

/-- Unfounded illicit-activity data must go at once, whatever else holds. -/
theorem unfounded_erased (reg today : Date) (n : Bool) (e : Option Extinction) :
    mayKeep .illicit reg today n true e = false := by
  simp [mayKeep]

/-- The two readings of n.º 3 part: illicit-activity data registered on 2000-01-01, extinction on 2005-01-01, kept for
investigation with the reason recorded; on 2007-01-01 they may be kept only under the extended reading. -/
theorem retention_readings_differ :
    let x : Extinction := ⟨⟨2005, 1, 1⟩, true, true⟩
    mayKeep .illicit ⟨2000, 1, 1⟩ ⟨2007, 1, 1⟩ true false (some x) = false ∧
    mayKeepExtended .illicit ⟨2000, 1, 1⟩ ⟨2007, 1, 1⟩ true false (some x) = true := by decide

/-! ## DL 253/2003 (credit line for firms hit by the 2003 wildfires) -/

/-- Source: DL 253/2003 [corpo] art. 5 (vigor 1900-01-01). The IAPMEI guarantees capital and interest due at each
moment "até 66,7 % do seu valor": a guaranteed amount `g` (cents) is within the limit for `due` (cents). -/
def guaranteeWithinLimit (due g : Cents) : Bool :=
  decide (0 ≤ g) && decide (1000 * g ≤ 667 * due)

/-- Source: DL 253/2003 [corpo] art. 6 n.º 1 a) e b) (vigor 1900-01-01). Loan amount: the lesser of 90 % of the
eligible expenses and the eligible expenses minus insurance indemnities, capped at 500 000 € per firm. -/
def loanAmount (eligible indemnities : Cents) : Cents :=
  min (min (eligible * 9 / 10) (max 0 (eligible - indemnities))) 50000000

/-- Source: DL 253/2003 [corpo] art. 6 n.º 1 c) (vigor 1900-01-01). Term of 7 years with 2 years of grace on capital
and interest: capital and interest are paid only in years 3 to 7 of the loan (year index 1-based). -/
def repaymentYear (year : Nat) : Bool := 2 < year && year ≤ 7

/-- Source: DL 253/2003 [corpo] art. 6 n.º 1 d) (vigor 1900-01-01). The rate used for the subsidy may not exceed
EURIBOR 180 days + 100 b.p. (milli-percent: + 1000). -/
def subsidisableRate (euribor180 rate : Rate) : Rate := min rate (euribor180 + 1000)

/-- Source: DL 253/2003 [corpo] art. 6 n.º 1 e) (vigor 1900-01-01). IAPMEI subsidises 50 % of the rate of d). -/
def subsidy (euribor180 rate : Rate) : Rate := subsidisableRate euribor180 rate / 2

/-- Source: DL 253/2003 [corpo] art. 6 n.º 2 (vigor 1900-01-01). IAPMEI's share of any collateral in an operation
is proportional to its responsibility: share (numerator over the loan) equals the guaranteed amount. -/
def iapmeiCollateralShare (collateral guaranteed loan : Cents) : Cents :=
  if loan = 0 then 0 else collateral * guaranteed / loan

/-- The loan never exceeds 500 000 € nor 90 % of the eligible expenses. -/
theorem loan_bounds (e i : Int) : loanAmount e i ≤ (50000000 : Int) ∧ loanAmount e i ≤ e * 9 / 10 := by
  unfold loanAmount; unfold Cents at *; constructor <;> omega

/-- When indemnities are at most 10 % of the eligible expenses, the 90 % limb binds (below the ceiling). -/
theorem ninety_binds (e i : Cents) (hi : 0 ≤ i) (h : 10 * i ≤ e) (hc : e * 9 / 10 ≤ 50000000) :
    loanAmount e i = e * 9 / 10 := by
  unfold loanAmount; unfold Cents at *; omega

/-- The 90 % limb is the binding one up to 555 555,56 € of eligible expenses (no indemnities); above that the cap does. -/
theorem cap_kicks_in : loanAmount 55555556 0 = 50000000 ∧ loanAmount 55555555 0 = 49999999 := by decide

/-- The guarantee on the largest possible loan is at most 333 500 €. -/
theorem max_guarantee (e i g : Cents) (h : guaranteeWithinLimit (loanAmount e i) g = true) : g ≤ 33350000 := by
  have hb := (loan_bounds e i).1
  simp [guaranteeWithinLimit] at h
  unfold Cents at *; omega

/-- Repayment runs for exactly five years (years 3 to 7). -/
theorem five_repayment_years : ((List.range 10).filter repaymentYear).length = 5 := by decide

/-- The subsidy is at most half of EURIBOR + 1 %, whatever the contractual rate. -/
theorem subsidy_bound (eu r : Rate) : 2 * subsidy eu r ≤ eu + 1000 := by
  unfold subsidy subsidisableRate; unfold Rate at *; omega

/-- Minimum content of the mayors' lists (art. 7 n.º 2 a)-h)). -/
structure FirmListEntry where
  name : Bool
  nif : Bool
  location : Bool
  contact : Bool
  assetsAndInsurance : Bool
  capacityLoss : Bool
  jobsAffected : Bool
  cae : Bool
  deriving Repr

/-- Source: DL 253/2003 [corpo] art. 7 n.º 2 (vigor 2011-12-01). A list entry carries the minimum information iff
all of a) to h) are present. -/
def entryComplete (x : FirmListEntry) : Bool :=
  x.name && x.nif && x.location && x.contact && x.assetsAndInsurance && x.capacityLoss && x.jobsAffected && x.cae

/-- Source: DL 253/2003 [corpo] art. 7 n.º 1 (vigor 2011-12-01). The lists are communicated to the IAPMEI within 10
working days of entry into force. -/
def listsTimely (wd : Nat → Bool) (e sentDay : Nat) : Bool := e ≤ sentDay && sentDay ≤ addC wd e 10

/-- Source: DL 253/2003 [corpo] art. 7 n.º 4 (vigor 2011-12-01). Weekly notice of newly affected firms: successive
communications (day numbers, ascending) are at most 7 days apart. -/
def weeklyNotices : List Nat → Bool
  | a :: b :: rest => decide (a ≤ b ∧ b ≤ a + 7) && weeklyNotices (b :: rest)
  | _ => true

/-- Source: DL 253/2003 [corpo] art. 8 n.º 1 (vigor 2011-12-01). IAPMEI seeks the eligibility information within 2
working days of receiving the information validated by the mayors. -/
def iapmeiRequestDeadline (wd : Nat → Bool) (received : Nat) : Nat := addC wd received 2

/-- Source: DL 253/2003 [corpo] art. 8 n.º 2 a 4 (vigor 2011-12-01). Social security, the tax office and the regional
directorates of economy answer within 3 working days (of the request). -/
def entityReplyDeadline (wd : Nat → Bool) (requested : Nat) : Nat := addC wd requested 3

/-- Source: DL 253/2003 [corpo] art. 9 n.º 2 (vigor 2011-12-01). After receiving the information of art. 8, IAPMEI asks
a protocol insurer for the damage evaluation within 2 working days. -/
def insurerRequestDeadline (wd : Nat → Bool) (infoReceived : Nat) : Nat := addC wd infoReceived 2

/-- Source: DL 253/2003 [corpo] art. 9 n.º 3 (vigor 2011-12-01). The insurer evaluates the loss within 5 working days. -/
def insurerEvaluationDeadline (wd : Nat → Bool) (requested : Nat) : Nat := addC wd requested 5

/-- Source: DL 253/2003 [corpo] art. 10 n.º 1 e 2 (vigor 1900-01-01). IAPMEI determines the eligible expenses on
receipt of the evaluation, pro-forma invoices and quotes, and notifies the firm (amount and credit institutions)
within 2 working days, counted here from the last of those receipts. -/
def eligibleNoticeDeadline (wd : Nat → Bool) (evaluationReceived documentsReceived : Nat) : Nat :=
  addC wd (max evaluationReceived documentsReceived) 2

/-- If every step of art. 8-10 uses its full period (and the firm's documents are in), the firm is notified at the
latest on the 14th working day after IAPMEI received the mayors' validated information. -/
theorem instruction_chain_14 (wd : Nat → Bool) (r docs : Nat) (hd : docs ≤ r) :
    eligibleNoticeDeadline wd
      (insurerEvaluationDeadline wd (insurerRequestDeadline wd
        (entityReplyDeadline wd (iapmeiRequestDeadline wd r)))) docs = addC wd r 14 := by
  have hge : docs ≤ addC wd (addC wd (addC wd (addC wd r 2) 3) 2) 5 := by
    have := addC_ge wd (addC wd (addC wd (addC wd r 2) 3) 2) 5
    have := addC_ge wd (addC wd (addC wd r 2) 3) 2
    have := addC_ge wd (addC wd r 2) 3
    have := addC_ge wd r 2
    omega
  simp only [eligibleNoticeDeadline, insurerEvaluationDeadline, insurerRequestDeadline, entityReplyDeadline,
    iapmeiRequestDeadline, Nat.max_eq_left hge]
  rw [← addC_add, ← addC_add, ← addC_add, ← addC_add]

/-! ## DL 182/2007 (liquidating tax courts) -/

/-- Source: DL 182/2007 [corpo] art. 4 n.º 3 (vigor 1900-01-01). A juízo liquidatário operates at most two years from
installation, unless extended by portaria (after hearing the CSTAF). -/
def juizoOperating (installed today : Date) (extendedTo : Option Date) : Bool :=
  decide (installed.key ≤ today.key) &&
  (decide (today.key ≤ (plusYears installed 2).key) ||
    match extendedTo with
    | some d => decide (today.key ≤ d.key)
    | none => false)

/-- A candidate judge for the juízos liquidatários. -/
structure Candidate where
  classification : Nat   -- higher is better
  seniority : Nat        -- days of service
  deriving Repr, DecidableEq

/-- Source: DL 182/2007 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Ranking: by service classification and, within the
same classification, by seniority. `ranksAbove a b`: a is placed strictly before b. -/
def ranksAbove (a b : Candidate) : Bool :=
  b.classification < a.classification || (a.classification == b.classification && b.seniority < a.seniority)

/-- Classification dominates: any better classification wins regardless of seniority. -/
theorem classification_dominates (a b : Candidate) (h : b.classification < a.classification) :
    ranksAbove a b = true ∧ ranksAbove b a = false := by
  simp [ranksAbove]; omega

/-- The ranking is asymmetric, and two candidates tie only with equal classification and seniority. -/
theorem ranking_total (a b : Candidate) :
    ¬ (ranksAbove a b = true ∧ ranksAbove b a = true) ∧
    (ranksAbove a b = false → ranksAbove b a = false →
      a.classification = b.classification ∧ a.seniority = b.seniority) := by
  simp [ranksAbove]; omega

/-- Source: DL 182/2007 [corpo] art. 4 n.º 6 (vigor 1900-01-01). A judge appointed to a juízo liquidatário keeps the
original post (and may return on extinction) iff already serving in an administrative or tax court when appointed. -/
def keepsOriginalPost (servingInAdminOrTaxCourtAtAppointment : Bool) : Bool := servingInAdminOrTaxCourtAtAppointment

/-- The six courts of origin and their liquidating juízos (art. 4 n.º 1, art. 5). -/
inductive Court | lisboa | porto | coimbra | leiria | sintra | viseu
  deriving DecidableEq, Repr

/-- Source: DL 182/2007 [corpo] art. 5 n.º 1 a 6 (vigor 1900-01-01). On installation of the juízo of court `c`, a case
is transferred iff pending, of tax-court competence, and entered in that court by 2005-12-31. (Each court's cases go to
its own juízo; for Lisboa, cases of the TAF de Lisboa go to the juízo of the Tribunal Tributário de Lisboa.) -/
def transfersToJuizo (_c : Court) (pending taxCompetence : Bool) (entered : Date) : Bool :=
  pending && taxCompetence && decide (entered.key ≤ (⟨2005, 12, 31⟩ : Date).key)

/-- Cases entered from 2006-01-01 stay in the ordinary court. -/
theorem from_2006_not_transferred (c : Court) (p t : Bool) (d : Date) (h : (⟨2006, 1, 1⟩ : Date).key ≤ d.key) :
    transfersToJuizo c p t d = false := by
  simp [transfersToJuizo, Date.key] at *; omega

/-! ## DL 13/2009 (dispensing of drugs after ambulatory surgery) -/

inductive Anaesthesia | general | locoregional | local | none
  deriving DecidableEq, Repr

/-- Source: DL 13/2009 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Ambulatory surgery: a programmed surgical intervention
under general, locoregional or local anaesthesia, usually done as in-patient, with a stay of less than 24 hours. -/
def ambulatorySurgery (programmed usuallyInpatient : Bool) (an : Anaesthesia) (stayHours : Nat) : Bool :=
  programmed && usuallyInpatient && an != .none && decide (stayHours < 24)

inductive Route | oral | rectal | topical | other
  deriving DecidableEq, Repr

inductive Form | oralSolid | oralLiquid | suppository | eyeDrops | other
  deriving DecidableEq, Repr

inductive Group
  | analgesic | narcoticAnalgesic | nsaid | antiemetic | gastricProtector | ppi | other
  deriving DecidableEq, Repr

/-- Source: DL 13/2009 [corpo] art. 2 n.º 2 (vigor 2013-06-05). Route oral, rectal or topical and form among oral
solid/liquid, suppositories or eye drops. -/
def routeFormOk (r : Route) (f : Form) : Bool :=
  (r == .oral || r == .rectal || r == .topical) && f != .other

/-- Source: DL 13/2009 [corpo] art. 2 n.º 2 e 3 (vigor 2013-06-05). Groups a)-e); narcotic analgesics are excluded
from a) but dispensed under n.º 3 when the expected post-operative pain is not controllable by NSAIDs alone and more
effective analgesics are needed. -/
def groupOk (g : Group) (painBeyondNsaids : Bool) : Bool :=
  match g with
  | .analgesic | .nsaid | .antiemetic | .gastricProtector | .ppi => true
  | .narcoticAnalgesic => painBeyondNsaids
  | .other => false

/-- Source: DL 13/2009 [corpo] art. 2 n.º 1 a 5 (vigor 2013-06-05). A dispensing by the hospital pharmacy is lawful
iff clinically necessary because of the ambulatory surgery, the drug meets route/form and group, the quantity covers at
most 7 days of treatment, and it is handed over at discharge. -/
def dispensingLawful (clinicalNeed : Bool) (r : Route) (f : Form) (g : Group) (painBeyondNsaids : Bool)
    (treatmentDays : Nat) (atDischarge : Bool) : Bool :=
  clinicalNeed && routeFormOk r f && groupOk g painBeyondNsaids && decide (treatmentDays ≤ 7) && atDischarge

/-- Source: DL 13/2009 [corpo] art. 2 n.º 6 (vigor 2013-06-05). In establishments of the network of Lei 27/2002 the
dispensing is free of charge for the patient: amount charged. -/
def patientCharge (inNetwork : Bool) (price : Cents) : Cents := if inNetwork then 0 else price

/-- A topical drug can only be dispensed as eye drops: creams and ointments are outside the closed list of forms. -/
theorem topical_only_eyedrops (f : Form) (c p : Bool) (g : Group) (d : Nat) (a : Bool)
    (h : dispensingLawful c .topical f g p d a = true) : f ≠ .other := by
  intro hf; subst hf; simp [dispensingLawful, routeFormOk] at h

/-- Tramadol-type drugs need the n.º 3 pain condition; ordinary analgesics do not. -/
theorem narcotic_needs_pain (c : Bool) (r : Route) (f : Form) (d : Nat) (a : Bool) :
    dispensingLawful c r f .narcoticAnalgesic false d a = false := by
  simp [dispensingLawful, groupOk]

/-- Source: DL 13/2009 [corpo] art. 3 (vigor 1900-01-01). The despacho on packaging and traceability is due within 30
days of publication (DR of 2009-01-12). -/
def despachoDeadline : Date := Date.addDays ⟨2009, 1, 12⟩ 30

example : despachoDeadline = ⟨2009, 2, 11⟩ := by decide

/-! ## DL 20/2012 (CCCM, I. P.) -/

/-- Career positions relevant to art. 6 n.º 1 (ordered within each career). -/
inductive Position
  | researcherBelowAuxiliar | investigadorAuxiliar | investigadorPrincipal | investigadorCoordenador
  | teacherBelowAuxiliar | professorAuxiliar | professorAssociado | professorCatedratico
  | none
  deriving DecidableEq, Repr

/-- Source: DL 20/2012 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Member of the conselho científico: works at the CCCM
in any capacity (scholarship holders included, any nationality) and holds a doctorate or equivalent, or passed the
exams of art. 10 of DL 124/99, or is in the research career at investigador auxiliar or above, or in the university
teaching career at professor auxiliar or above. -/
def scientificCouncilMember (worksAtCCCM doctorate art10Exams : Bool) (p : Position) : Bool :=
  worksAtCCCM && (doctorate || art10Exams ||
    match p with
    | .investigadorAuxiliar | .investigadorPrincipal | .investigadorCoordenador
    | .professorAuxiliar | .professorAssociado | .professorCatedratico => true
    | _ => false)

/-- Source: DL 20/2012 [corpo] art. 6 n.º 2 (vigor 1900-01-01). The president is elected among the members by secret
ballot and simple majority of the votes cast (plurality: strictly more votes than every other candidate), for 3
years. `votes`: votes per candidate; `i`: index of the candidate. -/
def presidentElected (secretBallot : Bool) (votes : List Nat) (i : Nat) : Bool :=
  secretBallot && decide (i < votes.length) &&
  (List.range votes.length).all (fun j => j == i || votes.getD j 0 < votes.getD i 0)

/-- Source: DL 20/2012 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Term of the president: three years. -/
def presidentTermEnd (elected : Date) : Date := plusYears elected 3

/-- Source: DL 20/2012 [corpo] art. 6 n.º 7 e art. 7 n.º 5 (vigor 1900-01-01). Participation in the conselho
científico and in the unidade de acompanhamento is unpaid. -/
def membershipPay : Cents := 0

/-- A simple majority is not an absolute one: 4 votes of 10 elect against 3 and 3. -/
theorem plurality_not_absolute : presidentElected true [4, 3, 3] 0 = true ∧ ¬ (2 * 4 > 4 + 3 + 3) := by decide

/-- Source: DL 20/2012 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The unidade de acompanhamento: five individuals,
all external to the CCCM and of recognised competence, appointed by the minister on proposal of the president; at
least two working in non-national institutions "sempre que possível". -/
def monitoringUnitValid (members external competent foreign : Nat) (foreignPossible appointedOnProposal : Bool) :
    Bool :=
  members == 5 && external == 5 && competent == 5 && appointedOnProposal &&
  (!foreignPossible || decide (2 ≤ foreign))

/-- Source: DL 20/2012 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Three-year term, renewable for equal periods: end
after `renewals` renewals. -/
def monitoringTermEnd (start : Date) (renewals : Nat) : Date := plusYears start (3 * (1 + renewals))

/-! ## DL 87/2013 (Universidade Europeia) -/

inductive Concelho | lisboa | loures | other
  deriving DecidableEq, Repr

/-- Source: DL 87/2013 [corpo] art. 5 n.º 1 e 2 (vigor 2024-07-13). The university may teach only in premises in
Lisboa or Loures considered adequate by despacho of the diretor-geral do Ensino Superior published in the DR 2nd series. -/
def premisesLawful (c : Concelho) (despachoPublished : Bool) : Bool :=
  (c == .lisboa || c == .loures) && despachoPublished

/-- Source: DL 87/2013 [corpo] art. 7 (vigor 1900-01-01). Installation regime for at most five academic years from
2013-2014: academic year starting in `y` is within it iff 2013 ≤ y < 2018. -/
def inInstallationRegime (y : Nat) : Bool := 2013 ≤ y && y < 2013 + 5

/-- The last academic year of the installation regime is 2017-2018. -/
theorem installation_last_year : inInstallationRegime 2017 = true ∧ inInstallationRegime 2018 = false := by decide

end Law.Acts.Varios.P2050
