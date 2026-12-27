import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1815: DL 139/2012, Lei 45/2004, DL 185/93, DL 69/2004, Lei 7/98, Portaria 49/2007,
# DLR 34/2008/M, DL 277/99

## Validity
DL 55/2018 art. 37 a) revoked DL 139/2012, whose arts. 9 and 26-A are formalized here, by school
year (art. 38 n.º 1): 2018/2019 for the 1.º, 5.º, 7.º and 10.º anos, 2019/2020 for the 2.º, 6.º,
8.º and 11.º, 2020/2021 for the 3.º, 9.º and 12.º, and 2021/2022 for the 4.º. In the schools of
Despacho n.º 5908/2017 it came one school year earlier, except for the 1.º, 5.º, 7.º and 10.º anos
(art. 38 n.º 2). The rules on adult education and training courses and on the «ensino recorrente»
stay in force (art. 36). For the rest of DL 139/2012 this module formalizes the text before the
revocation.

## Articles formalized
* DL 139/2012 art. 9 (English compulsory from the 3.º ano through the 2.º and 3.º ciclos, seven years; optional
  early foreign language from the 1.º ano; second foreign language compulsory in the 3.º ciclo), art. 26-A
  (exceptional retention only in a non-terminal year of a cycle, never in the 1.º ano; 9.º ano also depends on the
  final exams; EMRC does not count for progression).
* Lei 45/2004 art. 8 (who pays whom for forensic exams; at most 50 % reverts to the examiners; amounts are costs of
  the process, due even if the case is archived), art. 10 (clinical information within at most 30 days), art. 25
  (sample kept two years, then may be destroyed unless the court ordered otherwise).
* DL 185/93 art. 31 (entry into force three months after publication; two-year deferral of two Civil Code
  provisions; immediately applicable provisions; pending adoption cases).
* DL 69/2004 art. 1 (commercial paper: debt securities with a term under one year), art. 4 (issue requirements,
  exemptions at 50 000 EUR or professional investors only, guarantee via schemes), art. 6 (prohibition of atypical
  short-term monetary securities), art. 12 (prior communication to the CMVM; > 150 non-professional investors; start
  after 10 working days without opposition), art. 15 (sponsor required without audited accounts; eligible sponsors;
  5 % retained), art. 16 (professional investor with > 50 % may request admission), art. 26 (entry into force 30
  days after publication).
* Lei 7/98 art. 8 (interim public debt cap: maturing amortizations + 25 % of the previous year's maximum net
  borrowing increase), art. 14 (prescription: five years for interest and perpetual rents; ten years for capital and
  life rents, from the earlier of two dates).
* Portaria 49/2007 art. 3 (age limits 25 / 23 and the exceptional older students when places remain), art. 8 (10-day
  reply, 90-day decision), art. 9 (10-day notification, 10-day complaint), art. 12 (aggregated classes take the
  highest tier, IAS-capped update, reductions 35 / 20 / 45 % for components taught by public schools, no double
  funding), art. 13 (subsidy reduction of 3,33 % / 5 % per student below 20 / 14 / 15 / 16).
* DLR 34/2008/M art. 2 (regional associations, institutes and foundations that are contracting entities),
  art. 8-B (regional caução: at most 3 %; default 3 % or 10 %).
* DL 277/99 art. 2 (PCB definitions: mixture threshold > 0,005 % by weight, contaminated equipment, holder,
  elimination operations).

## Triaged
* DL 139/2012 art. 35: transitional rule for 2012-2013 and the technological courses until the end of 2013-2014;
  spent (`superseded`).

## Modelling choices and readings
* School years are `Nat` grades 1..9. The cycle lengths (4, 2, 3) come from Lei 46/86 art. 8 n.º 1, read from the
  DB and defined locally. «Ano não terminal de ciclo» = a grade that is not the last of its cycle (4, 6, 9).
* DL 139/2012 art. 26-A n.º 2 judgment («fundamentadamente, comprometam») is a `Bool` input. Retention in a terminal
  year is not governed by this article (it is left to other rules); `retentionUnderN2` only says whether n.º 2
  allows it.
* Deadlines in days counted as abstract day indices (`Nat`) where the act does not say calendar or working days
  (Portaria 49/2007); dates with `Date.addDays` for «N dias após a publicação»; month and year additions keep the
  day of month, or take the last day of the month (`Law.Prazos.addMonths`, Código Civil art. 279 c);
  a year is twelve months).
* Money in cents, rates in milli-percent (`Law.Common`). 3,33 % = 3330, 0,005 % = 5.
* DL 69/2004 art. 4 n.º 3 conditions apply only when the guarantee of n.º 1 c) is given through a scheme or system;
  a plain guarantee needs no extra condition. The «rácio de autonomia financeira adequado» (CMVM regulation) and the
  rating are `Bool` inputs.
* DL 69/2004 art. 12 n.º 3: working days are counted by the caller (holidays not modelled).
* Portaria 49/2007 art. 13 n.º 3: the main reading takes the most specific threshold (arts courses 14; reduced class
  16; low-density territory 16 / 14; other professional courses 20; CEF 15). The literal reading applies a) to every
  professional course; both are given and compared.
* Lei 7/98 art. 14 n.º 3 (civil-law suspension/interruption) is not modelled; the base dates are.
  The creditor claims by an act, so the end of the five and ten years passes from a Sunday or
  holiday (CC arts. 279 e) and 296). The other reading: a prescription is a duration, and its end
  does not pass.

## Findings
None.

## Notes (not findings)
* DL 139/2012 art. 9 n.º 1: the «total de sete anos» agrees with the cycle lengths of Lei 46/86 art. 8
  (`english_seven_years`).
* DL 139/2012 art. 26-A n.º 3 has bite: the 1.º ano is a non-terminal year, so without it n.º 2 would allow retention
  there (`n3_not_redundant`). Under n.º 2 retention is possible only in grades 2, 3, 5, 7, 8
  (`retention_grades`).
* Portaria 49/2007 art. 13 n.º 3 b), d), e) state lower thresholds for courses that are also «cursos profissionais»
  under a). Read cumulatively, a) would still reduce a 15-student music class (`literal_vs_specific_differ`); the
  special rules only make sense as exceptions to a). Lex specialis resolves it; e) is drafted as a class-composition
  rule rather than a reduction trigger. Maximum reductions are 66,6 % (professional) and 75 % (CEF), never the whole
  subsidy (`reduction_below_whole`).
* Portaria 49/2007 art. 12 n.º 8: the three component reductions add up to 100 %, so a course whose three components
  are all taught by public schools gets no funding (`all_components_public_zero`).
* DL 69/2004 art. 15 n.º 5 (sponsor retains «5%») matches art. 4 n.º 1 f) («pelo menos 5%» until maturity) only if
  the sponsor keeps the paper until maturity; art. 15 does not say for how long.
* DLR 34/2008/M art. 8-B: the regional cap (3 %) is below the national CCP art. 89 n.º 1 cap (5 %, read from the DB),
  and the regional default for n.º 2 (10 %) equals the national cap of n.º 2, which the region leaves unchanged.

## Left out
DL 139/2012 art. 26-A n.º 4 (content of the individual or class plan); Lei 45/2004 art. 10 n.º 1,
3 and 4 (access to information, channels, secrecy) and art. 25 n.º 1 (collecting the sample); DL
69/2004 art. 1 n.º 1 (subject), art. 12 n.º 4 and 5 (scope of the note, advertising), art. 15 n.º
4, 6 and 7 (market making, information, report) and art. 16 n.º 1 and 3 (trading venues, prior
note); Lei 7/98 art. 8 n.º 2 (loans integrated in the later budget) and art. 14 n.º 3 (suspension
and interruption of the prescription); Portaria 49/2007 art. 8 n.º 1 and 4, art. 12 n.º 1, 3, 6
and 9 and art. 13 n.º 1 and 2 (competence, content of the decision, funding by despacho, when the
reduction applies); DL 277/99 art. 2 c) and e) (used PCB, decontamination).
-/

namespace Law.Acts.Varios.P1815

open Law
open Law.Prazos (addMonths passaFim)

/-! ## Basic-education cycles (outside the batch) -/

/-- Source: Lei 46/1986 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Length in years of the 1.º, 2.º and 3.º ciclos of
basic education: 4, 2 and 3. -/
def cycleLength : Nat → Nat
  | 1 => 4
  | 2 => 2
  | 3 => 3
  | _ => 0

/-- Last grade of each cycle (cumulative lengths). -/
def cycleEnd (c : Nat) : Nat :=
  match c with
  | 1 => cycleLength 1
  | 2 => cycleLength 1 + cycleLength 2
  | 3 => cycleLength 1 + cycleLength 2 + cycleLength 3
  | _ => 0

/-- Cycle of a grade 1..9 (0 outside basic education). -/
def cycleOf (g : Nat) : Nat :=
  if g = 0 then 0
  else if g ≤ cycleEnd 1 then 1
  else if g ≤ cycleEnd 2 then 2
  else if g ≤ cycleEnd 3 then 3
  else 0

/-- A grade is the terminal year of its cycle. -/
def isTerminal (g : Nat) : Bool :=
  g = cycleEnd 1 || g = cycleEnd 2 || g = cycleEnd 3

/-! ## DL 139/2012 art. 9 -/

/-- Source: DL 139/2012 [decreto] art. 9 n.º 1 (vigor 2014-12-17). English is compulsory from the 3.º ano and
continues through the 2.º and 3.º ciclos. -/
def englishCompulsory (g : Nat) : Bool :=
  decide (3 ≤ g) && decide (cycleOf g ≠ 0)

/-- Source: DL 139/2012 [decreto] art. 9 n.º 2 (vigor 2014-12-17). A 1.º ciclo school may offer an early foreign
language from the 1.º ano, if its resources allow. -/
def earlyLanguageAllowed (g : Nat) (resourcesAvailable : Bool) : Bool :=
  resourcesAvailable && decide (1 ≤ g) && decide (cycleOf g = 1)

/-- Source: DL 139/2012 [decreto] art. 9 n.º 3 (vigor 2014-12-17). A second foreign language is compulsory in the
3.º ciclo. -/
def secondLanguageCompulsory (g : Nat) : Bool := decide (cycleOf g = 3)

/-- The «total de sete anos» of n.º 1 agrees with the cycle lengths: English is compulsory in exactly 7 grades. -/
theorem english_seven_years :
    ((List.range 20).filter (fun g => englishCompulsory g)).length = 7 := by decide

/-- The second foreign language overlaps English in every grade where it is compulsory. -/
theorem second_language_within_english (g : Nat) (h : secondLanguageCompulsory g = true) :
    englishCompulsory g = true := by
  have low : ∀ k, k < 7 → cycleOf k ≠ 3 := by decide
  simp only [secondLanguageCompulsory, englishCompulsory, decide_eq_true_eq, Bool.and_eq_true] at *
  refine ⟨?_, by omega⟩
  rcases Nat.lt_or_ge g 7 with hg | hg
  · exact absurd h (low g hg)
  · omega

/-! ## DL 139/2012 art. 26-A -/

/-- Who decides: the class teacher (hearing the teachers' council) in the 1.º ciclo, the class council in the 2.º and
3.º ciclos. -/
inductive Decider | classTeacher | classCouncil
  deriving DecidableEq, Repr

/-- Source: DL 139/2012 [decreto] art. 26-A n.º 1 (vigor 2016-04-05). The body that proposes remedial measures (and,
under n.º 2 and n.º 4, decides retention and lists the missing learning). -/
def decider (g : Nat) : Decider :=
  if cycleOf g = 1 then .classTeacher else .classCouncil

/-- Source: DL 139/2012 [decreto] art. 26-A n.º 2 (vigor 2016-04-05). Exceptional retention in a non-terminal year of
a cycle when the missing learning, with grounds, compromises the next year; n.º 3: never in the 1.º ano. -/
def retentionUnderN2 (g : Nat) (compromisesNextYear : Bool) : Bool :=
  compromisesNextYear && decide (cycleOf g ≠ 0) && !isTerminal g && decide (g ≠ 1)

/-- Source: DL 139/2012 [decreto] art. 26-A n.º 5 (vigor 2016-04-05). In the 9.º ano progression also depends on the
final cycle exams. -/
def dependsOnFinalExams (g : Nat) : Bool := g == 9

/-- Subjects, as far as n.º 6 needs them. -/
inductive Subject | emrc | other (id : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 139/2012 [decreto] art. 26-A n.º 6 (vigor 2016-04-05). Educação Moral e Religiosa is not considered
for progression. -/
def countsForProgression : Subject → Bool
  | .emrc => false
  | .other _ => true

/-- Under n.º 2 retention is possible exactly in grades 2, 3, 5, 7 and 8. -/
theorem retention_grades :
    (List.range 12).filter (fun g => retentionUnderN2 g true) = [2, 3, 5, 7, 8] := by decide

/-- n.º 3 is not redundant: grade 1 is a non-terminal year of the 1.º ciclo. -/
theorem n3_not_redundant : cycleOf 1 = 1 ∧ isTerminal 1 = false := by decide

/-- n.º 2 never applies to the 9.º ano, the only year where n.º 5 (final exams) matters. -/
theorem exams_year_terminal : isTerminal 9 = true ∧ ∀ b, retentionUnderN2 9 b = false := by
  refine ⟨by decide, ?_⟩; intro b; cases b <;> decide

/-! ## Lei 45/2004 art. 8, 10, 25 -/

/-- Where the exam was performed. -/
inductive ExamVenue
  | inmlcf            -- INMLCF or entities of art. 2 n.º 2 and 5
  | contractedDoctor  -- doctors contracted in comarcas outside the delegations' area
  | healthEstablishment -- establishments of art. 2 n.º 4
  deriving DecidableEq, Repr

/-- Who receives the payment. -/
inductive Payee | inmlcf | doctor | establishment
  deriving DecidableEq, Repr

/-- Source: Lei 45/2004 [corpo] art. 8 n.º 1 (vigor 2021-06-21). Payee of the exam fees (n.º 1 INMLCF; n.º 2 the
contracted doctors, paid directly by the court; n.º 3 the establishment, paid directly by the court). -/
def payee : ExamVenue → Payee
  | .inmlcf => .inmlcf
  | .contractedDoctor => .doctor
  | .healthEstablishment => .establishment

/-- Source: Lei 45/2004 [corpo] art. 8 n.º 4 (vigor 2021-06-21). The share of the court's payment to a health
establishment passed on to the doctors or technicians is at most 50 % (milli-percent). -/
def reversionShareOk (share : Rate) : Bool := decide (0 ≤ share) && decide (share ≤ 50000)

/-- Source: Lei 45/2004 [corpo] art. 8 n.º 5 (vigor 2021-06-21). The amounts are costs of the process; n.º 7: also when
the case is archived; n.º 6: the INMLCF is paid regardless of the collection of costs. -/
def countsAsCosts (_archived : Bool) : Bool := true

/-- Source: Lei 45/2004 [corpo] art. 8 n.º 6 (vigor 2021-06-21). The payment to the INMLCF is settled from the advance
made by the requester or by the IGFEJ, regardless of whether costs are collected. -/
def inmlcfPaid (_costsCollected : Bool) (advanceMade : Bool) : Bool := advanceMade

/-- Source: Lei 45/2004 [corpo] art. 10 n.º 2 (vigor 2021-06-21). Clinical information requested by the forensic
services must be provided within at most 30 days of the request, the end passed from a Sunday or
holiday. -/
def infoDeadline (request : Date) : Date := passaFim (Date.addDays request 30)

/-- Asked on 6 February 2026: the 30 days end on Sunday, 8 March. -/
example : infoDeadline ⟨2026, 2, 6⟩ = ⟨2026, 3, 9⟩ := by decide +kernel

/-- Source: Lei 45/2004 [corpo] art. 25 n.º 2 (vigor 1900-01-01). The retained sample may be
destroyed once two years have elapsed since deposit, from the day after the last of them, unless the
court has ordered otherwise. -/
def sampleMayBeDestroyed (deposit today : Date) (courtOrderedOtherwise : Bool) : Bool :=
  !courtOrderedOtherwise && decide (addMonths deposit 24 < today)

/-- Deposited on 29 February 2024: 28 February 2026 is still within the two years. -/
example : [⟨2026, 2, 28⟩, ⟨2026, 3, 1⟩].map (sampleMayBeDestroyed ⟨2024, 2, 29⟩ · false) =
    [false, true] := by
  decide +kernel

/-- Deposited on 8 March 2024: on 8 March 2026 the two years have not yet ended. -/
example : sampleMayBeDestroyed ⟨2024, 3, 8⟩ ⟨2026, 3, 8⟩ false = false := by decide +kernel

/-- Source: Lei 45/2004 [corpo] art. 25 n.º 3 (vigor 1900-01-01). For crimes reserved to the Polícia Judiciária the
Scientific Police Laboratory may transport and keep the samples. -/
def lpcMayKeep (pjReservedCrime : Bool) : Bool := pjReservedCrime

/-- A court order blocks destruction at any time. -/
theorem court_order_blocks (d t : Date) : sampleMayBeDestroyed d t true = false := by
  simp [sampleMayBeDestroyed]

/-! ## DL 185/93 art. 31 -/

/-- Publication date of DL 185/93 (DR n.º 119/1993, 1993-05-22, DB header). -/
def dl185Pub : Date := ⟨1993, 5, 22⟩

/-- Source: DL 185/1993 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Entry into force three months after publication. -/
def dl185EntryIntoForce : Date := addMonths dl185Pub 3

/-- Source: DL 185/1993 [corpo] art. 31 n.º 2 (vigor 1900-01-01). The first parts of CC art. 1979 n.º 3 and art. 1992
n.º 2 enter into force two years after publication. -/
def dl185DeferredEntry : Date := addMonths dl185Pub 24

/-- Which provision of the decree is applied. -/
inductive DL185Part | general | deferred | immediate
  deriving DecidableEq, Repr

/-- Source: DL 185/1993 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Whether a provision applies to an adoption case
filed on `filed`: n.º 1 general rule (not to cases pending at entry into force, unless more favourable to the
adoption bond); n.º 2 deferred provisions (never to cases pending at their entry); n.º 3 immediate provisions (also
to pending cases). `decided` is the date of the decision. -/
def dl185Applies (p : DL185Part) (filed decided : Date) (moreFavourable : Bool) : Bool :=
  match p with
  | .general => decide (dl185EntryIntoForce ≤ decided) &&
      (decide (dl185EntryIntoForce ≤ filed) || moreFavourable)
  | .deferred => decide (dl185DeferredEntry ≤ decided) && decide (dl185DeferredEntry ≤ filed)
  | .immediate => true

theorem dl185_dates : dl185EntryIntoForce = ⟨1993, 8, 22⟩ ∧ dl185DeferredEntry = ⟨1995, 5, 22⟩ := by decide

/-- The "more favourable" exception of n.º 1 does not extend to the deferred provisions of n.º 2. -/
theorem deferred_no_favour (filed decided : Date) (h : filed < dl185DeferredEntry) :
    dl185Applies .deferred filed decided true = false := by
  have hn : ¬ (dl185DeferredEntry ≤ filed) := fun h' =>
    Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (show filed.key < dl185DeferredEntry.key from h)
      (show dl185DeferredEntry.key ≤ filed.key from h'))
  simp [dl185Applies, hn]

/-! ## DL 69/2004 (commercial paper) -/

/-- Source: DL 69/2004 [decreto] art. 1 n.º 2 (vigor 2026-05-27). Commercial paper: debt securities issued for a term
under one year (maturity before the anniversary of the issue date). -/
def isCommercialPaper (debtSecurity : Bool) (issue maturity : Date) : Bool :=
  debtSecurity && decide (maturity < addMonths issue 12)

/-- Issued on 29 February 2024, a maturity of 28 February 2025 is a term of one year, not under. -/
example : isCommercialPaper true ⟨2024, 2, 29⟩ ⟨2025, 2, 28⟩ = false := by decide +kernel

/-- Inputs to the issue requirements of art. 4. -/
structure Issue where
  hasRating : Bool             -- n.º 1 b)
  hasGuarantee : Bool          -- n.º 1 c)
  guaranteeViaScheme : Bool    -- n.º 3
  guarantorCreditInst : Bool   -- n.º 3 a)
  guarantorEquity : Cents      -- n.º 3 b)
  guaranteedAmount : Cents     -- issue, or whole programme if applicable
  otherSecuritiesListed : Bool -- n.º 1 d)
  financialEntity : Bool       -- credit inst., financial company, insurer, pension fund manager
  adequateAutonomyRatio : Bool -- n.º 1 e), per CMVM regulation
  sponsorHoldingToMaturity : Rate -- n.º 1 f), milli-percent of the issue
  unitNominal : Cents          -- n.º 2 a)
  minLot : Cents               -- n.º 2 a) (0 if no minimum lot)
  onlyProfessionals : Bool     -- n.º 2 b)

/-- Source: DL 69/2004 [decreto] art. 4 n.º 3 (vigor 2026-05-27). A guarantee given through a scheme or system is
valid only if the guarantor is a credit institution (or licensed guarantor) or has equity of at least twice the
guaranteed amount. -/
def guaranteeOk (i : Issue) : Bool :=
  i.hasGuarantee &&
    (!i.guaranteeViaScheme || i.guarantorCreditInst || decide (2 * i.guaranteedAmount ≤ i.guarantorEquity))

/-- Source: DL 69/2004 [decreto] art. 4 n.º 2 (vigor 2026-05-27). Issues exempt from the requirements: unit nominal
value or minimum lot of at least 50 000 EUR, or wholly subscribed by professional investors. -/
def exemptIssue (i : Issue) : Bool :=
  decide (5000000 ≤ i.unitNominal) || decide (5000000 ≤ i.minLot) || i.onlyProfessionals

/-- Source: DL 69/2004 [decreto] art. 4 n.º 1 (vigor 2026-05-27). The issuer meets one of b) to f) (a) revoked). -/
def meetsRequirement (i : Issue) : Bool :=
  i.hasRating || guaranteeOk i || i.otherSecuritiesListed ||
    (!i.financialEntity && i.adequateAutonomyRatio) || decide (5000 ≤ i.sponsorHoldingToMaturity)

/-- Source: DL 69/2004 [decreto] art. 4 n.º 1 (vigor 2026-05-27). The issue may proceed. -/
def issueAllowed (i : Issue) : Bool := exemptIssue i || meetsRequirement i

/-- Source: DL 69/2004 [decreto] art. 6 (vigor 2026-05-27). Issuing a monetary security with a term under one year
that does not comply with the decree is prohibited, save other legal provision. -/
def atypicalProhibited (monetary : Bool) (issue maturity : Date) (compliesWithDecree otherLegalBasis : Bool) : Bool :=
  monetary && decide (maturity < addMonths issue 12) && !compliesWithDecree && !otherLegalBasis

/-- Source: DL 69/2004 [decreto] art. 12 n.º 2 (vigor 2026-05-27). The information note must be communicated in advance
to the CMVM when the offer is (a) addressed to indeterminate persons, (b) preceded or accompanied by solicitation or
advertising to them, or (c) addressed to more than 150 non-professional investors resident or established in
Portugal. -/
def priorCommunicationRequired (toIndeterminate solicitation : Bool) (nonProfInvestorsPT : Nat) : Bool :=
  toIndeterminate || solicitation || decide (150 < nonProfInvestorsPT)

/-- Source: DL 69/2004 [decreto] art. 12 n.º 3 (vigor 2026-05-27). Where communication is required, the issue may start
once 10 working days have passed without CMVM opposition. -/
def issueMayStart (required opposed : Bool) (workingDaysSinceCommunication : Nat) : Bool :=
  !required || (!opposed && decide (10 ≤ workingDaysSinceCommunication))

/-- Possible sponsors. -/
inductive SponsorKind | creditInstitution | listedParentWithDominantStake | other
  deriving DecidableEq, Repr

/-- Source: DL 69/2004 [decreto] art. 15 n.º 2 (vigor 2026-05-27). A sponsor is required for offers by an issuer
without statutory audit or audit of its accounts. -/
def sponsorRequired (auditedAccounts : Bool) : Bool := !auditedAccounts

/-- Source: DL 69/2004 [decreto] art. 15 n.º 3 (vigor 2026-05-27). Eligible sponsors: credit institutions, or a
listed issuer holding a dominant stake in the issuer. -/
def sponsorEligible : SponsorKind → Bool
  | .creditInstitution => true
  | .listedParentWithDominantStake => true
  | .other => false

/-- Source: DL 69/2004 [decreto] art. 15 n.º 5 (vigor 2026-05-27). The sponsor takes and keeps 5 % of the issue
(milli-percent of the issue). -/
def sponsorRetentionOk (held : Rate) : Bool := decide (5000 ≤ held)

/-- Source: DL 69/2004 [decreto] art. 16 n.º 4 (vigor 2026-05-27). A professional investor subscribing more than 50 %
of the issue may request admission to trading without the issuer's authorisation. -/
def mayRequestAdmission (professional : Bool) (subscribed : Rate) : Bool :=
  professional && decide (50000 < subscribed)

/-- Publication date of DL 69/2004 (DR n.º 72/2004, 2004-03-25, DB header). -/
def dl69Pub : Date := ⟨2004, 3, 25⟩

/-- Source: DL 69/2004 [decreto] art. 26 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def dl69EntryIntoForce : Date := Date.addDays dl69Pub 30

theorem dl69_entry : dl69EntryIntoForce = ⟨2004, 4, 24⟩ := by decide +kernel

/-- A sponsor that keeps its art. 15 n.º 5 stake until maturity meets art. 4 n.º 1 f) on its own. -/
theorem sponsor_retention_meets_f (i : Issue) (h : sponsorRetentionOk i.sponsorHoldingToMaturity = true) :
    issueAllowed i = true := by
  simp [sponsorRetentionOk] at h
  simp [issueAllowed, meetsRequirement, h]

/-- A 50 000 EUR unit issue needs none of the requirements of n.º 1. -/
theorem large_unit_exempt (i : Issue) (h : 5000000 ≤ i.unitNominal) : issueAllowed i = true := by
  simp [issueAllowed, exemptIssue, h]

/-- Exactly 150 non-professional investors (and no other trigger) does not require communication; 151 does. -/
theorem threshold_150 :
    priorCommunicationRequired false false 150 = false ∧ priorCommunicationRequired false false 151 = true := by decide

/-! ## Lei 7/98 art. 8, 14 -/

/-- Source: Lei 7/1998 [corpo] art. 8 n.º 1 (vigor 1900-01-01). If the budget is not in execution at the start of the
year, the Government may authorise funded debt up to the amortizations falling due plus 25 % of the maximum net
borrowing increase authorised for the previous year (result in 10⁻⁵ cent). -/
def interimDebtCap (budgetInExecution : Bool) (amortizations prevMaxNetIncrease : Cents) : Option Int :=
  if budgetInExecution then none
  else some (amortizations * 100000 + scaled prevMaxNetIncrease 25000)

/-- The interim cap never falls below the amortizations falling due (given a non-negative previous increase) and is
monotone in the previous year's authorisation. -/
theorem interim_cap_bounds (a p p' : Cents) (hp : 0 ≤ p) (hle : p ≤ p') :
    ∃ c c', interimDebtCap false a p = some c ∧ interimDebtCap false a p' = some c' ∧
      a * 100000 ≤ c ∧ c ≤ c' := by
  refine ⟨a * 100000 + p * 25000, a * 100000 + p' * 25000, rfl, rfl, ?_, ?_⟩ <;> unfold Cents at * <;> omega

/-- Interest and perpetual-rent claims prescribe five years after their maturity: the last day,
passed from a Sunday or holiday.

Source: Lei 7/1998 [corpo] art. 14 n.º 1 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def interestPrescription (maturity : Date) : Date := passaFim (Law.Prazos.addMonths maturity 60)

/-- Earlier of two dates. -/
def minDate (a b : Date) : Date := if a ≤ b then a else b

/-- Capital and life-rent claims prescribe (in favour of the Fundo de Regularização da Dívida
Pública) ten years after the earlier of their maturity and the first interest or rent maturity after
the last one collected: the last day, passed from a Sunday or holiday.

Source: Lei 7/1998 [corpo] art. 14 n.º 2 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def capitalPrescription (maturity firstUncollectedInterest : Date) : Date :=
  passaFim (Law.Prazos.addMonths (minDate maturity firstUncollectedInterest) 120)

/-- Maturities of 9 March 2020 (interest) and 9 March 2015 (capital): both ends are Sunday, 9 March
2025, and pass to Monday. -/
example : interestPrescription ⟨2020, 3, 9⟩ = ⟨2025, 3, 10⟩ ∧
    capitalPrescription ⟨2016, 1, 1⟩ ⟨2015, 3, 9⟩ = ⟨2025, 3, 10⟩ := by
  decide +kernel

/-! ## Portaria 49/2007 -/

/-- Course types funded. -/
inductive CourseType | professional | cef
  deriving DecidableEq, Repr

/-- Source: Portaria 49/2007 [decreto] art. 3 n.º 1 (vigor 2023-09-14). Ordinary eligibility: professional courses,
age at most 25, completed the 3.º ciclo and no secondary qualification; CEF, age at most 23 and the access conditions
of the CEF regulation. -/
def ordinaryEligible (c : CourseType) (age : Nat) (completedBasic hasSecondary cefAccess : Bool) : Bool :=
  match c with
  | .professional => decide (age ≤ 25) && completedBasic && !hasSecondary
  | .cef => decide (age ≤ 23) && cefAccess

/-- Source: Portaria 49/2007 [decreto] art. 3 n.º 2 (vigor 2023-09-14). Exceptionally, with DGEstE approval, older
students may attend when places remain after placing the ordinary candidates of the normal enrolment period. -/
def eligible (c : CourseType) (age : Nat) (completedBasic hasSecondary cefAccess
    dgesteApproval placesRemain : Bool) : Bool :=
  ordinaryEligible c age completedBasic hasSecondary cefAccess ||
    (dgesteApproval && placesRemain &&
      match c with
      | .professional => decide (25 < age)
      | .cef => decide (23 < age))

/-- Source: Portaria 49/2007 [decreto] art. 8 n.º 2 (vigor 2023-09-14). Reply to a DGEstE request within 10 days of
notification, or another period specially fixed (day indices). -/
def replyDeadline (notified : Nat) (specialPeriod : Option Nat) : Nat := notified + specialPeriod.getD 10

/-- Source: Portaria 49/2007 [decreto] art. 8 n.º 3 (vigor 2023-09-14). Final decision within 90 days after the
application deadline. -/
def decisionDeadline (applicationDeadline : Nat) : Nat := applicationDeadline + 90

/-- Source: Portaria 49/2007 [decreto] art. 9 n.º 1 (vigor 2023-09-14). Notification within 10 days of the final
decision. -/
def notificationDeadline (decision : Nat) : Nat := decision + 10

/-- Source: Portaria 49/2007 [decreto] art. 9 n.º 2 (vigor 2023-09-14). Complaint or requests within 10 days of the
notification. -/
def complaintDeadline (notification : Nat) : Nat := notification + 10

/-- If the administration uses all its time, the complaint period ends 110 days after the application deadline. -/
theorem latest_complaint (d : Nat) :
    complaintDeadline (notificationDeadline (decisionDeadline d)) = d + 110 := by
  simp only [complaintDeadline, notificationDeadline, decisionDeadline]

/-- Source: Portaria 49/2007 [decreto] art. 12 n.º 4 (vigor 2023-09-14). A class aggregating different courses is
funded at the highest tier among them. -/
def aggregatedTier (tiers : List Nat) : Nat := tiers.foldl max 0

/-- Source: Portaria 49/2007 [decreto] art. 12 n.º 5 (vigor 2023-09-14). The annual update of the subsidy is at most
proportional to the IAS update (old and new IAS in cents). -/
def updateOk (oldSubsidy newSubsidy oldIas newIas : Cents) : Bool :=
  decide (newSubsidy * oldIas ≤ oldSubsidy * newIas)

/-- Source: Portaria 49/2007 [decreto] art. 12 n.º 7 (vigor 2023-09-14). No other support for the same purpose for
the students of funded classes. -/
def otherSupportAllowed (studentInFundedClass : Bool) : Bool := !studentInFundedClass

/-- Source: Portaria 49/2007 [decreto] art. 12 n.º 8 (vigor 2023-09-14). Reduction (milli-percent) when public schools
teach curricular components: socio-cultural 35 %, scientific 20 %, technical/technological 45 %. -/
def partnershipReduction (socio scientific technical : Bool) : Rate :=
  (if socio then 35000 else 0) + (if scientific then 20000 else 0) + (if technical then 45000 else 0)

/-- Funded share after the partnership reduction. -/
def partnershipFundedShare (socio scientific technical : Bool) : Rate :=
  100000 - partnershipReduction socio scientific technical

theorem all_components_public_zero : partnershipFundedShare true true true = 0 := by decide

/-- Class situations of art. 13 n.º 3. -/
inductive ClassKind
  | professional          -- a)
  | professionalArts      -- b) the listed performing-arts courses
  | cef                   -- c)
  | professionalReduced   -- d) reduced class (at most two such students)
  | lowDensity            -- e) professional course in a low-density territory
  | lowDensityArts        -- e) listed arts courses in a low-density territory
  deriving DecidableEq, Repr

/-- Source: Portaria 49/2007 [decreto] art. 13 n.º 3 (vigor 2023-11-18). Minimum number of students below which the
subsidy is reduced (most specific rule). -/
def minStudents : ClassKind → Nat
  | .professional => 20
  | .professionalArts => 14
  | .cef => 15
  | .professionalReduced => 16
  | .lowDensity => 16
  | .lowDensityArts => 14

/-- Source: Portaria 49/2007 [decreto] art. 13 n.º 4 (vigor 2023-11-18). Reduction per missing student: 3,33 % for
professional courses, 5 % for CEF. -/
def perStudentReduction : ClassKind → Rate
  | .cef => 5000
  | _ => 3330

/-- Source: Portaria 49/2007 [decreto] art. 13 n.º 4 (vigor 2023-11-18). Reduction of the annual class subsidy
(milli-percent) for a class of `n` students. -/
def subsidyReduction (k : ClassKind) (n : Nat) : Rate :=
  ((minStudents k - n : Nat) : Int) * perStudentReduction k

/-- Source: Portaria 49/2007 [decreto] art. 13 n.º 3 (vigor 2023-11-18). Literal cumulative reading: a) (threshold 20)
applies to every professional course, including those of b), d), e). -/
def subsidyReductionLiteral (k : ClassKind) (n : Nat) : Rate :=
  match k with
  | .cef => subsidyReduction .cef n
  | _ => subsidyReduction .professional n

/-- The reduction never consumes the whole subsidy: at most 66,6 % (professional) or 75 % (CEF). -/
theorem reduction_below_whole (k : ClassKind) (n : Nat) :
    subsidyReduction k n ≤ 75000 ∧ subsidyReductionLiteral k n ≤ 75000 := by
  cases k <;> simp only [subsidyReductionLiteral, subsidyReduction, minStudents, perStudentReduction] <;>
    unfold Rate <;> constructor <;> omega

/-- The two readings differ: a 15-student music class loses 0 % or 16,65 %. -/
theorem literal_vs_specific_differ :
    subsidyReduction .professionalArts 15 = 0 ∧ subsidyReductionLiteral .professionalArts 15 = 16650 := by decide

/-- Source: Portaria 49/2007 [decreto] art. 13 n.º 5 (vigor 2023-11-18). Students counted are those on the nominal
lists sent by 6 October (updatable with authorised students). -/
def onTimeList (listSent : Date) (schoolYearStart : Nat) : Bool :=
  decide (listSent ≤ (⟨schoolYearStart, 10, 6⟩ : Date))

/-- Source: Portaria 49/2007 [decreto] art. 13 n.º 6 (vigor 2023-11-18). A student re-enrolling after the end of the
cycle in unfinished modules counts for the class funding only if the re-enrolment is due to a fact not attributable
to them, e.g. prolonged illness (n.º 7). -/
def reenrolledCounts (notAttributable : Bool) : Bool := notAttributable

/-! ## DLR 34/2008/M art. 2, 8-B -/

/-- Kinds of regional bodies in art. 2. -/
inductive RegionalBody | association | publicInstitute | publicFoundation | other
  deriving DecidableEq, Repr

/-- Source: DLR 34/2008/M [decreto] art. 2 (vigor 1900-01-01). Associations including the RAM and regional public
institutes and foundations are contracting entities of CCP art. 2 n.º 2 when majority-financed by, under management
control of, or with a majority of a governing body appointed by those bodies. -/
def regionalContractingEntity (b : RegionalBody) (majorityFinanced managementControl majorityAppointed : Bool) :
    Bool :=
  b != .other && (majorityFinanced || managementControl || majorityAppointed)

/-- Source: DL 18/2008 [anexo] art. 89 n.º 1 (vigor 2026-10-01). National cap on the caução: 5 % of the contract
price (milli-percent). -/
def ccpCapN1 : Rate := 5000

/-- Source: DL 18/2008 [anexo] art. 89 n.º 2 (vigor 2026-10-01). National cap for an abnormally low price: 10 %. -/
def ccpCapN2 : Rate := 10000

/-- Source: DLR 34/2008/M [decreto] art. 8-B n.º 1 (vigor 1900-01-01). In the RAM the caução under CCP art. 89 n.º 1
is at most 3 % of the contract price. -/
def ramCapN1 : Rate := 3000

/-- Source: DLR 34/2008/M [decreto] art. 8-B n.º 2 (vigor 1900-01-01). Default caução when none is fixed: 3 % (CCP
art. 89 n.º 1 case) or 10 % (n.º 2 case, abnormally low price). -/
def ramDefault (abnormallyLow : Bool) : Rate := if abnormallyLow then 10000 else 3000

/-- Regional caução fixed `r` is lawful: cap 3 % (n.º 1 case) or the unchanged national 10 % (n.º 2 case). -/
def ramCauçãoOk (abnormallyLow : Bool) (r : Rate) : Bool :=
  decide (0 ≤ r) && decide (r ≤ if abnormallyLow then ccpCapN2 else ramCapN1)

theorem ram_default_lawful (b : Bool) : ramCauçãoOk b (ramDefault b) = true := by
  cases b <;> decide

theorem ram_cap_below_national : ramCapN1 < ccpCapN1 := by decide

/-! ## DL 277/99 art. 2 -/

/-- Source: DL 277/1999 [decreto] art. 2 a) (vigor 1900-01-01). A mixture is PCB when its accumulated content of the
listed substances exceeds 0,005 % by weight (milli-percent; 0,005 % = 5). -/
def mixtureIsPcb (content : Rate) : Bool := decide (5 < content)

/-- Source: DL 277/1999 [decreto] art. 2 b) (vigor 1900-01-01). Equipment containing PCB: contains or has contained
PCB and was not decontaminated, or may contain PCB unless there are well-founded suspicions it does not. -/
def equipmentWithPcb (containsOrContained decontaminated mayContain foundedNoPcb : Bool) : Bool :=
  (containsOrContained && !decontaminated) || (mayContain && !foundedNoPcb)

/-- Source: DL 277/1999 [decreto] art. 2 d) (vigor 1900-01-01). Holder: any person possessing PCB, used PCB or
equipment containing PCB. -/
def isHolder (possessesPcb possessesUsed possessesEquipment : Bool) : Bool :=
  possessesPcb || possessesUsed || possessesEquipment

/-- Disposal operations. -/
inductive DOp | d8 | d9 | d10 | d12 | d15 | other (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 277/1999 [decreto] art. 2 f) (vigor 1900-01-01). Elimination: D8, D9, D10, D15, and D12 only as safe,
deep underground storage in dry rock and only for equipment or used PCB that cannot be decontaminated. -/
def isElimination (op : DOp) (deepDryRockStorage cannotBeDecontaminated : Bool) : Bool :=
  match op with
  | .d8 | .d9 | .d10 | .d15 => true
  | .d12 => deepDryRockStorage && cannotBeDecontaminated
  | .other _ => false

theorem pcb_threshold_strict : mixtureIsPcb 5 = false ∧ mixtureIsPcb 6 = true := by decide

end Law.Acts.Varios.P1815
