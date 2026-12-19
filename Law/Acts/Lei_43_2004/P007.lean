import Law.Common

/-!
# Lei n.º 43/2004 (Lei de organização e funcionamento da CNPD) — batch 007

Articles formalized (context `decreto`): 3 (composition, term of office, posse deadline), 5 (irremovability,
vacancy filling, substitute completes the term), 9 (pay of president and members, representation allowances),
14 (agenda notice periods), 15 (quorum and voting rule), 19-A (fiscal único: term, pay, opinion deadline),
22 n.º 4 to 6 (secretary: pay, allowance, appointment, commission), 33 (permanent availability supplement).
Triaged: none (empty triage file `results/triage/Lei_43_2004_007.jsonl`).

## Modelling choices and readings
* Money in cents (`Law.Cents`), rates in milli-percent (`Law.Rate`); percentages are kept exact (units of 10⁻⁵ cent)
  because the statute does not say how to round. Values outside the text (the director-general's and
  sub-director-general's pay and allowances, the pay of the place of origin) are parameters.
* Art. 3 n.º 2 "renovável duas vezes": at most three terms of five years. Terms are counted per member; the text does
  not say whether non-consecutive terms count, so the count is an input. The term "cessa com a posse dos novos
  membros": a member stays in office from posse until the successor's posse, even beyond five years.
* Day periods ("nos 10 dias seguintes", "no prazo de 30 dias", "prazo máximo de 10 dias", "antecedência mínima de
  cinco dias") are counted in calendar days with `Date.addDays`, last day included; this is a reading (the statute does
  not say whether CPA working-day counting applies). Art. 14 n.º 1 counts "dois dias úteis": the number of working days
  between communication and meeting is an input (it depends on the holiday calendar).
* Art. 9 n.º 1 "faculdade de opção pelas remunerações correspondentes ao lugar de origem": modelled as the member
  receiving the higher of the two when the option is exercised (a Bool choice of the member).
* Art. 15 n.º 2 "maioria dos membros presentes, tendo o presidente voto de qualidade": read literally as more than
  half of the members present voting yes (abstentions count against), the president's vote deciding an exact half only
  when the president is present. The votes-cast reading (yes > no) is encoded as `carriedVotesCast`;
  `readings_differ_on_abstentions` gives a case where they differ.
* Art. 19-A n.º 4 "25 % da remuneração base auferida pelos membros da CNPD": ambiguous between the president's base
  pay and the other members' base pay (85 % of it, art. 9 n.º 1). Both readings are encoded and
  `fiscal_pay_readings_differ` shows they differ for every positive base pay (by 3,75 % of the president's base pay).
  Not reported as a finding: the usual reading is the vogais' pay, and the text gives no rule that is inconsistent.
* Art. 22 n.º 5: the qualification "habilitados com licenciatura e de reconhecida competência" attaches to the pool
  from which the secretary is "preferencialmente" chosen; it is a preference, not a validity condition. Validity
  requires the presidential order, the favourable opinion of the Commission and the legal requirements (Bool input).
* Art. 33 n.º 3: exclusion of the staff covered by art. 34 n.os 1, 2, 7 and 9 (staff keeping their earlier pay as
  personal pay) is a Bool input.

## Theorems of interest
* `quorum_is_absolute_majority`: the quorum of four is an absolute majority of the seven members.
* `two_members_can_carry`: with four present and the president voting yes, a 2–2 split carries the motion, so a
  decision can be taken by two of the seven members; `one_member_cannot_carry` shows the bound is tight.
* `half_without_president_fails`: if the president is absent, an exact half defeats the motion (no casting vote).
* `readings_differ_on_abstentions`: majority of members present vs majority of votes cast.
* `max_tenure_fifteen_years`: no member can be (re)appointed to a fourth term.
* `vogal_pay_lt_president` / `fiscal_pay_readings_differ`.
* `substitute_ends_with_original_term`: a substitute's term ends exactly when the original term would have.

## Findings
None.

## Left out
Art. 3 n.º 3 (publication in the 1.ª série), art. 9 n.º 4 (social security regime, a reference), art. 19-A n.º 1, 2
and n.º 5 a), b), d), e) (competences), art. 22 n.º 1 to 3 (list of units, competence to approve regulations), the
election method of art. 3 n.º 1 b) (d'Hondt is named, not specified) — organisational.
-/

namespace Law.Acts.Lei_43_2004.P007

open Law

/-! ## Art. 3 — composition, term, posse -/

/-- Source: Lei 43/2004 [decreto] art. 3 n.º 1 (vigor 2019-08-09). Categories of CNPD members and who designates them. -/
inductive Seat where
  | president          -- a) elected by the Assembleia da República
  | arElected          -- b) elected by the AR, d'Hondt
  | judge              -- c) designated by the Conselho Superior da Magistratura
  | prosecutor         -- c) designated by the Conselho Superior do Ministério Público
  | government         -- d) designated by the Government
  deriving DecidableEq, Repr

/-- Source: Lei 43/2004 [decreto] art. 3 n.º 1 (vigor 2019-08-09). Number of members in each category. -/
def seatsOf : Seat → Nat
  | .president => 1
  | .arElected => 2
  | .judge => 1
  | .prosecutor => 1
  | .government => 2

/-- Source: Lei 43/2004 [decreto] art. 3 n.º 1 (vigor 2019-08-09). Total membership: seven. -/
def members : Nat := 7

/-- The categories of art. 3 n.º 1 a)–d) add up to the seven members announced in the chapeau. -/
theorem seats_sum_to_members :
    seatsOf .president + seatsOf .arElected + seatsOf .judge + seatsOf .prosecutor + seatsOf .government
      = members := by decide

/-- The Assembleia da República chooses three of the seven members (a) and b)): a minority. -/
theorem ar_chooses_minority : 2 * (seatsOf .president + seatsOf .arElected) < members := by decide

/-- Source: Lei 43/2004 [decreto] art. 3 n.º 2 (vigor 2019-08-09). Nominal term of office, in years. -/
def termYears : Nat := 5

/-- Source: Lei 43/2004 [decreto] art. 3 n.º 2 (vigor 2019-08-09). "renovável duas vezes": at most three terms. -/
def maxTerms : Nat := 1 + 2

/-- Source: Lei 43/2004 [decreto] art. 3 n.º 2 (vigor 2019-08-09). A member who has served `served` terms may be
designated for a further term iff fewer than three terms have been served. -/
def mayBeDesignated (served : Nat) : Bool := served < maxTerms

/-- No fourth term: total nominal tenure is at most fifteen years. -/
theorem max_tenure_fifteen_years (served : Nat) (h : mayBeDesignated served = true) :
    (served + 1) * termYears ≤ 15 := by
  simp [mayBeDesignated, maxTerms] at h
  simp [termYears]; omega

/-- Source: Lei 43/2004 [decreto] art. 3 n.º 2 (vigor 2019-08-09). The term "cessa com a posse dos novos membros":
in office from own posse until the successor's posse (if any), regardless of the five years. -/
def inOffice (posse : Date) (successorPosse : Option Date) (t : Date) : Prop :=
  posse ≤ t ∧ match successorPosse with
    | none => True
    | some s => t < s

/-- Source: Lei 43/2004 [decreto] art. 3 n.º 4 (vigor 2019-08-09). Last day for posse before the President of the AR:
ten days after publication of the list in the Diário da República. -/
def posseDeadline (listPublished : Date) : Date := listPublished.addDays 10

/-- Source: Lei 43/2004 [decreto] art. 3 n.º 4 (vigor 2019-08-09). Posse is timely iff after publication and within
the ten following days. -/
def posseTimely (listPublished posse : Date) : Prop :=
  listPublished < posse ∧ posse ≤ posseDeadline listPublished

/-! ## Art. 5 — irremovability and vacancy -/

/-- Source: Lei 43/2004 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Grounds on which functions may end before the end
of the term: death or permanent incapacity (or one expected to outlast the term), resignation, loss of mandate. -/
inductive EarlyEnd where
  | death
  | incapacity (permanent : Bool) (expectedBeyondTerm : Bool)
  | resignation
  | lossOfMandate
  | other           -- any other ground (dismissal, political decision, ...)
  deriving DecidableEq, Repr

/-- Source: Lei 43/2004 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Whether the ground lawfully ends the functions
before the term; members are otherwise irremovable. -/
def earlyEndAllowed : EarlyEnd → Bool
  | .death => true
  | .incapacity permanent beyond => permanent || beyond
  | .resignation => true
  | .lossOfMandate => true
  | .other => false

/-- A temporary incapacity expected to end before the term does not open a vacancy. -/
theorem temporary_incapacity_no_vacancy : earlyEndAllowed (.incapacity false false) = false := rfl

/-- Source: Lei 43/2004 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Last day to fill the vacancy: 30 days after it
occurs, by designation of a new member by the competent entity. -/
def vacancyFillDeadline (vacancy : Date) : Date := vacancy.addDays 30

/-- Source: Lei 43/2004 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The vacancy is filled on time. -/
def vacancyFilledOnTime (vacancy designation : Date) : Prop :=
  vacancy ≤ designation ∧ designation ≤ vacancyFillDeadline vacancy

/-- Source: Lei 43/2004 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The substitute completes the predecessor's term:
the substitute's nominal term end is the predecessor's, not a fresh five years. -/
def substituteTermEnd (predecessorTermEnd _substitutePosse : Date) : Date := predecessorTermEnd

theorem substitute_ends_with_original_term (e p : Date) : substituteTermEnd e p = e := rfl

/-! ## Art. 9 — pay -/

/-- Source: Lei 43/2004 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Share of the president's pay due to the other
members: 85 %. -/
def vogalShare : Rate := 85000

/-- Source: Lei 43/2004 [decreto] art. 9 n.º 1 (vigor 1900-01-01). President's pay = director-general's pay
(parameter `dgPay`). -/
def presidentPay (dgPay : Cents) : Cents := dgPay

/-- Source: Lei 43/2004 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Other members' pay, exact, in units of 10⁻⁵ cent:
85 % of the president's. -/
def vogalPayScaled (dgPay : Cents) : Int := scaled (presidentPay dgPay) vogalShare

/-- Source: Lei 43/2004 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Pay received (10⁻⁵ cent) when the member may opt
for the pay of the place of origin: the higher of the two if the option is exercised. -/
def payReceivedScaled (statutory : Int) (optsForOrigin : Bool) (originPay : Cents) : Int :=
  if optsForOrigin then max statutory (originPay * 100000) else statutory

theorem vogal_pay_lt_president (dgPay : Cents) (h : 0 < dgPay) :
    vogalPayScaled dgPay < presidentPay dgPay * 100000 := by
  show dgPay * 85000 < dgPay * 100000
  unfold Cents at *; omega

theorem option_never_lowers_pay (s : Int) (o : Cents) (b : Bool) : s ≤ payReceivedScaled s b o := by
  cases b <;> simp [payReceivedScaled]; omega

/-- Source: Lei 43/2004 [decreto] art. 9 n.º 2 (vigor 1900-01-01) and n.º 3: monthly representation allowance; the
president gets the director-general's (`dgAllowance`), other members the sub-director-general's (`sdgAllowance`). -/
def representationAllowance (isPresident : Bool) (dgAllowance sdgAllowance : Cents) : Cents :=
  if isPresident then dgAllowance else sdgAllowance

/-! ## Art. 14 — agenda -/

/-- Source: Lei 43/2004 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Minimum notice of the agenda of an ordinary
meeting, in working days. -/
def agendaNoticeWorkingDays : Nat := 2

/-- Source: Lei 43/2004 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Agenda fixed by the president and communicated
to the vogais at least two working days before (`workingDaysBefore` counted from the holiday calendar). -/
def agendaValid (fixedByPresident : Bool) (workingDaysBefore : Nat) : Bool :=
  fixedByPresident && agendaNoticeWorkingDays ≤ workingDaysBefore

/-- Source: Lei 43/2004 [decreto] art. 14 n.º 2 (vigor 1900-01-01). A vogal's item must be included iff it is within
the organ's competence, asked in writing, at least five days before the meeting. -/
def itemMustBeIncluded (withinCompetence inWriting : Bool) (request meeting : Date) : Prop :=
  withinCompetence = true ∧ inWriting = true ∧ request.addDays 5 ≤ meeting

/-! ## Art. 15 — quorum and voting -/

/-- Source: Lei 43/2004 [decreto] art. 15 n.º 1 (vigor 2019-08-09). Minimum attendance to meet and deliberate. -/
def quorum : Nat := 4

/-- A vote of the CNPD: members present, yes and no votes, and the president's attendance and vote. -/
structure Vote where
  present : Nat
  yes : Nat
  no : Nat
  presidentPresent : Bool
  presidentYes : Bool     -- meaningful only when the president is present
  deriving Repr

/-- Basic coherence of a vote record (at most seven present; votes cast by members present). -/
def Vote.wf (v : Vote) : Prop :=
  v.present ≤ members ∧ v.yes + v.no ≤ v.present ∧
  (v.presidentPresent = true → (v.presidentYes = true → 1 ≤ v.yes) ∧ (v.presidentYes = false → 1 ≤ v.no))

/-- Source: Lei 43/2004 [decreto] art. 15 n.º 1 (vigor 2019-08-09) and n.º 2: carried iff the quorum of four is
present and a majority of the members present votes yes ("maioria dos membros presentes", so abstentions count
against), an exact half being decided by the president's casting vote when the president is present. -/
def carried (v : Vote) : Bool :=
  quorum ≤ v.present &&
    (v.present < 2 * v.yes || (2 * v.yes == v.present && v.presidentPresent && v.presidentYes))

/-- Alternative reading (not adopted): majority of the votes cast (yes > no), casting vote on a tie. -/
def carriedVotesCast (v : Vote) : Bool :=
  quorum ≤ v.present &&
    (v.no < v.yes || (v.yes == v.no && v.presidentPresent && v.presidentYes))

theorem quorum_is_absolute_majority : members < 2 * quorum ∧ 2 * (quorum - 1) < members + 1 := by decide

/-- With four present and a 2–2 split, the president's casting vote carries the motion: two of seven members decide. -/
theorem two_members_can_carry :
    carried ⟨4, 2, 2, true, true⟩ = true ∧ Vote.wf ⟨4, 2, 2, true, true⟩ := by
  refine ⟨rfl, ?_⟩; simp [Vote.wf, members]

/-- Under the adopted reading at least two yes votes are needed for any carried motion. -/
theorem one_member_cannot_carry (v : Vote) (h : carried v = true) : 2 ≤ v.yes := by
  unfold carried quorum at h
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq] at h
  omega

/-- The readings differ: with four present, one yes and three abstentions, the motion carries only on the
votes-cast reading. -/
theorem readings_differ_on_abstentions :
    carriedVotesCast ⟨4, 1, 0, false, false⟩ = true ∧ carried ⟨4, 1, 0, false, false⟩ = false := by decide

/-- Without the president there is no casting vote: an exact half defeats the motion. -/
theorem half_without_president_fails (v : Vote) (hp : v.presidentPresent = false) (ht : 2 * v.yes = v.present) :
    carried v = false := by
  unfold carried
  simp [hp, ht]

/-! ## Art. 19-A — fiscal único -/

/-- Source: Lei 43/2004 [decreto] art. 19-A n.º 3 (vigor 2019-08-09). Term of the fiscal único: five years, not
renewable; the holder stays in office until actually replaced. -/
def fiscalTermYears : Nat := 5

/-- Source: Lei 43/2004 [decreto] art. 19-A n.º 3 (vigor 2019-08-09). A person may be designated fiscal único only if
never designated before ("não renovável"). -/
def fiscalMayBeDesignated (previousTerms : Nat) : Bool := previousTerms == 0

/-- Source: Lei 43/2004 [decreto] art. 19-A n.º 2 (vigor 2019-08-09). The fiscal único must be a statutory auditor
(ROC) designated by the AR by resolution. -/
def fiscalDesignationValid (isROC byARResolution : Bool) : Bool := isROC && byARResolution

/-- Source: Lei 43/2004 [decreto] art. 19-A n.º 4 (vigor 2019-08-09). Share of the members' base pay: 25 %. -/
def fiscalShare : Rate := 25000

/-- Source: Lei 43/2004 [decreto] art. 19-A n.º 4 (vigor 2019-08-09). Reading A: 25 % of the other members' base pay
(85 % of the president's), in units of 10⁻¹⁰ cent (two exact percentages). -/
def fiscalPayVogalReading (presidentBase : Cents) : Int := presidentBase * vogalShare * fiscalShare

/-- Source: Lei 43/2004 [decreto] art. 19-A n.º 4 (vigor 2019-08-09). Reading B: 25 % of the president's base pay, in
the same units as reading A. -/
def fiscalPayPresidentReading (presidentBase : Cents) : Int := presidentBase * 100000 * fiscalShare

/-- The two readings of "remuneração base auferida pelos membros" differ for every positive base pay. -/
theorem fiscal_pay_readings_differ (b : Cents) (h : 0 < b) :
    fiscalPayVogalReading b < fiscalPayPresidentReading b := by
  show b * 85000 * 25000 < b * 100000 * 25000
  unfold Cents at *; omega

/-- Source: Lei 43/2004 [decreto] art. 19-A n.º 5 c) (vigor 2019-08-09). Prior opinion on acquiring, encumbering,
leasing or disposing of movable goods: within at most ten days of the request. -/
def fiscalOpinionDeadline (requested : Date) : Date := requested.addDays 10

/-! ## Art. 22 — secretary of the support services -/

/-- Source: Lei 43/2004 [decreto] art. 22 n.º 4 (vigor 2019-08-09). Monthly representation allowance of the
secretary: 8 % of the base pay (which is the highest pay of consultor-coordenador, a parameter). -/
def secretaryAllowanceScaled (consultorCoordenadorTopPay : Cents) : Int := scaled consultorCoordenadorTopPay 8000

/-- Source: Lei 43/2004 [decreto] art. 22 n.º 5 (vigor 2019-08-09). Valid appointment: order of the president, after a
favourable opinion of the Commission, meeting the legal requirements. The preference for CNPD staff with a degree is
not a validity condition. -/
def secretaryAppointmentValid (presidentialOrder favourableOpinion legalRequirements : Bool) : Bool :=
  presidentialOrder && favourableOpinion && legalRequirements

/-- Source: Lei 43/2004 [decreto] art. 22 n.º 6 (vigor 2019-08-09). Commission of service in periods of three years. -/
def secretaryCommissionYears : Nat := 3

/-! ## Art. 33 — permanent availability supplement -/

/-- Source: Lei 43/2004 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Supplement rate: 12,5 % of base pay. -/
def availabilityRate : Rate := 12500

/-- Source: Lei 43/2004 [decreto] art. 33 n.º 1 (vigor 1900-01-01) and n.º 3: monthly supplement (10⁻⁵ cent), zero for
staff covered by art. 34 n.os 1, 2, 7 or 9 (staff keeping earlier pay as personal pay). -/
def monthlySupplementScaled (basePay : Cents) (coveredByArt34 : Bool) : Int :=
  if coveredByArt34 then 0 else scaled basePay availabilityRate

/-- Source: Lei 43/2004 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Paid in 12 monthly instalments (not 14). -/
def supplementInstalments : Nat := 12

/-- Source: Lei 43/2004 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Annual supplement (10⁻⁵ cent). -/
def annualSupplementScaled (basePay : Cents) (coveredByArt34 : Bool) : Int :=
  supplementInstalments * monthlySupplementScaled basePay coveredByArt34

/-- Over a year the supplement equals 1,5 months of base pay (12 × 12,5 %). -/
theorem annual_supplement_one_and_a_half_months (b : Cents) :
    2 * annualSupplementScaled b false = 3 * (b * 100000) := by
  simp only [annualSupplementScaled, monthlySupplementScaled, scaled, supplementInstalments, availabilityRate,
    Bool.false_eq_true, if_false]
  omega

end Law.Acts.Lei_43_2004.P007
