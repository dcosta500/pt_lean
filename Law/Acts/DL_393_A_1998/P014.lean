import Law.Common
import Law.Prazos.Counting

/-!
# DL 393-A/1998, batch 014: bases of the motorway concession (tolls, caução, fines, resgate, sequestro, rebalancing)

## Articles formalized
* Base LIII (toll exemptions): the six exempt categories with their conditions, the exemption title required except
  for alíneas c) and d), its two-year renewable validity, and the ban on further exemptions unless motivated by the
  motorways' own service *and* previously authorised by the JAE.
* Base LV (operation and maintenance manual): submission within 6 months of signature, tacit approval 60 days after
  presentation (suspended by a request for changes), tacit authorisation of amendments after 20 working days.
* Base LXII (Project Contracts): prior approval on pain of nullity, tacit approval after 20 working days counted from
  receipt of the complete request (suspended by requests for clarification), extinction at the Termo except the
  Financing Contracts.
* Base LXVIII (guarantees): the caução of 500 000 000$00, January reinforcement of 5 % of each lanço's works budget
  for the year, reduction to 1 % of the lanço's reversible tangible fixed assets after entry into service, the
  500 000 000$00 floor, the n.º 7 regime after full entry into service, one month to replenish, and the post-Termo
  windows (in force until one year after the Termo; withdrawable within one year of the Termo).
* Base LXXV (contractual fines): 1 000 000$00 – 20 000 000$00 by gravity; per-day caps by delay band for late entry
  into service, with a 1 000 000 000$00 overall ceiling; 10 working days to pay before the caução may be drawn.
* Base LXXVII (resgate): only in the last five years of the concession and not before one year after notice;
  arbitration after 90 days without agreement; yearly compensation = projected unpaid shareholder flows, net of the
  concessionária's overdue obligations.
* Base LXXVIII (sequestro): the waterfall of revenues during sequestro (service costs, then senior debt service,
  remainder to the concessionária), the shortfall borne by the concessionária, and the option to rescind after more
  than a year of sequestro.
* Base LXXXII (reversion): claims within 11 months of the Termo; seizure of the revenues of the last two years, capped
  at the amount needed, only when the concessionária is unable and the caução insufficient.
* Base LXXXV (financial rebalancing): eligible events (general-law changes excluded), the 0,01 materiality thresholds,
  30-day negotiation before the Base Case default (two of three Key Criteria chosen by the concessionária), the
  2,0 / 2,5 switch, compulsory direct compensation during design and construction, and 30-day notice.
* Base LXXXIX (arbitral tribunal): 20 working days to appoint and defend, 10 working days for the third arbitrator
  (else the President of the STA), decision within six months of constitution.

## Modelling choices and readings
* Money is kept in escudos, as written (`Esc := Int`). Percentages use `Rate` (milli-percent); percentage amounts are
  kept exact in units of 10⁻⁵ escudo (`Esc × Rate`), since the bases do not say how to round.
* Base LXXVIII n.º 8: «por período superior a um ano» is read from date to date (DL 47344/1966
  [anexo] art. 279 c)): from the day after the one on which the year ends.
* Other month-based periods use month indices (`Nat`), day periods day indices, working-day periods
  counts of working days
  elapsed (the calendar of working days is an input).
* Judgment inputs ("interesse público", "gravidade", "devidamente identificados", "impacte significativo") are `Bool`s.
* Base LXVIII n.º 2: two readings of how the initial 500 000 000$00 combines with the per-lanço amounts. Reading A
  adds the lanço amounts to the initial amount; reading B lets the lanço amounts replace it. Under reading A the floor
  of alínea d) can never bind (`caucao_floor_idle_readingA`); under reading B it does (`caucao_floor_binds_readingB`).
  Reading B therefore gives d) a function and is used for `caucao`.
* Base LXXXV ratios are in hundredths (2,0 = 200) and the IRR in milli-percent, so "0,01 pontos" is 1 and
  "0,01 pontos percentuais" is 10.

## Findings
* Base LXVIII n.ºs 1 a) and 6: depends on the reading. The caução «manter-se-á em vigor até um ano
  após a data do Termo da Concessão», and it «poderá ser levantada pela Concessionária dentro do
  prazo de um ano a contar da data do Termo da Concessão».
  - n.º 6 allows the withdrawal at any time within that year: in each of its months the caução must
    stay in force and can be withdrawn (`caucao_withdrawal_conflict`), even while the Concedente can
    still claim (Base LXXXII n.º 5, 11 months) and have the works paid from it (n.º 2)
    (`caucao_withdrawable_before_claim_deadline`).
  - n.º 6 allows the withdrawal only once the year of n.º 1 a) has passed, as the use of the caução
    in Base LXXXII n.ºs 2 and 5 suggests. No defect. No theorem encodes this reading.

## Notes (not findings)
* Base LXVIII n.º 3 refers to fines unpaid «nos termos do n.º 3 da base LXXV»; the non-payment rule is n.º 4 of that
  base (n.º 3 is the hearing). Harmless: the caução use is listed with "nomeadamente".
* Base LXVIII n.º 2 d) floors only the value «determinado nos termos das alíneas anteriores»; the n.º 7 value
  (1 % of gross fixed assets, CPI-updated) has no floor literally and falls below 500 000 000$00 when those assets
  are under 50 000 000 000$00 (`n7_can_fall_below_floor`); not a realistic size for the network, so a note.
* Base LXXV n.º 5 CPI-updates «os valores mínimo e máximo das multas»; whether this reaches the per-day caps and
  the 1 000 000 000$00 ceiling of n.º 2 is not said. Fixed nominal values are modelled; the ceiling is reached on
  day 104 at the maximum per-day rates (`delay_ceiling_reached_day_104`).
* Base LXXVII n.º 4 cites «o número da base IX» with the number missing (drafting slip); the concession end date is
  a parameter.

## Left out
* Base LXII n.º 4 and Base LXXVIII n.ºs 1–4, 7 (responsibility, cure procedure of Base LXXIX), Base
  LXXXV n.ºs 3, 5–6, 9, 11 (negotiation in good faith, contract values, menu of modalities), Base
  LXXXIX n.ºs 5, 6, 8, 9.
-/

namespace Law.Acts.DL_393_A_1998.P014
open Law

/-- Escudos (the 1998 text is in escudos). -/
abbrev Esc := Int

/-! ## Base LIII — toll exemptions -/

/-- Toll-exemption categories of Base LIII n.º 1. -/
inductive ExemptCat where
  | highOffice        -- a) PR, PAR, Government, Presidents of TC/STJ/STA/TdC, PGR
  | gnrPspCommand     -- b) GNR/PSP Command, GNR Traffic Brigade
  | emergency         -- c) firefighters, ambulances, assimilated emergency vehicles
  | militaryColumn    -- d) military / security forces
  | concessionaire    -- e) concessionária's vehicles, or within its activity / in service
  | inspection        -- f) JAE and IGF
  deriving DecidableEq, Repr

/-- Facts about a vehicle and its trip relevant to Base LIII. -/
structure Trip where
  cat : ExemptCat
  dulyIdentified : Bool      -- c) "quando devidamente identificados"
  inColumn : Bool            -- d) "quando em coluna"
  inspectionDuty : Bool      -- f) "no âmbito das suas funções de fiscalização"
  holdsValidTitle : Bool     -- n.º 2 title carried and valid

/-- Source: DL 393-A/1998 [anexo] art. Base LIII n.º 1 (vigor 1900-01-01). Substantive condition of each category. -/
def substantivelyExempt (t : Trip) : Bool :=
  match t.cat with
  | .highOffice | .gnrPspCommand | .concessionaire => true
  | .emergency => t.dulyIdentified
  | .militaryColumn => t.inColumn
  | .inspection => t.inspectionDuty

/-- Source: DL 393-A/1998 [anexo] art. Base LIII n.º 2 (vigor 1900-01-01). Title required except for alíneas c), d). -/
def titleRequired (c : ExemptCat) : Bool :=
  match c with
  | .emergency | .militaryColumn => false
  | _ => true

/-- Source: DL 393-A/1998 [anexo] art. Base LIII n.ºs 1-2 (vigor 1900-01-01). The vehicle passes toll-free. -/
def exempt (t : Trip) : Bool :=
  substantivelyExempt t && (!titleRequired t.cat || t.holdsValidTitle)

/-- Source: DL 393-A/1998 [anexo] art. Base LIII n.º 3 (vigor 1900-01-01). Title valid 24 months from issue
(renewable: a renewal is a new issue month). -/
def titleValid (issuedMonth nowMonth : Nat) : Bool :=
  issuedMonth ≤ nowMonth && nowMonth < issuedMonth + 24

/-- Source: DL 393-A/1998 [anexo] art. Base LIII n.º 4 (vigor 1900-01-01). An exemption outside n.º 1 is lawful only
for reasons inherent in the motorways' own service and with prior JAE authorisation. -/
def extraExemptionLawful (ownServiceReason priorJaeAuth : Bool) : Bool :=
  ownServiceReason && priorJaeAuth

/-- Emergency and military-column vehicles never need a title: their exemption turns only on the condition. -/
theorem no_title_needed_c_d (t : Trip) (h : t.cat = .emergency ∨ t.cat = .militaryColumn) :
    exempt t = substantivelyExempt t := by
  rcases h with h | h <;> simp [exempt, titleRequired, h]

/-- Every other category loses the exemption without a title, whatever its status. -/
theorem title_needed_others (t : Trip) (h1 : t.cat ≠ .emergency) (h2 : t.cat ≠ .militaryColumn)
    (hn : t.holdsValidTitle = false) : exempt t = false := by
  cases hc : t.cat <;> simp_all [exempt, titleRequired]

/-! ## Base LV — operation and maintenance manual -/

/-- Source: DL 393-A/1998 [anexo] art. Base LV n.º 1 (vigor 1900-01-01). Manual submitted within 6 months of
signature (month indices). -/
def manualOnTime (signMonth submitMonth : Nat) : Bool := submitMonth ≤ signMonth + 6

/-- Source: DL 393-A/1998 [anexo] art. Base LV n.º 2 (vigor 1900-01-01). Tacit approval: 60 days of running time
after presentation with no change requested; days during which a change request is pending do not count. -/
def manualTacitlyApproved (runningDaysWithoutRequest : Nat) (changeRequestedWithinPeriod : Bool) : Bool :=
  !changeRequestedWithinPeriod && 60 ≤ runningDaysWithoutRequest

/-- Source: DL 393-A/1998 [anexo] art. Base LV n.º 3 (vigor 1900-01-01). Amendment authorised expressly, or tacitly
when not refused within 20 working days. -/
def manualAmendmentAuthorised (express refused : Bool) (workingDaysElapsed : Nat) : Bool :=
  express || (!refused && 20 ≤ workingDaysElapsed)

/-! ## Base LXII — Project Contracts -/

/-- Source: DL 393-A/1998 [anexo] art. Base LXII n.ºs 2-3 (vigor 1900-01-01). Approval of a change to a Project
Contract: express, or tacit after 20 working days from receipt of the complete request, not counting days during which
a clarification request is pending. -/
def projectApproval (express requestComplete : Bool) (workingDaysNotSuspended : Nat) : Bool :=
  express || (requestComplete && 20 ≤ workingDaysNotSuspended)

/-- Source: DL 393-A/1998 [anexo] art. Base LXII n.º 1 (vigor 1900-01-01). The act is null without prior approval. -/
def projectActValid (approvedBeforeAct : Bool) : Bool := approvedBeforeAct

/-- Kinds of Project Contracts relevant to the Termo. -/
inductive ProjectContract where
  | financing
  | other
  deriving DecidableEq, Repr

/-- Source: DL 393-A/1998 [anexo] art. Base LXII n.º 5 (vigor 1900-01-01). At the Termo every Project Contract is
extinguished except the Financing Contracts (Direct Agreement and Bases LXXVII n.º 2 / LXXX reserved). -/
def survivesTermo (c : ProjectContract) : Bool := c == .financing

/-- An incomplete request never becomes tacitly approved, however long the Concedente waits. -/
theorem incomplete_never_tacit (n : Nat) : projectApproval false false n = false := rfl

/-! ## Base LXVIII — guarantees (caução) -/

/-- Source: DL 393-A/1998 [anexo] art. Base LXVIII n.º 2 a) and d) (vigor 1900-01-01). Initial caução and floor. -/
def caucaoFloor : Esc := 500000000

/-- Units: 10⁻⁵ escudo, so that percentages stay exact. -/
def unit : Int := 100000

/-- State of a lanço for the caução. -/
inductive Lanco where
  /-- under construction; the list holds the works budget of each January reinforcement made so far -/
  | building (yearlyBudgets : List Esc)
  /-- in service; reversible tangible fixed assets per the quarterly trial balance -/
  | inService (fixedAssets : Esc)
  deriving Repr

/-- Source: DL 393-A/1998 [anexo] art. Base LXVIII n.º 2 b) c) (vigor 1900-01-01). Amount of caução attributable to
a lanço, in 10⁻⁵ escudo: 5 % of each year's works budget while building; 1 % of fixed assets once in service. -/
def lancoAmount : Lanco → Int
  | .building bs => (bs.map (fun b => scaled b 5000)).foldl (· + ·) 0
  | .inService v => scaled v 1000

/-- Sum of the lanço amounts. -/
def lancoTotal (ls : List Lanco) : Int := (ls.map lancoAmount).foldl (· + ·) 0

/-- Source: DL 393-A/1998 [anexo] art. Base LXVIII n.º 2 (vigor 1900-01-01). Reading A: lanço amounts are added to
the initial 500 000 000$00; floored by d). In 10⁻⁵ escudo. -/
def caucaoReadingA (ls : List Lanco) : Int := max (caucaoFloor * unit) (caucaoFloor * unit + lancoTotal ls)

/-- Source: DL 393-A/1998 [anexo] art. Base LXVIII n.º 2 (vigor 1900-01-01). Reading B (used): lanço amounts replace
the initial amount, never below the floor of d). In 10⁻⁵ escudo. -/
def caucao (ls : List Lanco) : Int := max (caucaoFloor * unit) (lancoTotal ls)

/-- Source: DL 393-A/1998 [anexo] art. Base LXVIII n.º 7 (vigor 1900-01-01). From the year after full entry into
service: 1 % of the gross reversible fixed assets, CPI-updated yearly (`cpiNum/cpiDen`). In 10⁻⁵ escudo (before the
CPI division, which the text does not round). -/
def caucaoN7 (grossAssets : Esc) (cpiNum cpiDen : Int) : Int × Int := (scaled grossAssets 1000 * cpiNum, cpiDen)

/-- Source: DL 393-A/1998 [anexo] art. Base LXVIII n.º 4 (vigor 1900-01-01). Replenishment due within one month of
each use (month indices). -/
def replenishedOnTime (useMonth replenishMonth : Nat) : Bool := replenishMonth ≤ useMonth + 1

/-- Source: DL 393-A/1998 [anexo] art. Base LXVIII n.º 1 a) (vigor 1900-01-01). The caução must still be in force
in month `m`, for a Termo in month `termo`. -/
def mustRemainInForce (termo m : Nat) : Bool := m ≤ termo + 12

/-- Source: DL 393-A/1998 [anexo] art. Base LXVIII n.º 6 (vigor 1900-01-01). The concessionária may lift the caução
in month `m` (literal reading: any time within one year of the Termo). -/
def mayWithdraw (termo m : Nat) : Bool := termo ≤ m && m ≤ termo + 12

/-- Source: DL 393-A/1998 [anexo] art. Base LXVIII n.º 3 (vigor 1900-01-01). The Concedente may draw on the caução
on any breach (unpaid fines, unpaid insurance premiums, Base LXXXII works). -/
def mayDrawCaucao (breach : Bool) : Bool := breach

/-- Under reading A the floor of n.º 2 d) can never bind: it is dead text. -/
theorem caucao_floor_idle_readingA (ls : List Lanco) (h : 0 ≤ lancoTotal ls) :
    caucaoReadingA ls = caucaoFloor * unit + lancoTotal ls := by
  unfold caucaoReadingA; omega

/-- Under reading B the floor binds, e.g. one lanço in service with 10 000 000 000$00 of assets (1 % = 100 000 000$00). -/
theorem caucao_floor_binds_readingB :
    caucao [.inService 10000000000] = caucaoFloor * unit ∧
    lancoTotal [.inService 10000000000] < caucaoFloor * unit := by
  decide

/-- The caução is never below 500 000 000$00 under n.º 2. -/
theorem caucao_ge_floor (ls : List Lanco) : caucaoFloor * unit ≤ caucao ls := by
  unfold caucao; exact Int.le_max_left _ _

/-- Note: n.º 7 is not floored; with 40 000 000 000$00 of assets and no CPI change the caução is 400 000 000$00. -/
theorem n7_can_fall_below_floor : (caucaoN7 40000000000 1 1).1 < caucaoFloor * unit := by decide

/-- Finding that depends on the reading: if n.º 6 allows the withdrawal at any time within the year
after the Termo, in each of its months the caução must stay in force (n.º 1 a)) and can be
withdrawn. If n.º 6 allows it only once that year has passed, there is no defect. -/
theorem caucao_withdrawal_conflict (termo m : Nat) (h1 : termo ≤ m) (h2 : m ≤ termo + 12) :
    mustRemainInForce termo m = true ∧ mayWithdraw termo m = true := by
  simp [mustRemainInForce, mayWithdraw]; omega

/-! ## Base LXXV — contractual fines -/

/-- Source: DL 393-A/1998 [anexo] art. Base LXXV n.º 1 (vigor 1900-01-01). Fine bounds (escudos, before CPI update). -/
def fineMin : Esc := 1000000
/-- Source: DL 393-A/1998 [anexo] art. Base LXXV n.º 1 (vigor 1900-01-01). Maximum fine by gravity. -/
def fineMax : Esc := 20000000

/-- Source: DL 393-A/1998 [anexo] art. Base LXXV n.º 1 (vigor 1900-01-01). A fine is within the frame. -/
def fineInFrame (f : Esc) : Bool := fineMin ≤ f && f ≤ fineMax

/-- Source: DL 393-A/1998 [anexo] art. Base LXXV n.º 2 a)-e) (vigor 1900-01-01). Cap per day for the `d`-th day of
delay in entry into service (d ≥ 1). -/
def delayDayCap (d : Nat) : Esc :=
  if d ≤ 15 then 3000000
  else if d ≤ 30 then 5000000
  else if d ≤ 60 then 10000000
  else if d ≤ 90 then 12500000
  else 15000000

/-- Source: DL 393-A/1998 [anexo] art. Base LXXV n.º 2 (vigor 1900-01-01). Overall ceiling for delay fines. -/
def delayCeiling : Esc := 1000000000

/-- Maximum cumulative delay fine for `n` days, uncapped. -/
def delayUncapped : Nat → Esc
  | 0 => 0
  | n + 1 => delayUncapped n + delayDayCap (n + 1)

/-- Source: DL 393-A/1998 [anexo] art. Base LXXV n.º 2 (vigor 1900-01-01). Maximum cumulative delay fine after `n`
days of delay: sum of the daily caps, never above the ceiling. -/
def delayMaxTotal (n : Nat) : Esc := min delayCeiling (delayUncapped n)

/-- Source: DL 393-A/1998 [anexo] art. Base LXXV n.ºs 1-2 (vigor 1900-01-01). A daily delay fine is lawful: within
the general minimum and the band cap. -/
def delayDayFineLawful (d : Nat) (f : Esc) : Bool := fineMin ≤ f && f ≤ delayDayCap d

/-- Source: DL 393-A/1998 [anexo] art. Base LXXV n.º 4 (vigor 1900-01-01). After 10 working days unpaid from the
fixing, the Concedente may draw the fine from the caução. -/
def fineDrawableFromCaucao (paid : Bool) (workingDaysSinceFixing : Nat) : Bool :=
  !paid && 10 < workingDaysSinceFixing

/-- The per-day caps never decrease with the length of delay. -/
theorem delayDayCap_mono (a b : Nat) (h : a ≤ b) : delayDayCap a ≤ delayDayCap b := by
  unfold delayDayCap
  repeat' split
  all_goals first | decide | omega

/-- Every per-day cap lies inside the general frame of n.º 1. -/
theorem delayDayCap_in_frame (d : Nat) : fineInFrame (delayDayCap d) = true := by
  unfold delayDayCap fineInFrame fineMin fineMax
  repeat' split
  all_goals decide

/-- At the maximum daily rates the 1 000 000 000$00 ceiling is first reached on day 104
(795 000 000$00 after 90 days). -/
theorem delay_ceiling_reached_day_104 :
    delayUncapped 90 = 795000000 ∧ delayUncapped 103 < delayCeiling ∧ delayCeiling ≤ delayUncapped 104 := by
  decide +kernel

/-! ## Base LXXVII — resgate -/

/-- Source: DL 393-A/1998 [anexo] art. Base LXXVII n.º 1 (vigor 1900-01-01). Resgate taking effect in month `r` is
lawful: public interest, within the last 60 months of the concession (ending month `endM`), at least 12 months after
the notice. -/
def resgateLawful (publicInterest : Bool) (endM noticeM r : Nat) : Bool :=
  publicInterest && endM ≤ r + 60 && r < endM && noticeM + 12 ≤ r

/-- Source: DL 393-A/1998 [anexo] art. Base LXXVII n.º 5 (vigor 1900-01-01). Arbitration open 90 days after notice
with no agreement on the compensation (or no acceptance of the projections). -/
def resgateArbitrationOpen (daysSinceNotice : Nat) (agreed : Bool) : Bool := !agreed && 90 < daysSinceNotice

/-- Source: DL 393-A/1998 [anexo] art. Base LXXVII n.º 4 (vigor 1900-01-01). Compensation for one year: projected but
unpaid repayments, remunerations and other shareholder cash-flows of that year; the total is net of the
concessionária's obligations overdue and unperformed at the resgate. -/
def resgateCompensation (yearlyProjected : List Esc) (overdue : Esc) : Esc :=
  yearlyProjected.foldl (· + ·) 0 - overdue

/-- A notice given in the last year of the concession can never lead to a lawful resgate. -/
theorem late_notice_useless (pi : Bool) (endM noticeM r : Nat) (h : endM < noticeM + 12) :
    resgateLawful pi endM noticeM r = false := by
  simp [resgateLawful]; omega

/-! ## Base LXXVIII — sequestro -/

/-- Outcome of the revenue waterfall during sequestro. -/
structure Waterfall where
  toCosts : Esc
  toDebt : Esc
  toConcessionaire : Esc
  shortfallOwed : Esc
  deriving Repr

/-- Source: DL 393-A/1998 [anexo] art. Base LXXVIII n.ºs 5-6 (vigor 1900-01-01). Revenues go first to service and
restoration costs, then to debt service under the Financing Contracts, remainder to the concessionária; if revenues do
not cover the costs, the concessionária owes the difference. -/
def sequestroWaterfall (revenue costs debt : Esc) : Waterfall :=
  let c := min revenue costs
  let r1 := revenue - c
  let d := min r1 debt
  { toCosts := c, toDebt := d, toConcessionaire := r1 - d, shortfallOwed := costs - c }

/-- Source: DL 393-A/1998 [anexo] art. Base LXXVIII n.º 8 (vigor 1900-01-01). The concessionária may rescind if the
sequestro lasts more than one year.

`today` is the day the sequestro ended, or the current day while it lasts. -/
def mayRescindForSequestro (sequestroSince today : Date) : Bool :=
  decide (Law.Prazos.addMonths sequestroSince 12 < today)

/-- Sequestro since 10 January 2025: the option arises on 11 January 2026. -/
example : [10, 11].map (fun d => mayRescindForSequestro ⟨2025, 1, 10⟩ ⟨2026, 1, d⟩) =
    [false, true] := by
  decide

/-- The waterfall distributes exactly the revenue, never pays the concessionária a negative remainder, and the
shortfall is never negative. -/
theorem waterfall_conserves (rev costs debt : Esc) :
    let w := sequestroWaterfall rev costs debt
    w.toCosts + w.toDebt + w.toConcessionaire = rev ∧ 0 ≤ w.toConcessionaire ∧ 0 ≤ w.shortfallOwed := by
  simp only [sequestroWaterfall, Esc] at *; omega

/-- Debt service gets nothing until the costs are covered in full. -/
theorem debt_after_costs (rev costs debt : Esc) (h : rev ≤ costs) :
    (sequestroWaterfall rev costs debt).toDebt ≤ 0 := by
  simp only [sequestroWaterfall, Esc] at *; omega

/-! ## Base LXXXII — reversion of assets -/

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXII n.º 5 (vigor 1900-01-01). Concedente's claims on the state of the
assets are in time if presented within 11 months of the Termo. -/
def reversionClaimInTime (termo m : Nat) : Bool := m ≤ termo + 11

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXII n.º 3 (vigor 1900-01-01). Revenues of the last two years the
Concedente may require: only if the concessionária is unable to comply and the caução is insufficient, capped at the
amount needed for the works. -/
def revenueSeizable (unable : Bool) (caucaoAvail worksCost revenueLastTwoYears : Esc) : Esc :=
  if unable && caucaoAvail < worksCost then min revenueLastTwoYears (worksCost - caucaoAvail) else 0

/-- The seizure never exceeds the gap left by the caução. -/
theorem seizure_le_gap (u : Bool) (c w r : Esc) (hr : 0 ≤ r) :
    revenueSeizable u c w r ≤ max 0 (w - c) := by
  unfold revenueSeizable; simp only [Esc] at *; split <;> omega

/-- The same finding, under the same reading of Base LXVIII n.º 6: the concessionária may lift the
caução in the very month of the Termo, while the Concedente still has 11 months to claim on the
state of the assets, the works being paid from the caução. -/
theorem caucao_withdrawable_before_claim_deadline (termo : Nat) :
    mayWithdraw termo termo = true ∧ reversionClaimInTime termo (termo + 11) = true := by
  simp [mayWithdraw, reversionClaimInTime]

/-! ## Base LXXXV — financial rebalancing -/

/-- Events of Base LXXXV n.º 1. -/
inductive RebalEvent where
  | unilateralModification (costUpOrRevenueDown : Bool)
  | forceMajeure (contractResolved : Bool)
  | specificLegislation (significantDirectImpact : Bool)
  | generalLawChange
  | expresslyProvided
  deriving Repr

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXV n.ºs 1-2 (vigor 1900-01-01). Eligible event. -/
def eligibleEvent : RebalEvent → Bool
  | .unilateralModification x => x
  | .forceMajeure resolved => !resolved
  | .specificLegislation x => x
  | .generalLawChange => false
  | .expresslyProvided => true

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXV n.º 8 (vigor 1900-01-01). Materiality: a cover ratio (hundredths)
falls by more than 0,01, or the shareholder IRR (milli-percent) by more than 0,01 percentage points. -/
def material (adscrDrop llcrDrop : Int) (irrDrop : Rate) : Bool :=
  1 < adscrDrop || 1 < llcrDrop || 10 < irrDrop

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXV n.º 12 (vigor 1900-01-01). Notice within 30 days of the event. -/
def notifiedInTime (daysAfterEvent : Nat) : Bool := daysAfterEvent ≤ 30

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXV n.ºs 1, 8, 12 (vigor 1900-01-01). Right to rebalancing. -/
def rebalancingDue (e : RebalEvent) (adscrDrop llcrDrop : Int) (irrDrop : Rate) (noticeDays : Nat) : Bool :=
  eligibleEvent e && material adscrDrop llcrDrop irrDrop && notifiedInTime noticeDays

/-- Key Criteria of n.º 5. -/
inductive KeyCriterion where
  | adscr | llcr | irr
  deriving DecidableEq, Repr

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXV n.ºs 4, 7 (vigor 1900-01-01). Criteria restored by default after
30 days without agreement: the two chosen by the concessionária; once ADSCR ≥ 2,0 and LLCR ≥ 2,5, those two, provided
the IRR is restored and subordinated debt and dividends are secured. `none` = still negotiating (or condition of
n.º 7 unmet and no valid choice). -/
def defaultCriteria (daysNegotiating : Nat) (choice : KeyCriterion × KeyCriterion)
    (adscr llcr : Int) (irrAndSubDebtSecured : Bool) : Option (KeyCriterion × KeyCriterion) :=
  if daysNegotiating ≤ 30 then none
  else if 200 ≤ adscr && 250 ≤ llcr && irrAndSubDebtSecured then some (.adscr, .llcr)
  else if choice.1 ≠ choice.2 then some choice
  else none

/-- Modalities of n.º 9. -/
inductive Modality where
  | tollIncrease | directCompensation | termExtension | combination
  deriving DecidableEq, Repr

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXV n.ºs 9-10 (vigor 1900-01-01). During design and construction only
direct compensation is admissible; afterwards any agreed modality. -/
def modalityAdmissible (inConstruction : Bool) (m : Modality) : Bool :=
  !inConstruction || m == .directCompensation

/-- A drop of exactly 0,01 is not material: the threshold is strict. -/
theorem drop_of_exactly_001_immaterial : material 1 1 10 = false := rfl

/-- A change in general (e.g. tax or environmental) law never gives a right to rebalancing. -/
theorem general_law_never (a l : Int) (i : Rate) (n : Nat) :
    rebalancingDue .generalLawChange a l i n = false := rfl

/-! ## Base LXXXIX — arbitral tribunal -/

/-- Who appoints the third arbitrator. -/
inductive ThirdAppointer where
  | partyArbitrators
  | presidentSTA
  deriving DecidableEq, Repr

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXIX n.º 3 (vigor 1900-01-01). The two arbitrators appoint the third
within 10 working days of the second appointment; otherwise the President of the STA does. -/
def thirdAppointer (agreedWithinWorkingDays : Option Nat) : ThirdAppointer :=
  match agreedWithinWorkingDays with
  | some d => if d ≤ 10 then .partyArbitrators else .presidentSTA
  | none => .presidentSTA

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXIX n.º 2 (vigor 1900-01-01). The respondent appoints and defends
within 20 working days of receiving the request. -/
def respondentInTime (workingDays : Nat) : Bool := workingDays ≤ 20

/-- Source: DL 393-A/1998 [anexo] art. Base LXXXIX n.ºs 1, 4, 7 (vigor 1900-01-01). Three arbitrators; the decision is
due within 6 months of constitution (third arbitrator's acceptance communicated). -/
def decisionInTime (constitutedMonth decisionMonth : Nat) : Bool := decisionMonth ≤ constitutedMonth + 6

/-- A late agreement between the party arbitrators passes the appointment to the President of the STA. -/
theorem late_third_goes_to_sta (d : Nat) (h : 10 < d) : thirdAppointer (some d) = .presidentSTA := by
  simp [thirdAppointer]; omega

end Law.Acts.DL_393_A_1998.P014
