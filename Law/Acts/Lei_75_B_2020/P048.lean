import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 75-B/2020 (Orçamento do Estado para 2021), arts. 354 to 419: COVID-19 measures, consignments, ISP transition,
# tax incentives and instalment regimes

## Articles formalized (Lei 75-B/2020 [decreto])
* art. 354 (n.º 3 report deadline, 31 March of the following year),
  361 (ban on suspending essential services in the 1st semester of 2021, telecom rights, free reactivation),
  362 (PPR/PPE reimbursement up to 1 IAS / 1,5 IAS a month until 30 September 2021),
  363 (adhesion to the credit moratorium until 31 March 2021, subject to supervisory authorisation),
  376 (2 pp of the IRC rates: destination by year, 2021 transfer formula, AIMI transfer),
  387 (3 % retention by the AT on the soft-drinks tax), 389 (ISP / CO₂ transitional percentages by product, year
  and region, CELE and renewables exclusions, revenue split), 390 (2 € carbon tax per passenger and exemptions),
  397 (extraordinary cultural patronage: +10 pp / +20 pp, 50 000 € threshold, limit + 50 %),
  398 (FIIAH regime extended to 31 December 2025), 400 (110 % of joint external-promotion expenses, SMEs,
  50 % aid ceiling), 403 (employment-level condition for large profitable companies),
  404 (SAF-T / QR code / ATCUD majorations 120 / 130 / 140 %, claw-back + 5 %), 405 (IVAucher),
  407 (ISP surcharge 0,007 / 0,0035 €/l, 30 M€ ceiling, 3 % retention), 417 (JMJ donations 140 % / 30 %),
  418 (special instalment regime 2021), 419 (instalments of AT debts, 30-day tacit approval).
* art. 399 (legislative authorisations) is triaged as organisational.

## Modelling choices and readings
* Money is `Nat` cents unless a signed value is needed (`Int`). Percentages are compared by cross-multiplication;
  where an amount must be produced (`x * p / 100`) integer division rounds down (the statute does not say how).
  Rates are `Law.Rate` milli-percent (1 % = 1000).
* Facts left to judgment or to other acts (e.g. "situação de desemprego", SME status under DL 372/2007, the IAS, the
  EBF art. 62.º-B base majoration and limit, the CO₂ price of CIEC art. 92.º-A n.º 2) are inputs.
* Art. 361 n.º 2 does not say against what the 20 % income drop is measured; we use the base of n.º 3 (the previous
  month's income), passed as `prevIncome` / `curIncome`. With no previous income there is no drop.
  n.º 7 a) refers to "as condições de elegibilidade previstas no n.º 2" for all four services,
  although n.º 2 conditions only the telecom ban; we read it as: one of the n.º 2 situations held
  throughout October-December 2020 (an input).
* Art. 362 n.º 1 h): "em vigor à data de 31 de março" gives no year; the lease condition is an input. When h) and
  another alínea both hold, n.º 2 ("no caso da aplicação ... da alínea h)") is read as giving the 1,5 IAS ceiling.
* Art. 376 n.º 3 a) can be negative (2020 settlement below the transfer already made); it is an `Int`.
* Art. 389: products are 8-digit NC codes (`27101961`, 4-digit headings compared by `code / 10000`).
  - n.º 9 lists 2023 and 2024 only. For 2022 we read that the 2021 percentage (20 %) is kept ("são alteradas ... nos
    seguintes termos" changes nothing in 2022); after 2024 the 50 % stays. `Art389.n8_never_full` shows NC 2711 never
    reaches 100 %, unlike every other schedule (`Art389.others_reach_full`).
  - n.º 4 "no continente" is read as attaching to all three uses (it is the only way n.º 4 and n.º 6 do not overlap
    for codes 2710 19 61 to 69).
  - n.º 12 removes the CO₂ surcharge only for the products of n.º 4, 6, 8 and 10; n.º 1 products in CELE installations
    keep it. n.º 13 removes n.º 4 to 11 for renewables. n.º 18 makes n.º 6 and 8 depend on principal activity; n.º 4
    and n.º 10 have no such condition.
  - The article gives no priority between its paragraphs. `Art389.overlap_n4_n10`, `overlap_n1_n10` and
    `overlap_n8_n10` show uses that fall under two paragraphs with different CO₂ percentages (e.g. fuel oil 2710 19 61
    with ≤ 1 % sulphur burnt for electricity in an ARCE installation on the mainland: 50 % under n.º 4, 5 % under
    n.º 10). Whether an ARCE installation can be a power plant of n.º 1/4/8 depends on the ARCE regime, outside this
    article, so this is recorded as an unresolved overlap, not as a finding.
  - n.º 14 ("números anteriores", which include n.º 10) splits revenue 50/50, n.º 16 gives n.º 10 revenue wholly to the
    Fundo Ambiental. We read n.º 16 as the special rule; `Art389.split_readings_differ` gives the cases.
  - n.º 2 price for the n.º 1 CO₂ part: `min (30 € − p, 5 €)` per tCO₂, truncated at 0, with `p` the CIEC price.
* Art. 397 n.º 3: "podem ser majorados em 20 pontos percentuais" read two ways: `replace` (20 pp instead of 10) and
  `add` (10 + 20); `Art397.readings_differ` shows they differ for every interior donation that qualifies. n.º 3 is read
  as requiring the n.º 1 conditions ("os donativos previstos no n.º 1").
* Art. 400 n.º 8 ("Quando estejam em causa ... micro, pequenas ou médias empresas") is always met, since n.º 2 admits
  only SMEs: a redundancy, not a finding. The "incentivo total" is an input (the article gives no formula).
* Art. 404 n.º 3 b) "a partir de 1 de janeiro de 2022" is read as: the QR code / ATCUD is on all documents from that
  date on (completion date ≤ 2022-01-01). Completion is `Option Date` (`none` = never).
* Art. 404 n.º 4: the 140 % and 130 % ask only for the QR code («passar a incluir o código QR»);
  the 120 % of n.º 3 b) asks for the QR code and the ATCUD. The other reading, with n.º 8 speaking
  of «código QR ou do ATCUD» for the periods of n.os 3 and 4: both count in all three, that is,
  `qrPct` with the later of the two dates in both places.
* Art. 404 n.º 6: each period ends at the end of the 2021 tax period for n.º 3 a) (an input),
  on 31 December 2021 for n.º 3 b), on 31 March 2021 for n.º 4 a) and on 30 June 2021 for n.º 4 b).
  They are periods for the expenses and do not pass.
* Art. 418 n.º 5: "primeiro dia útil do mês seguinte" is the month after the AT's deferral, in the
  national calendar; regional and municipal holidays are not in it.
* The fixed dates for an act (arts. 363 n.º 1 and 418 n.º 6) pass from a Sunday or holiday to the
  next working day (`passaFim`); both fall on working days.
* Art. 419 n.º 4: the 30 days of the AT are a period of the tax procedure: consecutive days (LGT
  art. 57 n.º 3), and an end on a day on which the services are closed, Saturdays included, passes
  to the next working day (CPPT art. 20 n.º 1). Tacit approval arises only after that day. The
  other reading: only the Código Civil, art. 279 e), applies, and the end does not pass from a
  Saturday. The wording of art. 20 n.º 1 in the DB is in force since 27 February 2021; the earlier
  one is not there, so this one is applied to every date.
* Art. 354 n.º 3: "ano seguinte" is the year after the budget year 2021. This date and the end of
  the 30 days of art. 390 n.º 5 pass from a Sunday or holiday to the next working day (Código Civil,
  art. 279 e), `passaFim`).

## Findings
* Art. 418 (`Art418.december_request_impossible`, `Art418.no_plan_after_november`): depends on the
  reading. The regime is open «no ano de 2021» (n.º 1), but the first instalment starts «no primeiro
  dia útil do mês seguinte» (n.º 5) and «A última prestação deve ser paga até 31 de dezembro de
  2021» (n.º 6). For any deferral in December 2021 (hence any request made in December 2021) the
  first instalment falls in 2022, after the final date. This holds whether "mês seguinte" is the
  month after the deferral or after the request. Rule of the 2021 budget, which no longer has
  effects.
  - n.º 1 opens the regime to requests during the whole of 2021: those of December have no possible
    plan.
  - n.º 6 is a limit of the benefit itself, which in practice closes the requests before December.
    No defect. No theorem encodes this reading.

## Left out
Art. 354 n.º 1, 2, 4 (programmatic duties), 361 n.º 4-6 (plan "adequado", Portaria 149/2020), 362 n.º 3, 4, 6,
363 n.º 2 second part, 376 n.º 3 b) mapa 5 figures, 387 n.º 1, 3, 389 n.º 15, 17, 390 n.º 3 participation,
397 n.º 4, 5, 400 n.º 3-7 lists (an input `eligibleProject`), 9-12, 403 n.º 5 lists (counted head-counts are inputs),
9, 10, 404 n.º 1, 2, 5, 7, 405 n.º 4-9, 11-14, 407 n.º 2, 417 n.º 3, 4, 419 n.º 6, 7.
-/

namespace Law.Acts.Lei_75_B_2020.P048

open Law
open Law.Prazos (calendario passaFim roll)

/-- Key of a date, unfolded (helper for `omega`). -/
theorem le_iff_key (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

/-! ## Art. 354 -/
namespace Art354

/-- Source: Lei 75-B/2020 [decreto] art. 354 n.º 3 (vigor 1900-01-01). Report on accessibility budget lines due by
31 March of the year after the budget year (2021). -/
def reportDeadline (budgetYear : Nat := 2021) : Date := passaFim ⟨budgetYear + 1, 3, 31⟩

/-- Source: Lei 75-B/2020 [decreto] art. 354 n.º 3 (vigor 1900-01-01). A report sent on `sent` is on time. -/
def reportOnTime (sent : Date) (budgetYear : Nat := 2021) : Bool := decide (sent ≤ reportDeadline budgetYear)

example : reportOnTime ⟨2022, 3, 31⟩ = true ∧ reportOnTime ⟨2022, 4, 1⟩ = false := by
  decide +kernel

/-- 31 March 2024 is Easter Sunday. -/
example : reportDeadline 2023 = ⟨2024, 4, 1⟩ := by decide +kernel

end Art354

/-! ## Art. 361 -/
namespace Art361

inductive Service | water | electricity | gas | comms
  deriving DecidableEq, Repr

/-- Situation of the consumer and motive of the suspension (n.º 2, 3). Income in cents. -/
structure Consumer where
  unemployed : Bool
  prevIncome : Nat
  curIncome : Nat
  covid : Bool
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 361 n.º 2 (vigor 1900-01-01). Household income drop of at least 20 %
(base: previous month, as in n.º 3). -/
def incomeDrop20 (c : Consumer) : Bool :=
  decide (0 < c.prevIncome) && decide (c.curIncome * 100 ≤ c.prevIncome * 80)

/-- Source: Lei 75-B/2020 [decreto] art. 361 n.º 1 (vigor 1900-01-01). The first semester of 2021. -/
def firstSemester2021 (d : Date) : Bool := decide (⟨2021, 1, 1⟩ ≤ d ∧ d ≤ (⟨2021, 6, 30⟩ : Date))

/-- Source: Lei 75-B/2020 [decreto] art. 361 n.º 1 e n.º 2 (vigor 1900-01-01). Suspension of service `s` on `d` is
forbidden; for electronic communications only when motivated by unemployment, a drop ≥ 20 % or COVID-19
(`motivated` says the suspension is due to the consumer's situation). -/
def suspensionBanned (s : Service) (d : Date) (c : Consumer) (motivated : Bool) : Bool :=
  firstSemester2021 d &&
    (match s with
     | .comms => motivated && (c.unemployed || incomeDrop20 c || c.covid)
     | _ => true)

/-- Source: Lei 75-B/2020 [decreto] art. 361 n.º 3 (vigor 1900-01-01). Right to terminate (a) or suspend (b) a telecom
contract without compensation: requested in the 1st semester 2021 by an unemployed consumer or one with a drop ≥ 20 %
on the previous month. -/
def telecomRight (request : Date) (c : Consumer) : Bool :=
  firstSemester2021 request && (c.unemployed || incomeDrop20 c)

/-- Source: Lei 75-B/2020 [decreto] art. 361 n.º 3 b) (vigor 1900-01-01). A suspended telecom contract resumes on
1 January 2022 or on the agreed date. -/
def resumeDate (agreed : Option Date) : Date := agreed.getD ⟨2022, 1, 1⟩

/-- Source: Lei 75-B/2020 [decreto] art. 361 n.º 7 (vigor 1900-01-01). Free reactivation of a service suspended between
1 October and 31 December 2020, if the n.º 2 situation held throughout and a payment plan was agreed. -/
def freeReactivation (suspendedOn : Date) (situationHeldThroughout planAgreed : Bool) : Bool :=
  decide (⟨2020, 10, 1⟩ ≤ suspendedOn ∧ suspendedOn ≤ (⟨2020, 12, 31⟩ : Date)) &&
    situationHeldThroughout && planAgreed

/-- The ban never reaches dates outside the first semester of 2021. -/
theorem ban_only_first_semester (s d c m) (h : firstSemester2021 d = false) :
    suspensionBanned s d c m = false := by
  simp [suspensionBanned, h]

/-- The telecom ban is narrower: whenever it applies, the water ban applies too, but not conversely. -/
theorem comms_ban_narrower (d c m) :
    suspensionBanned .comms d c m = true → suspensionBanned .water d c m = true := by
  intro h; simp [suspensionBanned] at h ⊢; exact h.1

example : suspensionBanned .water ⟨2021, 3, 1⟩ ⟨false, 100, 100, false⟩ false = true ∧
    suspensionBanned .comms ⟨2021, 3, 1⟩ ⟨false, 100, 100, false⟩ false = false := by decide

/-- The 20 % threshold is inclusive (n.º 2, 3: "igual ou superior"). -/
example : incomeDrop20 ⟨false, 1000, 800, false⟩ = true ∧ incomeDrop20 ⟨false, 1000, 801, false⟩ = false := by decide

/-- A household with no income before and none now has no drop. -/
example : incomeDrop20 ⟨false, 0, 0, false⟩ = false := by decide

end Art361

/-! ## Art. 362 -/
namespace Art362

/-- Household situations of n.º 1 a) to h). -/
structure Household where
  a_isolationOrCare : Bool
  b_layOff : Bool
  c_registeredUnemployed : Bool
  d_art156Support : Bool
  e_selfEmployedSupport : Bool
  f_unprotectedWorker : Bool
  /-- monthly averages in cents: Mar-Dec 2020, 2019, last quarterly declaration -/
  g_avg2020 : Nat
  g_avg2019 : Nat
  g_lastQuarter : Nat
  h_leaseMoratoriumNeed : Bool
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 362 n.º 1 g) (vigor 1900-01-01). Drop of more than 40 % against the 2019
average, both for March-December 2020 and for the last quarterly declaration (cumulative). -/
def dropOver40 (h : Household) : Bool :=
  decide (h.g_avg2020 * 100 < h.g_avg2019 * 60) && decide (h.g_lastQuarter * 100 < h.g_avg2019 * 60)

/-- Source: Lei 75-B/2020 [decreto] art. 362 n.º 1 (vigor 1900-01-01). Some household member is in one of a) to h). -/
def eligible (h : Household) : Bool :=
  h.a_isolationOrCare || h.b_layOff || h.c_registeredUnemployed || h.d_art156Support ||
    h.e_selfEmployedSupport || h.f_unprotectedWorker || dropOver40 h || h.h_leaseMoratoriumNeed

/-- Source: Lei 75-B/2020 [decreto] art. 362 n.º 1 e n.º 2 (vigor 1900-01-01). Monthly ceiling: 1 IAS, or 1,5 IAS when
alínea h) applies (rounded down to the cent). -/
def monthlyCap (ias : Nat) (h : Household) : Nat :=
  if h.h_leaseMoratoriumNeed then ias * 3 / 2 else ias

/-- Source: Lei 75-B/2020 [decreto] art. 362 n.º 1 (vigor 1900-01-01). Amount reimbursable in a month for a request
made on `d` (until 30 September 2021). -/
def reimbursable (ias : Nat) (h : Household) (d : Date) (requested : Nat) : Nat :=
  if eligible h && decide (d ≤ (⟨2021, 9, 30⟩ : Date)) then min requested (monthlyCap ias h) else 0

/-- Source: Lei 75-B/2020 [decreto] art. 362 n.º 5 (vigor 1900-01-01). EBF art. 21 n.º 4 is disapplied only for plans
subscribed until 31 March 2020. -/
def ebf21n4Disapplied (subscribed : Date) : Bool := decide (subscribed ≤ (⟨2020, 3, 31⟩ : Date))

theorem reimbursable_le_cap (ias h d r) : reimbursable ias h d r ≤ monthlyCap ias h := by
  unfold reimbursable; split <;> omega

theorem cap_le_three_halves (ias h) : ias ≤ monthlyCap ias h ∧ monthlyCap ias h * 2 ≤ ias * 3 := by
  unfold monthlyCap; split <;> omega

theorem nothing_after_september (ias h d r) (hd : (⟨2021, 9, 30⟩ : Date) < d) : reimbursable ias h d r = 0 := by
  have h2 : (⟨2021, 9, 30⟩ : Date).key < d.key := hd
  have : ¬ d ≤ (⟨2021, 9, 30⟩ : Date) := fun h => by have h3 : d.key ≤ _ := h; omega
  simp [reimbursable, this]

end Art362

/-! ## Art. 363 -/
namespace Art363

/-- Source: Lei 75-B/2020 [decreto] art. 363 n.º 1 e n.º 2 (vigor 1900-01-01). Adhesion to the DL 10-J/2020 moratorium
on `d`: until 31 March 2021, conditional on the authorisation of the supervisory authorities. -/
def adhesionAllowed (d : Date) (supervisorsAuthorised : Bool) : Bool :=
  supervisorsAuthorised && decide (d ≤ passaFim ⟨2021, 3, 31⟩)

example : adhesionAllowed ⟨2021, 3, 31⟩ true = true ∧
    adhesionAllowed ⟨2021, 3, 31⟩ false = false := by
  decide +kernel

end Art363

/-! ## Art. 376 -/
namespace Art376

inductive Destination | fefss | socialSecurityBudget
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 376 n.º 1, n.º 2, n.º 4 e n.º 5 (vigor 1900-01-01). Where the IRC consignment
(and the AIMI transfer) goes: the social security budget in 2021, the FEFSS otherwise (from 2022 by n.º 5). -/
def destination (year : Nat) : Destination := if year = 2021 then .socialSecurityBudget else .fefss

/-- Source: Lei 75-B/2020 [decreto] art. 376 n.º 1 (vigor 1900-01-01). Revenue matching 2 percentage points of an IRC
rate `rate` (milli-percent) out of IRC revenue `revenue` (cents), rounded down. -/
def consigned (revenue : Nat) (rate : Rate) : Int := if rate ≤ 0 then 0 else (revenue : Int) * 2000 / rate

/-- Source: Lei 75-B/2020 [decreto] art. 376 n.º 3 (vigor 1900-01-01). 2021 consignment: a) 2020 settlement minus the
2020 transfer, plus b) 50 % of the n.º 1 consignment on the mapa 5 IRC revenue. -/
def transfer2021 (settled2020 transferred2020 : Int) (mapa5Consigned : Nat) : Int :=
  (settled2020 - transferred2020) + (mapa5Consigned / 2 : Nat)

/-- Source: Lei 75-B/2020 [decreto] art. 376 n.º 4 (vigor 1900-01-01). AIMI transferred: net of collection costs and
of forecast IRS/IRC deductions. -/
def aimiTransfer (aimi costs deductions : Int) : Int := aimi - costs - deductions

theorem only_2021_to_ss (y : Nat) : destination y = .socialSecurityBudget ↔ y = 2021 := by
  unfold destination; split <;> simp_all

/-- The a) component can make the 2021 transfer negative (a claw-back). -/
example : transfer2021 100 300 100 < 0 := by decide

end Art376

/-! ## Art. 387 -/
namespace Art387

/-- Source: Lei 75-B/2020 [decreto] art. 387 n.º 4 (vigor 1900-01-01). AT retention: 3 % of the soft-drinks tax
(rounded down). -/
def atRetention (product : Nat) : Nat := product * 3 / 100

/-- Source: Lei 75-B/2020 [decreto] art. 387 n.º 2 e n.º 4 (vigor 1900-01-01). Amount consigned to the SNS / regional
health services. -/
def toHealth (product : Nat) : Nat := product - atRetention product

theorem split_exact (p : Nat) : atRetention p + toHealth p = p := by
  unfold toHealth atRetention; omega

theorem health_ge_97 (p : Nat) : p * 97 ≤ toHealth p * 100 := by
  unfold toHealth atRetention; omega

end Art387

/-! ## Art. 389 -/
namespace Art389

inductive Region | mainland | azores | madeira
  deriving DecidableEq, Repr

/-- A use of an energy product. `code` is the 8-digit NC code. `energyUse` = electricity, cogeneration or city gas. -/
structure Use where
  code : Nat
  year : Nat
  region : Region
  energyUse : Bool
  principalActivity : Bool
  arce : Bool
  cele : Bool
  renewable : Bool
  sulphurLe1 : Bool
  deriving Repr

def heading (u : Use) : Nat := u.code / 10000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 1 e n.º 3 (vigor 1900-01-01). NC 2701/2702/2704 for energy use by
principal-activity producers: 75 % of ISP and CO₂ surcharge in 2021, 100 % from 2022. -/
def n1Applies (u : Use) : Bool :=
  (heading u == 2701 || heading u == 2702 || heading u == 2704) && u.energyUse && u.principalActivity

def n1Pct (year : Nat) : Option Rate :=
  if year < 2021 then none else if year = 2021 then some 75000 else some 100000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 4 e n.º 5 (vigor 1900-01-01). NC 2710 19 61 to 69 for energy use on
the mainland: 50 % (2021), 75 % (2022), 100 % (2023 on). -/
def n4Applies (u : Use) : Bool :=
  decide (27101961 ≤ u.code ∧ u.code ≤ 27101969) && u.energyUse && u.region == .mainland

def n4Pct (year : Nat) : Option Rate :=
  if year < 2021 then none else if year = 2021 then some 50000 else if year = 2022 then some 75000 else some 100000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 6, n.º 7 e n.º 18 (vigor 1900-01-01). NC 2710 19 41-49 and 61-69 in
the autonomous regions, principal activity: 25 / 37,5 / 50 / 75 / 100 % (2021 to 2025 on). -/
def n6Applies (u : Use) : Bool :=
  decide ((27101941 ≤ u.code ∧ u.code ≤ 27101949) ∨ (27101961 ≤ u.code ∧ u.code ≤ 27101969)) &&
    u.energyUse && u.region != .mainland && u.principalActivity

def n6Pct (year : Nat) : Option Rate :=
  if year < 2021 then none else if year = 2021 then some 25000 else if year = 2022 then some 37500
  else if year = 2023 then some 50000 else if year = 2024 then some 75000 else some 100000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 8, n.º 9 e n.º 18 (vigor 1900-01-01). NC 2711 outside the regions,
principal activity: 20 % (2021, kept in 2022), 40 % (2023), 50 % (2024 on). -/
def n8Applies (u : Use) : Bool :=
  heading u == 2711 && u.energyUse && u.region == .mainland && u.principalActivity

def n8Pct (year : Nat) : Option Rate :=
  if year < 2021 then none else if year ≤ 2022 then some 20000 else if year = 2023 then some 40000 else some 50000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 10 e n.º 11 (vigor 1900-01-01). ARCE installations, NC 2701, 2702,
2704, 2713, 2711 12 11 and fuel oil 2710 19 61 with ≤ 1 % sulphur: CO₂ surcharge only, 5 / 10 / 30 / 65 / 100 %. -/
def n10Applies (u : Use) : Bool :=
  u.arce && (heading u == 2701 || heading u == 2702 || heading u == 2704 || heading u == 2713 ||
    u.code == 27111211 || (u.code == 27101961 && u.sulphurLe1))

def n10Pct (year : Nat) : Option Rate :=
  if year < 2021 then none else if year = 2021 then some 5000 else if year = 2022 then some 10000
  else if year = 2023 then some 30000 else if year = 2024 then some 65000 else some 100000

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 12 e n.º 13 (vigor 1900-01-01). n.º 4 to 11 do not apply to
renewables; for n.º 4, 6, 8, 10 products in CELE installations the CO₂ surcharge is not applied (share 0). -/
def excludedRenewable (u : Use) : Bool := u.renewable

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 1, n.º 4, n.º 6, n.º 8, n.º 12 e n.º 13 (vigor 1900-01-01).
(ISP share, CO₂ surcharge share) of the paragraph `k` ∈ {1, 4, 6, 8} for the use, if it applies. -/
def shares (k : Nat) (u : Use) : Option (Rate × Rate) :=
  let pct := match k with | 1 => n1Pct u.year | 4 => n4Pct u.year | 6 => n6Pct u.year | 8 => n8Pct u.year | _ => none
  let app := match k with
    | 1 => n1Applies u | 4 => n4Applies u && !u.renewable | 6 => n6Applies u && !u.renewable
    | 8 => n8Applies u && !u.renewable | _ => false
  if app then pct.map (fun p => (p, if u.cele && k != 1 then 0 else p)) else none

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 10 e n.º 12 (vigor 1900-01-01). CO₂ surcharge share under n.º 10
(no ISP reduction; 0 in CELE installations). -/
def n10Co2Share (u : Use) : Option Rate :=
  if n10Applies u && !u.renewable then (n10Pct u.year).map (fun p => if u.cele then 0 else p) else none

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 2 (vigor 1900-01-01). CO₂ price (cents/t) for the n.º 1 surcharge:
30 € minus the CIEC art. 92.º-A n.º 2 price `p`, at most 5 €. -/
def n2Price (p : Nat) : Nat := min (3000 - p) 500

theorem n2Price_le (p : Nat) : n2Price p ≤ 500 := by unfold n2Price; omega

/-- Source: Lei 75-B/2020 [decreto] art. 389 n.º 14 e n.º 16 (vigor 1900-01-01). Revenue split (SEN fund, Fundo
Ambiental). `special` = n.º 16 prevails for n.º 10 revenue; otherwise n.º 14 is applied literally. -/
def split (fromN10 special : Bool) (rev : Nat) : Nat × Nat :=
  if fromN10 && special then (0, rev) else (rev / 2, rev - rev / 2)

theorem split_readings_differ (rev : Nat) (h : 2 ≤ rev) : split true true rev ≠ split true false rev := by
  show (0, rev) ≠ (rev / 2, rev - rev / 2)
  intro e; have := congrArg Prod.fst e; simp at this; omega

/-- Every schedule is non-decreasing over the years. -/
theorem schedules_monotone : ∀ y : Fin 10,
    (n4Pct (2021 + y)).getD 0 ≤ (n4Pct (2022 + y)).getD 0 ∧ (n6Pct (2021 + y)).getD 0 ≤ (n6Pct (2022 + y)).getD 0 ∧
    (n8Pct (2021 + y)).getD 0 ≤ (n8Pct (2022 + y)).getD 0 ∧ (n10Pct (2021 + y)).getD 0 ≤ (n10Pct (2022 + y)).getD 0 ∧
    (n1Pct (2021 + y)).getD 0 ≤ (n1Pct (2022 + y)).getD 0 := by decide

/-- NC 2711 (n.º 8) never reaches the full rate. -/
theorem n8_never_full (y : Nat) : n8Pct y ≠ some 100000 := by
  unfold n8Pct; split <;> (try split) <;> (try split) <;> simp

/-- All other schedules reach 100 % from 2025 at the latest. -/
theorem others_reach_full (y : Nat) (h : 2025 ≤ y) :
    n1Pct y = some 100000 ∧ n4Pct y = some 100000 ∧ n6Pct y = some 100000 ∧ n10Pct y = some 100000 := by
  have h1 : ¬ y < 2021 := by omega
  have h2 : y ≠ 2021 := by omega
  have h3 : y ≠ 2022 := by omega
  have h4 : y ≠ 2023 := by omega
  have h5 : y ≠ 2024 := by omega
  simp [n1Pct, n4Pct, n6Pct, n10Pct, h1, h2, h3, h4, h5]

def fuelOilArce : Use :=
  { code := 27101961, year := 2021, region := .mainland, energyUse := true, principalActivity := true,
    arce := true, cele := false, renewable := false, sulphurLe1 := true }

/-- Fuel oil 2710 19 61 (≤ 1 % S) for electricity on the mainland in an ARCE installation: n.º 4 gives 50 % of the
CO₂ surcharge, n.º 10 gives 5 %. No paragraph says which prevails. -/
theorem overlap_n4_n10 : shares 4 fuelOilArce = some (50000, 50000) ∧ n10Co2Share fuelOilArce = some 5000 := by
  decide

theorem overlap_n1_n10 :
    shares 1 { fuelOilArce with code := 27010000 } = some (75000, 75000) ∧
      n10Co2Share { fuelOilArce with code := 27010000 } = some 5000 := by decide

theorem overlap_n8_n10 :
    shares 8 { fuelOilArce with code := 27111211 } = some (20000, 20000) ∧
      n10Co2Share { fuelOilArce with code := 27111211 } = some 5000 := by decide

/-- With the "no continente" reading, n.º 4 and n.º 6 never both apply. -/
theorem n4_n6_disjoint (u : Use) : ¬ (n4Applies u = true ∧ n6Applies u = true) := by
  simp only [n4Applies, n6Applies, Bool.and_eq_true, beq_iff_eq, bne_iff_ne, ne_eq]
  intro ⟨⟨_, h1⟩, ⟨⟨_, h2⟩, _⟩⟩; exact h2 h1

end Art389

/-! ## Art. 390 -/
namespace Art390

/-- A passenger on a taxed trip (air departure from Portugal, or docking in a mainland terminal). -/
structure Passenger where
  ageUnder2 : Bool
  publicServiceObligation : Bool
  regionResidentRegionalRoute : Bool
  publicWaterTransport : Bool
  roRo : Bool
  technicalStop : Bool
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 390 n.º 4 (vigor 1900-01-01). Exemptions. -/
def exempt (p : Passenger) : Bool :=
  p.ageUnder2 || p.publicServiceObligation || p.regionResidentRegionalRoute || p.publicWaterTransport ||
    p.roRo || p.technicalStop

/-- Source: Lei 75-B/2020 [decreto] art. 390 n.º 1 e n.º 2 (vigor 1900-01-01). Tax (cents) due by the airline or
shipowner: 2 € per non-exempt passenger. -/
def taxDue (ps : List Passenger) : Nat := 200 * (ps.filter (fun p => !exempt p)).length

/-- Source: Lei 75-B/2020 [decreto] art. 390 n.º 5 (vigor 1900-01-01). Regulation due 30 days after entry into force
(a parameter). -/
def regulationDeadline (entry : Date) : Date := passaFim (entry.addDays 30)

/-- 31 January 2021 is a Sunday. -/
example : regulationDeadline ⟨2021, 1, 1⟩ = ⟨2021, 2, 1⟩ := by decide +kernel

theorem tax_le (ps : List Passenger) : taxDue ps ≤ 200 * ps.length := by
  unfold taxDue; exact Nat.mul_le_mul_left _ (List.length_filter_le _ _)

end Art390

/-! ## Art. 397 -/
namespace Art397

inductive Reading | replace | add
  deriving DecidableEq, Repr

structure Donation where
  /-- annual amount per beneficiary, cents -/
  annualAmount : Nat
  heritageOrMuseum : Bool
  recognisedByDespacho : Bool
  interior : Bool
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 397 n.º 1 (vigor 1900-01-01). Conditions for the extra majoration in 2021
(threshold 50 000 € per beneficiary, inclusive). -/
def qualifies (taxYear : Nat) (d : Donation) : Bool :=
  taxYear == 2021 && decide (5000000 ≤ d.annualAmount) && d.heritageOrMuseum && d.recognisedByDespacho

/-- Source: Lei 75-B/2020 [decreto] art. 397 n.º 1 e n.º 3 (vigor 1900-01-01). Extra percentage points over the EBF
art. 62.º-B majoration. -/
def extraPoints (r : Reading) (taxYear : Nat) (d : Donation) : Nat :=
  if qualifies taxYear d then (if d.interior then (match r with | .replace => 20 | .add => 30) else 10) else 0

/-- Source: Lei 75-B/2020 [decreto] art. 397 n.º 2 (vigor 1900-01-01). The EBF art. 62.º-B n.º 5 limit raised by
50 %. -/
def raisedLimit (limit : Nat) : Nat := limit + limit / 2

theorem cliff_at_50000 (r) :
    extraPoints r 2021 ⟨4999999, true, true, false⟩ = 0 ∧ extraPoints r 2021 ⟨5000000, true, true, false⟩ = 10 := by
  cases r <;> decide

theorem readings_differ (y d) (hq : qualifies y d = true) (hi : d.interior = true) :
    extraPoints .add y d = extraPoints .replace y d + 10 := by
  simp [extraPoints, hq, hi]

end Art397

/-! ## Art. 398 -/
namespace Art398

/-- Source: Lei 75-B/2020 [decreto] art. 398 (vigor 1900-01-01). The FIIAH regime (art. 8 of the regime approved by
Lei 64-A/2008), for EBF art. 71 n.º 6, applies on `d` until 31 December 2025. -/
def regimeInForce (d : Date) : Bool := decide (d ≤ (⟨2025, 12, 31⟩ : Date))

example : regimeInForce ⟨2025, 12, 31⟩ = true ∧ regimeInForce ⟨2026, 1, 1⟩ = false := by decide

end Art398

/-! ## Art. 400 -/
namespace Art400

structure Taxpayer where
  ircResidentOrPE : Bool
  principalCommercialIndustrialAgricultural : Bool
  sme : Bool
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 400 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 1900-01-01). Eligibility for the
incentive in tax period `period` (2021 or 2022), for an eligible joint project. -/
def eligible (t : Taxpayer) (period : Nat) (eligibleProject : Bool) : Bool :=
  t.ircResidentOrPE && t.principalCommercialIndustrialAgricultural && t.sme &&
    (period == 2021 || period == 2022) && eligibleProject

/-- Source: Lei 75-B/2020 [decreto] art. 400 n.º 1 (vigor 1900-01-01). Amount deductible for eligible expenses
(110 %, rounded down). -/
def deductible (t : Taxpayer) (period : Nat) (proj : Bool) (expenses : Nat) : Nat :=
  if eligible t period proj then expenses * 110 / 100 else expenses

/-- Source: Lei 75-B/2020 [decreto] art. 400 n.º 8 (vigor 1900-01-01). The total incentive on n.º 5 and 6 expenses,
with other State aid, does not exceed 50 % of the eligible expenses. -/
def withinAidCeiling (incentive otherAid eligibleExpenses : Nat) : Bool :=
  decide ((incentive + otherAid) * 2 ≤ eligibleExpenses)

theorem deductible_ge (t p j e) : e ≤ deductible t p j e := by
  unfold deductible; split <;> omega

/-- The condition "quando estejam em causa ... PME" of n.º 8 always holds for an eligible taxpayer (n.º 2). -/
theorem n8_condition_redundant (t p j) (h : eligible t p j = true) : t.sme = true := by
  simp [eligible] at h; exact h.1.1.2

end Art400

/-! ## Art. 403 -/
namespace Art403

structure Employer where
  seatOrPEInPortugal : Bool
  principalCommercialIndustrialAgricultural : Bool
  sme : Bool
  netResult2020Positive : Bool
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 403 n.º 1 e n.º 2 (vigor 1900-01-01). Entities subject to the regime. -/
def subject (e : Employer) : Bool :=
  e.seatOrPEInPortugal && e.principalCommercialIndustrialAgricultural && !e.sme && e.netResult2020Positive

/-- Source: Lei 75-B/2020 [decreto] art. 403 n.º 3 e n.º 5 (vigor 1900-01-01). Employment level kept: 2021 average
head-count (counted per n.º 5) at least the level on 1 October 2020. -/
def levelKept (avg2021 levelOct2020 : Nat) : Bool := decide (levelOct2020 ≤ avg2021)

/-- Source: Lei 75-B/2020 [decreto] art. 403 n.º 1, n.º 3 e n.º 6 (vigor 1900-01-01). Access to the n.º 6 supports
(State-guaranteed credit lines, EBF 41.º-A, RFAI, SIFIDE II, contractual benefits, CFEI II) in 2021. -/
def access (e : Employer) (avg2021 levelOct2020 : Nat) : Bool :=
  !subject e || levelKept avg2021 levelOct2020

/-- Source: Lei 75-B/2020 [decreto] art. 403 n.º 4 e n.º 8 (vigor 1900-01-01). A subject entity that received support
must cease it and restore the amounts if it dismissed (collective, extinction of post, unsuitability) or started such
procedures by the end of 2021, or failed a quarterly level check. -/
def mustRestore (e : Employer) (receivedSupport prohibitedDismissal quarterlyBreach : Bool) : Bool :=
  subject e && receivedSupport && (prohibitedDismissal || quarterlyBreach)

theorem sme_never_affected (e : Employer) (h : e.sme = true) (a l rs pd qb) :
    access e a l = true ∧ mustRestore e rs pd qb = false := by
  simp [access, mustRestore, subject, h]

end Art403

/-! ## Art. 404 -/
namespace Art404

/-- Source: Lei 75-B/2020 [decreto] art. 404 n.º 3 a) e n.º 10 (vigor 1900-01-01). SAF-T accounting majoration
(percent of expenses): 120 % if implementation is finished by the end of the 2021 tax period. -/
def saftPct (sme : Bool) (doneBy2021End : Bool) : Nat := if sme && doneBy2021End then 120 else 100

/-- The code is on all documents by `limit` (`none`: never). -/
def onAllBy (completion : Option Date) (limit : Date) : Bool :=
  completion.any fun c => decide (c ≤ limit)

/-- QR code / ATCUD majoration, by the dates from which each code is on all documents: 140 % (QR by
the end of Q1 2021), 130 % (QR by the end of S1 2021), 120 % (both codes from 1 January 2022).

Source: Lei 75-B/2020 [decreto] art. 404 n.º 3 b), n.º 4 e n.º 10 (vigor 1900-01-01). -/
def qrPct (sme : Bool) (qr atcud : Option Date) : Nat :=
  if !sme then 100
  else if onAllBy qr ⟨2021, 3, 31⟩ then 140
  else if onAllBy qr ⟨2021, 6, 30⟩ then 130
  else if onAllBy qr ⟨2022, 1, 1⟩ && onAllBy atcud ⟨2022, 1, 1⟩ then 120
  else 100

/-- QR code from 15 March 2021 and ATCUD from 1 January 2022 give 140 %; in the other reading, with
the later date for both, 120 %. -/
example : qrPct true (some ⟨2021, 3, 15⟩) (some ⟨2022, 1, 1⟩) = 140 ∧
    qrPct true (some ⟨2022, 1, 1⟩) (some ⟨2022, 1, 1⟩) = 120 := by
  decide

/-- The periods of n.os 3 and 4 in which the expenses are incurred. -/
inductive Benefit404 where
  /-- n.º 3 a), with the last day of the 2021 tax period. -/
  | saft (taxPeriodEnd : Date)
  /-- n.º 3 b). -/
  | codes2022
  /-- n.º 4 a). -/
  | qrQ1
  /-- n.º 4 b). -/
  | qrS1

/-- Last day of the period of each benefit. -/
def periodEnd : Benefit404 → Date
  | .saft e => e
  | .codes2022 => ⟨2021, 12, 31⟩
  | .qrQ1 => ⟨2021, 3, 31⟩
  | .qrS1 => ⟨2021, 6, 30⟩

/-- An expense counts if incurred from 1 January 2020 to the end of the period of the benefit.

Source: Lei 75-B/2020 [decreto] art. 404 n.º 3, n.º 4, n.º 6 (vigor 1900-01-01). -/
def expenseCounts (b : Benefit404) (incurred : Date) : Bool :=
  decide ((⟨2020, 1, 1⟩ : Date) ≤ incurred) && decide (incurred ≤ periodEnd b)

example : expenseCounts .codes2022 ⟨2025, 1, 1⟩ = false ∧
    [⟨2021, 3, 31⟩, ⟨2021, 4, 1⟩].map (expenseCounts .qrQ1) = [true, false] := by
  decide

/-- Source: Lei 75-B/2020 [decreto] art. 404 n.º 8 (vigor 1900-01-01). Claw-back when implementation fails: the
majoration already taken, plus 5 % of it (rounded down). -/
def clawBack (expenses pct : Nat) : Nat :=
  let maj := expenses * (pct - 100) / 100
  maj + maj * 5 / 100

/-- Earlier completion never yields a smaller majoration. -/
theorem qr_monotone (c1 c2 : Date) (a : Option Date) (h : c1 ≤ c2) :
    qrPct true (some c2) a ≤ qrPct true (some c1) a := by
  rw [le_iff_key] at h
  unfold qrPct
  generalize onAllBy a ⟨2022, 1, 1⟩ = codes
  cases codes <;>
    simp only [onAllBy, Option.any_some, Bool.and_true, Bool.and_false, decide_eq_true_eq,
      le_iff_key] <;>
    repeat' split
  all_goals omega

theorem non_sme_nothing (q a) : qrPct false q a = 100 := rfl

example : clawBack 10000 140 = 4200 := by decide

end Art404

/-! ## Art. 405 -/
namespace Art405

/-- Source: Lei 75-B/2020 [decreto] art. 405 n.º 1 e n.º 2 (vigor 1900-01-01). Balance accumulated in a quarter: the
whole VAT on invoices in accommodation, culture and restaurants communicated to the AT. -/
def accumulated (vatInSectors : List Nat) : Nat := vatInSectors.foldl (· + ·) 0

/-- Source: Lei 75-B/2020 [decreto] art. 405 n.º 1 e n.º 3 (vigor 1900-01-01). Immediate discount on a purchase in
quarter `q`, from the balance accumulated in quarter `earned`; usable only in the following quarter. -/
def discount (earned q balance price : Nat) : Nat := if q = earned + 1 then min balance price else 0

/-- Source: Lei 75-B/2020 [decreto] art. 405 n.º 10 (vigor 1900-01-01). VAT left for the IRS deductions of
arts. 78.º-B and 78.º-F: VAT used in the IVAucher does not count. -/
def vatForIrsDeduction (vat used : Nat) : Nat := vat - used

theorem discount_bounded (e q b p) : discount e q b p ≤ b ∧ discount e q b p ≤ p := by
  unfold discount; split <;> omega

theorem no_double_benefit (vat used : Nat) (h : used ≤ vat) : vatForIrsDeduction vat used + used = vat := by
  unfold vatForIrsDeduction; omega

end Art405

/-! ## Art. 407 -/
namespace Art407

inductive Fuel | gasoline | roadDiesel | colouredDiesel
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 407 n.º 1 (vigor 1900-01-01). Surcharge in 10⁻⁴ € per litre: 0,007 € for
gasoline, 0,0035 € for road and coloured diesel. -/
def surcharge : Fuel → Nat
  | .gasoline => 70
  | _ => 35

/-- Source: Lei 75-B/2020 [decreto] art. 407 n.º 3 (vigor 1900-01-01). AT retention: 3 % of the surcharge product. -/
def retention (product : Nat) : Nat := product * 3 / 100

/-- Source: Lei 75-B/2020 [decreto] art. 407 n.º 1 e n.º 3 (vigor 1900-01-01). Transfer (cents) to the DL 63/2004
fund: the product net of retention, at most 30 000 000 € a year. -/
def fundTransfer (product : Nat) : Nat := min (product - retention product) 3000000000

theorem fund_capped (p : Nat) : fundTransfer p ≤ 3000000000 := by unfold fundTransfer; omega

theorem gasoline_double (f : Fuel) (h : f ≠ .gasoline) : surcharge .gasoline = 2 * surcharge f := by
  cases f <;> simp_all [surcharge]

end Art407

/-! ## Art. 417 -/
namespace Art417

/-- Source: Lei 75-B/2020 [decreto] art. 417 n.º 1 e n.º 5 (vigor 1900-01-01). Cost for IRC / IRS category B of a
donation to Fundação JMJ-Lisboa 2023: 140 % while the regime lasts (until the end of the event, a parameter). -/
def costAllowed (donation : Nat) (d eventEnd : Date) : Nat :=
  if d ≤ eventEnd then donation * 140 / 100 else 0

/-- Source: Lei 75-B/2020 [decreto] art. 417 n.º 2 e n.º 5 (vigor 1900-01-01). IRS deduction of 30 % for resident
individuals, if not booked as an expense. -/
def irsDeduction (donation : Nat) (resident bookedAsCost : Bool) (d eventEnd : Date) : Nat :=
  if resident && !bookedAsCost && decide (d ≤ eventEnd) then donation * 30 / 100 else 0

theorem no_double (don r d e) : irsDeduction don r true d e = 0 := by simp [irsDeduction]

end Art417

/-! ## Art. 418 -/
namespace Art418

structure Request where
  voluntaryPeriodRunning : Bool
  situationRegularised : Bool
  /-- cents -/
  amount : Nat
  catBOrSme : Bool
  date : Date
  deriving Repr

/-- Source: Lei 75-B/2020 [decreto] art. 418 n.º 1 (vigor 1900-01-01). Conditions a) to d), request in 2021, amount
below 15 000 €. -/
def eligible (r : Request) : Bool :=
  r.date.y == 2021 && r.voluntaryPeriodRunning && r.situationRegularised && decide (r.amount < 1500000) && r.catBOrSme

/-- Source: Lei 75-B/2020 [decreto] art. 418 n.º 3 (vigor 1900-01-01). Compensatory interest and other charges
during the plan reduced by 50 % (rounded down). -/
def chargesDue (charges : Nat) : Nat := charges - charges / 2

/-- First day of the month after `d`. -/
def nextMonth (d : Date) : Nat × Nat := if d.m = 12 then (d.y + 1, 1) else (d.y, d.m + 1)

/-- First business day of month `(y, m)` in the national calendar; day 1 if none is found. -/
def firstBizDay (y m : Nat) : Date :=
  ⟨y, m, ((List.range 31).find?
    (fun i => calendario.biz (Date.toDays ⟨y, m, i + 1⟩))).getD 0 + 1⟩

/-- Source: Lei 75-B/2020 [decreto] art. 418 n.º 5 (vigor 1900-01-01). First instalment: first business day of the
month after the deferral (which the AT must give within 10 calendar days of the request). -/
def firstInstalment (deferral : Date) : Date :=
  firstBizDay (nextMonth deferral).1 (nextMonth deferral).2

/-- Source: Lei 75-B/2020 [decreto] art. 418 n.º 6 (vigor 1900-01-01). Last instalment by 31 December 2021. -/
def lastDate : Date := passaFim ⟨2021, 12, 31⟩

/-- Source: Lei 75-B/2020 [decreto] art. 418 n.º 5 e n.º 6 (vigor 1900-01-01). A plan is feasible iff its first
instalment is not after the final date. -/
def feasible (deferral : Date) : Bool := decide (firstInstalment deferral ≤ lastDate)

/-- Finding that depends on the reading: any deferral in December 2021 puts the first instalment in
2022, after the final date of n.º 6. If n.º 6 is a limit of the benefit itself, which closes the
requests before December, there is no defect. -/
theorem december_request_impossible (d : Date) (hy : d.y = 2021) (hm : d.m = 12) :
    feasible d = false := by
  have hl : lastDate = ⟨2021, 12, 31⟩ := by decide +kernel
  simp only [feasible, firstInstalment, nextMonth, hm, if_true, firstBizDay, hy, hl,
    decide_eq_false_iff_not, le_iff_key, Date.key]
  omega

/-- Same dependence on the reading as `december_request_impossible`: from 1 December 2021 on
(deferral dates with a day ≤ 31), no plan is feasible, although n.º 1 speaks of the year 2021. -/
theorem no_plan_after_november (d : Date) (hd : d.d ≤ 31)
    (h : (⟨2021, 12, 1⟩ : Date) ≤ d) : feasible d = false := by
  have hl : lastDate = ⟨2021, 12, 31⟩ := by decide +kernel
  rw [le_iff_key] at h
  simp only [Date.key] at h
  simp only [feasible, firstInstalment, nextMonth, firstBizDay, decide_eq_false_iff_not, le_iff_key,
    hl, Date.key]
  split <;> simp <;> omega

/-- A deferral in November 2021 still works: 1 December is a holiday, so the first instalment is
due on 2 December. -/
example : firstInstalment ⟨2021, 11, 30⟩ = ⟨2021, 12, 2⟩ ∧ feasible ⟨2021, 11, 30⟩ = true := by
  decide +kernel

end Art418

/-! ## Art. 419 -/
namespace Art419

/-- Source: Lei 75-B/2020 [decreto] art. 419 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Instalments may be requested
once the voluntary payment period has expired (with or without enforcement proceedings); requests made in 2021 are
exempt from CPPT art. 196 n.º 3 to 7. -/
def mayRequest (voluntaryExpired : Bool) : Bool := voluntaryExpired

def cppt196Waived (voluntaryExpired : Bool) (request : Date) : Bool := voluntaryExpired && request.y == 2021

/-- Source: Lei 75-B/2020 [decreto] art. 419 n.º 4 e n.º 5 (vigor 1900-01-01). Tacit approval if the AT has not answered
within 30 days of the request.

Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27). The last day passes from a day on
which the services are closed, Saturdays included. -/
def tacitlyApproved (request : Date) (answer : Option Date) (today : Date) : Bool :=
  let deadline := Date.ofDays (roll calendario.opn (request.addDays 30).toDays)
  match answer with
  | some a => decide (deadline < a) && decide (deadline < today)
  | none => decide (deadline < today)

example : tacitlyApproved ⟨2021, 1, 4⟩ none ⟨2021, 2, 4⟩ = true ∧
    tacitlyApproved ⟨2021, 1, 4⟩ (some ⟨2021, 2, 1⟩) ⟨2021, 3, 1⟩ = false := by decide +kernel

/-- Request of 4 February 2021: the 30th day is Saturday, 6 March, so no approval on Monday the
8th. -/
example : [⟨2021, 3, 8⟩, ⟨2021, 3, 9⟩].map (tacitlyApproved ⟨2021, 2, 4⟩ none) =
    [false, true] := by
  decide +kernel

end Art419

end Law.Acts.Lei_75_B_2020.P048
