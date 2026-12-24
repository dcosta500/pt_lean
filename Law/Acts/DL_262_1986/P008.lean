import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Código das Sociedades Comerciais (DL 262/1986, anexo): supervision of sociedades anónimas, accounts, capital increase

## Articles formalized
Fiscal council and auditor: 414 (composition), 414-A (incompatibilities), 415 (election, substitution), 416 (appointment by
the Ordem), 418 (judicial appointment for minorities), 419 (dismissal), 420-A (duty of vigilance), 423 (meetings);
audit committee: 423-B; executive board: 425 (designation), 430 (dismissal, suspension); supervisory council: 437, 442,
444, 445; auditor: 446; publicity and inquiry: 447, 450; accounts: 451, 452, 453; capital increase: 456, 457, 459.

## Modelling choices and readings
* Money is in cents, percentages in milli-percent. Where only days are counted a date is its serial number
  (`Day`, e.g. `Date.toDays`); a period of `n` days after day `d` has `d + n` as last day. Months and years end on the
  corresponding day (`Law.Prazos.addMonths`).
* "Oito dias" and "quinze dias" are counted as such; the Código Civil, art. 279 d), treats them as
  one and two weeks, which end one day earlier.
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `actEnd`), because the Code has no rule of its own. It does not pass in the
  durations of 415, 450 n.º 4 and 456 n.º 2 b), the notices of
  451 n.º 1 and 453 n.º 1, or the minimum of 459 n.º 3.
* 418 n.º 1 and 450 n.º 3 are requests to the court, so the judicial holidays count as Sundays and
  the end passes them (Código Civil, art. 279 e), second part; `inTimeInCourt`). In the other
  reading a request can be filed during the judicial holidays, so they are not like Sundays and the
  end passes only Sundays and holidays.
* 413 n.º 2 a), 396, 397, 400, 403 n.º 5, 412 n.º 1 and 441 n.º 1 a), to which the batch refers, are encoded only as far as needed.
* 414 n.º 5: the list is open ("nomeadamente"), so other circumstances are an input. "Reeleita por mais de dois mandatos"
  is read as more than two re-elections; `reelection_readings` gives the only case where "more than two terms" differs.
* 414 n.º 3: the conditions "neste último caso" are required of shareholders only, as written. The
  list of who "pode ser" is read as exhaustive: law firms, audit firms and shareholders. A
  non-shareholder who is an individual (even an individual auditor) is not in the list, so is not
  admitted as one of the remaining members (the auditor required by n.º 2 sits in the separate
  `auditor` slot of `Council`). A law or audit firm that holds shares is refused, because a
  shareholder must be a natural person; in the other reading the firm is admitted as a firm,
  whatever its shares.
* 423-B n.º 6: the audit committee is made of directors, who need not be shareholders (390 n.º 3),
  so a natural person with full capacity who holds no shares is admitted. To the letter, the list
  of 414 n.º 3 applies as it stands and that person is refused (`committee_status_readings`).
* 415 n.º 2: if neither the contract nor the general meeting designates the chair, the council
  chooses (414-B n.º 1).
* 416 n.º 2: the Ordem appoints "oficiosamente", in the exercise of a public power, so the 15 days
  are working days (Código do Procedimento Administrativo, art. 87, `cpaEnd`). The text does not
  say that this is an administrative procedure; if it is not, the days run without a break and the
  end passes as in 416 n.º 1.
* 414-A n.º 1 h): the five companies are other companies; `five_companies_readings` shows why the audited one is not counted.
* 414-A n.º 2: the designation lapses when a ground appears that the person did not have at the
  designation, even if another ground was already present. Family grounds are compared relative by
  relative; 425 n.º 7 is read in the same way.
* 414-A n.º 3: encoded as written; see Findings.
* 423 n.º 1 and 445 n.º 2 a): "todos os trimestres" / "em cada trimestre" are read as calendar quarters.
* 415 n.º 3: an alternate who is an auditor replaces only an auditor. When no auditor alternate is left the paragraph does
  not itself exclude another alternate, but 414 n.º 2 may (`non_auditor_cannot_fill_auditor_seat`).
* 418 n.º 5: shares count when held three months before the earlier of the two meetings, counted
  back from it.
* 419 n.º 4: the 30 days are counted from the end of the functions.
* 420-A n.º 3: the 15 days for the request run from the end of the 30 days, already passed if it
  fell on a closed day.
* 420-A n.º 4: if no meeting is held, the eight days run from the end of the 15 days for the meeting (the second period of
  n.º 3). n.º 6 is read as protecting the communications themselves; n.º 5 governs their omission.
* 423 n.º 2: the majority is of the members taking part; the casting vote comes from 414-B n.º 2 and 395 n.º 3.
* 423-B n.º 3: it is open whether setting aside 414-A n.º 1 b) also sets aside the family bar of g) derived from b); it is
  a parameter (`family_of_directors`).
* 430: n.º 3 is applied to every suspension, the limit of two months only to n.º 1 b). For an administrator named in the
  statutes n.º 1 names no organ; 441 n.º 1 a) supplies one (`statutory_administrator_dismissal`).
* 445 n.º 1: 397 n.º 1 forbids only advances over one month. A smaller advance is treated as any
  other contract, which needs the authorization of 397 n.º 2; in the other reading it is simply
  allowed.
* 450 n.º 3: before a report discloses the transaction the six months have not started, and the inquiry is open.
* 451 n.º 1 does not mention the audit committee although the heading does; its members sit on the board that prepares
  the documents (423-B n.º 1). It is not treated as a recipient.
* 452 n.º 4: the 15 days run from receipt of the last document, which includes the auditor's certification (n.º 1).
* 456 n.º 2 a): the maximum is cumulative over all increases. n.º 2 b): the text does not say when the period starts, so
  the start is an input. n.º 3: without a favourable opinion the increase needs the general meeting.
* 459 n.º 2: the substitution by registered letter requires only that all shares be nominative, not a clause.
* A notice of some months before an act is counted back from the act (`Law.Prazos.mesesAntes`): the
  last day is the corresponding one, or the end of a shorter month.

## Findings
* `literal_nullity_ignores_414A` (depends on the reading): 414-A n.º 3 declares null a designation
  against the "incompatibilidades estabelecidas no n.º 1 do artigo anterior". If that is a slip for
  n.º 1 of 414-A itself, where the list is, the reference is wrong and the nullity covers the list.
  If it is taken to the letter it still has an object, because 414 n.º 1 bars shareholders and 414
  n.º 3 sets the capacity that the paragraph also cites; a ground of the list then leads only to the
  general rules on resolutions (56 and 58) and, if it is supervening, to n.º 2.
* `board_reaches_substitution` (depends on the reading): 418 n.º 4 lets the board ask for the
  substitution of a judicially appointed member only "se esta não tiver conselho fiscal", while 419
  n.º 3 lets the "administração" ask, on the same ground of just cause, for the dismissal of those
  "judicialmente nomeados", followed by a new judicial appointment. If 419 n.º 3 also covers the
  members appointed under 418, the board reaches by it what 418 n.º 4 denies. If 418 n.º 4 is the
  special rule for those members, 419 n.º 3 keeps the appointments of 417 and there is no conflict;
  nor is there one if dismissal and substitution are taken as different remedies.
* `late_dismissal_no_ban` (depends on the reading): in 450 n.º 4 the five-year ban runs from the
  facts, not from the dismissal, while the period to ask for the inquiry runs from disclosure (n.º
  3), and the judicial dismissal of 449 n.º 4 has no deadline of its own. If the dismissal comes
  more than five years after the facts there is no ban. That is a gap if the ban is meant to follow
  every dismissal; if the count from the facts is a deliberate limit, as in a period of
  prescription, there is none. The second half of the theorem only records the reading of n.º 3
  under which the inquiry is still open while the transaction is undisclosed.

## Left out
The contents of the functions listed in 420 n.º 1 and 441; the rules of 88 beyond the date of internal effect; the
Código dos Valores Mobiliários items named in 451 n.ºs 4 and 5, which are only listed by letter.
-/

namespace Law.Acts.DL_262_1986.P008

open Law Law.Prazos

/-! ## Helpers -/

/-- Serial number of a calendar day. -/
abbrev Day := Nat

/-- Last day to do an act within `days` days after `start`. The end passes from a Sunday or holiday
to the next working day, as in `passaFim`.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def actEnd (start : Day) (days : Nat) : Day := roll (ccOpen calendario) (start + days)

theorem actEnd_ge (start : Day) (days : Nat) : start + days ≤ actEnd start days := roll_ge _ _

/-- `x` is not later than the end `last` of a period for a request to the court. The end passes
from a Sunday, a holiday or a day of the judicial holidays to the next day that is none of them.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def inTimeInCourt (last x : Date) : Bool :=
  decide (x.toDays ≤ ccEndJuizo calendario last.toDays 0)

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-- Figures of one financial year, for CSC 413 n.º 2 a). -/
structure YearFigures where
  balanceSheet : Cents
  turnover : Cents
  employees : Nat

/-- Two of the three limits of CSC 413 n.º 2 a) are exceeded. -/
def exceedsTwoLimits (y : YearFigures) : Bool :=
  let a := decide (y.balanceSheet > 2000000000)
  let b := decide (y.turnover > 4000000000)
  let c := decide (y.employees > 250)
  (a && b) || (a && c) || (b && c)

/-- The size criteria of CSC 413 n.º 2 a): two consecutive years above two limits, and the company is not wholly dominated
by another that adopts the same model. -/
def largeCompany (whollyDominatedByAdopter : Bool) (year1 year2 : YearFigures) : Bool :=
  !whollyDominatedByAdopter && exceedsTwoLimits year1 && exceedsTwoLimits year2

/-! ## CSC 414 — composition -/

/-- Facts relevant to independence. `holding` is the holding the person owns or on whose owner's behalf the person acts. -/
structure Ties where
  interestGroup : Bool
  holding : Cents
  reelections : Nat
  otherCircumstance : Bool

/-- Source: DL 262/1986 [anexo] art. 414 n.º 5 (vigor 2006-06-30). Independent: not linked to a group with specific
interests, holding (owned or represented) below 2 % of the capital, not re-elected for more than two terms, and no
other circumstance that may affect impartiality (judgment, the list is open). -/
def independent (capital : Cents) (t : Ties) : Bool :=
  !t.interestGroup && !decide (2 * capital ≤ 100 * t.holding) && !decide (2 < t.reelections) && !t.otherCircumstance

/-- Alternative reading of n.º 5 b): more than two terms in total, the first one included. -/
def independentByTerms (capital : Cents) (t : Ties) : Bool :=
  !t.interestGroup && !decide (2 * capital ≤ 100 * t.holding) && !decide (2 < t.reelections + 1) && !t.otherCircumstance

/-- The two readings of "reeleita por mais de dois mandatos" differ only for a person serving a third term. -/
theorem reelection_readings (capital : Cents) (t : Ties) :
    independent capital t ≠ independentByTerms capital t ↔
      t.reelections = 2 ∧ t.interestGroup = false ∧ 100 * t.holding < 2 * capital ∧ t.otherCircumstance = false := by
  rcases t with ⟨g, h, r, o⟩
  cases g <;> cases o <;> by_cases h1 : 2 * capital ≤ 100 * h <;>
    simp [independent, independentByTerms, h1]
  have h2 : 100 * h < 2 * capital := Int.not_le.mp h1
  simp only [h2, and_true]
  by_cases h3 : 2 < r <;> by_cases h4 : 2 < r + 1 <;> simp [h3, h4] <;> omega

inductive PersonKind | natural | lawFirm | auditFirm | otherLegalPerson
  deriving DecidableEq

structure Member where
  kind : PersonKind
  /-- an individual who is a revisor oficial de contas -/
  individualAuditor : Bool
  shareholder : Bool
  fullCapacity : Bool
  /-- "qualificações e a experiência profissional adequadas" -/
  adequateQualifications : Bool
  /-- "curso superior adequado ... e conhecimentos em auditoria ou contabilidade" -/
  degreeAndAccounting : Bool
  independent : Bool

/-- A revisor oficial de contas or a sociedade de revisores oficiais de contas. -/
def isAuditor (m : Member) : Bool :=
  m.kind = .auditFirm || (m.kind = .natural && m.individualAuditor)

/-- Source: DL 262/1986 [anexo] art. 414 n.º 1 (vigor 2006-06-30). The sole auditor and the alternate must be auditors
(individual or firm) and may not be shareholders. -/
def soleAuditorOk (sole alternate : Member) : Bool :=
  isAuditor sole && !sole.shareholder && isAuditor alternate && !alternate.shareholder

/-- Source: DL 262/1986 [anexo] art. 414 n.º 3 (vigor 2006-06-30). The remaining members: law firms, audit firms or
shareholders (exhaustive list); a shareholder must be a natural person with full capacity and adequate qualifications. -/
def remainingMemberOk (m : Member) : Bool :=
  if m.shareholder then m.kind = .natural && m.fullCapacity && m.adequateQualifications
  else m.kind = .lawFirm || m.kind = .auditFirm

/-- A fiscal council: the auditor that n.º 2 requires, if any, and the remaining members. -/
structure Council where
  auditor : Option Member
  others : List Member

def Council.members (c : Council) : List Member := c.auditor.toList ++ c.others

/-- Source: DL 262/1986 [anexo] art. 414 n.ºs 4 e 6 (vigor 2006-06-30). `securitiesOrLarge`: the cases of CSC 413 n.º 2 a)
(securities on a regulated market, or the size criteria), where one member must have the degree and knowledge and be
independent. `listedShares`: shares on a regulated market, where most members must be independent. -/
def expertAndIndependenceOk (securitiesOrLarge listedShares : Bool) (ms : List Member) : Bool :=
  (!securitiesOrLarge || ms.any fun m => m.degreeAndAccounting && m.independent) &&
  (!listedShares || decide (ms.length < 2 * (ms.filter (·.independent)).length))

/-- Source: DL 262/1986 [anexo] art. 414 n.ºs 2, 3, 4 e 6 (vigor 2006-06-30). Qualitative composition of the fiscal council.
An auditor must be a member, except in the model with a separate auditor (CSC 413 n.º 1 b)), where the auditor is
outside the council. -/
def councilOk (separateAuditor securitiesOrLarge listedShares : Bool) (c : Council) : Bool :=
  (if separateAuditor then c.auditor.isNone else c.auditor.any isAuditor) &&
  c.others.all remainingMemberOk && expertAndIndependenceOk securitiesOrLarge listedShares c.members

/-! ## CSC 414-A — incompatibilities -/

/-- The grounds of n.º 1 a) to f), each with its letter. -/
inductive Ground
  /-- a) beneficiary of special advantages from the company -/
  | specialAdvantages
  /-- b) management functions in the company itself -/
  | manager
  /-- c) member of the management body of a company in a relation of control or group with it -/
  | managerOfRelated
  /-- d) partner of a sociedade em nome coletivo in a relation of control with it -/
  | partnerOfControlling
  /-- e) direct or indirect services to, or significant commercial relation with, it or a related company -/
  | supplier
  /-- f) functions in, acting for, or otherwise bound to the interests of a competing business -/
  | competitor
  deriving DecidableEq

/-- Family ties, by blood or affinity. -/
inductive Kin
  | spouse
  | directLine
  | collateral (degree : Nat)

/-- The grounds that bar relatives up to the third degree under g): a), b), c), d) and f). -/
def familyGrounds : List Ground :=
  [.specialAdvantages, .manager, .managerOfRelated, .partnerOfControlling, .competitor]

/-- A relative of the candidate, with the grounds that apply to the relative. -/
structure Relative where
  /-- tells one relative from another -/
  person : Nat
  kin : Kin
  grounds : List Ground

structure Candidate where
  grounds : List Ground
  family : List Relative
  /-- h) other companies in which the person has management or supervision functions -/
  otherCompanies : Nat
  /-- h) law firm, audit firm or auditor: outside the limit of five -/
  exemptProfession : Bool
  /-- i) an auditor with another incompatibility under the auditors' own legislation -/
  auditorIncompatibility : Bool
  /-- j) maior acompanhado dependent on representation or prior authorization for patrimonial acts -/
  dependentAdult : Bool
  insolvent : Bool
  /-- j) convicted to a penalty that implies inhibition, even temporary, from public functions -/
  inhibitedByConviction : Bool

def kin414A : Kin → Bool
  | .spouse => true
  | .directLine => true
  | .collateral n => decide (n ≤ 3)

/-- Source: DL 262/1986 [anexo] art. 414-A n.º 1 g) (vigor 2019-02-10). Whether ground `g` of a
relative bars the candidate: a), b), c), d) or f), for the spouse and relatives in the direct line
or up to the third collateral degree; e), for the spouse only. -/
def barsRelative : Kin → Ground → Bool
  | .spouse, .supplier => true
  | k, g => kin414A k && familyGrounds.contains g

/-- The bars that reach the candidate through the family, each with the relative it comes from.
`set` is the list of grounds set aside by another rule (none for the fiscal council). -/
def familyBars (set : List Ground) (family : List Relative) : List (Nat × Ground) :=
  family.flatMap fun r =>
    (r.grounds.filter fun g => barsRelative r.kin g && !set.contains g).map (r.person, ·)

/-- At least one bar reaches the candidate through the family. -/
def barredByFamily (set : List Ground) (family : List Relative) : Bool :=
  !(familyBars set family).isEmpty

/-- The list of n.º 1 with some grounds set aside, for the person (`setOwn`) and through the family (`setFamily`). -/
def incompatibleExcept (setOwn setFamily : List Ground) (c : Candidate) : Bool :=
  (c.grounds.any fun g => !setOwn.contains g) || barredByFamily setFamily c.family ||
  (!c.exemptProfession && decide (5 ≤ c.otherCompanies)) || c.auditorIncompatibility ||
  c.dependentAdult || c.insolvent || c.inhibitedByConviction

/-- Source: DL 262/1986 [anexo] art. 414-A n.º 1 (vigor 2019-02-10). Who may not be elected or designated member of the fiscal
council, sole auditor or auditor: any of grounds a) to j). -/
def incompatible (c : Candidate) : Bool := incompatibleExcept [] [] c

/-- h) five or more other companies, outside the exempt professions. -/
def fiveOrMore (c : Candidate) : Bool := !c.exemptProfession && decide (5 ≤ c.otherCompanies)

/-- Source: DL 262/1986 [anexo] art. 414-A n.º 2 (vigor 2019-02-10). A ground that appears after
the designation makes the designation lapse, even if the person already had another ground at the
time, own or of the family. -/
def lapses (atDesignation now : Candidate) : Bool :=
  (now.grounds.any fun g => !atDesignation.grounds.contains g) ||
  ((familyBars [] now.family).any fun b => !(familyBars [] atDesignation.family).contains b) ||
  (fiveOrMore now && !fiveOrMore atDesignation) ||
  (now.auditorIncompatibility && !atDesignation.auditorIncompatibility) ||
  (now.dependentAdult && !atDesignation.dependentAdult) ||
  (now.insolvent && !atDesignation.insolvent) ||
  (now.inhibitedByConviction && !atDesignation.inhibitedByConviction)

/-- A designation can only lapse for a ground that now applies. -/
theorem lapses_implies_incompatible (a n : Candidate) (h : lapses a n = true) : incompatible n = true := by
  simp only [lapses, Bool.or_eq_true] at h
  simp only [incompatible, incompatibleExcept, Bool.or_eq_true]
  rcases h with (((((h | h) | h) | h) | h) | h) | h
  · obtain ⟨x, hx, _⟩ := List.any_eq_true.mp h
    exact .inl (.inl (.inl (.inl (.inl (.inl (List.any_eq_true.mpr ⟨x, hx, rfl⟩))))))
  · obtain ⟨b, hb, _⟩ := List.any_eq_true.mp h
    have hf : barredByFamily [] n.family = true := by
      simp [barredByFamily, List.ne_nil_of_mem hb]
    exact .inl (.inl (.inl (.inl (.inl (.inr hf)))))
  all_goals simp_all [fiveOrMore]

/-- A brother had special advantages at the election; later the spouse starts to supply services to
the company. The second bar makes the designation lapse, and the first alone does not. -/
example :
    let brother : Relative := ⟨1, .collateral 2, [.specialAdvantages]⟩
    let elected : Candidate :=
      ⟨[], [brother, ⟨2, .spouse, []⟩], 0, false, false, false, false, false⟩
    lapses elected { elected with family := [brother, ⟨2, .spouse, [.supplier]⟩] } = true ∧
    lapses elected elected = false := by decide

/-- Source: DL 262/1986 [anexo] art. 414-A n.º 3 (vigor 2019-02-10). Null designation, as written: breach of the
incompatibility in n.º 1 of "o artigo anterior" (414: the sole auditor or alternate may not be a shareholder) or of one in
the statutes, or lack of the capacity required by n.º 3 of the same article (of a shareholder member). -/
def nullAsWritten (isSoleAuditorOrAlternate statutesIncompatible : Bool) (m : Member) (_ : Candidate) : Bool :=
  (isSoleAuditorOrAlternate && m.shareholder) || statutesIncompatible ||
  (!isSoleAuditorOrAlternate && m.shareholder && !m.fullCapacity)

/-- The same rule if the reference is corrected to the list of incompatibilities in 414-A n.º 1. -/
def nullIfCorrected (isSoleAuditorOrAlternate statutesIncompatible : Bool) (m : Member) (c : Candidate) : Bool :=
  nullAsWritten isSoleAuditorOrAlternate statutesIncompatible m c || incompatible c

/-- FINDING (depends on the reading). With the reference taken to the letter, a council member with
full capacity and no bar in the statutes is not struck by the nullity of n.º 3, whatever ground of
414-A n.º 1 applies; with the reference corrected to 414-A n.º 1 every such ground makes it null. -/
theorem literal_nullity_ignores_414A (m : Member) (c : Candidate) (hm : m.fullCapacity = true)
    (hc : incompatible c = true) :
    nullAsWritten false false m c = false ∧ nullIfCorrected false false m c = true := by
  simp [nullAsWritten, nullIfCorrected, hm, hc]

/-- h) if the audited company itself counted once the person has taken office. -/
def fiveCountingThis (c : Candidate) : Bool := !c.exemptProfession && decide (5 ≤ c.otherCompanies + 1)

/-- If the audited company counted, a person with functions in exactly four others could be elected (four companies at that
time) and the designation would lapse on taking office. With any other number the two ways of counting agree. -/
theorem five_companies_readings (c : Candidate) (h : c.exemptProfession = false) :
    (decide (5 ≤ c.otherCompanies) = false ∧ fiveCountingThis c = true) ↔ c.otherCompanies = 4 := by
  simp [fiveCountingThis, h]; omega

/-- A person named by a firm that is a member of the council, under n.ºs 4 and 5. -/
structure Delegate where
  /-- one of the firm's auditors, or one of the law firm's partners -/
  belongsToFirm : Bool
  candidate : Candidate

/-- Source: DL 262/1986 [anexo] art. 414-A n.ºs 4 a 6 (vigor 2019-02-10). An audit firm names one or two of its auditors to
attend the meetings, a law firm one of its partners; those named are subject to the incompatibilities of n.º 1. -/
def delegatesOk (kind : PersonKind) (ds : List Delegate) : Bool :=
  (match kind with
    | .auditFirm => decide (1 ≤ ds.length ∧ ds.length ≤ 2)
    | .lawFirm => ds.length == 1
    | _ => ds.isEmpty) &&
  ds.all fun d => d.belongsToFirm && !incompatible d.candidate

/-! ## CSC 415 — designation and substitution -/

inductive Appointer | generalMeeting | constitutiveMeeting | contract | other
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 415 n.º 1 (vigor 2006-06-30). Members, alternates, sole auditor and auditor are elected by
the general meeting; the first designation may also be made in the contract or by the constitutive meeting. -/
def appointerOk415 (first : Bool) : Appointer → Bool
  | .generalMeeting => true
  | .constitutiveMeeting | .contract => first
  | .other => false

/-- Source: DL 262/1986 [anexo] art. 415 n.º 1 (vigor 2006-06-30). Term in months: the one set in the contract, at most four
years (`none`: not allowed); four years if no period is indicated. -/
def termMonths415 (indicated : Option Nat) : Option Nat :=
  match indicated with
  | none => some 48
  | some m => if m ≤ 48 then some m else none

/-- Last day of the term of a person elected on `start` for `months`. -/
def termEnd415 (start : Date) (months : Nat) : Date := addMonths start months

/-- Source: DL 262/1986 [anexo] arts. 414-B n.º 1, 415 n.º 2 (vigor 2006-06-30). The chair is the
effective member designated by the contract or the general meeting (`designated`) or, if they
designate none, the one the council chooses. A replacement during the term is chosen by the other
members from among themselves and serves only to the end of the original period. -/
def chairOk415 {Person : Type} [DecidableEq Person] (effective : List Person)
    (designated formerChair : Option Person) (chair : Person) (chosenByMembers : Bool)
    (servesUntil originalEnd : Date) : Bool :=
  effective.contains chair &&
  match formerChair, designated with
  | some old, _ => chosenByMembers && chair != old && servesUntil = originalEnd
  | none, some d => chair = d
  | none, none => chosenByMembers

/-- The meeting elects members 1, 2 and 3 and names no chair: the council may choose member 1. If
the meeting named member 2, the council may not. -/
example : [none, some 2].map (fun d =>
    chairOk415 [1, 2, 3] d none 1 true ⟨2029, 12, 31⟩ ⟨2029, 12, 31⟩) = [true, false] := by decide

/-- Source: DL 262/1986 [anexo] art. 415 n.º 3 (vigor 2006-06-30). Whether an alternate may take the place of a member who is
temporarily prevented or has left: an auditor alternate only for an auditor; another alternate, unless the member is
an auditor and an auditor alternate is available. -/
def mayReplace415 (alternateIsAuditor memberIsAuditor auditorAlternateAvailable : Bool) : Bool :=
  if alternateIsAuditor then memberIsAuditor else !(memberIsAuditor && auditorAlternateAvailable)

inductive Absence | temporary | ceased

inductive Filling
  | alternateDuringImpediment
  /-- until the first annual meeting, which fills the vacancies -/
  | alternateUntilAnnualMeeting
  /-- new election for all vacant posts, members and alternates -/
  | newElection
  | none
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 415 n.ºs 3 a 5 (vigor 2006-06-30). How an absence is covered: by an alternate while the
impediment lasts, or until the first annual meeting if the member left; by new election when a vacancy cannot be filled
for lack of elected alternates. -/
def filling415 (alternateAvailable : Bool) : Absence → Filling
  | .temporary => if alternateAvailable then .alternateDuringImpediment else .none
  | .ceased => if alternateAvailable then .alternateUntilAnnualMeeting else .newElection

/-- Where the auditor must sit on the council, 415 n.º 3 alone lets a non-auditor alternate replace the auditor when no
auditor alternate is left, but the resulting council breaks 414 n.º 2. -/
theorem non_auditor_cannot_fill_auditor_seat (alt : Member) (h : isAuditor alt = false) (others : List Member)
    (large listed : Bool) :
    mayReplace415 (isAuditor alt) true false = true ∧ councilOk false large listed ⟨some alt, others⟩ = false := by
  simp [mayReplace415, councilOk, h]

/-! ## CSC 416 — appointment by the Ordem dos Revisores Oficiais de Contas -/

/-- Source: DL 262/1986 [anexo] art. 416 n.º 1 (vigor 2006-06-30). The failure to designate the auditor by the end of the legal
period is reported to the Ordem within the following 15 days, by any shareholder or member of the governing bodies. -/
def reportOk416 (legalPeriodEnd reported : Day) (byShareholderOrOfficer : Bool) : Bool :=
  byShareholderOrOfficer && decide (legalPeriodEnd < reported ∧ reported ≤ actEnd legalPeriodEnd 15)

/-- Source: DL 262/1986 [anexo] art. 416 n.ºs 2 e 3 (vigor 2006-06-30); DL 4/2015 [anexo] art. 87
(vigor 1900-01-01). The Ordem must appoint an auditor within 15 working days of the communication;
the person appointed is subject to the incompatibilities of CSC 414-A. -/
def officialAppointmentOk416 (communicated appointed : Day) (m : Member) (c : Candidate) : Bool :=
  decide (appointed ≤ cpaEnd calendario false communicated 15) && isAuditor m && !incompatible c

/-- Communication on Monday, 2 March 2026: the Ordem may appoint until 23 March. In the other
reading, with running days, the period ends on 17 March. -/
example :
    cpaEnd calendario false (Date.toDays ⟨2026, 3, 2⟩) 15 = Date.toDays ⟨2026, 3, 23⟩ ∧
    actEnd (Date.toDays ⟨2026, 3, 2⟩) 15 = Date.toDays ⟨2026, 3, 17⟩ := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 416 n.º 2 (vigor 2006-06-30). The auditor in office after the official appointment: the one
appointed, unless the general meeting elects another, who only completes the current period (end date unchanged). -/
def auditorAfter416 {α : Type} (appointed : α) (electedInstead : Option α) (periodEnd : Date) : α × Date :=
  (electedInstead.getD appointed, periodEnd)

/-! ## CSC 418 — judicial appointment at the request of minorities -/

structure MinorityRequest where
  /-- nominal value and acquisition date of the applicants' shares -/
  shares : List (Nat × Date)
  votedAgainstWinningProposals : Bool
  voteRecordedInMinutes : Bool
  boardElection : Date
  councilElection : Date
  filed : Date

def earlier (a b : Date) : Date := if a ≤ b then a else b
def later (a b : Date) : Date := if a ≤ b then b else a

/-- Source: DL 262/1986 [anexo] art. 418 n.º 5 (vigor 2006-06-30); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Only shares held for at least three months before the date of
the meetings count. -/
def countingShares418 (r : MinorityRequest) : Nat :=
  let limite := mesesAntes (earlier r.boardElection r.councilElection) 3
  ((r.shares.filter fun s => decide (s.2 ≤ limite)).map (·.1)).sum

/-- Meetings on 28 February: shares bought on 28 November count, and those of the 30th do not. -/
example :
    countingShares418 ⟨[(100, ⟨2025, 11, 28⟩), (50, ⟨2025, 11, 30⟩)], true, true, ⟨2026, 2, 28⟩,
      ⟨2026, 2, 28⟩, ⟨2026, 3, 2⟩⟩ = 100 := by decide

/-- Source: DL 262/1986 [anexo] art. 418 n.º 1 (vigor 2006-06-30). The court may appoint one more member and an alternate if the
applicants hold at least one tenth of the capital, voted against the winning proposals, had that vote recorded, and
apply within 30 days after the meeting that elected board and council (after the last one, if there were two). -/
def requestAdmissible418 (capital : Nat) (r : MinorityRequest) : Bool :=
  let last := later r.boardElection r.councilElection
  decide (0 < capital ∧ capital ≤ 10 * countingShares418 r) && r.votedAgainstWinningProposals && r.voteRecordedInMinutes &&
  decide (last ≤ r.filed) && inTimeInCourt (last.addDays 30) r.filed

/-- Meetings on 26 June 2026: day 30 falls in the judicial holidays, and the request may be filed
until 1 September. -/
example : [1, 2].map (fun d => requestAdmissible418 1000 ⟨[(100, ⟨2025, 1, 2⟩)], true, true,
    ⟨2026, 6, 26⟩, ⟨2026, 6, 26⟩, ⟨2026, 9, d⟩⟩) = [true, false] := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 418 n.ºs 1 e 2 (vigor 2006-06-30). Most effective members (each with an alternate) the court
may appoint, by number of minorities with an admissible request: one for one minority, two for several; only one more
where there is a sole auditor. -/
def maxCourtMembers418 (soleAuditor : Bool) (minorities : Nat) : Nat :=
  if soleAuditor then min minorities 1 else min minorities 2

/-- Source: DL 262/1986 [anexo] art. 418 n.º 3 (vigor 2006-06-30). End of office of a court-appointed member: with the elected
members, or earlier if the court grants a request of the shareholders who asked for the appointment. -/
def end418 (electedMembersEnd : Date) (grantedOnRequestOfApplicants : Option Date) : Date :=
  match grantedOnRequestOfApplicants with
  | none => electedMembersEnd
  | some d => earlier d electedMembersEnd

inductive Applicant
  | fiscalCouncil
  | board
  /-- the shareholders who asked for the judicial appointment -/
  | appointingShareholders
  | anyoneElse
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 418 n.º 4 (vigor 2006-06-30). Who may ask the court, with just cause, to substitute the
member it appointed: the fiscal council, the shareholders who asked for the appointment, and the board only if the
company has no fiscal council. -/
def maySeekSubstitution418 (hasFiscalCouncil justCause : Bool) : Applicant → Bool
  | .fiscalCouncil => hasFiscalCouncil && justCause
  | .appointingShareholders => justCause
  | .board => !hasFiscalCouncil && justCause
  | .anyoneElse => false

/-! ## CSC 419 — dismissal -/

/-- Source: DL 262/1986 [anexo] art. 419 n.ºs 1 e 2 (vigor 2006-06-30). The general meeting may dismiss members of the council, the
auditor or the sole auditor only with just cause, only if not appointed by the court, and after hearing them at the
meeting on the facts alleged. -/
def meetingMayDismiss419 (justCause appointedByCourt heardAtMeeting : Bool) : Bool :=
  justCause && !appointedByCourt && heardAtMeeting

/-- Source: DL 262/1986 [anexo] art. 419 n.º 3 (vigor 2006-06-30). The court may dismiss a person it appointed, with just cause, at
the request of the management or of those who asked for the appointment. -/
def courtMayDismiss419 (appointedByCourt justCause : Bool) : Applicant → Bool
  | .board | .appointingShareholders => appointedByCourt && justCause
  | _ => false

/-- Source: DL 262/1986 [anexo] art. 419 n.º 3 (vigor 2006-06-30). If the court orders the dismissal there must be a new judicial
appointment. -/
def newCourtAppointment419 (dismissalOrdered : Bool) : Bool := dismissalOrdered

/-- FINDING (depends on the reading). If 419 n.º 3 also covers the members appointed under 418, the
board of a company with a fiscal council may not ask for their substitution (418 n.º 4), but on the
same just cause it may ask for their dismissal, which brings a new appointment. -/
theorem board_reaches_substitution :
    maySeekSubstitution418 true true .board = false ∧
    newCourtAppointment419 (courtMayDismiss419 true true .board) = true := by decide

/-- Source: DL 262/1986 [anexo] art. 419 n.º 4 (vigor 2006-06-30). Members of the council and auditors present to the chair of the
general meeting, within 30 days of the end of their functions, a report on the supervision carried out. -/
def finalReportInTime419 (functionsEnded : Day) (presented : Option Day) : Bool :=
  presented.any fun d => decide (d ≤ actEnd functionsEnded 30)

/-- Source: DL 262/1986 [anexo] art. 419 n.º 5 (vigor 2006-06-30). Once the report is presented, the chair of the general meeting
must at once give copies to the management and the fiscal council and in due time submit it to the meeting. -/
def chairDutyMet419 (presented copiesToBoardAtOnce copiesToCouncilAtOnce submittedToMeeting : Bool) : Bool :=
  !presented || (copiesToBoardAtOnce && copiesToCouncilAtOnce && submittedToMeeting)

/-! ## CSC 420-A — duty of vigilance -/

/-- The procedure after the auditor learns of facts that reveal serious difficulties. Days are serial numbers. -/
structure Vigilance where
  /-- n.º 1: communicated immediately, by registered letter, to the chair of the board -/
  communicatedAtOnce : Bool
  /-- day the chair received the letter -/
  received : Day
  /-- reply of the chair by registered letter -/
  reply : Option Day
  /-- the auditor considers the reply satisfactory -/
  replySatisfactory : Bool
  /-- the auditor's request that the chair convene the board -/
  request : Option Day
  /-- meeting of the board, with the auditor present -/
  meeting : Option Day
  /-- the measures are considered adequate to safeguard the company's interest -/
  measuresAdequate : Bool
  /-- the auditor's request, by registered letter, for a general meeting -/
  generalMeetingRequest : Option Day

/-- Last day for the chair's reply (420-A n.º 2). -/
def replyEnd420A (v : Vigilance) : Day := actEnd v.received 30

/-- Last day to ask for a board meeting (420-A n.º 3), counted from the last day for the reply. -/
def requestEnd420A (v : Vigilance) : Day := actEnd (replyEnd420A v) 15

/-- Source: DL 262/1986 [anexo] art. 420-A n.º 2 (vigor 2006-06-30). The chair must reply by registered letter within 30 days of
receiving the letter. -/
def repliedInTime420A (v : Vigilance) : Bool := v.reply.any fun d => decide (d ≤ replyEnd420A v)

/-- Source: DL 262/1986 [anexo] art. 420-A n.º 3 (vigor 2006-06-30). The auditor must ask for a board meeting if there is no reply in
time or the reply is not considered satisfactory. -/
def mustRequestBoard420A (v : Vigilance) : Bool := !(repliedInTime420A v && v.replySatisfactory)

/-- Source: DL 262/1986 [anexo] art. 420-A n.º 3 (vigor 2006-06-30). The request is made within 15 days after the end of the 30 days
for the reply, even if an unsatisfactory reply came earlier. -/
def requestedInTime420A (v : Vigilance) : Bool :=
  v.request.any fun d => decide (d ≤ requestEnd420A v)

/-- Source: DL 262/1986 [anexo] art. 420-A n.º 3 (vigor 2006-06-30). The day of the board meeting, if held within 15 days of the
request made on day `req`. -/
def meetingInTime420A (v : Vigilance) (req : Day) : Option Day :=
  v.meeting.filter fun d => decide (req ≤ d ∧ d ≤ actEnd req 15)

/-- Source: DL 262/1986 [anexo] art. 420-A n.º 4 (vigor 2006-06-30). If that meeting is not held, or its measures are not considered
adequate, last day for the auditor to ask for a general meeting: eight days after the end of the period for the meeting,
or after the meeting. `none`: no duty to ask. -/
def generalMeetingDeadline420A (v : Vigilance) (req : Day) : Option Day :=
  match meetingInTime420A v req with
  | none => some (actEnd (actEnd req 15) 8)
  | some m => if v.measuresAdequate then none else some (actEnd m 8)

/-- Source: DL 262/1986 [anexo] art. 420-A n.ºs 1, 3 e 4 (vigor 2006-06-30). The auditor fulfilled all the duties. -/
def auditorComplied420A (v : Vigilance) : Bool :=
  v.communicatedAtOnce &&
  (!mustRequestBoard420A v ||
    (requestedInTime420A v &&
      match v.request with
      | none => false
      | some req =>
        match generalMeetingDeadline420A v req with
        | none => true
        | some last => v.generalMeetingRequest.any fun d => decide (d ≤ last)))

/-- Source: DL 262/1986 [anexo] art. 420-A n.ºs 5 e 6 (vigor 2006-06-30). Damage for which the auditor answers jointly with the
members of the board: the damage to the company resulting from non-compliance with n.ºs 1, 3 and 4. The communications
made under those paragraphs give rise to no civil liability. -/
def auditorJointLiability420A (v : Vigilance) (damageFromOmission _damageFromCommunicating : Cents) : Cents :=
  if auditorComplied420A v then 0 else damageFromOmission

/-- Source: DL 262/1986 [anexo] art. 420-A n.º 7 (vigor 2006-06-30). A member of the fiscal council who notices facts that reveal
difficulties in the normal pursuit of the object must report them immediately to the auditor by registered letter. -/
def memberDutyMet420A (noticedFacts reportedToAuditorAtOnce byRegisteredLetter : Bool) : Bool :=
  !noticedFacts || (reportedToAuditorAtOnce && byRegisteredLetter)

/-- With no board meeting and the request made on its last day, the last day to ask for a general
meeting is never less than 68 days after the letter is received. -/
theorem longest_procedure_at_least_68_days (v : Vigilance) (last : Day) (hm : v.meeting = none)
    (h : generalMeetingDeadline420A v (requestEnd420A v) = some last) :
    v.received + 68 ≤ last := by
  simp [generalMeetingDeadline420A, meetingInTime420A, hm] at h
  have h1 := actEnd_ge v.received 30
  have h2 := actEnd_ge (replyEnd420A v) 15
  have h3 := actEnd_ge (requestEnd420A v) 15
  have h4 := actEnd_ge (actEnd (requestEnd420A v) 15) 8
  unfold requestEnd420A replyEnd420A Day at *
  omega

/-- It may be more. Letter received on 6 March 2026: day 30 is Easter Sunday, and the four periods
end on 6 April, 21 April, 6 May and 14 May, day 69. -/
example :
    let v : Vigilance := ⟨true, Date.toDays ⟨2026, 3, 6⟩, none, false, none, none, false, none⟩
    [replyEnd420A v, requestEnd420A v].map Date.ofDays = [⟨2026, 4, 6⟩, ⟨2026, 4, 21⟩] ∧
    generalMeetingDeadline420A v (requestEnd420A v) = some (v.received + 69) := by decide +kernel

/-! ## CSC 423 — meetings and resolutions of the fiscal council -/

/-- Quarter of the calendar year, 0 to 3. -/
def quarter (d : Date) : Nat := (d.m - 1) / 3

/-- At least one meeting in each quarter of `year`. -/
def everyQuarter (year : Nat) (meetings : List Date) : Bool :=
  [0, 1, 2, 3].all fun q => meetings.any fun d => d.y == year && quarter d == q

/-- Source: DL 262/1986 [anexo] art. 423 n.º 1 (vigor 2010-05-24). The fiscal council meets at least once in every quarter. -/
def meetingsOk423 (year : Nat) (meetings : List Date) : Bool := everyQuarter year meetings

/-- Source: DL 262/1986 [anexo] art. 423 n.º 1 (vigor 2010-05-24). Meetings by telematic means (rule of CSC 410 n.º 8): unless the
statutes forbid it, if the company ensures authenticity and security and records content and participants. -/
def telematicOk423 (forbiddenByStatutes authenticAndSecure recorded : Bool) : Bool :=
  !forbiddenByStatutes && authenticAndSecure && recorded

/-- Source: DL 262/1986 [anexo] art. 423 n.º 2 (vigor 2010-05-24). Resolutions are taken by majority of the members taking part. At
exactly half, the chair's vote decides if the council has an even number of members or the statutes so provide
(CSC 414-B n.º 2 and 395 n.º 3). -/
def passes423 (councilSize participants inFavour : Nat) (statutesGiveCastingVote chairInFavour : Bool) : Bool :=
  decide (participants < 2 * inFavour) ||
  (decide (0 < participants ∧ participants = 2 * inFavour) && (councilSize % 2 == 0 || statutesGiveCastingVote) && chairInFavour)

structure Minutes where
  inBookOrLooseSheets : Bool
  /-- for each participant, whether he or she signed -/
  signatures : List Bool
  namesMembersPresent : Bool
  summaryOfChecksAndResolutions : Bool
  /-- for each dissenting member, whether the reasons were entered -/
  dissentReasons : List Bool

/-- Source: DL 262/1986 [anexo] art. 423 n.ºs 2 a 4 (vigor 2010-05-24). Minutes of each meeting: signed by all who took part, naming
those present, with a summary of the main checks and of the resolutions, and the reasons of each dissenting member. -/
def minutesOk423 (m : Minutes) : Bool :=
  m.inBookOrLooseSheets && m.signatures.all id && m.namesMembersPresent && m.summaryOfChecksAndResolutions &&
  m.dissentReasons.all id

/-! ## CSC 423-B — audit committee -/

structure CommitteeMember where
  member : Member
  candidate : Candidate
  executiveFunctions : Bool

/-- Source: DL 262/1986 [anexo] art. 423-B n.º 3 (vigor 1900-01-01). Personal conditions: no executive functions, and the
incompatibilities of CSC 414-A except its n.º 1 b). `familyToo`: whether the exception also covers relatives of persons
who manage the company. -/
def committeeMemberOk (familyToo : Bool) (m : CommitteeMember) : Bool :=
  !m.executiveFunctions && !incompatibleExcept [.manager] (if familyToo then [.manager] else []) m.candidate

/-- Source: DL 262/1986 [anexo] arts. 390 n.º 3 (vigor 2006-06-30), 423-B n.º 6 (vigor
1900-01-01). Who may sit on the audit committee under 414 n.º 3: those it admits and, since
directors need not be shareholders, a natural person with full capacity who holds no shares. -/
def committeeStatusOk (m : Member) : Bool :=
  remainingMemberOk m || (!m.shareholder && m.kind = .natural && m.fullCapacity)

/-- The two readings of 423-B n.º 6 differ exactly for a natural person with full capacity who holds
no shares: to the letter of 414 n.º 3 that person is refused. -/
theorem committee_status_readings (m : Member) :
    committeeStatusOk m ≠ remainingMemberOk m ↔
      m.shareholder = false ∧ m.kind = .natural ∧ m.fullCapacity = true := by
  rcases m with ⟨k, _, _ | _, _ | _, _, _, _⟩
  all_goals cases k <;> simp [committeeStatusOk, remainingMemberOk]

/-- 414 n.º 3 is read so that a natural person with full capacity who holds no shares is admitted
(`committeeStatusOk`). Source: DL 262/1986 [anexo] art. 423-B (vigor 1900-01-01). Composition of
the audit committee: part of the board, with the number of members fixed in the statutes, at least
three; no executive functions or incompatibilities (n.º 3); an independent expert (n.º 4) and a
majority of independents (n.º 5) where required; the conditions of CSC 414 n.º 3 (n.º 6). -/
def committeeOk (familyToo securitiesOrLarge listedShares : Bool) (boardSize fixedInStatutes : Nat)
    (ms : List CommitteeMember) : Bool :=
  decide (ms.length < boardSize ∧ 3 ≤ ms.length ∧ ms.length = fixedInStatutes) &&
  ms.all (committeeMemberOk familyToo) && ms.all (fun m => committeeStatusOk m.member) &&
  expertAndIndependenceOk securitiesOrLarge listedShares (ms.map (·.member))

/-- A company with an audit committee needs at least four directors. -/
theorem committee_needs_four_directors (f s l : Bool) (n k : Nat) (ms : List CommitteeMember)
    (h : committeeOk f s l n k ms = true) : 4 ≤ n := by
  simp [committeeOk] at h; omega

/-- A candidate with no ground except being the spouse of a director of the same company. -/
def spouseOfDirector : Candidate :=
  ⟨[.manager], [⟨1, .spouse, [.manager]⟩], 0, false, false, false, false, false⟩

/-- Whether a non-executive director married to another director of the company may sit on the audit committee depends
only on the reading of "com excepção do disposto na alínea b)". -/
theorem family_of_directors (m : Member) :
    committeeMemberOk true ⟨m, spouseOfDirector, false⟩ = true ∧
    committeeMemberOk false ⟨m, spouseOfDirector, false⟩ = false := ⟨rfl, rfl⟩

/-! ## CSC 425 — designation of the executive board -/

inductive Route
  | namedInStatutes
  | supervisoryCouncil
  | generalMeeting
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 425 n.º 1 (vigor 1900-01-01). Who designates the administrators: the statutes themselves;
failing that the supervisory council, or the general meeting if the statutes so determine. -/
def route425 (namedInStatutes statutesGiveToMeeting : Bool) : Route :=
  if namedInStatutes then .namedInStatutes else if statutesGiveToMeeting then .generalMeeting else .supervisoryCouncil

/-- Source: DL 262/1986 [anexo] art. 425 n.º 2 (vigor 1900-01-01). Last day of the term: the period fixed in the contract, at most
four calendar years (`none`: not allowed), four if it fixes none; the year of appointment counts as a full year. -/
def termEnd425 (appointed : Date) (yearsInContract : Option Nat) : Option Date :=
  let n := yearsInContract.getD 4
  if 1 ≤ n ∧ n ≤ 4 then some ⟨appointed.y + n - 1, 12, 31⟩ else none

/-- Under the default periods, an administrator and the auditor appointed on the same day do not end together: the
administrator's term (425 n.º 2) always ends before the auditor's (415 n.º 1). CSC 391 n.º 4 counts the term of ordinary
directors as 425 does, so the same gap exists between them and a fiscal council. -/
theorem administrator_term_ends_first (d e : Date) (he : termEnd425 d none = some e) :
    e < termEnd415 d 48 := by
  simp [termEnd425] at he
  subst he
  show Date.key _ < Date.key _
  simp only [termEnd415, addMonths, Date.key]
  omega

/-- Source: DL 262/1986 [anexo] art. 425 n.º 3 (vigor 1900-01-01). Still in office on day `t`: until a new designation, even after
the end of the term, unless dismissed or resigned. The end of the term is therefore not an input. -/
def inOffice425 (newDesignation dismissedOrResigned : Option Date) (t : Date) : Bool :=
  newDesignation.all (fun d => decide (t < d)) && dismissedOrResigned.all (fun d => decide (t < d))

/-- Source: DL 262/1986 [anexo] art. 425 n.º 3 (vigor 1900-01-01). Re-eligible, except in cases of dismissal or resignation. -/
def reeligible425 (dismissed resigned : Bool) : Bool := !dismissed && !resigned

/-- Source: DL 262/1986 [anexo] art. 425 n.º 4 (vigor 1900-01-01). On a definitive or temporary absence the supervisory council
provides the substitution; where the general meeting designates the administrators, the next general meeting must also
ratify that decision. -/
def substitutionSettled425 (r : Route) (decidedByCouncil ratifiedByNextMeeting : Bool) : Bool :=
  decidedByCouncil && (r != .generalMeeting || ratifiedByNextMeeting)

/-- Source: DL 262/1986 [anexo] art. 425 n.º 4 (vigor 1900-01-01). Alternate administrators (rule of CSC 390 n.º 5): if the contract
authorizes them, up to one third of the number of effective administrators. -/
def alternatesOk425 (contractAuthorizes : Bool) (alternates effective : Nat) : Bool :=
  alternates == 0 || (contractAuthorizes && decide (3 * alternates ≤ effective))

inductive Representation425
  /-- by another administrator at one meeting, by letter to the chair (CSC 410 n.º 5) -/
  | atMeeting (contractPermits byAdministrator letterToChair instrumentAlreadyUsed : Bool)
  /-- agents named by the company for certain acts or categories of acts (CSC 391 n.º 8) -/
  | agentForCertainActs
  | general

/-- Source: DL 262/1986 [anexo] art. 425 n.º 5 (vigor 1900-01-01). An administrator may not be represented in office, except at a
meeting under the contract, each instrument serving once; the company may still name agents for certain acts. -/
def representationOk425 : Representation425 → Bool
  | .atMeeting c a l used => c && a && l && !used
  | .agentForCertainActs => true
  | .general => false

structure AdministratorFacts where
  /-- a) member of the supervisory council -/
  onSupervisoryCouncil : Bool
  /-- appointed as a temporary substitute under CSC 437 n.ºs 2 and 3 -/
  substituteUnder437 : Bool
  /-- b) member of a supervisory body of a company in a relation of control or group -/
  supervisesRelated : Bool
  /-- c) persons in the situation of b), each with a number that tells them apart and the tie -/
  kinSupervisingRelated : List (Nat × Kin)
  /-- d) -/
  fullCapacity : Bool

def kin425 : Kin → Bool
  | .spouse => true
  | .directLine => true
  | .collateral n => decide (n ≤ 2)

/-- Grounds b), c) and d) of 425 n.º 6. -/
def barred425bcd (f : AdministratorFacts) : Bool :=
  f.supervisesRelated || f.kinSupervisingRelated.any (fun r => kin425 r.2) || !f.fullCapacity

/-- Source: DL 262/1986 [anexo] art. 425 n.ºs 6 e 7 (vigor 1900-01-01). The designation is null: a) member of the supervisory council
(save the substitution of CSC 437), b) member of a supervisory body of a related company, c) spouse, direct line or
up to second collateral degree of a person in b), d) lack of full capacity. Being a shareholder is not required. -/
def designationNull425 (f : AdministratorFacts) : Bool :=
  (f.onSupervisoryCouncil && !f.substituteUnder437) || barred425bcd f

/-- Source: DL 262/1986 [anexo] art. 425 n.º 7 (vigor 1900-01-01). Immediate end of functions when
b), c) or d) appears later, even if another was already present; a) is not in that list. -/
def ceases425 (atDesignation now : AdministratorFacts) : Bool :=
  let kinBars (f : AdministratorFacts) :=
    (f.kinSupervisingRelated.filter fun r => kin425 r.2).map (·.1)
  (now.supervisesRelated && !atDesignation.supervisesRelated) ||
  ((kinBars now).any fun p => !(kinBars atDesignation).contains p) ||
  (!now.fullCapacity && atDesignation.fullCapacity)

/-- Source: DL 262/1986 [anexo] art. 425 n.º 8 (vigor 1900-01-01). A legal person designated administrator (rule of CSC 390 n.º 4) must
name a natural person, who serves in his or her own name; both answer jointly for that person's acts. Result: who
answers (`true`: the legal person too), or `none` if no natural person was named. -/
def liable425 {α : Type} (legalPerson : Bool) (designated : α) (namedNaturalPerson : Option α) : Option (List α) :=
  if legalPerson then namedNaturalPerson.map fun p => [p, designated] else some [designated]

/-- The two family bars do not mirror each other. If X and Y are collateral relatives in the third degree (uncle and nephew)
and Y supervises company B, X may be designated administrator of the related company A (425 n.º 6 c) stops at the second
degree); but X's post makes Y, without any other ground, incompatible in B (414-A n.º 1 c) and g), third degree). -/
theorem third_degree_mismatch :
    designationNull425 ⟨false, false, false, [(1, .collateral 3)], true⟩ = false ∧
    incompatible
      ⟨[], [⟨1, .collateral 3, [.managerOfRelated]⟩], 0, false, false, false, false, false⟩ =
      true := by decide

/-! ## CSC 430 — dismissal and suspension of administrators -/

/-- Source: DL 262/1986 [anexo] art. 430 n.º 1 (vigor 1900-01-01). Organ that may dismiss an administrator at any time: the one that
designates. For an administrator named in the statutes the paragraph names none. -/
def dismissingOrgan430 : Route → Option Route
  | .supervisoryCouncil => some .supervisoryCouncil
  | .generalMeeting => some .generalMeeting
  | .namedInStatutes => none

/-- Source: DL 262/1986 [anexo] art. 430 n.º 1 b) (vigor 1900-01-01). Where the general meeting dismisses, the supervisory council may
propose the dismissal. -/
def councilMayPropose430 (r : Route) : Bool := r = .generalMeeting

/-- CSC 441 n.º 1 a): the supervisory council dismisses, unless the statutes give that power to the general meeting. -/
def dismissingOrgan441 (statutesGiveToMeeting : Bool) : Route :=
  if statutesGiveToMeeting then .generalMeeting else .supervisoryCouncil

/-- "Qualquer administrador pode a todo o tempo ser destituído", but for one named in the statutes 430 n.º 1 a) and b) give no
competent organ; 441 n.º 1 a) does, and it agrees with 430 in the other cases. -/
theorem statutory_administrator_dismissal (g : Bool) :
    dismissingOrgan430 (route425 true g) = none ∧
    dismissingOrgan430 (route425 false g) = some (dismissingOrgan441 g) := by cases g <;> decide

/-- Source: DL 262/1986 [anexo] art. 430 n.º 2 (vigor 1900-01-01). Just cause (rule of CSC 403 n.º 4): serious breach of duties,
inability for the normal exercise of the functions, or another cause (the list is open). -/
def justCause430 (seriousBreach inability otherCause : Bool) : Bool := seriousBreach || inability || otherCause

/-- Source: DL 262/1986 [anexo] art. 430 n.º 2 (vigor 1900-01-01). Compensation on dismissal (rule of CSC 403 n.º 5): none with just
cause; otherwise the damage (as set in the contract or under general law), up to the pay presumably due until the end of
the period of election. -/
def compensation430 (justCause : Bool) (damage payUntilTermEnd : Nat) : Nat :=
  if justCause then 0 else min damage payUntilTermEnd

/-- Grounds of CSC 400 n.º 1 for suspension. -/
inductive SuspensionGround
  /-- a) health temporarily prevents the functions -/
  | health
  /-- b) personal circumstances for a time presumably of so many days, and who wants the suspension -/
  | personal (presumedDays : Nat) (askedByAdministrator companyInterestRequires : Bool)
  | other

def suspensionGroundOk : SuspensionGround → Bool
  | .health => true
  | .personal n asked interest => decide (60 < n) && (asked || interest)
  | .other => false

/-- Source: DL 262/1986 [anexo] art. 430 n.ºs 1 b) e 3 (vigor 1900-01-01). Suspension is decided by the supervisory council on the
grounds of CSC 400; where the general meeting dismisses, it may last at most two months. -/
def suspensionOk430 (r : Route) (decidedBySupervisoryCouncil : Bool) (g : SuspensionGround) (start last : Date) : Bool :=
  decidedBySupervisoryCouncil && suspensionGroundOk g && (r != .generalMeeting || decide (last ≤ addMonths start 2))

/-- Source: DL 262/1986 [anexo] art. 430 n.º 3 (vigor 1900-01-01). What the administrator keeps during the suspension (rule of CSC
400 n.º 2): as the contract says; failing that, only duties that do not presuppose actual exercise. -/
def keptDuringSuspension430 (contractRule : Option Bool) (isDuty presupposesExercise : Bool) : Bool :=
  contractRule.getD (isDuty && !presupposesExercise)

/-! ## CSC 437 — administrator and supervisory council -/

/-- Source: DL 262/1986 [anexo] art. 437 n.º 1 (vigor 2006-06-30). An administrator of the company, or of one in a relation of
control or group with it, may not be designated member of the supervisory council. -/
def councilDesignationOk437 (administrator administratorOfRelated : Bool) : Bool :=
  !administrator && !administratorOfRelated

/-- Source: DL 262/1986 [anexo] art. 437 n.º 2 (vigor 2006-06-30). The supervisory council may name one of its members to replace a
temporarily prevented administrator, for less than one year. -/
def substitutionOk437 (memberOfCouncil temporarilyPrevented : Bool) (start last : Date) : Bool :=
  memberOfCouncil && temporarilyPrevented && decide (last < addMonths start 12)

/-- Source: DL 262/1986 [anexo] art. 437 n.º 3 (vigor 2006-06-30). While replacing an administrator the member may not exercise
functions in the supervisory council. -/
def mayActInCouncil437 (start last t : Date) : Bool := !(decide (start ≤ t) && decide (t ≤ last))

/-! ## CSC 442 — management powers -/

/-- Source: DL 262/1986 [anexo] art. 442 n.º 1 (vigor 2006-06-30). The supervisory council has no management powers, but the law or
the contract may require its prior consent for certain categories of acts. -/
def consentNeeded442 (requiredByLaw requiredByContract : Bool) : Bool := requiredByLaw || requiredByContract

/-- Source: DL 262/1986 [anexo] art. 442 n.º 2 (vigor 2006-06-30). When consent is refused, the general meeting may give it by two
thirds of the votes cast, or by the higher majority (in milli-percent) and other requirements of the contract. -/
def meetingConsents442 (inFavour cast : Nat) (contractMajority : Option Nat) (otherRequirementsMet : Bool) : Bool :=
  decide (0 < cast ∧ 2 * cast ≤ 3 * inFavour) && contractMajority.all (fun r => decide (r * cast ≤ 100000 * inFavour)) &&
  otherRequirementsMet

/-- Source: DL 262/1986 [anexo] art. 442 n.ºs 1 e 2 (vigor 2006-06-30). Whether the executive board may carry out the act. -/
def mayAct442 (consentNeeded councilConsents meetingConsents : Bool) : Bool :=
  !consentNeeded || councilConsents || meetingConsents

inductive Notice | publication | letterOrEmail

/-- Source: DL 262/1986 [anexo] art. 442 n.º 3 (vigor 2006-06-30). Notice for that general meeting: the periods of CSC 377 n.º 4 (one
month from the last publication, 21 days from sending letters or e-mails) are both reduced to 15 days. -/
def noticeOk442 (_ : Notice) (publishedOrSent meeting : Day) : Bool := decide (publishedOrSent + 15 ≤ meeting)

/-! ## CSC 444 — committees of the supervisory council -/

/-- Source: DL 262/1986 [anexo] art. 444 n.º 2 (vigor 2006-06-30). A committee for financial matters is mandatory for issuers of
securities on a regulated market and for companies that meet the size criteria of CSC 413 n.º 2 a). -/
def financialCommitteeRequired444 (securitiesListed large : Bool) : Bool := securitiesListed || large

/-- Source: DL 262/1986 [anexo] art. 444 n.º 2 (vigor 2006-06-30). Letters of CSC 441 whose functions the committee exercises: f) to o)
(the list has no k). -/
def committeeFunctions444 : List Char := ['f', 'g', 'h', 'i', 'j', 'l', 'm', 'n', 'o']

/-- Source: DL 262/1986 [anexo] art. 444 n.ºs 2, 3, 5 e 6 (vigor 2006-06-30). Composition of the financial committee: members of the
council; none bound to a competing business (CSC 414-A n.º 1 f)); at least one independent member with the degree and
knowledge; most members independent if shares are on a regulated market. -/
def financialCommitteeOk444 (listedShares : Bool) (ms : List (Member × Candidate)) (allFromCouncil : Bool) : Bool :=
  allFromCouncil && ms.all (fun m => !m.2.grounds.contains .competitor) &&
  expertAndIndependenceOk true listedShares (ms.map (·.1))

/-- Source: DL 262/1986 [anexo] art. 444 n.º 1 (vigor 2006-06-30). Other committees, from among the members of the council, are
named when convenient (judgment). -/
def otherCommitteeDue444 (convenient : Bool) : Bool := convenient

/-- Source: DL 262/1986 [anexo] art. 444 n.º 4 (vigor 2006-06-30). The financial committee makes a report on its supervision every
year. -/
def reportsOk444 (firstYear lastYear : Nat) (reportYears : List Nat) : Bool :=
  (List.range (lastYear + 1 - firstYear)).all fun i => reportYears.contains (firstYear + i)

/-! ## CSC 445 — rules applied to the supervisory council by reference -/

inductive Dealing
  /-- loans or credit, payments on the member's account, guarantees of the member's obligations -/
  | loanPaymentOrGuarantee
  /-- advances of remuneration, and whether they exceed one month -/
  | advance (overOneMonth : Bool)
  | otherContract

inductive DealingStatus | forbidden | null | notAffected
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 445 n.º 1 (vigor 2006-06-30). Dealings between members of the supervisory council and the company
(or a related one), under the rule of CSC 397: loans, payments, guarantees and advances over one month are forbidden;
other contracts are null without prior authorization, voted without the interested person and with a favourable opinion of
the supervisory body, unless they belong to the company's own trade and give no special advantage. -/
def dealing445 (priorAuthorization interestedVoted favourableOpinion ownTrade specialAdvantage : Bool) : Dealing → DealingStatus
  | .loanPaymentOrGuarantee => .forbidden
  | .advance true => .forbidden
  | _ =>
    if (ownTrade && !specialAdvantage) || (priorAuthorization && !interestedVoted && favourableOpinion) then .notAffected
    else .null

/-- Source: DL 262/1986 [anexo] art. 445 n.º 2 a) (vigor 2006-06-30). The supervisory council meets at least once in each quarter. -/
def meetingsOk445 (year : Nat) (meetings : List Date) : Bool := everyQuarter year meetings

/-- Source: DL 262/1986 [anexo] art. 445 n.º 2 b) (vigor 2006-06-30). On day `today` the executive
board may itself convene the council: the 15 days after its chair received the board's request
have ended, and the chair did not convene it to meet within them. -/
def boardMayConvene445 (requestReceived convenedToMeetOn : Option Day) (today : Day) : Bool :=
  requestReceived.any fun r =>
    decide (actEnd r 15 < today) && !(convenedToMeetOn.any fun d => decide (d ≤ actEnd r 15))

/-- Request received on 2 March 2026 and nothing convened: not yet on the 17th, only from the
18th. -/
example : [3, 17, 18].map (fun d =>
    boardMayConvene445 (some (Date.toDays ⟨2026, 3, 2⟩)) none (Date.toDays ⟨2026, 3, d⟩)) =
    [false, false, true] := by decide +kernel

/-- Both ends pass from a Sunday or holiday, but not the judicial holidays: the request is not made
to a court. Source: DL 262/1986 [anexo] art. 445 n.º 2 c) (vigor 2006-06-30). A request to declare a
resolution of the council null may be made by any administrator or member of the council, within
one year of knowledge of the irregularity and not more than three years after the resolution
(periods of CSC 412 n.º 1). -/
def nullityRequestOk445 (administrator councilMember : Bool)
    (resolution knowledge request : Date) : Bool :=
  (administrator || councilMember) && decide (request ≤ passaFim (addMonths knowledge 12)) &&
  decide (request ≤ passaFim (addMonths resolution 36))

/-- Resolution of 8 March 2023: the three years end on a Sunday, so a request of the Monday is in
time and one of the Tuesday is not. -/
example :
    nullityRequestOk445 true false ⟨2023, 3, 8⟩ ⟨2026, 2, 2⟩ ⟨2026, 3, 9⟩ = true ∧
    nullityRequestOk445 true false ⟨2023, 3, 8⟩ ⟨2026, 2, 2⟩ ⟨2026, 3, 10⟩ = false := by
  decide +kernel

/-- Source: DL 262/1986 [anexo] art. 445 n.º 3 (vigor 2006-06-30). Minimum security, by deposit or insurance, for the liability of each
member (amounts of CSC 396 n.º 1): 250 000 euros for issuers of securities and large companies, 50 000 for the others. -/
def minimumSecurity445 (securitiesOrLarge : Bool) : Cents := if securitiesOrLarge then 25000000 else 5000000

/-- Source: DL 262/1986 [anexo] art. 445 n.º 3 (vigor 2006-06-30). No security is due (CSC 396 n.ºs 3 and 5, adapted) from an unpaid
member, or if waived by the electing meeting or the contract in a company that is neither an issuer nor large. -/
def securityDispensed445 (securitiesOrLarge waived remunerated : Bool) : Bool :=
  !remunerated || (waived && !securitiesOrLarge)

/-- Source: DL 262/1986 [anexo] art. 445 n.º 3 (vigor 2006-06-30). Whether the member's functions end for lack of security (CSC 396 n.º 4):
it must be given, at the minimum or the higher amount of the contract, within 30 days of designation. -/
def ceasesForLackOfSecurity445 (dispensed securitiesOrLarge : Bool) (contractAmount : Cents) (designated today : Day)
    (given : Option (Day × Cents)) : Bool :=
  let last := actEnd designated 30
  let required := max contractAmount (minimumSecurity445 securitiesOrLarge)
  !dispensed && decide (last < today) && !(given.any fun g => decide (g.1 ≤ last ∧ required ≤ g.2))

/-- Designation on 6 March 2026: day 30 is Easter Sunday, so security given on Monday, 6 April, is
in time and security given on the 7th is not. -/
example : [6, 7].map (fun d => ceasesForLackOfSecurity445 false false 0 (Date.toDays ⟨2026, 3, 6⟩)
    (Date.toDays ⟨2026, 4, 8⟩) (some (Date.toDays ⟨2026, 4, d⟩, 5000000))) = [false, true] := by
  decide +kernel

/-- Source: DL 262/1986 [anexo] art. 445 n.º 3 (vigor 2006-06-30). The security is kept until the end of the calendar year after the
one in which the functions ended (CSC 396 n.º 4). -/
def securityKeptUntil445 (functionsEnded : Date) : Date := ⟨functionsEnded.y + 1, 12, 31⟩

/-! ## CSC 446 — designation of the auditor -/

inductive Structure
  /-- CSC 413 n.º 1 a), with a sole auditor -/
  | soleAuditor
  /-- CSC 413 n.º 1 a), with a fiscal council that includes the auditor -/
  | councilWithAuditor
  /-- CSC 413 n.º 1 b), fiscal council and separate auditor -/
  | councilAndSeparateAuditor
  /-- CSC 278 n.º 1 b), audit committee and auditor -/
  | auditCommittee
  /-- CSC 278 n.º 1 c), executive board, supervisory council and auditor -/
  | supervisoryCouncil
  deriving DecidableEq

inductive Proposer | fiscalCouncil | auditCommittee | supervisoryCouncil | financialCommittee | other
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 446 n.º 1 (vigor 2006-06-30). Bodies that may propose the auditor to the general meeting, by
structure. Empty for the two structures outside the rule. -/
def proposers446 : Structure → List Proposer
  | .soleAuditor | .councilWithAuditor => []
  | .councilAndSeparateAuditor => [.fiscalCouncil]
  | .auditCommittee => [.auditCommittee]
  | .supervisoryCouncil => [.supervisoryCouncil, .financialCommittee]

/-- Source: DL 262/1986 [anexo] art. 446 n.ºs 1 e 2 (vigor 2006-06-30). Designation of the auditor (individual or firm) who examines
the accounts: by the general meeting, on the proposal of the competent body, for at most four years. -/
def auditorDesignationOk446 (s : Structure) (p : Proposer) (byGeneralMeeting : Bool) (m : Member) (months : Nat) : Bool :=
  (proposers446 s).contains p && byGeneralMeeting && isAuditor m && decide (months ≤ 48)

/-- Source: DL 262/1986 [anexo] art. 446 n.º 3 (vigor 2006-06-30). Letters of CSC 420 n.º 1 whose functions the auditor exercises. -/
def auditorFunctions446 : List Char := ['c', 'd', 'e', 'f']

/-! ## CSC 447 — publicity of holdings of members of the governing bodies -/

/-- Whose shares and bonds are in question, in relation to the member. -/
inductive Holder
  | member
  | spouse (judiciallySeparated : Bool)
  | descendant (minor : Bool)
  /-- c) a person in whose name they are held, acquired on account of the member, spouse or minor descendant -/
  | nominee (acquiredOnTheirAccount : Bool)
  /-- d) a company of which the member, spouse or minor descendant is a partner with unlimited liability, manager or
  officer, or in which they hold, alone or with the persons of a) to c), a share of capital or votes -/
  | company (unlimitedPartner managerOrOfficer : Bool) (held capital votesHeld votes : Nat)

/-- Source: DL 262/1986 [anexo] art. 447 n.ºs 1 e 2 (vigor 1997-01-05). Holders whose shares and bonds the member must communicate: the
member; the spouse not judicially separated; minor descendants; nominees; companies with unlimited liability, management
or office, or at least half of the capital or of the corresponding votes. -/
def covered447 : Holder → Bool
  | .member => true
  | .spouse separated => !separated
  | .descendant minor => minor
  | .nominee onAccount => onAccount
  | .company u m h c vh v => u || m || decide (0 < c ∧ c ≤ 2 * h) || decide (0 < v ∧ v ≤ 2 * vh)

inductive Issuer | sameCompany | relatedCompany | unrelated

inductive Item
  /-- holding at the date of designation or election -/
  | initialHolding
  /-- acquisition, encumbrance or transfer, for any cause -/
  | transaction
  /-- n.º 3: promise, option, repo or other contract with similar effects -/
  | equivalentContract

/-- Source: DL 262/1986 [anexo] art. 447 n.ºs 1, 2, 3 e 6 (vigor 1997-01-05). What must be communicated: the number of shares and bonds of
the company held; and every acquisition, encumbrance or transfer, or equivalent contract, over shares and bonds of the
company or of a related one, also on an exchange or subject to a term or suspensive condition. -/
def mustCommunicate447 (h : Holder) : Issuer → Item → Bool
  | .sameCompany, _ => covered447 h
  | .relatedCompany, .initialHolding => false
  | .relatedCompany, _ => covered447 h
  | .unrelated, _ => false

/-- Source: DL 262/1986 [anexo] art. 447 n.º 4 (vigor 1997-01-05). Last day to communicate: 30 days after the designation for the initial
holding; 30 days after the fact for the others, and always in time for the annex to the annual report. `annexClosed` is the
last day on which the fact can still enter the annex of the report for its year. -/
def deadline447 (annexClosed : Day) (dateOfFact : Day) : Item → Day
  | .initialHolding => actEnd dateOfFact 30
  | _ => min (actEnd dateOfFact 30) annexClosed

/-- Source: DL 262/1986 [anexo] art. 447 n.ºs 4 e 7 (vigor 1997-01-05). Valid communication: in writing, to the management and the
supervisory bodies, by the last day. -/
def communicationOk447 (annexClosed dateOfFact sent : Day) (i : Item) (inWriting toManagement toSupervision : Bool) : Bool :=
  inWriting && toManagement && toSupervision && decide (sent ≤ deadline447 annexClosed dateOfFact i)

structure AnnexEntry where
  listOfSharesAndBonds : Bool
  /-- for each fact of the year: amount, date and consideration stated -/
  facts : List (Bool × Bool × Bool)

/-- Source: DL 262/1986 [anexo] art. 447 n.º 5 (vigor 1997-01-05). The annex to the annual report has, for each member, the list of shares
and bonds covered and every fact of the year with its amount, date and consideration. -/
def annexOk447 (es : List AnnexEntry) : Bool :=
  es.all fun e => e.listOfSharesAndBonds && e.facts.all fun f => f.1 && f.2.1 && f.2.2

/-- Source: DL 262/1986 [anexo] art. 447 n.º 8 (vigor 1997-01-05). Culpable breach of n.ºs 1 and 2 is just cause for dismissal. -/
def justCause447 (breach culpable : Bool) : Bool := breach && culpable

/-! ## CSC 450 — judicial inquiry -/

/-- Source: DL 262/1986 [anexo] art. 450 n.ºs 1 e 3 (vigor 2006-06-30). Any shareholder may ask for an inquiry into abuse of information
(CSC 449 n.ºs 1 and 2) until six months after publication of the annual report whose annex shows the acquisition or
disposal. `disclosed = none`: no published report shows it yet. -/
def inquiryOpen450 (shareholder : Bool) (disclosed : Option Date) (today : Date) : Bool :=
  shareholder && disclosed.all fun p => inTimeInCourt (addMonths p 6) today

/-- Source: DL 262/1986 [anexo] art. 450 n.ºs 1 e 2 (vigor 2006-06-30). What the same proceedings may order: dismissal, if the case calls
for it, and compensation of those harmed, equal to the advantage obtained (CSC 449 n.º 1). -/
def outcome450 (abuseProved dismissalCalledFor : Bool) (advantage : Cents) : Bool × Cents :=
  (abuseProved && dismissalCalledFor, if abuseProved then advantage else 0)

/-- Source: DL 262/1986 [anexo] art. 450 n.º 4 (vigor 2006-06-30). For five years from the facts that justified the dismissal, the
person dismissed may not hold posts in the company or in one in a relation of control or group with it. -/
def banned450 (facts dismissed today : Date) (sameOrRelatedCompany : Bool) : Bool :=
  sameOrRelatedCompany && decide (dismissed ≤ today) && decide (today ≤ addMonths facts 60)

/-- FINDING (depends on the reading). If the dismissal comes after five years from the facts, the
ban never applies on any day: a gap only if the ban is meant to follow every dismissal. While the
transaction has not been disclosed in a report, an inquiry that leads to such a dismissal can still
be requested. -/
theorem late_dismissal_no_ban (facts dismissed : Date) (h : addMonths facts 60 < dismissed) :
    (∀ today related, banned450 facts dismissed today related = false) ∧
    (∀ today, inquiryOpen450 true none today = true) := by
  refine ⟨fun today r => ?_, fun _ => rfl⟩
  have h' : (addMonths facts 60).key < dismissed.key := h
  cases r <;> simp [banned450, le_iff]
  omega

/-! ## CSC 451 — examination of the accounts (fiscal council and audit committee) -/

/-- Source: DL 262/1986 [anexo] art. 451 n.º 1 (vigor 2017-08-02). The board presents the management report and the accounts to the
fiscal council and to the auditor no later than 30 days before the general meeting that is to consider them. -/
def presentedInTime451 (toFiscalCouncil toAuditor meeting : Day) : Bool :=
  decide (toFiscalCouncil + 30 ≤ meeting) && decide (toAuditor + 30 ≤ meeting)

inductive Certifier
  /-- the member of the fiscal council who is an auditor -/
  | auditorMemberOfCouncil
  /-- the company's auditor -/
  | auditor
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 451 n.º 2 (vigor 2017-08-02). Who examines the report and the accounts for the legal
certification. The structure with a supervisory council is outside this rule (CSC 453). -/
def certifier451 : Structure → Option Certifier
  | .councilWithAuditor => some .auditorMemberOfCouncil
  | .soleAuditor | .councilAndSeparateAuditor | .auditCommittee => some .auditor
  | .supervisoryCouncil => none

inductive Opinion | unqualified | qualified | adverse | disclaimer
  deriving DecidableEq

/-- The document of legal certification, n.º 3 a) to f). -/
structure Certification where
  /-- a) -/
  identifiesAccounts : Bool
  identifiesFramework : Bool
  /-- b) -/
  scopeAndStandards : Bool
  /-- c) opinion on the true and appropriate image; `none` if missing -/
  opinion : Option Opinion
  /-- c) conformity with legal requirements, "quando apropriado" -/
  legalConformity : Bool
  /-- d) emphases of matter, without qualifying the opinion -/
  emphases : Bool
  /-- e) consistency of the management report with the accounts, its legality, and material misstatements found -/
  reportConsistency : Bool
  reportLegality : Bool
  reportMisstatements : Bool
  /-- f) -/
  date : Bool
  signature : Bool

/-- Source: DL 262/1986 [anexo] art. 451 n.º 3 (vigor 2017-08-02). Mandatory contents. An auditor unable to express an opinion issues a
disclaimer; leaving the opinion out is not allowed. -/
def certificationComplete451 (conformityAppropriate hasMattersToEmphasize : Bool) (c : Certification) : Bool :=
  c.identifiesAccounts && c.identifiesFramework && c.scopeAndStandards && c.opinion.isSome &&
  (!conformityAppropriate || c.legalConformity) && (!hasMattersToEmphasize || c.emphases) &&
  c.reportConsistency && c.reportLegality && c.reportMisstatements && c.date && c.signature

inductive ExtraDuty
  /-- n.º 4: attest that the governance report has the elements of 245-A n.º 1 of the Código dos Valores Mobiliários -/
  | attestGovernanceElements
  /-- n.º 4: opinion on compliance with c), d), f), h), i) and m) of 245-A -/
  | opinionGovernanceItems
  /-- n.º 5: the opinion of n.º 3 e) covers the matters of the same letters -/
  | reportOpinionCoversGovernance
  /-- n.º 6: attest only that the non-financial statement, or the separate report, was presented -/
  | attestNonFinancialPresented
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 451 n.ºs 4 a 6 (vigor 2017-08-02). Additional duties of the auditor: for issuers of securities on a
regulated market (n.º 4), for issuers covered by 245-A of the Código dos Valores Mobiliários (n.º 5), and for companies obliged to
present a non-financial statement (n.º 6). -/
def extraDuties451 (securitiesListed coveredBy245A nonFinancialStatementDue : Bool) : List ExtraDuty :=
  (if securitiesListed then [.attestGovernanceElements, .opinionGovernanceItems] else []) ++
  (if coveredBy245A then [.reportOpinionCoversGovernance] else []) ++
  (if nonFinancialStatementDue then [.attestNonFinancialPresented] else [])

inductive ReportDocument | managementReport | nonFinancialStatement | consolidatedNonFinancialStatement | separateReport

/-- Source: DL 262/1986 [anexo] art. 451 n.º 7 (vigor 2017-08-02). The opinion of n.º 3 e) applies to the management report but not to the
non-financial statement, individual or consolidated, nor to the separate reports. -/
def opinionOnReportApplies451 : ReportDocument → Bool
  | .managementReport => true
  | _ => false

/-! ## CSC 452 — fiscal council and audit committee -/

/-- The position of the supervisory body on the auditor's document, and how it is expressed. -/
structure BodyOpinion where
  agrees : Bool
  agreementDeclaredExpressly : Bool
  reasonsForDisagreement : Bool

/-- Source: DL 262/1986 [anexo] art. 452 n.ºs 1 a 3 (vigor 2006-06-30). The body considers the management report, the accounts and the
legal certification (or the declaration that it is impossible). If it agrees with the auditor it says so expressly in its
opinion; if not, it gives its reasons in the report, and the auditor's declaration stands. -/
def opinionOk452 (consideredReport consideredAccounts consideredCertification : Bool) (o : BodyOpinion) : Bool :=
  consideredReport && consideredAccounts && consideredCertification &&
  (if o.agrees then o.agreementDeclaredExpressly else o.reasonsForDisagreement)

/-- Source: DL 262/1986 [anexo] art. 452 n.º 4 (vigor 2006-06-30). Last day to send the report and opinion to the board: 15 days after
receiving the documents, that is, the last of report and accounts (`accounts`) and certification. -/
def opinionDeadline452 (accounts certification : Day) : Day :=
  actEnd (max accounts certification) 15

/-- For the opinion to be certain 15 days before the general meeting, when the shareholders'
consultation begins (CSC 289 n.º 1 e)), accounts and certification must both have arrived 30 days
before. 451 n.º 1 ensures this for the accounts; neither 451 nor 452 sets a date for the
certification. -/
theorem certain_opinion_needs_30_days (accounts certification meeting : Day)
    (h : opinionDeadline452 accounts certification + 15 ≤ meeting) :
    accounts + 30 ≤ meeting ∧ certification + 30 ≤ meeting := by
  have := actEnd_ge (max accounts certification) 15
  unfold opinionDeadline452 Day at *
  omega

/-- The 30 days may not be enough. Documents received on 21 March 2026: day 15 is Easter Sunday, the
opinion may come on 6 April, and only 14 days are left before a meeting on 20 April. -/
example :
    Date.toDays ⟨2026, 3, 21⟩ + 30 = Date.toDays ⟨2026, 4, 20⟩ ∧
    opinionDeadline452 (Date.toDays ⟨2026, 3, 21⟩) (Date.toDays ⟨2026, 3, 21⟩) + 14 =
      Date.toDays ⟨2026, 4, 20⟩ := by decide +kernel

/-! ## CSC 453 — companies with a supervisory council -/

/-- Source: DL 262/1986 [anexo] art. 453 n.º 1 (vigor 2006-06-30). The executive board presents the management report and the accounts to
the auditor and to the supervisory council no later than 30 days before the general meeting. -/
def presentedInTime453 (toAuditor toSupervisoryCouncil meeting : Day) : Bool :=
  decide (toAuditor + 30 ≤ meeting) && decide (toSupervisoryCouncil + 30 ≤ meeting)

/-- Source: DL 262/1986 [anexo] art. 453 n.ºs 2 e 3 (vigor 2006-06-30). The auditor examines the report and the accounts and issues the
certification with the contents of CSC 451 n.º 3; the supervisory council states its agreement or its reasons and sends its
report and opinion within 15 days of receiving the documents (CSC 452 n.ºs 2 to 4). -/
def examinationOk453 (conformityAppropriate hasMattersToEmphasize : Bool) (c : Certification) (o : BodyOpinion)
    (accounts certification opinionSent : Day) : Bool :=
  certificationComplete451 conformityAppropriate hasMattersToEmphasize c &&
  (if o.agrees then o.agreementDeclaredExpressly else o.reasonsForDisagreement) &&
  decide (opinionSent ≤ opinionDeadline452 accounts certification)

/-! ## CSC 456 — capital increase decided by the management body -/

/-- The clause of the contract that authorizes increases. -/
structure Authorization where
  maximum : Option Cents
  months : Option Nat
  /-- rights of the new shares, if the clause mentions shares other than ordinary ones -/
  mentionsSpecialRights : Bool

/-- Source: DL 262/1986 [anexo] art. 456 n.º 2 a) e b) (vigor 2006-06-30). The clause must fix the maximum of the increase, and a period
of at most five years. -/
def authorizationOk456 (a : Authorization) : Bool := a.maximum.isSome && a.months.all fun m => decide (m ≤ 60)

/-- Source: DL 262/1986 [anexo] art. 456 n.º 2 b) (vigor 2006-06-30). Last day to use the power: the period fixed, or five years if none
is indicated. -/
def powerEnd456 (start : Date) (a : Authorization) : Date := addMonths start (a.months.getD 60)

structure Increase where
  amount : Cents
  /-- total of earlier increases under the same authorization -/
  alreadyUsed : Cents
  inCash : Bool
  ordinaryShares : Bool
  date : Date
  /-- favourable opinion of the fiscal council, audit committee or supervisory council -/
  favourableOpinion : Bool
  /-- the general meeting, to which the disagreement was submitted, approved -/
  approvedByMeeting : Bool

/-- Source: DL 262/1986 [anexo] art. 456 n.ºs 1 a 3 (vigor 2006-06-30). Increase decided by the management body, one or more times: only
for cash, within the maximum and the period; only ordinary shares unless the clause mentions other rights; after
submission to the supervisory body, and to the general meeting if the opinion is not favourable. -/
def increaseOk456 (start : Date) (a : Authorization) (i : Increase) : Bool :=
  authorizationOk456 a && i.inCash && (a.maximum.any fun m => decide (i.alreadyUsed + i.amount ≤ m)) &&
  decide (start ≤ i.date ∧ i.date ≤ powerEnd456 start a) && (i.ordinaryShares || a.mentionsSpecialRights) &&
  (i.favourableOpinion || i.approvedByMeeting)

/-- Source: DL 262/1986 [anexo] art. 456 n.º 4 (vigor 2006-06-30). The general meeting may renew the powers with the majority required to
amend the contract (input: CSC 386 n.ºs 3 and 4, or the contract). -/
def renewalOk456 (byGeneralMeeting amendmentMajorityReached : Bool) : Bool := byGeneralMeeting && amendmentMajorityReached

/-- Source: DL 262/1986 [anexo] art. 456 n.º 5 (vigor 2006-06-30). Date of internal effect (rule of CSC 88): the resolution, if the minutes
state the contributions made and that no others are required; otherwise the written declaration of a member of the
management to that effect (`none`: not yet effective). -/
def internalEffect456 (resolution : Date) (minutesStateContributions : Bool) (declaration : Option Date) : Option Date :=
  if minutesStateContributions then some resolution else declaration

/-! ## CSC 457 — incomplete subscription -/

/-- Source: DL 262/1986 [anexo] art. 457 n.º 1 (vigor 1986-11-29). Amount of the increase: the whole if fully subscribed; if not, the
subscriptions collected when the resolution itself so provides, otherwise `none` (resolution without effect). -/
def effectiveIncrease457 (resolved subscribed : Cents) (limitedToSubscriptions : Bool) : Option Cents :=
  if resolved ≤ subscribed then some resolved else if limitedToSubscriptions then some subscribed else none

/-- Source: DL 262/1986 [anexo] art. 457 n.º 2 (vigor 1986-11-29). The announcement of the increase must state the regime for incomplete
subscription; it is correct if it states the one in the resolution. -/
def announcementOk457 (statedLimitedToSubscriptions : Option Bool) (limitedToSubscriptions : Bool) : Bool :=
  statedLimitedToSubscriptions == some limitedToSubscriptions

/-- Source: DL 262/1986 [anexo] art. 457 n.º 3 (vigor 1986-11-29). When the resolution is without effect, the management must notify the
subscribers within 15 days of the close of the subscription and return at once all the sums received. -/
def dutiesMet457 (increase : Option Cents) (closed : Day) (notified : Option Day)
    (returnedAtOnce received : Cents) : Bool :=
  increase.isSome ||
    ((notified.any fun d => decide (d ≤ actEnd closed 15)) && returnedAtOnce == received)

/-! ## CSC 459 — notice and period for pre-emption -/

inductive NoticeForm | announcement | registeredLetter

/-- Source: DL 262/1986 [anexo] art. 459 n.ºs 1 e 2 (vigor 1900-01-01). Form of the notice of the period and conditions: an announcement,
or a registered letter instead if all shares are nominative; plus any communications the contract adds. -/
def noticeFormOk459 (allNominative contractAddsCommunications additionalMade : Bool) (f : NoticeForm) : Bool :=
  (match f with | .announcement => true | .registeredLetter => allNominative) && (!contractAddsCommunications || additionalMade)

/-- Source: DL 262/1986 [anexo] art. 459 n.º 3 (vigor 1900-01-01). First admissible last day of the period for pre-emption: 15 days from
publication of the announcement, or 21 days from dispatch of the letter. -/
def earliestEnd459 (publishedOrSent : Day) : NoticeForm → Day
  | .announcement => publishedOrSent + 15
  | .registeredLetter => publishedOrSent + 21

/-- Source: DL 262/1986 [anexo] art. 459 n.º 3 (vigor 1900-01-01). The period fixed is long enough. -/
def periodOk459 (publishedOrSent periodEnd : Day) (f : NoticeForm) : Bool :=
  decide (earliestEnd459 publishedOrSent f ≤ periodEnd)

end Law.Acts.DL_262_1986.P008
