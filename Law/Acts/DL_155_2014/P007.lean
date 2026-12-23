import Law.Common
import Law.Prazos.Counting

/-!
# DL 155/2014 — IFD (Instituição Financeira de Desenvolvimento): creation, supervision, statutes (bodies)

## Validity
DL 63/2020 [decreto] art. 14 revoked DL 155/2014, statutes included, from 2020-11-03 (40 working
days after the publication of 2020-09-07, art. 15 n.º 1). This module formalizes the text before the
revocation.

## Articles formalized
* DL 155/2014 [decreto] art. 2 (creation; 30-day deposit of the initial capital; start of activity subject to the
  Banco de Portugal special registration; procedure for amending the statutes).
* [decreto] art. 7 (supervision; annual accounts sent to the Assembleia da República and published within 30 days of
  approval; copy to the President of the AR within 5 working days; yearly evaluation of policies).
* [anexo] art. 8 (three-civil-year mandates, year of designation counted as complete; at most two reconductions;
  start and end of functions).
* [anexo] art. 9 (caução within 30 days of designation, unless dispensed; insurance; cost borne by the company).
* [anexo] art. 12 (convocation of the general meeting of the sole shareholder: registered letter, or e-mail with
  prior consent; at least 21 days).
* [anexo] art. 17 (board meetings: who convenes, monthly minimum, form of convocation, representation of at most
  two absentees, simple majority with casting vote).
* [anexo] art. 24 (advisory council: four-civil-year mandate, one re-election only).
* [anexo] art. 25 (advisory council: at least two meetings a year, 3 days' notice by letter, no quorum, simple
  majority with casting vote).

## Modelling choices and readings
* Days are `Date.toDays` numbers, as in `Law.Prazos.Counting`. Plain day periods ("30 dias") are counted with the
  civil-code rule `ccEnd` of that module; "dias úteis" (art. 7 n.º 5) with `addC C.biz`. The calendar is a parameter.
* The date of entry into force of the decree-law (art. 2 n.º 4) is not in this batch: it is a parameter.
* Judgment facts (whether a caução "seja, ou possa ser dispensada", whether BdP authorisation "seja necessária",
  whether the instrument has "força legal equivalente ou superior") are `Bool` inputs.
* Art. 8 n.º 2 "recondução, por um máximo de duas vezes": at most three consecutive mandates.
* Art. 17 n.º 5 "maioria simples dos administradores presentes ou representados, e dos que votem por correspondência":
  main reading = more votes for than against among those participants (`boardPasses`); the alternative reading
  (more than half of all participants, abstentions counting against) is `boardPassesAbsolute`;
  `board_majority_readings_differ` shows they differ when someone abstains. Note, not a finding.
* Art. 24 n.º 5 does not say, unlike art. 8 n.º 1, whether the year of designation counts as complete; this is the
  `designationYearCounts` input of `councilLastYear`.

## Findings
None.

## Notes (not findings)
* Art. 12 n.º 2 is elliptical: "devendo mediar, entre a expedição das cartas ou as mensagens de correio eletrónico,
  pelo menos, 21 dias" omits the second term; read as between dispatch and the meeting date.
* Art. 24 n.º 5 says "reeleitos" although n.º 3 has the members "designados" by the sole shareholder; read as
  re-designated.
* Art. 25 n.º 6 (no quorum) with n.º 7 (casting vote): a meeting attended only by the president decides alone
  (`council_president_alone_decides`). Intended consequence of the text, not a finding.
* Art. 17 n.º 4: since each administrator present may represent at most two absentees, the physically present
  administrators must be at least one third of those present or represented (`board_present_third`).
* Art. 8 n.º 1: counting the year of designation as complete means a designation on 31 December yields a mandate of
  at most 731 days, i.e. two years (`mandate_dec31_short`).

## Left out
* Art. 2 n.ºs 1–3, 5 (creation, legal regime, registration title) and art. 7 n.ºs 1–3 (supervision, control): no
  decidable condition beyond what is modelled. Art. 24 n.ºs 1–4, 6 and art. 25 n.ºs 1–2, 5, 8–9: competence and
  composition; included only as the `Bool` facts they feed.
-/

namespace Law.Acts.DL_155_2014.P007

open Law Law.Prazos

/-! ## Art. 2 -/

/-- Source: DL 155/2014 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Last day for depositing the initial share capital:
30 days from the entry into force (day number `vigor`), counted under the civil-code rule. -/
def capitalDepositDeadline (C : Cal) (vigor : Nat) : Nat := ccEnd C vigor 30

/-- Source: DL 155/2014 [decreto] art. 2 n.º 4 (vigor 1900-01-01). The deposit (day `dep`) is timely. -/
def capitalDepositTimely (C : Cal) (vigor dep : Nat) : Bool := dep ≤ capitalDepositDeadline C vigor

/-- Source: DL 155/2014 [decreto] art. 2 n.º 6 (vigor 1900-01-01). The IFD may start activity only once specially
registered with the Banco de Portugal (RGICSF art. 65 ff.). -/
def mayStartActivity (bdpSpecialRegistration : Bool) : Bool := bdpSpecialRegistration

/-- Facts of a proposed amendment of the statutes. -/
structure Amendment where
  gaDeliberated : Bool          -- proposal deliberated by the general meeting
  respectsPrinciples : Bool     -- respects the founding principles of the decree-law
  instrumentEqualOrHigher : Bool -- approved by an instrument of equal or higher legal force than the DL
  bdpAuthNeeded : Bool          -- prior BdP authorisation required under the RGICSF
  bdpAuthorised : Bool

/-- Source: DL 155/2014 [decreto] art. 2 n.º 7 (vigor 1900-01-01). An amendment of the statutes takes effect only
if deliberated by the general meeting respecting the founding principles, approved by an instrument of equal or higher
legal force than the decree-law, and authorised beforehand by the BdP when that is required. -/
def amendmentEffective (a : Amendment) : Bool :=
  a.gaDeliberated && a.respectsPrinciples && a.instrumentEqualOrHigher && (!a.bdpAuthNeeded || a.bdpAuthorised)

/-- A general-meeting deliberation alone never amends the statutes. -/
theorem amendment_needs_instrument (a : Amendment) (h : a.instrumentEqualOrHigher = false) :
    amendmentEffective a = false := by
  simp [amendmentEffective, h]

/-! ## Art. 7 -/

/-- Source: DL 155/2014 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Audited annual accounts must be publicly
disclosed within 30 days after their approval by the general meeting (day `appr`). -/
def accountsPublicationDeadline (C : Cal) (appr : Nat) : Nat := ccEnd C appr 30

/-- Source: DL 155/2014 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Copy of the approved accounts to the President
of the Assembleia da República: within the 5 working days following approval. -/
def parCopyDeadline (C : Cal) (appr : Nat) : Nat := addC C.biz appr 5

/-- Source: DL 155/2014 [decreto] art. 7 n.ºs 4–5 (vigor 1900-01-01). Both obligations met: copy sent to the PAR
(day `sent`) and accounts published (day `pub`) in time. -/
def accountsDutiesMet (C : Cal) (appr sent pub : Nat) : Bool :=
  sent ≤ parCopyDeadline C appr && pub ≤ accountsPublicationDeadline C appr

/-- Source: DL 155/2014 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Policies evaluated at least once in each year of
`years`, given the number of evaluations held in a year. -/
def policiesEvaluatedYearly (evaluations : Nat → Nat) (years : List Nat) : Bool :=
  years.all (fun y => 1 ≤ evaluations y)

/-- With weekends only, the PAR copy is always due before the 30-day publication deadline. -/
theorem par_copy_precedes_publication_weekdays (appr : Nat) :
    parCopyDeadline ⟨fun _ => false, fun _ => false, fun _ => false⟩ appr <
      accountsPublicationDeadline ⟨fun _ => false, fun _ => false, fun _ => false⟩ appr := by
  have hw : ∀ z, Cal.biz ⟨fun _ => false, fun _ => false, fun _ => false⟩ (z + 7) =
      Cal.biz ⟨fun _ => false, fun _ => false, fun _ => false⟩ z := by
    intro z; simp [Cal.biz, wd]; omega
  have hge := roll_ge (ccOpen ⟨fun _ => false, fun _ => false, fun _ => false⟩) (appr + ccEff 30)
  have key : ∀ r, r < 7 → addC (Cal.biz ⟨fun _ => false, fun _ => false, fun _ => false⟩) r 5 < r + 30 := by
    decide
  unfold parCopyDeadline accountsPublicationDeadline ccEnd
  have hk := key (appr % 7) (Nat.mod_lt _ (by decide))
  have hdec : appr = appr % 7 + 7 * (appr / 7) := (Nat.mod_add_div appr 7).symm
  -- shift the 5-working-day count by whole weeks
  have shiftN : ∀ q r, addC (Cal.biz ⟨fun _ => false, fun _ => false, fun _ => false⟩) (r + 7 * q) 5 =
      addC (Cal.biz ⟨fun _ => false, fun _ => false, fun _ => false⟩) r 5 + 7 * q := by
    intro q; induction q with
    | zero => intro r; simp
    | succ q ih =>
      intro r
      have := addC_shift _ 7 hw (r + 7 * q) 5
      rw [show r + 7 * (q + 1) = r + 7 * q + 7 by omega, this, ih]; omega
  have hsh := shiftN (appr / 7) (appr % 7)
  rw [← hdec] at hsh
  rw [hsh]
  simp only [ccEff] at hge ⊢
  simp at hge ⊢
  omega

/-! ## Art. 8 (statutes) -/

/-- Source: DL 155/2014 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Mandates last three civil years, the year of
designation counting as complete: last civil year of a mandate begun in year `y`. -/
def mandateLastYear (y : Nat) : Nat := y + 2

/-- Last day of the mandate of a member designated on `d`. -/
def mandateEnd (d : Date) : Date := ⟨mandateLastYear d.y, 12, 31⟩

/-- Source: DL 155/2014 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Reconduction allowed at most twice: the `k`-th
consecutive mandate (1-based) is permitted iff `k ≤ 3`, without prejudice to other legal limits. -/
def consecutiveMandateAllowed (otherLegalLimitOk : Bool) (k : Nat) : Bool :=
  otherLegalLimitOk && 1 ≤ k && k ≤ 3

/-- Source: DL 155/2014 [anexo] art. 8 n.ºs 3–4 (vigor 1900-01-01). In office: designated and acceptance (express or
tacit), until replaced, unless functions ceased earlier by resignation or removal. -/
def inOffice (designated accepted replaced resigned removed : Bool) : Bool :=
  designated && accepted && !replaced && !resigned && !removed

/-- The longest uninterrupted span of designated mandates is nine civil years. -/
theorem max_mandate_span (y k : Nat) (h : consecutiveMandateAllowed true k = true) :
    mandateLastYear (y + 3 * (k - 1)) ≤ y + 8 := by
  simp [consecutiveMandateAllowed] at h; unfold mandateLastYear; omega

/-- A designation on 31 December gives a "three-year" mandate of at most 731 days (two years). -/
theorem mandate_dec31_short (y : Nat) (hy : 1 ≤ y) :
    (mandateEnd ⟨y, 12, 31⟩).toDays - (Date.toDays ⟨y, 12, 31⟩) ≤ 731 := by
  simp only [mandateEnd, mandateLastYear, Date.toDays]
  simp
  omega

/-- After the mandate's end the member stays in office while not replaced (n.º 4). -/
theorem in_office_after_term : inOffice true true false false false = true := rfl

/-! ## Art. 9 (statutes) -/

/-- Source: DL 155/2014 [anexo] art. 9 n.º 1 (vigor 1900-01-01). A board member not dispensed from caução must
provide it (or equivalent insurance), for at least the legal minimum, within 30 days of designation (day `des`). -/
def cautionCompliant (C : Cal) (dispensed : Bool) (des provided amount legalMin : Nat) : Bool :=
  dispensed || (provided ≤ ccEnd C des 30 && legalMin ≤ amount)

/-- Source: DL 155/2014 [anexo] art. 9 n.ºs 2–4 (vigor 1900-01-01). Insurance coverage borne by the company, given
the coverage `cap` fixed by the audit committee: if caução is dispensed, the company insures up to `cap`; otherwise it
bears only the part above the legal minimum. -/
def companyBorneCoverage (dispensed : Bool) (coverage legalMin cap : Nat) : Nat :=
  let c := min coverage cap
  if dispensed then c else c - legalMin

/-- Without dispensation the company never pays for coverage up to the legal minimum. -/
theorem company_pays_nothing_below_min (coverage legalMin cap : Nat) (h : coverage ≤ legalMin) :
    companyBorneCoverage false coverage legalMin cap = 0 := by
  simp [companyBorneCoverage]; omega

/-! ## Art. 12 (statutes) -/

/-- Means of convening the sole shareholder. -/
inductive ConvMeans | registeredLetter | emailReadReceipt | other
  deriving DecidableEq, Repr

/-- Source: DL 155/2014 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Valid convocation of the general meeting: by
registered letter, or by e-mail with read receipt if the shareholder consented beforehand, with at least 21 days
between dispatch (day `sent`) and the meeting (day `meet`). -/
def gmConvocationValid (m : ConvMeans) (priorEmailConsent : Bool) (sent meet : Nat) : Bool :=
  (match m with
   | .registeredLetter => true
   | .emailReadReceipt => priorEmailConsent
   | .other => false) && sent + 21 ≤ meet

/-! ## Art. 17 (statutes) -/

/-- Source: DL 155/2014 [anexo] art. 17 n.ºs 1–2 (vigor 1900-01-01). A board meeting is validly called if convened
by the president or by two administrators, or held on a date fixed in advance by specific deliberation. -/
def boardMeetingCalled (byPresident : Bool) (adminsConvening : Nat) (preFixedDate : Bool) : Bool :=
  byPresident || 2 ≤ adminsConvening || preFixedDate

/-- Source: DL 155/2014 [anexo] art. 17 n.º 1 (vigor 1900-01-01). At least one meeting in each month. -/
def monthlyMinimumMet (meetingsInMonth : Nat) : Bool := 1 ≤ meetingsInMonth

/-- Source: DL 155/2014 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Convocation may be oral or by e-mail; written form
is required when a capital increase or a change of the registered office is on the agenda. -/
def boardConvocationFormOk (written : Bool) (capitalIncrease seatChange : Bool) : Bool :=
  written || !(capitalIncrease || seatChange)

/-- Source: DL 155/2014 [anexo] art. 17 n.º 4 (vigor 1900-01-01). Representation by another administrator, by letter
to the president, each representative holding at most two proxies. -/
def proxyValid (representativeIsAdmin letterToPresident : Bool) (proxiesHeld : Nat) : Bool :=
  representativeIsAdmin && letterToPresident && proxiesHeld ≤ 2

/-- Source: DL 155/2014 [anexo] art. 17 n.º 5 (vigor 1900-01-01). Simple majority of the participants (present,
represented, voting by correspondence), main reading: more votes for than against; on a tie the president's vote
decides (`presidentFor`). -/
def boardPasses (forV against : Nat) (presidentFor : Bool) : Bool :=
  if forV = against then presidentFor else against < forV

/-- Alternative reading of art. 17 n.º 5: more than half of all `participants` must vote for. -/
def boardPassesAbsolute (participants forV : Nat) (presidentFor : Bool) : Bool :=
  if 2 * forV = participants then presidentFor else participants < 2 * forV

theorem board_majority_readings_differ :
    boardPasses 2 1 false = true ∧ boardPassesAbsolute 5 2 false = false := by decide

/-- With at most two proxies each, the present administrators are at least a third of those present or represented. -/
theorem board_present_third (present represented : Nat) (h : represented ≤ 2 * present) :
    present + represented ≤ 3 * present := by omega

/-! ## Art. 24–25 (statutes) -/

/-- Source: DL 155/2014 [anexo] art. 24 n.º 5 (vigor 1900-01-01). Advisory-council mandate of four civil years;
last civil year of a mandate begun in year `y` (whether the designation year counts is open). -/
def councilLastYear (designationYearCounts : Bool) (y : Nat) : Nat :=
  if designationYearCounts then y + 3 else y + 4

/-- Source: DL 155/2014 [anexo] art. 24 n.º 5 (vigor 1900-01-01). Re-election only once: the `k`-th consecutive
mandate is permitted iff `k ≤ 2`. -/
def councilMandateAllowed (k : Nat) : Bool := 1 ≤ k && k ≤ 2

/-- The advisory council allows at most 8 consecutive designated years against 9 for the corporate bodies. -/
theorem council_vs_bodies_span (y k : Nat) (h : councilMandateAllowed k = true) :
    councilLastYear true (y + 4 * (k - 1)) < mandateLastYear (y + 3 * 2) := by
  simp [councilMandateAllowed] at h; simp [councilLastYear, mandateLastYear]; omega

/-- Source: DL 155/2014 [anexo] art. 25 n.º 3 (vigor 1900-01-01). At least two meetings a year. -/
def councilYearlyMinimumMet (meetingsInYear : Nat) : Bool := 2 ≤ meetingsInYear

/-- Source: DL 155/2014 [anexo] art. 25 n.ºs 4–5 (vigor 1900-01-01). Convocation signed by the president, sent by
letter to the members at least three days before the meeting, and posted at the registered office. -/
def councilConvocationValid (signedByPresident letter posted : Bool) (sent meet : Nat) : Bool :=
  signedByPresident && letter && posted && sent + 3 ≤ meet

/-- Source: DL 155/2014 [anexo] art. 25 n.ºs 6–7 (vigor 1900-01-01). No quorum; simple majority, one vote per member,
casting vote of the president. -/
def councilPasses (forV against : Nat) (presidentFor : Bool) : Bool :=
  if forV = against then presidentFor else against < forV

theorem council_president_alone_decides (b : Bool) :
    councilPasses (if b then 1 else 0) (if b then 0 else 1) b = b := by
  cases b <;> decide

end Law.Acts.DL_155_2014.P007
