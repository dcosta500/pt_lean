import Law.Common

/-!
# DL 465/76 (Estatutos do Cofre de Previdência do Ministério das Finanças, anexo), batch 013

## Articles formalized
art. 4 (who may join; admission ages 40 / 60 by quota modality; medical inspection), 5 (inspection for
anticipating the full subsidy; admission dated to the first day of the quota month), 6 (compulsory inscription of
DGCI / Cofre workers aged ≤ 40, free cancellation), 7 (full rights after one year; housing benefits at once),
8 (extraordinary general meeting on ≥ 50 signatures; 15-day window to examine the books), 9 (10 % of the share in
fines), 12 (moratory interest; deduction from the death subsidy; up to 96 instalments of at least 50$00),
14 (withdrawal at 65 with 50 % of quotas minus sickness reimbursements), 19 (subsidy modalities, irrevocable choice,
reduction floor, increase routes, age 60, inspection), 23 (notice to beneficiaries, 30-day éditos, definitive grant),
24 (reversion five years after the end of the éditos), 30 (experimental amendment of the statutes),
34 (30-day minimum notice for houses of the Cofre's initiative), 35 (priority orders, lease termination grounds,
the declarations of n.º 7 including the > 30 km test), 39 (amortization ≤ 25 years), 41 (yearly anticipation),
48 (no alienation before full amortization; authorization within ten years), 49 (Cofre's preference and profit
split), 51 (rescission, restitution, sanction ≤ double the arrears, 3 %/year surcharge), 59 (improvement loans,
5–15 years), 60 (credit ≤ 75 % of the guarantee and the annual maximum), 62 (semi-annual instalments from the
deed, first interest only), 63 (moratory interest; acceleration after six months), 67 (rescission, acceleration,
30-day notice).

Triaged: none.

## Modelling choices and readings
* Ages are completed years; «até aos 40 / 60 anos» is read as age ≤ 40 / ≤ 60; «atinjam os 65» as age ≥ 65.
* Money is `Cents` (for the escudo amount of art. 12, centavos: 50$00 = 5000). Percentages are kept exact with
  `Law.scaled` (units of 10⁻⁵ cent). Rates fixed by the direcção or by State law (moratory interest) are parameters.
* Year / month periods add to the date (`addYears`, `addMonths`) and are compared by `Date.key`; a day that does not
  exist in the target month (31 → 30 / Feb) stays as an out-of-range day, which sorts between the month end and the
  next month's first day. Day periods use `Date.addDays`. «Decorrido(s)» periods are satisfied on the end day itself.
* Art. 8 n.º 1 d): «no período dos quinze dias que antecedem a assembleia» = 1 to 15 days before the meeting day.
* Art. 19 n.º 3: the floor «limite do vencimento base» is a parameter (see notes).
* Art. 35 n.º 1 is read as a lexicographic order: lower per-capita income, then more children, then mandatory
  member still in public service, then older inscription, then more dependants, then older age.
* Art. 49 n.º 2: per year, the member gets ⌊avg · socioCap / (socioCap + cofreCap)⌋ and the Cofre the rest (the
  statute does not say how to round). The «capital investido» per year is an input list.
* Art. 51 n.º 2 «à taxa fixada no contrato inicial, acrescida de 5%» has two readings: rate + 5 points, or the yield
  times 1.05. Both are defined with simple yearly interest; `restitution_readings_differ` shows they agree only for a
  100 % contract rate. Art. 51 n.º 7 a) years are counted as given (the start is not stated).
* Facts left to judgment («razões atendíveis», «justiça social», «disponibilidades do Cofre», direcção's leave)
  are `Bool` inputs.

## Findings
* Art. 63 n.º 2 and art. 67 n.º 1: depends on the reading. By art. 63 n.º 2, all the instalments of
  an improvement loan fall due only «Decorridos seis meses, a contar do vencimento, sem que seja
  efectuado o pagamento». By art. 67 n.º 1, if the beneficiaries «faltarem a qualquer das obrigações
  estabelecidas nos presentes estatutos ou no contrato respectivo», the contract is rescinded and
  «vencidas imediatamente todas as quantias em dívida». No number says which one prevails.
  - The late payment of an instalment of art. 62 n.º 2 is one of those breaches: every missed
    instalment accelerates the whole debt at once, and the six months of art. 63 n.º 2 never operate
    (`late_instalment_accelerates_under_67_not_63`).
  - Art. 63 n.º 2 is the special rule for the late instalment, and art. 67 n.º 1 the general one for
    the other breaches: the debt falls due only after six months (`accelerated63`). No defect.

## Notes (not findings)
* Art. 49 n.º 2 divides by the number of complete years; a sale under art. 48/49 presupposes anticipation (art. 41),
  which is only possible at the end of a year, so there is always at least one complete year
  (`anticipation_gives_complete_year`).
* Art. 48 controls only alienations after an *anticipated* amortization; a contract with a short term that ends
  normally before ten years can be sold freely and escapes the Cofre's preference of art. 49
  (`short_contract_escapes_preference`). Art. 39 sets only a maximum term.
* Art. 23 n.º 1 (beneficiaries notified by letter) has no éditos, so the five-year reversion of art. 24 n.º 2, counted
  «da data do termo dos éditos», never starts for those subsidies (`letter_route_never_reverts`); harmless to
  beneficiaries, so noted only.
* Art. 14 and art. 51 n.º 2 can yield a negative «restituição» (reimbursements / yield above the base); the text does
  not say the member must pay the difference (`refund65_can_be_negative`).
* Art. 19 n.º 3 floor «vencimento base»: art. 5 n.º 1 speaks of the «vencimento mensal ilíquido base», while art. 18
  n.º 1 (read in this session) sets the subsidy at least at the «vencimento base anual ilíquido». Read as monthly,
  n.º 3 would allow a reduction below the art. 18 minimum; the annual reading is coherent, so it is a note.
* Art. 12 n.º 3 with 50$00 per instalment: a debt below 100$00 cannot be split (`plan_count_bound`).

## Left out
* Application contents (art. 5 n.os 1–2), acquired rights (art. 8 n.º 2), the non-computable duties
  of art. 9, the civil-law regime of leases (art. 35 n.º 3), the laudos content of art. 30 n.º 3
  beyond a flag.
-/

namespace Law.Acts.DL_465_1976.P013

open Law

/-! ## Date helpers -/

/-- Add `k` months, keeping the day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  ⟨t.y + idx / 12, idx % 12 + 1, t.d⟩

/-- Add `k` years, keeping month and day. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Membership (arts. 4–9) -/

/-- Employers listed in art. 4 n.º 2 (`other` = none of them). -/
inductive Employer
  | estado | corpoAdministrativo | empresaPublica | empresaNacionalizada | cofre | other
  deriving DecidableEq, Repr

/-- Source: DL 465/1976 [anexo] art. 4 n.º 2 (vigor 1980-01-01). A «trabalhador da função pública»: exercises
functions (civil or military) in one of the listed bodies. -/
def isPublicWorker (exercisesFunctions : Bool) (e : Employer) : Bool :=
  exercisesFunctions && e != .other

/-- Quota modalities of art. 4 n.º 3. -/
inductive QuotaMode | percentage | actuarial
  deriving DecidableEq, Repr

/-- Source: DL 465/1976 [anexo] art. 4 n.os 1, 3 (vigor 1980-01-01). Admission: public worker, age ≤ 40 for the
percentage quota, age ≤ 60 for actuarial quotas. -/
def admissible (publicWorker : Bool) (age : Nat) : QuotaMode → Bool
  | .percentage => publicWorker && decide (age ≤ 40)
  | .actuarial  => publicWorker && decide (age ≤ 60)

/-- Source: DL 465/1976 [anexo] art. 4 n.º 3 a) b) (vigor 1980-01-01). Medical inspection on admission: always for
actuarial quotas; for the percentage quota only if the direcção requires it and the candidate is not compulsorily
inscribed. -/
def admissionInspection (mode : QuotaMode) (compulsory direcaoRequires : Bool) : Bool :=
  match mode with
  | .percentage => !compulsory && direcaoRequires
  | .actuarial  => true

/-- Source: DL 465/1976 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Inspection is also required when the member
declares he wants the full subsidy after one year (column A of table B). -/
def inspectionRequired (mode : QuotaMode) (compulsory direcaoRequires anticipatesFull : Bool) : Bool :=
  admissionInspection mode compulsory direcaoRequires || anticipatesFull

/-- Source: DL 465/1976 [anexo] art. 5 n.º 4 (vigor 1900-01-01). Admission is dated to the first day of the month
the member's quota refers to. -/
def admissionDate (quotaMonth : Date) : Date := ⟨quotaMonth.y, quotaMonth.m, 1⟩

/-- Source: DL 465/1976 [anexo] art. 6 (vigor 1900-01-01). Compulsory inscription of DGCI and Cofre workers aged
≤ 40. -/
def compulsoryInscription (dgciOrCofreWorker : Bool) (age : Nat) : Bool :=
  dgciOrCofreWorker && decide (age ≤ 40)

/-- Source: DL 465/1976 [anexo] art. 6 (vigor 1900-01-01). Membership after a cancellation request: a compulsory
member may cancel «livremente e a todo o tempo», with no condition. -/
def staysMember (compulsory cancelRequested : Bool) : Bool :=
  compulsory && !cancelRequested

/-- Source: DL 465/1976 [anexo] art. 7 n.º 1 (vigor 1981-04-01). Full enjoyment of rights once one year has elapsed
since admission. -/
def fullRights (admission today : Date) : Bool := decide (addYears admission 1 ≤ today)

/-- Source: DL 465/1976 [anexo] art. 7 n.º 2 (vigor 1981-04-01). Housing benefits (acquisition, construction,
improvement works) from admission. -/
def housingBenefits (admission today : Date) : Bool := decide (admission ≤ today)

/-- Source: DL 465/1976 [anexo] art. 8 n.º 1 c) (vigor 1900-01-01). Direct request of an extraordinary general
meeting needs fifty or more signatures. -/
def mayRequestExtraordinaryAG (signatures : Nat) : Bool := decide (50 ≤ signatures)

/-- Source: DL 465/1976 [anexo] art. 8 n.º 1 d) (vigor 1900-01-01). Books may be examined in the fifteen days
preceding the accounts general meeting. -/
def mayExamineBooks (meeting today : Date) : Bool :=
  decide (today.toDays < meeting.toDays) && decide (meeting.toDays ≤ today.toDays + 15)

/-- Source: DL 465/1976 [anexo] art. 9 b) (vigor 1900-01-01). Contribution of 10 % of the member's gross share in
fines (exact, 10⁻⁵ cent). -/
def fineContribution (grossShare : Cents) : Int := scaled grossShare 10000

/-! ## Debts and withdrawal (arts. 12, 14) -/

/-- Source: DL 465/1976 [anexo] art. 12 n.os 1–2 (vigor 1900-01-01). Death subsidy paid after deducting the
member's debts with the interest accrued (moratory interest at the State rate, a parameter). -/
def subsidyAfterDebts (subsidy debt accruedInterest : Cents) : Int := subsidy - (debt + accruedInterest)

/-- Source: DL 465/1976 [anexo] art. 12 n.º 3 (vigor 1900-01-01). An instalment plan: at most 96 instalments, each
at least 50$00 (5000 centavos), summing to the debt. -/
def validPlan (debt : Cents) (plan : List Cents) : Bool :=
  decide (plan.length ≤ 96) && plan.all (fun p => decide (5000 ≤ p)) && decide (plan.sum = debt)

/-- Source: DL 465/1976 [anexo] art. 12 n.º 4 (vigor 1900-01-01). Each instalment plus the yearly interest fixed by
the direcção (rate a parameter; exact, 10⁻⁵ cent). -/
def instalmentWithInterest (instalment : Cents) (direcaoRate : Rate) : Int :=
  instalment * 100000 + scaled instalment direcaoRate

theorem sum_ge_of_all (l : List Cents) (h : l.all (fun p => decide (5000 ≤ p)) = true) :
    5000 * (l.length : Int) ≤ l.sum := by
  induction l with
  | nil => simp
  | cons a t ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih h.2
    have h1 : (5000 : Int) ≤ a := h.1
    simp only [List.length_cons, List.sum_cons]
    simp only [Cents] at *
    omega

/-- A plan has at most `debt / 5000` instalments: a debt under 100$00 cannot be split. -/
theorem plan_count_bound (debt : Cents) (plan : List Cents) (h : validPlan debt plan = true) :
    5000 * (plan.length : Int) ≤ debt := by
  simp only [validPlan, Bool.and_eq_true, decide_eq_true_eq] at h
  have := sum_ge_of_all plan h.1.2
  simp only [Cents] at *
  omega

/-- Source: DL 465/1976 [anexo] art. 14 (vigor 1976-07-05). Withdrawal at 65 or more: restitution of 50 % of the
quotas paid minus sickness reimbursements received (exact, 10⁻⁵ cent); `none` below 65. -/
def refundAt65 (age : Nat) (quotasPaid sicknessReimbursed : Cents) : Option Int :=
  if 65 ≤ age then some (scaled quotasPaid 50000 - sicknessReimbursed * 100000) else none

theorem refund65_can_be_negative : ∃ q s, refundAt65 65 q s = some (-5000000) := ⟨0, 50, by decide⟩

/-! ## Death subsidy (arts. 19, 23, 24) -/

/-- Modalities of art. 19 n.º 1. -/
inductive SubsidyMode | limitedPct | limitedActuarial | growing
  deriving DecidableEq, Repr

/-- Source: DL 465/1976 [anexo] art. 19 n.º 2 (vigor 1980-01-01). The option cannot be changed later. -/
def mayChangeMode (old new : SubsidyMode) : Bool := old == new

/-- Source: DL 465/1976 [anexo] art. 19 n.º 3 (vigor 1980-01-01). Reduction allowed down to the base salary (or that
of the category on leaving), with no refund of quota differences (second component). -/
def reduction (floor newAmount : Cents) : Option Cents :=
  if floor ≤ newAmount then some 0 else none

/-- Routes to increase the subsidy (art. 19 n.os 4–5). -/
inductive IncreaseRoute
  | backPay          -- n.º 4 a): pay the quota difference since admission
  | newQuota         -- n.º 4 b): monthly quota for the increase at current age
  | actuarialQuota   -- n.º 4 c): actuarial quota, up to 60
  | newSubscription  -- n.º 5: modalities b) c), new subscription, up to 60
  deriving DecidableEq, Repr

/-- Source: DL 465/1976 [anexo] art. 19 n.os 4–5 (vigor 1980-01-01). Which increase routes a member of each
modality may use, and at what age. -/
def mayIncrease : SubsidyMode → IncreaseRoute → Nat → Bool
  | .limitedPct, .backPay, _ => true
  | .limitedPct, .newQuota, _ => true
  | .limitedPct, .actuarialQuota, age => decide (age ≤ 60)
  | .limitedActuarial, .newSubscription, age => decide (age ≤ 60)
  | .growing, .newSubscription, age => decide (age ≤ 60)
  | _, _, _ => false

/-- Source: DL 465/1976 [anexo] art. 19 n.º 6 (vigor 1980-01-01). Every increase needs a medical inspection except
the n.º 4 b) one. -/
def increaseNeedsInspection : IncreaseRoute → Bool
  | .newQuota => false
  | _ => true

/-- Only modality a) members can increase without inspection, and only they can increase after 60. -/
theorem increase_without_inspection_only_pct (m : SubsidyMode) (r : IncreaseRoute) (age : Nat)
    (h : mayIncrease m r age = true) (hn : increaseNeedsInspection r = false ∨ 60 < age) :
    m = .limitedPct := by
  cases m <;> cases r <;> simp_all [mayIncrease, increaseNeedsInspection] <;> omega

/-- How beneficiaries are called (art. 23). -/
inductive NoticeRoute | registeredLetter | editosUnknownResidence | editosNoDeclaration
  deriving DecidableEq, Repr

/-- Source: DL 465/1976 [anexo] art. 23 n.os 1–3 (vigor 1900-01-01). Letter if there is a declaration and the
residences are known; 30-day éditos if residences are unknown or there is no declaration. -/
def noticeRoute (declaration residencesKnown : Bool) : NoticeRoute :=
  if !declaration then .editosNoDeclaration
  else if residencesKnown then .registeredLetter else .editosUnknownResidence

/-- Source: DL 465/1976 [anexo] art. 23 n.os 2–3 (vigor 1900-01-01). End of the thirty-day éditos. -/
def editosEnd (publication : Date) : Date := publication.addDays 30

/-- Source: DL 465/1976 [anexo] art. 23 n.º 3 (vigor 1900-01-01). Without declaration, the direcção grants the
subsidy definitively once the éditos period is over. -/
def definitiveGrantDue (route : NoticeRoute) (publication today : Date) : Bool :=
  route == .editosNoDeclaration && decide (editosEnd publication ≤ today)

/-- Source: DL 465/1976 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Date from which an unclaimed subsidy reverts to
the Cofre: five years after the end of the éditos; no such date without éditos. -/
def reversionDate : NoticeRoute → Date → Option Date
  | .registeredLetter, _ => none
  | _, pub => some (addYears (editosEnd pub) 5)

/-- Source: DL 465/1976 [anexo] art. 24 n.os 1–2 (vigor 1900-01-01). Reversion of an unclaimed subsidy; the Cofre is
never liable for losses of a beneficiary who did not appear within the éditos period (n.º 1). -/
def revertsToCofre (route : NoticeRoute) (publication today : Date) (claimed : Bool) : Bool :=
  match reversionDate route publication with
  | some d => !claimed && decide (d ≤ today)
  | none => false

theorem letter_route_never_reverts (pub today : Date) (claimed : Bool) :
    revertsToCofre .registeredLetter pub today claimed = false := rfl

/-! ## Statutes amendment (art. 30) -/

/-- Source: DL 465/1976 [anexo] art. 30 n.os 1–2 (vigor 1979-07-30). Experimental amendment: direcção initiative,
majority of members present at a specially convened meeting, publication in the 3.ª série; only on organisation and
functioning, with no increase of State expense, no loss of State revenue and no effect on public-service law. -/
def amendmentValid (fromDirecao speciallyConvened : Bool) (votesFor present : Nat) (published3Serie : Bool)
    (onlyOrganisation raisesStateExpense lowersStateRevenue affectsPublicServiceLaw : Bool) : Bool :=
  fromDirecao && speciallyConvened && decide (2 * votesFor > present) && published3Serie &&
  onlyOrganisation && !raisesStateExpense && !lowersStateRevenue && !affectsPublicServiceLaw

/-- Source: DL 465/1976 [anexo] art. 30 n.º 3 (vigor 1979-07-30). Technical reports must state, with grounds, the
type of dwelling the member wants. -/
def laudoValid (statesDwellingType withGrounds : Bool) : Bool := statesDwellingType && withGrounds

/-! ## Houses (arts. 34, 35, 39, 41, 48, 49, 51) -/

/-- Source: DL 465/1976 [anexo] art. 34 (vigor 1900-01-01). Houses built or bought on the Cofre's initiative:
attribution announced in the press at least thirty days before. -/
def announcementOk (announcement attribution : Date) : Bool :=
  decide (announcement.addDays 30 ≤ attribution)

/-- A candidate for a house (art. 35). Dates as `Date.key`-comparable values. -/
structure Candidate where
  incomePerCapita : Cents
  children : Nat
  compulsoryInService : Bool
  inscription : Date
  dependants : Nat
  birth : Date

/-- Source: DL 465/1976 [anexo] art. 35 n.º 1 (vigor 1980-01-01). `a` comes before `b` for resolúvel ownership. -/
def ownershipPrecedes (a b : Candidate) : Bool :=
  if a.incomePerCapita ≠ b.incomePerCapita then decide (a.incomePerCapita < b.incomePerCapita)
  else if a.children ≠ b.children then decide (a.children > b.children)
  else if a.compulsoryInService ≠ b.compulsoryInService then a.compulsoryInService
  else if a.inscription.key ≠ b.inscription.key then decide (a.inscription.key < b.inscription.key)
  else if a.dependants ≠ b.dependants then decide (a.dependants > b.dependants)
  else decide (a.birth.key < b.birth.key)

/-- Source: DL 465/1976 [anexo] art. 35 n.º 2 (vigor 1980-01-01). Rental houses go, by competition, to the oldest
members by inscription, then the oldest in age. -/
def rentalPrecedes (a b : Candidate) : Bool :=
  if a.inscription.key ≠ b.inscription.key then decide (a.inscription.key < b.inscription.key)
  else decide (a.birth.key < b.birth.key)

theorem ownershipPrecedes_irrefl (a : Candidate) : ownershipPrecedes a a = false := by
  simp [ownershipPrecedes]

/-- Source: DL 465/1976 [anexo] art. 35 n.º 4 (vigor 1980-01-01). Extra grounds to end a Cofre lease: outsiders or
guests (unless a social-justice case the direcção accepts), or loss of membership, except death when a member of the
household remains (while the n.º 5 concession lasts). -/
def leaseEnds (outsidersOrGuests socialJusticeAccepted lostMembership byDeath concessionLasts : Bool) : Bool :=
  (outsidersOrGuests && !socialJusticeAccepted) || (lostMembership && !(byDeath && concessionLasts))

/-- Source: DL 465/1976 [anexo] art. 35 n.º 5 (vigor 1980-01-01). The household concession lasts until death of
the last member, remarriage of the widowed spouse, or majority of the unmarried children. -/
def concessionLasts (householdRemains lastDied spouseRemarried childrenAdult : Bool) : Bool :=
  householdRemains && !lastDied && !spouseRemarried && !childrenAdult

/-- Source: DL 465/1976 [anexo] art. 35 n.º 6 (vigor 1980-01-01). On conversion of a lease to resolúvel ownership
the member counts as inscribed from the lease date unless an earlier inscription exists. -/
def inscriptionOnConversion (lease : Date) (earlier : Option Date) : Date := earlier.getD lease

/-- Source: DL 465/1976 [anexo] art. 35 n.º 7 (vigor 1980-01-01). Sworn declaration before the lease: sole permanent
residence, no adequate house in the municipality, and any adequate house elsewhere more than 30 km away. -/
def rentalDeclarationOk (soleResidence noAdequateInConcelho : Bool) (otherHouseKm : Option Nat) : Bool :=
  soleResidence && noAdequateInConcelho &&
  (match otherHouseKm with | none => true | some k => decide (k > 30))

/-- Source: DL 465/1976 [anexo] art. 39 (vigor 1900-01-01). Amortization period up to twenty-five years. -/
def amortizationTermOk (years : Nat) : Bool := decide (0 < years) && decide (years ≤ 25)

/-- Source: DL 465/1976 [anexo] art. 41 n.º 1 (vigor 1900-01-01). Anticipation only at the end of each one-year
period of the contract (months elapsed). -/
def mayAnticipate (monthsElapsed : Nat) : Bool := decide (0 < monthsElapsed) && monthsElapsed % 12 == 0

/-- Source: DL 465/1976 [anexo] art. 41 n.º 2 (vigor 1900-01-01). After a partial anticipation the term is kept or
reduced. -/
def termAfterAnticipationOk (oldTerm newTerm : Nat) : Bool := decide (newTerm ≤ oldTerm)

/-- Source: DL 465/1976 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Alienation only after full amortization; if it was
anticipated and ten years have not passed since the contract, only with the Cofre's authorization. -/
def alienationAllowed (fullyAmortized anticipated authorized : Bool) (contract sale : Date) : Bool :=
  fullyAmortized && (if anticipated && decide (sale < addYears contract 10) then authorized else true)

/-- Source: DL 465/1976 [anexo] art. 48 n.º 2 (vigor 1900-01-01). The property-tax exemption of art. 54 holds only
while the house is not alienated. -/
def exemptionHolds (alienated : Bool) : Bool := !alienated

/-- Source: DL 465/1976 [anexo] art. 49 n.º 1 (vigor 1900-01-01). The Cofre's preference right: authorized
alienation (art. 48) within ten years of the contract. -/
def cofrePreference (anticipated : Bool) (contract sale : Date) : Bool :=
  anticipated && decide (sale < addYears contract 10)

theorem short_contract_escapes_preference :
    alienationAllowed true false false ⟨1980, 1, 1⟩ ⟨1986, 1, 1⟩ = true ∧
    cofrePreference false ⟨1980, 1, 1⟩ ⟨1986, 1, 1⟩ = false ∧
    alienationAllowed true true false ⟨1980, 1, 1⟩ ⟨1986, 1, 1⟩ = false := by decide

/-- Complete years between two dates. -/
def completeYears (c s : Date) : Nat :=
  if s.m < c.m ∨ (s.m = c.m ∧ s.d < c.d) then s.y - c.y - 1 else s.y - c.y

/-- Source: DL 465/1976 [anexo] art. 49 n.º 2 (vigor 1900-01-01). Average yearly profit over complete years (0 if
the price does not exceed the attribution price). -/
def avgYearlyProfit (salePrice attributionPrice : Cents) (years : Nat) : Int :=
  if attributionPrice < salePrice then (salePrice - attributionPrice) / years else 0

/-- Source: DL 465/1976 [anexo] art. 49 n.º 2 (vigor 1900-01-01). Per-year split (member, Cofre) of the average
profit in proportion to the capital each invested that year. -/
def profitSplit (avg : Int) (caps : List (Cents × Cents)) : List (Int × Int) :=
  caps.map fun (s, c) => let m := avg * s / (s + c); (m, avg - m)

theorem profitSplit_sums (avg : Int) (caps : List (Cents × Cents)) :
    (profitSplit avg caps).all (fun p => p.1 + p.2 == avg) = true := by
  simp [profitSplit]
  intro a b _
  omega

/-- An anticipation (art. 41), required for a sale under art. 48/49 before full term, implies a complete year, so
the average of art. 49 n.º 2 never divides by zero. -/
theorem anticipation_gives_complete_year (m sale : Nat) (h : mayAnticipate m = true) (hs : m ≤ sale) :
    1 ≤ sale / 12 := by
  simp [mayAnticipate] at h
  omega

/-- Source: DL 465/1976 [anexo] art. 51 n.os 1, 6 (vigor 1978-11-14). Immediate rescission on loss of membership or
breach, unless the direcção allows (and the member makes) a lump-sum repayment. -/
def rescinded51 (lostMembership breachStatute breachContract lumpSumAllowed lumpSumPaid : Bool) : Bool :=
  (lostMembership || breachStatute || breachContract) && !(lumpSumAllowed && lumpSumPaid)

/-- Source: DL 465/1976 [anexo] art. 51 n.º 2 (vigor 1978-11-14). Restitution, reading «acrescida de 5%» as five
points on the contract rate (simple yearly interest; 10⁻⁵ cent). -/
def restitutionPoints (paid capital : Cents) (rate : Rate) (years : Nat) : Int :=
  paid * 100000 - capital * (rate + 5000) * years

/-- Source: DL 465/1976 [anexo] art. 51 n.º 2 (vigor 1978-11-14). Restitution, reading «acrescida de 5%» as the
yield increased by 5 % (simple yearly interest; units of 10⁻⁷ cent, scaled by 100). -/
def restitutionTimes (paid capital : Cents) (rate : Rate) (years : Nat) : Int :=
  paid * 10000000 - capital * rate * years * 105

theorem restitution_readings_differ (paid capital : Int) (rate : Int) (years : Nat)
    (hc : 0 < capital) (hy : 0 < years) :
    restitutionPoints paid capital rate years * 100 = restitutionTimes paid capital rate years ↔
      rate = 100000 := by
  unfold restitutionPoints restitutionTimes
  have hX : 0 < capital * (years : Int) := Int.mul_pos hc (by exact_mod_cast hy)
  have e1 : capital * (rate + 5000) * years = capital * years * rate + capital * years * 5000 := by
    rw [Int.mul_add, Int.add_mul, Int.mul_right_comm capital rate, Int.mul_right_comm capital 5000]
  have e2 : capital * rate * years * 105 = capital * years * rate * 105 := by
    rw [Int.mul_right_comm capital rate]
  rw [e1, e2]
  generalize hXd : capital * (years : Int) = X
  have hX' : 0 < X := hXd ▸ hX
  have key : ∀ Z : Int, ((paid : Int) * 100000 - (Z + X * 5000)) * 100 = paid * 10000000 - Z * 105 ↔
      Z = X * 100000 := by
    intro Z; constructor <;> intro h <;> omega
  rw [key]
  constructor
  · intro h
    exact Int.eq_of_mul_eq_mul_left (by omega) h
  · intro h
    subst h
    rfl

/-- Source: DL 465/1976 [anexo] art. 51 n.º 3 (vigor 1978-11-14). Grace period only if the Cofre finds «razões
atendíveis»; communicated by registered letter to the house, effective even if returned or signed by another
(n.º 4). -/
def gracePeriodGranted (reasonsAttendable cofreGrants letterSentToHouse : Bool) : Bool :=
  reasonsAttendable && cofreGrants && letterSentToHouse

/-- Source: DL 465/1976 [anexo] art. 51 n.º 5 (vigor 1978-11-14). Sanction for unpaid instalments: at most double
the instalments due. -/
def sanctionOk (sanction overdue : Cents) : Bool := decide (0 ≤ sanction) && decide (sanction ≤ 2 * overdue)

/-- Source: DL 465/1976 [anexo] art. 51 n.º 7 a) b) (vigor 1978-11-14). Unauthorized letting: interest surcharge of
3 % per year elapsed on the initial capital, or only on the debt at the infraction date if proven by notarized
document (10⁻⁵ cent). -/
def lettingSurcharge (initialCapital debtAtInfraction : Cents) (provenDate : Bool) (years : Nat) : Int :=
  scaled (if provenDate then debtAtInfraction else initialCapital) (3000 * years)

theorem proven_date_never_worse (k d : Cents) (y : Nat) (hk : d ≤ k) :
    lettingSurcharge k d true y ≤ lettingSurcharge k d false y := by
  simp only [lettingSurcharge, scaled, if_true]
  exact Int.mul_le_mul_of_nonneg_right hk (show (0:Int) ≤ 3000 * (y:Int) by omega)

/-! ## Improvement loans (arts. 59–67) -/

/-- Source: DL 465/1976 [anexo] art. 59 n.os 1–2 (vigor 1900-01-01). Mortgage loan only for improvement works on a
house the member permanently inhabits; term from five to fifteen years. -/
def improvementLoanOk (forImprovementWorks inhabitsPermanently : Bool) (termYears : Nat) : Bool :=
  forImprovementWorks && inhabitsPermanently && decide (5 ≤ termYears) && decide (termYears ≤ 15)

/-- Source: DL 465/1976 [anexo] art. 60 (vigor 1900-01-01). House free of charges; credit ≤ 75 % of the guarantee
value and ≤ the yearly maximum set by the direcção. -/
def creditOk (freeOfCharges : Bool) (credit guaranteeValue yearlyMax : Cents) : Bool :=
  freeOfCharges && decide (credit * 100 ≤ guaranteeValue * 75) && decide (credit ≤ yearlyMax)

/-- Source: DL 465/1976 [anexo] art. 62 n.os 1–2 (vigor 1900-01-01). Due date of instalment `k`: the first (k = 0)
at the deed, the others every six months from the deed. -/
def instalmentDue (deed : Date) (k : Nat) : Date := addMonths deed (6 * k)

/-- Source: DL 465/1976 [anexo] art. 62 n.os 1–2 (vigor 1900-01-01). Capital part: none in the first instalment
(interest only). -/
def capitalPart (k : Nat) (scheduledCapital : Cents) : Cents := if k = 0 then 0 else scheduledCapital

/-- Number of capital-bearing semi-annual instalments over a term: within art. 59's 5–15 years it is 10 to 30. -/
theorem capital_instalments_range (t : Nat) (h : improvementLoanOk true true t = true) :
    10 ≤ 2 * t ∧ 2 * t ≤ 30 := by
  simp [improvementLoanOk] at h
  omega

/-- Source: DL 465/1976 [anexo] art. 63 n.º 1 (vigor 1900-01-01). Moratory interest on a late instalment at the State
rate (parameter; 10⁻⁵ cent). -/
def lateInterest (instalment : Cents) (stateMoratoryRate : Rate) (late : Bool) : Int :=
  if late then scaled instalment stateMoratoryRate else 0

/-- Source: DL 465/1976 [anexo] art. 63 n.º 2 (vigor 1900-01-01). All instalments fall due once six months have
elapsed from an unpaid due date. -/
def accelerated63 (due today : Date) (paid : Bool) : Bool :=
  !paid && decide (addMonths due 6 ≤ today)

/-- Source: DL 465/1976 [anexo] art. 67 n.º 1 (vigor 1900-01-01). Rescission and immediate maturity on loss of
membership, alienation of the mortgaged property or breach of any statutory / contractual obligation. -/
def accelerated67 (lostMembership alienated breach : Bool) : Bool :=
  lostMembership || alienated || breach

/-- Source: DL 465/1976 [anexo] art. 67 n.º 2 (vigor 1900-01-01). Payment deadline: thirty days from the registered
notification. -/
def paymentDeadline67 (notification : Date) : Date := notification.addDays 30

/-- Finding that depends on the reading: if an instalment unpaid at its due date (art. 62 n.º 2) is
a breach under art. 67, that article accelerates at once while art. 63 n.º 2 would wait six months.
If art. 63 n.º 2 is the special rule for late instalments, there is no defect. -/
theorem late_instalment_accelerates_under_67_not_63 (due today : Date)
    (hlate : due < today) (hbefore : today < addMonths due 6) :
    let breach := decide (due < today)   -- unpaid after the due date
    accelerated67 false false breach = true ∧ accelerated63 due today false = false := by
  simp only [accelerated67, accelerated63, decide_eq_true hlate, Bool.or_true, Bool.not_false,
    Bool.true_and, true_and]
  simp only [LT.lt, LE.le] at hbefore ⊢
  simp only [decide_eq_false_iff_not]
  exact Nat.not_le.mpr hbefore

end Law.Acts.DL_465_1976.P013
