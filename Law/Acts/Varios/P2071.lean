import Law.Common

/-!
# Varios batch 2071: forest aid (Portaria 51/2001), fuel-price portaria (Portaria 428-B/2001), julgados de paz
# opening hours (Portarias 92/2002, 72/2002, 375/2004), electrical-installation fees (Portaria 311/2002), a course
# (Portaria 334/2003), an INFARMED committee (Portaria 1272/2005), a collective-agreement extension
# (Portaria 405/2006), care agreements (Portaria 1396/2007), parking (Portaria 216-B/2008), the SNS payments fund
# (Portaria 1369-A/2008) and SSAP social support (Portaria 1488/2008)

## Articles formalized
* Portaria 51/2001 [anexo] arts. 7 (access: management plan, 3-5 year project, technical capacity, public interest),
  8 (40-120 € per ha per year, 450 000 € per project, computed from costs minus revenues), 15 (contract within 30
  days of the approval notification; optional guarantee).
* Portaria 428-B/2001 art. 2 (entry into force at 0 h on 2001-01-26, the date that the DB prints).
* Portaria 92/2002 [anexo] art. 1, Portaria 72/2002 [anexo] art. 1, Portaria 375/2004 [anexo] art. 2 (opening and
  attendance hours; the attendance window lies inside the opening window in all three).
* Portaria 311/2002 [anexo] arts. 2 (establishment fee: formula as a parameter, €200 minimum, P and L rounded up,
  n.º 4 exclusion from b), modifications priced on new equipment or on the power increase), 3 (preliminary
  authorisation fee, 20 % with €100 minimum), 7 (miscellaneous fees, e) 3 €/kVA within [300, 3000], h) doubling).
* Portaria 334/2003 arts. 3 (two academic years) and 6 (start from 2003-2004).
* Portaria 1272/2005 [anexo] arts. 5 (unanimity, failing which absolute majority of the members present; experts do
  not vote), 7 (three-year renewable term that may end at any time).
* Portaria 405/2006 art. 1 (scope of the extension: a), b), c), n.º 2 pay below RMMG, n.º 4 large-retail exemption).
* Portaria 1396/2007 art. 7 (one-year terms, automatic renewal, 60-day opposition, denúncia with 60 days' notice).
* Portaria 216-B/2008 art. 4 (deviation from parking values for large commercial and logistic sites).
* Portaria 1369-A/2008 [decreto] art. 1 (capital 200 M€ = 2000 units of 100 k€; +600 M€ by 2008-12-31) and
  [anexo] arts. 2 (day-5 notification, day-8 validation, eligible invoices), 4 (loans ≤ 50 % of paid-up units),
  6 (quarterly remuneration, 10-day redemption notice, ACSS validation, set-off of income against debts),
  8 (180-day reimbursement, EURIBOR 1M + 5 bp, +0,1 % per month when late), 9 (day-8 programming, two business days).
* Portaria 1488/2008 art. 2 (who may apply; ascendants under 60 % IAS, or the IAS for a couple).

Nothing triaged (the triage file is empty).

## Modelling choices and readings
* Times of day are minutes after midnight; weekdays follow `Date.weekday` (0 = Monday … 6 = Sunday). Windows are
  half-open `[open, close)`.
* Portaria 72/2002 art. 1 states hours but no weekdays; the weekday set is left as an input.
* Portaria 51/2001 art. 8: the per-hectare-per-year amount is the cost/revenue deficit per hectare and year, capped
  at 120 €; a deficit under 40 € gives no aid under our reading ("variando entre um mínimo de 40") — the other
  reading (raise to 40 €) is not adopted. Per-project cap applied last.
* Portaria 51/2001 art. 15: notification "ao interessado e àquele Instituto" — the 30 days run from the later of the
  two notifications.
* Portaria 311/2002 art. 2 n.º 1: the four formulas are images in the DB ("ver fórmula no documento original"): they
  are a parameter `formula`; the rest of the article (minimum, rounding, exclusion, modifications) is encoded.
* Portaria 311/2002 art. 3: "20% do valor fixado no número anterior" sits in a one-paragraph article, so "número
  anterior" has no referent inside it. Read as "artigo anterior" (the establishment fee), the fee is
  max(20 % × fee, €100); read as art. 2 n.º 2 (€200), it is always €100. Theorem `prelim_readings_agree_iff` shows
  they coincide exactly for establishment fees up to €500 (€500.04 with rounding down to the cent). Recorded as a note (drafting slip), not a finding.
* Portaria 1272/2005 art. 5: absolute majority "dos membros presentes" counts abstentions as not-yes; the unanimity
  clause adds nothing (`unanimity_implies_majority`). No quorum is stated.
* Portaria 1272/2005 art. 7: terms are renewable without limit; year addition does not clamp 29 February.
* Portaria 405/2006 art. 1 n.º 4 applies only to non-affiliated employers; the area conditions use "igual ou
  superior". N.º 2: table pay at or above the RMMG is extended normally.
* Portaria 1396/2007 art. 7: periods are given by their end dates; days are calendar days.
* Portaria 216-B/2008 art. 4: the 2500 m² threshold is read as qualifying only "conjuntos comerciais e
  estabelecimentos comerciais"; the other categories qualify regardless of area.
* Portaria 1369-A/2008 art. 8 n.º 4: "acrescida de 0,1 % ao mês" read as a flat surcharge of 0,1 % per month of
  delay on the amount outstanding; the CEDIC/EURIBOR rates and the CEDIC early-redemption penalty are parameters.
  Art. 9 n.º 3: business days are an input `isBD`; the deadline is met if fewer than two business days lie strictly
  between the occurrence and the communication.
* Portaria 1488/2008 art. 2 d): for a couple the threshold is the IAS amount for the couple's combined income.

## Findings
None.

## Notes (not findings)
* `entry_retroactive_88_days`: withdrawn as a finding. The DB prints that Portaria 428-B/2001,
  which resets the correction factor of the maximum-price formula for petrol and diesel, «entra em
  vigor às 0 horas do dia 26 de Janeiro de 2001» (art. 2), although it was signed on 2001-04-17 and
  published on 2001-04-24. The DB note to the article says that it was rectified by the Declaração
  de Rectificação 10-I/2001 (DR of 2001-04-30), with effects from 2001-04-26. These effects
  indicate that «Janeiro» was corrected to «Abril», and the consolidated text still prints the
  wrong date. The declaration itself is not in the DB, so its text was not read and does not
  confirm it.
* Portaria 311/2002 art. 2 n.os 2 and 6: a transformer replacement that lowers power still pays the €200 minimum
  (`transformer_downsize_pays_minimum`).
* Portaria 1396/2007 art. 7: missing the 60-day opposition window costs at most 60 days, since n.º 2 allows
  denúncia at any time with the same notice (`missed_opposition_costs_at_most_60_days`).
* Portaria 1369-A/2008 art. 1 n.º 3 is a spent 2008 obligation; encoded for the arithmetic only.

## Left out
* Competence and procedure without a decidable condition (who appoints, who approves, internal regulations, the
  content of plans and listings beyond their presence).
-/

namespace Law.Acts.Varios.P2071
open Law

/-! ## Portaria 51/2001 — forest aid -/

/-- Source: Portaria 51/2001 [anexo] art. 7 n.º 1 b) (vigor 1900-01-01). The multi-year project runs 3 to 5 years. -/
def projectYearsOk (years : Nat) : Bool := 3 ≤ years && years ≤ 5

/-- Source: Portaria 51/2001 [anexo] art. 7 (vigor 1900-01-01). Access conditions: management plan with diagnosis
(n.º 1 a), 3-5 year project (n.º 1 b), adequate technical capacity (n.º 2), area of public interest (n.º 3). -/
def accessOk (hasPlan hasProject : Bool) (projectYears : Nat) (technicalCapacity publicInterest : Bool) : Bool :=
  hasPlan && hasProject && projectYearsOk projectYears && technicalCapacity && publicInterest

/-- Source: Portaria 51/2001 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Per-hectare yearly floor, 40 €. -/
def aidMinPerHaYear : Cents := 4000
/-- Source: Portaria 51/2001 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Per-hectare yearly ceiling, 120 €. -/
def aidMaxPerHaYear : Cents := 12000
/-- Source: Portaria 51/2001 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Per-project ceiling, 450 000 €. -/
def aidProjectCap : Cents := 45000000

/-- Source: Portaria 51/2001 [anexo] art. 8 (vigor 1900-01-01). Aid per project: the cost-minus-revenue deficit per
hectare and year, capped at 120 € (none if under 40 €), times hectares and years, capped at 450 000 €. -/
def aid (deficitPerHaYear : Cents) (hectares years : Nat) : Cents :=
  if deficitPerHaYear < aidMinPerHaYear then 0
  else min (min deficitPerHaYear aidMaxPerHaYear * hectares * years) aidProjectCap

theorem aid_le_cap (d : Cents) (h y : Nat) : aid d h y ≤ aidProjectCap := by
  unfold aid; split
  · decide
  · exact Int.min_le_right _ _

theorem aid_nonneg (d : Cents) (h y : Nat) : 0 ≤ aid d h y := by
  unfold aid; split
  · decide
  · rename_i hd
    simp only [aidMinPerHaYear, aidMaxPerHaYear, aidProjectCap] at *
    unfold Cents at *
    have h1 : 0 ≤ min d 12000 := Int.le_min.mpr ⟨by omega, by decide⟩
    have h2 : 0 ≤ min d 12000 * (h : Int) := Int.mul_nonneg h1 (Int.natCast_nonneg _)
    have h3 : 0 ≤ min d 12000 * (h : Int) * (y : Int) := Int.mul_nonneg h2 (Int.natCast_nonneg _)
    exact Int.le_min.mpr ⟨h3, by decide⟩

/-- With a five-year project (the longest art. 7 allows) at the 120 € rate, the 450 000 € project cap starts to
bind above 750 ha. -/
theorem cap_binds_above_750ha_five_years (h : Nat) :
    aid aidMaxPerHaYear h 5 = aidProjectCap ↔ 750 ≤ h := by
  simp only [aid, aidMaxPerHaYear, aidMinPerHaYear, aidProjectCap]
  rw [if_neg (by decide)]
  show min (min (12000 : Int) 12000 * (h : Int) * ((5 : Nat) : Int)) 45000000 = 45000000 ↔ 750 ≤ h
  rw [Int.min_self]
  omega

/-- Source: Portaria 51/2001 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Contract deadline: 30 days from the (later)
notification of approval to the applicant and to IFADAP. -/
def contractDeadline (notifApplicant notifIFADAP : Date) : Date :=
  Date.addDays (if notifApplicant ≤ notifIFADAP then notifIFADAP else notifApplicant) 30

/-- Source: Portaria 51/2001 [anexo] art. 15 (vigor 1900-01-01). Contract in time; a guarantee may be demanded
(n.º 2), so when IFADAP demands it the guarantee must be in place. -/
def contractOk (notifApplicant notifIFADAP signed : Date) (guaranteeDemanded guaranteeGiven : Bool) : Bool :=
  decide (signed ≤ contractDeadline notifApplicant notifIFADAP) && (!guaranteeDemanded || guaranteeGiven)

/-! ## Portaria 428-B/2001 -/

/-- Source: Portaria 428-B/2001 [corpo] art. 2 (vigor 1900-01-01). Entry into force at 0 h on
2001-01-26, as the DB prints it; the article was rectified (see the header notes). -/
def entryIntoForce428B : Date := ⟨2001, 1, 26⟩

/-- Publication date of Portaria 428-B/2001 (DR n.º 96/2001, 3.º suplemento, 2001-04-24), from the act's DB record. -/
def publication428B : Date := ⟨2001, 4, 24⟩

/-- Not a finding (see the header notes): the date that the DB prints is 88 days before the
publication, but art. 2 was rectified with effects from 2001-04-26. -/
theorem entry_retroactive_88_days :
    entryIntoForce428B < publication428B ∧
    publication428B.toDays - entryIntoForce428B.toDays = 88 := by decide

/-! ## Julgados de paz — opening hours -/

/-- A half-open window of minutes after midnight. -/
def inWindow (t a b : Nat) : Bool := a ≤ t && t < b

def isMonFri (wd : Nat) : Bool := wd ≤ 4

/-- Source: Portaria 92/2002 [anexo] art. 1 n.º 2 (vigor 2016-07-09). Seixal: open 9:00-17:00, Monday to Friday. -/
def seixalOpen (wd t : Nat) : Bool := isMonFri wd && inWindow t 540 1020
/-- Source: Portaria 92/2002 [anexo] art. 1 n.º 3 (vigor 2016-07-09). Seixal: attendance 9:00-16:30, Mon-Fri. -/
def seixalAttend (wd t : Nat) : Bool := isMonFri wd && inWindow t 540 990

/-- Source: Portaria 72/2002 [anexo] art. 1 n.º 2 (vigor 2018-06-01). Oliveira do Bairro: open 9:30-12:30 and
13:30-17:30 (weekdays not stated: input). -/
def oliveiraOpen (workday : Bool) (t : Nat) : Bool :=
  workday && (inWindow t 570 750 || inWindow t 810 1050)
/-- Source: Portaria 72/2002 [anexo] art. 1 n.º 3 (vigor 2018-06-01). Oliveira do Bairro: attendance 10:00-12:30 and
13:30-17:00. -/
def oliveiraAttend (workday : Bool) (t : Nat) : Bool :=
  workday && (inWindow t 600 750 || inWindow t 810 1020)

/-- Source: Portaria 375/2004 [anexo] art. 2 n.º 1 (vigor 2018-11-17). Porto: open 9:00-18:30, Mon-Fri. -/
def portoOpen (wd t : Nat) : Bool := isMonFri wd && inWindow t 540 1110
/-- Source: Portaria 375/2004 [anexo] art. 2 n.º 2 (vigor 2018-11-17). Porto: attendance 9:30-18:00, Mon-Fri
(n.º 3: both may be changed by agreement, so these are defaults). -/
def portoAttend (wd t : Nat) : Bool := isMonFri wd && inWindow t 570 1080

theorem seixal_attend_within_open (wd t : Nat) : seixalAttend wd t = true → seixalOpen wd t = true := by
  simp only [seixalAttend, seixalOpen, inWindow, isMonFri, Bool.and_eq_true, decide_eq_true_eq]; omega
theorem oliveira_attend_within_open (w : Bool) (t : Nat) :
    oliveiraAttend w t = true → oliveiraOpen w t = true := by
  simp only [oliveiraAttend, oliveiraOpen, inWindow, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
  intro ⟨hw, ht⟩; exact ⟨hw, by omega⟩
theorem porto_attend_within_open (wd t : Nat) : portoAttend wd t = true → portoOpen wd t = true := by
  simp only [portoAttend, portoOpen, inWindow, isMonFri, Bool.and_eq_true, decide_eq_true_eq]; omega

/-! ## Portaria 311/2002 — electrical installation fees -/

inductive InstKind | generator | substationOrPT | hvLine | other
  deriving DecidableEq, Repr

/-- Source: Portaria 311/2002 [anexo] art. 2 n.º 3 (vigor 1900-01-01). P and L rounded up to integers (inputs in
thousandths). -/
def roundUp (xMilli : Nat) : Nat := (xMilli + 999) / 1000

/-- Source: Portaria 311/2002 [anexo] art. 2 n.º 4 (vigor 1900-01-01). Step-up transformers of power stations,
auxiliary-service transformer stations and emergency sets are outside alínea b). -/
def underAlineaB (kind : InstKind) (stepUpAuxOrEmergency : Bool) : Bool :=
  kind == .substationOrPT && !stepUpAuxOrEmergency

/-- Source: Portaria 311/2002 [anexo] art. 2 n.º 2 (vigor 1900-01-01). Minimum establishment fee, €200. -/
def estMin : Cents := 20000

/-- Source: Portaria 311/2002 [anexo] art. 2 n.os 1-3 (vigor 1900-01-01). Establishment fee: the (missing) formula of
the applicable alínea on rounded-up P and L, never below €200. -/
def estFee (formula : InstKind → Nat → Nat → Cents) (kind : InstKind) (pMilli lMilli : Nat) : Cents :=
  max (formula kind (roundUp pMilli) (roundUp lMilli)) estMin

/-- Source: Portaria 311/2002 [anexo] art. 2 n.os 5-6 (vigor 1900-01-01). The power (in thousandths) on which a
modification is priced: the new equipment's, except a transformer replacement without change of service voltage,
priced on the power increase only. -/
def modificationPower (transformerSwapSameVoltage : Bool) (oldPMilli newPMilli : Nat) : Nat :=
  if transformerSwapSameVoltage then newPMilli - oldPMilli else newPMilli

theorem estFee_ge_min (f : InstKind → Nat → Nat → Cents) (k : InstKind) (p l : Nat) : estMin ≤ estFee f k p l := by
  unfold estFee; exact Int.le_max_right _ _

/-- A transformer swap that lowers power is priced on zero power, yet still pays the €200 minimum. -/
theorem transformer_downsize_pays_minimum (f : InstKind → Nat → Nat → Cents) (oldP newP l : Nat) (h : newP ≤ oldP) :
    estFee f .substationOrPT (modificationPower true oldP newP) l = max (f .substationOrPT 0 (roundUp l)) estMin := by
  simp [estFee, modificationPower, roundUp, Nat.sub_eq_zero_of_le h]

/-- Source: Portaria 311/2002 [anexo] art. 3 (vigor 1900-01-01). Preliminary-authorisation fee, read as 20 % of
the establishment fee with a €100 minimum (reading "artigo anterior"). -/
def prelimFee (est : Cents) : Cents := max (est * 20 / 100) 10000

/-- Source: Portaria 311/2002 [anexo] art. 3 (vigor 1900-01-01). Literal alternative: 20 % of the €200 of art. 2
n.º 2, with the €100 minimum. -/
def prelimFeeLiteral : Cents := max (estMin * 20 / 100) 10000

theorem prelimFeeLiteral_is_100 : prelimFeeLiteral = 10000 := by decide

/-- The two readings coincide exactly while 20 % of the establishment fee (rounded down to the cent) does not
exceed €100, i.e. for fees up to €500.04. -/
theorem prelim_readings_agree_iff (est : Cents) (h : estMin ≤ est) :
    prelimFee est = prelimFeeLiteral ↔ est ≤ 50004 := by
  simp only [prelimFee, prelimFeeLiteral, estMin] at *
  unfold Cents at *
  omega

inductive MiscFee | publicProject | privateInspection | reinspection | typeApproval | privateProject
  | licenceAnnotation | licenceTransfer
  deriving DecidableEq, Repr

/-- Source: Portaria 311/2002 [anexo] art. 7 e) (vigor 2011-11-29). Private-installation project review: 3 €/kVA,
minimum €300, maximum €3000. -/
def privateProjectFee (kVA : Nat) : Cents := min (max (300 * (kVA : Int)) 30000) 300000

/-- Source: Portaria 311/2002 [anexo] art. 7 (vigor 2011-11-29). Miscellaneous fees a)-g), with h) doubling an
inspection or re-inspection (b, c) held on a Saturday, Sunday or holiday at the applicant's request. -/
def miscFee (f : MiscFee) (kVA : Nat) (offDayOnRequest : Bool) : Cents :=
  let base : Cents := match f with
    | .publicProject => 15000
    | .privateInspection => 25000
    | .reinspection => 25000
    | .typeApproval => 80000
    | .privateProject => privateProjectFee kVA
    | .licenceAnnotation => 6000
    | .licenceTransfer => 6000
  let isInspection := f == .privateInspection || f == .reinspection
  if isInspection && offDayOnRequest then 2 * base else base

theorem privateProjectFee_floor (k : Nat) (h : k ≤ 100) : privateProjectFee k = 30000 := by
  unfold privateProjectFee; unfold Cents at *; omega
theorem privateProjectFee_cap (k : Nat) (h : 1000 ≤ k) : privateProjectFee k = 300000 := by
  unfold privateProjectFee; unfold Cents at *; omega
theorem privateProjectFee_mono (a b : Nat) (h : a ≤ b) : privateProjectFee a ≤ privateProjectFee b := by
  unfold privateProjectFee; unfold Cents at *; omega

/-! ## Portaria 334/2003 — course -/

/-- Source: Portaria 334/2003 [decreto] art. 3 (vigor 1900-01-01). Duration: two academic years. -/
def courseYears : Nat := 2

/-- Source: Portaria 334/2003 [decreto] art. 6 (vigor 1900-01-01). May start from academic year 2003-2004
(identified by its first calendar year). -/
def mayStart (firstYear : Nat) : Bool := 2003 ≤ firstYear

/-- The first cohort can complete at the earliest at the end of the 2004-2005 academic year. -/
theorem earliest_completion (s : Nat) (h : mayStart s = true) : 2005 ≤ s + courseYears := by
  simp [mayStart, courseYears] at *; omega

/-! ## Portaria 1272/2005 — committee -/

/-- Source: Portaria 1272/2005 [anexo] art. 5 n.os 2-3 (vigor 1900-01-01). A resolution passes by unanimity or,
failing it, by absolute majority of the voting members present (experts attend without a vote). -/
def passes (present yes : Nat) : Bool := (yes == present && 0 < present) || present < 2 * yes

theorem unanimity_implies_majority (p : Nat) (h : 0 < p) : p < 2 * p := by omega

/-- The unanimity clause never decides a case the majority rule would not. -/
theorem passes_iff_majority (p y : Nat) : passes p y = true ↔ p < 2 * y := by
  simp [passes]; omega

/-- Source: Portaria 1272/2005 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Three-year term (renewable), ending earlier
if it ceases. -/
def termEnd (start : Date) (ceased : Option Date) : Date :=
  let sched : Date := ⟨start.y + 3, start.m, start.d⟩
  match ceased with
  | some c => if c < sched then c else sched
  | none => sched

/-! ## Portaria 405/2006 — extension of collective agreements -/

inductive Retail | none | foodOrMixed | nonFood
  deriving DecidableEq, Repr

structure Employer where
  inArea : Bool             -- one of the listed concelhos
  affiliated : Bool         -- member of an outorgante employers' association
  coveredActivity : Bool
  meatOrHairdressing : Bool -- carnes / penteado e estética
  uacsMember : Bool         -- member of an association inscribed in the UACS
  retail : Retail
  continuousArea : Nat      -- m²
  groupNationalArea : Nat   -- m², accumulated by the company or group

/-- Source: Portaria 405/2006 [corpo] art. 1 n.º 4 (vigor 1900-01-01). Large-retail exemption for non-affiliated
employers. -/
def largeRetailExempt (e : Employer) : Bool :=
  match e.retail with
  | .foodOrMixed => 2000 ≤ e.continuousArea || 15000 ≤ e.groupNationalArea
  | .nonFood => 4000 ≤ e.continuousArea || 25000 ≤ e.groupNationalArea
  | .none => false

/-- Source: Portaria 405/2006 [corpo] art. 1 n.os 1 and 4 (vigor 1900-01-01). The extension covers a worker in a
covered profession: a) non-affiliated employer, except meat and hairdressing/beauty, c) except UACS members, n.º 4
except large retail; b) affiliated employer and worker not represented by the signatory unions. -/
def extended (e : Employer) (workerInProfession workerRepresented : Bool) : Bool :=
  e.inArea && e.coveredActivity && workerInProfession &&
  (if e.affiliated then !workerRepresented
   else !e.meatOrHairdressing && !e.uacsMember && !largeRetailExempt e)

/-- Source: Portaria 405/2006 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Table pay below the RMMG is extended only
where it exceeds the worker's reduced RMMG. -/
def payExtended (pay rmmg reducedRmmg : Cents) : Bool := rmmg ≤ pay || reducedRmmg < pay

/-- N.º 4 never affects affiliated employers. -/
theorem affiliated_ignores_area (e : Employer) (w r : Bool) (h : e.affiliated = true) (a g : Nat) :
    extended { e with continuousArea := a, groupNationalArea := g } w r = extended e w r := by
  simp [extended, h]

/-! ## Portaria 1396/2007 — care agreements -/

/-- Source: Portaria 1396/2007 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Opposition to renewal is effective if
communicated at least 60 days before the end of the current one-year period; otherwise it renews for one year. -/
def oppositionEffective (notice periodEnd : Date) : Bool := notice.toDays + 60 ≤ periodEnd.toDays

/-- Source: Portaria 1396/2007 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Denúncia at any time ends the agreement
60 days after notice. -/
def denunciaEnd (notice : Date) : Date := Date.addDays notice 60

/-- Source: Portaria 1396/2007 [decreto] art. 7 (vigor 1900-01-01). End of the agreement given one notice: at the
period end if it is a timely opposition, otherwise (as denúncia) 60 days after notice. -/
def endDays (notice periodEnd : Date) : Nat :=
  if oppositionEffective notice periodEnd then periodEnd.toDays else notice.toDays + 60

/-- A party that misses the opposition window can still leave, at most 60 days after the period end. -/
theorem missed_opposition_costs_at_most_60_days (n e : Date) (hn : n.toDays ≤ e.toDays) :
    endDays n e ≤ e.toDays + 60 := by
  unfold endDays oppositionEffective; split <;> omega

/-! ## Portaria 216-B/2008 — parking -/

inductive Site | commercial | warehouse | industrialInBusinessPark | heavyIndustry | logistics | other
  deriving DecidableEq, Repr

/-- Source: Portaria 216-B/2008 [corpo] art. 4 (vigor 2008-03-03). Different parking values may be presented,
founded on traffic studies, for commercial sites over 2500 m² of construction and for the listed other sites. -/
def mayDeviateParking (s : Site) (constructionArea : Nat) (trafficStudy : Bool) : Bool :=
  trafficStudy &&
  match s with
  | .commercial => 2500 < constructionArea
  | .other => false
  | _ => true

/-! ## Portaria 1369-A/2008 — SNS payments fund -/

/-- Source: Portaria 1369-A/2008 [decreto] art. 1 n.º 1 (vigor 1900-01-01). Unit value, 100 000 €. -/
def unitValueEuro : Nat := 100000
/-- Source: Portaria 1369-A/2008 [decreto] art. 1 n.os 1 and 3 (vigor 1900-01-01). Initial units 2000; capital
200 M€, to be raised by 600 M€ by 2008-12-31. -/
def initialUnits : Nat := 2000
def initialCapitalEuro : Nat := 200000000
def increaseEuro : Nat := 600000000

theorem capital_consistent :
    initialUnits * unitValueEuro = initialCapitalEuro ∧
    (initialCapitalEuro + increaseEuro) / unitValueEuro = 8000 := by decide

/-- Source: Portaria 1369-A/2008 [anexo] art. 2 n.os 1-2 (vigor 1900-01-01). Monthly cycle: notification to ACSS by
day 5, validation by day 8. -/
def cycleOk (notifDay validationDay : Nat) : Bool := notifDay ≤ 5 && validationDay ≤ 8 && notifDay ≤ validationDay

/-- Source: Portaria 1369-A/2008 [anexo] art. 2 n.os 1 b) and 3 (vigor 1900-01-01). An invoice can be paid through
the Fund if accepted, past its payment limit date, and the supplier's contributory and tax situation is confirmed. -/
def invoiceEligible (accepted : Bool) (dueDate today : Date) (supplierRegular : Bool) : Bool :=
  accepted && decide (dueDate < today) && supplierRegular

/-- Source: Portaria 1369-A/2008 [anexo] art. 4 (vigor 1900-01-01). A loan may be taken if own resources are
insufficient, with prior ministerial authorisation, and the accumulated loans then do not exceed 50 % of the
paid-up units. -/
def loanAllowed (ownInsufficient authorised : Bool) (outstanding newLoan paidUp : Cents) : Bool :=
  ownInsufficient && authorised && decide (2 * (outstanding + newLoan) ≤ paidUp)

/-- Source: Portaria 1369-A/2008 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Redemption request at least 10 days before
the redemption date. -/
def redemptionNoticeOk (request redemption : Date) : Bool := request.toDays + 10 ≤ redemption.toDays

/-- Source: Portaria 1369-A/2008 [anexo] art. 6 n.º 3 (vigor 1900-01-01). ACSS validation is needed if the redemption
leaves the participant's paid-up value below what it owes the Fund. -/
def needsAcssValidation (paidUp redeemed owed : Cents) : Bool := paidUp - redeemed < owed

/-- Source: Portaria 1369-A/2008 [anexo] art. 6 n.os 4-5 (vigor 1900-01-01). Income paid to the participant: the
quarterly remuneration less the CEDIC-style penalty when redeemed off the payment date, and, when in default, after
setting it off against the debt up to that debt. -/
def incomePaidOut (remuneration offDatePenalty : Cents) (inDefault : Bool) (debt : Cents) : Cents :=
  let net := remuneration - offDatePenalty
  if inDefault then net - min net debt else net

/-- Source: Portaria 1369-A/2008 [anexo] art. 8 n.os 1 and 2 (vigor 1900-01-01). Reimbursement deadline 180 days;
rate EURIBOR 1M + 5 bp (milli-percent). -/
def reimbursementDeadline (advance : Date) : Date := Date.addDays advance 180
def advanceRate (euribor1M : Rate) : Rate := euribor1M + 50

/-- Source: Portaria 1369-A/2008 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Late surcharge: 0,1 % per month of delay
after the 180 days, on the amount outstanding (units of 10⁻⁵ cent). -/
def latePenalty (outstanding : Cents) (monthsLate : Nat) : Int := scaled outstanding (100 * monthsLate)

theorem latePenalty_mono (o : Cents) (ho : 0 ≤ o) (a b : Nat) (h : a ≤ b) :
    latePenalty o a ≤ latePenalty o b := by
  unfold latePenalty scaled
  exact Int.mul_le_mul_of_nonneg_left (by omega) ho

/-- Source: Portaria 1369-A/2008 [anexo] art. 9 n.os 1-2 (vigor 1900-01-01). Financial programming due by day 8 of
the first month of each quarter, updated by day 8 of every month. -/
def programmingOnTime (month day : Nat) (isQuarterProgramme : Bool) : Bool :=
  day ≤ 8 && (!isQuarterProgramme || month % 3 == 1)

/-- Business days strictly between `a` and `b` (day numbers). -/
def bdStrictlyBetween (isBD : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter (fun i => 0 < i && isBD (a + i))).length

/-- Source: Portaria 1369-A/2008 [anexo] art. 9 n.º 3 (vigor 1900-01-01). The Fund communicates transfers and
failures within two business days of the occurrence. -/
def communicationOnTime (isBD : Nat → Bool) (occurrence comm : Date) : Bool :=
  occurrence.toDays ≤ comm.toDays && bdStrictlyBetween isBD occurrence.toDays comm.toDays < 2

/-! ## Portaria 1488/2008 — SSAP support -/

inductive Applicant
  | holder                         -- a) active or retired holder
  | survivingSpouseOrPartner       -- b) incl. Lei 7/2001 situation
  | descendant (familyBenefit : Bool)
  | ascendant (dependent : Bool) (couple : Bool) (monthlyIncome : Cents)

/-- Source: Portaria 1488/2008 [corpo] art. 2 (vigor 1900-01-01). Who may apply; a dependent ascendant qualifies
unless own monthly income reaches 60 % of the IAS (or the IAS amount, for a couple). -/
def mayApply (ias : Cents) : Applicant → Bool
  | .holder => true
  | .survivingSpouseOrPartner => true
  | .descendant fb => fb
  | .ascendant dep couple inc => dep && (if couple then inc < ias else 100 * inc < 60 * ias)

/-- Per head, a couple's threshold (half the IAS each) is lower than a single ascendant's 60 %. -/
theorem couple_per_head_stricter (ias : Cents) (h : 0 < ias) : 100 * (ias / 2) < 60 * ias := by
  unfold Cents at *; omega

end Law.Acts.Varios.P2071
