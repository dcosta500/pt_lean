import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei n.º 82/2023 (Orçamento do Estado para 2024), batch 032

Entry into force: art. 320, "entra em vigor a 1 de janeiro de 2024".

## Articles formalized
* 34 n.º 1: grounds on which security-force staff may pass to reserve / pre-retirement / availability; compared with
  Lei 75-B/2020 art. 77 n.º 1 (2021).
* 38 n.º 1: public-company debt growth limited to 2 %; compared with Lei 75-B/2020 art. 65 n.º 1 e 3.
* 40: arrears aggravation test (n.º 1), report within 10 days (n.º 2), loss of incentives and board dissolution
  unless the finance member decides otherwise within 60 days (n.º 3), 20-day reply (n.º 4); compared with Lei
  75-B/2020 art. 67 n.º 6.
* 42: service-acquisition ceilings (n.º 1-2: 2023 + 2 %), authorization of new contracts (n.º 3), dispensation
  (n.º 4), scope (n.º 5), exclusions (n.º 6-9), nullity (n.º 14).
* 44: binding prior opinion for tarefa/avença (n.º 1-2), exclusions (n.º 5-6), n.º 5 f) ceiling and 30-day
  communication (n.º 7), tacit approval after 15 working days (n.º 8), nullity (n.º 9).
* 45 n.º 1-2: eligibility for the extraordinary price update; 10-day portaria deadline; compared with Lei 75-B/2020
  art. 74 n.º 1.
* 46: transfers to the autonomous regions (LFRA arts. 48 and 49 amounts; n.º 4 adjustment).
* 47: regional borrowing ban, exceptions under the 50 % GDP cap (housing until 2024-04-25), 75 M€ consolidation debt.
* 48: Azores inter-island public-service contribution of at most 10 052 445 €.
* 52: municipal and parish shares (n.º 1, 5), DGAL 15-day deadline (n.º 2), 7,8 % minimum growth (n.º 7, 9),
  surplus distribution (n.º 8: 60/40; n.º 10: top-up then 70/30), 50 % capital transfer (n.º 11).
* 53: variable IRS share 563 039 902 € and IVA, paid in twelfths by the 15th.
* 57: decentralization-debt loans (20 years, no total-debt increase, present-value test, n.º 2 exception).
* 58 n.º 2, 4-7: revenue-forecast cap (85 % of the two-year average) and exclusion from Lei 8/2012.
* 59: 10 % arrears reduction, exemption, retention for non-compliance.
* 60: loans over the art. 52 n.º 1 limit of Lei 73/2013 (purposes, present-value and margin conditions, end-2024
  margin, 35-year maturity, homologated agreements, private-stake acquisition).
* 61 n.º 1, 2, 4: FFD total and domain caps (the four domains add up exactly to the total), twelfths, reinforcement.
* 62: 6 000 000 € appropriation plus up to 23 946 463,20 €, use for SNC-AP training, disapplication of art. 22.

## Modelling choices and readings
* Money in cents, percentages compared by cross-multiplication (exact). Judgment facts, authorizations, opinions and
  despachos are `Bool` inputs. Aggregates (global charges, total debt, margins, present values) are inputs computed
  as the statute or the execution decree defines them.
* 34: outside the listed corps the article imposes no restriction (`restricted = false`). The grounds are identical
  to 2021; the only change is the removal of SEF from the list (`reserve_same_grounds_except_sef`).
* 38: the 2024 text leaves the debt measure to the execution decree; 2021 fixed it (corrected remunerated financing,
  investments excluded). We compare on the same measured quantity: the 2024 rule drops the 2021 n.º 3 exception for
  borrowing foreseen in viability studies, so it is strictly stricter (`debt2024_stricter`).
* 40 n.º 3: "resulta na não atribuição de incentivos à gestão e na dissolução ..., salvo decisão em contrário" — the
  saving clause may cover both effects (reading A) or only the dissolution (reading B); `arrears_readings_differ`.
  The report (n.º 2) is a duty: consecutive days, and an end on a Sunday
  or holiday passes to the next working day (Código Civil, art. 279 e)). The decision of the member
  of the Government (n.º 3) and the hearing of the board (n.º 4) are part of a procedure: working
  days (Código do Procedimento Administrativo, art. 87, `fimDiasUteis`). The other reading:
  consecutive days in both. Until the period to decide ends, the n.º 3 effects that a
  decision can avoid do not arise.
  In 2021 (art. 67 n.º 7) the reply ran from "a comunicação referida no n.º 6", which
  mentioned none; the 2024 text points to the n.º 2 report, fixing that slip. The 2024 text adds the loss of
  incentives (`dissolution_unchanged_since_2021`).
* 42: contract-level applicability of n.º 1, 2 and 3 is computed from the exclusions (n.º 6 and 9 from n.º 1-3,
  n.º 7 from n.º 1 only, n.º 8 from n.º 2 only). n.º 4 dispenses n.º 1, n.º 2 and only the compensation ("in
  fine") of n.º 3, never the n.º 3 authorization (`dispensation_keeps_n3_authorization`). A contract co-financed by
  reimbursable EU funds escapes n.º 1 (n.º 7) but not the n.º 2 ceiling (`cofinanced_still_capped_by_n2`); with
  non-reimbursable funds n.º 6 e) already excludes it from all three, so n.º 7 overlaps n.º 6 e) there (noted).
* 44 n.º 8: working days counted from entry at DGAEP are an input. A pronouncement after day 15 comes after the tacit
  approval and does not undo it (our reading). The tacit approval is formed without the n.º 2 verifications
  (`tacit_without_verification`); the requester's cabimento declaration is still part of the file. Noted only.
* 45: the services widened from cleaning and canteens (2021) to also security/human surveillance and maintenance
  (`priceUpdateScope_wider`); "proposal before the contract" reduces the date test to the proposal date.
* 47 n.º 1: read as forbidding loans that raise net debt. The 50 % test uses total debt without the 2020/2021 loans
  under the cited COVID provisions (input). n.º 2 c): the date bounds the housing investment ("a realizar até").
  n.º 3 debt is a separate permission, counted cumulatively per region.
* 52 n.º 8 and 10: shares floor to the cent, remainder to the other share. n.º 7 and 9 test each municipality's /
  parish's amount against the 2023 values; the n.º 8 a) / n.º 10 a) "below 7,8 %" sets are measured before the
  surplus distribution (n.º 10 a) "até garantir esta variação mínima" says so). n.º 11 cites "Lei n.º 73/2023, de 3
  de setembro": the DB's Lei 73/2023 is dated 2023-12-12; the date and the art. 35 n.º 4 context identify Lei
  73/2013. Drafting slip, noted only.
* 53 n.º 2 / 61 n.º 2: the year is 2024 (the Budget year). 563 039 902 € is not divisible into twelve equal cent
  amounts (`variableIrs_twelfths_inexact`); rounding is not stated. Noted only.
* 57: n.º 3 penalty is taken as included in the new loan's present value. See finding.
* 58 n.º 2: one-off revenue deducted from each year's homologous revenue before averaging; then 85 %.
  n.º 5-7: n.º 5 keeps a 2023 exclusion with only the debt limits, n.º 6 also needs reporting compliance
  (`prior_exclusion_needs_no_reporting`); n.º 7 compares end-2023 arrears with September 2022, as written.
* 59 n.º 1: target level = September 2023 arrears − 10 % − the PAEL reduction. n.º 3: "diferencial entre o objetivo
  estabelecido e o montante de pagamentos em atraso registados, acrescido do aumento verificado". Reading A adds any
  increase over September 2023 on top of the level gap (which already contains it); reading B does not double count.
  `retention_readings_differ`: they differ exactly by the increase. Reading B is coherent; noted, not a finding. The
  art. 39 cap of Lei 73/2013 is a parameter. Retention floors to the cent.
* 60: n.º 2 conditions apply to n.º 1 loans (and through n.º 5 to homologated agreements); n.º 8 loans need only the
  finance-member opinion. Ordinary maximum maturity is a parameter: n.º 6 cites "n.º 3 do artigo 51.º" of Lei
  73/2013, which in the text in force from 2024-01-01 (as amended by art. 302 of this law) sets refinancing conditions,
  while maturities are in its n.º 7 and the n.º 3 loans' term in n.º 9. Read as importing that term regime; noted.
* 61: the four domain caps add up exactly to the 1 362 206 804 € total (`ffd_domains_sum_total`).
* 44 n.º 7: a communication period of 30 days that ends on a Sunday or a holiday passes to the next
  working day (Código Civil, art. 279 e), `passaFim`). The other reading: working days, if it is
  taken as an act of the contracting procedure (Código do Procedimento Administrativo, art. 87). The
  ends of arts. 45 n.º 2 and 52 n.º 2 (11 and 16 January 2024) fall on working days.
* 53 n.º 2 and 61 n.º 2: the 15th passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `passaFim`).

## Findings
* `n2_strict_dead`, `n2_signed_needs_service_fall`, `art51n4_exception_reachable`: depends on the
  reading. Art. 57 n.º 2 lets condition b) of n.º 1 fail «caso a redução do valor atualizado dos
  encargos totais com o novo empréstimo seja superior à variação do serviço da dívida do município»,
  and condition b) is itself that the present value goes down.
  - «redução» is a positive reduction: when b) fails there is none, and the exception never applies
    (`n2_strict_dead`);
  - «redução» and «variação» are amounts with a sign: the exception applies when debt service falls
    by more than the present value rises (`n2_signed_needs_service_fall` proves that it has to
    fall). No defect.

  Lei 73/2013 art. 51 n.º 4 uses similar words to waive another condition, «Diminua o serviço da
  dívida do município» (n.º 3 c)), which art. 57 n.º 1 does not contain; there the exception applies
  even with rising debt service (`art51n4_exception_reachable`). By art. 320 the law «entra em
  vigor a 1 de janeiro de 2024»: the finding is about the text of the Orçamento do Estado for 2024.

## Left out
34 n.º 2-3 (annual contingent by despacho: organisational); 38 n.º 2 (autonomy statement); 42 n.º 10-13
(competence of authorizations, AR application, other mandatory opinions); 44 n.º 3-4 (competence); 45 n.º 3
(competence by contract value, defined elsewhere); 46 n.º 3 (adjustments included); 48 n.º 2, 52 n.º 3-4, 6,
58 n.º 1, 3, 8-10, 61 n.º 3, 5-8 (reporting, reallocation and transfer authorizations with no decidable condition);
57 n.º 4-6, 59 n.º 4, 60 n.º 4 (references to discount rates, FAM and liability regimes).
-/

namespace Law.Acts.Lei_82_2023.P032

open Law
open Law.Prazos (calendario ccEnd cpaEnd emFalta passaFim)

/-- The last of `dias` working days after `inicio`, in an administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- Source: Lei 82/2023 [decreto] art. 320 (vigor 1900-01-01). Entry into force: 1 January 2024. -/
def entryIntoForce : Date := ⟨2024, 1, 1⟩

/-! ## Article 34 — reserve, pre-retirement, availability -/

inductive Corps
  | gnr | psp | sef | judicialPolice | maritimePolice | otherMilitarized | prisonGuard | other
  deriving DecidableEq, Repr

inductive Passage | reserve | preRetirement | availability
  deriving DecidableEq, Repr

structure ReserveFacts where
  healthCertified : Bool
  ageOrTimeLimitReached : Bool
  /-- Legal conditions for passage met (36/55 path). -/
  legalConditions : Bool
  yearsOfService : Nat
  age : Nat
  promotionExclusion : Bool
  /-- Conditions already met at entry into force under a CGA regime. -/
  conditionsMetAtEntry : Bool
  deriving Repr

/-- Grounds a)-d), worded identically in 2021 and 2024. -/
def reserveGrounds (f : ReserveFacts) : Bool :=
  f.healthCertified || f.ageOrTimeLimitReached ||
  (f.legalConditions && decide (36 ≤ f.yearsOfService) && decide (55 ≤ f.age)) ||
  f.promotionExclusion || f.conditionsMetAtEntry

/-- Source: Lei 82/2023 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Restricted corps: GNR, PSP police staff, PJ,
Polícia Marítima, other militarized staff, prison guards; passage only on grounds a)-d). -/
def passageAllowed2024 (c : Corps) (_k : Passage) (f : ReserveFacts) : Bool :=
  let restricted := match c with
    | .gnr | .psp | .judicialPolice | .maritimePolice | .otherMilitarized | .prisonGuard => true
    | .sef | .other => false
  !restricted || reserveGrounds f

/-- Source: Lei 75-B/2020 [decreto] art. 77 n.º 1 (vigor 1900-01-01). 2021 rule, for comparison: same grounds, and
SEF also restricted. -/
def passageAllowed2021 (c : Corps) (_k : Passage) (f : ReserveFacts) : Bool :=
  let restricted := match c with
    | .gnr | .psp | .sef | .judicialPolice | .maritimePolice | .otherMilitarized | .prisonGuard => true
    | .other => false
  !restricted || reserveGrounds f

/-- The 2024 rule is the 2021 rule with SEF removed: identical for every other corps, and an SEF officer without
any ground could pass in 2024 but not in 2021. -/
theorem reserve_same_grounds_except_sef :
    (∀ c k f, c ≠ .sef → passageAllowed2024 c k f = passageAllowed2021 c k f) ∧
    (let f : ReserveFacts := ⟨false, false, false, 0, 0, false, false⟩
     passageAllowed2024 .sef .reserve f = true ∧ passageAllowed2021 .sef .reserve f = false) := by
  refine ⟨fun c k f h => ?_, by decide⟩
  cases c <;> simp_all [passageAllowed2024, passageAllowed2021]

/-! ## Article 38 — debt of public companies -/

/-- Source: Lei 82/2023 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Global debt growth limited to 2 % (measure set
by the execution decree). -/
def debtGrowthOk2024 (prev new : Cents) : Bool := decide (new * 100 ≤ prev * 102)

/-- Source: Lei 75-B/2020 [decreto] art. 65 n.º 1 e 3 (vigor 1900-01-01). 2021 rule: 2 % limit, not applicable to
borrowing foreseen in the viability studies for investments. -/
def debtGrowthOk2021 (prev new : Cents) (inViabilityStudy : Bool) : Bool :=
  inViabilityStudy || decide (new * 100 ≤ prev * 102)

theorem debt2024_stricter :
    (∀ p n v, debtGrowthOk2024 p n = true → debtGrowthOk2021 p n v = true) ∧
    debtGrowthOk2024 10000 10300 = false ∧ debtGrowthOk2021 10000 10300 true = true := by
  refine ⟨fun p n v h => ?_, by decide, by decide⟩
  simp only [debtGrowthOk2024, debtGrowthOk2021] at *
  simp [h]

/-! ## Article 40 — arrears in public companies -/

/-- Source: Lei 82/2023 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Aggravation: debts outstanding for more than
90 days at year end plus additional appropriations over the initial budget exceed the previous year-end arrears. -/
def arrearsAggravated (over90EndYear additionalAppropriations arrearsEndPrevYear : Cents) : Bool :=
  decide (over90EndYear + additionalAppropriations > arrearsEndPrevYear)

/-- Source: Lei 82/2023 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Last day for the supervisory
organ to report, after the legal certification of accounts. -/
def arrearsReportDeadline (certification : Date) : Date :=
  Date.ofDays (ccEnd calendario certification.toDays 10)

/-- The 10th day, 20 April 2025, is Easter Sunday. -/
example : arrearsReportDeadline ⟨2025, 4, 10⟩ = ⟨2025, 4, 21⟩ := by decide +kernel

/-- Source: Lei 82/2023 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Last day for the finance
member's contrary decision. -/
def arrearsDecisionDeadline (certification : Date) : Date := fimDiasUteis certification 60

structure ArrearsOutcome where
  incentivesDenied : Bool
  boardDissolved : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 82/2023 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Reading A: on the day `hoje`,
aggravation denies management incentives and dissolves the board: the period to decide is over
without a contrary decision (covering both). -/
def arrearsOutcomeA (aggravated : Bool) (certification hoje : Date) (decision : Option Date) :
    ArrearsOutcome :=
  let undecided := aggravated && emFalta (arrearsDecisionDeadline certification) hoje decision
  ⟨undecided, undecided⟩

/-- Source: Lei 82/2023 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Reading B: the contrary decision
saves only the board; incentives are always denied on aggravation. -/
def arrearsOutcomeB (aggravated : Bool) (certification hoje : Date) (decision : Option Date) :
    ArrearsOutcome :=
  ⟨aggravated, aggravated && emFalta (arrearsDecisionDeadline certification) hoje decision⟩

/-- Accounts certified on 3 March 2025: the board is dissolved from 30 May, and not on 3 May. -/
example : [⟨2025, 5, 3⟩, ⟨2025, 5, 29⟩, ⟨2025, 5, 30⟩].map (fun hoje =>
    (arrearsOutcomeA true ⟨2025, 3, 3⟩ hoje none).boardDissolved) = [false, false, true] := by
  decide +kernel

/-- Source: Lei 82/2023 [decreto] art. 40 n.º 4 (vigor 1900-01-01). Last day for the board to reply
to the n.º 2 communication. -/
def arrearsReplyDeadline (communication : Date) : Date := fimDiasUteis communication 20

/-- Source: Lei 75-B/2020 [decreto] art. 67 n.º 6 (vigor 1900-01-01). 2021 rule: dissolution unless contrary decision
within 60 days of the certification; no incentive effect. -/
def boardDissolved2021 (aggravated : Bool) (certification hoje : Date) (decision : Option Date) :
    Bool :=
  aggravated && emFalta (arrearsDecisionDeadline certification) hoje decision

/-- Accounts certified on the first day of any month from January to June 2025: the period to reply
to a report made on its last day ends before the period to decide. -/
theorem reply_before_decision_deadline_2025 : ∀ m ∈ [1, 2, 3, 4, 5, 6],
    arrearsReplyDeadline (arrearsReportDeadline ⟨2025, m, 1⟩) <
      arrearsDecisionDeadline ⟨2025, m, 1⟩ := by
  decide +kernel

/-- The two readings differ exactly in a saved board: incentives are kept only under reading A. -/
theorem arrears_readings_differ :
    arrearsOutcomeA true ⟨2025, 3, 3⟩ ⟨2025, 7, 1⟩ (some ⟨2025, 4, 1⟩) = ⟨false, false⟩ ∧
    arrearsOutcomeB true ⟨2025, 3, 3⟩ ⟨2025, 7, 1⟩ (some ⟨2025, 4, 1⟩) = ⟨true, false⟩ := by
  decide +kernel

/-- Dissolution is unchanged from 2021 under both readings. -/
theorem dissolution_unchanged_since_2021 (a : Bool) (c hoje : Date) (d : Option Date) :
    (arrearsOutcomeA a c hoje d).boardDissolved = boardDissolved2021 a c hoje d ∧
    (arrearsOutcomeB a c hoje d).boardDissolved = boardDissolved2021 a c hoje d := ⟨rfl, rfl⟩

/-! ## Article 42 — service acquisition contracts -/

structure ServiceCtx where
  /-- n.º 5: the contracting entity is in scope (a)-d)). -/
  inScope : Bool
  /-- n.º 6 a)-g): new entity 2023/2024, aerial firefighting, IEFP training, EU-funded entity, non-reimbursable
  EU/international funds, public company with approved 2024 plan, local authority. -/
  excludedN6 : Bool
  /-- n.º 9 a)-e). -/
  excludedN9 : Bool
  /-- n.º 7: co-financed by EU/international funds or MFEEE, or funded by transfers with EU origin. -/
  cofinancedN7 : Bool
  /-- n.º 8 a)-d). -/
  excludedN8 : Bool
  deriving Repr

/-- Source: Lei 82/2023 [decreto] art. 42 n.º 5, 6, 7, 9 (vigor 1900-01-01). n.º 1 applies to in-scope entities
not excluded by n.º 6, 7 or 9. -/
def n1Applies (c : ServiceCtx) : Bool := c.inScope && !c.excludedN6 && !c.excludedN9 && !c.cofinancedN7

/-- Source: Lei 82/2023 [decreto] art. 42 n.º 5, 6, 8, 9 (vigor 1900-01-01). n.º 2 applies unless excluded by n.º 6,
8 or 9. -/
def n2Applies (c : ServiceCtx) : Bool := c.inScope && !c.excludedN6 && !c.excludedN9 && !c.excludedN8

/-- Source: Lei 82/2023 [decreto] art. 42 n.º 5, 6, 9 (vigor 1900-01-01). n.º 3 applies unless excluded by n.º 6
or 9. -/
def n3Applies (c : ServiceCtx) : Bool := c.inScope && !c.excludedN6 && !c.excludedN9

structure ServiceAct where
  globalPaid2024 : Cents
  globalPaid2023 : Cents
  /-- Charges and commitments of contracts renewed/concluded in 2024 with the same object as a 2023 contract. -/
  sameObject2024 : Cents
  sameObjectPaid2023 : Cents
  newDifferentObject : Bool
  priorAuthorization : Bool
  compensationIndicated : Bool
  /-- n.º 4 dispensation, justified, by the sector member (or another member of Government). -/
  dispensation : Bool
  deriving Repr

/-- Source: Lei 82/2023 [decreto] art. 42 n.º 1 a 4 e 14 (vigor 1900-01-01). Valid (not null) act: global charges
≤ 2023 + 2 % (n.º 1); same-object charges ≤ 2023 + 2 % (n.º 2); a new contract with a different object needs prior
authorization with the compensation indicated (n.º 3); n.º 4 dispenses n.º 1, 2 and the compensation. -/
def serviceActValid (c : ServiceCtx) (a : ServiceAct) : Bool :=
  (!n1Applies c || a.dispensation || decide (a.globalPaid2024 * 100 ≤ a.globalPaid2023 * 102)) &&
  (!n2Applies c || a.dispensation || decide (a.sameObject2024 * 100 ≤ a.sameObjectPaid2023 * 102)) &&
  (!n3Applies c || !a.newDifferentObject ||
    (a.priorAuthorization && (a.compensationIndicated || a.dispensation)))

/-- The n.º 4 dispensation never replaces the n.º 3 authorization. -/
theorem dispensation_keeps_n3_authorization (c : ServiceCtx) (a : ServiceAct)
    (h3 : n3Applies c = true) (hn : a.newDifferentObject = true) (ha : a.priorAuthorization = false) :
    serviceActValid c a = false := by
  simp [serviceActValid, h3, hn, ha]

/-- A contract co-financed by (reimbursable) EU funds escapes n.º 1 but is still null above the n.º 2 ceiling. -/
theorem cofinanced_still_capped_by_n2 :
    let c : ServiceCtx := ⟨true, false, false, true, false⟩
    let a : ServiceAct := ⟨10000, 100, 10300, 10000, false, false, false, false⟩
    n1Applies c = false ∧ serviceActValid c a = false := by decide

/-! ## Article 44 — tarefa and avença contracts -/

structure TaskContract where
  /-- Body within the scope of the LTFP. -/
  ltfpBody : Bool
  /-- One of n.º 5 a)-f). -/
  excludedN5 : Bool
  /-- Specifically n.º 5 f) (continuous training co-financed by structural funds). -/
  isN5f : Bool
  /-- n.º 6: local authority or intermunicipal entity. -/
  localAuthority : Bool
  deriving Repr

/-- Source: Lei 82/2023 [decreto] art. 44 n.º 1, 5 e 6 (vigor 1900-01-01). A binding prior opinion is needed for
LTFP bodies, unless excluded by n.º 5 or n.º 6. -/
def needsOpinion (t : TaskContract) : Bool := t.ltfpBody && !t.excludedN5 && !t.localAuthority

/-- Source: Lei 82/2023 [decreto] art. 44 n.º 2 (vigor 1900-01-01). An express favourable opinion depends on the
non-subordinate nature of the service and the budget-cover declaration. -/
def expressOpinionPossible (nonSubordinate budgetCover : Bool) : Bool := nonSubordinate && budgetCover

/-- Source: Lei 82/2023 [decreto] art. 44 n.º 8 (vigor 1900-01-01). Opinion outcome: a pronouncement on or before
working day 15 decides; otherwise the opinion is deemed favourable once 15 working days have passed. -/
def opinionGranted (pronouncement : Option (Bool × Nat)) (workingDaysElapsed : Nat) : Bool :=
  match pronouncement with
  | some (fav, day) => if day ≤ 15 then fav else true
  | none => decide (15 < workingDaysElapsed)

/-- Source: Lei 82/2023 [decreto] art. 44 n.º 7 (vigor 1900-01-01). n.º 5 f) contracts are communicated within 30
days of signature. -/
def n5fCommunicationDeadline (signature : Date) : Date := passaFim (signature.addDays 30)

/-- Signed on 1 March 2024: the 30th day is Easter Sunday, 31 March. -/
example : n5fCommunicationDeadline ⟨2024, 3, 1⟩ = ⟨2024, 4, 1⟩ := by decide +kernel

/-- Source: Lei 82/2023 [decreto] art. 44 n.º 1, 7 e 9 (vigor 1900-01-01). Valid (not null) contract: opinion
obtained when needed; n.º 5 f) contracts never exceed the global charges paid in 2023. -/
def taskContractValid (t : TaskContract) (opinion : Bool) (charges paid2023 : Cents) : Bool :=
  (!needsOpinion t || opinion) && (!t.isN5f || decide (charges ≤ paid2023))

/-- Tacit approval forms on working day 16 without any of the n.º 2 verifications being recorded. -/
theorem tacit_without_verification :
    opinionGranted none 16 = true ∧ opinionGranted none 15 = false ∧
    expressOpinionPossible false false = false := by decide

/-! ## Article 45 — extraordinary price update -/

inductive ServiceKind | cleaning | securityHuman | maintenance | canteen | other
  deriving DecidableEq, Repr

/-- Source: Lei 82/2023 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Covered services: cleaning, security and human
surveillance, maintenance of buildings/installations/equipment, canteens. -/
def priceUpdateScope2024 : ServiceKind → Bool
  | .other => false
  | _ => true

/-- Source: Lei 75-B/2020 [decreto] art. 74 n.º 1 (vigor 2021-01-01). 2021 covered services: cleaning and canteens. -/
def priceUpdateScope2021 : ServiceKind → Bool
  | .cleaning | .canteen => true
  | _ => false

/-- Source: Lei 82/2023 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Eligibility: covered multiannual contract,
concluded before 2024-01-01 or based on a proposal submitted before then, RMMG-indexed labour proven decisive, the
RMMG update had an impact; update at most what is strictly necessary. -/
def priceUpdateAllowed (k : ServiceKind) (multiannual rmmgDecisive impacted : Bool)
    (concluded proposal : Date) (update needed : Cents) : Bool :=
  priceUpdateScope2024 k && multiannual &&
  (decide (concluded < ⟨2024, 1, 1⟩) || decide (proposal < ⟨2024, 1, 1⟩)) &&
  rmmgDecisive && impacted && decide (update ≤ needed)

/-- Source: Lei 82/2023 [decreto] art. 45 n.º 2 (vigor 1900-01-01). The portaria is issued within 10 days of entry
into force. -/
def priceUpdatePortariaDeadline : Date := entryIntoForce.addDays 10

theorem priceUpdateScope_wider :
    (∀ k, priceUpdateScope2021 k = true → priceUpdateScope2024 k = true) ∧
    priceUpdateScope2024 .securityHuman = true ∧ priceUpdateScope2021 .securityHuman = false ∧
    priceUpdateScope2024 .maintenance = true ∧ priceUpdateScope2021 .maintenance = false := by
  refine ⟨fun k h => ?_, by decide⟩
  cases k <;> simp_all [priceUpdateScope2021, priceUpdateScope2024]

/-! ## Article 46 — transfers to the autonomous regions -/

inductive Region | azores | madeira
  deriving DecidableEq, Repr

/-- Source: Lei 82/2023 [decreto] art. 46 n.º 1 (vigor 1900-01-01). Transfers under LFRA art. 48. -/
def lfra48Transfer : Region → Cents
  | .azores => 20330524600
  | .madeira => 19671221300

/-- Source: Lei 82/2023 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Transfers under LFRA art. 49. -/
def lfra49Transfer : Region → Cents
  | .azores => 11181788500
  | .madeira => 10819171700

/-- Source: Lei 82/2023 [decreto] art. 46 n.º 3 e 4 (vigor 1900-01-01). Amount transferred: the fixed amounts
(adjustments up to end 2024 included), unless altered for an update of regional GDP data. -/
def regionTransfer (r : Region) (gdpAdjusted : Option Cents) : Cents :=
  match gdpAdjusted with
  | some v => v
  | none => lfra48Transfer r + lfra49Transfer r

/-! ## Article 47 — regional borrowing -/

inductive RegionalLoanKind | euFundedProjects | repayableGrants | housing | consolidation | other
  deriving DecidableEq, Repr

structure RegionalLoan where
  kind : RegionalLoanKind
  increasesNetDebt : Bool
  /-- Total debt excluding the 2020/2021 loans under the cited COVID provisions. -/
  totalDebtExclCovid : Cents
  /-- Regional GDP, last year published by INE. -/
  gdp : Cents
  /-- Date by which the housing investment is carried out (n.º 2 c)). -/
  housingInvestmentBy : Date
  /-- n.º 3: consolidation debt contracted by the region including this one, and the finance authorization. -/
  consolidationCumulative : Cents
  financeAuthorization : Bool
  deriving Repr

/-- Source: Lei 82/2023 [decreto] art. 47 n.º 2 (vigor 1900-01-01). Exceptions apply only while total debt
(excluding the 2020/2021 loans) does not exceed 50 % of regional GDP. -/
def regionalDebtWithinCap (l : RegionalLoan) : Bool := decide (l.totalDebtExclCovid * 100 ≤ l.gdp * 50)

/-- Source: Lei 82/2023 [decreto] art. 47 n.º 1 a 3 (vigor 1900-01-01). No new loan raising net debt, except a)-c)
under the 50 % cap (c) for housing done by 2024-04-25), and consolidation debt up to 75 000 000 € per region with
finance authorization. -/
def regionalLoanAllowed (l : RegionalLoan) : Bool :=
  match l.kind with
  | .consolidation => l.financeAuthorization && decide (l.consolidationCumulative ≤ 7500000000)
  | .euFundedProjects | .repayableGrants => !l.increasesNetDebt || regionalDebtWithinCap l
  | .housing => !l.increasesNetDebt ||
      (regionalDebtWithinCap l && decide (l.housingInvestmentBy ≤ ⟨2024, 4, 25⟩))
  | .other => !l.increasesNetDebt

/-- Cliff: one cent of debt above 50 % of GDP blocks an EU-funded project loan. -/
theorem regional_cap_cliff (d g : Cents) (h1 : d * 100 ≤ g * 50) (h2 : g * 50 < (d + 1) * 100) (dt : Date) :
    regionalLoanAllowed ⟨.euFundedProjects, true, d, g, dt, 0, false⟩ = true ∧
    regionalLoanAllowed ⟨.euFundedProjects, true, d + 1, g, dt, 0, false⟩ = false := by
  simp only [regionalLoanAllowed, regionalDebtWithinCap, Bool.not_true, Bool.false_or, decide_eq_true_eq,
    decide_eq_false_iff_not]
  unfold Cents at *
  omega

/-! ## Article 48 — Azores inter-island public service -/

/-- Source: Lei 82/2023 [decreto] art. 48 n.º 1 (vigor 1900-01-01). The contribution to the Azores for amounts paid
to inter-island transport operators is at most 10 052 445 € (and at most what was paid). -/
def azoresPsoContributionOk (contribution paidToOperators : Cents) : Bool :=
  decide (contribution ≤ 1005244500) && decide (contribution ≤ paidToOperators)

/-! ## Article 52 — municipal and parish shares in State taxes -/

/-- Source: Lei 82/2023 [decreto] art. 52 n.º 1 a) (vigor 1900-01-01). FEF general grant. -/
def fef2024 : Cents := 278278106100
/-- Source: Lei 82/2023 [decreto] art. 52 n.º 1 b) e n.º 4 (vigor 1900-01-01). FSM specific grant, for education
competences only. -/
def fsm2024 : Cents := 25443428900
/-- Source: Lei 82/2023 [decreto] art. 52 n.º 1 c) (vigor 1900-01-01). 5 % IRS share, fixed amount. -/
def irsShareRate : Rate := 5000
def irsShare2024 : Cents := 71712013500
/-- Source: Lei 82/2023 [decreto] art. 52 n.º 1 d) (vigor 1900-01-01). 7,5 % IVA share, fixed amount. -/
def ivaShareRate : Rate := 7500
def ivaShare2024 : Cents := 10626893800
/-- Source: Lei 82/2023 [decreto] art. 52 n.º 5 (vigor 1900-01-01). Parishes' general grant. -/
def parishGrant2024 : Cents := 34942112200

/-- Source: Lei 82/2023 [decreto] art. 52 n.º 2 (vigor 1900-01-01). DGAL communicates the elements to each
municipality within 15 days of entry into force. -/
def dgalCommunicationDeadline : Date := entryIntoForce.addDays 15

/-- Source: Lei 82/2023 [decreto] art. 52 n.º 7 e 9 (vigor 1900-01-01). Each municipality's share (columns 3, 4, 5
and 8 of mapa 12) and each parish's FFF (columns 1 and 2 of mapa 13) grows at least 7,8 % over the 2023 value. -/
def minGrowthOk (value2023 value2024 : Cents) : Bool := decide (value2023 * 1078 ≤ value2024 * 1000)

/-- Source: Lei 82/2023 [decreto] art. 52 n.º 8 (vigor 1900-01-01). Municipal surplus: 60 % to municipalities below
7,8 % (remainder to the contributors), 40 % to those not above the national average capitation for three years. -/
def municipalSurplusSplit (s : Cents) : Cents × Cents := (s * 60 / 100, s - s * 60 / 100)

/-- Source: Lei 82/2023 [decreto] art. 52 n.º 10 (vigor 1900-01-01). Parish surplus: first top up parishes below
7,8 % (total need `needs`), then the remainder 70 % to low-density and autonomous-region parishes, 30 % to the rest. -/
def parishSurplusSplit (s needs : Cents) : Cents × Cents × Cents :=
  let top := min s needs
  let rem := s - top
  (top, rem * 70 / 100, rem - rem * 70 / 100)

/-- Source: Lei 82/2023 [decreto] art. 52 n.º 11 (vigor 1900-01-01). The amount distributed under art. 35 n.º 4 is
50 % a capital transfer (floor to the cent). -/
def capitalPart (amount : Cents) : Cents := amount / 2

/-- The parish surplus is fully distributed, and the top-up has priority. -/
theorem parishSurplus_sums (s needs : Cents) :
    let p := parishSurplusSplit s needs
    p.1 + p.2.1 + p.2.2 = s ∧ (needs ≤ s → p.1 = needs) := by
  unfold Cents at *
  simp only [parishSurplusSplit, Int.min_def]
  constructor
  · split <;> omega
  · intro h; split <;> omega

/-! ## Article 53 — variable IRS share and IVA -/

/-- Source: Lei 82/2023 [decreto] art. 53 n.º 1 a) (vigor 1900-01-01). Variable IRS share transferred to
municipalities. -/
def variableIrs2024 : Cents := 56303990200

/-- Source: Lei 82/2023 [decreto] art. 53 n.º 2 (vigor 1900-01-01). Transfers in twelfths, each by the 15th of the
corresponding month. -/
def municipalTwelfthDeadline (month : Nat) : Date := passaFim ⟨2024, month, 15⟩

/-- 15 August 2024 is a holiday, and 15 September a Sunday. -/
example : [8, 9].map municipalTwelfthDeadline = [⟨2024, 8, 16⟩, ⟨2024, 9, 16⟩] := by decide +kernel

def municipalTwelfthOnTime (month : Nat) (paid : Date) : Bool := decide (paid ≤ municipalTwelfthDeadline month)

theorem variableIrs_twelfths_inexact : variableIrs2024 % 12 ≠ 0 := by decide

/-! ## Article 57 — loans for decentralization debt -/

structure DecentralLoan where
  termYears : Nat
  increasesTotalDebt : Bool
  /-- Destined to pay existing loans or financial leases. -/
  refinancing : Bool
  /-- Present value of total charges of the new loan (penalty included, n.º 3). -/
  pvNew : Cents
  /-- Present value of total charges of the loan/lease repaid (residual value included for leases). -/
  pvOld : Cents
  debtServiceVariation : Int
  deriving Repr

/-- Source: Lei 82/2023 [decreto] art. 57 n.º 1 b) (vigor 1900-01-01). Present-value test for refinancing. -/
def condB (l : DecentralLoan) : Bool := !l.refinancing || decide (l.pvNew < l.pvOld)

/-- Source: Lei 82/2023 [decreto] art. 57 n.º 2 (vigor 1900-01-01). Exception, signed reading: the present-value
"reduction" (possibly negative) exceeds the variation of debt service. -/
def n2ExceptionSigned (l : DecentralLoan) : Bool := decide (l.pvOld - l.pvNew > l.debtServiceVariation)

/-- Source: Lei 82/2023 [decreto] art. 57 n.º 2 (vigor 1900-01-01). Exception, strict reading: a positive
present-value reduction exceeding the variation of debt service. -/
def n2ExceptionStrict (l : DecentralLoan) : Bool :=
  decide (0 < l.pvOld - l.pvNew) && decide (l.pvOld - l.pvNew > l.debtServiceVariation)

/-- Source: Lei 82/2023 [decreto] art. 57 n.º 1 e 2 (vigor 1900-01-01). New loan: term at most 20 years from
effects, no increase of total debt, and condition b) or (exceptionally) the n.º 2 exception. -/
def decentralLoanOk (strict : Bool) (l : DecentralLoan) : Bool :=
  decide (l.termYears ≤ 20) && !l.increasesTotalDebt &&
  (condB l || (if strict then n2ExceptionStrict l else n2ExceptionSigned l))

/-- Source: Lei 73/2013 [corpo] art. 51 n.º 3 e 4 (vigor 2024-01-01). Refinancing rule with words
similar to art. 57:
lower present value (a), no total-debt increase (b), lower debt service (c), and n.º 4 waives c) when the a) reduction
exceeds the debt-service variation. -/
def art51Refinancing (pvNew pvOld : Cents) (debtUp : Bool) (serviceVariation : Int) : Bool :=
  decide (pvNew < pvOld) && !debtUp &&
  (decide (serviceVariation < 0) || decide (pvOld - pvNew > serviceVariation))

/-- Finding that depends on the reading: if «redução» is a positive reduction, the n.º 2 exception
never applies when b) fails. No defect under the signed reading (`n2_signed_needs_service_fall`). -/
theorem n2_strict_dead (l : DecentralLoan) (h : condB l = false) : n2ExceptionStrict l = false := by
  simp only [condB, n2ExceptionStrict, Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_false_iff_not] at *
  simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]
  unfold Cents at *
  left; omega

/-- The reading without the defect: with signed amounts the exception has cases, and when b) fails
it needs debt service to fall. -/
theorem n2_signed_needs_service_fall (l : DecentralLoan) (h : condB l = false)
    (he : n2ExceptionSigned l = true) : l.debtServiceVariation < 0 := by
  simp only [condB, n2ExceptionSigned, Bool.or_eq_false_iff, Bool.not_eq_false', decide_eq_false_iff_not,
    decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-- In Lei 73/2013 art. 51 n.º 4, with similar words, the exception applies even with rising debt
service. -/
theorem art51n4_exception_reachable : art51Refinancing 90 100 false 5 = true := by decide

/-! ## Article 58 — available funds, exclusion from Lei 8/2012 -/

/-- Source: Lei 82/2023 [decreto] art. 58 n.º 2 (vigor 1900-01-01). For entities with arrears at 2023-12-31, the
six-month own-revenue forecast is at most 85 % of the average homologous revenue of the last two years, net of
one-off revenue. -/
def revenueForecastOk (hadArrearsEnd2023 : Bool) (forecast r1 r2 oneOff1 oneOff2 : Cents) : Bool :=
  !hadArrearsEnd2023 || decide (forecast * 200 ≤ 85 * ((r1 - oneOff1) + (r2 - oneOff2)))

/-- Source: Lei 82/2023 [decreto] art. 58 n.º 4 (vigor 1900-01-01). Commitments above available funds do not bar
applications to co-financed projects. -/
def coFinancedApplicationAllowed (_commitmentsExceedFunds : Bool) : Bool := true

structure LocalExclusionFacts where
  excludedIn2023 : Bool
  meetsDebtLimitsEnd2023 : Bool
  meetsReportingEnd2023 : Bool
  isMunicipalityOrParish : Bool
  arrears90End2023 : Cents
  arrears90Sep2022 : Cents
  deriving Repr

/-- Source: Lei 82/2023 [decreto] art. 58 n.º 5 a 7 (vigor 1900-01-01). Exclusion from Lei 8/2012 and DL 127/2012:
kept if excluded in 2023 and within the debt limits at 2023-12-31 (n.º 5), or granted if reporting and debt limits
are met (n.º 6); not for municipalities/parishes whose >90-day arrears grew from September 2022 to end 2023 (n.º 7). -/
def excludedFromLcpa (f : LocalExclusionFacts) : Bool :=
  let increased := f.isMunicipalityOrParish && decide (f.arrears90End2023 > f.arrears90Sep2022)
  !increased && f.meetsDebtLimitsEnd2023 && (f.excludedIn2023 || f.meetsReportingEnd2023)

/-- A 2023-excluded authority keeps the exclusion without meeting the reporting obligations. -/
theorem prior_exclusion_needs_no_reporting :
    excludedFromLcpa ⟨true, true, false, true, 0, 0⟩ = true ∧
    excludedFromLcpa ⟨false, true, false, true, 0, 0⟩ = false := by decide

/-! ## Article 59 — reduction of arrears -/

/-- Source: Lei 82/2023 [decreto] art. 59 n.º 1 e 2 (vigor 1900-01-01). By end 2024, >90-day arrears fall by at
least 10 % of the September 2023 amount beyond the PAEL reduction; not for municipalities in an adjustment programme. -/
def arrearsReductionMet (inAdjustmentProgramme : Bool) (sep2023 pael end2024 : Cents) : Bool :=
  inAdjustmentProgramme || decide (end2024 * 10 ≤ 9 * sep2023 - 10 * pael)

/-- Source: Lei 82/2023 [decreto] art. 59 n.º 3 (vigor 1900-01-01). Retention, reading A: gap between the target
level and the registered arrears, plus the increase over September 2023; capped by the Lei 73/2013 art. 39 limit. -/
def arrearsRetentionA (cap sep2023 pael end2024 : Cents) : Cents :=
  min cap (max 0 ((end2024 * 10 - (9 * sep2023 - 10 * pael)) / 10) + max 0 (end2024 - sep2023))

/-- Source: Lei 82/2023 [decreto] art. 59 n.º 3 (vigor 1900-01-01). Retention, reading B: the gap only (the increase
is already inside it). -/
def arrearsRetentionB (cap sep2023 pael end2024 : Cents) : Cents :=
  min cap (max 0 ((end2024 * 10 - (9 * sep2023 - 10 * pael)) / 10))

/-- Below the cap, the readings differ exactly by the increase in arrears. -/
theorem retention_readings_differ (cap s p e : Cents) (hp : 0 ≤ p) (hs : 0 ≤ s) (he : s ≤ e)
    (hc : (e * 10 - (9 * s - 10 * p)) / 10 + (e - s) ≤ cap) :
    arrearsRetentionA cap s p e = arrearsRetentionB cap s p e + (e - s) := by
  unfold Cents at *
  simp only [arrearsRetentionA, arrearsRetentionB, Int.min_def, Int.max_def]
  split <;> split <;> split <;> split <;> omega

/-! ## Article 60 — loans over the debt limit -/

inductive OverLimitPurpose
  | courtDecision | rescueIndemnity | privateStakeAcquisition | other
  deriving DecidableEq, Repr

structure OverLimitLoan where
  purpose : OverLimitPurpose
  /-- n.º 1 a): concession of water supply, waste-water sanitation or urban waste. -/
  waterWasteConcession : Bool
  /-- Final decision (transitada em julgado), or (n.º 5) homologated agreement. -/
  finalDecision : Bool
  homologatedAgreement : Bool
  /-- n.º 5: legal situation constituted before 2023-12-31 and reflected in the 2023 accounts. -/
  situationConstituted : Date
  inAccounts2023 : Bool
  /-- n.º 1 b) / n.º 8 finance-member opinion. -/
  financeOpinion : Bool
  pvLoan : Cents
  paymentsDue : Cents
  marginAtContract : Cents
  marginStart2024 : Cents
  maturityYears : Nat
  exceptionalJustified : Bool
  /-- n.º 7: compliance with Lei 73/2013 art. 52 n.º 3 a), or access to FAM. -/
  art52n3aOrFam : Bool
  deriving Repr

/-- Source: Lei 82/2023 [decreto] art. 60 n.º 1, 2, 5 a 8 (vigor 1900-01-01). The art. 52 n.º 1 limit may be
exceeded only for: a) final court/arbitral decisions (or n.º 5 homologated agreements on pre-2024 situations in the
2023 accounts) on water/sanitation/waste concessions, b) rescue indemnities with finance opinion, under n.º 2 (PV ≤
payments, margin not below the start of 2024) and n.º 6 maturity (base, or up to 35 years exceptionally); or n.º 8
acquisition of a private stake qualified by finance opinion. -/
def overLimitAllowed (baseMaxYears : Nat) (l : OverLimitLoan) : Bool :=
  let n2 := decide (l.pvLoan ≤ l.paymentsDue) && decide (l.marginAtContract ≥ l.marginStart2024)
  let n6 := decide (l.maturityYears ≤ (if l.exceptionalJustified then 35 else baseMaxYears))
  match l.purpose with
  | .courtDecision =>
      l.waterWasteConcession &&
      (l.finalDecision ||
        (l.homologatedAgreement && decide (l.situationConstituted < ⟨2023, 12, 31⟩) && l.inAccounts2023)) &&
      n2 && n6 && l.art52n3aOrFam
  | .rescueIndemnity => l.financeOpinion && n2 && n6 && l.art52n3aOrFam
  | .privateStakeAcquisition => l.financeOpinion
  | .other => false

/-- Source: Lei 82/2023 [decreto] art. 60 n.º 3 e 4 (vigor 1900-01-01). End-2024 margin, net of the loan, not below
the start-of-year margin; failure counts as exceeding the limit. -/
def endYearMarginBreach (marginEnd2024ExclLoan marginStart2024 : Cents) : Bool :=
  decide (marginEnd2024ExclLoan < marginStart2024)

/-! ## Article 61 — Decentralization Financing Fund -/

inductive FfdDomain | health | education | culture | socialAction
  deriving DecidableEq, Repr

/-- Source: Lei 82/2023 [decreto] art. 61 n.º 1 (vigor 1900-01-01). FFD total and domain caps. -/
def ffdTotal : Cents := 136220680400
def ffdDomainCap : FfdDomain → Cents
  | .health => 13436983900
  | .education => 113348483600
  | .culture => 128931100
  | .socialAction => 9306281800

/-- Source: Lei 82/2023 [decreto] art. 61 n.º 2 e 4 (vigor 1900-01-01). Transfers by twelfths by the 15th, within
the annex II limit; reinforcement only to reflect the update formulas, by joint despacho. -/
def ffdTransferOk (cumulativeTransferred annexLimit : Cents) (paid : Date) (month : Nat) : Bool :=
  decide (cumulativeTransferred ≤ annexLimit) && decide (paid ≤ passaFim ⟨2024, month, 15⟩)

/-- 15 September 2024 is a Sunday. -/
example : [⟨2024, 9, 16⟩, ⟨2024, 9, 17⟩].map (ffdTransferOk 0 0 · 9) = [true, false] := by
  decide +kernel

def ffdReinforcementAllowed (reflectsUpdateFormulas jointDespacho : Bool) : Bool :=
  reflectsUpdateFormulas && jointDespacho

theorem ffd_domains_sum_total :
    ffdDomainCap .health + ffdDomainCap .education + ffdDomainCap .culture + ffdDomainCap .socialAction
      = ffdTotal := by decide

/-! ## Article 62 — financial aid and cooperation -/

inductive AidUse | art22n2n3 | art71 | sncApTraining | other
  deriving DecidableEq, Repr

/-- Source: Lei 82/2023 [decreto] art. 62 n.º 1 e 3 (vigor 1900-01-01). 6 000 000 € plus the Despacho 8217-A/2023
contribution of up to 23 946 463,20 €. -/
def aidBase : Cents := 600000000
def aidExtraMax : Cents := 2394646320

/-- Source: Lei 82/2023 [decreto] art. 62 n.º 1 e 4 (vigor 1900-01-01). Eligible use: Lei 73/2013 art. 22 n.º 2-3
and art. 71 purposes, or SNC-AP training projects by local-subsector entities on the last INE list. -/
def aidUseEligible (u : AidUse) (localSubsector inIneList : Bool) : Bool :=
  match u with
  | .art22n2n3 | .art71 => true
  | .sncApTraining => localSubsector && inIneList
  | .other => false

/-- Source: Lei 82/2023 [decreto] art. 62 n.º 2 (vigor 1900-01-01). Art. 22 of Lei 73/2013 is disapplied for
Citizen-Shop contracts or national/EU-complementary programmes previously authorized by joint despacho. -/
def art22Disapplied (citizenShopOrProgramme priorJointDespacho : Bool) : Bool :=
  citizenShopOrProgramme && priorJointDespacho

end Law.Acts.Lei_82_2023.P032
