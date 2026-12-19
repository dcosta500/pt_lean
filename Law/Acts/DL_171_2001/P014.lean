import Law.Common

/-!
# DL 171/2001, anexo (company statutes) — arts. 16, 17, 22, 23

Articles formalized:
* art. 16 — general meeting: registered-letter convocation while all shares are nominative (n.º 1);
  first-call quorum of more than two thirds of the share capital (n.º 2); alternative second date
  more than 15 days after the first (n.º 3).
* art. 17 — competences of the general meeting; the decidable part is n.º 2 d), multi-year plans
  covering at least five years.
* art. 22 — board meetings: who may convene (president or two directors), at least one meeting a
  month, written notice of at least five days with two exemptions.
* art. 23 — board quorum (majority of members present or represented), representation by another
  director limited to one meeting, postal vote.

Modelling choices and readings:
* Capital is measured in an abstract unit (cents or shares); "mais de dois terços" is the strict
  inequality `3 * present > 2 * capital`.
* "devendo entre as duas datas indicadas mediar mais de 15 dias" is read as a difference of
  day numbers `alt - first > 15`. A stricter reading (more than 15 clear days *between* the dates,
  excluding both ends) would need `> 16`; theorem `altDate_readings_differ` gives the exact case.
* "com a antecedência e nos termos previstos na lei" (art. 16 n.º 1) points to general company law,
  not read here; the notice period of the general meeting is therefore a parameter.
* Art. 22 n.º 2 ("pelo menos uma vez por mês") is encoded per calendar month: a month is compliant
  iff the board met at least once in it.
* Art. 23: a represented director counts towards the quorum ("presente ou representada"). The text
  does not say whether a director voting by correspondence (n.º 3) counts for the quorum; we take
  that as a `Bool` input (`postalCounts`) and show the readings differ (`postal_quorum_readings_differ`).
* Art. 23 n.º 2 sets no cap on the number of proxies one director may hold; consequently a single
  director physically present can make the board quorate (`single_director_quorum`). This is a
  design choice of the text, recorded as a note, not a finding.

Findings: none.

Left out: art. 17 n.º 1 and n.º 2 a)–c), e)–h) are a list of competences with no decidable condition
(encoded only as an enumeration); the form of telecopy letters.
-/

namespace Law.Acts.DL_171_2001.P014

open Law

/-! ## Art. 16 — general meeting -/

/-- Source: DL 171/2001 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Convocation by registered letter may replace publication only while all the company's shares are nominative. -/
def registeredLetterAllowed (allSharesNominative : Bool) : Bool := allSharesNominative

/-- Source: DL 171/2001 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Convocation is valid if published, or by registered letter while all shares are nominative; the legal notice period (general law) is an input. -/
def convocationValid (published registeredLetter allSharesNominative noticeAsInLaw : Bool) : Bool :=
  noticeAsInLaw && (published || (registeredLetter && registeredLetterAllowed allSharesNominative))

/-- Source: DL 171/2001 [anexo] art. 16 n.º 2 (vigor 1900-01-01). First-call quorum: shareholders present or represented hold more than two thirds of the share capital. -/
def firstCallQuorum (capitalPresent capitalTotal : Nat) : Bool :=
  3 * capitalPresent > 2 * capitalTotal

/-- Source: DL 171/2001 [anexo] art. 16 n.º 3 (vigor 1900-01-01). An alternative date fixed in the notice (for lack of quorum) must be more than 15 days after the first date. -/
def altDateValid (first alt : Date) : Bool :=
  alt.toDays > first.toDays + 15

/-- Stricter reading of art. 16 n.º 3: more than 15 clear days strictly between the two dates. -/
def altDateValidClearDays (first alt : Date) : Bool :=
  alt.toDays > first.toDays + 16

/-- Exactly two thirds of the capital is not enough. -/
theorem two_thirds_exact_fails (k : Nat) : firstCallQuorum (2 * k) (3 * k) = false := by
  simp [firstCallQuorum]; omega

/-- Quorum is monotone in the capital present. -/
theorem firstCallQuorum_mono (a b c : Nat) (h : a ≤ b) (hq : firstCallQuorum a c = true) :
    firstCallQuorum b c = true := by
  simp [firstCallQuorum] at *; omega

/-- Without nominative shares, a registered letter alone never validates the convocation. -/
theorem letter_needs_nominative (r n : Bool) :
    convocationValid false r false n = false := by
  cases r <;> cases n <;> rfl

/-- The two readings of "mediar mais de 15 dias" differ exactly when the gap is 16 days. -/
theorem altDate_readings_differ :
    altDateValid ⟨2024, 1, 1⟩ ⟨2024, 1, 17⟩ = true ∧
    altDateValidClearDays ⟨2024, 1, 1⟩ ⟨2024, 1, 17⟩ = false := by decide

theorem altDate_readings_agree_off16 (f a : Date) (h : a.toDays ≠ f.toDays + 16) :
    altDateValid f a = altDateValidClearDays f a := by
  simp [altDateValid, altDateValidClearDays]; omega

/-! ## Art. 17 — competences of the general meeting -/

/-- Source: DL 171/2001 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Special competences of the general meeting, a) to h). -/
inductive GMCompetence
  | boardReportAndAccounts      -- a)
  | allocationOfResults         -- b)
  | appraiseManagement          -- c)
  | multiyearPlans              -- d)
  | electOfficers               -- e)
  | issueBonds                  -- f)
  | capitalIncrease             -- g)
  | fixRemuneration             -- h)
  deriving DecidableEq, Repr

/-- Source: DL 171/2001 [anexo] art. 17 n.º 2 h) (vigor 1900-01-01). Only the fixing of remuneration may be delegated (to a remuneration committee). -/
def delegable : GMCompetence → Bool
  | .fixRemuneration => true
  | _ => false

/-- Source: DL 171/2001 [anexo] art. 17 n.º 2 d) (vigor 1900-01-01). Multi-year activity and financial plans approved by the meeting must cover at least five years. -/
def multiyearPlanHorizonOk (years : Nat) : Bool := years ≥ 5

/-- Source: DL 171/2001 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Shareholders may deliberate on any matter not in the exclusive competence of another organ. -/
def shareholdersMayDeliberate (exclusiveOfOtherOrgan : Bool) : Bool := !exclusiveOfOtherOrgan

/-! ## Art. 22 — board meetings -/

/-- Source: DL 171/2001 [anexo] art. 22 n.º 1 (vigor 1900-01-01). The board meets when convened by the president or by two directors. -/
def boardConvened (byPresident : Bool) (directorsConvening : Nat) : Bool :=
  byPresident || directorsConvening ≥ 2

/-- Source: DL 171/2001 [anexo] art. 22 n.º 2 (vigor 1900-01-01). The board must meet at least once every month. -/
def monthCompliant (meetingsInMonth : Nat) : Bool := meetingsInMonth ≥ 1

/-- Source: DL 171/2001 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Written notice at least five days ahead, waived if all directors are present or represented or the meeting has a fixed periodicity known to all. -/
def noticeOk (written : Bool) (daysAhead : Nat) (allPresentOrRepresented fixedPeriodicKnownToAll : Bool) : Bool :=
  allPresentOrRepresented || fixedPeriodicKnownToAll || (written && daysAhead ≥ 5)

theorem notice_waived_all_present (w : Bool) (d : Nat) (f : Bool) : noticeOk w d true f = true := by
  simp [noticeOk]

/-- Four days' written notice is insufficient unless an exemption applies. -/
theorem four_days_insufficient : noticeOk true 4 false false = false := by decide

/-! ## Art. 23 — board quorum, representation, postal vote -/

/-- Source: DL 171/2001 [anexo] art. 23 n.º 2 (vigor 1900-01-01). A proxy is valid if given to another director by letter to the president (telecopy allowed) and used for a single meeting. -/
def proxyValid (representativeIsDirector letterToPresident forThisMeetingOnly : Bool) : Bool :=
  representativeIsDirector && letterToPresident && forThisMeetingOnly

/-- Source: DL 171/2001 [anexo] art. 23 n.º 1 (vigor 1900-01-01). The board may deliberate only if a majority of its members is present or represented; whether postal voters (n.º 3) count is an input. -/
def boardQuorum (members present represented postal : Nat) (postalCounts : Bool) : Bool :=
  2 * (present + represented + (if postalCounts then postal else 0)) > members

/-- Postal voters decide the quorum question: the two readings of art. 23 differ. -/
theorem postal_quorum_readings_differ :
    boardQuorum 5 2 0 1 true = true ∧ boardQuorum 5 2 0 1 false = false := by decide

/-- With no cap on proxies, one present director holding the proxies of a bare majority suffices. -/
theorem single_director_quorum (n : Nat) :
    boardQuorum (2 * n + 1) 1 n 0 false = true := by
  simp [boardQuorum]; omega

/-- Exactly half of the members is never a quorum. -/
theorem half_not_quorum (k p r : Nat) (h : p + r = k) : boardQuorum (2 * k) p r 0 false = false := by
  simp [boardQuorum]; omega

end Law.Acts.DL_171_2001.P014
