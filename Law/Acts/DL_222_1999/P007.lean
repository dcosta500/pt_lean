import Law.Common

/-!
# DL 222/1999 (Sistema de Indemnização aos Investidores) — batch 007: arts. 5, 8, 9, 10, 11, 12, 15, 17, 22

Formalized (all nine articles; nothing is triaged):
* art. 5: when an EU-seated firm may join the Sistema as a top-up (n.º 1), and the run-off coverage after its exclusion
  (n.º 5: funds until financial settlement, instruments at most three months).
* art. 8: which claims are covered (a)–c)), the spent 1999 host-country cap of a), and the c) top-up "na parte que
  exceda a cobertura prevista no sistema do país de origem".
* art. 9: the eleven exclusions of n.º 1 (incl. the 2 % shareholding test, the four-year look-back of f), the offshore
  exception of d), the three-month presumption of j)), the suspensions of n.º 2/3 and the reversal of n.º 4.
* art. 10: the 25 000 € cap, aggregation per investor and per participant, equal split of collective operations,
  aggregation of unincorporated groups as one investor.
* art. 11: the three triggers, the 21-day verification period, the three-month payment deadline and its extension.
* art. 12: subrogation up to the indemnities paid, the four-year look-back of the clawback actions.
* art. 15: the board (three members, president's casting vote, two signatures, three-year terms).
* art. 17: the revenues and the rule that fines of c)–e) revert to the Sistema even while challenged in court.
* art. 22: the 31 March deadline for the report and accounts of the previous year.

Modelling choices and readings:
* Money in cents, shareholdings in milli-percent (`Law.Common`). Month periods use a local `addMonths`/`subMonths`
  with the day clamped to the end of the month (the statute does not say how to count months).
* Judgments the statute leaves open ("dúvidas fundadas", "abusivamente", "estatuto semelhante", the causal link of
  f) and i), "casos excepcionais") are `Bool` inputs.
* art. 8 a): the 1999 limit is applied when the reference date (the trigger date, an input) is on or before
  1999-12-31; the clause is spent today (`art8a_cap_spent`) and is kept only for completeness.
* art. 8 c) + art. 10: the Portuguese top-up is the art. 10 indemnity minus what the home system pays, floored at 0.
* art. 9 n.º 1 j): "garantias de rendibilidade, bem como de garantias de reembolso … que tenham sido abusivamente
  acordadas" may exclude every return guarantee (`J.broad`) or only abusive ones (`J.narrow`); both are encoded and
  `art9j_readings_differ` gives the case. The presumption is read as rebuttable (an input).
* art. 9 n.º 1 f): "tenham exercido … nos quatro anos anteriores" is read as: the last day the role was held is on or
  after the reference date minus 48 months; the reference date is the trigger or the Banco de Portugal measure (input).
* art. 10 n.º 3 d): the equal split is floored to the cent (the statute does not say how to round).
* art. 11 n.º 1 a): the 21-day period is encoded as a separate timeliness check; the trigger itself requires that the
  verification was made. n.º 4: "prorrogado até seis meses" may mean a total of six months (`Ext.total`) or an extension
  of up to six more (`Ext.additional`); `art11_extension_readings_differ`.
* art. 15 n.º 4: a proposal passes with more votes for than against, or on a tie if the president voted for it.

Notes (not findings):
* art. 9 n.º 1 g) refers to "investidores referidos na alínea anterior", i.e. f) only: relatives of a *current* insider
  of e) who did not cause the difficulties are not excluded (`art9g_relative_of_current_insider_covered`). This follows
  the literal text; it reads as a policy choice and is not reported as a finding.
* art. 10 n.º 3 b) still mentions conversion "em escudos ou euros"; art. 17 n.º 1 d) cites the "Código do Mercado de
  Valores Mobiliários" (the old code): drafting leftovers.
* art. 15 n.º 6 conditions renewal on staying in the CMVM / Banco de Portugal boards "respectivamente"; the vogal named
  by the Minister has no such condition.
* art. 10 aggregation (n.º 3 c)) matters: without it the cap would be per account (`art10_cap_subadditive`);
  an unincorporated group gets one cap where co-investors get one each (`art10_group_vs_coinvestors`).

Findings: none.

Left out: art. 5 n.º 2–4 and art. 11 n.º 2, 6 (subjection to the rules, CMVM regulation, agreements with the home
system, informing investors), art. 10 n.º 4 (use of an independent valuer), art. 12 n.º 3 (destination of recovered
values), art. 15 n.º 2, 3, 7 (who appoints, investment plan): no decidable condition.
-/

namespace Law.Acts.DL_222_1999.P007

open Law

/-! ## Month arithmetic (local, day clamped) -/

def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  let y := i / 12
  let m := i % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def subMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) - k
  let y := i / 12
  let m := i % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 5 -/

/-- Source: DL 222/1999 [corpo] art. 5 n.º 1 (vigor 1900-01-01). An EU-seated investment firm or credit institution
may join as a top-up for claims from its Portuguese branches if the home level or scope of cover is lower. -/
def art5_mayParticipate (euSeated authorisedForInvestment : Bool) (homeLevelOrScopeLower : Bool) : Bool :=
  euSeated && authorisedForInvestment && homeLevelOrScopeLower

inductive ClaimKind | funds | instruments
  deriving DecidableEq, Repr

/-- Source: DL 222/1999 [corpo] art. 5 n.º 5 (vigor 1900-01-01). After exclusion, claims from operations made before
the exclusion stay covered until financial settlement (funds) or at most three months (financial instruments). -/
def art5_stillCovered (k : ClaimKind) (opDate exclusion settlement now : Date) : Bool :=
  decide (opDate < exclusion) &&
  match k with
  | .funds => decide (now ≤ settlement)
  | .instruments => decide (now ≤ addMonths exclusion 3)

theorem art5_post_exclusion_ops_uncovered (k : ClaimKind) (op ex s n : Date) (h : ex ≤ op) :
    art5_stillCovered k op ex s n = false := by
  have h' : ex.key ≤ op.key := h
  have : ¬ op < ex := by
    show ¬ op.key < ex.key; omega
  simp [art5_stillCovered, this]

/-! ## Art. 10 -/

/-- Source: DL 222/1999 [corpo] art. 10 n.º 1 (vigor 2009-07-21). Cap per investor: 25 000 €. -/
def art10_cap : Cents := 2500000

/-- Source: DL 222/1999 [corpo] art. 10 n.º 3 d) (vigor 2009-07-21). Equal split of a collective operation among `n`
investors, absent a contrary provision (floored to the cent). -/
def art10_collectiveShare (total : Cents) (n : Nat) (contraryShare : Option Cents) : Cents :=
  match contraryShare with
  | some s => s
  | none => if n = 0 then 0 else total / (n : Int)

/-- Source: DL 222/1999 [corpo] art. 10 n.º 1, n.º 3 c), e) (vigor 2009-07-21). Indemnity: all claims of one investor
on the same participant (all accounts, currencies converted at the trigger date, incl. collective shares) are summed
and reimbursed up to 25 000 €. -/
def art10_indemnity (claims : List Cents) : Cents :=
  let s := claims.foldl (· + ·) 0
  if s ≤ 0 then 0 else min s art10_cap

theorem art10_le_cap (cs : List Cents) : art10_indemnity cs ≤ art10_cap := by
  unfold art10_indemnity art10_cap; dsimp only; split
  · decide
  · exact Int.min_le_right _ _

/-- Without the aggregation of n.º 3 c), splitting a claim over two accounts would raise the cover. -/
theorem art10_cap_subadditive :
    art10_indemnity [2000000, 2000000] < art10_indemnity [2000000] + art10_indemnity [2000000] := by decide

/-- Source: DL 222/1999 [corpo] art. 10 n.º 3 f) (vigor 2009-07-21). Members of an unincorporated partnership or
association are aggregated as a single investor: one cap for the group. -/
def art10_groupIndemnity (total : Cents) : Cents := art10_indemnity [total]

/-- n.º 3 d)/e) vs f): two co-investors with 50 000 € get 25 000 € each; two members of an unincorporated group get
25 000 € together. -/
theorem art10_group_vs_coinvestors :
    2 * art10_indemnity [art10_collectiveShare 5000000 2 none] = 5000000 ∧
    art10_groupIndemnity 5000000 = 2500000 := by decide

/-! ## Art. 8 -/

inductive Covered
  | ptSeatInPtOrEU      -- a)
  | thirdCountryBranch  -- b) art. 4 n.º 2 branches, operations in Portugal
  | euVoluntaryBranch   -- c)
  deriving DecidableEq, Repr

/-- Source: DL 222/1999 [corpo] art. 8 a) (vigor 1900-01-01). Until 1999-12-31 the cover of operations by EU branches
of Portuguese participants may not exceed the host system's cover when that is lower. -/
def art8a_cap (refDate : Date) (byBranchInOtherEU : Bool) (hostCap : Cents) : Cents :=
  if byBranchInOtherEU && decide (refDate ≤ ⟨1999, 12, 31⟩) && decide (hostCap < art10_cap) then hostCap
  else art10_cap

theorem art8a_cap_spent (b : Bool) (h : Cents) : art8a_cap snapshot b h = art10_cap := by
  have : ¬ (snapshot ≤ (⟨1999, 12, 31⟩ : Date)) := by decide
  simp [art8a_cap, this]

/-- Source: DL 222/1999 [corpo] art. 8 (vigor 1900-01-01). Scope: a) participant seated in Portugal, operation in
Portugal or another EU state; b) third-country branch (art. 4 n.º 2) operating in Portugal; c) voluntary EU branch
operating in Portugal. -/
def art8_inScope : Covered → (opInPortugal opInOtherEU : Bool) → Bool
  | .ptSeatInPtOrEU, p, e => p || e
  | .thirdCountryBranch, p, _ => p
  | .euVoluntaryBranch, p, _ => p

/-- Source: DL 222/1999 [corpo] art. 8 c) (vigor 1900-01-01). Top-up: only the part exceeding the home system's cover
(the art. 10 indemnity less the home cover, floored at 0). -/
def art8c_topUp (claims : List Cents) (homeCover : Cents) : Cents :=
  max 0 (art10_indemnity claims - homeCover)

theorem art8c_total (cs : List Cents) (home : Cents)
    (h : home ≤ art10_indemnity cs) : home + art8c_topUp cs home = art10_indemnity cs := by
  unfold art8c_topUp; generalize art10_indemnity cs = x at *; unfold Cents at *; omega

/-! ## Art. 9 -/

structure Art9Investor where
  qualifiedInvestor : Bool            -- a) CVM art. 30 n.º 1
  publicSector : Bool                 -- a)
  amlFinalConviction : Bool           -- b)
  entityUnauthorised : Bool           -- c)
  directlyOutsideTerritory : Bool     -- d)
  unawareOfDestination : Bool         -- d) exception
  boardOrSupervisor : Bool            -- e)
  shareholding : Rate                 -- e) direct or indirect, milli-percent
  statutoryAuditor : Bool             -- e)
  externalAuditor : Bool              -- e)
  similarStatusInGroup : Bool         -- e)
  roleLastHeld : Option Date          -- f) last day an e)-role was held
  causedDifficulties : Bool           -- f)
  relativeOrProxyOfF : Bool           -- g)
  groupCompany : Bool                 -- h)
  responsibleOrBenefited : Bool       -- i)
  actingForExcluded : Bool            -- l)
  deriving Repr

/-- Source: DL 222/1999 [corpo] art. 9 n.º 1 e) (vigor 2009-07-21). Current insiders: board/supervisory members,
holders of at least 2 % of the capital, ROC, external auditors, similar status in group companies. -/
def art9e_insider (i : Art9Investor) : Bool :=
  i.boardOrSupervisor || decide (2000 ≤ i.shareholding) || i.statutoryAuditor || i.externalAuditor ||
  i.similarStatusInGroup

/-- Source: DL 222/1999 [corpo] art. 9 n.º 1 f) (vigor 2009-07-21). Role held in the four years before the reference
date (trigger or Banco de Portugal measure) and causal for or aggravating the difficulties. -/
def art9f_formerInsider (i : Art9Investor) (ref : Date) : Bool :=
  match i.roleLastHeld with
  | some d => decide (subMonths ref 48 ≤ d) && i.causedDifficulties
  | none => false

/-- Source: DL 222/1999 [corpo] art. 9 n.º 1 a)–i), l) (vigor 2009-07-21). Personal exclusions from cover
(j), which depends on the claim, is `art9j_excluded`). -/
def art9_excluded (i : Art9Investor) (ref : Date) : Bool :=
  i.qualifiedInvestor || i.publicSector ||
  i.amlFinalConviction ||
  i.entityUnauthorised ||
  (i.directlyOutsideTerritory && !i.unawareOfDestination) ||
  art9e_insider i ||
  art9f_formerInsider i ref ||
  i.relativeOrProxyOfF ||          -- g) only relatives of f)-investors
  i.groupCompany ||
  i.responsibleOrBenefited ||
  i.actingForExcluded

def plainInvestor : Art9Investor :=
  { qualifiedInvestor := false, publicSector := false, amlFinalConviction := false, entityUnauthorised := false,
    directlyOutsideTerritory := false, unawareOfDestination := false, boardOrSupervisor := false, shareholding := 0,
    statutoryAuditor := false, externalAuditor := false, similarStatusInGroup := false, roleLastHeld := none,
    causedDifficulties := false, relativeOrProxyOfF := false, groupCompany := false, responsibleOrBenefited := false,
    actingForExcluded := false }

/-- A 1,99 % shareholder is covered, a 2 % shareholder is not. -/
theorem art9e_threshold :
    art9_excluded { plainInvestor with shareholding := 1999 } ⟨2025, 1, 1⟩ = false ∧
    art9_excluded { plainInvestor with shareholding := 2000 } ⟨2025, 1, 1⟩ = true := by decide

/-- A relative of a current insider (e) who is not a f)-investor is not excluded: g) only names f). -/
theorem art9g_relative_of_current_insider_covered :
    art9_excluded plainInvestor ⟨2025, 1, 1⟩ = false := by decide

/-- f): a director who left 4 years and 1 day before, even if responsible, is no longer excluded under f). -/
theorem art9f_window :
    art9f_formerInsider { plainInvestor with roleLastHeld := some ⟨2021, 1, 1⟩, causedDifficulties := true }
      ⟨2025, 1, 1⟩ = true ∧
    art9f_formerInsider { plainInvestor with roleLastHeld := some ⟨2020, 12, 31⟩, causedDifficulties := true }
      ⟨2025, 1, 1⟩ = false := by decide

inductive Guarantee | none | returnGuarantee | reimbursementGuarantee
  deriving DecidableEq, Repr

inductive J | broad | narrow
  deriving DecidableEq, Repr

/-- Source: DL 222/1999 [corpo] art. 9 n.º 1 j) (vigor 2009-07-21). Abuse is presumed for guarantees constituted from
the third month before the trigger (or Banco de Portugal measure); the presumption is rebuttable. -/
def art9j_abusive (constituted ref : Date) (abuseProven rebutted : Bool) : Bool :=
  abuseProven || (decide (subMonths ref 3 ≤ constituted) && !rebutted)

/-- Source: DL 222/1999 [corpo] art. 9 n.º 1 j) (vigor 2009-07-21). Claims from guarantees of return (both readings
of "abusivamente") and from abusive reimbursement guarantees are excluded. -/
def art9j_excluded (r : J) (g : Guarantee) (constituted ref : Date) (abuseProven rebutted : Bool) : Bool :=
  match g, r with
  | .none, _ => false
  | .returnGuarantee, .broad => true
  | _, _ => art9j_abusive constituted ref abuseProven rebutted

theorem art9j_readings_differ :
    art9j_excluded .broad .returnGuarantee ⟨2020, 1, 1⟩ ⟨2025, 1, 1⟩ false false = true ∧
    art9j_excluded .narrow .returnGuarantee ⟨2020, 1, 1⟩ ⟨2025, 1, 1⟩ false false = false := by decide

/-- Source: DL 222/1999 [corpo] art. 9 n.º 2, n.º 3 (vigor 2009-07-21). Payment is suspended on founded doubts until a
judicial decision recognising the right is notified, and during judicial or contra-ordenação proceedings until the
non-indictment or final acquittal is notified. -/
def art9_suspended (foundedDoubt rightRecognisedNotified pendingProceedings clearedNotified : Bool) : Bool :=
  (foundedDoubt && !rightRecognisedNotified) || (pendingProceedings && !clearedNotified)

/-- Source: DL 222/1999 [corpo] art. 9 n.º 4 (vigor 2009-07-21). An indemnity paid and later denied by a court reverts
to the Sistema. -/
def art9_revertAmount (paid : Cents) (laterJudicialDenial : Bool) : Cents :=
  if laterJudicialDenial then paid else 0

/-! ## Art. 11 -/

/-- Source: DL 222/1999 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Triggers: a) inability for financial reasons and
Banco de Portugal's verification (CMVM heard); b) published revocation, if before that verification; c) for EU branches,
the home supervisor's declaration that investors' rights are suspended. -/
def art11_triggered (financialInability verificationMade : Bool)
    (revocationPublished revocationBeforeVerification : Bool)
    (euBranchClaim homeSuspensionDeclaration : Bool) : Bool :=
  (financialInability && verificationMade) ||
  (revocationPublished && revocationBeforeVerification) ||
  (euBranchClaim && homeSuspensionDeclaration)

/-- Source: DL 222/1999 [corpo] art. 11 n.º 1 a) (vigor 1900-01-01). The verification is due within 21 days of the
first certification of the occurrence. -/
def art11a_verificationTimely (firstCertified verified : Date) : Bool :=
  decide (verified ≤ firstCertified.addDays 21)

inductive Ext | total | additional
  deriving DecidableEq, Repr

/-- Source: DL 222/1999 [corpo] art. 11 n.º 3, n.º 4 (vigor 1900-01-01). Payment deadline: three months from the
verification of admissibility and global amount; extendable in exceptional cases on request to the CMVM. -/
def art11_paymentDeadline (r : Ext) (verified : Date) (exceptionalExtension : Bool) : Date :=
  if exceptionalExtension then
    match r with
    | .total => addMonths verified 6
    | .additional => addMonths verified 9
  else addMonths verified 3

theorem art11_extension_readings_differ :
    art11_paymentDeadline .total ⟨2025, 1, 15⟩ true = ⟨2025, 7, 15⟩ ∧
    art11_paymentDeadline .additional ⟨2025, 1, 15⟩ true = ⟨2025, 10, 15⟩ := by decide

/-- Source: DL 222/1999 [corpo] art. 11 n.º 5 (vigor 1900-01-01). The end of the deadline does not extinguish the
investor's claim (only prescription does). -/
def art11_claimSurvives (prescribed : Bool) (_deadlinePassed : Bool) : Bool := !prescribed

/-! ## Art. 12 -/

/-- Source: DL 222/1999 [corpo] art. 12 n.º 1 (vigor 2009-07-21). Subrogation in the investors' rights up to the
indemnities paid; agreements between investor and participant (incl. waivers) are not opposable. -/
def art12_subrogated (investorClaim indemnityPaid : Cents) (_waiverAgreed : Bool) : Cents :=
  min investorClaim indemnityPaid

/-- Source: DL 222/1999 [corpo] art. 12 n.º 2 (vigor 2009-07-21). The Sistema must sue to reverse operations made in
the four years before the trigger to the illegitimate benefit of specific entities or to the detriment of the
participant, its clients or creditors. -/
def art12_mustSue (opDate trigger : Date) (illegitimateBenefitOrPrejudice : Bool) : Bool :=
  decide (subMonths trigger 48 ≤ opDate) && decide (opDate ≤ trigger) && illegitimateBenefitOrPrejudice

/-! ## Art. 15 -/

inductive Vote | yes | no | abstain
  deriving DecidableEq, Repr

def countV (v : Vote) (vs : List Vote) : Nat := (vs.filter (· == v)).length

/-- Source: DL 222/1999 [corpo] art. 15 n.º 1, n.º 4 (vigor 2022-01-01). Board of a president and two vogais; the
president has the casting vote. -/
def art15_passes (president v1 v2 : Vote) : Bool :=
  let vs := [president, v1, v2]
  decide (countV .no vs < countV .yes vs) ||
  (decide (countV .yes vs = countV .no vs) && president == .yes)

/-- With all three voting for or against, the casting vote is never needed (odd board). -/
theorem art15_no_tie_without_abstention (p a b : Vote) (hp : p ≠ .abstain) (ha : a ≠ .abstain)
    (hb : b ≠ .abstain) : countV .yes [p, a, b] ≠ countV .no [p, a, b] := by
  cases p <;> cases a <;> cases b <;> simp_all [countV] <;> decide

/-- Source: DL 222/1999 [corpo] art. 15 n.º 5 (vigor 2022-01-01). The Sistema is bound by the signatures of two
board members. -/
def art15_bound (presidentSigns vogal1Signs vogal2Signs : Bool) : Bool :=
  2 ≤ [presidentSigns, vogal1Signs, vogal2Signs].countP id

/-- Source: DL 222/1999 [corpo] art. 15 n.º 6 (vigor 2022-01-01). Three-year renewable terms; for the president and
the Banco de Portugal vogal, only while they stay on the CMVM / Banco de Portugal board. -/
def art15_inOffice (appointed now : Date) (renewals : Nat) (needsBoardSeat stillOnBoard : Bool) : Bool :=
  decide (now < addMonths appointed (36 * (renewals + 1))) && (!needsBoardSeat || stillOnBoard)

/-! ## Art. 17 -/

inductive Revenue
  | contributions | donations
  | bdpFineInvestmentFirm   -- c)
  | systemObligationFine    -- d)
  | cmvmIntermediaryFine    -- e)
  | investmentIncome | abandonedInstruments
  deriving DecidableEq, Repr

/-- Source: DL 222/1999 [corpo] art. 17 n.º 1 c) (vigor 2022-01-01). Banco de Portugal fines count only if the
investment firm was a participant on the date of the infringement. -/
def art17c_eligible (investmentFirm participantAtInfringement : Bool) : Bool :=
  investmentFirm && participantAtInfringement

/-- Source: DL 222/1999 [corpo] art. 17 n.º 2 (vigor 2022-01-01). Fines of n.º 1 c)–e) revert to the Sistema even
while a judicial challenge or appeal is pending. -/
def art17_fineRevertsNow (r : Revenue) (_appealPending : Bool) : Bool :=
  match r with
  | .bdpFineInvestmentFirm | .systemObligationFine | .cmvmIntermediaryFine => true
  | _ => false

/-! ## Art. 22 -/

/-- Source: DL 222/1999 [corpo] art. 22 (vigor 1900-01-01). Report and accounts at 31 December of year `y` go to the
Minister of Finance for approval by 31 March of `y + 1`, with the CMVM audit committee's opinion. -/
def art22_onTime (y : Nat) (submitted : Date) (withOpinion : Bool) : Bool :=
  decide (submitted ≤ ⟨y + 1, 3, 31⟩) && withOpinion

end Law.Acts.DL_222_1999.P007
