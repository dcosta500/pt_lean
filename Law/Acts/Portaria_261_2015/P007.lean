import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 261/2015 (PDR 2020, non-productive investments), selected articles

## Articles formalized
* 8: eligibility of a riparian-gallery project (minimum 0,1 ha, length ≥ 25 m, width between 5 and 12 m from the
  bank, majority inside the art. 6 area, licensing, ICNF-approved plan, start after the application).
* 11: riparian galleries: non-repayable grant of 85 %; one application per surface and three per beneficiary; ceiling
  of eligible amount per beneficiary over all approved applications (30 000 / 45 000 € for art. 3 n.º 1 beneficiaries,
  130 000 / 200 000 € for baldio management bodies of art. 3 n.º 2, the higher one when installation is foreseen).
* 18: Chapter III support: 85 %, three applications per beneficiary, eligible ceiling 30 000 €.
* 21: beneficiary eligibility for the stone-wall support (Chapter IV), incl. the 10-year PRODER/VITIS exclusion.
* 25: stone walls: simplified unit costs 130 €/m³ (Peneda-Gerês) and 200 €/m³ (Douro), 85 %, three applications,
  ceiling 30 000 € (70 000 € in the Douro).
* 26: beneficiaries' obligations, incl. the 5-year holding period (or until conclusion, if later), the 3-year
  document retention (or a longer legal period) and the proof of start of physical execution (n.º 1 m), n.º 2).
* 29: parecer within 45 working days and decision within 60 working days of the application deadline; communication
  within 5 working days of the decision; missing documents as ground for non-approval.
* 31: 30 working days to submit the termo de aceitação, else caducidade, unless a justified motive is accepted.
* 32: start within 6 months and conclusion within 24 months of the termo de aceitação; extension by the gestor.
* 33: payment requests: advance ≤ 50 % of approved public expenditure against a 100 % guarantee; last instalment
  ≥ 20 % of total eligible expenditure; at most five requests (advance excluded); single request for the simplified-cost
  stone walls (n.º 7); last request within 90 days of conclusion (extendable, n.º 9) and, in the PDR closure year,
  at least six months before closure (n.º 10).
* 37 n.ºs 3, 4, 5, 7: total restitution / exclusion / 25 % reduction / revocation.

## Modelling choices and readings
* Money in integer cents; percentages as `Rate` milli-percent; divisions floor (no rounding rule in the text).
* Art. 8 a): lengths in decimetres, areas in dm² (0,1 ha = 100 000 dm²); "uma largura que varie entre 5 e 12
  metros" is read as min width ≥ 5 m and max width ≤ 12 m; "localizada maioritariamente" as more than half of the area.
  "Tenham início após a data de apresentação" is strict (start date > application date).
* Art. 11 n.º 4 / 18 n.º 4 / 25 n.º 4: the ceiling caps the cumulative *eligible* amount; the 85 % applies to the
  capped amount. For art. 11 the installation flag is taken per application (the text does not say what ceiling applies
  to a beneficiary mixing installation and recovery applications); for art. 25 the region likewise.
* Art. 25: volume in dm³ (1/1000 m³).
* Art. 21 c): "nos últimos 10 anos" read as: a prior approval/receipt dated `p` excludes iff the application date is
  before `p` + 120 months.
* Art. 26 m): "no prazo definido para o efeito" is read as the start deadline of art. 32 n.º 1 (6 months), possibly
  extended under art. 26 n.º 2 (an `Option Date` set by the gestor).
* Art. 29 / 31: working days use `Law.Prazos.addC` with a business-day predicate parameter. Art. 31 n.º 2 does not
  say from when the 30 working days run; the start day is a parameter.
* Art. 33 n.º 8: the article does not say whether the 90 days are continuous; the counting predicate is a parameter
  (`fun _ => true` = continuous). n.º 10 "até seis meses antes" is encoded as `addMonths submitted 6 ≤ closure`.
* Judgment facts (licensing compliance, justified motive, "casos excecionais e devidamente justificados") are `Bool`s
  or `Option` extensions.

## Notes (not findings)
* Art. 8 a): for a single rectangular strip, width ≤ 12 m and area ≥ 0,1 ha already force a length ≥ 83,4 m, so the
  25 m minimum only bites for galleries split into several strips (`single_strip_length_slack`).
* Art. 33 n.º 10 vs art. 32 n.º 1: in the PDR closure year, if the operation is concluded less than six months before
  closure, any last payment request meeting n.º 10 was submitted before the conclusion date
  (`closure_year_squeeze`), so the art. 32 24-month period is in practice shortened. Not a finding: n.º 8 sets only a
  maximum after conclusion and n.º 10 states the stricter date expressly.
* Art. 26: the DB text has no "1 -" before the lettered list but has a "2 -"; DB/drafting artefact.
* Art. 29 n.º 1 lists art. 7, 8, 14, 15, 21, 22; art. 37 n.º 2 refers to anexo IV (not in this batch); art. 37 n.ºs 1
  and 6 only refer to EU and national rules and are left as references.

## Findings
None.
-/

namespace Law.Acts.Portaria_261_2015.P007
open Law Law.Prazos

/-! ## Common: support level -/

/-- Source: Portaria 261/2015 [decreto] art. 11 n.º 2 (vigor 2015-08-28). Support level 85 % (milli-percent). -/
def supportRate : Rate := 85000

/-- 85 % of an eligible amount, floored to the cent (art. 11 n.º 2, 18 n.º 2, 25 n.º 2). -/
def supportOf (eligible : Cents) : Cents := scaled eligible supportRate / 100000

/-- Remaining room under a cumulative ceiling: the eligible amount of a new application, given what was already
approved for the beneficiary. -/
def cappedEligible (cap prior e : Cents) : Cents := max 0 (min e (cap - prior))

theorem capped_total_le (cap prior e : Cents) (h1 : prior ≤ cap) :
    prior + cappedEligible cap prior e ≤ cap ∧ 0 ≤ cappedEligible cap prior e := by
  unfold cappedEligible; unfold Cents at *; omega

theorem supportOf_le (e : Cents) (h : 0 ≤ e) : supportOf e ≤ e := by
  unfold supportOf scaled supportRate; unfold Cents Rate at *; omega

theorem supportOf_mono (a b : Cents) (h : a ≤ b) : supportOf a ≤ supportOf b := by
  unfold supportOf scaled supportRate; unfold Cents Rate at *; omega

/-! ## Art. 8 — eligibility of riparian-gallery operations -/

structure GaleriaProject where
  typologyAndObjectives : Bool  -- art. 4 a) typology and art. 5 objectives
  area_dm2 : Nat
  areaInside_dm2 : Nat          -- part of the area inside the art. 6 geographic area
  length_dm : Nat
  minWidth_dm : Nat
  maxWidth_dm : Nat
  licensingCompliant : Bool     -- b)
  planIcnfApproved : Bool       -- c) plan following ICNF guidance, with photos, approved by ICNF
  application : Date
  start : Date

/-- Source: Portaria 261/2015 [decreto] art. 8 (vigor 1900-01-01). Cumulative eligibility of a riparian-gallery
project: ≥ 0,1 ha, length ≥ 25 m, width 5–12 m, mostly in the art. 6 area, licensing, ICNF plan, start after
application. -/
def galeriaEligible (p : GaleriaProject) : Bool :=
  p.typologyAndObjectives &&
  decide (100000 ≤ p.area_dm2) && decide (250 ≤ p.length_dm) &&
  decide (50 ≤ p.minWidth_dm) && decide (p.maxWidth_dm ≤ 120) && decide (p.minWidth_dm ≤ p.maxWidth_dm) &&
  decide (p.area_dm2 < 2 * p.areaInside_dm2) &&
  p.licensingCompliant && p.planIcnfApproved && decide (p.application < p.start)

/-- For a single rectangular strip at most 12 m wide, the 0,1 ha minimum forces a length of at least 83,4 m, far
above the 25 m minimum. -/
theorem single_strip_length_slack (len w : Nat) (hw : w ≤ 120) (ha : 100000 ≤ len * w) : 834 ≤ len := by
  rcases Nat.lt_or_ge len 834 with h | h
  · have : len * w ≤ 833 * 120 := Nat.mul_le_mul (by omega) hw
    omega
  · exact h

/-! ## Art. 11 — riparian galleries: level and limits -/

/-- Art. 3 n.º 1 (persons carrying out agricultural activity) vs n.º 2 (baldio management bodies). -/
inductive Beneficiary | art3n1 | art3n2
  deriving DecidableEq, Repr

/-- Source: Portaria 261/2015 [decreto] art. 11 n.º 4 (vigor 2015-08-28). Cumulative eligible ceiling per
beneficiary: 30 000 / 45 000 € (art. 3 n.º 1), 130 000 / 200 000 € (art. 3 n.º 2), higher when installation. -/
def galeriaCeiling : Beneficiary → Bool → Cents
  | .art3n1, false => 3000000
  | .art3n1, true  => 4500000
  | .art3n2, false => 13000000
  | .art3n2, true  => 20000000

/-- Source: Portaria 261/2015 [decreto] art. 11 n.º 3 (vigor 2015-08-28). In the programming period: one application
per surface and three per beneficiary. -/
def galeriaApplicationAllowed (priorByBeneficiary priorOnSurface : Nat) : Bool :=
  decide (priorByBeneficiary < 3) && decide (priorOnSurface = 0)

/-- Source: Portaria 261/2015 [decreto] art. 11 n.ºs 1, 2, 4 (vigor 2015-08-28). Non-repayable grant of 85 % of the
eligible amount, capped cumulatively by the ceiling. -/
def galeriaSupport (b : Beneficiary) (installs : Bool) (priorEligible e : Cents) : Cents :=
  supportOf (cappedEligible (galeriaCeiling b installs) priorEligible e)

theorem galeria_support_max (b : Beneficiary) (i : Bool) (prior e : Cents) (h0 : 0 ≤ prior) :
    galeriaSupport b i prior e ≤ 17000000 := by
  unfold galeriaSupport
  have hc : galeriaCeiling b i ≤ 20000000 := by cases b <;> cases i <;> decide
  have := supportOf_mono (cappedEligible (galeriaCeiling b i) prior e) 20000000 (by unfold cappedEligible; unfold Cents at *; omega)
  have h2 : supportOf 20000000 = 17000000 := by decide
  unfold Cents at *; omega

/-! ## Art. 18 — Chapter III support -/

/-- Source: Portaria 261/2015 [decreto] art. 18 n.º 3 (vigor 1900-01-01). At most three applications per beneficiary. -/
def ch3ApplicationAllowed (priorByBeneficiary : Nat) : Bool := decide (priorByBeneficiary < 3)

/-- Source: Portaria 261/2015 [decreto] art. 18 n.ºs 1, 2, 4 (vigor 1900-01-01). Grant of 85 % with a cumulative
eligible ceiling of 30 000 € per beneficiary. -/
def ch3Support (priorEligible e : Cents) : Cents := supportOf (cappedEligible 3000000 priorEligible e)

/-! ## Art. 21 — beneficiaries of the stone-wall support -/

structure WallApplicant where
  reposicoesRegularOrGuarantee : Bool  -- a)
  convictedFeaderFeaga : Bool          -- b) (false when not applicable)
  priorSameSupport : Option Date       -- c) latest PRODER/VITIS support or approval, same typology and surface
  surfaceInSIP : Bool                  -- d)

/-- Source: Portaria 261/2015 [decreto] art. 21 (vigor 1900-01-01). Conditions at the application date, incl. no
PRODER/VITIS support for the same typology and surface in the last 10 years. -/
def wallApplicantEligible (a : WallApplicant) (application : Date) : Bool :=
  a.reposicoesRegularOrGuarantee && !a.convictedFeaderFeaga && a.surfaceInSIP &&
  (match a.priorSameSupport with
   | none => true
   | some p => decide (addMonths p 120 ≤ application))

/-! ## Art. 25 — stone walls -/

inductive WallRegion | penedaGeres | douro
  deriving DecidableEq, Repr

/-- Source: Portaria 261/2015 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Unit cost per m³ of wall recovered:
130 € (Peneda-Gerês, art. 20 a)) or 200 € (Douro, art. 20 b)). -/
def wallUnitCost : WallRegion → Cents
  | .penedaGeres => 13000
  | .douro => 20000

/-- Source: Portaria 261/2015 [decreto] art. 25 n.º 4 (vigor 1900-01-01). Cumulative eligible ceiling: 30 000 €,
70 000 € for the Douro. -/
def wallCeiling : WallRegion → Cents
  | .penedaGeres => 3000000
  | .douro => 7000000

/-- Eligible amount from simplified costs (art. 25 n.º 2); volume in dm³. -/
def wallEligible (r : WallRegion) (vol_dm3 : Nat) : Cents := wallUnitCost r * vol_dm3 / 1000

/-- Source: Portaria 261/2015 [decreto] art. 25 n.ºs 1–4 (vigor 1900-01-01). 85 % on the unit costs, capped by the
cumulative ceiling; at most three applications per beneficiary (`ch3ApplicationAllowed` has the same rule). -/
def wallSupport (r : WallRegion) (priorEligible : Cents) (vol_dm3 : Nat) : Cents :=
  supportOf (cappedEligible (wallCeiling r) priorEligible (wallEligible r vol_dm3))

/-- The ceiling (for a first application) binds above 230,769 m³ in Peneda-Gerês and 350 m³ in the Douro. -/
theorem wall_ceiling_binds (v : Nat) :
    (wallEligible .penedaGeres v ≤ wallCeiling .penedaGeres ↔ v ≤ 230769) ∧
    (wallEligible .douro v ≤ wallCeiling .douro ↔ v ≤ 350000) := by
  simp only [wallEligible, wallUnitCost, wallCeiling]; unfold Cents at *; omega

/-! ## Art. 26 — obligations -/

/-- The later of two dates. -/
def later (a b : Date) : Date := if a ≤ b then b else a

/-- Source: Portaria 261/2015 [decreto] art. 26 n.º 1 g), h) (vigor 2018-11-27). Activity kept and investments not
leased/sold without authorisation for 5 years from acceptance, or until conclusion if that is later. -/
def holdingPeriodEnd (acceptance conclusion : Date) : Date := later (addMonths acceptance 60) conclusion

/-- Source: Portaria 261/2015 [decreto] art. 26 n.º 1 l) (vigor 2018-11-27). Documents kept 3 years from closure (or
EC acceptance of the closure declaration), or a longer national / State-aid period. -/
def documentRetentionEnd (closure : Date) (longerLegal : Option Date) : Date :=
  match longerLegal with
  | none => addMonths closure 36
  | some d => later (addMonths closure 36) d

/-- Source: Portaria 261/2015 [decreto] art. 26 n.º 1 m), n.º 2 (vigor 2018-11-27). Start of physical execution proved
by a non-advance payment request within the deadline (possibly extended by the gestor), except for applications with
exclusively simplified-cost expenditure. -/
def startProven (exclusivelySimplified : Bool) (deadline : Date) (extension : Option Date)
    (firstNonAdvanceRequest : Option Date) : Bool :=
  exclusivelySimplified ||
  match firstNonAdvanceRequest with
  | none => false
  | some r => decide (r ≤ (extension.getD deadline))

structure Obligations where
  executedAsApproved : Bool            -- a)
  investmentLawCompliant : Bool        -- b)
  publicProcurementCompliant : Bool    -- c) (true when not applicable)
  publicityDone : Bool                 -- d)
  taxAndSocialSecurityRegular : Bool   -- e) checked at each payment request
  accountsKept : Bool                  -- f)
  activityKeptUntilHoldingEnd : Bool   -- g)
  noUnauthorisedLeaseOrSale : Bool     -- h)
  singleBankAccountOrJustified : Bool  -- i) (galleries and invasive species only)
  transparency : Bool                  -- j)
  sipRegistrationKept : Bool           -- k)
  documentsKept : Bool                 -- l)

/-- Source: Portaria 261/2015 [decreto] art. 26 n.º 1 a)–m) (vigor 2018-11-27). All obligations met; i) only applies to
the riparian-gallery and invasive-species supports. -/
def obligationsMet (o : Obligations) (galleryOrInvasive : Bool) (startOk : Bool) : Bool :=
  o.executedAsApproved && o.investmentLawCompliant && o.publicProcurementCompliant && o.publicityDone &&
  o.taxAndSocialSecurityRegular && o.accountsKept && o.activityKeptUntilHoldingEnd &&
  o.noUnauthorisedLeaseOrSale && (!galleryOrInvasive || o.singleBankAccountOrJustified) && o.transparency &&
  o.sipRegistrationKept && o.documentsKept && startOk

/-! ## Art. 29 — analysis and decision (day numbers, working-day predicate `biz`) -/

/-- Source: Portaria 261/2015 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Parecer due within 45 working days of the
application deadline. -/
def parecerDue (biz : Nat → Bool) (appDeadline : Nat) : Nat := addC biz appDeadline 45

/-- Source: Portaria 261/2015 [decreto] art. 29 n.º 6 (vigor 1900-01-01). Decision within 60 working days of the
application deadline; communication within 5 working days of its issue. -/
def decisionDue (biz : Nat → Bool) (appDeadline : Nat) : Nat := addC biz appDeadline 60
def communicationDue (biz : Nat → Bool) (issued : Nat) : Nat := addC biz issued 5

/-- Source: Portaria 261/2015 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Failure to deliver requested documents, or no
reply, is a ground for non-approval. -/
def nonApprovalGround (documentsRequested delivered : Bool) : Bool := documentsRequested && !delivered

theorem parecer_before_decision (biz : Nat → Bool) (s : Nat) : parecerDue biz s < decisionDue biz s :=
  addC_strict biz s (by decide)

/-- A decision issued on time is communicated at the latest 65 working days after the application deadline. -/
theorem communication_latest (biz : Nat → Bool) (s issued : Nat) (h : issued ≤ decisionDue biz s) :
    communicationDue biz issued ≤ addC biz s 65 := by
  have := addC_mono_s biz h 5
  unfold communicationDue; unfold decisionDue at this
  rw [← addC_add] at this; exact this

/-! ## Art. 31 — termo de aceitação -/

/-- Source: Portaria 261/2015 [decreto] art. 31 n.º 2 (vigor 1900-01-01). The approval lapses if the termo is not
submitted within 30 working days, unless a justified motive not attributable to the beneficiary is accepted. -/
def approvalLapses (biz : Nat → Bool) (periodStart : Nat) (submitted : Option Nat) (justifiedAccepted : Bool) : Bool :=
  let timely := match submitted with
    | none => false
    | some d => decide (d ≤ addC biz periodStart 30)
  !timely && !justifiedAccepted

/-! ## Art. 32 — execution -/

/-- Source: Portaria 261/2015 [decreto] art. 32 n.ºs 1–2 (vigor 1900-01-01). Start within 6 and conclusion within 24
months of the authenticated termo de aceitação, unless extended by the gestor. -/
def startDeadline (acceptance : Date) (ext : Option Date) : Date := ext.getD (addMonths acceptance 6)
def conclusionDeadline (acceptance : Date) (ext : Option Date) : Date := ext.getD (addMonths acceptance 24)

def executionOnTime (acceptance start conclusion : Date) (extStart extEnd : Option Date) : Bool :=
  decide (start ≤ startDeadline acceptance extStart) && decide (conclusion ≤ conclusionDeadline acceptance extEnd)

/-! ## Art. 33 — payment requests -/

/-- Source: Portaria 261/2015 [decreto] art. 33 n.º 4 (vigor 2018-11-27). Advance up to 50 % of approved public
expenditure, against a guarantee of 100 % of the advance. -/
def advanceOk (advance approvedPublic guarantee : Cents) : Bool :=
  decide (advance * 2 ≤ approvedPublic) && decide (advance ≤ guarantee)

/-- Source: Portaria 261/2015 [decreto] art. 33 n.ºs 5, 6, 7 (vigor 2018-11-27). Last instalment ≥ 20 % of total
eligible expenditure and at most 5 non-advance requests; for simplified-cost stone walls, instead, a single request. -/
def paymentPlanOk (simplifiedWalls : Bool) (nonAdvanceRequests : Nat) (lastInstalment totalEligible : Cents) : Bool :=
  if simplifiedWalls then decide (nonAdvanceRequests = 1)
  else decide (1 ≤ nonAdvanceRequests ∧ nonAdvanceRequests ≤ 5) && decide (totalEligible * 20 ≤ lastInstalment * 100)

/-- Source: Portaria 261/2015 [decreto] art. 33 n.º 3, n.º 7 (vigor 2018-11-27). Only expenses paid by transfer, debit or
cheque proved by bank statement — not applicable to simplified-cost stone walls. -/
inductive PayMethod | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr

def expenseAccepted (simplifiedWalls : Bool) (m : PayMethod) (bankStatement : Bool) : Bool :=
  simplifiedWalls || (decide (m = .transfer ∨ m = .debit ∨ m = .cheque) && bankStatement)

/-- Source: Portaria 261/2015 [decreto] art. 33 n.ºs 8–10 (vigor 2018-11-27). Last request within 90 days of conclusion
(or an IFAP-authorised extension), else rejected; in the PDR closure year, also at least six months before closure. -/
def lastRequestTimely (cnt : Nat → Bool) (conclusion submitted : Date) (ext : Option Nat)
    (closureYear : Bool) (closure : Date) : Bool :=
  decide (submitted.toDays ≤ ext.getD (addC cnt conclusion.toDays 90)) &&
  (!closureYear || decide (addMonths submitted 6 ≤ closure))

/-- `addMonths` is monotone on valid-looking dates (helper for the closure-year note). -/
theorem addMonths_mono (a b : Date) (k : Nat) (ha1 : 1 ≤ a.m) (ha2 : a.m ≤ 12) (ha3 : a.d ≤ 31)
    (hb1 : 1 ≤ b.m) (hb2 : b.m ≤ 12) (hb3 : b.d ≤ 31) (h : a ≤ b) : addMonths a k ≤ addMonths b k := by
  obtain ⟨ay, am, ad⟩ := a
  obtain ⟨by_, bm, bd⟩ := b
  show Date.key _ ≤ Date.key _
  have h' : ay * 10000 + am * 100 + ad ≤ by_ * 10000 + bm * 100 + bd := h
  simp only at ha1 ha2 ha3 hb1 hb2 hb3
  by_cases e : ay = by_ ∧ am = bm
  · obtain ⟨rfl, rfl⟩ := e
    simp only [addMonths, Date.key]
    generalize Date.daysInMonth _ _ = x
    omega
  · simp only [addMonths, Date.key]
    generalize Date.daysInMonth (ay + (am - 1 + k) / 12) ((am - 1 + k) % 12 + 1) = x
    generalize Date.daysInMonth (by_ + (bm - 1 + k) / 12) ((bm - 1 + k) % 12 + 1) = z
    omega

/-- Art. 33 n.º 10 vs art. 32: in the closure year, if the operation concludes less than six months before closure,
a last request meeting n.º 10 must have been submitted before the conclusion date. -/
theorem closure_year_squeeze (cnt : Nat → Bool) (conclusion submitted closure : Date) (ext : Option Nat)
    (hc1 : 1 ≤ conclusion.m) (hc2 : conclusion.m ≤ 12) (hc3 : conclusion.d ≤ 31)
    (hs1 : 1 ≤ submitted.m) (hs2 : submitted.m ≤ 12) (hs3 : submitted.d ≤ 31)
    (hlate : closure < addMonths conclusion 6)
    (h : lastRequestTimely cnt conclusion submitted ext true closure = true) : submitted < conclusion := by
  simp only [lastRequestTimely, Bool.and_eq_true, Bool.not_true, Bool.false_or, decide_eq_true_eq] at h
  have hc := h.2
  show Date.key _ < Date.key _
  apply Nat.lt_of_not_le
  intro hle
  have h1 : (addMonths conclusion 6).key ≤ (addMonths submitted 6).key :=
    addMonths_mono conclusion submitted 6 hc1 hc2 hc3 hs1 hs2 hs3 hle
  have h2 : (addMonths submitted 6).key ≤ closure.key := hc
  have h3 : closure.key < (addMonths conclusion 6).key := hlate
  omega

/-! ## Art. 37 — reductions and exclusions -/

/-- Source: Portaria 261/2015 [decreto] art. 37 n.º 5 (vigor 2018-11-27). A mandatory selection criterion unmet at
the last payment request reduces payments made or due by 25 % (majoração lost separately, if any). -/
def paymentsAfterSelectionBreach (paid : Cents) (breach : Bool) : Cents :=
  if breach then paid - scaled paid 25000 / 100000 else paid

inductive Consequence
  | totalRestitutionPossible   -- n.º 3 (eligibility criteria; "suscetível de determinar")
  | exclusionOrAnnulmentAndTotalRestitution -- n.º 4 (omission / false information on selection criteria)
  | reduction25                -- n.º 5
  | revocationPossible         -- n.º 7 (start not proved under art. 26 n.º 1 m) / n.º 2)
  deriving DecidableEq, Repr

/-- Source: Portaria 261/2015 [decreto] art. 37 n.ºs 3, 4, 5, 7 (vigor 2018-11-27). Consequences triggered by each
breach (n.ºs 3 and 7 are grounds the authority may act on; n.ºs 4 and 5 are determinative). -/
def consequences (eligibilityBreach falseInfo selectionBreachAtLast startNotProven : Bool) : List Consequence :=
  (if eligibilityBreach then [.totalRestitutionPossible] else []) ++
  (if falseInfo then [.exclusionOrAnnulmentAndTotalRestitution] else []) ++
  (if selectionBreachAtLast then [.reduction25] else []) ++
  (if startNotProven then [.revocationPossible] else [])

theorem selection_breach_bounds (paid : Cents) (h : 0 ≤ paid) :
    paid * 3 / 4 ≤ paymentsAfterSelectionBreach paid true ∧ paymentsAfterSelectionBreach paid true ≤ paid := by
  unfold paymentsAfterSelectionBreach scaled; simp only [if_true]; unfold Cents at *; omega

end Law.Acts.Portaria_261_2015.P007
