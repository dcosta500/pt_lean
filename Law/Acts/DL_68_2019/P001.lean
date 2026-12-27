import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei 68/2019 (Programa de Apoio ao Arrendamento), batch 001

**Revoked text.** DL 97/2026 [decreto] art. 17 revoked the act with effects from 1 September 2026
(art. 18 n.º 1 a)). The base still gives these articles as in force. The module describes the
revoked text; contracts framed under it keep their tax effects (art. 15 n.º 2 of DL 97/2026).

## Articles formalized
* art. 6 (purposes, temporary-residence tenants, minimum terms and renewals), art. 10 (rent limits:
  general limit, 80 % specific limit for a dwelling or a part of it, sublease rule, exclusion of
  art. 1078 CC charges), art. 11 n.º 5 (when the inscription of a lodging ceases), art. 12 (income
  eligibility, personal requirements), art. 14 (annual household income RA and monthly income RMM),
  art. 15 (35 % effort rate, student households), art. 19 (framing of a contract: requirements,
  20-day deadline, ex officio framing, cessation, cap on contracts), art. 22 (breaches, effect of
  discrepant information, five-year bar, loss of support / repayment), art. 23 (compatibility of
  municipal programmes, 30-day answer), art. 28 (30-day deadline for the three portarias).

Also used, outside the batch (cited in `Source:` lines): art. 7 (mandatory insurance, for art. 19)
and art. 20 n.º 4 (loss of tax benefits, for art. 22).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent. 80 % is `80000`, 35 % is `35000`. The statute never
  says how to round. The 80 % limit is `ref * 80 / 100` with floor division; because rents are whole
  cents, `rent <= floor(x)` is exactly `rent <= x` (theorem `rent_le_specificLimit_iff`), so the
  comparison is exact. Only `repayment` sees the rounding.
* Everything the statute leaves to portaria is a parameter: the general rent limit by typology, the
  reference rent, the income eligibility limit, whether the typology is adequate, the monthly
  amounts of art. 13 n.º 2 (art. 13 is not in this batch; `studentAmounts` is their sum).
  "Coeficiente de atualização" (art. 10 n.º 1): the limits passed in are taken to be the
  already-updated ones.
* Art. 2 n.º 2 (read for context): contracts of art. 2 n.º 1 b) are outside chapter III, so arts.
  12, 14, 15 are not applied to them (`ContractKind.leaseForSublease`). Art. 10 n.º 4: for that kind
  the specific limit does not apply.
* Art. 6 n.º 5: a renewal may be shorter than five years only if the temporary purpose is kept. Read
  contrapositively: a temporary contract renewed with a permanent purpose must be renewed for at
  least five years. A permanent contract may be renewed for any positive period (n.º 3: "por período
  estipulado entre as partes"). The nine-month floor of n.º 4 is for the initial term only.
* Art. 11 n.º 5 "cessa mediante notificação ao prestador, com o cancelamento [...] ou com o decurso
  do prazo de dois anos": the notification is how the inscription ceases, and the two causes are the
  cancellation and the lapse. Other reading: notification, cancellation and lapse are three separate
  causes, and the last two need no notification. The two years are a duration: their last day still
  counts.
* Art. 14 n.º 2: the average over six months times 12 is exactly twice the six-month total. N.º 3
  says grants "podem" be included: the includable ones are identified by `grantIncludable`; their
  value for annual income (`annualValue`) is an input, since the text does not say how a grant is
  annualised. The grants are added only in the six-month method (n.º 3 refers to "o RA a que se
  refere o número anterior"). N.º 5: RMM = RA/12 is a fraction, so comparisons are cross-multiplied.
* Art. 15 n.º 2 "a taxa de esforço é calculada acrescendo o valor correspondente às quantias
  mensais": the rent cap is 35 % of the RMM (computed without the dependent students, art. 14 n.º 4)
  plus the sum of their monthly amounts; n.º 3, where the cap of a household of students is the sum
  itself, supports this. Other reading: 35 % of the RMM plus the amounts. With an RMM of 1 000 € and
  amounts of 200 €, the cap is 550 € here and 420 € there.
* Art. 19 n.º 1 c): insurance is required only where art. 7 makes it mandatory: leases of art. 2
  n.º 1 a) not concluded by a public entity. The sublease of art. 2 n.º 1 c) is read as not covered,
  since art. 7 n.º 1 does not name it; other reading: art. 2 n.º 3 extends the duty to it.
* Art. 19: n.º 3 ("após o cumprimento do disposto no número anterior") is read as: the proofs must
  be submitted within 20 days of the registration. The text does not say what happens if they are
  late; here a late submission means no automatic framing. N.º 5 (kind b): framing is by the IHRU;
  the landlord submission step is not required, requirements b) and c) of n.º 1 still apply (reading
  of "com as devidas adaptações"). N.º 8: the cap is an optional number of contracts.
* Arts. 19 n.º 2 and 23 n.º 6: the 20 and 30 days are acts in an administrative procedure, counted
  in working days (`Law.Prazos.fimDiasUteis`, CPA art. 87), with the national holidays; regional and
  municipal holidays are not in the calendar. Other reading: consecutive days.
* Art. 22 n.º 3: the bar lasts "cinco anos a contar da data da ocorrência": five years = 60 months,
  and the fifth anniversary is still barred (CC art. 279 c)). Art. 22 n.º 4 b): the repayment is
  months in breach times (reference rent minus the applicable maximum rent).
* Art. 23 n.º 2: "assegurem o cumprimento" is read as: the municipal programme is at least as
  demanding as each of the four items. A municipal programme is described by its figures; "limites
  de renda" is a Bool because the art. 10 limits depend on portaria.
* Art. 12 n.º 2 a): "em vigor para o período mínimo de nove meses a partir da data de registo" is
  read as: permit valid on the registration date and not expiring before registration + 9 months.
* Art. 28: the publication date 2019-05-22 is taken from the DB header of the act. The 30th day,
  2019-06-21, is a Friday, so no rule on Sundays or holidays moves it.

## Findings
None. The act of the one former finding was revoked; see the first note below.

## Observations (not findings)
* `income_at_limit_not_eligible_not_breach` (art. 12 n.º 1 against art. 22 n.º 2 a)) is not a
  finding for the law in force: DL 97/2026 [decreto] art. 17 revoked «os Decretos-Leis n.os 68/2019,
  de 22 de maio, e 69/2019, de 22 de maio», with effects from 1 September 2026 (art. 18 n.º 1 a)).
  The theorem stays as a property of the revoked text: at RA equal to the limit the candidate is
  ineligible («inferior aos limites»), yet the discrepancy is without effect (RA «superior ao limite
  de elegibilidade»). Even there it depends on reading art. 12 n.º 1 without the portaria: table I
  of Portaria 175/2019, also revoked, sets the maximum «Até ao limite do 6.º escalão do IRS ou, se
  inferior, até 38 632,00 (euro)», and with the limit itself eligible the two articles agree.

Cross references, not proved:
Art. 22 n.º 4 a) points to the "cessação do enquadramento prevista no n.º 5 do artigo 19.º", but
art. 19 n.º 5 is about framing ex officio; cessation is art. 19 n.º 7 a) (which itself points back
to art. 22 n.º 4). Art. 23 n.º 6 starts the 30 days from "a comunicação prevista no n.º 3", but the
municipal communication is in n.º 4. Both are read here as pointing to the evident provision.

## Left out
Art. 6 n.º 1 only as the purposes type. Art. 6 n.º 2 domicile "nos termos da portaria" is a Bool.
Art. 11 n.º 1-4 (platform, certificate content, responsibility of the provider), art. 14 n.º 1 the
content of art. 5 of DL 120/2018 (the sum is an input), art. 19 n.º 6 (framing covers renewals and
transfers: they are not cessation causes in `framingCeases`), art. 22 n.º 5, 6 (competence, tax
enforcement), art. 23 n.º 3, 4, 5 (procedure), art. 28 a)-c) as to the content of the portarias.
-/

namespace Law.Acts.DL_68_2019.P001

open Law
open Law.Prazos (addMonths fimDiasUteis)

/-- Kinds of contract covered by the decree-law (art. 2 n.º 1 a), b), c)). -/
inductive ContractKind
  /-- a): lease of a dwelling. -/
  | lease
  /-- b): lease for subletting, tenant being the IHRU, a municipality or another public body. -/
  | leaseForSublease
  /-- c): the sublease. -/
  | sublease
  deriving DecidableEq, Repr

/-- The parties named in art. 22. -/
inductive Party | provider | candidate
  deriving DecidableEq, Repr

/-! ## Art. 6: purposes and terms -/

/-- Source: DL 68/2019 [corpo] art. 6 n.º 1 (vigor 2022-12-31). The two permitted purposes of a
lease under the programme. -/
inductive Purpose
  | permanentResidence
  | temporaryResidence
  deriving DecidableEq, Repr

/-- Source: DL 68/2019 [corpo] art. 6 n.º 3 (vigor 2022-12-31). Minimum term of a
permanent-residence lease: five years, in months. -/
def permanentMinMonths : Nat := 60

/-- Source: DL 68/2019 [corpo] art. 6 n.º 4 (vigor 2022-12-31). Minimum term of a
temporary-residence lease: nine months. -/
def temporaryMinMonths : Nat := 9

/-- Source: DL 68/2019 [corpo] art. 6 n.º 3 e 4 (vigor 2022-12-31). The initial term in months is
valid if it reaches the minimum for the purpose. -/
def initialTermValid (p : Purpose) (months : Nat) : Prop :=
  match p with
  | .permanentResidence => permanentMinMonths ≤ months
  | .temporaryResidence => temporaryMinMonths ≤ months

instance (p : Purpose) (m : Nat) : Decidable (initialTermValid p m) := by
  unfold initialTermValid; cases p <;> infer_instance

/-- Source: DL 68/2019 [corpo] art. 6 n.º 5 (vigor 2022-12-31). A renewal of a lease that began as
temporary residence must be at least five years unless the temporary purpose is kept; a permanent
lease renews for any period the parties stipulate. -/
def renewalTermValid (original renewed : Purpose) (months : Nat) : Prop :=
  0 < months ∧ (original = .temporaryResidence → renewed = .permanentResidence → permanentMinMonths ≤ months)

/-- Source: DL 68/2019 [corpo] art. 6 n.º 2 (vigor 2022-12-31). A temporary-residence tenant must
have a tax domicile in a municipality other than that of the property, and satisfy the conditions of
the portaria (`portariaOk`). -/
def temporaryTenantAllowed (taxDomicileMunicipality propertyMunicipality : Nat) (portariaOk : Bool) : Prop :=
  taxDomicileMunicipality ≠ propertyMunicipality ∧ portariaOk = true

/-! ## Art. 10: rent limits -/

/-- Source: DL 68/2019 [corpo] art. 10 n.º 2 (vigor 2022-12-31). 80 % of the reference rent, in
milli-percent. -/
def specificLimitRate : Rate := (80000 : Int)

/-- Source: DL 68/2019 [corpo] art. 10 n.º 2 (vigor 2022-12-31). Specific rent limit of a dwelling:
80 % of its reference rent (floor to the cent). -/
def specificLimitDwelling (ref : Cents) : Cents := ref * specificLimitRate / 100000

/-- Source: DL 68/2019 [corpo] art. 10 n.º 3 (vigor 2022-12-31). Specific rent limit of a part of a
dwelling: 80 % of the reference rent of that part. -/
def specificLimitPart (refPart : Cents) : Cents := refPart * specificLimitRate / 100000

/-- Source: DL 68/2019 [corpo] art. 10 n.º 4 (vigor 2022-12-31). The specific limit applies to every
contract except the lease for subletting (art. 2 n.º 1 b)) of the same lodging, to which only the
general limit applies. -/
def specificLimitApplies (k : ContractKind) : Prop := k ≠ .leaseForSublease

/-- Source: DL 68/2019 [corpo] art. 10 n.º 1 (vigor 2022-12-31). Monthly rent (without charges)
respects the general limit by typology and, where it applies, the specific limit; `ref` is the
reference rent of the dwelling (or of the part). -/
def rentWithinLimits (k : ContractKind) (rent generalLimit ref : Cents) : Prop :=
  rent ≤ generalLimit ∧ (specificLimitApplies k → rent ≤ specificLimitDwelling ref)

/-- Source: DL 68/2019 [corpo] art. 10 n.º 5 (vigor 2022-12-31). The limits apply to the rent
without the expenses of art. 1078 CC. -/
def rentForLimits (totalPayable charges : Cents) : Cents := totalPayable - charges

/-- The decision for a payable total and its art. 1078 charges, using `rentForLimits`. -/
def totalWithinLimits (k : ContractKind) (totalPayable charges generalLimit ref : Cents) : Prop :=
  rentWithinLimits k (rentForLimits totalPayable charges) generalLimit ref

theorem rent_le_specificLimit_iff (rent ref : Int) :
    rent ≤ specificLimitDwelling ref ↔ rent * 100000 ≤ ref * specificLimitRate := by
  unfold specificLimitDwelling specificLimitRate
  have h : (0 : Int) < 100000 := by decide
  rw [Int.le_ediv_iff_mul_le h]

theorem specificLimit_le_ref (ref : Int) (h : 0 ≤ ref) : specificLimitDwelling ref ≤ ref := by
  unfold specificLimitDwelling specificLimitRate
  show (ref * 80000 / 100000 : Int) ≤ ref
  omega

/-- A payable total may exceed the limits when the excess is only art. 1078 charges. -/
theorem charges_do_not_count (k : ContractKind) (rent charges generalLimit ref : Int) :
    totalWithinLimits k (rent + charges) charges generalLimit ref ↔ rentWithinLimits k rent generalLimit ref := by
  unfold totalWithinLimits rentForLimits
  have : rent + charges - charges = rent := by omega
  rw [this]

/-- The lease for subletting escapes the 80 % limit: with a sublease on the same lodging the landlord of the head lease
may charge up to the general limit even above 80 % of the reference. -/
theorem head_lease_no_specific_limit (rent generalLimit ref : Int) (h : rent ≤ generalLimit) :
    rentWithinLimits .leaseForSublease rent generalLimit ref := by
  refine ⟨h, fun hk => absurd rfl hk⟩

/-- The same rent is refused for the sublease when it exceeds 80 % of the reference. -/
theorem sublease_bound_binds : ¬ rentWithinLimits .sublease 90000 100000 100000 := by
  unfold rentWithinLimits specificLimitApplies specificLimitDwelling specificLimitRate
  decide

/-! ## Art. 11 n.º 5: end of the inscription -/

/-- The inscription ceases by notification to the provider, for one of two causes: the cancellation
of art. 22 n.º 3, or two full years from the inscription with no lease of that lodging framed.
Source: DL 68/2019 [corpo] art. 11 n.º 5 (vigor 2022-12-31). -/
def inscriptionCeases (notified cancelledArt22 : Bool) (inscribed today : Date)
    (framingDates : List Date) : Bool :=
  let end2 := addMonths inscribed 24
  notified && (cancelledArt22 ||
    (decide (end2 < today) && !(framingDates.any fun d => decide (inscribed ≤ d ∧ d ≤ end2))))

/-- A framing within the two years prevents the lapse, even with a notification. -/
theorem framing_prevents_lapse (inscribed today d : Date) (h1 : inscribed ≤ d)
    (h2 : d ≤ addMonths inscribed 24) :
    inscriptionCeases true false inscribed today [d] = false := by
  unfold inscriptionCeases
  simp [h1, h2]

/-- A notification with no cause after one month does nothing. Inscribed on 2024-03-10, the lodging
is still inscribed on 2026-03-10; a notification on the next day ends it. -/
example : inscriptionCeases true false ⟨2026, 1, 10⟩ ⟨2026, 2, 10⟩ [] = false ∧
    [10, 11].map (fun d => inscriptionCeases true false ⟨2024, 3, 10⟩ ⟨2026, 3, d⟩ []) =
      [false, true] ∧
    inscriptionCeases false false ⟨2024, 3, 10⟩ ⟨2026, 3, 11⟩ [] = false := by
  decide

/-! ## Art. 22 n.º 3: bar after a breach (placed before art. 12 which uses it) -/

/-- Source: DL 68/2019 [corpo] art. 22 n.º 3 (vigor 1900-01-01). The bar on a new inscription or
candidacy lasts five years (60 months) from the date of the occurrence. -/
def barEnd (occurrence : Date) : Date := addMonths occurrence 60

/-- Source: DL 68/2019 [corpo] art. 22 n.º 3 (vigor 1900-01-01). On `on` a person is barred if the
five years from some breach have not yet run out; their last day counts. -/
def barred (breaches : List Date) (on : Date) : Bool :=
  breaches.any fun o => decide (o ≤ on ∧ on ≤ barEnd o)

/-! ## Art. 12: eligibility -/

/-- Nationality of a person on a candidacy (art. 12 n.º 2 a)). -/
inductive Nationality
  | portuguese
  | euMember
  /-- other: the start and end dates of the residence or stay permit, if any. -/
  | other (permit : Option (Date × Date))

/-- Source: DL 68/2019 [corpo] art. 12 n.º 2 a) (vigor 1900-01-01). Portuguese or EU citizen, or
other with a permit in force on the registration date and until at least nine months after it. -/
def nationalityOk (n : Nationality) (registration : Date) : Bool :=
  match n with
  | .portuguese => true
  | .euMember => true
  | .other none => false
  | .other (some (from_, to_)) => decide (from_ ≤ registration) && decide (addMonths registration 9 ≤ to_)

/-- Source: DL 68/2019 [corpo] art. 12 n.º 2 (vigor 1900-01-01). A person may be part of a candidacy
if the nationality requirement holds and no breach under art. 22 n.º 3 bars them on the registration
date (`candidateBreaches`: dates of breaches imputable to the candidate). -/
def personMayApply (n : Nationality) (registration : Date) (candidateBreaches : List Date) : Bool :=
  nationalityOk n registration && !barred candidateBreaches registration

/-- Source: DL 68/2019 [corpo] art. 12 n.º 1 (vigor 1900-01-01). A household may register a
candidacy only if its annual income is strictly below the limit fixed by portaria. -/
def householdIncomeEligible (ra limit : Cents) : Prop := ra < limit

/-- A permit expiring exactly nine months after registration suffices; one day earlier does not. -/
theorem permit_nine_month_edge :
    nationalityOk (.other (some (⟨2020, 1, 1⟩, ⟨2021, 4, 15⟩))) ⟨2020, 7, 15⟩ = true ∧
    nationalityOk (.other (some (⟨2020, 1, 1⟩, ⟨2021, 4, 14⟩))) ⟨2020, 7, 15⟩ = false := by
  decide

/-- Someone in breach on 2020-03-10 may apply again on 2025-03-11, not the day before. -/
theorem bar_five_years_edge :
    barred [⟨2020, 3, 10⟩] ⟨2025, 3, 10⟩ = true ∧ barred [⟨2020, 3, 10⟩] ⟨2025, 3, 11⟩ = false := by
  decide

/-! ## Art. 14: income -/

/-- A grant, scholarship or subsidy already awarded (art. 14 n.º 3). -/
structure Grant where
  /-- Date payment starts. -/
  paymentStart : Date
  /-- Planned duration in months. -/
  durationMonths : Nat
  /-- Value brought into annual income if included (the statute does not say how to annualise). -/
  annualValue : Cents

/-- Source: DL 68/2019 [corpo] art. 14 n.º 3 (vigor 2022-12-31). A grant may be counted if payment
starts no later than six months after the registration date and its planned duration is at least
nine months. -/
def grantIncludable (registration : Date) (g : Grant) : Bool :=
  decide (g.paymentStart ≤ addMonths registration 6) && decide (9 ≤ g.durationMonths)

/-- A candidate's income facts. -/
structure Candidate where
  /-- Dependent student or trainee under art. 13: excluded from RA (art. 14 n.º 4). -/
  dependentStudent : Bool
  /-- Is the liquidation of last year's IRS available? -/
  irsAvailable : Bool
  /-- Income of art. 5 DL 120/2018 in the latest IRS declaration whose liquidation is available. -/
  irsIncome : Cents
  /-- Candidate opted for the six-month method. -/
  optsSixMonths : Bool
  /-- Total income received in the last six months. -/
  lastSixMonths : Cents
  /-- Grants the candidate would like to count. -/
  grants : List Grant

/-- Source: DL 68/2019 [corpo] art. 14 n.º 2 (vigor 2022-12-31). Annual income by the six-month
method: monthly average times 12. Exactly twice the six-month total. -/
def sixMonthAnnual (total : Cents) : Cents := 2 * total

/-- Source: DL 68/2019 [corpo] art. 14 n.º 1, 2 e 3 (vigor 2022-12-31). Annual income of one
candidate: the IRS figure, or the six-month method when the IRS liquidation is not available or the
candidate opts for it (adding the includable grants). -/
def candidateAnnual (registration : Date) (c : Candidate) : Cents :=
  if !c.irsAvailable || c.optsSixMonths then
    sixMonthAnnual c.lastSixMonths +
      ((c.grants.filter fun g => grantIncludable registration g).map (·.annualValue)).foldl (· + ·) 0
  else c.irsIncome

/-- Source: DL 68/2019 [corpo] art. 14 n.º 1 e 4 (vigor 2022-12-31). Annual household income RA: sum
over the candidates, leaving out the dependent students of art. 13. -/
def annualIncome (registration : Date) (cs : List Candidate) : Cents :=
  ((cs.filter fun c => !c.dependentStudent).map (candidateAnnual registration)).foldl (· + ·) 0

/-- Source: DL 68/2019 [corpo] art. 14 n.º 5 (vigor 2022-12-31). The average monthly income RMM is
RA/12, so `RMM <= x` holds iff `RA <= 12 * x`. -/
def rmmAtMost (ra x : Cents) : Prop := ra ≤ 12 * x

/-- Dependent students never change RA. -/
theorem student_not_counted (registration : Date) (c : Candidate) (h : c.dependentStudent = true) :
    annualIncome registration [c] = 0 := by
  simp [annualIncome, h]

/-! ## Art. 15: effort rate -/

/-- Source: DL 68/2019 [corpo] art. 15 n.º 1 a) (vigor 2022-12-31). Maximum effort rate: 35 % of the
RMM, in milli-percent. -/
def effortRate : Rate := (35000 : Int)

/-- Composition of the household (art. 15 n.º 2 and 3). -/
inductive Mix
  | noDependentStudents
  | mixed
  | onlyDependentStudents
  deriving DecidableEq, Repr

/-- Source: DL 68/2019 [corpo] art. 15 n.º 2 e 3 (vigor 2022-12-31). Classifies a household by the
numbers of dependent students and others. -/
def mixOf (students others : Nat) : Mix :=
  if students = 0 then .noDependentStudents else if others = 0 then .onlyDependentStudents else .mixed

/-- Source: DL 68/2019 [corpo] art. 15 n.º 1 a), 2 e 3 (vigor 2022-12-31). Rent respects the effort
rule: at most 35 % of the RMM (with `studentAmounts` added for a mixed household); for a household
of dependent students only, at most `studentAmounts`. It does not apply to leases of art. 2 n.º 1 b)
(chapter III is excluded by art. 2 n.º 2). -/
def effortOk (k : ContractKind) (m : Mix) (rent ra studentAmounts : Cents) : Prop :=
  k = .leaseForSublease ∨
    match m with
    | .noDependentStudents => rent * 12 * 100000 ≤ ra * effortRate
    | .mixed => rent * 12 * 100000 ≤ ra * effortRate + studentAmounts * 12 * 100000
    | .onlyDependentStudents => rent ≤ studentAmounts

/-- Source: DL 68/2019 [corpo] art. 15 n.º 1 b) (vigor 2022-12-31). The lodging typology must be
adequate for the household, per portaria (`typologyAdequate`). -/
def art15Ok (k : ContractKind) (m : Mix) (rent ra studentAmounts : Cents) (typologyAdequate : Bool) : Prop :=
  effortOk k m rent ra studentAmounts ∧ (k = .leaseForSublease ∨ typologyAdequate = true)

/-- Rent exactly 35 % of the monthly average income passes and one cent more fails (RA 12 000 €, RMM 1 000 €). -/
theorem effort_edge :
    effortOk .lease .noDependentStudents 35000 1200000 0 ∧ ¬ effortOk .lease .noDependentStudents 35001 1200000 0 := by
  unfold effortOk effortRate; decide

/-- A household with dependent students can pay at least as much rent as the same household without the students' amounts. -/
theorem mixed_cap_ge (rent ra amounts : Int) (h0 : 0 ≤ amounts)
    (h : effortOk .lease .noDependentStudents rent ra 0) : effortOk .lease .mixed rent ra amounts := by
  unfold effortOk effortRate at *
  right
  rcases h with h | h
  · exact absurd h (by decide)
  · have : 0 ≤ amounts * 12 * 100000 := by omega
    have h' : (rent * 12 * 100000 : Int) ≤ ra * 35000 := h
    show (rent * 12 * 100000 : Int) ≤ ra * 35000 + amounts * 12 * 100000
    omega

/-- For a household made only of dependent students the household income is irrelevant. -/
theorem only_students_ignores_income (rent ra ra' amounts : Int) :
    effortOk .lease .onlyDependentStudents rent ra amounts ↔ effortOk .lease .onlyDependentStudents rent ra' amounts := by
  unfold effortOk; simp

/-! ## Art. 19: framing -/

/-- The proofs must be submitted within 20 working days after the registration at the portal das
finanças.
Source: DL 68/2019 [corpo] art. 19 n.º 2 (vigor 2023-05-30). -/
def submissionInTime (registration submission : Date) : Prop :=
  submission ≤ fimDiasUteis registration 20

instance (r s : Date) : Decidable (submissionInTime r s) :=
  inferInstanceAs (Decidable (s ≤ fimDiasUteis r 20))

/-- Insurance is mandatory in the leases of art. 2 n.º 1 a), except those a public entity concludes.
Source: DL 68/2019 [corpo] art. 7 n.º 1 e 2 (vigor 2022-12-31). -/
def insuranceRequired (k : ContractKind) (publicEntity : Bool) : Bool :=
  decide (k = .lease) && !publicEntity

/-- Facts of a contract for framing. -/
structure FramingFacts where
  /-- Registered in the portal das finanças with the annexes of art. 18 n.º 4. -/
  registered : Bool
  /-- Mandatory insurance contracted (art. 7 diploma). -/
  insured : Bool
  /-- The lease was concluded by a public entity (art. 7 n.º 2). -/
  publicEntity : Bool
  registrationDate : Date
  /-- Date the proofs were submitted on the IHRU platform, if at all. -/
  submissionDate : Option Date
  /-- For art. 2 n.º 1 b) contracts: the IHRU has framed it ex officio. -/
  ihruActed : Bool

/-- A contract is framed when it is registered, has the insurance that is mandatory for it, and the
proofs were submitted in time (for kind b) it is the IHRU that frames it ex officio).
Source: DL 68/2019 [corpo] art. 19 n.º 1, 2, 3 e 5 (vigor 2023-05-30). -/
def framed (k : ContractKind) (f : FramingFacts) : Prop :=
  f.registered = true ∧ (insuranceRequired k f.publicEntity = true → f.insured = true) ∧
    (if k = .leaseForSublease then f.ihruActed = true
     else match f.submissionDate with
       | none => False
       | some s => submissionInTime f.registrationDate s)

/-- With no insurance, the IHRU's lease for subletting is framed, and so is a public entity's
lease; a private lease is not. -/
example : framed .leaseForSublease ⟨true, false, true, ⟨2026, 3, 2⟩, none, true⟩ ∧
    framed .lease ⟨true, false, true, ⟨2026, 3, 2⟩, some ⟨2026, 3, 30⟩, false⟩ ∧
    ¬ framed .lease ⟨true, false, false, ⟨2026, 3, 2⟩, some ⟨2026, 3, 30⟩, false⟩ := by
  have h : submissionInTime ⟨2026, 3, 2⟩ ⟨2026, 3, 30⟩ := by decide +kernel
  simp [framed, insuranceRequired, h]

/-- Source: DL 68/2019 [corpo] art. 19 n.º 3 (vigor 2023-05-30). Framing takes effect from the day
the contract was concluded, not from the framing. -/
def framingEffectiveFrom (celebration : Date) : Date := celebration

/-- Source: DL 68/2019 [corpo] art. 19 n.º 7 (vigor 2023-05-30). Framing ceases on a breach of art.
22 n.º 1 attributable to the provider, or from the end of the lease once either party has
communicated it to the AT. -/
def framingCeases (providerBreach : Bool) (leaseEnded : Option Date) (communicatedToAT : Bool) (today : Date) : Bool :=
  providerBreach || (communicatedToAT && match leaseEnded with
    | none => false
    | some e => decide (e ≤ today))

/-- Source: DL 68/2019 [corpo] art. 19 n.º 8 (vigor 2023-05-30). A despacho may cap the number of
framed contracts: one more may be framed only below the cap. -/
def canFrameAnother (cap : Option Nat) (alreadyFramed : Nat) : Bool :=
  match cap with
  | none => true
  | some c => decide (alreadyFramed < c)

/-- Registered on Friday, 2024-03-01: Good Friday is a holiday, so the 20th working day is 1 April.
Registered on 2026-03-02, it is 30 March. -/
theorem submission_twentieth_working_day :
    submissionInTime ⟨2024, 3, 1⟩ ⟨2024, 4, 1⟩ ∧ ¬ submissionInTime ⟨2024, 3, 1⟩ ⟨2024, 4, 2⟩ ∧
    submissionInTime ⟨2026, 3, 2⟩ ⟨2026, 3, 30⟩ ∧
    ¬ submissionInTime ⟨2026, 3, 2⟩ ⟨2026, 3, 31⟩ := by
  decide +kernel

/-! ## Art. 22: breaches -/

/-- Facts about possible breaches (art. 22 n.º 1). -/
structure BreachFacts where
  /-- The party who is alleged to have breached. -/
  who : Party
  /-- False information given or false documents submitted (a)). -/
  falseInfo : Bool
  /-- The documents presented are themselves valid, only the information is discrepant (n.º 2). -/
  documentsValid : Bool
  /-- No collaboration in the inquiries of art. 21 n.º 2 (b)). -/
  noCollaboration : Bool
  /-- Deposit, guarantee or sum demanded or given (c)). -/
  depositDemanded : Bool
  /-- That deposit follows from the decree-law or the insurance diploma (exception in c)). -/
  depositAuthorised : Bool
  /-- The sum is an art. 1078 CC expense or a legal indemnity (exception in c)). -/
  isArt1078OrIndemnity : Bool
  /-- Failure to take out the mandatory insurance, or fraud in claiming it (d)). -/
  insuranceFault : Bool
  /-- A breach of the lease that led to a resolution made under the law (e)). -/
  leaseResolved : Bool

/-- Source: DL 68/2019 [corpo] art. 22 n.º 1 e 2 (vigor 1900-01-01). There is a breach if any of a)
to e) holds. For a) by a candidate whose documents are valid, discrepant information counts only
when the income found on inspection (`raFound`) is above the eligibility limit. -/
def isBreach (f : BreachFacts) (raFound limit : Cents) : Prop :=
  (f.falseInfo = true ∧ (f.who = .candidate → f.documentsValid = true → limit < raFound)) ∨
  f.noCollaboration = true ∨
  (f.depositDemanded = true ∧ f.depositAuthorised = false ∧ f.isArt1078OrIndemnity = false) ∨
  f.insuranceFault = true ∨
  f.leaseResolved = true

/-- What follows from a breach under n.º 4: the provider loses the framing, the candidates repay. -/
inductive SupportEffect
  /-- The framing ceases, and every tax benefit is lost since it was first enjoyed, to be paid with
  compensatory interest (art. 20 n.º 4). -/
  | framingCeasesTaxBenefitsLost
  | repay (amount : Cents)
  deriving DecidableEq, Repr

/-- Source: DL 68/2019 [corpo] art. 22 n.º 4 (vigor 1900-01-01). Repayment by candidates: for each
month the benefit was received in breach, the difference between the reference rent and the
applicable maximum rent of art. 10. -/
def repayment (monthsInBreach : Nat) (ref applicableLimit : Cents) : Cents :=
  monthsInBreach * (ref - applicableLimit)

/-- Effect on public support: for the provider, the framing ceases and the tax benefits are lost;
for the candidates, repayment.
Source: DL 68/2019 [corpo] art. 22 n.º 4 a) e b) (vigor 1900-01-01); art. 20 n.º 4 (vigor
2023-05-30). -/
def supportEffect (p : Party) (monthsInBreach : Nat) (ref applicableLimit : Cents) : SupportEffect :=
  match p with
  | .provider => .framingCeasesTaxBenefitsLost
  | .candidate => .repay (repayment monthsInBreach ref applicableLimit)

/-- Repayment is never negative when the applicable limit does not exceed the reference rent. -/
theorem repayment_nonneg (n : Nat) (ref lim : Int) (h : lim ≤ ref) : 0 ≤ repayment n ref lim := by
  unfold repayment
  have : 0 ≤ ref - lim := by omega
  exact Int.mul_nonneg (Int.natCast_nonneg n) this

/-- With the 80 % specific limit the monthly repayment is about 20 % of the reference rent (at most one cent more, from the floor). -/
theorem repayment_about_20_percent (ref : Int) :
    5 * repayment 1 ref (specificLimitDwelling ref) ≥ ref ∧ 5 * repayment 1 ref (specificLimitDwelling ref) ≤ ref + 5 := by
  unfold repayment specificLimitDwelling specificLimitRate
  show 5 * ((1 : Nat) * (ref - ref * 80000 / 100000)) ≥ ref ∧ 5 * ((1 : Nat) * (ref - ref * 80000 / 100000)) ≤ ref + 5
  omega

/-- Not a finding for the law in force: DL 97/2026 revoked the act from 1 September 2026. In the
revoked text, a household with RA equal to the limit is not eligible (art. 12 n.º 1, `<`), yet
discrepant information of a candidate with valid documents is not a breach (art. 22 n.º 2 a), `>`).
-/
theorem income_at_limit_not_eligible_not_breach (f : BreachFacts) (limit : Int)
    (hwho : f.who = .candidate)
    (hdoc : f.documentsValid = true) (_hf : f.falseInfo = true)
    (hno1 : f.noCollaboration = false) (hno2 : f.depositDemanded = false)
    (hno3 : f.insuranceFault = false) (hno4 : f.leaseResolved = false) :
    ¬ householdIncomeEligible limit limit ∧ ¬ isBreach f limit limit := by
  refine ⟨by unfold householdIncomeEligible; exact Int.lt_irrefl _, ?_⟩
  unfold isBreach
  rintro (⟨_, h⟩ | h | ⟨h, _⟩ | h | h)
  · exact absurd (h hwho hdoc) (Int.lt_irrefl _)
  all_goals simp_all

/-! ## Art. 23: municipal programmes -/

/-- A municipal programme described by the figures that art. 23 n.º 2 compares. -/
structure MunicipalProgram where
  /-- Its rent limits are no higher than those of art. 10 (judged against the portaria). -/
  rentLimitsNoHigher : Bool
  /-- Minimum term for permanent residence, months. -/
  permanentMinMonths : Nat
  /-- Minimum term for temporary residence, months. -/
  temporaryMinMonths : Nat
  /-- Maximum household income for eligibility. -/
  incomeCap : Cents
  /-- Maximum effort rate, milli-percent. -/
  effortCap : Rate

/-- Source: DL 68/2019 [corpo] art. 23 n.º 2 (vigor 1900-01-01). A municipal programme is compatible
if it respects the art. 10 rent limits, the art. 6 minimum terms, the income cap of the art. 12 n.º
1 portaria (`portariaLimit`) and the 35 % effort cap. -/
def compatible (p : MunicipalProgram) (portariaLimit : Cents) : Prop :=
  p.rentLimitsNoHigher = true ∧ permanentMinMonths ≤ p.permanentMinMonths ∧ temporaryMinMonths ≤ p.temporaryMinMonths ∧
  p.incomeCap ≤ portariaLimit ∧ p.effortCap ≤ effortRate

/-- The managing entity must reply within 30 working days of the municipality's communication, or of
its answer to a request for clarification when there was one.
Source: DL 68/2019 [corpo] art. 23 n.º 6 (vigor 1900-01-01). -/
def replyDeadline (communication : Date) (answer : Option Date) : Date :=
  fimDiasUteis (answer.getD communication) 30

/-- A communication of 2026-03-02 is answered by 14 April. -/
example : replyDeadline ⟨2026, 3, 2⟩ none = ⟨2026, 4, 14⟩ := by decide +kernel

/-- Source: DL 68/2019 [corpo] art. 23 n.º 6 (vigor 1900-01-01). The reply is in time if given by
the deadline. -/
def replyInTime (communication : Date) (answer : Option Date) (reply : Date) : Prop :=
  reply ≤ replyDeadline communication answer

instance (c : Date) (a : Option Date) (r : Date) : Decidable (replyInTime c a r) :=
  inferInstanceAs (Decidable (r ≤ replyDeadline c a))

/-! ## Art. 28: regulation -/

/-- The three regulatory portarias of art. 28. -/
inductive Portaria
  | lodgingInscription
  | rentLimits
  | candidacyRegistration
  deriving DecidableEq, Repr

/-- Source: DL 68/2019 [corpo] art. 28 (vigor 2022-12-31). The three portarias are due within 30
days of publication of the decree-law (2019-05-22). -/
def portariaDeadline : Date := (⟨2019, 5, 22⟩ : Date).addDays 30

/-- Source: DL 68/2019 [corpo] art. 28 a), b) e c) (vigor 2022-12-31). Number of ministers' areas
that must approve each portaria: housing alone for the inscription portaria, finance and housing
together for the other two. -/
def approvingAreas : Portaria → Nat
  | .lodgingInscription => 1
  | .rentLimits => 2
  | .candidacyRegistration => 2

end Law.Acts.DL_68_2019.P001
