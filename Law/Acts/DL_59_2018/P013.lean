import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 59/2018: Código das Associações Mutualistas, decree arts. 5, 6, 15 and Code arts. 20 to 105 (batch 013)

## Articles formalized
* Decree 15 (entry into force), 5 (one-year period to amend statutes, simple majority without abstentions,
  prevalence of the Code), 6 (60/60/15-day timetable, 12-year transitional supervision regime, ASF powers,
  anticipation by joint decision).
* Code 20 (weighted votes in unions/federations/confederations, 30 % cap, two-thirds of members, single organ),
  21 (three-mandate limit for entities and natural persons, four-year cooling-off), 22 (90-day opinion, suspended
  while clarifications are pending), 46 (non-assignable, unattachable, five-year prescription), 55 (mandatory legal
  certification of accounts), 59 (general reserve fund ≥ 1 %), 64 (technical surplus ≥ 10 % over mathematical
  reserves), 67 (admissible asset classes, 10 % aggregate unlisted cap, 80 % member loans, beneficence purpose of
  loans), 68 (10 % single-issuer cap, property loans: first mortgage, ≤ 50 %, rate floor), 74 (borrowing on capital
  markets: > 45 M€ fixed assets and caixa económica capital > 9 M€), 79 (ordinary sessions and their dates),
  80 (extraordinary sessions: min(1 000, 10 %) requesters, 30 days, ¾ quorum of requesters, two-year bar and costs),
  81 (15 / 30 days' notice, channels, contents, documents), 82 (grounds for court convocation), 84 (quorums),
  85 (simple / two-thirds majorities, off-agenda vote on suing officers), 91 (assembly of representatives:
  4-year mandates, 12 consecutive years, replacement order), 100 (eligibility and nullity of the whole list),
  102 (subscription threshold min(300, 10 %), D'Hondt for autonomous lists, plurality for the board),
  104 (right to vote), 105 (mandate ≤ 4 years, posse within 30 days, automatic start, prorogation, cessation).

## Modelling choices and readings
* 46: the end of the five years of prescription passes from a Sunday or holiday (Código Civil arts.
  279 e) and 296). The other reading: a prescription is a duration, and its end does not pass.
* Periods in days are calendar days added with `Date.addDays`; periods in years / months keep the day and month
  (`addYears`, `addMonths`); a period "a contar" of a date ends on the corresponding date, and the consequence of
  "findo o prazo" applies from the next day. Entry into force (decree 15): publication (2018-08-02, DB header) + 30
  days = 2018-09-01 (`entryIntoForce_eq`).
* Judgment facts (adequate experience, idoneity, force majeure, "interesses complementares", compliance with the
  plan, whether the requirements of the Code are met) are `Bool` inputs. Ceilings fixed by despacho or portaria
  (art. 55 limits, art. 68 n.º 6) are inputs.
* "Maioria simples de votos" (85 n.º 1) is read as more votes for than against; "dois terços dos membros presentes
  ... ou devidamente representados" (85 n.º 2) counts abstentions as present.
* 20 n.º 1: "um número de votos superior a um" read as each member having at least one vote; the 30 % cap is
  checked against the total of votes.
* 21: n.º 1 counts mandates for which the entity was elected; n.º 2 counts mandates the person "cumprido"
  (completed). The count is taken by the caller since the last four-year gap.
* 22 n.º 3: the 90 days are counted from the submission of n.º 1 (the text does not say from when).
* 64: "excesso" read as fund − reserves; the other reading (fund − 110 % of reserves) gives a different ceiling
  (`art64_excess_readings_differ`).
* 67 d): the two conditions ("interesses complementares", situation "equiparável à de um grupo") read as cumulative.
* 80 n.º 4: the force-majeure excuse read as covering both the bar and the costs.
* 84: the second call (n.º 3) is regulated only for extinction assemblies; statutory derogations (n.os 1, 3) are not
  modelled (default rule only).
* 102 n.º 3: ties in D'Hondt quotients (and in the board plurality) go to the earlier list; the text has no rule.

## Notes (not findings)
* Decree 5 n.º 2 (simple majority, abstentions not counted) derogates for the conformity amendments from the
  two-thirds rule of Code 85 n.º 2 a); the derogation is strict (`art5_weaker_than_art85`, `art5_strictly_weaker`).
* 20 n.º 1: with three or fewer members no weighted scheme can respect the 30 % cap (`art20_needs_four_members`).
* 68 n.º 4 ("em caso algum") caps the shares of one company at 10 % of assets, also for holdings in group companies
  and in a caixa económica bancária, which n.º 3 carves out only from the supplementary prudential limits
  (`art68_n4_applies_to_caixa_shares`). Read as cumulative rules, so a note; the reviewer may want to check it
  against art. 67 n.º 1 d), n) and art. 74.
* 91 n.º 1: 12 consecutive years with 4-year mandates is three mandates (`art91_three_mandates`), matching the
  three-mandate limit of art. 21.
* 100 n.º 1 c) requires one year of membership, so nobody is eligible during the association's first year
  (`art100_none_eligible_first_year`); 104 n.º 2 read literally gives every founder the vote then, even one who is
  not "maior" or "capaz" (`art104_founder_reading`).
* 6 n.º 4 says the supervision regime applies after 12 years "desde que reúnam os requisitos"; this article does not
  say what happens otherwise (status `endedRequirementsUnmet`); the Code's chapter X was not read.
* 105 n.º 3 prolongs mandates when elections are late, while 82 n.º 1 c) opens the court route once the mandate is
  exceeded by more than six months; both apply together.
* `addYears` from 29 February gives 29 February of the target year even if it is not a leap year; ordering by key
  is unaffected.

## Findings
none.

## Left out
* Contents of the ASF regulation (6 n.º 6), documentation quality (81 n.os 4–5), court designation of the mesa
  (82 n.os 3–4), presence of the technician / ROC (84 n.os 4–5), contents of the viability study (22 n.os 1–2),
  liquidity and efficiency duties (68 n.os 1–2).
-/

namespace Law.Acts.DL_59_2018.P013

open Law
open Law.Prazos (passaFim)

/-! ## Date helpers -/

/-- Same day and month `n` years later. -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Same day `k` months later. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let tot := (t.m - 1) + k
  ⟨t.y + tot / 12, tot % 12 + 1, t.d⟩

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

theorem key_addYears (t : Date) (n : Nat) : (addYears t n).key = t.key + 10000 * n := by
  simp only [addYears, Date.key, Nat.add_mul]; omega

/-! ## Decree: arts. 15, 5, 6 -/

/-- Publication in the Diário da República n.º 148/2018, Série I, 2018-08-02 (DB header). -/
def publication : Date := ⟨2018, 8, 2⟩

/-- Source: DL 59/2018 [decreto] art. 15 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2018, 9, 1⟩ := by decide +kernel

/-- Source: DL 59/2018 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Last day of the one-year period to amend statutes. -/
def art5_deadline : Date := addYears entryIntoForce 1

theorem art5_deadline_eq : art5_deadline = ⟨2019, 9, 1⟩ := by decide +kernel

/-- A vote count. -/
structure Vote where
  yes : Nat
  no : Nat
  abstain : Nat
  deriving Repr, DecidableEq

def Vote.present (v : Vote) : Nat := v.yes + v.no + v.abstain

/-- Source: DL 59/2018 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Conformity amendments: simple majority, abstentions not counted. -/
def art5_passes (v : Vote) : Bool := v.yes > v.no

/-- Source: DL 59/2018 [decreto] art. 5 n.º 3 (vigor 1900-01-01). After the period, the Code prevails over non-conforming statutory norms. -/
def art5_codePrevails (today : Date) (statuteNormConforms : Bool) : Bool :=
  !statuteNormConforms && decide (art5_deadline < today)

/-- Source: DL 59/2018 [decreto] art. 6 n.º 1 (vigor 2019-03-20). Deadline for the reasoned proposal: 60 days from entry into force. -/
def art6_proposalDeadline : Date := entryIntoForce.addDays 60

/-- Source: DL 59/2018 [decreto] art. 6 n.º 2 (vigor 2019-03-20). Joint decision (despacho) due 60 days after delivery of the proposal. -/
def art6_decisionDeadline (proposalDelivered : Date) : Date := proposalDelivered.addDays 60

/-- Source: DL 59/2018 [decreto] art. 6 n.º 3 (vigor 2019-03-20). ASF opinion due 15 days after the request. -/
def art6_opinionDeadline (requested : Date) : Date := requested.addDays 15

/-- Facts about an association for art. 6. -/
structure Art6Assoc where
  listedInDespacho : Bool        -- meets art. 136 requirements and appears in the despacho of n.º 2
  despacho : Date
  meetsRequirements : Bool       -- "desde que reúnam os requisitos legalmente exigidos"
  anticipation : Option Date     -- joint decision anticipating the end (n.º 5 l))

inductive SupervisionStatus
  | notCovered
  | transitional
  | fullSupervision
  | endedRequirementsUnmet
  deriving DecidableEq, Repr

/-- Source: DL 59/2018 [decreto] art. 6 n.º 4 (vigor 2019-03-20). End of the 12-year transitional period, or an earlier anticipation (n.º 5 l)). -/
def art6_transitionEnd (a : Art6Assoc) : Date :=
  let e := addYears a.despacho 12
  match a.anticipation with
  | some d => if d < e then d else e
  | none => e

/-- Source: DL 59/2018 [decreto] art. 6 n.º 4 (vigor 2019-03-20). Status on a given day: transitional regime from the despacho, full supervision afterwards if the requirements are met. -/
def art6_status (a : Art6Assoc) (t : Date) : SupervisionStatus :=
  if !a.listedInDespacho || decide (t < a.despacho) then .notCovered
  else if t < art6_transitionEnd a then .transitional
  else if a.meetsRequirements then .fullSupervision
  else .endedRequirementsUnmet

/-- The ASF powers of n.º 5 a) to l). -/
inductive AsfPower
  | demandPlan | demandFinancialInfo | specialAudit | obtainInformation | verifyProvisionsCapital
  | analyseGovernance | verifyConduct | verifyPlanCompliance | demandPlanAdjustment | demandAnnualReport
  | opineAnnualReport | proposeAnticipation
  deriving DecidableEq, Repr

/-- Source: DL 59/2018 [decreto] art. 6 n.º 5 (vigor 2019-03-20). ASF holds the listed powers over associations under the transitional regime, after the despacho. -/
def art6_asfHasPower (a : Art6Assoc) (t : Date) (_p : AsfPower) : Bool :=
  art6_status a t == .transitional

/-- Source: DL 59/2018 [decreto] art. 6 n.º 5 (vigor 2019-03-20). Anticipation (l)) may be proposed only if the plan was complied with before the 12-year term. -/
def art6_mayProposeAnticipation (a : Art6Assoc) (t : Date) (planComplied : Bool) : Bool :=
  art6_asfHasPower a t .proposeAnticipation && planComplied

/-- The transitional regime never lasts beyond 12 years from the despacho. -/
theorem art6_transitional_le_12y (a : Art6Assoc) (t : Date)
    (h : art6_status a t = .transitional) : t < addYears a.despacho 12 := by
  have hend : (art6_transitionEnd a).key ≤ (addYears a.despacho 12).key := by
    unfold art6_transitionEnd
    cases ha : a.anticipation with
    | none => exact Nat.le_refl _
    | some d =>
      by_cases hd : d < addYears a.despacho 12
      · simp only [hd, ite_true]; exact Nat.le_of_lt hd
      · simp only [hd, ite_false]; exact Nat.le_refl _
  unfold art6_status at h
  rw [lt_iff]
  by_cases h1 : (!a.listedInDespacho || decide (t < a.despacho)) = true
  · simp [h1] at h
  · by_cases h2 : t < art6_transitionEnd a
    · rw [lt_iff] at h2; omega
    · simp only [h1, h2, if_false] at h
      cases hm : a.meetsRequirements <;> simp [hm] at h

/-! ## Code art. 20: unions, federations and confederations -/

/-- Source: DL 59/2018 [anexo] art. 20 n.º 1 (vigor 1900-01-01). A weighted-vote scheme is valid iff every member has ≥ 1 vote and none exceeds 30 % of the total. -/
def art20_validWeights (w : List Nat) : Bool :=
  w.all (fun x => 1 ≤ x) && w.all (fun x => 10 * x ≤ 3 * w.sum)

/-- Source: DL 59/2018 [anexo] art. 20 n.º 2 (vigor 1900-01-01). The scheme needs two thirds of all members. -/
def art20_schemeAdopted (yes members : Nat) : Bool := 2 * members ≤ 3 * yes

/-- Source: DL 59/2018 [anexo] art. 20 n.º 3 (vigor 1900-01-01). Too few members to fill the organs: a single collegial organ of all members. -/
def art20_singleOrgan (membersSufficientForOrgans : Bool) : Bool := !membersSufficientForOrgans

theorem sum_bound (w : List Nat) (k : Nat) (h : ∀ x ∈ w, 10 * x ≤ k) :
    10 * w.sum ≤ w.length * k := by
  induction w with
  | nil => simp
  | cons a t ih =>
    have ha := h a (by simp)
    have ht := ih (fun x hx => h x (by simp [hx]))
    simp only [List.sum_cons, List.length_cons, Nat.succ_mul]
    omega

/-- With three or fewer members no weighted scheme respects the 30 % cap. -/
theorem art20_needs_four_members (w : List Nat) (h : art20_validWeights w = true)
    (hpos : 0 < w.sum) : 4 ≤ w.length := by
  simp only [art20_validWeights, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  have hb := sum_bound w (3 * w.sum) h.2
  apply Nat.not_lt.mp
  intro hl
  have : w.length * (3 * w.sum) ≤ 3 * (3 * w.sum) := Nat.mul_le_mul_right _ (by omega)
  omega

/-! ## Art. 21: limitation of mandates -/

/-- Source: DL 59/2018 [anexo] art. 21 n.º 1 (vigor 1900-01-01). An entity may be elected president if elected for fewer than three mandates, or four years after the scheduled end of its last one. -/
def art21_entityElectable (mandatesElected : Nat) (lastScheduledEnd election : Date) : Bool :=
  mandatesElected < 3 || decide (addYears lastScheduledEnd 4 ≤ election)

/-- Source: DL 59/2018 [anexo] art. 21 n.º 2 (vigor 1900-01-01). A natural person who completed three mandates as president cannot be designated until four years after the scheduled end of the last. -/
def art21_personDesignable (mandatesCompleted : Nat) (lastScheduledEnd date : Date) : Bool :=
  mandatesCompleted < 3 || decide (addYears lastScheduledEnd 4 ≤ date)

/-! ## Art. 22: opinion of the social security services -/

/-- Source: DL 59/2018 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Opinion due 90 days after submission, plus the days suspended for clarifications. -/
def art22_opinionDeadline (submitted : Date) (suspendedDays : Nat) : Date :=
  submitted.addDays (90 + suspendedDays)

/-! ## Art. 46: benefits -/

/-- Source: DL 59/2018 [anexo] art. 46 (vigor 1900-01-01). Benefits cannot be assigned to third parties nor attached. -/
def art46_assignableOrAttachable : Bool := false

/-- Source: DL 59/2018 [anexo] art. 46 (vigor 1900-01-01). Prescribed after five years from the due
date, or from the last day of the payment period if any; the end passes from a Sunday or holiday. -/
def prestacaoPrescrita46 (due : Date) (paymentPeriodEnd : Option Date) (today : Date) : Bool :=
  decide (passaFim (Law.Prazos.addMonths (paymentPeriodEnd.getD due) 60) < today)

/-- The five years end on Sunday, 8 March 2026: Monday the 9th is still in time. -/
example : prestacaoPrescrita46 ⟨2021, 3, 8⟩ none ⟨2026, 3, 9⟩ = false ∧
    prestacaoPrescrita46 ⟨2021, 3, 8⟩ none ⟨2026, 3, 10⟩ = true ∧
    prestacaoPrescrita46 ⟨2021, 1, 8⟩ (some ⟨2021, 3, 8⟩) ⟨2026, 3, 9⟩ = false := by
  decide +kernel

/-! ## Art. 55: legal certification of accounts -/

/-- Three limits of the despacho, exceeded or not in a year. -/
structure Limits3 where
  a : Bool
  b : Bool
  c : Bool

def Limits3.twoExceeded (l : Limits3) : Bool :=
  (l.a && l.b) || (l.a && l.c) || (l.b && l.c)

/-- Source: DL 59/2018 [anexo] art. 55 (vigor 1900-01-01). Certification is mandatory with consolidated accounts, under ASF supervision, or two of three limits exceeded in two consecutive years. -/
def art55_certificationRequired (consolidated supervised : Bool) (prevYear curYear : Limits3) : Bool :=
  consolidated || supervised || (prevYear.twoExceeded && curYear.twoExceeded)

/-! ## Arts. 59 and 64: reserve fund and technical surpluses -/

/-- Source: DL 59/2018 [anexo] art. 59 n.º 3 (vigor 1900-01-01). The statutory percentage for the general reserve fund is at least 1 % (milli-percent). -/
def art59_validPct (r : Rate) : Bool := 1000 ≤ r

/-- Source: DL 59/2018 [anexo] art. 59 n.º 2 (vigor 1900-01-01). Annual allocation: the statutory percentage of the annual balance (units of 10⁻⁵ cent). -/
def art59_allocation (annualBalance : Cents) (r : Rate) : Int := scaled annualBalance r

/-- Source: DL 59/2018 [anexo] art. 64 (vigor 1900-01-01). Surplus available iff the permanent fund exceeds the mathematical reserves by at least 10 %. -/
def art64_surplusAvailable (fund reserves : Cents) : Bool := 110 * reserves ≤ 100 * fund

/-- Source: DL 59/2018 [anexo] art. 64 (vigor 1900-01-01). An allocation to better benefits / lower quotas is allowed iff the surplus exists and it is a part of the excess (fund − reserves). -/
def art64_allocationOk (fund reserves alloc : Cents) : Bool :=
  art64_surplusAvailable fund reserves && 0 ≤ alloc && alloc ≤ fund - reserves

/-- The two readings of "excesso" (over reserves vs over 110 % of reserves) give different ceilings. -/
theorem art64_excess_readings_differ :
    art64_allocationOk 1100 1000 100 = true ∧ ¬ (100 * 100 ≤ 100 * 1100 - 110 * 1000) := by decide

/-! ## Arts. 67, 68, 74: assets and loans -/

/-- Asset classes of art. 67 n.º 1 a) to n), with the facts their admission depends on. -/
inductive Art67Asset
  | cash
  | termDeposit
  | sovereignDebt (oecdMember : Bool)
  | groupEquity (national complementaryInterests groupLike : Bool)
  | listedSecurity (listedEU : Bool)
  | unlistedNationalEquity (aggregateAfter totalAssets : Cents)
  | fundUnits
  | heritage
  | fixedTangible
  | intangible
  | inventory
  | securedLoan (bySovereignDebt byPortugueseMortgage beneficence : Bool)
  | memberLoan (amount securingValue : Cents) (beneficence : Bool)
  | caixaEconomica

/-- Source: DL 59/2018 [anexo] art. 67 n.º 1 (vigor 1900-01-01). Whether an asset is admissible; loans also need art. 67 n.º 2 (beneficence purposes). -/
def art67_admissible : Art67Asset → Bool
  | .cash | .termDeposit | .fundUnits | .heritage | .fixedTangible | .intangible | .inventory
  | .caixaEconomica => true
  | .sovereignDebt o => o
  | .groupEquity n c g => n && c && g
  | .listedSecurity l => l
  | .unlistedNationalEquity agg tot => 10 * agg ≤ tot
  | .securedLoan s m b => (s || m) && b
  | .memberLoan amt v b => 100 * amt ≤ 80 * v && b

/-- Source: DL 59/2018 [anexo] art. 67 n.º 2 (vigor 1900-01-01). A member loan outside the beneficence purposes is never admissible. -/
theorem art67_loans_need_beneficence (amt v : Cents) :
    art67_admissible (.memberLoan amt v false) = false := by simp [art67_admissible]

/-- Source: DL 59/2018 [anexo] art. 68 n.º 4 (vigor 1900-01-01). Securities of a single company: at most 10 % of assets, in every case. -/
def art68_singleIssuerOk (exposure totalAssets : Cents) : Bool := 10 * exposure ≤ totalAssets

/-- Source: DL 59/2018 [anexo] art. 68 n.º 3 (vigor 1900-01-01). Supplementary prudential limits apply except to caixa económica / group holdings. -/
def art68_supplementaryLimitsApply (caixaOrGroupHolding : Bool) : Bool := !caixaOrGroupHolding

/-- n.º 4 has no carve-out: a group / caixa holding of 20 % of assets breaches it although n.º 3 exempts it. -/
theorem art68_n4_applies_to_caixa_shares :
    art68_supplementaryLimitsApply true = false ∧ art68_singleIssuerOk 20 100 = false := by decide

/-- Source: DL 59/2018 [anexo] art. 68 n.º 5 (vigor 1900-01-01). Property loans: first mortgage, ≤ 50 % of valuation, rate ≥ technical rate or, if none, the ECB REFI rate. -/
def art68_propertyLoanOk (firstMortgage : Bool) (amount valuation : Cents) (rate : Rate)
    (technicalRate : Option Rate) (refi : Rate) : Bool :=
  firstMortgage && 2 * amount ≤ valuation && technicalRate.getD refi ≤ rate

/-- Source: DL 59/2018 [anexo] art. 74 (vigor 1900-01-01). Capital-market borrowing: fixed assets > €45 000 000 and holding a caixa económica with capital > €9 000 000. -/
def art74_mayBorrow (fixedAssets : Cents) (holdsCaixa : Bool) (caixaCapital : Cents) : Bool :=
  4500000000 < fixedAssets && holdsCaixa && 900000000 < caixaCapital

theorem art74_threshold_strict : art74_mayBorrow 4500000000 true 1000000000 = false := by decide

/-! ## Arts. 79 to 85: general assembly -/

inductive OrdinarySession
  | elections (mandateEndYear : Nat)
  | accounts (year : Nat)
  | budget (year : Nat)

/-- Source: DL 59/2018 [anexo] art. 79 n.º 1 (vigor 1900-01-01). Elections in December of the last mandate year; accounts by 31 March; budget by 31 December. -/
def art79_onTime : OrdinarySession → Date → Bool
  | .elections y, d => d.y == y && d.m == 12
  | .accounts y, d => d.y == y && decide (d ≤ ⟨y, 3, 31⟩)
  | .budget y, d => d.y == y && decide (d ≤ ⟨y, 12, 31⟩)

inductive SessionKind | accountsSession | budgetSession | other
  deriving DecidableEq

inductive Art85Subject
  | statutes | benefitsRegulation | officersPay | sueOfficers | restructuring | other
  deriving DecidableEq

/-- Source: DL 59/2018 [anexo] art. 79 n.º 2 (vigor 1900-01-01) and art. 85 n.º 3. A matter may be voted if on the agenda; suing officers also at the budget or accounts session without being on the agenda. -/
def art85_mayDeliberate (onAgenda : Bool) (s : Art85Subject) (k : SessionKind) : Bool :=
  onAgenda || (s == .sueOfficers && k != .other)

/-- Source: DL 59/2018 [anexo] art. 80 n.º 1 (vigor 1900-01-01). A request must be signed by min(1 000, 10 %) of the members in full rights, unless the statutes fix another number. -/
def art80_requestValid (requesters members : Nat) (statutory : Option Nat) : Bool :=
  match statutory with
  | some k => k ≤ requesters
  | none => 1000 ≤ requesters || members ≤ 10 * requesters

theorem art80_large_assoc (r m : Nat) (h : 10000 ≤ m) :
    art80_requestValid r m none = true ↔ 1000 ≤ r := by
  simp [art80_requestValid]; omega

/-- Source: DL 59/2018 [anexo] art. 80 n.º 2 (vigor 1900-01-01). The meeting must take place within 30 days of receipt. -/
def art80_meetingDeadline (received : Date) : Date := received.addDays 30

/-- Source: DL 59/2018 [anexo] art. 80 n.º 3 (vigor 1900-01-01). A meeting requested by members needs ¾ of the requesters present. -/
def art80_quorate (requestersPresent requesters : Nat) : Bool := 3 * requesters ≤ 4 * requestersPresent

/-- Source: DL 59/2018 [anexo] art. 80 n.º 4 (vigor 1900-01-01). Absent requesters of a failed meeting: barred until max(2, statutory) years later and liable for the costs, unless force majeure. Returns (bar end, pays costs). -/
def art80_absenteeSanction (meeting : Date) (statutoryYears : Option Nat) (forceMajeure : Bool) :
    Option (Date × Bool) :=
  if forceMajeure then none else some (addYears meeting (max 2 (statutoryYears.getD 2)), true)

/-- Source: DL 59/2018 [anexo] art. 81 n.º 1 (vigor 1900-01-01). Minimum notice: 15 days, 30 for elections. -/
def art81_minNotice (elections : Bool) : Nat := if elections then 30 else 15

inductive Art81Channel | postal | email | twoNewspapers | other
  deriving DecidableEq

/-- Source: DL 59/2018 [anexo] art. 81 n.º 2 (vigor 1900-01-01) n.º 3, n.º 6. Convocation valid: notice in time by an admitted channel, with day, hour, place and agenda, and documents sent / available with the same notice. -/
def art81_convocationOk (sent meeting docsAvailable : Date) (elections : Bool) (ch : Art81Channel)
    (hasDay hasHour hasPlace hasAgenda : Bool) : Bool :=
  decide (sent.addDays (art81_minNotice elections) ≤ meeting) &&
  decide (docsAvailable.addDays (art81_minNotice elections) ≤ meeting) &&
  ch != .other && hasDay && hasHour && hasPlace && hasAgenda

/-- Source: DL 59/2018 [anexo] art. 82 n.º 1 (vigor 1900-01-01). Any member or the Ministério Público may ask the court to convene the assembly on any of the grounds a) to e). -/
def art82_courtMayConvene (incompleteOrgans irregularOrgans : Bool) (mandateEnd today : Date)
    (presidentFailedToConvene convocationImpeded : Bool) : Bool :=
  incompleteOrgans || irregularOrgans || decide (addMonths mandateEnd 6 < today) ||
  presidentFailedToConvene || convocationImpeded

inductive Art84Sitting
  | scheduledHour
  | oneHourLater
  | secondCall (daysAfterFirst : Nat) (postalNotice : Bool)

/-- Source: DL 59/2018 [anexo] art. 84 n.º 1 (vigor 1900-01-01) n.º 2, n.º 3. Quorum: more than half at the scheduled hour, any number an hour later; extinction: ⅔ at first call, second call by post ≥ 15 days later with any number. -/
def art84_quorate (extinction : Bool) (members present : Nat) : Art84Sitting → Bool
  | .scheduledHour => if extinction then 2 * members ≤ 3 * present else members < 2 * present
  | .oneHourLater => !extinction
  | .secondCall d postal => extinction && postal && 15 ≤ d

theorem art84_extinction_quorum_stricter (m p : Nat) (hm : 0 < m)
    (h : art84_quorate true m p .scheduledHour = true) : art84_quorate false m p .scheduledHour = true := by
  simp [art84_quorate] at *; omega

/-- Source: DL 59/2018 [anexo] art. 85 n.º 2 (vigor 1900-01-01). Two thirds of those present or represented are needed for extraordinary-assembly deliberations raising charges / cutting revenue and for the listed subjects. -/
def art85_needsTwoThirds (extraordinary raisesChargesOrCutsRevenue : Bool) (s : Art85Subject) : Bool :=
  (extraordinary && raisesChargesOrCutsRevenue) || s != .other

/-- Source: DL 59/2018 [anexo] art. 85 n.º 1 (vigor 1900-01-01) n.º 2. Whether a deliberation passes: simple majority, or two thirds of present. -/
def art85_passes (extraordinary raises : Bool) (s : Art85Subject) (v : Vote) : Bool :=
  if art85_needsTwoThirds extraordinary raises s then 2 * v.present ≤ 3 * v.yes && 0 < v.yes
  else v.yes > v.no

theorem art5_weaker_than_art85 (v : Vote) (h : art85_passes false false .statutes v = true) :
    art5_passes v = true := by
  simp [art85_passes, art85_needsTwoThirds, art5_passes, Vote.present] at *; omega

theorem art5_strictly_weaker :
    art5_passes ⟨3, 1, 10⟩ = true ∧ art85_passes false false .statutes ⟨3, 1, 10⟩ = false := by decide

/-! ## Art. 91: assembly of representatives -/

/-- Source: DL 59/2018 [anexo] art. 91 n.º 1 (vigor 1900-01-01). A further 4-year mandate is allowed iff the consecutive years do not exceed 12. -/
def art91_mayRenew (consecutiveMandates : Nat) : Bool := 4 * (consecutiveMandates + 1) ≤ 12

theorem art91_three_mandates (n : Nat) : art91_mayRenew n = true ↔ n < 3 := by
  simp [art91_mayRenew]; omega

/-- Source: DL 59/2018 [anexo] art. 91 n.º 3 (vigor 1900-01-01). Vacancy: the next candidate (substitutes included) on the same list, in order. -/
def art91_replacement (listOrder seated : List Nat) : Option Nat :=
  listOrder.find? (fun c => !seated.contains c)

/-! ## Arts. 100, 102, 104, 105: elections and mandates -/

structure Candidate where
  fullRights : Bool
  adult : Bool
  joined : Date
  adequateExperience : Bool
  idoneous : Bool
  noCompetingActivity : Bool
  noSupplyContract : Bool

/-- Source: DL 59/2018 [anexo] art. 100 n.º 1 (vigor 2021-12-24). Eligibility: all of a) to g), with at least max(1, statutory) years of membership at the election. -/
def art100_eligible (c : Candidate) (statutoryYears : Nat) (election : Date) : Bool :=
  c.fullRights && c.adult && decide (addYears c.joined (max 1 statutoryYears) ≤ election) &&
  c.adequateExperience && c.idoneous && c.noCompetingActivity && c.noSupplyContract

/-- Source: DL 59/2018 [anexo] art. 100 n.º 2 (vigor 2021-12-24). One ineligible candidate makes the whole list null. -/
def art100_listValid (cs : List Candidate) (statutoryYears : Nat) (election : Date) : Bool :=
  cs.all (fun c => art100_eligible c statutoryYears election)

theorem art100_none_eligible_first_year (c : Candidate) (k : Nat) (constitution election : Date)
    (hj : constitution ≤ c.joined) (he : election < addYears constitution 1) :
    art100_eligible c k election = false := by
  simp only [art100_eligible, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  left; left; left; left; right
  intro h
  rw [le_iff, key_addYears] at h
  rw [lt_iff, key_addYears] at he
  rw [le_iff] at hj
  have : 10000 ≤ 10000 * max 1 k := by omega
  omega

/-- Source: DL 59/2018 [anexo] art. 102 n.º 1 (vigor 1900-01-01). Candidacies need min(300, 10 %) of the members, unless the statutes provide otherwise. -/
def art102_candidacyValid (subscribers members : Nat) (statutory : Option Nat) : Bool :=
  match statutory with
  | some k => k ≤ subscribers
  | none => 300 ≤ subscribers || members ≤ 10 * subscribers

/-- Index of the list with the largest quotient votes / (seats + 1); ties to the earlier list. -/
def dhondtPick : List (Nat × Nat) → Nat → Nat → Nat → Nat → Nat
  | [], _, bi, _, _ => bi
  | (v, s) :: rest, i, bi, bv, bs =>
    if bv * (s + 1) < v * (bs + 1) then dhondtPick rest (i + 1) i v s
    else dhondtPick rest (i + 1) bi bv bs

/-- Source: DL 59/2018 [anexo] art. 102 n.º 3 (vigor 1900-01-01). D'Hondt highest-average allocation of `n` seats among autonomous lists. -/
def art102_dhondt (votes : List Nat) : Nat → List Nat
  | 0 => votes.map (fun _ => 0)
  | n + 1 =>
    let s := art102_dhondt votes n
    let w := dhondtPick (votes.zip s) 0 0 0 0
    s.mapIdx (fun i x => if i = w then x + 1 else x)

/-- Source: DL 59/2018 [anexo] art. 102 n.º 3 (vigor 1900-01-01). The board is elected from the list with most votes. -/
def art102_boardList (votes : List Nat) : Nat := dhondtPick (votes.map (·, 0)) 0 0 0 0

example : art102_dhondt [100, 80, 30] 5 = [3, 2, 0] := by decide
example : art102_boardList [100, 180, 30] = 1 := by decide

/-- Source: DL 59/2018 [anexo] art. 104 n.º 1 (vigor 1900-01-01) n.º 2, n.º 3. Right to vote (one vote each): adult, capable, one year of membership; during the first year every founder votes. -/
def art104_mayVote (adult capable founder : Bool) (joined constitution today : Date) : Bool :=
  (adult && capable && decide (addYears joined 1 ≤ today)) ||
  (founder && decide (today < addYears constitution 1))

theorem art104_founder_reading (j c t : Date) (h : t < addYears c 1) :
    art104_mayVote false false true j c t = true := by
  simp [art104_mayVote, h]

/-- Source: DL 59/2018 [anexo] art. 105 n.º 1 (vigor 1900-01-01). Mandates last at most four years; posse is due by the 30th day after the election. -/
def art105_posseDeadline (election : Date) : Date := election.addDays 30

def art105_mandateLengthOk (years : Nat) : Bool := years ≤ 4

/-- Source: DL 59/2018 [anexo] art. 105 n.º 2 (vigor 1900-01-01). Start of functions: the posse if timely; otherwise the day after the 30th day, unless the election was suspended by an injunction. -/
def art105_start (election : Date) (posse : Option Date) (suspended : Bool) : Option Date :=
  match posse with
  | some p => if p ≤ art105_posseDeadline election then some p
              else if suspended then none else some ((art105_posseDeadline election).addDays 1)
  | none => if suspended then none else some ((art105_posseDeadline election).addDays 1)

/-- Source: DL 59/2018 [anexo] art. 105 n.º 3 (vigor 1900-01-01) n.º 4. When elections (or substitutions) are late, the current mandate runs until the new holders take office. -/
def art105_incumbentInOffice (scheduledEnd today : Date) (newStart : Option Date) : Bool :=
  decide (today ≤ scheduledEnd) ||
  match newStart with
  | some s => decide (today < s)
  | none => true

/-- Source: DL 59/2018 [anexo] art. 105 n.º 5 (vigor 1900-01-01). Losing an art. 100 requirement ends the holder's mandate. -/
def art105_mandateCeases (c : Candidate) (statutoryYears : Nat) (today : Date) : Bool :=
  !art100_eligible c statutoryYears today

end Law.Acts.DL_59_2018.P013
