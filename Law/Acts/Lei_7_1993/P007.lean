import Law.Common

/-!
# Lei n.º 7/93 (Estatuto dos Deputados) — batch 007

Articles formalized (context `decreto`): 4, 5, 11 (n.º 1 to 5, 7), 16-A, 21-A, 21-B, 23, 24, 28 (n.º 1, 2), 29 (n.º 2, 3).
Nothing triaged.

## Modelling choices and readings
* Art. 4 n.º 1 c): the offices of art. 20 n.º 1 are an enumeration; al. a) is split into its three offices
  (Presidente da República, membro do Governo, Representante da República) because the PR is excepted.
  Art. 4 n.º 2: "imediatamente após a verificação de poderes ... ou no momento da investidura" is a Bool input.
* Art. 5: "motivo relevante" is closed by n.º 2; "motivos ponderosos" (al. d) is a judgment input. N.º 5 "seis meses
  por legislatura" is a calendar quantity; durations are in days, so the six-month cap in days is a parameter.
  Art. 5 n.º 2 a) "até ao limite do respetivo motivo justificativo": the substitution may not outlast the impediment.
* Art. 11: penalties are in months (3 anos = 36 months), "superior a" is strict. N.º 3 b) (Assembly may limit the
  duration) is read as applying to every suspension, also the mandatory one of al. a): the text does not restrict it.
  N.º 7: only the start of the suspension of prescription and its continuation after a refusal are encoded; its end
  after an authorisation follows art. 120 of the Código Penal (not read here).
* Art. 16-A: the daily allowance of members of the Government is a parameter (cents). "Mais dois dias por semana" is
  read as two extra days for each week with at least one day of presence. N.º 3 "um terço": one third of the daily
  amount, paid on the same days (reading), truncated to the cent.
* Art. 21-A: shares in milli-percent (10 % = 10000). Al. a) "em igual percentagem" is read as each relative holding
  individually more than 10 %; al. b) adds the deputy's holding to the relatives'. Whether "conjuntamente" requires the
  deputy to hold any share at all is a reading flag (`jointNeedsDeputyStake`).
* Art. 21-B n.º 1 and art. 23 n.º 4: periods in calendar days from the notification; the act is due by
  `notified + 30` (art. 21-B), and discounts may be applied only on a day after `notified + 8` (art. 23).
* Art. 23: discounts are counted in twentieths (n.º 1) and thirtieths (n.º 2) of the monthly salary; amounts truncated
  to the cent. The absence limit that causes loss of mandate is set by the Regimento: a parameter.
* Art. 24 is encoded as the second kind of plenary absence that counts for art. 23 n.º 1 (which cites it).
* Art. 28 n.º 1: "pelo menos quatro anos" read as cumulative months of exercise ≥ 48.
* Art. 29 n.º 2: "um quarto dos Deputados em exercício de funções": 4 · signatories ≥ deputies in office.

## Notes (not findings)
* Art. 21-A n.º 1 says "superior a 10%", n.º 2 b) "não inferior a 10%" for the deputy's own holding "directa ou
  indirectamente, por si": n.º 2 b) covers every n.º 1 case and also exactly 10 %, so n.º 1 is redundant and the
  effective threshold for the deputy is ≥ 10 % (`deputy_exactly_ten_caught_only_by_b`, `n1_subsumed_by_b`).
  Under the strict reading of "conjuntamente", a relative holding exactly 10 % alone escapes while the same 10 % split
  between deputy and relative is caught (`family_alone_ten_reading_gap`); this depends on the reading flag.
* Art. 23 n.º 1 sets no cap per month: 12 unjustified plenary absences cost 21/20 of the monthly salary
  (`plenary_discount_exceeds_salary`); the only bound is the Regimento's loss-of-mandate limit.
* Art. 21-B n.º 3 reaches only breaches of art. 21 n.º 4 to 6; a persisting art. 21-A company impediment has no
  consequence stated in art. 21-B (the bar in art. 21-A falls on the company, not on the deputy).
* Art. 29 n.º 3 refers to the prerogatives of former deputies "previstos no artigo 26.º"; they are in art. 28
  (art. 26 deals with declarations). Renumbering slip; the prerogatives remain identifiable, so encoded as art. 28.
* Art. 20 n.º 1 f) (governador civil) is cited by art. 4 n.º 1 c); kept as an enumeration value.

## Findings
None.

## Left out
Art. 11 n.º 6, 8, 9 (procedure, reference to art. 27-A, written testimony); art. 16-A n.º 1; art. 28 n.º 3, 4 and the
"outras" prerogatives of art. 29 n.º 3 (left to presidential despacho); art. 29 n.º 1.
-/

namespace Law.Acts.Lei_7_1993.P007

open Law

/-! ## Art. 4 — suspension of the mandate -/

/-- Offices of Lei 7/1993 art. 20 n.º 1 (al. a split into its three offices). -/
inductive Office where
  | presidenteRepublica | membroGoverno | representanteRepublica
  | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r
  deriving DecidableEq, Repr

/-- Source: Lei 7/1993 [decreto] art. 4 n.º 1 c) (vigor 1900-01-01). Incompatible offices whose occupation
suspends (rather than ends) the mandate: art. 20 n.º 1 a) except the PR, d), f), g), h). -/
def officeSuspends : Office → Bool
  | .membroGoverno | .representanteRepublica | .d | .f | .g | .h => true
  | _ => false

/-- Causes listed in art. 4 n.º 1. -/
inductive SuspensionCause where
  /-- al. a): temporary substitution granted under art. 5 -/
  | substitutionGranted
  /-- al. b): criminal proceedings, suspension decided under art. 11 n.º 3 -/
  | criminalSuspension
  /-- al. c): taking an office of art. 20 n.º 1 -/
  | office (off : Office)
  deriving DecidableEq, Repr

/-- Source: Lei 7/1993 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Whether the cause suspends the mandate. -/
def causesSuspension : SuspensionCause → Bool
  | .substitutionGranted => true
  | .criminalSuspension => true
  | .office off => officeSuspends off

/-- Source: Lei 7/1993 [decreto] art. 4 n.º 2 (vigor 1900-01-01). For the local-authority offices (art. 20 n.º 1 g, h)
the suspension is admissible only right after verification of powers / at investiture, as a single period of at most
180 days. `priorPeriods` counts earlier such suspensions. Other offices are not restricted by n.º 2. -/
def officeSuspensionAdmissible (off : Office) (atStartOfFunctions : Bool) (priorPeriods days : Nat) : Bool :=
  match off with
  | .g | .h => atStartOfFunctions && priorPeriods == 0 && decide (days ≤ 180)
  | _ => officeSuspends off

theorem pr_does_not_suspend : causesSuspension (.office .presidenteRepublica) = false := rfl

/-- A mayor-deputy can never hold a suspension longer than 180 days, nor a second one. -/
theorem local_office_single_period (off : Office) (ho : off = .g ∨ off = .h) (s : Bool) (p d : Nat)
    (h : officeSuspensionAdmissible off s p d = true) : p = 0 ∧ d ≤ 180 := by
  rcases ho with rfl | rfl <;>
  · simp [officeSuspensionAdmissible] at h; omega

/-! ## Art. 5 — temporary substitution for a relevant reason -/

/-- Relevant reasons of art. 5 n.º 2. -/
inductive Motive where
  | seriousIllness | parentalLeave | criminalProcess | weightyReasons
  deriving DecidableEq, Repr

inductive Filer where
  | deputy | groupDirection
  deriving DecidableEq, Repr

structure SubstitutionRequest where
  motive : Motive
  filer : Filer
  /-- n.º 3: declaration of consent of the deputy, needed when filed by the group direction -/
  consentDeclaration : Bool
  requestedDays : Nat
  /-- al. a): days of impediment caused by the serious illness -/
  illnessImpedimentDays : Nat
  /-- al. b): the deputy is on maternity/paternity leave -/
  onParentalLeave : Bool
  /-- al. c): there is an art. 11 n.º 3 procedure to be followed -/
  art11Procedure : Bool
  /-- al. d): the reasons are "ponderosos" of family, personal, professional or academic nature (judgment) -/
  weighty : Bool
  /-- n.º 5: al. d) suspensions already taken in this legislative session -/
  weightyInSession : Nat
  /-- n.º 5: days of al. d) suspension already taken in this legislature -/
  weightyDaysInLegislature : Nat

/-- Source: Lei 7/1993 [decreto] art. 5 n.º 3 (vigor 2021-08-17). Filed by the deputy, or by the group direction with
the deputy's declaration of consent. -/
def properlyFiled (r : SubstitutionRequest) : Bool :=
  match r.filer with
  | .deputy => true
  | .groupDirection => r.consentDeclaration

/-- Source: Lei 7/1993 [decreto] art. 5 n.º 2 (vigor 2021-08-17), with n.º 5. Whether the reason is a "motivo relevante"
and the n.º 5 limits for al. d) are met. `sixMonthsDays` is the six-month cap of n.º 5 in days. -/
def relevantReason (sixMonthsDays : Nat) (r : SubstitutionRequest) : Bool :=
  match r.motive with
  | .seriousIllness => decide (30 ≤ r.illnessImpedimentDays) && decide (r.requestedDays ≤ r.illnessImpedimentDays)
  | .parentalLeave => r.onParentalLeave
  | .criminalProcess => r.art11Procedure
  | .weightyReasons =>
      r.weighty && decide (30 ≤ r.requestedDays) && r.weightyInSession == 0
        && decide (r.weightyDaysInLegislature + r.requestedDays ≤ sixMonthsDays)

/-- Source: Lei 7/1993 [decreto] art. 5 n.º 1 (vigor 2021-08-17). The President of the AR may grant the request when it
is properly filed and grounded on a relevant reason. -/
def substitutionGrantable (sixMonthsDays : Nat) (r : SubstitutionRequest) : Bool :=
  properlyFiled r && relevantReason sixMonthsDays r

/-- Source: Lei 7/1993 [decreto] art. 5 n.º 4 (vigor 2021-08-17). Pay and service time are kept only for al. a), b). -/
def keepsPayAndServiceTime : Motive → Bool
  | .seriousIllness | .parentalLeave => true
  | _ => false

/-- Illness never grounds a substitution of an impediment shorter than 30 days, whatever is requested. -/
theorem illness_needs_30_days (cap : Nat) (r : SubstitutionRequest) (hm : r.motive = .seriousIllness)
    (h : relevantReason cap r = true) : 30 ≤ r.illnessImpedimentDays ∧ r.requestedDays ≤ r.illnessImpedimentDays := by
  simp [relevantReason, hm] at h; omega

/-- Al. d) is granted at most once per session and never beyond the six-month cap. -/
theorem weighty_limits (cap : Nat) (r : SubstitutionRequest) (hm : r.motive = .weightyReasons)
    (h : relevantReason cap r = true) :
    r.weightyInSession = 0 ∧ 30 ≤ r.requestedDays ∧ r.weightyDaysInLegislature + r.requestedDays ≤ cap := by
  simp [relevantReason, hm] at h; omega

/-! ## Art. 11 — immunities -/

/-- A crime as relevant to art. 11: intentional ("doloso") and the maximum prison penalty in months. -/
structure Crime where
  doloso : Bool
  maxPrisonMonths : Nat

/-- Source: Lei 7/1993 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Crime "doloso" with maximum prison over 3 years. -/
def seriousCrime (c : Crime) : Bool := c.doloso && decide (36 < c.maxPrisonMonths)

/-- Source: Lei 7/1993 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Detention or arrest needs the Assembly's
authorisation unless the crime is serious and the deputy is caught in flagrante delicto. -/
def detentionNeedsAuthorisation (c : Crime) (flagrante : Bool) : Bool := !(seriousCrime c && flagrante)

/-- Source: Lei 7/1993 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Hearing as declarant or defendant always needs
authorisation; as defendant the authorisation is mandatory with strong evidence of a serious crime. -/
def hearingAuthorisationMandatory (asArguido strongEvidence : Bool) (c : Crime) : Bool :=
  asArguido && strongEvidence && seriousCrime c

/-- Procedural paths of art. 11 n.º 4. -/
inductive AccusationPath where
  /-- al. a): instruction judge confirms the MP accusation; `challenged`/`upheld` on appeal -/
  | confirmedInInstruction (challenged upheld : Bool)
  /-- al. b): "pronúncia" for facts other than the MP accusation; `final` = trânsito em julgado -/
  | pronunciaDiversa (final : Bool)
  /-- al. c): no instruction; `saneado` = the trial judge has cleaned the case -/
  | noInstruction (saneado : Bool)
  /-- al. d): summary proceedings; `mpRequested` = MP requested the sanction -/
  | sumarissimo (mpRequested : Bool)
  /-- anything else (e.g. instruction judge did not confirm) -/
  | other

/-- Source: Lei 7/1993 [decreto] art. 11 n.º 4 (vigor 1900-01-01). When the accusation becomes definitive. -/
def accusationDefinitive : AccusationPath → Bool
  | .confirmedInInstruction challenged upheld => !challenged || upheld
  | .pronunciaDiversa final => final
  | .noInstruction saneado => saneado
  | .sumarissimo mpRequested => mpRequested
  | .other => false

/-- Outcome of the Assembly's decision under art. 11 n.º 3. -/
inductive SuspensionDecision where
  | notDue | mandatory | discretionary
  deriving DecidableEq, Repr

/-- Source: Lei 7/1993 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Once the accusation is definitive the Assembly
decides on suspension: mandatory for crimes of the n.º 1 type (al. a), otherwise discretionary; the Assembly may limit
its duration (al. b) — not modelled as a constraint, see header. -/
def suspensionDecision (p : AccusationPath) (c : Crime) : SuspensionDecision :=
  if accusationDefinitive p then (if seriousCrime c then .mandatory else .discretionary) else .notDue

/-- Source: Lei 7/1993 [decreto] art. 11 n.º 5 (vigor 1900-01-01). An authorisation request does not lapse at the end of
the legislature if the deputy is re-elected. -/
def requestStillPending (legislatureEnded reElected : Bool) : Bool := !legislatureEnded || reElected

/-- Source: Lei 7/1993 [decreto] art. 11 n.º 7 (vigor 1900-01-01). Prescription is suspended from the day the judge's
request enters the AR; after a refusal it stays suspended while the deputy keeps the prerogative. `refused = none`
means no decision yet; after a grant, the end of the suspension is left to CP art. 120. -/
def prescriptionSuspended (entered : Option Date) (today : Date) (refused : Option Bool)
    (stillHasPrerogative : Bool) : Bool :=
  match entered with
  | none => false
  | some e =>
      decide (e ≤ today) &&
        (match refused with
         | some true => stillHasPrerogative
         | _ => true)

/-- Without flagrante delicto, every detention needs the Assembly's authorisation, whatever the crime. -/
theorem no_detention_without_flagrante (c : Crime) : detentionNeedsAuthorisation c false = true := by
  simp [detentionNeedsAuthorisation]

/-- Every crime that allows detention without authorisation forces suspension once the accusation is definitive. -/
theorem flagrante_crime_forces_suspension (c : Crime) (p : AccusationPath)
    (h : detentionNeedsAuthorisation c true = false) (hd : accusationDefinitive p = true) :
    suspensionDecision p c = .mandatory := by
  simp [detentionNeedsAuthorisation] at h
  simp [suspensionDecision, hd, h]

/-- A mandatory hearing authorisation (n.º 2) and a mandatory suspension (n.º 3 a) use the same crime threshold. -/
theorem mandatory_hearing_implies_mandatory_suspension (s : Bool) (c : Crime) (p : AccusationPath)
    (h : hearingAuthorisationMandatory true s c = true) (hd : accusationDefinitive p = true) :
    suspensionDecision p c = .mandatory := by
  simp [hearingAuthorisationMandatory] at h
  simp [suspensionDecision, hd, h.2]

/-! ## Art. 16-A — daily allowances -/

/-- Source: Lei 7/1993 [decreto] art. 16-A n.º 2 (vigor 2024-02-16). The eleven municipalities of the Lisbon area. -/
def lisbonAreaMunicipalities : List String :=
  ["Lisboa", "Oeiras", "Cascais", "Loures", "Sintra", "Vila Franca de Xira", "Almada", "Seixal", "Barreiro",
   "Amadora", "Odivelas"]

/-- Source: Lei 7/1993 [decreto] art. 16-A n.º 2 (vigor 2024-02-16). Paid days in a week: days of presence in
parliamentary work plus two (read: when the week has at least one day of presence). -/
def paidDaysInWeek (presenceDays : Nat) : Nat := if presenceDays = 0 then 0 else presenceDays + 2

/-- Source: Lei 7/1993 [decreto] art. 16-A n.º 2 (vigor 2024-02-16). Source: Lei 7/1993 [decreto] art. 16-A n.º 3
(vigor 2024-02-16). Weekly allowance: full Government daily rate outside the Lisbon area, one third inside. -/
def weeklyAllowance (governmentDailyRate : Cents) (residence : String) (presenceDays : Nat) : Cents :=
  let full := governmentDailyRate * (paidDaysInWeek presenceDays : Int)
  if residence ∈ lisbonAreaMunicipalities then full / 3 else full

theorem lisbon_area_gets_less (rate : Cents) (hr : 0 ≤ rate) (d : Nat) :
    weeklyAllowance rate "Lisboa" d ≤ weeklyAllowance rate "Porto" d := by
  have : 0 ≤ rate * (paidDaysInWeek d : Int) := Int.mul_nonneg hr (Int.natCast_nonneg _)
  have h1 : weeklyAllowance rate "Lisboa" d = rate * (paidDaysInWeek d : Int) / 3 := by
    simp [weeklyAllowance, lisbonAreaMunicipalities]
  have h2 : weeklyAllowance rate "Porto" d = rate * (paidDaysInWeek d : Int) := by
    simp [weeklyAllowance, lisbonAreaMunicipalities]
  rw [h1, h2]
  unfold Cents at *
  omega

/-! ## Art. 21-A — impediments of companies -/

/-- Source: Lei 7/1993 [decreto] art. 21-A n.º 1 (vigor 1900-01-01). Deputy's own holding over 10 %. -/
def barredN1 (deputyShare : Rate) : Bool := decide (10000 < deputyShare)

/-- Source: Lei 7/1993 [decreto] art. 21-A n.º 2 a) (vigor 1900-01-01). Some relative (spouse, ascendant, descendant,
collateral to 2nd degree, de facto partner) holds over 10 % ("em igual percentagem"). -/
def barredN2a (familyShares : List Rate) : Bool := familyShares.any (fun s => decide (10000 < s))

/-- Source: Lei 7/1993 [decreto] art. 21-A n.º 2 b) (vigor 1900-01-01). The deputy, alone or jointly with relatives,
holds at least 10 %. `jointNeedsDeputyStake` is the reading where "conjuntamente" needs a deputy share. -/
def barredN2b (jointNeedsDeputyStake : Bool) (deputyShare : Rate) (familyShares : List Rate) : Bool :=
  decide (10000 ≤ deputyShare) ||
    ((!jointNeedsDeputyStake || decide (0 < deputyShare)) &&
      decide (10000 ≤ deputyShare + (familyShares.foldl (· + ·) 0)))

/-- Source: Lei 7/1993 [decreto] art. 21-A n.º 1 (vigor 1900-01-01). The company is barred from public procurement and
contracts with the State and other public bodies. -/
def companyBarred (jointNeedsDeputyStake : Bool) (deputyShare : Rate) (familyShares : List Rate) : Bool :=
  barredN1 deputyShare || barredN2a familyShares || barredN2b jointNeedsDeputyStake deputyShare familyShares

theorem n1_subsumed_by_b (j : Bool) (s : Rate) (fs : List Rate) (h : barredN1 s = true) :
    barredN2b j s fs = true := by
  simp only [barredN1, decide_eq_true_eq] at h
  simp only [barredN2b, Bool.or_eq_true, decide_eq_true_eq]
  unfold Rate at *
  exact Or.inl (by omega)

theorem deputy_exactly_ten_caught_only_by_b (j : Bool) :
    barredN1 10000 = false ∧ barredN2b j 10000 [] = true := by
  cases j <;> decide

theorem family_alone_ten_reading_gap :
    companyBarred true 0 [10000] = false ∧ companyBarred true 1000 [9000] = true ∧
    companyBarred false 0 [10000] = true := by decide

/-! ## Art. 21-B — consequences of incompatibilities and impediments -/

/-- Source: Lei 7/1993 [decreto] art. 21-B n.º 1 (vigor 1900-01-01). Deadline to end the situation after notification
(issued once the Plenary approves the committee's opinion). -/
def cureDeadline (notified : Date) : Date := notified.addDays 30

inductive Breach where
  | incompatibility
  /-- breach of art. 21 n.º 4, 5, 6 -/
  | impedimentArt21
  deriving DecidableEq, Repr

/-- Consequences of art. 21-B. -/
structure Consequence where
  lossOfMandate : Bool
  warning : Bool
  suspensionDays : Nat
  repayment : Cents
  deriving DecidableEq, Repr

def noConsequence : Consequence := ⟨false, false, 0, 0⟩

/-- Source: Lei 7/1993 [decreto] art. 21-B n.º 2 (vigor 1900-01-01). Source: Lei 7/1993 [decreto] art. 21-B n.º 3
(vigor 1900-01-01). After the 30-day period: a persisting incompatibility costs the mandate (art. 8 n.º 1 a); a
persisting art. 21 impediment brings a warning, suspension while it lasts but at least 50 days, and repayment of all
public remuneration received since it began. -/
def consequence (b : Breach) (notified today : Date) (persists : Bool) (remainingViceDays : Nat)
    (remunerationSinceStart : Cents) : Consequence :=
  if persists && decide (cureDeadline notified < today) then
    match b with
    | .incompatibility => { noConsequence with lossOfMandate := true }
    | .impedimentArt21 => ⟨false, true, max 50 remainingViceDays, remunerationSinceStart⟩
  else noConsequence

theorem impediment_suspension_at_least_50 (n t : Date) (v : Nat) (r : Cents)
    (h : (consequence .impedimentArt21 n t true v r).warning = true) :
    50 ≤ (consequence .impedimentArt21 n t true v r).suspensionDays := by
  unfold consequence at *
  split <;> simp_all [noConsequence]
  omega

/-! ## Art. 23, 24 — absences -/

inductive PlenaryEvent where
  /-- meeting or vote previously scheduled in Plenary -/
  | scheduled
  /-- convocation after lack of quorum (art. 24) -/
  | quorumConvocation
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 7/1993 [decreto] art. 24 (vigor 1900-01-01). Source: Lei 7/1993 [decreto] art. 23 n.º 1
(vigor 1900-01-01). An absence counts for the plenary discount when unjustified (art. 8) at a scheduled meeting or vote
or at a convocation made after lack of quorum. -/
def plenaryAbsenceCounts (e : PlenaryEvent) (justified : Bool) : Bool :=
  !justified && (e == .scheduled || e == .quorumConvocation)

/-- Source: Lei 7/1993 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Discount in twentieths of the monthly salary for
`n` counted plenary absences: 1/20 each for the first three, 1/10 each after. -/
def plenaryDiscountTwentieths (n : Nat) : Nat := if n ≤ 3 then n else 3 + 2 * (n - 3)

/-- Source: Lei 7/1993 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Discount in cents; nothing beyond the Regimento's
loss-of-mandate limit (`lossLimit`) is discounted, since the mandate is then lost. -/
def plenaryDiscount (salary : Cents) (lossLimit n : Nat) : Cents :=
  salary * (plenaryDiscountTwentieths (min n lossLimit) : Int) / 20

/-- Source: Lei 7/1993 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Committee discount: 1/30 per absence, at most four
per committee and legislative session. -/
def committeeDiscount (salary : Cents) (n : Nat) : Cents := salary * (min n 4 : Int) / 30

/-- Source: Lei 7/1993 [decreto] art. 23 n.º 3 (vigor 1900-01-01). More than four unjustified absences in a committee
in a session cost the seat in that committee. -/
def losesCommitteeSeat (n : Nat) : Bool := decide (4 < n)

/-- Source: Lei 7/1993 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Discounts and loss of seat may be applied only after
eight days from the President's notification, if the deputy says nothing or the reasons are rejected. -/
def sanctionApplicable (notified today : Date) (replied reasonsAccepted : Bool) : Bool :=
  decide (notified.addDays 8 < today) && (!replied || !reasonsAccepted)

theorem plenaryDiscount_monotone (a b : Nat) (h : a ≤ b) :
    plenaryDiscountTwentieths a ≤ plenaryDiscountTwentieths b := by
  unfold plenaryDiscountTwentieths; split <;> split <;> omega

theorem plenary_discount_exceeds_salary : plenaryDiscountTwentieths 12 = 21 := rfl

theorem committee_discount_capped (s : Cents) (hs : 0 ≤ s) (n : Nat) :
    committeeDiscount s n ≤ committeeDiscount s 4 := by
  unfold committeeDiscount
  apply Int.ediv_le_ediv (by decide)
  apply Int.mul_le_mul_of_nonneg_left _ hs
  omega

/-- Reasons that are given and accepted always block the discount, whatever the date. -/
theorem accepted_reasons_block (n t : Date) : sanctionApplicable n t true true = false := by
  simp [sanctionApplicable]

/-! ## Art. 28, 29 — former and honorary deputies -/

/-- Source: Lei 7/1993 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Source: Lei 7/1993 [decreto] art. 28 n.º 2
(vigor 1900-01-01). Former deputies with at least four years of mandate get an identity card and free transit. -/
def formerDeputyPrerogatives (monthsServed : Nat) : Bool := decide (48 ≤ monthsServed)

/-- Source: Lei 7/1993 [decreto] art. 29 n.º 2 (vigor 1900-01-01). The proposal must be signed by at least a quarter
of the deputies in office. -/
def honoraryProposalValid (signatories deputiesInOffice : Nat) : Bool := decide (deputiesInOffice ≤ 4 * signatories)

/-- Source: Lei 7/1993 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Title awarded by Plenary deliberation on a valid,
reasoned proposal for decisive services to the parliamentary institution (judgment). -/
def honoraryAwarded (signatories deputiesInOffice : Nat) (decisiveServices plenaryApproves : Bool) : Bool :=
  honoraryProposalValid signatories deputiesInOffice && decisiveServices && plenaryApproves

/-- Source: Lei 7/1993 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Card and former-deputy prerogatives: from four years
of mandate, or from the honorary title. -/
def hasCardAndPrerogatives (monthsServed : Nat) (honorary : Bool) : Bool :=
  formerDeputyPrerogatives monthsServed || honorary

/-- The honorary title gives the art. 28 prerogatives without the four-year requirement. -/
theorem honorary_bypasses_four_years : hasCardAndPrerogatives 0 true = true ∧ hasCardAndPrerogatives 47 false = false :=
  by decide

end Law.Acts.Lei_7_1993.P007
