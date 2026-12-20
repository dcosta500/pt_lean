import Law.Common

/-!
# DL 122/2023, batch 007: programme of support to the media of the Portuguese diaspora (arts. 4 to 20)

## Articles formalized
art. 4 (eligible diaspora media: five cumulative requirements, one-year local registration, minimum print run of
100 copies for periodicals only, exclusion of media owned in whole or in part by public entities), 6 (non-refundable
support capped at 80 % of the eligible budget), 8 (prior accreditation against the art. 4 criteria, five-year
validity, up to three applications per calendar year, bar for entities in the situation of art. 18), 9 (yearly
application window 1-28 February, projects in the application year or ending by 28 February of the next year,
submission channel by seat, mandatory documents d), e), f)), 11 (consular forwarding within 10 working days after the
end of the window, no consular opinion for entities seated in Portugal), 15 (jury proposal by 30 April, 10 working
days of prior hearing, approved list by 30 May, unfunded applications rejected), 16 (publicity duty; three-year bar
on new applications after a breach), 17 (delivery through a contract signed by the consular post, copy to DGACCP
within 30 days; declaration route for entities seated in Portugal), 19 (three-year bar after breach "ou até à
reposição total ou parcial", repayment within 90 working days of receipt of the notification), 20 (final report
within 60 days of the end of the action, consular opinion except for entities seated in Portugal, restitution when
the report is not approved for a reason imputable to the beneficiary).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; the 80 % of art. 6 is `80000` milli-percent and the comparison is kept exact.
* Judgment-based conditions ("conteúdos dirigidos às comunidades portuguesas", "fins partidários", "maioritariamente
  ... em língua portuguesa", "facto imputável") are `Bool` inputs.
* "há, pelo menos, um ano" (art. 4 n.º 1 b)) and the five years of art. 8 n.º 2 and the three years of arts. 16 and
  19 are counted by calendar anniversary (`Date` with the year shifted), compared by `Date.key`.
* Working days (arts. 11, 15, 19) are given as counts of working days elapsed: holidays are outside the DB text.
  Calendar-day periods (arts. 17 n.º 4, 20 n.º 2) use `Date.addDays`.
* Art. 19 n.º 1 is read as: the bar ends at whichever comes first, three years after the breach is verified, or any
  repayment (total or partial) of the support. See Findings.

## Findings
* `art19_token_repayment_lifts_bar`, `art16_bar_not_lifted_by_repayment`: depends on the reading.
  Art. 19 n.º 1 bars new applications «nos três anos seguintes à verificação do incumprimento ou até
  à reposição total ou parcial da verba atribuída».
  - «ou até» gives an alternative end, whichever comes first, and any amount is a partial repayment:
    one cent ends the bar at once, while the bar of art. 16 n.º 2 for the publicity breach («nos
    três anos seguintes à sua verificação») runs its three years;
  - the repayment is the one demanded in the case, total or partial (n.os 2 to 4: the «montantes
    indevidamente recebidos», within 90 working days), or «ou até» prolongs the bar until it is
    made: a token payment does not lift it. No defect; that only the bar of art. 19 ends with a
    repayment then follows from the two breaches being different.

## Notes (not findings)
* Art. 8 n.º 8 bars entities "nas condições previstas no artigo 18.º". Art. 18 (read in this session) now has only
  n.º 1 (excused late execution, extension to the end of the next quarter, n.º 2 revoked). Read literally, the bar
  hits entities whose project is overdue for reasons not imputable to them; it is encoded as a `Bool` input
  (`inArt18Situation`). The earlier text of art. 18 is not in the DB, so we cannot tell whether the reference was
  meant for the revoked n.º 2.
* Art. 19 n.os 2 and 3 repeat the same text, n.º 3 adding "solidária"; n.º 3 is the operative rule here.
* Art. 9 n.º 1 fixes the window at 1-28 February every year, so 29 February in leap years is outside it
  (`art9_feb29_outside_window`); harmless, the window is still 28 days.
* Art. 9 n.º 3 a) to c) are revoked; only d), e) (when applicable) and f) are required.
* Art. 15 n.º 1 / 4: 10 working days of hearing always take at least 14 calendar days; with a publication on
  30 April the 30 May date still leaves room, but that depends on holidays and is not proved.

## Left out
Art. 9 n.º 4 (digital-procedure guarantees), art. 16 n.os 3-4, art. 17 n.º 2 (contract content list), art. 20 n.os
4-7 (archive, access, report model, yearly list): no decidable condition.
-/

namespace Law.Acts.DL_122_2023.P007

open Law

/-- Calendar anniversary `k` years after `d` (same month and day). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-! ### Art. 4: eligible diaspora media -/

/-- Facts about a media outlet relevant to art. 4. -/
structure Outlet where
  /-- n.º 1 a): seat abroad (true) or in Portugal (false). -/
  seatAbroad : Bool
  /-- n.º 1 a): contents directed at the Portuguese communities (judgment). -/
  contentsForCommunities : Bool
  /-- n.º 1 b): date of registration with the competent local authorities of the seat country. -/
  registeredOn : Date
  /-- n.º 1 c): has party-political aims. -/
  partisan : Bool
  /-- n.º 1 d): contents exclusively or mainly in Portuguese (judgment). -/
  mainlyPortuguese : Bool
  /-- n.º 1 e): is a periodical publication. -/
  periodical : Bool
  /-- n.º 1 e): print run (copies). -/
  printRun : Nat
  /-- n.º 2: owned in whole or in part by national or foreign public entities. -/
  publiclyOwned : Bool
  deriving Repr

/-- Source: DL 122/2023 [decreto] art. 4 n.º 1 (vigor 2025-03-23). The five cumulative requirements a) to e) at date `t`. -/
def art4_requirements (o : Outlet) (t : Date) : Bool :=
  o.contentsForCommunities                              -- a) (seat abroad or in Portugal, either way)
  && decide (plusYears o.registeredOn 1 ≤ t)            -- b) registered for at least one year
  && !o.partisan                                        -- c)
  && o.mainlyPortuguese                                 -- d)
  && (!o.periodical || decide (100 ≤ o.printRun))       -- e) only for periodicals

/-- Source: DL 122/2023 [decreto] art. 4 n.º 2 (vigor 2025-03-23). Eligibility: n.º 1 and not publicly owned. -/
def art4_eligible (o : Outlet) (t : Date) : Bool :=
  art4_requirements o t && !o.publiclyOwned

/-- Any public stake, however small, excludes the outlet. -/
theorem art4_public_stake_excludes (o : Outlet) (t : Date) (h : o.publiclyOwned = true) :
    art4_eligible o t = false := by
  simp [art4_eligible, h]

/-- The print-run floor never bites on a non-periodical outlet. -/
theorem art4_printrun_only_periodicals (o : Outlet) (t : Date) (h : o.periodical = false) (n : Nat) :
    art4_eligible { o with printRun := n } t = art4_eligible o t := by
  simp [art4_eligible, art4_requirements, h]

/-! ### Art. 6: support ceiling -/

/-- Source: DL 122/2023 [decreto] art. 6 (vigor 2025-03-23). Ceiling: 80 % of the eligible budget (milli-percent). -/
def art6_capRate : Rate := 80000

/-- Source: DL 122/2023 [decreto] art. 6 (vigor 2025-03-23). Non-refundable support of `s` is allowed iff `0 ≤ s ≤ 80 %` of the eligible budget `e`. -/
def art6_supportAllowed (s e : Cents) : Bool :=
  decide (0 ≤ s) && decide (s * 100000 ≤ e * art6_capRate)

/-- The beneficiary always finances at least 20 % of the eligible budget itself. -/
theorem art6_cofinancing_at_least_20 (s e : Cents) (h : art6_supportAllowed s e = true) :
    (e - s) * 100000 ≥ e * 20000 := by
  simp [art6_supportAllowed, art6_capRate] at h
  unfold Cents at *
  omega

/-! ### Art. 8: accreditation and applications -/

/-- Source: DL 122/2023 [decreto] art. 8 n.º 2 (vigor 2025-03-23). Accreditation granted on `g` is valid on `t` for five years. -/
def art8_accreditationValid (g t : Date) : Bool :=
  decide (g ≤ t) && decide (t < plusYears g 5)

/-- Source: DL 122/2023 [decreto] art. 8 n.º 1 (vigor 2025-03-23). Accreditation requires the art. 4 criteria at the request date. -/
def art8_canBeAccredited (o : Outlet) (requestDate : Date) : Bool :=
  art4_eligible o requestDate

/-- Source: DL 122/2023 [decreto] art. 8 n.º 7 (vigor 2025-03-23). At most three applications per calendar year. -/
def art8_maxApplicationsPerYear : Nat := 3

/-- Source: DL 122/2023 [decreto] art. 8 n.os 6 to 8 (vigor 2025-03-23). May submit an application on `t`: valid accreditation, fewer than three already filed this calendar year, not in the situation of art. 18. -/
def art8_mayApply (accreditedOn : Option Date) (t : Date) (alreadyFiledThisYear : Nat)
    (inArt18Situation : Bool) : Bool :=
  (match accreditedOn with
   | some g => art8_accreditationValid g t
   | none => false)
  && decide (alreadyFiledThisYear < art8_maxApplicationsPerYear)
  && !inArt18Situation

/-- Without accreditation no application is possible. -/
theorem art8_no_accreditation_no_application (t : Date) (n : Nat) (b : Bool) :
    art8_mayApply none t n b = false := by
  simp [art8_mayApply]

/-! ### Art. 9: application window and channel -/

/-- Source: DL 122/2023 [decreto] art. 9 n.º 1 (vigor 2025-03-23). Applications are filed between 1 and 28 February. -/
def art9_inWindow (t : Date) : Bool :=
  t.m == 2 && decide (1 ≤ t.d) && decide (t.d ≤ 28)

/-- Source: DL 122/2023 [decreto] art. 9 n.º 1 (vigor 2025-03-23). Project covered by an application of year `y`: carried out in `y`, or concluded by 28 February of `y+1`. -/
def art9_projectCovered (y : Nat) (start finish : Date) : Bool :=
  (start.y == y && finish.y == y) || decide (finish ≤ ⟨y + 1, 2, 28⟩)

/-- Where a paper application is filed. -/
inductive Channel where
  | consularPost
  | dgaccp
  deriving DecidableEq, Repr

/-- Source: DL 122/2023 [decreto] art. 9 n.º 2 (vigor 2025-03-23). Paper filing: consular post for entities seated abroad, DGACCP otherwise. -/
def art9_paperChannel (seatAbroad : Bool) : Channel :=
  if seatAbroad then .consularPost else .dgaccp

/-- Source: DL 122/2023 [decreto] art. 9 n.º 3 (vigor 2025-03-23). Required documents (a)-c) revoked): d) report and accounts, e) tax/social-security certificates when applicable, f) programme with budget. -/
def art9_documentsComplete (reportAndAccounts : Bool) (certificatesApplicable certificates : Bool)
    (programmeWithBudget : Bool) : Bool :=
  reportAndAccounts && (!certificatesApplicable || certificates) && programmeWithBudget

/-- 29 February of a leap year is a valid date outside the window. -/
theorem art9_feb29_outside_window : Date.valid ⟨2028, 2, 29⟩ = true ∧ art9_inWindow ⟨2028, 2, 29⟩ = false := by
  decide

/-! ### Art. 11: consular forwarding -/

/-- Source: DL 122/2023 [decreto] art. 11 n.º 1 (vigor 2025-03-23). Consular forwarding to DGACCP within 10 working days after the end of the window. -/
def art11_forwardingDeadlineWorkingDays : Nat := 10

/-- Source: DL 122/2023 [decreto] art. 11 n.os 1 and 2 (vigor 2025-03-23). Forwarding is on time when `wd` working days after the window end are ≤ 10; a consular opinion is required only for entities seated abroad. -/
def art11_forwardingOk (seatAbroad : Bool) (wd : Nat) (hasOpinion : Bool) : Bool :=
  if seatAbroad then decide (wd ≤ art11_forwardingDeadlineWorkingDays) && hasOpinion else true

/-! ### Art. 15: decision -/

/-- Source: DL 122/2023 [decreto] art. 15 n.º 1 (vigor 2025-03-23). Jury proposal by 30 April of year `y`. -/
def art15_proposalDeadline (y : Nat) : Date := ⟨y, 4, 30⟩

/-- Source: DL 122/2023 [decreto] art. 15 n.º 2 (vigor 2025-03-23). Prior hearing: 10 working days from publication. -/
def art15_hearingWorkingDays : Nat := 10

/-- Source: DL 122/2023 [decreto] art. 15 n.º 4 (vigor 2025-03-23). Approved list published by 30 May of year `y`. -/
def art15_listDeadline (y : Nat) : Date := ⟨y, 5, 30⟩

/-- Outcome of an application. -/
inductive Outcome where
  | approved
  | rejected
  deriving DecidableEq, Repr

/-- Source: DL 122/2023 [decreto] art. 15 n.º 5 (vigor 2025-03-23). An application given no funding is rejected (and notified under CPA arts. 110 ff.). -/
def art15_outcome (fundingAwarded : Cents) : Outcome :=
  if fundingAwarded > 0 then .approved else .rejected

/-- Source: DL 122/2023 [decreto] art. 15 n.os 1 and 4 (vigor 2025-03-23). Timeline respected. -/
def art15_timelineOk (y : Nat) (proposalOn listOn : Date) : Bool :=
  decide (proposalOn ≤ art15_proposalDeadline y) && decide (listOn ≤ art15_listDeadline y)

/-! ### Art. 16: publicity duty -/

/-- Source: DL 122/2023 [decreto] art. 16 n.º 2 (vigor 2025-03-23). After a publicity breach verified on `v`, new applications are barred during the three following years. -/
def art16_barred (v t : Date) : Bool :=
  decide (v ≤ t) && decide (t < plusYears v 3)

/-! ### Art. 17: delivery -/

/-- How the support is delivered. -/
inductive DeliveryRoute where
  | consularContract
  | commitmentDeclaration
  deriving DecidableEq, Repr

/-- Source: DL 122/2023 [decreto] art. 17 n.os 1 and 5 (vigor 2025-03-23). Contract through the consular post; entities seated in Portugal sign a commitment declaration and receipt. -/
def art17_route (seatAbroad : Bool) : DeliveryRoute :=
  if seatAbroad then .consularContract else .commitmentDeclaration

/-- Source: DL 122/2023 [decreto] art. 17 n.º 4 (vigor 2025-03-23). One of the three copies reaches DGACCP within 30 days of signature. -/
def art17_copySentOnTime (signedOn sentOn : Date) : Bool :=
  decide (sentOn ≤ signedOn.addDays 30)

/-! ### Art. 19: breach -/

/-- Source: DL 122/2023 [decreto] art. 19 n.º 1 (vigor 2025-03-23). After a breach verified on `v`, barred on `t` during the three following years, unless any amount (total or partial) has been repaid by `t` (adopted reading: whichever first). -/
def art19_barred (v t : Date) (repaidByT : Cents) : Bool :=
  decide (v ≤ t) && decide (t < plusYears v 3) && decide (repaidByT ≤ 0)

/-- Source: DL 122/2023 [decreto] art. 19 n.º 4 (vigor 2025-03-23). Repayment due within 90 working days of receipt of the notification. -/
def art19_repaymentWorkingDays : Nat := 90

/-- Source: DL 122/2023 [decreto] art. 19 n.º 4 (vigor 2025-03-23). Repayment on time when made `wd` working days after receipt, `wd ≤ 90`. -/
def art19_repaymentOnTime (wd : Nat) : Bool := decide (wd ≤ art19_repaymentWorkingDays)

/-- Source: DL 122/2023 [decreto] art. 19 n.os 2 and 3 (vigor 2025-03-23). Debt of the beneficiaries jointly and severally liable: each may be asked for the whole amount unduly received. -/
def art19_claimableFromEach (unduly : Cents) : Cents := unduly

/-- Finding that depends on the reading: if any amount is a «reposição […] parcial» and the first
end counts, one cent repaid lifts the art. 19 bar at any date. No defect if the repayment is the one
demanded in the case. -/
theorem art19_token_repayment_lifts_bar (v t : Date) :
    art19_barred v t 1 = false := by
  simp [art19_barred]

/-- The art. 16 bar runs the full three years whatever is repaid: one year after the verification it
still applies, while the art. 19 bar, under the reading of `art19_barred`, is already gone after one
cent. -/
theorem art16_bar_not_lifted_by_repayment (y m d : Nat) :
    art16_barred ⟨y, m, d⟩ ⟨y + 1, m, d⟩ = true ∧ art19_barred ⟨y, m, d⟩ ⟨y + 1, m, d⟩ 1 = false := by
  constructor
  · have h1 : (⟨y, m, d⟩ : Date) ≤ ⟨y + 1, m, d⟩ := by
      show Date.key _ ≤ Date.key _
      unfold Date.key; dsimp only; omega
    have h2 : (⟨y + 1, m, d⟩ : Date) < plusYears ⟨y, m, d⟩ 3 := by
      show Date.key _ < Date.key _
      unfold Date.key plusYears; dsimp only; omega
    unfold art16_barred
    simp only [decide_eq_true h1, decide_eq_true h2, Bool.and_self]
  · simp [art19_barred]

/-! ### Art. 20: final report -/

/-- Source: DL 122/2023 [decreto] art. 20 n.º 2 (vigor 2025-03-23). Final report sent within 60 days of the end of the action; consular opinion required except for entities seated in Portugal. -/
def art20_finalReportOk (seatAbroad : Bool) (endedOn sentOn : Date) (hasConsularOpinion : Bool) : Bool :=
  decide (sentOn ≤ endedOn.addDays 60) && (!seatAbroad || hasConsularOpinion)

/-- Source: DL 122/2023 [decreto] art. 20 n.º 3 (vigor 2025-03-23). Amount to restore: the whole support when the report is not approved for a reason imputable to the beneficiary. -/
def art20_restitution (support : Cents) (reportApproved imputable : Bool) : Cents :=
  if !reportApproved && imputable then support else 0

/-- Restitution under art. 20 n.º 3 is all or nothing. -/
theorem art20_all_or_nothing (s : Cents) (a i : Bool) :
    art20_restitution s a i = s ∨ art20_restitution s a i = 0 := by
  unfold art20_restitution; split <;> simp

end Law.Acts.DL_122_2023.P007
