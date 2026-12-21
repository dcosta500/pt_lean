import Law.Common

/-!
# Varios batch 1963 — Despacho 12678/2023 (RNCCI user charges), Lei 9/1979, Lei 75/1998,
# Lei 101/2001, Lei 17/2002, Lei 40/2005

## Articles formalized (text read from `data/dre.sqlite3`)
* `Despacho 12678/2023 [decreto]` (comparticipação da segurança social nos cuidados de apoio social
  da RNCCI):
  - art. 2: when the social security contributes (user charge below the price), how much (the
    difference), the 240 × IAS movable-assets ceiling, and who pays (ISS, or SCML in Lisbon)
    (`ssContribution`, `ssEligible`, `ssPayer`);
  - art. 5 n.º 1: housing expense deduction capped at 1 IAS a month, only if proven (`housingMonthly`);
  - art. 6: RC = (R − D)/12/n, the percentage of the typology, valor dia = RC × PT × 12/365, the
    cap at the price (n.º 5) and the 12 % IAS safeguard of n.os 6–7 (`rcPerCapita`, `monthlyCharge`,
    `dailyCharge`);
  - art. 9: 24-month bar after knowledge of false declarations (`barred`);
  - art. 11 n.º 2: 48-hour deadline to close the file (`instructionDeadline`);
  - art. 12: conditions for revision of the charge and its effective date (`revisionDue`);
  - art. 17: entry into force the day after publication and effects 30 days later (two readings).
* `Lei 9/1979 [corpo] art. 10`: conditions on the pedagogical direction of private and co-operative
  schools (`direcaoOk`).
* `Lei 75/1998 [corpo] art. 1, 2`: eligibility for the State guarantee of child maintenance, its
  end at 18 (or later under CC art. 1905.º n.º 2), and the 1 IAS cap per debtor (`fgadmEligible`,
  `fgadmPayable`, `fgadmWithinCap`).
* `Lei 101/2001 [corpo] art. 2, 3, 5`: the catalogue of crimes admitting covert actions, the
  72-hour tacit validation, the 48-hour report and the 6-month renewable fictitious identity.
* `Lei 17/2002 [corpo] art. 5, 7, 11, 12`: authorised penalty and coima frames, the 90-day minimum
  vacatio of the new Code and the 180-day duration of the authorisation.
* `Lei 40/2005 [corpo] art. 3, 4, 9` (SIFIDE): eligible expense rules, the base/incremental tax
  credit with its caps, the 6-exercise carry-forward and the 5-year duration.

## Modelling choices
* Money in cents (`Cents`), rates in milli-percent (`Rate`). In Despacho art. 6 monthly amounts are
  kept exactly in units of 10⁻⁵ cent (`Cents × Rate`); the daily value is the floor of
  `monthly × 12 / 365` in those units (the despacho states no rounding).
* Art. 6 n.º 3: `n` is the weighted household size from the DL 70/2010 equivalence scale, an input
  given in thousandths (`nW`); the scale itself is not read here. RC is floored to the cent.
* The percentage of the typology PT (annex tables I–III) is an input; the tables are outside this
  batch.
* Art. 6 n.º 6 compares RC with the "valor apurado (VA)": VA is read as the *monthly* value
  RC × PT (same unit as RC and IAS); n.º 7's "RC − 12 % IAS" is then a monthly value, converted to
  a daily one by n.º 4's factor 12/365. Reading VA as the daily value would compare a monthly with a
  daily amount.
* Art. 6 n.º 6 says the charge "pode ser inferior": we apply n.º 7 whenever the condition holds.
* Art. 12 n.º 1 "sempre que seja requerido e se verifiquem as seguintes condições: a) ...; b) ..."
  is read disjunctively (either change suffices); `revision_conjunctive_differs` shows the
  conjunctive reading would refuse revision for an income fall alone.
* Art. 17 "produzindo efeitos 30 dias após a referida data": "referida data" is read as the
  publication date (nearest antecedent, 2023-12-12 from the DB header → 2024-01-11); the alternative
  (entry into force) gives 2024-01-12 (`effects_readings_differ`).
* Hours for the 48/72-hour deadlines; months as a count for the 6-month and 24-month periods.
* Lei 75/1998 art. 1: "nem beneficie nessa medida de rendimentos de outrem" and the means of
  DL 314/78 art. 189.º are named `Bool` inputs. CC art. 1905.º n.º 2 (read from DB, DL 47344/1966
  [anexo]): the pension continues until 25 unless education is completed, freely interrupted, or the
  obligor proves unreasonableness.
* Lei 40/2005 art. 4 n.º 5: the extra 20 pp apply to the part of the expense increase that relates
  to hiring PhDs (`phdIncrease`), and the 1 800 000 € cap applies whenever there is such a part.
* Lei 17/2002 art. 11/12 and Lei 40/2005 art. 9: the start dates (publication of the new Code,
  entry into force of the authorisation law, start of the SIFIDE regime) are inputs; the acts do
  not fix them in the articles read.

## Theorems
* `contribution_plus_charge`: when the SS contributes, user charge + contribution = price.
* `safeguard_leaves_12pct`, `safeguard_lowers`: the n.º 7 branch leaves the household exactly
  12 % IAS of RC and only lowers the charge.
* `negative_charge_example` (see Findings), `contribution_exceeds_price` (see Notes).
* `housing_capped`, `assets_ceiling_inclusive`, `barred_window`.
* `fgadm_cap_independent_of_children`, `fgadm_ends_at_18_without_exception`.
* `sexual_minor_known_agent`, `homicide_needs_unknown_agent`, `tacit_validation`.
* `fictitious_identity_multiple_of_6`.
* `art5_covers_all_crimes`, `coima_frames_overlap`.
* `sifide_le_collecta`, `sifide_incremental_capped`, `opex_cap`.

## Findings
* `negative_charge_example`: Despacho 12678/2023 art. 6 n.º 7 («o valor a pagar pelo utente
  corresponde a: RC - 12 % IAS») has no minimum of zero. Whenever RC < 12 % IAS the condition of
  n.º 6 holds (VA ≥ 0) and the formula gives a negative value. N.º 5 only sets a maximum, and
  neither art. 6 nor art. 2 says that the lowest value is zero. The text is that of Despacho
  5991/2025.

## Notes (not findings)
* Art. 6 n.º 2 calls `n` "o número de elementos" but n.º 3 weights the members by the
  equivalence scale; we use the weighted size.
* `contribution_exceeds_price` is only arithmetic: with that negative value, the difference of
  art. 2 n.º 2 would be larger than the price of the care. It is not a finding, because the
  contribution exists only when the charge «não assegure a totalidade dos encargos com a prestação
  dos cuidados de apoio social» (art. 2 n.º 1): it covers the charges of the care and cannot exceed
  them.
* RC can also be negative when the annualised housing deduction exceeds R; the formula of n.º 7 is
  then negative too.
* Lei 40/2005 art. 4 n.º 1 (as in the DB, vigor 2010-04-29) covers only the tax period starting
  2006-01-01 while art. 9 sets a five-year regime and art. 4 n.º 3 allows carry-forward to the 6th
  following exercise; carry-forward past the regime's term is ordinary survival of an acquired
  deduction, not modelled as a conflict.
* Lei 101/2001 art. 1 n.º 2 says "Política Judiciária" (typo for Polícia), harmless.

## Left out
* Despacho art. 5 n.os 2–4 and art. 11 n.os 1, 3, 4 (procedure); art. 2 n.º 4 definition of movable
  assets (an input total). Lei 101/2001 art. 3 n.º 1 adequacy/proportionality are `Bool` inputs.
-/

namespace Law.Acts.Varios.P1963

open Law

/-! ## Despacho 12678/2023 -/

/-- Source: Despacho 12678/2023 [decreto] art. 5 n.º 1 (vigor 2025-05-29). Monthly housing expense
(rent or mortgage instalment) taken into account, only if proven, up to 1 IAS. -/
def housingMonthly (ias expense : Cents) (proven : Bool) : Cents :=
  if proven then min expense ias else 0

theorem housing_capped (ias e : Cents) (p : Bool) (h : 0 ≤ ias) :
    housingMonthly ias e p ≤ ias := by
  simp only [Cents] at *; unfold housingMonthly; cases p <;> simp <;> omega

/-- Source: Despacho 12678/2023 [decreto] art. 6 n.º 2 (vigor 2025-05-29). RC = (R − D)/12/n, with
R the annual household income, D the annualised housing expense (12 × art. 5 n.º 1 amount) and `nW`
the weighted household size in thousandths (n.º 3); floored to the cent. -/
def rcPerCapita (ias rAnnual housingExp : Cents) (proven : Bool) (nW : Nat) : Cents :=
  (rAnnual - 12 * housingMonthly ias housingExp proven) * 1000 / (12 * (nW : Int))

/-- Source: Despacho 12678/2023 [decreto] art. 6 n.º 1, 6, 7 (vigor 2025-05-29). Monthly user
charge in 10⁻⁵ cent: VA = RC × PT; if RC − VA < 12 % IAS the charge is RC − 12 % IAS. -/
def monthlyCharge (ias rc : Cents) (pt : Rate) : Int :=
  if rc * 100000 - rc * pt < ias * 12000 then rc * 100000 - ias * 12000 else rc * pt

/-- Source: Despacho 12678/2023 [decreto] art. 6 n.º 4, 5 (vigor 2025-05-29). Daily charge
(10⁻⁵ cent): monthly × 12/365 (floored), never above the daily price of the care (`price`, cents). -/
def dailyCharge (ias rc : Cents) (pt : Rate) (price : Cents) : Int :=
  min (monthlyCharge ias rc pt * 12 / 365) (price * 100000)

theorem safeguard_leaves_12pct (ias rc : Cents) (pt : Rate)
    (h : rc * 100000 - rc * pt < ias * 12000) :
    rc * 100000 - monthlyCharge ias rc pt = ias * 12000 := by
  unfold monthlyCharge; simp only [h, if_true]; simp only [Cents] at *; omega

theorem safeguard_lowers (ias rc : Cents) (pt : Rate) :
    monthlyCharge ias rc pt ≤ rc * pt := by
  unfold monthlyCharge; simp only [Cents, Rate] at *; generalize rc * pt = va
  split <;> omega

/-- Source: Despacho 12678/2023 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Movable assets of the
applicant and household at the application date not above 240 × IAS. -/
def ssEligible (ias assets : Cents) : Prop := assets ≤ 240 * ias

theorem assets_ceiling_inclusive (ias : Cents) : ssEligible ias (240 * ias) ∧
    ¬ ssEligible ias (240 * ias + 1) := by
  unfold ssEligible; simp only [Cents] at *; omega

/-- Source: Despacho 12678/2023 [decreto] art. 2 n.º 1, 2 (vigor 1900-01-01). Daily SS contribution
(10⁻⁵ cent): the difference between the price and the user charge, when the charge does not cover
the price and the asset condition holds; otherwise nothing. -/
def ssContribution (ias assets price : Cents) (charge : Int) : Int :=
  if assets ≤ 240 * ias ∧ charge < price * 100000 then price * 100000 - charge else 0

theorem contribution_plus_charge (ias assets price : Cents) (charge : Int)
    (he : assets ≤ 240 * ias) (hc : charge < price * 100000) :
    charge + ssContribution ias assets price charge = price * 100000 := by
  unfold ssContribution; simp only [he, hc, and_self, if_true]; simp only [Cents] at *; omega

/-- Who pays the contribution. -/
inductive Payer | iss | scml
  deriving DecidableEq, Repr

/-- Source: Despacho 12678/2023 [decreto] art. 2 n.º 5, 6 (vigor 1900-01-01). The ISS transfers the
contribution to the support institution; in Lisbon, where SCML promotes and manages the unit, SCML
bears it. -/
def ssPayer (inLisbon scmlPromoter : Bool) : Payer :=
  if inLisbon && scmlPromoter then .scml else .iss

/-- Finding: with RC = 50 €, IAS = 500 € (RC < 12 % IAS = 60 €) and PT = 0 %, the formula of n.º 7
gives −10 € a month, because no minimum of zero is written. -/
theorem negative_charge_example : monthlyCharge 50000 5000 0 < 0 := by decide

private theorem below12 (ias rc pt : Int) (hrc0 : 0 ≤ rc) (hpt : 0 ≤ pt)
    (hrc : rc * 100 < ias * 12) : rc * 100000 - rc * pt < ias * 12000 := by
  have h0 : rc * pt ≥ 0 := Int.mul_nonneg hrc0 hpt
  generalize rc * pt = va at h0 ⊢
  omega

/-- Arithmetic only, not a finding (see the header notes): whenever RC < 12 % IAS the formula is
negative, and the difference of art. 2 n.º 2 computed with it is larger than the price. -/
theorem contribution_exceeds_price (ias rc assets price : Cents) (pt : Rate)
    (hpt : 0 ≤ pt) (hrc0 : 0 ≤ rc) (hrc : rc * 100 < ias * 12) (hp : 0 ≤ price)
    (he : assets ≤ 240 * ias) :
    dailyCharge ias rc pt price < 0 ∧
    ssContribution ias assets price (dailyCharge ias rc pt price) > price * 100000 := by
  simp only [Cents, Rate] at *
  have hm : monthlyCharge ias rc pt < 0 := by
    unfold monthlyCharge
    have h0 : rc * pt ≥ 0 := Int.mul_nonneg hrc0 hpt
    have : rc * 100000 - rc * pt < ias * 12000 := below12 ias rc pt hrc0 hpt hrc
    simp only [this, if_true]; omega
  have hd : dailyCharge ias rc pt price < 0 := by
    unfold dailyCharge
    have : monthlyCharge ias rc pt * 12 / 365 < 0 := by omega
    omega
  refine ⟨hd, ?_⟩
  unfold ssContribution
  have : dailyCharge ias rc pt price < price * 100000 := by omega
  simp only [he, this, and_self, if_true]; omega

/-- Source: Despacho 12678/2023 [decreto] art. 9 (vigor 1900-01-01). False declarations in the means
test that result or may result in undue benefits bar access to any benefit for 24 months after
knowledge of the fact; `monthsSinceKnowledge` counts whole months elapsed. -/
def barred (falseDecl mayYieldUndue : Bool) (monthsSinceKnowledge : Nat) : Prop :=
  falseDecl = true ∧ mayYieldUndue = true ∧ monthsSinceKnowledge < 24

theorem barred_window (m : Nat) : barred true true m ↔ m ≤ 23 := by
  unfold barred; simp; omega

/-- Source: Despacho 12678/2023 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The social security
representative closes the file and fixes the daily charge and contribution within 48 hours after
referral and availability of the art. 10 documents (times in hours). -/
def instructionDeadline (referralH docsH : Nat) : Nat := max referralH docsH + 48

/-- Source: Despacho 12678/2023 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Revision is due on
request when the household changed (a) or household income fell by more than 25 % (b), read
disjunctively. -/
def revisionDue (requested householdChanged : Bool) (prevIncome newIncome : Cents) : Prop :=
  requested = true ∧ (householdChanged = true ∨ (prevIncome - newIncome) * 100 > 25 * prevIncome)

/-- The conjunctive reading of "as seguintes condições". -/
def revisionDueConj (requested householdChanged : Bool) (prevIncome newIncome : Cents) : Prop :=
  requested = true ∧ householdChanged = true ∧ (prevIncome - newIncome) * 100 > 25 * prevIncome

theorem revision_conjunctive_differs :
    revisionDue true false 100000 50000 ∧ ¬ revisionDueConj true false 100000 50000 := by
  unfold revisionDue revisionDueConj; decide

/-- Source: Despacho 12678/2023 [decreto] art. 12 n.º 2 (vigor 1900-01-01). An accepted revision
takes effect on the date the request was filed. -/
def revisionEffect (requestDate : Date) : Date := requestDate

/-- Publication date (DR n.º 238/2023, Série II, 2023-12-12, from the DB header). -/
def despachoPublication : Date := ⟨2023, 12, 12⟩

/-- Source: Despacho 12678/2023 [decreto] art. 17 (vigor 1900-01-01). In force the day after
publication. -/
def despachoInForce : Date := despachoPublication.addDays 1

/-- Source: Despacho 12678/2023 [decreto] art. 17 (vigor 1900-01-01). Effects 30 days after
publication (reading "referida data" = publication). -/
def despachoEffects : Date := despachoPublication.addDays 30

/-- Alternative reading: 30 days after entry into force. -/
def despachoEffectsAlt : Date := despachoInForce.addDays 30

theorem effects_readings_differ :
    despachoInForce = ⟨2023, 12, 13⟩ ∧ despachoEffects = ⟨2024, 1, 11⟩ ∧
      despachoEffectsAlt = ⟨2024, 1, 12⟩ := by decide +kernel

/-! ## Lei 9/1979 -/

/-- A member of the pedagogical direction. -/
structure DirMember where
  /-- highest course level the member's degree qualifies to teach -/
  qualifiesUpTo : Nat
  /-- years of teaching experience -/
  experienceYears : Nat

/-- Source: Lei 9/1979 [corpo] art. 10 (vigor 1900-01-01). A private/co-operative school may operate
only with a pedagogical direction (single or collegial) that includes a representative of the
licence holder, and in which at least one member is qualified to teach the school's highest course
level and has at least two years of teaching experience. -/
def direcaoOk (members : List DirMember) (includesLicenseeRep : Bool) (highestLevel : Nat) : Prop :=
  members ≠ [] ∧ includesLicenseeRep = true ∧
    ∃ m ∈ members, highestLevel ≤ m.qualifiesUpTo ∧ 2 ≤ m.experienceYears

/-! ## Lei 75/1998 -/

/-- Source: Lei 75/1998 [corpo] art. 1 n.º 1 (vigor 2017-06-23). The State guarantees maintenance
when the judicially obliged person does not pay through DL 314/78 art. 189.º means, the child resides
in Portugal, has gross income not above 1 IAS and does not benefit to that extent from the income of
the person who has custody. -/
def fgadmEligible (ias childIncome : Cents) (resident debtorDefaults benefitsFromCustodian : Bool) :
    Prop :=
  resident = true ∧ debtorDefaults = true ∧ childIncome ≤ ias ∧ benefitsFromCustodian = false

/-- Source: Lei 75/1998 [corpo] art. 1 n.º 2 (vigor 2017-06-23), with DL 47344/1966 [anexo] art. 1905
n.º 2. Payment stops at 18, unless the CC art. 1905.º n.º 2 case applies: then until 25 while
education is not completed or freely interrupted and unreasonableness is not proven. -/
def fgadmPayable (age : Nat) (cc1905 completed interrupted unreasonable : Bool) : Prop :=
  age < 18 ∨ (cc1905 = true ∧ age < 25 ∧ completed = false ∧ interrupted = false ∧
    unreasonable = false)

theorem fgadm_ends_at_18_without_exception (age : Nat) (a b c : Bool) :
    fgadmPayable age false a b c ↔ age < 18 := by
  unfold fgadmPayable; simp

/-- Source: Lei 75/1998 [corpo] art. 2 n.º 1 (vigor 2013-01-01). The amounts fixed by the court for
all the children of one debtor may not exceed 1 IAS a month in total. -/
def fgadmWithinCap (ias : Int) (perChild : List Int) : Prop := perChild.sum ≤ ias

theorem fgadm_cap_independent_of_children (ias x : Int) (l : List Int) (hx : 0 ≤ x) :
    fgadmWithinCap ias (x :: l) → fgadmWithinCap ias l := by
  unfold fgadmWithinCap; rw [List.sum_cons]; intro h; omega

/-! ## Lei 101/2001 -/

/-- Crime categories of art. 2 (with the facts the alíneas condition on). -/
inductive CovertCrime
  | homicidio (agentKnown : Bool)                                  -- a)
  | sexual (maxMonths : Nat) (agentKnown victimUnder16OrIncapaz : Bool) -- b)
  | veiculos | escravidaoSequestro | traficoPessoas | terrorismo        -- c) d) e) f)
  | transportes (maxMonths : Nat)                                     -- g)
  | explosivosArmas | rouboBancos | associacaoCriminosa | estupefacientes -- h) i) j) l)
  | branqueamento | corrupcao | fraudeSubsidio | ecoFinOrganizada      -- m) n) o) p)
  | ecoFinInternacional | contrafaccaoMoeda | valoresMobiliarios       -- q) r) s)

/-- Source: Lei 101/2001 [corpo] art. 2 (vigor 2023-02-15). Covert actions are admissible for: a)
voluntary homicide if the agent is unknown; b) sexual crimes punishable above 5 years if the agent is
unknown, or whenever victims under 16 or other incapable persons are referred; g) transport crimes
punishable with 8 years or more; all the other listed categories unconditionally. -/
def covertAdmissible : CovertCrime → Bool
  | .homicidio known => !known
  | .sexual m known minor => decide (60 < m) && (!known || minor)
  | .transportes m => decide (96 ≤ m)
  | _ => true

theorem sexual_minor_known_agent : covertAdmissible (.sexual 72 true true) = true ∧
    covertAdmissible (.sexual 60 false true) = false := by decide

theorem homicide_needs_unknown_agent : covertAdmissible (.homicidio true) = false := by decide

/-- Source: Lei 101/2001 [corpo] art. 3 n.º 2, 3, 4, 5 (vigor 1900-01-01). In an inquérito the
action needs prior MP authorisation and communication to the JIC, and is validated unless the JIC
refuses within 72 hours; in prevention, the JIC (TCIC) authorises on proposal of the MP (DCIAP).
Participation is voluntary and the action must be adequate and proportional (n.º 1, judgment). -/
def covertAuthorised (inquerito mpAuthorised communicated jicAuthorised volunteer adequate : Bool)
    (refusalAtH : Option Nat) (nowH : Nat) : Prop :=
  volunteer = true ∧ adequate = true ∧
    (if inquerito then
      mpAuthorised = true ∧ communicated = true ∧ 72 ≤ nowH ∧
        (match refusalAtH with | none => True | some r => 72 < r)
    else jicAuthorised = true)

theorem tacit_validation :
    covertAuthorised true true true false true true none 72 := by
  unfold covertAuthorised; decide

/-- Source: Lei 101/2001 [corpo] art. 3 n.º 6 (vigor 1900-01-01). The PJ reports the covert agent's
intervention within 48 hours of its end (hours). -/
def reportDeadline (endH : Nat) : Nat := endH + 48

/-- Source: Lei 101/2001 [corpo] art. 5 n.º 3 (vigor 1900-01-01). A fictitious identity is valid for
six months, renewable for equal periods: months of validity after `renewals` renewals. -/
def identityMonths (renewals : Nat) : Nat := 6 * (renewals + 1)

theorem fictitious_identity_multiple_of_6 (k : Nat) :
    identityMonths k % 6 = 0 ∧ 6 ≤ identityMonths k := by
  unfold identityMonths; omega

/-! ## Lei 17/2002 -/

/-- Crime types of art. 4 n.º 1 a)–g). -/
inductive Art4 | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Authorised frame: maximum prison (months) and maximum fine days (`none` = no fine alternative). -/
structure CrimeFrame where
  maxPrisonMonths : Nat
  maxFineDays : Option Nat
  deriving DecidableEq, Repr

/-- Source: Lei 17/2002 [corpo] art. 5 (vigor 1900-01-01). Authorised sanctions: a), b), d), g)
prison up to 3 years or fine up to 360 days; f) prison up to 3 years; c), e) prison up to 1 year or
fine up to 120 days. -/
def art5Frame : Art4 → CrimeFrame
  | .a | .b | .d | .g => ⟨36, some 360⟩
  | .f => ⟨36, none⟩
  | .c | .e => ⟨12, some 120⟩

/-- Every art. 4 crime has a frame, and only f) lacks a fine alternative. -/
theorem art5_covers_all_crimes (x : Art4) :
    (art5Frame x).maxFineDays = none ↔ x = .f := by cases x <;> decide

/-- Source: Lei 17/2002 [corpo] art. 7 (vigor 1900-01-01). Authorised coima frame (cents) for the
art. 6 n.º 1 offences: 3 000–30 000 € for legal persons, 750–7 500 € for natural persons. -/
def coimaFrame (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (300000, 3000000) else (75000, 750000)

theorem coima_frames_overlap :
    (coimaFrame true).1 < (coimaFrame false).2 ∧
    (coimaFrame true).2 = 10 * (coimaFrame true).1 ∧
    (coimaFrame false).2 = 10 * (coimaFrame false).1 := by decide

/-- Source: Lei 17/2002 [corpo] art. 11 (vigor 1900-01-01). The new Code may not enter into force
before 90 days have elapsed after its publication. -/
def codeEntryAllowed (codePublication entry : Date) : Prop :=
  codePublication.addDays 90 ≤ entry

/-- Source: Lei 17/2002 [corpo] art. 12 (vigor 1900-01-01). The authorisation lasts 180 days from
the law's entry into force: it can be used on day `d` iff `d` is before the end of that period. -/
def authorisationValid (lawInForce d : Date) : Prop :=
  lawInForce ≤ d ∧ d < lawInForce.addDays 180

/-! ## Lei 40/2005 (SIFIDE) -/

/-- Source: Lei 40/2005 [corpo] art. 3 n.º 1 d) (vigor 1900-01-01). Operating expenses count only
up to 55 % of R&D personnel remuneration of the exercise. -/
def eligibleOpex (opex personnelPay : Cents) : Cents := min opex (personnelPay * 55 / 100)

theorem opex_cap (o p : Cents) : eligibleOpex o p ≤ p * 55 / 100 := by
  simp only [Cents] at *; unfold eligibleOpex; omega

/-- Source: Lei 40/2005 [corpo] art. 3 n.º 2, 3 (vigor 1900-01-01). Patent registration and
maintenance costs (g) count only for SMEs; entities of e) cannot deduct expenses of projects
carried out on behalf of third parties. -/
def expenseCountable (isPatentCost isSME isEntityE onBehalfOfThirdParty : Bool) : Bool :=
  (!isPatentCost || isSME) && !(isEntityE && onBehalfOfThirdParty)

/-- Source: Lei 40/2005 [corpo] art. 4 n.º 1, 5 (vigor 2010-04-29). Tax credit (10⁻⁵ cent) for
R&D expenses net of non-repayable State grants: 32,5 % base plus 50 % of the increase over the
average of the two previous exercises (70 % on the part of the increase relating to hiring PhDs),
the incremental part capped at 1 500 000 € (1 800 000 € when there is a PhD part). -/
def sifideCredit (expenses prev1 prev2 phdIncrease : Cents) : Int :=
  let base := expenses * 32500
  let incr := max 0 (expenses * 2 - (prev1 + prev2)) / 2
  let phd := min phdIncrease incr
  let cap : Int := if phd > 0 then 180000000 * 100000 else 150000000 * 100000
  base + min (incr * 50000 + phd * 20000) cap

/-- Source: Lei 40/2005 [corpo] art. 4 n.º 1, 3 (vigor 2010-04-29). Deduction in the year is limited
to the IRC collecta (art. 83.º CIRC amount); the rest may be carried forward up to the 6th following
exercise. Returns (deducted now, carried forward). -/
def sifideApply (credit collecta : Int) : Int × Int :=
  (min credit collecta, credit - min credit collecta)

/-- Source: Lei 40/2005 [corpo] art. 4 n.º 3 (vigor 2010-04-29). Carried-forward credit can be used
in exercise `useYear` iff it is within the 6 exercises following `expenseYear`. -/
def carryForwardUsable (expenseYear useYear : Nat) : Prop :=
  expenseYear < useYear ∧ useYear ≤ expenseYear + 6

theorem sifide_le_collecta (c k : Int) : (sifideApply c k).1 ≤ k ∧
    (sifideApply c k).1 + (sifideApply c k).2 = c := by
  unfold sifideApply; constructor <;> omega

theorem sifide_incremental_capped (e p1 p2 phd : Cents) :
    sifideCredit e p1 p2 phd ≤ e * 32500 + 180000000 * 100000 := by
  simp only [Cents] at *; unfold sifideCredit; dsimp only; split <;> omega

/-- Source: Lei 40/2005 [corpo] art. 9 (vigor 1900-01-01). The regime is in force for five years
from its start date `start` (an input). -/
def sifideInForce (start d : Date) : Prop :=
  start ≤ d ∧ d < ⟨start.y + 5, start.m, start.d⟩

end Law.Acts.Varios.P1963
