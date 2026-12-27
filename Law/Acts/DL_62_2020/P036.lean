import Law.Common
import Law.Prazos.Counting

/-!
# DL 62/2020 (national gas system), Anexo IV (bases of the gas distribution concessions), batch 036

## Articles formalized
Base XXV (interruptions for public-interest or service reasons; 36-hour notice and its two exceptions),
Base XXVII (liability by fault or risk; compulsory liability insurance with a portaria minimum, updated every three
years, and proof to the grantor), Base XXIX (caução between 1 000 000 € and 5 000 000 €, use by despacho without
judicial decision, 30-day restoration, three-yearly update, release one year after extinction or earlier by express
determination but never before extinction, admissible forms), Base XXXVI (contractual fines up to 5 000 000 €,
prior notice to cure, 20-day voluntary payment then drawing on the caução), Base XXXVII (sequestro: grounds,
cure procedure, costs, six-month option of the concessionaire, rescission on failure to resume, new sequestro),
Base XXXVIII (four causes of extinction, transfer of assets, exclusion of funds with presumed discharge after one
year, prior survey), Base XL (grantor's measures in the last two years of the term), Base XLI (redemption: 15 years,
one-year notice, assets and obligations taken over, compensation = net book value + lost profits), Base XLII
(rescission by the grantor: grounds, force majeure, cure notice, creditors' notice of at most three months,
immediate effect, free transfer and loss of the caução).

Triaged: none.

## Modelling choices and readings
* Money is `Cents` (1 € = 100). Day periods are counted as calendar days on day numbers; the bases do not say how
  to count them. Hours (Base XXV) are plain `Nat` counts.
* Month and year periods use `Law.Prazos.addMonths` (Código Civil, art. 279 c)): from 29 February,
  the fifteen years of Base XLI end on 28 February. «Decorridos ... 15 anos» is time gone by and
  counts on the anniversary; the other reading: only from the day after.
* The six months of sequestro (Base XXXVII n.º 7), the year before the caução is released (Base XXIX
  n.º 6) and the year of silence that presumes the discharge (Base XXXVIII n.º 3) count only once
  the last day has passed. The other reading: on the last day itself.
* Judgment facts (interesse público, necessidade imperiosa, gravidade, imputabilidade, força maior, sanável) are
  `Bool` inputs.
* Updated ceilings (Base XXVII n.º 3 portaria minimum, Base XXIX n.º 5 and Base XXXVI n.º 5 IPC updates) are
  parameters; only the base values are statutory constants.
* Base XLI n.º 1: "decorridos que sejam, pelo menos, 15 anos ... mediante notificação ... com, pelo menos, um ano de
  antecedência". Reading A (adopted): the redemption takes effect at least 15 years after the start, notified at
  least one year before. Reading B: the notice itself may only be sent after 15 years. They differ for a notice sent
  in year 14 (`resgate_readings_differ`); under B the takeover is never before one year after the
  15 years have run (`resgate_B_takeover_year_after_15`).
* Base XLII n.º 6 is read as applying to every rescission by the grantor ("designadamente").
* Base XXIX n.º 6 and Base XLII n.º 8 combined: after rescission by the grantor the caução is lost and never
  released (`caucao_never_released_after_grantor_rescission`).

## Findings
* Base XXXVII n.º 4: «observar-se-á, com as devidas adaptações, o processo de sanação do
  incumprimento previsto nos n.os 4 e 5 da base xiii». Base XIII (read in this session) is about the
  concessionaire's shares and has only four numbers; its n.º 4 is the communication of share
  encumbrances, and there is no n.º 5 (`baseXIII_has_no_n5`). The cure procedure is in Base XLII
  n.os 4 and 5, to which Base XLIII n.º 4 correctly refers as "n.os 4 e 5 da base anterior", and
  anexo III Base XXXVII n.º 4 cites «base xlii». Only the wrong reference is claimed. That a
  sequestro needs no notice to cure is not claimed: it is the literal result of the wrong number
  (`sequestro_cure_readings_differ`), and only Base XLII gives n.º 4 a meaning.

## Notes (not findings)
* Base XLII n.º 6 cites "alínea g) do n.º 1", but n.º 1 has no alíneas; dissolution/insolvency is n.º 2 g). Because
  of "designadamente" the creditors' notice applies anyway, so no rule changes.
* Base XXXVII n.º 8 and Base XLII n.º 2 e) both allow rescission when the concessionaire does not resume; n.º 8
  says "imediata rescisão" while Base XLII n.º 6 asks for a prior creditors' notice of up to three months. The
  special rule of n.º 8 is read as prevailing; under the general route the rescission waits for the creditors
  (`resume_failure_routes_differ`).
* Base XLI n.º 1 says "pelo menos um ano de antecedência" but n.º 2 fixes the takeover at one year after the
  notice; the model uses the n.º 2 date.

## Left out
* The content of Civil Code art. 509 (Base XXVII n.º 2 only deems the use to be in the
  concessionaire's exclusive interest) and the contractual terms of Base XL n.º 2.
-/

namespace Law.Acts.DL_62_2020.P036

open Law

/-! ## Base XXV — interruptions -/

inductive InterruptionGround | publicInterest | service
  deriving DecidableEq, Repr

structure Interruption where
  ground : InterruptionGround
  /-- n.º 1: razões de interesse público (e.g. national emergency plans). -/
  publicInterestReason : Bool
  /-- n.º 2: necessidade imperiosa de manobras ou trabalhos de ligação, reparação ou conservação. -/
  imperativeWorks : Bool
  /-- n.º 2: todas as possibilidades alternativas esgotadas. -/
  alternativesExhausted : Bool
  /-- n.º 3: works made inadiáveis by the safety of persons and goods. -/
  urgentForPersonsSafety : Bool
  /-- n.º 3: urgent works to guarantee the safety of the networks and infrastructures. -/
  urgentForNetworkSafety : Bool
  /-- Hours of advance notice given to affected network users and consumers (`none`: no notice). -/
  noticeHours : Option Nat

/-- Source: DL 62/2020 [anexo4] art. Base XXV n.º 3 (vigor 1900-01-01). Minimum advance notice, in hours. -/
def minNoticeHours : Nat := 36

/-- Source: DL 62/2020 [anexo4] art. Base XXV n.os 1-2 (vigor 1900-01-01). Admissible ground of interruption. -/
def interruptionGrounded (i : Interruption) : Bool :=
  match i.ground with
  | .publicInterest => i.publicInterestReason
  | .service => i.imperativeWorks && i.alternativesExhausted

/-- Source: DL 62/2020 [anexo4] art. Base XXV n.º 3 (vigor 1900-01-01). 36-hour notice unless one of the two urgency exceptions. -/
def noticeOk (i : Interruption) : Bool :=
  i.urgentForPersonsSafety || i.urgentForNetworkSafety ||
  match i.noticeHours with
  | some h => decide (minNoticeHours ≤ h)
  | none => false

/-- Source: DL 62/2020 [anexo4] art. Base XXV (vigor 1900-01-01). Lawful interruption: ground and notice. -/
def interruptionLawful (i : Interruption) : Bool := interruptionGrounded i && noticeOk i

/-- A service interruption with alternatives still available is never lawful, whatever the notice. -/
theorem service_needs_exhausted_alternatives (i : Interruption)
    (hg : i.ground = .service) (ha : i.alternativesExhausted = false) : interruptionLawful i = false := by
  simp [interruptionLawful, interruptionGrounded, hg, ha]

/-- Outside the urgency exceptions, 35 hours of notice is always too short. -/
theorem notice_35h_insufficient (i : Interruption) (h1 : i.urgentForPersonsSafety = false)
    (h2 : i.urgentForNetworkSafety = false) (h : i.noticeHours = some 35) : noticeOk i = false := by
  simp [noticeOk, h1, h2, h, minNoticeHours]

/-! ## Base XXVII — civil liability and insurance -/

/-- Source: DL 62/2020 [anexo4] art. Base XXVII n.º 1 (vigor 1900-01-01). Liability for damage to the grantor or third parties, by fault or by risk. -/
def concessionaireLiable (damage inActivity fault risk : Bool) : Bool := damage && inActivity && (fault || risk)

structure Insurance where
  /-- Insured amount for material and bodily damage to third parties. -/
  insured : Cents
  /-- Minimum fixed by portaria of the energy member (parameter, updated every three years). -/
  portariaMinimum : Cents
  /-- n.º 4: proof of the contract and of the update presented to the grantor. -/
  proofPresented : Bool

/-- Source: DL 62/2020 [anexo4] art. Base XXVII n.º 3 (vigor 1900-01-01). Period of update of the insurance minimum, in years. -/
def insuranceUpdateYears : Nat := 3

/-- Source: DL 62/2020 [anexo4] art. Base XXVII n.os 3-4 (vigor 1900-01-01). Insurance obligation met: at least the portaria minimum, with proof. -/
def insuranceCompliant (s : Insurance) : Bool := decide (s.portariaMinimum ≤ s.insured) && s.proofPresented

/-! ## Base XXIX — caução -/

/-- Source: DL 62/2020 [anexo4] art. Base XXIX n.º 1 (vigor 1900-01-01). Lower bound of the caução: 1 000 000 €. -/
def caucaoMin : Cents := 100000000

/-- Source: DL 62/2020 [anexo4] art. Base XXIX n.º 1 (vigor 1900-01-01). Upper bound of the caução: 5 000 000 €. -/
def caucaoMax : Cents := 500000000

/-- Source: DL 62/2020 [anexo4] art. Base XXIX n.º 1 (vigor 1900-01-01). Contract amount within the frame, posted before signature. -/
def caucaoValid (amount : Cents) (postedBeforeSigning : Bool) : Bool :=
  decide (caucaoMin ≤ amount) && decide (amount ≤ caucaoMax) && postedBeforeSigning

/-- Source: DL 62/2020 [anexo4] art. Base XXIX n.os 2-3 (vigor 1900-01-01). Use on any contractual breach, after a ministerial despacho; no judicial or arbitral decision needed. -/
def mayUseCaucao (breach despacho : Bool) : Bool := breach && despacho

/-- Source: DL 62/2020 [anexo4] art. Base XXIX n.º 4 (vigor 1900-01-01). Restoration period after each use, in days. -/
def restorationDays : Nat := 30

/-- Source: DL 62/2020 [anexo4] art. Base XXIX n.º 4 (vigor 1900-01-01). Full amount restored within 30 days of the use (day numbers). -/
def restorationOnTime (useDay restoredDay : Nat) (fullAmount : Bool) : Bool :=
  fullAmount && decide (restoredDay ≤ useDay + restorationDays)

/-- Source: DL 62/2020 [anexo4] art. Base XXIX n.º 5 (vigor 1900-01-01). Period of the IPC update of the caução, in years. -/
def caucaoUpdateYears : Nat := 3

/-- Source: DL 62/2020 [anexo4] art. Base XXIX n.º 6 (vigor 1900-01-01). Release: one year after extinction, or earlier by express determination of the grantor, but always after extinction. -/
def mayReleaseCaucao (extinction : Option Date) (today : Date) (expressDetermination : Bool) : Bool :=
  match extinction with
  | none => false
  | some e => decide (e.key ≤ today.key) &&
      (expressDetermination || decide ((Law.Prazos.addMonths e 12).key < today.key))

/-- Extinct on 10 March 2025: the caução is still held on 10 March 2026. -/
example : [10, 11].map (fun d => mayReleaseCaucao (some ⟨2025, 3, 10⟩) ⟨2026, 3, d⟩ false) =
    [false, true] := by
  decide

inductive CaucaoForm | cash | firstDemandGuarantee (textApprovedByGrantor : Bool) | other
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [anexo4] art. Base XXIX n.º 7 (vigor 1900-01-01). Cash deposit or autonomous first-demand bank guarantee with text approved in advance. -/
def caucaoFormOk : CaucaoForm → Bool
  | .cash => true
  | .firstDemandGuarantee ok => ok
  | .other => false

/-- Never released while the concession subsists, even by express determination. -/
theorem no_release_before_extinction (today : Date) (x : Bool) : mayReleaseCaucao none today x = false := rfl

theorem no_release_before_extinction_date (e today : Date) (x : Bool) (h : today.key < e.key) :
    mayReleaseCaucao (some e) today x = false := by
  have : ¬ e.key ≤ today.key := by omega
  simp [mayReleaseCaucao, this]

/-! ## Base XXXVI — contractual fines -/

/-- Source: DL 62/2020 [anexo4] art. Base XXXVI n.º 1 (vigor 1900-01-01). Base ceiling of a contractual fine, 5 000 000 € (updated each January by IPC, n.º 5). -/
def multaCapBase : Cents := 500000000

/-- Source: DL 62/2020 [anexo4] art. Base XXXVI n.º 4 (vigor 1900-01-01). Voluntary payment period, in days from fixation and notification. -/
def multaPaymentDays : Nat := 20

structure MultaCase where
  breach : Bool
  /-- n.º 2: prior notice to cure, with a reparation deadline. -/
  noticeToCure : Bool
  cureDeadline : Nat
  /-- Day of full reparation, if any. -/
  curedFullyOn : Option Nat
  amount : Cents
  /-- Current (IPC-updated) ceiling; `multaCapBase` before any update. -/
  cap : Cents

/-- Source: DL 62/2020 [anexo4] art. Base XXXVI n.os 1-2 (vigor 1900-01-01). Fine admissible: breach, prior notice, no full reparation within the deadline, amount up to the ceiling. -/
def multaAdmissible (c : MultaCase) : Bool :=
  c.breach && c.noticeToCure &&
  (match c.curedFullyOn with
   | some d => decide (c.cureDeadline < d)
   | none => true) &&
  decide (0 < c.amount) && decide (c.amount ≤ c.cap)

/-- Source: DL 62/2020 [anexo4] art. Base XXXVI n.º 4 (vigor 1900-01-01). Grantor may pay the fine from the caução once 20 days pass without voluntary payment. -/
def mayDrawCaucaoForMulta (notifiedDay today : Nat) (paidWithinPeriod : Bool) : Bool :=
  !paidWithinPeriod && decide (notifiedDay + multaPaymentDays < today)

/-- Full reparation within the deadline excludes the fine. -/
theorem cured_in_time_no_multa (c : MultaCase) (d : Nat) (h : c.curedFullyOn = some d)
    (hd : d ≤ c.cureDeadline) : multaAdmissible c = false := by
  have : ¬ c.cureDeadline < d := by omega
  simp [multaAdmissible, h, this]

/-- Chain of Bases XXXVI n.º 4 and XXIX n.º 4: for an unpaid fine, the restoration of the caução is due no
earlier than 51 days after the notification of the fine. -/
theorem multa_restoration_chain (n useDay : Nat) (h : mayDrawCaucaoForMulta n useDay false = true) :
    n + 51 ≤ useDay + restorationDays := by
  simp [mayDrawCaucaoForMulta, multaPaymentDays] at h
  simp [restorationDays]; omega

/-! ## Base XIII (outside the batch) and Base XXXVII — sequestro -/

/-- Source: DL 62/2020 [anexo4] art. Base XIII (vigor 1900-01-01). Number of numbered paragraphs of Base XIII (shares of the concessionaire): four. -/
def baseXIIINumbers : Nat := 4

/-- Finding: the cross-reference of Base XXXVII n.º 4 to "n.os 4 e 5 da base xiii" names a paragraph
that does not exist. Base XLII is meant. -/
theorem baseXIII_has_no_n5 : ¬ (5 ≤ baseXIIINumbers) := by decide

structure SequestroCase where
  /-- n.º 1: incumprimento grave. -/
  seriousBreach : Bool
  /-- n.º 2: the situation is due to reasons imputable to the concessionaire. -/
  imputable : Bool
  /-- n.º 2 a) imminent or actual cessation/interruption; b) serious deficiencies in organisation or safety;
  c) serious deficiencies of the networks. -/
  listedSituation : Bool
  despacho : Bool
  /-- Cure procedure: sanable breach, notice with a reasonable deadline, not cured in time. -/
  sanable : Bool
  notifiedToCure : Bool
  curedInTime : Bool

inductive CureReading | literalBaseXIII | baseXLII
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [anexo4] art. Base XXXVII n.º 4 (vigor 1900-01-01). Cure procedure before sequestro under each reading: literal (Base XIII n.os 4-5, no cure procedure) or Base XLII n.os 4-5. -/
def sequestroCureSatisfied (r : CureReading) (c : SequestroCase) : Bool :=
  match r with
  | .literalBaseXIII => true
  | .baseXLII => !c.sanable || (c.notifiedToCure && !c.curedInTime)

/-- Source: DL 62/2020 [anexo4] art. Base XXXVII n.os 1-2 (vigor 1900-01-01). Sequestro by ministerial despacho on serious breach or a listed situation imputable to the concessionaire. -/
def sequestroGround (c : SequestroCase) : Bool :=
  c.despacho && (c.seriousBreach || (c.imputable && c.listedSituation))

/-- Source: DL 62/2020 [anexo4] art. Base XXXVII n.os 1-4 (vigor 1900-01-01). Sequestro may be ordered. -/
def maySequestrate (r : CureReading) (c : SequestroCase) : Bool := sequestroGround c && sequestroCureSatisfied r c

/-- The number as written and the one that is meant (Base XLII) differ on a sanable breach that was
never notified, or was cured in time. Only the wrong reference is claimed as a finding, not that a
sequestro needs no notice to cure. -/
theorem sequestro_cure_readings_differ :
    ∃ c : SequestroCase, maySequestrate .literalBaseXIII c = true ∧ maySequestrate .baseXLII c = false :=
  ⟨{ seriousBreach := true, imputable := true, listedSituation := true, despacho := true,
     sanable := true, notifiedToCure := false, curedInTime := false }, rfl, rfl⟩

/-- Source: DL 62/2020 [anexo4] art. Base XXXVII n.º 7 (vigor 1900-01-01). Months the sequestro must last after normal operation is restored before the concessionaire may rescind. -/
def sequestroOptionMonths : Nat := 6

/-- Source: DL 62/2020 [anexo4] art. Base XXXVII n.º 7 (vigor 1900-01-01). Concessionaire's option
to rescind (then Base XLIII applies): the sequestro is kept six months after normal functioning was
restored, and the last day of those months has passed. -/
def concessionaireMayRescindOverSequestro (stillSequestered : Bool) (normalRestored : Option Date)
    (today : Date) : Bool :=
  stillSequestered && normalRestored.any fun r =>
    decide (Law.Prazos.addMonths r sequestroOptionMonths < today)

/-- Restored on 14 January 2026: no option yet on 14 July. -/
example : [14, 15].map (fun d =>
    concessionaireMayRescindOverSequestro true (some ⟨2026, 1, 14⟩) ⟨2026, 7, d⟩) =
    [false, true] := by
  decide

inductive AfterSequestro | resumeOrdered | rescissionOrNewSequestroAllowed | rescissionAllowed | continue_
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [anexo4] art. Base XXXVII n.os 6, 8-9 (vigor 1900-01-01). Next step: order to resume once normal; rescission if not resumed by the deadline; new sequestro or rescission if deficiencies persist after resuming. -/
def afterSequestro (normalRestored resumeDeadlinePassed resumed seriousDeficienciesPersist : Bool) :
    AfterSequestro :=
  if resumed then
    if seriousDeficienciesPersist then .rescissionOrNewSequestroAllowed else .continue_
  else if normalRestored then
    if resumeDeadlinePassed then .rescissionAllowed else .resumeOrdered
  else .continue_

/-- Source: DL 62/2020 [anexo4] art. Base XXXVII n.os 3, 5 (vigor 1900-01-01). During sequestro the concessionaire bears the grantor's running costs and the extraordinary restoration expenses. -/
def sequestroCostsBorneByConcessionaire (runningCosts extraordinary : Cents) : Cents := runningCosts + extraordinary

/-! ## Base XXXVIII and Base XL — extinction -/

inductive ExtinctionCause | agreement | rescissionByGrantor | rescissionByConcessionaire | redemption | termExpiry
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [anexo4] art. Base XXXVIII n.º 3 (vigor 1900-01-01). Guarantee funds are excluded from the transfer when discharge is given, presumed one year after extinction without contrary declaration. -/
def fundsExcluded (extinction today : Date) (expressDischarge contraryDeclaration : Bool) : Bool :=
  expressDischarge ||
    (!contraryDeclaration && decide ((Law.Prazos.addMonths extinction 12).key < today.key))

/-- Extinct on 10 March 2025: nothing is presumed on 10 March 2026. -/
example : [10, 11].map (fun d => fundsExcluded ⟨2025, 3, 10⟩ ⟨2026, 3, d⟩ false false) =
    [false, true] := by
  decide

/-- Source: DL 62/2020 [anexo4] art. Base XXXVIII n.º 4 (vigor 1900-01-01). Taking possession requires the prior ad perpetuam rei memoriam survey with its record. -/
def mayTakePossession (surveyDone recordDrawn : Bool) : Bool := surveyDone && recordDrawn

/-- Source: DL 62/2020 [anexo4] art. Base XL n.º 1 (vigor 1900-01-01). Grantor's transition measures allowed in the last two years of the term. -/
def inTransitionWindow (termEnd today : Date) : Bool :=
  decide ({ termEnd with y := termEnd.y - 2 }.key ≤ today.key) && decide (today.key ≤ termEnd.key)

/-! ## Base XLI — redemption -/

/-- Source: DL 62/2020 [anexo4] art. Base XLI n.º 1 (vigor 1900-01-01). Minimum years since the start of the term. -/
def redemptionMinYears : Nat := 15

/-- Source: DL 62/2020 [anexo4] art. Base XLI n.os 1-2 (vigor 1900-01-01). Takeover date: one year after the notification. -/
def redemptionTakeover (notification : Date) : Date := Law.Prazos.addMonths notification 12

inductive ResgateReading | effectAfter15 | noticeAfter15
  deriving DecidableEq, Repr

/-- The day the minimum years from the start have run. -/
def redemptionFrom (start : Date) : Date :=
  Law.Prazos.addMonths start (12 * redemptionMinYears)

/-- Source: DL 62/2020 [anexo4] art. Base XLI n.º 1 (vigor 1900-01-01). Redemption allowed in the
public interest, by registered letter with receipt, under each reading of the 15-year condition. -/
def mayRedeem (r : ResgateReading) (start notification : Date)
    (publicInterest registeredLetter : Bool) : Bool :=
  publicInterest && registeredLetter &&
  match r with
  | .effectAfter15 => decide ((redemptionFrom start).key ≤ (redemptionTakeover notification).key)
  | .noticeAfter15 => decide ((redemptionFrom start).key ≤ notification.key)

/-- Fifteen years from 29 February 2020 have run on 28 February 2035. -/
example : mayRedeem .noticeAfter15 ⟨2020, 2, 29⟩ ⟨2035, 2, 28⟩ true true = true ∧
    mayRedeem .effectAfter15 ⟨2020, 2, 29⟩ ⟨2034, 2, 28⟩ true true = true := by
  decide

theorem resgate_readings_differ :
    mayRedeem .effectAfter15 ⟨2021, 1, 1⟩ ⟨2035, 6, 1⟩ true true = true ∧
    mayRedeem .noticeAfter15 ⟨2021, 1, 1⟩ ⟨2035, 6, 1⟩ true true = false := by decide

theorem twelve_months_eq (t : Date) (h1 : 1 ≤ t.m) (h2 : t.m ≤ 12) :
    Law.Prazos.addMonths t 12 = ⟨t.y + 1, t.m, min t.d (Date.daysInMonth (t.y + 1) t.m)⟩ := by
  have a : (t.m - 1 + 12) / 12 = 1 := by omega
  have b : (t.m - 1 + 12) % 12 + 1 = t.m := by omega
  simp only [Law.Prazos.addMonths, a, b]

/-- A later date never gives an earlier end of the twelve months. -/
theorem twelve_months_mono (a b : Date) (a1 : 1 ≤ a.m) (a2 : a.m ≤ 12) (a3 : a.d ≤ 31)
    (b1 : 1 ≤ b.m) (b2 : b.m ≤ 12) (b3 : b.d ≤ 31) (h : a.key ≤ b.key) :
    (Law.Prazos.addMonths a 12).key ≤ (Law.Prazos.addMonths b 12).key := by
  rw [twelve_months_eq a a1 a2, twelve_months_eq b b1 b2]
  simp only [Date.key] at h ⊢
  by_cases hy : a.y = b.y
  · by_cases hm : a.m = b.m
    · rw [hy, hm] at h ⊢
      omega
    · omega
  · omega

theorem month_days_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split
  · split <;> omega
  all_goals omega

/-- Under reading B the grantor never takes over before one year after the fifteen years have run.
From a start of 29 February that is a day short of sixteen years. -/
theorem resgate_B_takeover_year_after_15 (s n : Date) (hn : n.valid = true)
    (h : mayRedeem .noticeAfter15 s n true true = true) :
    (Law.Prazos.addMonths (redemptionFrom s) 12).key ≤ (redemptionTakeover n).key := by
  have hf : 1 ≤ (redemptionFrom s).m ∧ (redemptionFrom s).m ≤ 12 ∧ (redemptionFrom s).d ≤ 31 := by
    simp only [redemptionFrom, redemptionMinYears, Law.Prazos.addMonths]
    exact ⟨by omega, by omega, Nat.le_trans (Nat.min_le_right _ _) (month_days_le _ _)⟩
  have hv : 1 ≤ n.m ∧ n.m ≤ 12 ∧ n.d ≤ 31 := by
    have := month_days_le n.y n.m
    simp [Date.valid] at hn
    omega
  simp [mayRedeem] at h
  exact twelve_months_mono _ _ hf.1 hf.2.1 hf.2.2 hv.1 hv.2.1 hv.2.2 h

/-- Under reading A the takeover is never before the fifteen years from the start have run. -/
theorem resgate_A_takeover_ge_15 (s n : Date) (h : mayRedeem .effectAfter15 s n true true = true) :
    (redemptionFrom s).key ≤ (redemptionTakeover n).key := by
  simpa [mayRedeem] using h

/-- Source: DL 62/2020 [anexo4] art. Base XLI n.os 2-3 (vigor 1900-01-01). Obligations taken over: those before notification, and later ones only if previously authorized; recourse for those beyond normal management. -/
def obligationAssumed (beforeNotification preAuthorized : Bool) : Bool := beforeNotification || preAuthorized

structure RevertedAsset where
  grossBookValue : Cents
  amortizations : Cents
  /-- Financial contributions and non-repayable subsidies, including assets ceded by the grantor. -/
  subsidies : Cents
  /-- n.º 6: abnormally depreciated through the concessionaire's deficient maintenance. -/
  abnormallyDepreciated : Bool
  effectiveStateValue : Cents

/-- Source: DL 62/2020 [anexo4] art. Base XLI n.os 5-6 (vigor 1900-01-01). Value of a reverted asset: book value net of amortizations and subsidies, or its effective state when abnormally depreciated. -/
def assetValue (a : RevertedAsset) : Cents :=
  if a.abnormallyDepreciated then a.effectiveStateValue else a.grossBookValue - a.amortizations - a.subsidies

/-- Source: DL 62/2020 [anexo4] art. Base XLI n.º 4 (vigor 1900-01-01). Redemption compensation: value of the reverted assets plus lost profits. -/
def redemptionCompensation (assets : List RevertedAsset) (lostProfits : Cents) : Cents :=
  (assets.map assetValue).foldl (· + ·) 0 + lostProfits

/-! ## Base XLII — rescission by the grantor -/

/-- n.º 2 a)-i); `otherSerious` is the open clause of n.º 1. -/
inductive RescissionCause
  | objectDeviation | unjustifiedSuspension | oppositionToSupervision | refusalToInvest | failureToResume
  | fraudulentTariffs | dissolutionOrInsolvency | unauthorizedTransfer | caucaoNotRestored | otherSerious
  deriving DecidableEq, Repr

structure RescissionCase where
  cause : RescissionCause
  /-- c) requires that the sanctions applied proved ineffective. -/
  sanctionsIneffective : Bool
  forceMajeure : Bool
  sanable : Bool
  notifiedToCure : Bool
  curedInTime : Bool
  creditorsNotified : Bool
  creditorPeriodMonths : Nat
  creditorSolutionAccepted : Bool
  registeredLetter : Bool

/-- Source: DL 62/2020 [anexo4] art. Base XLII n.º 6 (vigor 1900-01-01). Maximum period for the creditors' proposal, in months. -/
def creditorMaxMonths : Nat := 3

/-- Source: DL 62/2020 [anexo4] art. Base XLII n.os 1-3 (vigor 1900-01-01). Ground of rescission, excluding force majeure. -/
def rescissionGround (c : RescissionCase) : Bool :=
  !c.forceMajeure &&
  match c.cause with
  | .oppositionToSupervision => c.sanctionsIneffective
  | _ => true

/-- Source: DL 62/2020 [anexo4] art. Base XLII n.os 4-7 (vigor 1900-01-01). Grantor may rescind: ground, cure notice not met (unless not sanable), creditors notified for at most three months without an accepted solution, registered letter. -/
def grantorMayRescind (c : RescissionCase) : Bool :=
  rescissionGround c &&
  (!c.sanable || (c.notifiedToCure && !c.curedInTime)) &&
  c.creditorsNotified && decide (c.creditorPeriodMonths ≤ creditorMaxMonths) && !c.creditorSolutionAccepted &&
  c.registeredLetter

/-- Source: DL 62/2020 [anexo4] art. Base XLII n.º 8 (vigor 1900-01-01). Consequences: free transfer of all assets, no compensation, loss of the caução. -/
structure GrantorRescissionEffects where
  freeTransfer : Bool := true
  compensationToConcessionaire : Cents := 0
  caucaoLost : Bool := true

/-- Source: DL 62/2020 [anexo4] art. Base XXIX n.º 6 (vigor 1900-01-01). Release of the caução by extinction cause: lost on rescission by the grantor (Base XLII n.º 8). -/
def caucaoReleasable (cause : ExtinctionCause) (extinction today : Date) (express : Bool) : Bool :=
  match cause with
  | .rescissionByGrantor => false
  | _ => mayReleaseCaucao (some extinction) today express

theorem caucao_never_released_after_grantor_rescission (e t : Date) (x : Bool) :
    caucaoReleasable .rescissionByGrantor e t x = false := rfl

/-- Force majeure never grounds a rescission. -/
theorem force_majeure_no_rescission (c : RescissionCase) (h : c.forceMajeure = true) :
    grantorMayRescind c = false := by
  simp [grantorMayRescind, rescissionGround, h]

/-- A sanable breach cured within the deadline never leads to rescission. -/
theorem cured_no_rescission (c : RescissionCase) (hs : c.sanable = true) (hc : c.curedInTime = true) :
    grantorMayRescind c = false := by
  simp [grantorMayRescind, hs, hc]

/-- Base XXXVII n.º 8 ("imediata rescisão") versus the general route of Base XLII: on a failure to resume, the
special rule allows rescission at once, the general route not before the creditors were heard. -/
theorem resume_failure_routes_differ :
    afterSequestro true true false false = .rescissionAllowed ∧
    grantorMayRescind
      { cause := .failureToResume, sanctionsIneffective := false, forceMajeure := false,
        sanable := false, notifiedToCure := false, curedInTime := false, creditorsNotified := false,
        creditorPeriodMonths := 0, creditorSolutionAccepted := false, registeredLetter := true } = false := by
  decide

end Law.Acts.DL_62_2020.P036
