import Law.Common

/-!
# DL 294/1997, batch 014: Brisa motorway concession bases (works, lanes, opening, upkeep, sanctions, resgate)

## Articles formalized (all [anexo])
* Base XXVI (works): tender required unless the minister dispenses it at the concessionaire's request; no tender
  opens before the execution project is approved; quarterly report covering the three preceding months.
* Base XXVII (more lanes): 4 → 6 lanes when AADT reaches 35 000, 6 → 8 at 60 000, in service by the end of the 2nd
  year after the trigger year; n.º 2 carve-outs (A 1 Alverca–VFX and VFX–Carregado: no 6 → 8; A 12 Setúbal–Alto da
  Guerra: only at 60 000); n.º 1 "prazos mais dilatados" escape; n.º 7 State co-funding from 1997-07-01.
* Base XXIX (entry into service): opening needs favourable inspection, accessibility and ministerial despacho;
  as-built project due within one year of the inspection record.
* Base XXXII (demarcation): within one year of the inspection record; plan scale not smaller than 1:2000.
* Base XXXIII (upkeep): 180-day submission of the quality plan and of the O&M manual, 60-day tacit approvals,
  60-day (plan) / 30-day (manual) tacit authorisation of changes; n.º 13 / 15 duty to inform users of works.
* Base XXXIV (service areas) and the appended XXXIV-A text: opening at most six months after the sublanço enters
  service, spacing ≤ 50 km, third-party contracts need prior approval; cession of other infrastructure needs both
  ministers' authorisation and no prejudice to the concession.
* Base XLIII (sanctions): contractual fines 7 500 € – 125 000 € per day of delay or per fault (Dec 2006 values,
  annual CPI update), subsidiary liability of operating revenue when the caução is short, and the after-deadline
  options (new fine or rescission).
* Base XLIV (resgate): only in the last five years and at least one year after notice; which contracts bind the
  State; indemnity = annuity equal to the average net product of the seven years before notice + value of new works
  less one seventh per year since completion.
* Base L (reports): 30-day deadlines and the 2nd-quarter economic study.

## Modelling choices and readings
* Money in cents (`Law.Cents`), rates in milli-percent (`Law.Rate`). Year periods are calendar anniversaries
  (`addYears`); "seis meses" is `addMonths` with the day clamped to the month's length (not stated in the text).
* Base XXVII: "tráfego médio diário anual" is an input per year; the trigger year is the first year it reaches the
  threshold ("atingir" = ≥). The A 12 rule of n.º 2 is read as replacing the n.º 1 threshold for that section by
  60 000 (sum of both carriageways), whatever its lane count. n.º 3 (schedule for existing motorways) is a table
  missing from the DB ("ver documento original"): left out; n.º 1 still holds.
* Base XLIII n.º 2: the CPI update compounds annual rates and floors each step to the cent (rounding not stated).
  "se outra sanção mais grave não se encontrar prevista" and the gravity of the fault are inputs.
* Base XLIV n.º 4 a): the annuity is the floor of the 7-year mean net product (rounding not stated); net product may be
  negative and is not clamped. n.º 4 b): the depreciated value is floored at zero after seven years.
* Tacit approval: "se não for rejeitado ... no prazo de N dias" — tacitly approved once N full days have elapsed after
  presentation without a rejection; a rejection on day ≤ N blocks it.

## Findings
None.

## Notes (not findings)
* Base XXXIII n.ºs 13 and 15 are near-identical; n.º 13 exempts "obras de manutenção e conservação correntes ou
  urgentes", n.º 15 has no exemption, so read literally the exemption never relieves the duty
  (`n13_exemption_dead_under_n15`). This looks like a consolidation artefact (the 2008 text adding n.º 13 without the
  older n.º 15 being removed), so it is recorded as a note, not a finding.
* Base XXVII n.º 4 lists "A 6 - Elvas-Caia" twice (b and e) and has "A 4 - Figueira da Foz-Santa Eulália" (f) next to
  "A 14 - Figueira da Foz-Santa Eulália" (c); Base I n.º 2 b) places Figueira da Foz–Santa Eulália on the Figueira
  da Foz–Coimbra motorway. Drafting/consolidation slips with no effect on a computable rule.
* Base XXXIII n.º 9 submits the manual "à aprovação do concedente" while n.º 10 has it tacitly approved "pelo InIR";
  n.º 12 (manual changes, 30 days) omits the "por escrito" of n.º 7 (plan changes, 60 days). Manual changes are
  thus tacitly authorised sooner than plan changes (`manual_change_faster`).
* Base XXIX n.º 5 and Base XXXII n.º 2 share the same one-year deadline from the same inspection record
  (`asBuilt_and_demarcation_same_deadline`).
* Base XLIV n.º 4 b) values works "realizadas ... desde a sua notificação para resgate", i.e. only works made after
  the notice; read literally, works made earlier are compensated only through the annuity. Recorded as a reading.
  Base XLIV is in force in its 1997 wording (vigor 1900-01-01 in the DB) and still names the Ministers.
* The text appended to Base XXXIV ("-A Outras infra-estruturas") is Base XXXIV-A merged in the DB; it is cited here
  under Base XXXIV.

## Left out
Base XXVI n.ºs 4–5, XXXIII n.ºs 1–3, 6, 8, 11, XXXIV n.ºs 1–4, 10–11, XLIII n.º 6, XLIV n.º 5 (three-expert
arbitral commission), L n.º 3: qualitative or organisational duties with no decidable condition.
-/

namespace Law.Acts.DL_294_1997.P014

open Law

/-! ## Date helpers -/

/-- Same day `k` years later (29 February not normalised). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same day `k` months later, day clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let z := t.m - 1 + k
  let y := t.y + z / 12
  let m := z % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Base XXVI — execution of works -/

/-- Source: DL 294/1997 [anexo] art. Base XXVI n.º 1 (vigor 2008-12-31). Works must be preceded by a tender unless
the minister dispenses it, which requires a request from the concessionaire. -/
def tenderRequired (concessionaireRequested ministerDispensed : Bool) : Bool :=
  !(concessionaireRequested && ministerDispensed)

/-- Source: DL 294/1997 [anexo] art. Base XXVI n.º 2 (vigor 2008-12-31). A tender for construction works of the
concession may be opened only once the respective execution projects are approved. -/
def tenderMayOpen (executionProjectApproved : Bool) : Bool := executionProjectApproved

/-- Source: DL 294/1997 [anexo] art. Base XXVI n.º 3 (vigor 2008-12-31). Quarterly report to InIR: the report sent
in quarter `q` (counted from 0) covers months `3q-3 .. 3q-1` (the three preceding months); `none` for the first. -/
def quarterlyReportCovers (q : Nat) : Option (Nat × Nat) :=
  if q = 0 then none else some (3 * q - 3, 3 * q - 1)

theorem dispensation_needs_request (m : Bool) : tenderRequired false m = true := by
  cases m <;> rfl

/-! ## Base XXVII — additional lanes -/

/-- Section classes relevant to Base XXVII n.ºs 1–2. -/
inductive Section where
  /-- any section of the motorways of Base I n.ºs 1–2 not singled out below -/
  | general
  /-- A 1 Alverca–Vila Franca de Xira or Vila Franca de Xira–Carregado -/
  | a1AlvercaCarregado
  /-- A 12 between Setúbal and the link to Alto da Guerra on the EN 10 -/
  | a12SetubalAltoGuerra
  deriving DecidableEq, Repr

/-- Source: DL 294/1997 [anexo] art. Base XXVII n.º 1 a) (vigor 2008-12-31). AADT trigger for 4 → 6 lanes. -/
def trigger4Lanes : Nat := 35000

/-- Source: DL 294/1997 [anexo] art. Base XXVII n.º 1 b) (vigor 2008-12-31). AADT trigger for 6 → 8 lanes. -/
def trigger6Lanes : Nat := 60000

/-- Source: DL 294/1997 [anexo] art. Base XXVII n.º 2 (vigor 2008-12-31). AADT (sum of both carriageways) trigger
for the A 12 Setúbal–Alto da Guerra section. -/
def triggerA12 : Nat := 60000

/-- Source: DL 294/1997 [anexo] art. Base XXVII n.º 1 a) b) and n.º 2 (vigor 2008-12-31). AADT threshold that
triggers one more lane per direction for a section with `lanes` built lanes; `none` when no widening duty applies
(other lane counts, or the A 1 sections at six lanes). -/
def widenThreshold (s : Section) (lanes : Nat) : Option Nat :=
  match s with
  | .a12SetubalAltoGuerra => some triggerA12
  | .a1AlvercaCarregado => if lanes = 4 then some trigger4Lanes else none
  | .general =>
    if lanes = 4 then some trigger4Lanes
    else if lanes = 6 then some trigger6Lanes
    else none

/-- Source: DL 294/1997 [anexo] art. Base XXVII n.º 1 (vigor 2008-12-31). Trigger year: the first year in the list
of `(year, AADT)` observations whose AADT reaches the threshold. -/
def triggerYear (s : Section) (lanes : Nat) (aadt : List (Nat × Nat)) : Option Nat :=
  match widenThreshold s lanes with
  | none => none
  | some th => (aadt.find? (fun p => th ≤ p.2)).map (·.1)

/-- Source: DL 294/1997 [anexo] art. Base XXVII n.º 1 and n.º 2 (vigor 2008-12-31). Date by which the extra lane per
direction must be in service: end of the 2nd year after the trigger year; `none` if no duty arises or a longer,
duly justified period was proposed and accepted ("prazos mais dilatados"). -/
def widenDeadline (s : Section) (lanes : Nat) (aadt : List (Nat × Nat)) (longerPeriodJustified : Bool) :
    Option Date :=
  if longerPeriodJustified then none
  else (triggerYear s lanes aadt).map (fun y => ⟨y + 2, 12, 31⟩)

/-- Lanes after one widening (one more per direction). -/
def lanesAfter (lanes : Nat) : Nat := lanes + 2

/-- Kinds of works under Base XXVII, for the co-funding rule of n.º 7. -/
inductive WorkKind where
  | n4Section
  | n5SubstituteMotorway
  | other
  deriving DecidableEq, Repr

/-- Source: DL 294/1997 [anexo] art. Base XXVII n.º 7 (vigor 2008-12-31). State co-funding share (milli-percent)
of works under this Base executed from 1997-07-01: 100 % for the n.º 4 sections, the agreed share for n.º 5
substitute motorways, 0 otherwise; before that date the text does not say (`none`). -/
def stateShare (k : WorkKind) (executed : Date) (agreedShare : Rate) : Option Rate :=
  if executed < (⟨1997, 7, 1⟩ : Date) then none
  else match k with
    | .n4Section => some 100000
    | .n5SubstituteMotorway => some agreedShare
    | .other => some 0

/-- At four lanes the A 12 carve-out lifts the trigger from 35 000 to 60 000 vehicles. -/
theorem a12_higher_trigger :
    widenThreshold .general 4 = some 35000 ∧ widenThreshold .a12SetubalAltoGuerra 4 = some 60000 := by
  decide

/-- Thresholds rise with the lane count on general sections. -/
theorem general_thresholds_increase : trigger4Lanes < trigger6Lanes := by decide

/-- On the A 1 sections of n.º 2 no 6 → 8 widening duty arises, whatever the traffic. -/
theorem a1_no_eight_lanes (aadt : List (Nat × Nat)) (b : Bool) :
    widenDeadline .a1AlvercaCarregado 6 aadt b = none := by
  cases b <;> simp [widenDeadline, triggerYear, widenThreshold]

/-- Example: AADT 35 000 first reached in 2010 on a four-lane section → six lanes in service by 2012-12-31. -/
example : widenDeadline .general 4 [(2009, 34999), (2010, 35000), (2011, 36000)] false = some ⟨2012, 12, 31⟩ := by
  decide

/-! ## Base XXIX — entry into service -/

/-- Source: DL 294/1997 [anexo] art. Base XXIX n.ºs 3–4 (vigor 2008-12-31). A lanço/sublanço may open to traffic
only with a favourable inspection, the accessibility to the existing network of the project in place, and the
minister's authorising despacho. -/
def mayOpenToTraffic (inspectionFavourable accessibilityEstablished ministerDespacho : Bool) : Bool :=
  inspectionFavourable && accessibilityEstablished && ministerDespacho

/-- Source: DL 294/1997 [anexo] art. Base XXIX n.º 5 (vigor 2008-12-31). Latest date to deliver the final as-built
project to InIR: one year from the inspection record of entry into service. -/
def asBuiltDeadline (inspectionRecord : Date) : Date := addYears inspectionRecord 1

/-! ## Base XXXII — demarcation -/

/-- Source: DL 294/1997 [anexo] art. Base XXXII n.º 1 (vigor 2008-12-31). The cadastral plan scale 1:`d` is allowed
iff it is not smaller than 1:2000, i.e. `d ≤ 2000`. -/
def planScaleOk (denominator : Nat) : Bool := 0 < denominator && denominator ≤ 2000

/-- Source: DL 294/1997 [anexo] art. Base XXXII n.º 2 (vigor 2008-12-31). Demarcation and plan due within one year
of the inspection record of entry into service. -/
def demarcationDeadline (inspectionRecord : Date) : Date := addYears inspectionRecord 1

theorem asBuilt_and_demarcation_same_deadline (t : Date) : asBuiltDeadline t = demarcationDeadline t := rfl

/-! ## Base XXXIII — upkeep -/

/-- Source: DL 294/1997 [anexo] art. Base XXXIII n.º 4 (vigor 2008-12-31). Quality-control plan due 180 days after
publication of the new concession bases. -/
def qualityPlanDue (publication : Date) : Date := publication.addDays 180

/-- Source: DL 294/1997 [anexo] art. Base XXXIII n.º 9 (vigor 2008-12-31). O&M manual due 180 days after
publication of the new concession bases. -/
def manualDue (publication : Date) : Date := publication.addDays 180

/-- Outcome of a request subject to tacit approval. -/
inductive Decision where
  | approved
  | rejected
  | pending
  deriving DecidableEq, Repr

/-- Tacit approval after `window` days: `rejectionDay` is the day (counted from presentation) of a rejection, if any;
`elapsed` is the number of days since presentation. -/
def tacit (window elapsed : Nat) (rejectionDay : Option Nat) : Decision :=
  match rejectionDay with
  | some r => if r ≤ window ∧ r ≤ elapsed then .rejected
              else if window < elapsed then .approved else .pending
  | none => if window < elapsed then .approved else .pending

/-- Source: DL 294/1997 [anexo] art. Base XXXIII n.º 5 (vigor 2008-12-31). Quality plan: tacitly approved by InIR
unless rejected in writing within 60 days of presentation. -/
def qualityPlanDecision (elapsed : Nat) (writtenRejectionDay : Option Nat) : Decision :=
  tacit 60 elapsed writtenRejectionDay

/-- Source: DL 294/1997 [anexo] art. Base XXXIII n.º 7 (vigor 2008-12-31). Change of the quality plan: tacitly
authorised unless refused in writing within 60 days of the request. -/
def qualityPlanChange (elapsed : Nat) (writtenRefusalDay : Option Nat) : Decision :=
  tacit 60 elapsed writtenRefusalDay

/-- Source: DL 294/1997 [anexo] art. Base XXXIII n.º 10 (vigor 2008-12-31). O&M manual: tacitly approved unless
rejected in writing within 60 days of presentation. -/
def manualDecision (elapsed : Nat) (writtenRejectionDay : Option Nat) : Decision :=
  tacit 60 elapsed writtenRejectionDay

/-- Source: DL 294/1997 [anexo] art. Base XXXIII n.º 12 (vigor 2008-12-31). Change of the O&M manual: tacitly
authorised unless refused within 30 days of the request. -/
def manualChange (elapsed : Nat) (refusalDay : Option Nat) : Decision :=
  tacit 30 elapsed refusalDay

/-- Source: DL 294/1997 [anexo] art. Base XXXIII n.º 13 (vigor 2008-12-31). Duty to inform users and the
concedente in advance of works that affect normal traffic, except current or urgent maintenance works. -/
def mustInformN13 (affectsTraffic currentOrUrgentMaintenance : Bool) : Bool :=
  affectsTraffic && !currentOrUrgentMaintenance

/-- Source: DL 294/1997 [anexo] art. Base XXXIII n.º 15 (vigor 2008-12-31). Same duty with no exception. -/
def mustInformN15 (affectsTraffic : Bool) : Bool := affectsTraffic

/-- Source: DL 294/1997 [anexo] art. Base XXXIII n.ºs 13 and 15 (vigor 2008-12-31). Combined duty. -/
def mustInform (affectsTraffic currentOrUrgentMaintenance : Bool) : Bool :=
  mustInformN13 affectsTraffic currentOrUrgentMaintenance || mustInformN15 affectsTraffic

/-- Read together, n.º 15 cancels the n.º 13 maintenance exemption. -/
theorem n13_exemption_dead_under_n15 (a m : Bool) : mustInform a m = a := by
  cases a <;> cases m <;> rfl

/-- On day 31 a manual change is tacitly authorised while a quality-plan change is still pending. -/
theorem manual_change_faster : manualChange 31 none = .approved ∧ qualityPlanChange 31 none = .pending := by
  decide

/-- A timely rejection always prevents tacit approval. -/
theorem timely_rejection_blocks (w e r : Nat) (hr : r ≤ w) (he : r ≤ e) :
    tacit w e (some r) = .rejected := by
  simp [tacit, hr, he]

/-! ## Base XXXIV and XXXIV-A — service areas, other infrastructure -/

/-- Source: DL 294/1997 [anexo] art. Base XXXIV n.º 5 (vigor 2008-12-31). A service area must start operating at
the latest six months after the sublanço where it lies enters service. -/
def serviceAreaDeadline (sublancoInService : Date) : Date := addMonths sublancoInService 6

/-- Source: DL 294/1997 [anexo] art. Base XXXIV n.º 6 (vigor 2008-12-31). Distance between consecutive service
areas (positions in metres along the motorway, in order) must not exceed 50 km. -/
def spacingOk : List Nat → Bool
  | a :: b :: rest => b - a ≤ 50000 && spacingOk (b :: rest)
  | _ => true

/-- Source: DL 294/1997 [anexo] art. Base XXXIV n.ºs 8–9 (vigor 2008-12-31). The concessionaire may subconcession
or contract third parties for operating service areas only with prior approval of the contract by the concedente. -/
def thirdPartyContractAllowed (priorApproval : Bool) : Bool := priorApproval

/-- Source: DL 294/1997 [anexo] art. Base XXXIV n.º 1 (vigor 2008-12-31). (Base XXXIV-A n.º 1, merged in the DB
text.) Cession to a third party of other infrastructure (e.g. telecoms) for purposes other than the concession:
only if it does not prejudice the concession object and both the Finance minister and the road minister authorise. -/
def otherInfraCessionAllowed (noPrejudice financeAuth roadAuth : Bool) : Bool :=
  noPrejudice && financeAuth && roadAuth

example : serviceAreaDeadline ⟨2020, 8, 31⟩ = ⟨2021, 2, 28⟩ := by decide
example : spacingOk [0, 50000, 100001] = false := by decide

/-! ## Base XLIII — contractual fines -/

/-- Source: DL 294/1997 [anexo] art. Base XLIII n.º 1 (vigor 2008-12-31). Minimum fine per day / per fault, at
December 2006 values: 7 500 €. -/
def fineMin2006 : Cents := 750000

/-- Source: DL 294/1997 [anexo] art. Base XLIII n.º 1 (vigor 2008-12-31). Maximum fine per day / per fault, at
December 2006 values: 125 000 €. -/
def fineMax2006 : Cents := 12500000

/-- Source: DL 294/1997 [anexo] art. Base XLIII n.º 2 (vigor 2008-12-31). Annual CPI update: compounds the yearly
CPI rates (milli-percent, published for the previous year) in order, flooring each step to the cent. -/
def cpiUpdate (v : Cents) : List Rate → Cents
  | [] => v
  | r :: rs => cpiUpdate (v + v * r / 100000) rs

/-- Source: DL 294/1997 [anexo] art. Base XLIII n.º 1 (vigor 2008-12-31). A fine of `perUnit` per day of delay or
per fault is admissible iff no graver sanction is foreseen and `perUnit` lies within the (updated) bounds. -/
def fineAdmissible (graverSanctionForeseen : Bool) (cpi : List Rate) (perUnit : Cents) : Bool :=
  !graverSanctionForeseen && decide (cpiUpdate fineMin2006 cpi ≤ perUnit) && decide (perUnit ≤ cpiUpdate fineMax2006 cpi)

/-- Source: DL 294/1997 [anexo] art. Base XLIII n.º 1 (vigor 2008-12-31). Total fine: per-unit amount times the
number of days of delay (or of faults). -/
def fineTotal (perUnit : Cents) (units : Nat) : Cents := perUnit * units

/-- Source: DL 294/1997 [anexo] art. Base XLIII n.º 3 (vigor 2008-12-31). Split of a fine between the caução and
operating revenue when the caução is insufficient: `(from caução, from revenue)`. -/
def fineFunding (fine caucao : Cents) : Cents × Cents :=
  let c := min fine (max caucao 0)
  (c, fine - c)

/-- What the minister may do after the compliance period. -/
inductive AfterDeadline where
  | nothingYet
  | newFineOrRescission
  | complied
  deriving DecidableEq, Repr

/-- Source: DL 294/1997 [anexo] art. Base XLIII n.ºs 4–5 (vigor 2008-12-31). When the fine is applied the minister
sets a compliance period; if the concessionaire still has not complied when it ends, a new fine or rescission
(Base XLV) becomes available. -/
def afterDeadline (complied : Bool) (periodEnd today : Date) : AfterDeadline :=
  if complied then .complied
  else if periodEnd < today then .newFineOrRescission
  else .nothingYet

theorem cpiUpdate_mono (rs : List Rate) (hrs : ∀ r ∈ rs, 0 ≤ r) (a b : Cents) (h0 : 0 ≤ a) (hab : a ≤ b) :
    cpiUpdate a rs ≤ cpiUpdate b rs ∧ 0 ≤ cpiUpdate a rs := by
  induction rs generalizing a b with
  | nil => exact ⟨hab, h0⟩
  | cons r rs ih =>
    have hr : 0 ≤ r := hrs r (List.mem_cons_self ..)
    have hrs' : ∀ x ∈ rs, 0 ≤ x := fun x hx => hrs x (List.mem_cons_of_mem _ hx)
    have hm : a * r ≤ b * r := Int.mul_le_mul_of_nonneg_right hab hr
    have hd : a * r / 100000 ≤ b * r / 100000 := Int.ediv_le_ediv (by decide) hm
    have hn : 0 ≤ a * r / 100000 := Int.ediv_nonneg (Int.mul_nonneg h0 hr) (by decide)
    unfold Cents Rate at *
    exact ih hrs' _ _ (by omega) (by omega)

/-- With non-negative CPI rates the updated minimum never exceeds the updated maximum: the frame stays non-empty. -/
theorem fine_frame_nonempty (rs : List Rate) (hrs : ∀ r ∈ rs, 0 ≤ r) :
    cpiUpdate fineMin2006 rs ≤ cpiUpdate fineMax2006 rs :=
  (cpiUpdate_mono rs hrs _ _ (by decide) (by decide)).1

/-- The caução and revenue shares always add up to the fine. -/
theorem fineFunding_sum (f c : Cents) : (fineFunding f c).1 + (fineFunding f c).2 = f := by
  simp only [fineFunding]
  unfold Cents at *; omega

/-! ## Base XLIV — resgate -/

/-- Source: DL 294/1997 [anexo] art. Base XLIV n.º 1 (vigor 1900-01-01). The State may redeem on `rescue` iff it
falls in the last five years of the concession ending on `concessionEnd` and at least one year after notice. -/
def rescueAllowed (concessionEnd notice rescue : Date) : Bool :=
  decide (addYears rescue 5 ≥ concessionEnd) && decide (rescue ≤ concessionEnd) &&
    decide (addYears notice 1 ≤ rescue)

/-- Source: DL 294/1997 [anexo] art. Base XLIV n.ºs 2–3 (vigor 1900-01-01). Whether a contract of the
concessionaire binds the State after resgate: contracts before the notice on conservation and operation of
motorways do; contracts after the notice only with prior authorisation of both ministers. -/
def contractBindsState (beforeNotice conservationOrOperation priorMinisterialAuth : Bool) : Bool :=
  if beforeNotice then conservationOrOperation else priorMinisterialAuth

/-- Source: DL 294/1997 [anexo] art. Base XLIV n.º 4 a) (vigor 1900-01-01). Annuity owed until the end of the term:
mean of the net products (gross revenue minus administration, conservation and operation costs, the new works of
b) excluded) of the seven years before notice. -/
def rescueAnnuity (years : List (Cents × Cents)) : Option Cents :=
  if years.length = 7 then some ((years.map (fun p => p.1 - p.2)).foldl (· + ·) 0 / 7) else none

/-- Source: DL 294/1997 [anexo] art. Base XLIV n.º 4 b) (vigor 1900-01-01). Value of approved new works made since
the notice, less one seventh per full year since completion (floored at zero). -/
def newWorksValue (value : Cents) (yearsSinceCompletion : Nat) : Cents :=
  if 7 ≤ yearsSinceCompletion then 0 else value - value * yearsSinceCompletion / 7

theorem newWorks_zero_after_seven (v : Cents) (n : Nat) (h : 7 ≤ n) : newWorksValue v n = 0 := by
  simp [newWorksValue, h]

theorem newWorks_nonneg (v : Cents) (hv : 0 ≤ v) (n : Nat) : 0 ≤ newWorksValue v n := by
  unfold newWorksValue
  split
  · exact Int.le_refl 0
  · have hn : (n : Int) ≤ 7 := by omega
    have h1 : v * n ≤ v * 7 := Int.mul_le_mul_of_nonneg_left hn hv
    have h2 : v * n / 7 ≤ v * 7 / 7 := Int.ediv_le_ediv (by decide) h1
    have h3 : v * 7 / 7 = v := Int.mul_ediv_cancel v (by decide)
    unfold Cents at *
    omega

/-- Notice given more than five years before the end still allows a rescue once inside the last five years. -/
example : rescueAllowed ⟨2032, 12, 31⟩ ⟨2026, 1, 1⟩ ⟨2028, 1, 1⟩ = true := by decide
/-- A rescue less than a year after notice is not allowed even in the last five years. -/
example : rescueAllowed ⟨2032, 12, 31⟩ ⟨2028, 6, 1⟩ ⟨2029, 1, 1⟩ = false := by decide

/-! ## Base L — reports -/

/-- Source: DL 294/1997 [anexo] art. Base L n.º 1 (vigor 2008-12-31). Annual report to InIR: 30 days after approval
of the annual management report. -/
def annualReportDue (managementReportApproved : Date) : Date := managementReportApproved.addDays 30

/-- Source: DL 294/1997 [anexo] art. Base L n.º 2 a) (vigor 2008-12-31). Management report and accounts to the
Finance minister: 30 days after the annual general meeting approving the accounts. -/
def accountsDue (generalMeeting : Date) : Date := generalMeeting.addDays 30

/-- Source: DL 294/1997 [anexo] art. Base L n.º 2 b) d) (vigor 2008-12-31). Budgets (and their corrections) and other
supporting studies: 30 days after their approval. -/
def budgetsDue (approved : Date) : Date := approved.addDays 30

/-- Source: DL 294/1997 [anexo] art. Base L n.º 2 c) (vigor 2008-12-31). The updated economic-financial study is
presented in the 2nd quarter (April–June) of each year. -/
def economicStudyInWindow (presented : Date) : Bool := 4 ≤ presented.m && presented.m ≤ 6

end Law.Acts.DL_294_1997.P014
