import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 393-A/1998 (Oeste motorway concession: A8/A15), bases of the concession, batch 013

Articles formalized (all `[anexo]`): Bases II, VII, IX, XI, XIII, XIV, XV, XXII, XXIV (n.º 3-4), XXVI,
XXVIII, XXIX, XXXI, XXXII, XXXIII, XXXVI, XXXVIII, XXXIX, XLI, XLII, XLIV, XLVII (n.º 2-3), L, LII.
Triaged: none.

Modelling choices and readings
* Periods in calendar days are counted on day numbers (`Day := Nat`, e.g. `Date.toDays`), so `omega`
  decides them. Periods in "dias úteis" are counted directly in working days (`Nat`): which days are
  working days depends on the holiday calendar, which is outside these bases.
* Periods in months and years use `addMonths`/`addYears` of `Law.Civil.GeralObrigacoes` (art. 279 c) CC:
  the corresponding day, or the last day of the month).
* "Até três anos após a data de entrada em serviço do último Lanço a construir" (Bases XI, XIII, XIV)
  is one lock-in period, `lockInEnd`, inclusive.
* Tacit authorisation (Bases XI n.º 5, XIII n.º 3): granted when the Concedente did not refuse within
  20 working days of the request (`Authorization.granted`).
* Lengths in hundreds of metres (0,1 km); escudos as integers; tolls and fines in cents; shares in
  milli-percent (`Rate`).
* Judgment calls ("comprovadamente tenham perdido função económica", "não imputável", "no entender da
  JAE", "substancialmente diferentes", accessibility conditions) are `Bool` inputs.
* Base XXIV n.º 3 b): "a contar da data referida na alínea anterior". The only date alínea a) names is
  the signing of the contract; read so, the first Lanço must open within 3 years of signing
  (`firstOpeningDeadline`). A reading from the end of the 9-month construction-start period gives 3 years
  9 months (`firstOpeningDeadlineAlt`). Both stay inside the 5-year deadline of alínea c)
  (`firstOpening_before_total`, `firstOpeningAlt_before_total`).
* Base L: the update formula `td = tv × (0,90 IPC(p)/IPC(p-n) + 0,10)` is kept exact by
  cross-multiplication (`tariffAdmissible`), no rounding (the text gives none).
* Base LII n.º 10: the 60 % not kept by the concessionaire is split 60/40 between State and IEP, i.e.
  36 % and 24 % of the fine.

Theorems worth reading
* `semesterInfo_coincides_with_accounts`: the semestral financial information of Base XV n.º 1 h)
  falls due on exactly the same dates as the H1 accounts of b) (30 September) and the annual accounts
  of c) (31 May).
* `approval_restart_cliff` (Base XXIX n.º 2): a correction request on day 20 restarts the 60-day period,
  one on day 21 only suspends it; with the same reply time the earlier request delays tacit approval by
  20 more days.
* `maxTariff_below_current_iff_deflation`, `tariffAdmissible_mono` (Base L).
* `fine_floor_binds_iff` (Base LII n.º 2): the € 25 floor binds exactly for tolls under € 2,50;
  `fine_shares_total`.
* `objection_before_deal` (Base VII n.º 8): the Concedente's 10-day objection window always closes
  before the earliest date the deal may be done.
* `nonLocal_trip_pays_on_c_lanco` (Base II n.º 3): a trip using an untolled b) Lanço plus a c) Lanço is
  not "local" and pays at the c) Lanço, while the c) Lanço alone is free.
* `transfer_price_split` (Base XLIV n.º 7), `existing_lancos_total_length` (Base II n.º 2).

Notes (not findings)
* Base XV n.º 1 b)/c) and h) set the same dates, so h) adds content (projections) but no deadline.
* Base XI n.º 1 lets the Concedente authorise loss of control, but n.º 3 voids every sale to third
  parties during the lock-in with no authorisation route; n.º 1 opens with "Sem prejuízo do disposto no
  número seguinte", so this is the intended order, not a conflict.
* Base XI n.º 3 and Base XIII n.º 2 require authorisation without stating the sanction (unlike n.º 3 of
  Base XI for third parties and Base XIII n.º 1, which say "nula"); modelled as "authorisation required".
* Base XXIV n.º 1 (dates per Lanço) and Base XLVII n.º 1 and 4 (vehicle classes, reference tariffs) are
  "ver tabela no documento original"; the remaining paragraphs carry real rules and are formalized, the
  tables are parameters.
* Base L: under deflation the maximum admissible tariff is below the tariff in force; since n.º 1 makes
  the update optional ("poderá"), this does not force a decrease.
* Base IX n.º 1: a contract entering into force on 29 February would end on 28 February 30 years later
  (art. 279 c) CC reading).

Left out: Base VII n.º 1-3 (domain classification), Base XV n.º 1 a), d), e), i) and n.º 2 (immediate or
on-request information), Base XXVIII n.º 1, 2 a), b), d)-g) and n.º 3 (technical standards without a
number), Base XXXIII n.º 1-4, 6 (cost allocation), Base XXXIX n.º 1-3 (qualitative requirements),
Base LII n.º 1, 5-9, 11 (procedure and enforcement).
-/

namespace Law.Acts.DL_393_A_1998.P013

open Law Law.Civil.GeralObrigacoes

/-- A day number (e.g. `Date.toDays`), for periods counted in calendar days. -/
abbrev Day := Nat

/-! ## Base II: object of the concession -/

/-- Toll regime of a Lanço. -/
inductive TollRegime
  | tolled
  | untolled
  | tolledExceptLocal
  deriving DecidableEq, Repr

/-- Lanços of the concession. -/
inductive Lanco
  | caldasLeiria          -- n.º 1 a) A8/IC1/IC9 Caldas da Rainha (Tornada)-Marinha Grande-Leiria
  | eN115Santarem         -- n.º 1 b) A15/IP6 EN 115-Rio Maior-Santarém
  | louresMalveira
  | malveiraTVSul
  | tVNorteBombarral
  | crilLoures
  | bombarralObidos
  | obidosCaldasZI
  | tVSulTVNorte
  | caldasZITornada
  | arnoiaEN115
  deriving DecidableEq, Repr

/-- Source: DL 393-A/1998 [anexo] art. Base II n.º 1 (vigor 1900-01-01). Lanços to be designed, built, financed and operated (the rest are already built and only operated, n.º 2). -/
def toBuild : Lanco → Bool
  | .caldasLeiria | .eN115Santarem => true
  | _ => false

/-- Source: DL 393-A/1998 [anexo] art. Base II n.º 1-2 (vigor 1900-01-01). Toll regime of each Lanço. -/
def regime : Lanco → TollRegime
  | .caldasLeiria | .eN115Santarem => .tolled
  | .louresMalveira | .malveiraTVSul | .tVNorteBombarral => .tolled
  | .crilLoures | .bombarralObidos | .obidosCaldasZI => .untolled
  | .tVSulTVNorte | .caldasZITornada | .arnoiaEN115 => .tolledExceptLocal

/-- Source: DL 393-A/1998 [anexo] art. Base II n.º 1-2 (vigor 1900-01-01). Length in hundreds of metres (n.º 1 lengths are "aproximada"). -/
def lengthHm : Lanco → Nat
  | .caldasLeiria => 460
  | .eN115Santarem => 360
  | .louresMalveira => 117
  | .malveiraTVSul => 174
  | .tVNorteBombarral => 197
  | .crilLoures => 52
  | .bombarralObidos => 123
  | .obidosCaldasZI => 86
  | .tVSulTVNorte => 59
  | .caldasZITornada => 36
  | .arnoiaEN115 => 40

/-- Source: DL 393-A/1998 [anexo] art. Base II n.º 3 (vigor 1900-01-01). Local traffic: the user uses exclusively the Lanços of n.º 2 c). -/
def isLocalTrip (trip : List Lanco) : Bool :=
  trip.all (fun l => regime l == .tolledExceptLocal)

/-- Source: DL 393-A/1998 [anexo] art. Base II n.º 2-3 (vigor 1900-01-01). Whether a toll is due on Lanço `l` within trip `trip`. -/
def tollDueOn (trip : List Lanco) (l : Lanco) : Bool :=
  match regime l with
  | .tolled => true
  | .untolled => false
  | .tolledExceptLocal => !isLocalTrip trip

theorem existing_lancos_total_length :
    ([Lanco.louresMalveira, .malveiraTVSul, .tVNorteBombarral, .crilLoures, .bombarralObidos,
      .obidosCaldasZI, .tVSulTVNorte, .caldasZITornada, .arnoiaEN115].map lengthHm).foldl (· + ·) 0
      = 884 := by decide

/-- A user going Óbidos → Tornada (untolled b) Lanço then c) Lanço) is not local and pays on the c)
Lanço, while the c) Lanço on its own is free. -/
theorem nonLocal_trip_pays_on_c_lanco :
    tollDueOn [.obidosCaldasZI, .caldasZITornada] .caldasZITornada = true ∧
    tollDueOn [.caldasZITornada] .caldasZITornada = false := by decide

/-! ## Base IX: term of the concession -/

/-- Source: DL 393-A/1998 [anexo] art. Base IX n.º 1 (vigor 1900-01-01). The concession ends at 24h of the 30th anniversary of the contract's entry into force. -/
def concessionEnd (entryIntoForce : Date) : Date := addYears entryIntoForce 30

/-! ## Base VII: alienation of movable property -/

/-- Source: DL 393-A/1998 [anexo] art. Base VII n.º 4-6 (vigor 1900-01-01). Public-domain property may never be alienated; movables only with immediate equal-or-better replacement or lost economic function. -/
def mayAlienate (publicDomain immediateReplacementEqualOrBetter lostEconomicFunction : Bool) : Bool :=
  !publicDomain && (immediateReplacementEqualOrBetter || lostEconomicFunction)

/-- Source: DL 393-A/1998 [anexo] art. Base VII n.º 8 (vigor 1900-01-01). The last five years of the concession start 25 years after entry into force. -/
def lastFiveYearsStart (entryIntoForce : Date) : Date := addYears entryIntoForce 25

/-- Source: DL 393-A/1998 [anexo] art. Base VII n.º 7-8 (vigor 1900-01-01). Communication rule for a deal on day `deal`, communicated on day `comm`: outside the last five years within 30 days after; inside, at least 30 days before. -/
def communicationOk (inLastFiveYears : Bool) (deal comm : Day) : Bool :=
  if inLastFiveYears then comm + 30 ≤ deal else deal ≤ comm ∧ comm ≤ deal + 30

/-- Source: DL 393-A/1998 [anexo] art. Base VII n.º 8 (vigor 1900-01-01). Last day for the Concedente's reasoned objection: 10 days after receipt. -/
def objectionDeadline (receipt : Day) : Day := receipt + 10

theorem objection_before_deal (deal comm receipt : Day) (hr : receipt ≤ comm + 10)
    (h : communicationOk true deal comm = true) : objectionDeadline receipt < deal := by
  unfold communicationOk at h; unfold objectionDeadline
  simp only [if_true, decide_eq_true_eq] at h; simp only [Day] at *; omega

/-! ## Bases XI, XIII, XIV: shareholding lock-in -/

/-- Source: DL 393-A/1998 [anexo] art. Base XI n.º 2 (vigor 1900-01-01). End of the lock-in: three years after the last Lanço to be built enters service (also Base XIII n.º 1, Base XIV n.º 3). -/
def lockInEnd (lastLancoInService : Date) : Date := addYears lastLancoInService 3

/-- A request for authorisation from the Concedente. -/
structure Authorization where
  explicitGrant : Bool
  /-- working day (counted from the request) on which a refusal was notified, if any -/
  refusalDay : Option Nat
  /-- working days elapsed since the request -/
  elapsed : Nat

/-- Source: DL 393-A/1998 [anexo] art. Base XI n.º 5 (vigor 1900-01-01). Authorisations are tacitly granted if not refused within 20 working days of the request. -/
def Authorization.granted (a : Authorization) : Bool :=
  a.explicitGrant ||
    (match a.refusalDay with
     | some r => decide (20 < r)
     | none => true) && decide (20 ≤ a.elapsed)

/-- Source: DL 393-A/1998 [anexo] art. Base XIII n.º 3 (vigor 1900-01-01). Same tacit-authorisation rule for statute and shareholder-agreement changes. -/
def statuteAuthGranted (a : Authorization) : Bool := a.granted

/-- Outcome of an act subject to these bases. -/
inductive ActStatus
  | valid
  | null
  | needsAuthorization
  deriving DecidableEq, Repr

/-- Source: DL 393-A/1998 [anexo] art. Base XI n.º 1-4 (vigor 1900-01-01). Sale of shares by a member of the Agrupamento on date `d`. -/
def shareSaleStatus (d lockEnd : Date) (toThirdParty neededForControl n1Exception : Bool)
    (auth : Authorization) : ActStatus :=
  if d ≤ lockEnd then
    if toThirdParty then .null
    else if auth.granted then .valid else .needsAuthorization
  else if toThirdParty && neededForControl && !n1Exception then .null
  else .valid

/-- Source: DL 393-A/1998 [anexo] art. Base XIII n.º 1-2 (vigor 1900-01-01). Amendment of the statutes (null without authorisation) or of the shareholder agreement touching control (authorisation required) during the lock-in. -/
def amendmentStatus (d lockEnd : Date) (isStatutes affectsControl : Bool) (auth : Authorization) :
    ActStatus :=
  if d ≤ lockEnd then
    if isStatutes then (if statuteAuthGranted auth then .valid else .null)
    else if affectsControl && !statuteAuthGranted auth then .needsAuthorization
    else .valid
  else .valid

/-- Source: DL 393-A/1998 [anexo] art. Base XIV n.º 1-3 (vigor 1900-01-01). Encumbrance of shares: null without prior authorisation during the lock-in, except in favour of the financing banks. -/
def encumbranceStatus (d lockEnd : Date) (forFinancingBanks authorized : Bool) : ActStatus :=
  if d ≤ lockEnd && !forFinancingBanks && !authorized then .null else .valid

/-- Source: DL 393-A/1998 [anexo] art. Base XIV n.º 2 (vigor 1900-01-01). A bank encumbrance on day `made` must be communicated, with details, within 30 days. -/
def bankEncumbranceCommunicationOk (made comm : Day) : Bool := made ≤ comm && comm ≤ made + 30

theorem thirdParty_sale_null_in_lockIn (d lockEnd : Date) (nc ex : Bool) (a : Authorization)
    (h : d ≤ lockEnd) : shareSaleStatus d lockEnd true nc ex a = .null := by
  simp [shareSaleStatus, h]

/-! ## Base XV: information duties -/

/-- Source: DL 393-A/1998 [anexo] art. Base XV n.º 1 b) (vigor 1900-01-01). Audited H1 balance sheet and operating account of year `y`: by 30 September of `y`. -/
def h1AccountsDue (y : Nat) : Date := ⟨y, 9, 30⟩

/-- Source: DL 393-A/1998 [anexo] art. Base XV n.º 1 c) (vigor 1900-01-01). Statutory accounts of year `y` (filed "até ao dia 31 de Maio de cada ano"): by 31 May of `y + 1`. -/
def annualAccountsDue (y : Nat) : Date := ⟨y + 1, 5, 31⟩

/-- Source: DL 393-A/1998 [anexo] art. Base XV n.º 1 h) (vigor 1900-01-01). Financial-condition information: 3 months after the end of H1, 5 months after the end of H2. -/
def semesterInfoDue (y : Nat) (firstSemester : Bool) : Date :=
  if firstSemester then addMonths ⟨y, 6, 30⟩ 3 else addMonths ⟨y, 12, 31⟩ 5

/-- Source: DL 393-A/1998 [anexo] art. Base XV n.º 1 f) (vigor 1900-01-01). Traffic statistics are sent quarterly: number of reports due after `months` months of operation. -/
def trafficReportsDue (months : Nat) : Nat := months / 3

theorem semesterInfo_coincides_with_accounts (y : Nat) :
    semesterInfoDue y true = h1AccountsDue y ∧ semesterInfoDue y false = annualAccountsDue y := by
  have h1 : (y * 12 + (6 - 1) + 3) / 12 = y := by omega
  have h2 : (y * 12 + (6 - 1) + 3) % 12 = 8 := by omega
  have h3 : (y * 12 + (12 - 1) + 5) / 12 = y + 1 := by omega
  have h4 : (y * 12 + (12 - 1) + 5) % 12 = 4 := by omega
  simp only [semesterInfoDue, addMonths, monthIndex, h1AccountsDue, annualAccountsDue, if_true]
  simp only [h1, h2, h3, h4, Bool.false_eq_true, if_false]
  constructor <;> simp [Date.daysInMonth]

/-! ## Base XXII: delivery of land -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXII n.º 4 (vigor 1900-01-01). A delay over 15 days in delivering land, not imputable to the concessionaire, gives a right to financial rebalancing (Base LXXXV). -/
def landDelayRebalancing (delayDays : Nat) (imputableToConcessionaire : Bool) : Bool :=
  15 < delayDays && !imputableToConcessionaire

/-! ## Base XXIV: execution programme -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXIV n.º 3 a) (vigor 1900-01-01). Construction of the first Lanço must start within nine months of signing. -/
def constructionStartDeadline (signing : Date) : Date := addMonths signing 9

/-- Source: DL 393-A/1998 [anexo] art. Base XXIV n.º 3 b) (vigor 1900-01-01). First Lanço in service within three years of "a data referida na alínea anterior", read as the signing date. -/
def firstOpeningDeadline (signing : Date) : Date := addYears signing 3

/-- Source: DL 393-A/1998 [anexo] art. Base XXIV n.º 3 b) (vigor 1900-01-01). Alternative reading: three years from the end of the nine-month period of alínea a). -/
def firstOpeningDeadlineAlt (signing : Date) : Date := addYears (constructionStartDeadline signing) 3

/-- Source: DL 393-A/1998 [anexo] art. Base XXIV n.º 3 c) (vigor 1900-01-01). All motorways in service within five years of signing. -/
def allInServiceDeadline (signing : Date) : Date := addYears signing 5

/-- Source: DL 393-A/1998 [anexo] art. Base XXIV n.º 3-4 (vigor 1900-01-01). A deadline breach counts against the concessionaire only if not caused by the Concedente. -/
def deadlineBreach (deadline actual : Date) (causedByConcedente : Bool) : Bool :=
  decide (deadline < actual) && !causedByConcedente

theorem firstOpening_before_total (s : Date) :
    firstOpeningDeadline s < allInServiceDeadline s :=
  addMonths_strict s (by decide : 12 * 3 < 12 * 5)

theorem firstOpeningAlt_before_total (s : Date) :
    firstOpeningDeadlineAlt s < allInServiceDeadline s :=
  Nat.lt_of_le_of_lt (show (addMonths (addMonths s 9) (12 * 3)).key ≤ (addMonths s (9 + 12 * 3)).key from
      addMonths_chain_le s 9 (12 * 3))
    (addMonths_strict s (by decide : 9 + 12 * 3 < 12 * 5))

/-! ## Base XXVI: programme of studies -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXVI n.º 1 (vigor 1900-01-01). The studies programme is submitted to JAE within 20 working days of signing. -/
def studiesProgrammeOnTime (workingDaysAfterSigning : Nat) : Bool := workingDaysAfterSigning ≤ 20

/-- Source: DL 393-A/1998 [anexo] art. Base XXVI n.º 3 (vigor 1900-01-01). Working day (from delivery) of tacit approval: 20 working days, plus the working days suspended by JAE's reasonable clarification requests. -/
def studiesProgrammeTacitApproval (suspendedWorkingDays : Nat) : Nat := 20 + suspendedWorkingDays

/-! ## Base XXVIII: safety equipment -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXVIII n.º 2 c) (vigor 1900-01-01). Guardrails required at embankments over 3 m, at a central separator under 9 m wide, near obstacles, or in the cases of Directive 83/189/CEE (lengths in mm). -/
def guardrailRequired (embankmentHeightMm separatorWidthMm : Nat) (obstacleNearPlatform directiveCase : Bool) :
    Bool :=
  decide (3000 < embankmentHeightMm) || decide (separatorWidthMm < 9000) || obstacleNearPlatform ||
    directiveCase

/-! ## Base XXIX: approval of studies and projects -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXIX n.º 1-2 (vigor 1900-01-01). Day (from submission, or from receipt of the Environment Ministry's opinion for estudos prévios, n.º 3) of tacit approval. `request = some (r, s)`: essential corrections requested on day `r`, answered on day `s`; within 20 days a new 60-day period starts, later the period is only suspended. -/
def tacitApprovalDay : Option (Nat × Nat) → Nat
  | none => 60
  | some (r, s) => if r ≤ 20 then s + 60 else 60 + (s - r)

theorem approval_restart_cliff (k : Nat) :
    tacitApprovalDay (some (20, 20 + k)) = tacitApprovalDay (some (21, 21 + k)) + 20 ∧
    tacitApprovalDay (some (20, 20 + k)) = 80 + k := by
  simp [tacitApprovalDay]; omega

/-! ## Base XXXI: work programme -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXXI n.º 2 (vigor 1900-01-01). The deadline JAE fixes for a recovery plan may not exceed 15 working days; JAE answers within 10 working days. -/
def recoveryPlanDeadlineValid (fixedWorkingDays : Nat) : Bool := fixedWorkingDays ≤ 15

/-- Source: DL 393-A/1998 [anexo] art. Base XXXI n.º 2 (vigor 1900-01-01). JAE's working days to rule on the recovery plan. -/
def jaeRulingWorkingDays : Nat := 10

/-- Source: DL 393-A/1998 [anexo] art. Base XXXI n.º 3 (vigor 1900-01-01). JAE may impose its own recovery plan if none is presented in time or JAE judges it insufficient. -/
def jaeMayImposePlan (presentedWithinDeadline judgedSufficient : Bool) : Bool :=
  !presentedWithinDeadline || !judgedSufficient

/-- Source: DL 393-A/1998 [anexo] art. Base XXXI n.º 1, 5 (vigor 1900-01-01). A programme change may not postpone the first-Lanço or all-motorways dates; delay imputable to the Concedente gives rebalancing. -/
def programmeChangeAllowed (newFirst oldFirst newAll oldAll : Date) : Bool :=
  decide (newFirst ≤ oldFirst) && decide (newAll ≤ oldAll)

/-- Source: DL 393-A/1998 [anexo] art. Base XXXI n.º 5 (vigor 1900-01-01). -/
def programmeDelayRebalancing (imputableToConcedente : Bool) : Bool := imputableToConcedente

/-! ## Base XXXII: additional lanes -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXXII n.º 1 (vigor 1900-01-01). AADT threshold triggering one more lane each way: 35 000 on 4-lane, 60 000 on 6-lane Lanços. -/
def laneTrigger : Nat → Option Nat
  | 4 => some 35000
  | 6 => some 60000
  | _ => none

/-- Source: DL 393-A/1998 [anexo] art. Base XXXII n.º 1 (vigor 1900-01-01). Year by which the extra lane must be in service: two years after the year the AADT reached the threshold (`none`: not triggered). -/
def extraLaneYear (lanes aadt year : Nat) : Option Nat :=
  match laneTrigger lanes with
  | some t => if t ≤ aadt then some (year + 2) else none
  | none => none

/-- Source: DL 393-A/1998 [anexo] art. Base XXXII n.º 3 (vigor 1900-01-01). CRIL-Loures widening deadline: two years after all motorways enter service (cost borne by the Concedente, n.º 2). -/
def crilLouresWideningDeadline (allInService : Date) : Date := addYears allInService 2

/-- Source: DL 393-A/1998 [anexo] art. Base XXXII n.º 2, 6 (vigor 1900-01-01). Whether the Concedente pays for a widening: the CRIL-Loures one, not those of n.º 1. -/
def concedentePaysWidening (isCrilLoures : Bool) : Bool := isCrilLoures

theorem six_lane_threshold_higher :
    ∀ a, extraLaneYear 6 a 0 = some 2 → extraLaneYear 4 a 0 = some 2 := by
  intro a h; simp [extraLaneYear, laneTrigger] at *; omega

/-! ## Base XXXIII: restored roads -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXXIII n.º 5 (vigor 1900-01-01). The concessionaire answers for construction defects in restored roads detected up to five years after the Lanço opens. -/
def restorationLiability (opening detected : Date) : Bool := decide (detected ≤ addYears opening 5)

/-- Source: DL 393-A/1998 [anexo] art. Base XXXIII n.º 7 (vigor 1900-01-01). Restoration of affected services may not be required in substantially different conditions. -/
def serviceRestorationDemandValid (substantiallyDifferent : Bool) : Bool := !substantiallyDifferent

/-! ## Base XXXVI: opening of built motorways -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXXVI n.º 1-2 (vigor 1900-01-01). Inspection: requested at least 15 days before its start, lasting at most 7 working days. -/
def inspectionValid (requestDay startDay : Day) (durationWorkingDays : Nat) : Bool :=
  requestDay + 15 ≤ startDay && durationWorkingDays ≤ 7

/-- Source: DL 393-A/1998 [anexo] art. Base XXXVI n.º 4-5 (vigor 1900-01-01). Opening to traffic: favourable inspection and access to the network secured; with finishing works pending, only provisionally by MEPAT despacho. -/
inductive OpeningStatus
  | refused
  | provisional
  | definitive
  deriving DecidableEq, Repr

/-- Source: DL 393-A/1998 [anexo] art. Base XXXVI n.º 4-5 (vigor 1900-01-01). -/
def openingStatus (favourable accessSecured finishingWorksPending : Bool) : OpeningStatus :=
  if !(favourable && accessSecured) then .refused
  else if finishingWorksPending then .provisional else .definitive

/-- Source: DL 393-A/1998 [anexo] art. Base XXXVI n.º 8 (vigor 1900-01-01). Final as-built drawings delivered within one year of the inspections. -/
def asBuiltDeadline (inspection : Date) : Date := addYears inspection 1

/-! ## Base XXXVIII: demarcation -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXXVIII n.º 1 (vigor 1900-01-01). Plan scale not smaller than 1:2000, i.e. denominator at most 2000. -/
def scaleOk (denominator : Nat) : Bool := 0 < denominator && denominator ≤ 2000

/-- Source: DL 393-A/1998 [anexo] art. Base XXXVIII n.º 2 (vigor 1900-01-01). Demarcation and plan concluded within one year of the opening-inspection auto of each Lanço. -/
def demarcationDeadline (inspectionAuto : Date) : Date := addYears inspectionAuto 1

/-! ## Bases XXXIX, XLI, XLII: service areas -/

/-- Source: DL 393-A/1998 [anexo] art. Base XXXIX n.º 4 (vigor 1900-01-01). Distance between consecutive service areas on Lanços to be built: between 30 and 50 km (in hm). -/
def serviceAreaSpacingOk (toBeBuilt : Bool) (distanceHm : Nat) : Bool :=
  !toBeBuilt || (300 ≤ distanceHm && distanceHm ≤ 500)

/-- Source: DL 393-A/1998 [anexo] art. Base XLI n.º 1-3 (vigor 1900-01-01). Fate of service-area contracts at the end: assumed by the Concedente on rescue; assigned free of charge if demanded at least 20 working days before the Term; otherwise they lapse. -/
inductive ContractFate
  | lapses
  | assignedFree
  | assumedByConcedente
  deriving DecidableEq, Repr

/-- Source: DL 393-A/1998 [anexo] art. Base XLI n.º 1-3 (vigor 1900-01-01). -/
def serviceAreaContractFate (rescue : Bool) (demandWorkingDaysBeforeTerm : Option Nat) : ContractFate :=
  if rescue then .assumedByConcedente
  else match demandWorkingDaysBeforeTerm with
    | some w => if 20 ≤ w then .assignedFree else .lapses
    | none => .lapses

/-- Source: DL 393-A/1998 [anexo] art. Base XLII (vigor 1900-01-01). Service areas start operating at the latest six months after the Lanço or Sublanço enters service. -/
def serviceAreaOpeningDeadline (lancoInService : Date) : Date := addMonths lancoInService 6

/-! ## Base XLIV: transfer of existing Lanços -/

/-- Source: DL 393-A/1998 [anexo] art. Base XLIV n.º 7 (vigor 1900-01-01). Price of the transfer, in escudos. -/
def transferPrice : Int := 17750000000

/-- Source: DL 393-A/1998 [anexo] art. Base XLIV n.º 7 (vigor 1900-01-01). Instalment paid at signing, in escudos. -/
def transferAtSigning : Int := 17000000000

/-- Source: DL 393-A/1998 [anexo] art. Base XLIV n.º 7 (vigor 1900-01-01). Balance paid within one year of signing, in escudos. -/
def transferBalance : Int := 750000000

/-- Source: DL 393-A/1998 [anexo] art. Base XLIV n.º 7 (vigor 1900-01-01). Deadline for the balance. -/
def transferBalanceDeadline (signing : Date) : Date := addYears signing 1

/-- Source: DL 393-A/1998 [anexo] art. Base XLIV n.º 1, 4 (vigor 1900-01-01). Existing Lanços pass to the concessionaire (and tolls may be charged) from 24h of the signing day; the ad perpetuam inspection takes place within 30 days of signing. -/
def tollCollectionAllowed (signingDay day : Day) : Bool := signingDay < day

/-- Source: DL 393-A/1998 [anexo] art. Base XLIV n.º 4 (vigor 1900-01-01). -/
def adPerpetuamInspectionOk (signingDay inspectionDay : Day) : Bool :=
  signingDay ≤ inspectionDay && inspectionDay ≤ signingDay + 30

theorem transfer_price_split : transferAtSigning + transferBalance = transferPrice := by decide

/-! ## Base XLVII: toll classes -/

/-- A vehicle, for the class-1 rule of Base XLVII n.º 2. -/
structure Vehicle where
  passengerOrMixed : Bool
  axles : Nat
  grossWeightKg : Nat
  seats : Nat
  /-- height measured vertically over the first axle, in mm -/
  heightFirstAxleMm : Nat
  fourWheelDrive : Bool
  automaticPayment : Bool

/-- Source: DL 393-A/1998 [anexo] art. Base XLVII n.º 2 (vigor 2005-02-18). Light passenger/mixed two-axle vehicles, 2300 < weight ≤ 3500 kg, ≥ 5 seats, height 1,1 m ≤ h < 1,3 m, no 4WD, pay class 1 when using automatic payment. -/
def class1ByException (v : Vehicle) : Bool :=
  v.passengerOrMixed && v.axles == 2 && decide (2300 < v.grossWeightKg) && decide (v.grossWeightKg ≤ 3500) &&
    decide (5 ≤ v.seats) && decide (1100 ≤ v.heightFirstAxleMm) && decide (v.heightFirstAxleMm < 1300) &&
    !v.fourWheelDrive && v.automaticPayment

/-- Source: DL 393-A/1998 [anexo] art. Base XLVII n.º 1-2 (vigor 2005-02-18). Applicable class: 1 by the exception, otherwise the class of the n.º 1 table (missing from the DB, a parameter). -/
def tollClass (tableClass : Vehicle → Nat) (v : Vehicle) : Nat :=
  if class1ByException v then 1 else tableClass v

/-- Source: DL 393-A/1998 [anexo] art. Base XLVII n.º 3 (vigor 2005-02-18). The class-4 toll may not exceed 2,5 times the class-1 toll. -/
def classRatioOk (toll1 toll4 : Cents) : Bool := decide (2 * toll4 ≤ 5 * toll1)

/-! ## Base L: tariff updates -/

/-- Source: DL 393-A/1998 [anexo] art. Base L n.º 1 (vigor 1900-01-01). Tariffs may be updated once a year, in January. -/
def updateMonthOk (d : Date) : Bool := d.m == 1

/-- Source: DL 393-A/1998 [anexo] art. Base L n.º 2 (vigor 1900-01-01). `td ≤ tv × (0,90 × IPC(p)/IPC(p-n) + 0,10)`, cross-multiplied (indices positive). -/
def tariffAdmissible (tv td ipcP ipcPn : Nat) : Bool :=
  td * ipcPn * 10 ≤ tv * (9 * ipcP + ipcPn)

/-- Source: DL 393-A/1998 [anexo] art. Base L n.º 3-4 (vigor 1900-01-01). Communication of updated tariffs: by 15 November of the previous year; for Lanços to be built, at least 60 days before entry into force. -/
def communicationOnTime (toBeBuilt : Bool) (comm entryIntoForce : Day) (nov15Previous : Day) : Bool :=
  if toBeBuilt then comm + 60 ≤ entryIntoForce else comm ≤ nov15Previous

/-- Source: DL 393-A/1998 [anexo] art. Base L n.º 5-6 (vigor 1900-01-01). Concedente objects within 30 days of receipt; the concessionaire's reasoned reservation within 5 working days. -/
def concedenteObjectionOk (receipt objection : Day) : Bool := receipt ≤ objection && objection ≤ receipt + 30

/-- Source: DL 393-A/1998 [anexo] art. Base L n.º 6-7 (vigor 1900-01-01). A timely reservation, refused by the Concedente, opens arbitration. -/
def arbitrationAvailable (reservationWorkingDays : Nat) (refusedByConcedente : Bool) : Bool :=
  reservationWorkingDays ≤ 5 && refusedByConcedente

theorem maxTariff_below_current_iff_deflation (tv ipcP ipcPn : Nat) (htv : 0 < tv) :
    tariffAdmissible tv tv ipcP ipcPn = true ↔ ipcPn ≤ ipcP := by
  simp only [tariffAdmissible, decide_eq_true_eq]
  constructor
  · intro h
    have : tv * (ipcPn * 10) ≤ tv * (9 * ipcP + ipcPn) := by
      rw [← Nat.mul_assoc]; exact h
    have := Nat.le_of_mul_le_mul_left this htv
    omega
  · intro h
    have : ipcPn * 10 ≤ 9 * ipcP + ipcPn := by omega
    rw [Nat.mul_assoc]; exact Nat.mul_le_mul_left tv this

theorem tariffAdmissible_mono (tv td ipcP ipcP' ipcPn : Nat) (h : ipcP ≤ ipcP')
    (ha : tariffAdmissible tv td ipcP ipcPn = true) : tariffAdmissible tv td ipcP' ipcPn = true := by
  simp only [tariffAdmissible, decide_eq_true_eq] at *
  exact Nat.le_trans ha (Nat.mul_le_mul_left tv (by omega))

/-! ## Base LII: non-payment of tolls -/

/-- Source: DL 393-A/1998 [anexo] art. Base LII n.º 3 (vigor 2004-03-03). Toll used for the fine: the toll due, or the maximum chargeable at the barrier when it cannot be determined. -/
def tollForFine (determined : Option Cents) (maxAtBarrier : Cents) : Cents :=
  determined.getD maxAtBarrier

/-- Source: DL 393-A/1998 [anexo] art. Base LII n.º 2 (vigor 2004-03-03). Minimum fine: 10 times the toll, never under € 25. -/
def fineMin (toll : Cents) : Cents := max (10 * toll) 2500

/-- Source: DL 393-A/1998 [anexo] art. Base LII n.º 2 (vigor 2004-03-03). Maximum fine: five times the minimum. -/
def fineMax (toll : Cents) : Cents := 5 * fineMin toll

/-- Source: DL 393-A/1998 [anexo] art. Base LII n.º 4 (vigor 2004-03-03). User without a transit ticket at the barrier: pays twice the barrier maximum, no fine. -/
def noTicketCharge (maxAtBarrier : Cents) : Cents := 2 * maxAtBarrier

/-- Source: DL 393-A/1998 [anexo] art. Base LII n.º 10 (vigor 2004-03-03). Shares of the fine proceeds (milli-percent): concessionaire 40 %, State 60 % × 60 %, IEP 60 % × 40 %. -/
def fineShares : Rate × Rate × Rate := (40000, 60000 * 60 / 100, 60000 * 40 / 100)

theorem fine_floor_binds_iff (t : Cents) : fineMin t = 2500 ↔ 10 * t ≤ 2500 := by
  unfold fineMin; unfold Cents at *; omega

theorem fine_max_at_least (t : Cents) : 12500 ≤ fineMax t ∧ 50 * t ≤ fineMax t := by
  unfold fineMax fineMin; unfold Cents at *; omega

theorem fine_shares_total :
    fineShares.1 + fineShares.2.1 + fineShares.2.2 = 100000 ∧
    fineShares.2.1 = 36000 ∧ fineShares.2.2 = 24000 := by decide

end Law.Acts.DL_393_A_1998.P013
