import Law.Common
import Law.Majorias.Votes

/-!
# Lei 73/2019 (Casa do Douro reinstitutionalisation) — batch 007

## Articles formalized (text read from `data/dre.sqlite3`)
* [decreto] art. 3 — deadlines for the electoral regulation (60 days) and the electoral process (150 days), counted
  from entry into force (art. 9: 1 January 2020, defined locally with its own source line).
* [decreto] art. 4 n.ºs 2–3 — the new organs may never intervene in the debt-settlement process; until it ends they
  may claim no right over the assets existing up to 24 June 2016, save what the statutes provide.
* [anexo] art. 14 — composition of the conselho geral (51 municipal delegates, one per cooperative, one per
  association, plus one municipal seat if the total is even); association eligibility (≥ 1 000 members, constituted at
  least two years before the call of elections).
* [anexo] art. 17 — the competences of the conselho geral (as an enumeration used by art. 18) and the absolute-majority
  rule for approving the criteria of al. b).
* [anexo] art. 18 — election of the mesa (absolute majority of those present), 10-day notice, and the majority required
  per matter (n.º 4).
* [anexo] arts. 19, 20 — direção: three members, elected on a complete list by absolute majority of votes cast, two
  rounds; list validity (named offices, at least two substitutes).
* [anexo] art. 22 b), c) — deadlines for proposing plan/budget (15 November of the preceding year) and accounts
  (31 March).
* [anexo] art. 23 n.º 1 — direção decides by majority of votes.
* [anexo] art. 27 — second/third meetings after rejection of budget or accounts, reinforced rejection rule, dismissal,
  censure motion (≥ 25 % proposers, absolute majority of members in office), 10-day deadline to propose elections,
  new conselho geral ⇒ new direção.
* [anexo] art. 33 n.ºs 4–7 — protection of the seat building (IMI tax-enforcement exception), registration exemption,
  liability cap (passivo ≤ average of the non-extraordinary proceeds of the three previous years) and its sanction.
* [anexo] art. 34 n.º 1 — personnel expenses ≤ 50 % of revenue.

## Modelling choices
* Counts are `Nat`. `E` = members in office ("em exercício" / "em funções", treated as the same set), `p` = present,
  `f`/`a` = votes for/against. "Maioria dos membros presentes" is read as more than half of those present
  (`Votes.absPresent`); "maioria de votos" (art. 23) as plurality (`Votes.plurality`).
* "Maioria qualificada" (art. 18 n.º 4) is not defined anywhere in Lei 73/2019 (searched the DB text of the act): it is a
  parameter `QualifiedRule` (a fraction of members in office).
* Day windows ("entre o quinto e o oitavo dias seguintes") are offsets from the meeting that rejected the proposal.
  For the third meeting we keep the same origin; the text does not say whether the 15th–20th days run from the first or
  the second meeting (`thirdWindow_readings_differ`).
* Money is `Cents`; ratios are compared multiplicatively (no rounding).

## Findings
* `qualified_majority_undetermined`: depends on the reading. Art. 18 n.º 4 requires a «maioria
  qualificada dos membros em exercício» for loans (art. 17 e)) and the sale of real estate (art. 17
  f)), and no provision of the act fixes the fraction.
  - The law had to fix it: with 53 members in office and 34 votes in favour, a loan is approved with
    3/5 and refused with 2/3, and the law does not say which applies.
  - The fraction is left to the regimento, which the council itself draws up and approves («Elaborar
    e aprovar o seu regimento», art. 17 a)), or is the usual two thirds. No defect. No theorem
    encodes this reading.

## Notes (not findings)
* `notice_conflict`: art. 27 n.º 1's second meeting (5th–8th day, convened "imediatamente") can never respect the
  general 10-day notice of art. 18 n.º 2; resolved by specialty (art. 27 is the special rule).
* `art27_readings_differ`: in the 2nd/3rd meetings rejection needs a negative absolute majority of members in office
  (n.º 2), while n.º 3 speaks of "não aprovação". If "não aprovação" meant failing the ordinary majority of those present,
  a proposal could be neither rejected (n.º 2) nor approved; the natural reading is that n.º 2 makes non-rejection count
  as approval, which we adopt in `secondMeetingApproved`.
* Art. 14 n.º 2 guarantees an odd council (`council_odd`); the total is computed before the extra seat.

## Left out
Organisational rules: art. 4 n.º 1, art. 17 other than al. b)'s majority, art. 18 n.ºs 3, 5, art. 20
n.º 4, art. 22 other than b), c), art. 23 n.º 2, art. 33 n.ºs 1–3, art. 34 n.º 2. The second-round
mechanics of art. 20 n.º 1 (who runs in it) are not specified and are not modelled.
-/

namespace Law.Acts.Lei_73_2019.P007

open Law Law.Majorias.Votes

/-! ## Decreto art. 3 — deadlines -/

/-- Source: Lei 73/2019 [decreto] art. 9 (vigor 1900-01-01). The law enters into force on 1 January 2020. -/
def entryIntoForce : Date := ⟨2020, 1, 1⟩

/-- Source: Lei 73/2019 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Last day for the portaria approving the electoral
regulation: 60 days after entry into force. -/
def regulationDeadline : Date := entryIntoForce.addDays 60

/-- Source: Lei 73/2019 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The portaria was approved on time. -/
def regulationOnTime (approved : Date) : Prop := approved ≤ regulationDeadline

/-- Source: Lei 73/2019 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Every date of the electoral process set in the
portaria must fall within 150 days after entry into force. -/
def electoralProcessDeadline : Date := entryIntoForce.addDays 150

/-- Source: Lei 73/2019 [decreto] art. 3 n.º 2 (vigor 1900-01-01). All scheduled electoral dates are lawful. -/
def electoralDatesLawful (dates : List Date) : Prop := ∀ d ∈ dates, d ≤ electoralProcessDeadline

theorem art3_deadlines :
    regulationDeadline = ⟨2020, 3, 1⟩ ∧ electoralProcessDeadline = ⟨2020, 5, 30⟩ := by decide +kernel

/-! ## Decreto art. 4 — debt-settlement process -/

/-- Source: Lei 73/2019 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The reinstitutionalised organs may not intervene in
the settlement process "em qualquer circunstância". -/
def organsMayIntervene (_circumstance : String) : Bool := false

/-- Source: Lei 73/2019 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Cut-off date of the assets covered. -/
def assetCutoff : Date := ⟨2016, 6, 24⟩

/-- Source: Lei 73/2019 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Whether the new organs may claim a right over an
asset: barred while the process runs for assets existing up to 24 June 2016, unless the statutes provide for it. -/
def mayClaimAsset (processEnded : Bool) (assetExistedSince : Date) (providedInStatutes : Bool) : Bool :=
  processEnded || decide (assetCutoff < assetExistedSince) || providedInStatutes

/-! ## Anexo art. 14 — conselho geral -/

/-- Source: Lei 73/2019 [anexo] art. 14 n.º 1 a), n.º 2 (vigor 1900-01-01). Municipal delegates: 51, plus one when
51 + cooperatives + associations is even. -/
def municipalDelegates (coops assocs : Nat) : Nat :=
  if (51 + coops + assocs) % 2 = 0 then 52 else 51

/-- Source: Lei 73/2019 [anexo] art. 14 n.º 1 a)–c), n.º 2 (vigor 1900-01-01). Size of the conselho geral. -/
def councilSize (coops assocs : Nat) : Nat := municipalDelegates coops assocs + coops + assocs

theorem council_odd (c a : Nat) : councilSize c a % 2 = 1 := by
  unfold councilSize municipalDelegates; split <;> omega

/-- Source: Lei 73/2019 [anexo] art. 14 n.ºs 3–4 (vigor 1900-01-01). An agricultural association may designate a
delegate iff it proves ≥ 1 000 singular members of the Casa do Douro and was constituted at least two years before the
date the elections were called. -/
def associationEligible (members : Nat) (constituted convocation : Date) : Prop :=
  members ≥ 1000 ∧ (⟨constituted.y + 2, constituted.m, constituted.d⟩ : Date) ≤ convocation

instance (m : Nat) (c v : Date) : Decidable (associationEligible m c v) := by
  unfold associationEligible; infer_instance

/-! ## Anexo arts. 17–18 — competences and majorities -/

/-- Source: Lei 73/2019 [anexo] art. 17 a)–m) (vigor 1900-01-01). Competences of the conselho geral. -/
inductive Matter
  | a_regimento | b_representatives | c_plans | d_accounts | e_loans | f_realEstate | g_staffMap
  | h_information | i_opinion | j_salaries | k_fees | l_statuteAmendment | m_other
  deriving DecidableEq, Repr

/-- Source: Lei 73/2019 [anexo] art. 17 b) (vigor 1900-01-01). The criteria proposed by the direção for electing the
production representatives are approved by absolute majority of the council members in office. -/
def criteriaApproved (E f : Nat) : Prop := absEff E f

/-- Source: Lei 73/2019 [anexo] art. 18 n.º 1 (vigor 1900-01-01). The mesa is elected by absolute majority of those
present. -/
def mesaElected (p f : Nat) : Prop := absPresent p f

/-- Source: Lei 73/2019 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Meetings are convened at least 10 days ahead. -/
def noticeOk (convened meeting : Date) : Prop := convened.toDays + 10 ≤ meeting.toDays

/-- A qualified majority of members in office, `num/den` (undefined in the act; parameter). -/
structure QualifiedRule where
  num : Nat
  den : Nat

/-- Source: Lei 73/2019 [anexo] art. 18 n.º 4 (vigor 1900-01-01). Majority required, by matter: absolute majority of
members in office for 17 b), g); qualified majority of members in office for 17 e), f); majority of those present
otherwise. -/
def councilApproves (q : QualifiedRule) (m : Matter) (E p f : Nat) : Prop :=
  match m with
  | .b_representatives | .g_staffMap => absEff E f
  | .e_loans | .f_realEstate => q.den * f ≥ q.num * E
  | _ => absPresent p f

/-- The 17 b) criteria rule and the 18 n.º 4 rule for matter b) coincide. -/
theorem criteria_consistent (q : QualifiedRule) (E p f : Nat) :
    criteriaApproved E f ↔ councilApproves q .b_representatives E p f := Iff.rfl

/-- Absolute majority of members in office implies the ordinary rule whenever attendance is within membership. -/
theorem absEff_stricter (q : QualifiedRule) {E p f : Nat} (hp : p ≤ E)
    (h : councilApproves q .g_staffMap E p f) : absPresent p f := by
  simp only [councilApproves, absEff] at h; unfold absPresent; omega

/-- Finding that depends on the reading: the undefined "maioria qualificada" decides real cases: 34
of 53 pass at 3/5 but fail at 2/3. If the fraction is left to the regimento (art. 17 a)), or is the
usual two thirds, there is no defect. -/
theorem qualified_majority_undetermined :
    councilApproves ⟨3, 5⟩ .e_loans 53 53 34 ∧ ¬ councilApproves ⟨2, 3⟩ .e_loans 53 53 34 := by
  simp only [councilApproves]; omega

/-! ## Anexo arts. 19, 20, 23 — direção -/

/-- Source: Lei 73/2019 [anexo] art. 19 n.º 3, art. 20 n.º 1 (vigor 1900-01-01). A list is elected in a round iff it
gets the absolute majority of the votes cast. -/
def listElected (expressed votes : Nat) : Prop := 2 * votes > expressed

/-- Source: Lei 73/2019 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Majority system in two rounds: a second round is
needed iff no list reached the absolute majority in the first. -/
def secondRoundNeeded (expressed : Nat) (listVotes : List Nat) : Prop :=
  ∀ v ∈ listVotes, ¬ listElected expressed v

/-- At most one list can be elected: two lists' votes are disjoint parts of the votes cast. -/
theorem elected_unique {e v w : Nat} (h : v + w ≤ e) (hv : listElected e v) : ¬ listElected e w := by
  unfold listElected at *; omega

/-- A candidate list for the direção. -/
structure DirecaoList where
  presidente : Option String
  vogais : List String
  suplentes : List String

/-- Source: Lei 73/2019 [anexo] art. 19 n.º 1, art. 20 n.ºs 1–3 (vigor 1900-01-01). A complete list names the
president and two vogais by office, and at least two substitutes. -/
def listValid (l : DirecaoList) : Prop :=
  l.presidente.isSome ∧ l.vogais.length = 2 ∧ l.suplentes.length ≥ 2

/-- Source: Lei 73/2019 [anexo] art. 23 n.º 1 (vigor 1900-01-01). The direção decides collegially by majority of
votes. -/
def direcaoDecides (f a : Nat) : Prop := plurality f a

/-! ## Anexo art. 22 — deadlines of the direção -/

/-- Source: Lei 73/2019 [anexo] art. 22 b) (vigor 1900-01-01). The plans and budget for year `y` are proposed to the
conselho geral by 15 November of `y - 1`. -/
def budgetOnTime (y : Nat) (proposed : Date) : Prop := proposed ≤ ⟨y - 1, 11, 15⟩

/-- Source: Lei 73/2019 [anexo] art. 22 c) (vigor 1900-01-01). The report and accounts of year `y` are proposed by
31 March of `y + 1`. -/
def accountsOnTime (y : Nat) (proposed : Date) : Prop := proposed ≤ ⟨y + 1, 3, 31⟩

/-! ## Anexo art. 27 — rejection, dismissal, censure -/

/-- Source: Lei 73/2019 [anexo] art. 27 n.º 1 (vigor 1900-01-01). The second meeting falls between the 5th and 8th day
after the rejecting meeting. -/
def secondMeetingInWindow (rejected meeting : Date) : Prop :=
  rejected.toDays + 5 ≤ meeting.toDays ∧ meeting.toDays ≤ rejected.toDays + 8

/-- Source: Lei 73/2019 [anexo] art. 27 n.º 1 (vigor 1900-01-01). The optional third meeting falls between the 15th and
20th day after `origin` (the text leaves open whether this is the first or the second meeting). -/
def thirdMeetingInWindow (origin meeting : Date) : Prop :=
  origin.toDays + 15 ≤ meeting.toDays ∧ meeting.toDays ≤ origin.toDays + 20

/-- Source: Lei 73/2019 [anexo] art. 27 n.º 2 (vigor 1900-01-01). In the second and third meetings the proposal is
rejected only by the negative vote of the majority of members in office. -/
def secondMeetingRejected (E a : Nat) : Prop := absEff E a

/-- Source: Lei 73/2019 [anexo] art. 27 n.ºs 2–3 (vigor 1900-01-01). Reading adopted: in those meetings the proposal
stands unless rejected under n.º 2. -/
def secondMeetingApproved (E a : Nat) : Prop := ¬ secondMeetingRejected E a

/-- Source: Lei 73/2019 [anexo] art. 27 n.º 3 (vigor 1900-01-01). The direção is dismissed iff the proposal is not
approved in the last meeting held (second, or third if one is held). -/
def dismissedForRejection (E aLast : Nat) : Prop := ¬ secondMeetingApproved E aLast

/-- Source: Lei 73/2019 [anexo] art. 27 n.º 4 (vigor 1900-01-01). A censure motion is admissible if proposed by at
least 25 % of the council members, and dismisses the direção if voted in a session convened for it by absolute
majority of members in office. -/
def censureDismisses (members proposers E f : Nat) (dedicatedSession : Bool) : Prop :=
  4 * proposers ≥ members ∧ dedicatedSession = true ∧ absEff E f

/-- Source: Lei 73/2019 [anexo] art. 27 n.º 5 (vigor 1900-01-01). The mesa proposes elections to the Government member
within 10 days of the dismissal. -/
def electionProposalOnTime (dismissal proposal : Date) : Prop :=
  dismissal.toDays ≤ proposal.toDays ∧ proposal.toDays ≤ dismissal.toDays + 10

/-- Source: Lei 73/2019 [anexo] art. 27 n.º 6 (vigor 1900-01-01). New council elections force a new direção
election. -/
def newDirecaoRequired (newCouncilElection : Bool) : Bool := newCouncilElection

/-- Note: the second meeting can never be convened with the 10-day notice of art. 18 n.º 2 (specialty resolves it). -/
theorem notice_conflict (rejected convened meeting : Date) (hc : rejected.toDays ≤ convened.toDays) :
    ¬ (secondMeetingInWindow rejected meeting ∧ noticeOk convened meeting) := by
  unfold secondMeetingInWindow noticeOk; omega

/-- Note: the two readings of the third-meeting window do not overlap when the second meeting is on day 8. -/
theorem thirdWindow_readings_differ (first second meeting : Date)
    (h2 : second.toDays = first.toDays + 8) (hm : thirdMeetingInWindow second meeting) :
    ¬ thirdMeetingInWindow first meeting := by
  unfold thirdMeetingInWindow at *; omega

/-- Note: 51 in office, 30 present, 10 for, 15 against: not rejected under n.º 2, yet not approved by majority of
those present — the two readings of "não aprovação" (n.º 3) differ. -/
theorem art27_readings_differ :
    secondMeetingApproved 51 15 ∧ ¬ absPresent 30 10 := by
  unfold secondMeetingApproved secondMeetingRejected absEff absPresent; omega

/-! ## Anexo art. 33 — património -/

/-- Kinds of acts over the seat building. -/
inductive SeatAct
  | transfer | realRight | arresto | penhora | judicialMortgage | taxEnforcementIMI
  deriving DecidableEq, Repr

/-- Source: Lei 73/2019 [anexo] art. 33 n.º 4 (vigor 1900-01-01). The seat in Peso da Régua admits only seizure and
sale in tax enforcement for IMI debt. -/
def seatActAllowed : SeatAct → Bool
  | .taxEnforcementIMI => true
  | _ => false

/-- Source: Lei 73/2019 [anexo] art. 33 n.º 5 (vigor 1900-01-01). Stamp duty, fees and emoluments on registering the
seat under the statutes. -/
def seatRegistrationCharges (_normal : Cents) : Cents := 0

/-- Source: Lei 73/2019 [anexo] art. 33 n.º 6 (vigor 1900-01-01). Liabilities may not exceed the average of the
non-extraordinary proceeds of the three previous years. -/
def liabilitiesWithinCap (passivo p1 p2 p3 : Cents) : Prop := 3 * passivo ≤ p1 + p2 + p3

/-- Source: Lei 73/2019 [anexo] art. 33 n.º 7 (vigor 1900-01-01). Breach dismisses the direção and makes its members
personally and jointly liable. -/
def breachDismissesAndLiable (passivo p1 p2 p3 : Cents) : Prop := ¬ liabilitiesWithinCap passivo p1 p2 p3

/-! ## Anexo art. 34 — personnel expenses -/

/-- Source: Lei 73/2019 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Personnel expenses in a year ≤ 50 % of revenue. -/
def personnelWithinCap (personnel revenue : Cents) : Prop := 2 * personnel ≤ revenue

end Law.Acts.Lei_73_2019.P007
