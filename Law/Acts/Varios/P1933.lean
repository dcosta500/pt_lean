import Law.Common

/-!
# Varios — batch 1933

## Articles formalized
* Lei 142/1985 [corpo] art. 11 (by-elections on creation of a municipality unless the creating law is published in the
  12 months before or after the end of the general-election period; dates fixed within 30 days of entry into force).
* Lei 30/2010 [corpo] arts. 2 (regulation of exposure limits within six months; especially prudent levels for magnetic
  fields at six listed site types, with the exception for health units' own essential equipment), 3 (13-year
  compliance deadline; 2-year survey; 3-year national plan; municipal opinion required in licensing new lines).
* Lei 42/2017 [corpo] arts. 4 (criteria; longevity of at least 25 years), 5 (municipal regulations; DGPC opinion in
  60 days; own weighting replaces art. 6 n.º 4), 6 (who may start the procedure; 20-day public consultation;
  default grant rule of n.º 4; four-year validity, automatic renewal, revocation), 7 (tenant's preference right
  within 30 days or the longer period granted, else it lapses; municipal assignment of position; tenant's works),
  13 (60 consecutive days to confirm prior recognitions; NRAU protections until 2027-12-31 unless agreement).
* Lei 33/2025 [corpo] arts. 11 (nine-member Council: 1 + 5 + 1 + 2; utentes' representatives elected by absolute
  majority of deputies in office), 13 (regulation within 60 days).
* LO 3/2006 [corpo] arts. 2 (parity: at least 40 % of each sex rounded to the nearest unit; no more than two
  consecutive candidates of the same sex), 8 (report every four years).
* LO 2/2023 [decreto] arts. 9 (temporary-use protocols: ministerial authorisation, at most one year, renewable for
  equal periods, until the end of the operation), 11 (tacit homologation of valuations after 30 working days of DGTF
  silence), 16 (notification of unlicensed users within up to one year), 20 (revenue split 90 % / 5 % / 5 %;
  transfer within 60 days), 27 (registration-fee exemptions; credential case requires the despacho within 180 days).
* Portaria 313/2009 [decreto] arts. 3 (prior notice: 10 days after extinction to pay or join a plan; also to the
  lawyer, electronically), 4 (inclusion in the public list after the 10-day period unless paid / plan communicated;
  missing data a)–d) of art. 5 n.º 2 blocks inclusion), 6 (suspension, re-inclusion, exclusion; automatic removal
  of entries of proceedings ended more than five years ago), 10 (automatic suspension when the registry has not
  decided an amendment request within two working days).
* Portaria 263/2014 [anexo] arts. 6 (regularisation plan of an instalment: at most 36 months; legal interest rate
  is a parameter), 8 (default after 60 working days unless regularisation/renegotiation requested), 9 (notice
  within the 15 working days before the due date; arrears at 30 working days; CPA notice and recovery at 60 days).

Triaged: none.

## Modelling choices and readings
* Calendar months via a local `addMonths` (same day, clamped to the end of the month); years = 12 months.
  Day counts and working-day counts are `Nat` inputs counted from the stated trigger (holiday calendar is outside
  the texts). Where the text runs a period from an act's entry into force, that date is a parameter.
* Lei 142/1985 art. 11 n.º 1: "nos 12 meses anteriores ou posteriores ao termo do prazo" read as the closed window
  [end − 12 months, end + 12 months]; the end of the legal election period is an input.
* Lei 42/2017 art. 4: the 25-year longevity is computed from the start date of the activity; every other element is
  a judgment `Bool`. Art. 6 n.º 4 opens "Sem prejuízo do disposto no artigo anterior": a municipal regulation with
  its own weighting (art. 5 c)) replaces the default rule; it is modelled as an optional decision function.
* Lei 42/2017 art. 6 n.º 5: "período mínimo de quatro anos, automaticamente renovável" with revocation under n.º 6 at
  any time ("sem prejuízo do disposto no número seguinte"); the recognition is in force until revoked.
* LO 3/2006 art. 2: nearest-unit rounding of 40 % of n is `(4n + 5) / 10`; ties never occur (`parity_no_tie`).
  The sexes are `Bool`.
* LO 2/2023 art. 27 n.º 2: the 180 days have no stated trigger in the text; the count is an input.
* Portaria 263/2014 art. 9 n.º 7 says "60 dias" while art. 8 n.º 1 says "60 dias úteis". DL 4/2015 [anexo] art. 87 c)
  (read in this session: periods are suspended on Saturdays, Sundays and holidays) would make them coincide; read as
  calendar days, art. 9 n.º 7–8 can send the debt to recovery before art. 8 n.º 1 deems the plan breached
  (`art9_recovery_before_default_calendar`). Art. 8 n.º 2 recovery presupposes the breach ("Verificando-se o
  incumprimento"), so this is recorded as a note, not a finding.

## Theorems
* `byElection_required_far_before` (Lei 142/1985 art. 11).
* `survey_before_plan_before_compliance` (Lei 30/2010 art. 3).
* `longevity_necessary_by_default` (Lei 42/2017 art. 6 n.º 4).
* `council_size_nine` (Lei 33/2025 art. 11).
* `parity_no_tie`, `parity_satisfiable`, `consecutive_rule_not_sufficient`, `quota_not_sufficient` (LO 3/2006 art. 2:
  n.º 2 is announced as the means to comply with n.º 1 but neither implies the other; both apply cumulatively).
* `revenue_split_exact` (LO 2/2023 art. 20).
* `art9_recovery_before_default_calendar`, `art9_eq_art8_working_days` (Portaria 263/2014).

## Notes (not findings)
* Portaria 313/2009 art. 10 n.º 1 refers to "o requerimento referido no n.º 1 do artigo 6.º", but in the current
  text art. 6 n.º 1 is about suspension on a payment plan; the request for "alteração ou rectificação" is in art. 8
  n.º 1 (electronic route a)). The description in art. 10 identifies the request unambiguously, so the rule is
  modelled on the art. 8 request. Art. 10 n.º 2 speaks of processes "retirados" under n.º 1, which only suspends.
* Portaria 313/2009 art. 6 n.º 5 calls art. 3 n.º 1 a "dever de não inclusão"; art. 3 n.º 1 is the prior notice.
* Lei 42/2017 art. 5 c) points to "n.º 4 do artigo seguinte" (art. 6 n.º 4): correct.

## Left out
* Lei 30/2010 art. 3 n.os 3–8 and Lei 42/2017 art. 7 n.os 1–2 (aims, consultation lists, benefits under other
  legislation); LO 2/2023 art. 11 n.os 1–6 and art. 27 n.º 3 (competences, applicable norms); LO 3/2006 art. 2
  n.os 3–4 (revoked).
-/

namespace Law.Acts.Varios.P1933
open Law

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Lei 142/1985 -/

/-- Source: Lei 142/1985 [corpo] art. 11 n.º 1 (vigor 1998-07-23). Creating a municipality triggers elections for all
bodies of the municipalities involved, unless the creating law is published within 12 months before or after the end
of the period for the general elections. -/
def byElectionRequired (lawPublication generalElectionEnd : Date) : Bool :=
  !(decide (generalElectionEnd ≤ addMonths lawPublication 12) &&
    decide (lawPublication ≤ addMonths generalElectionEnd 12))

/-- Source: Lei 142/1985 [corpo] art. 11 n.º 2 (vigor 1998-07-23). The competent body fixes the date and calendar of the
by-elections within at most 30 days of the law's entry into force. -/
def byElectionScheduledOnTime (lawEntryIntoForce fixing : Date) : Bool :=
  decide (fixing ≤ lawEntryIntoForce.addDays 30)

theorem byElection_required_far_before (p e : Date) (h : addMonths p 12 < e) :
    byElectionRequired p e = true := by
  unfold byElectionRequired
  have : ¬ (e ≤ addMonths p 12) := by
    intro h'; exact absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)
  simp [this]

/-! ## Lei 30/2010 -/

/-- Source: Lei 30/2010 [corpo] art. 2 n.º 1 (vigor 2018-05-09). The Government regulates the maximum exposure levels by
decree-law within six months of the law's entry into force. -/
def exposureRegulationOnTime (entryIntoForce regulation : Date) : Bool :=
  decide (regulation ≤ addMonths entryIntoForce 6)

/-- Field type covered by art. 2 n.º 1. -/
inductive Field | magnetic | electric
  deriving DecidableEq, Repr

/-- Sites listed in art. 2 n.º 2 (`other` = any other place). -/
inductive Site | healthUnit | school | elderlyHome | playground | residential | sports | other
  deriving DecidableEq, Repr

/-- Source: Lei 30/2010 [corpo] art. 2 n.º 2 (vigor 2018-05-09). Especially prudent levels are required for magnetic
fields at the six listed site types; for health units the exposure from their own indispensable equipment is excepted. -/
def prudentLevelRequired (f : Field) (s : Site) (fromOwnEssentialEquipment : Bool) : Bool :=
  f == .magnetic &&
    match s with
    | .healthUnit => !fromOwnEssentialEquipment
    | .other => false
    | _ => true

/-- Source: Lei 30/2010 [corpo] art. 3 n.º 1 (vigor 2018-05-09). All high and very high voltage lines, installations and
equipment must comply with the art. 2 limits within 13 years of entry into force. -/
def complianceDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce (13 * 12)

/-- Source: Lei 30/2010 [corpo] art. 3 n.º 2 a) (vigor 2018-05-09). Survey of all violating situations within two years. -/
def surveyDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce (2 * 12)

/-- Source: Lei 30/2010 [corpo] art. 3 n.º 2 b) (vigor 2018-05-09). National correction plan within three years. -/
def planDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce (3 * 12)

/-- Source: Lei 30/2010 [corpo] art. 3 n.º 9 (vigor 2018-05-09). A licensing file for new routes must carry a reasoned
opinion of every municipal council whose territory is crossed. -/
def licensingFileComplete (municipalOpinions : List Bool) : Bool := municipalOpinions.all id

theorem survey_before_plan_before_compliance :
    ∀ t ∈ [(⟨2010, 9, 7⟩ : Date), ⟨2016, 2, 29⟩, ⟨2018, 5, 9⟩],
      surveyDeadline t < planDeadline t ∧ planDeadline t < complianceDeadline t := by decide

/-! ## Lei 42/2017 -/

/-- Source: Lei 42/2017 [corpo] art. 4 n.º 2 a) (vigor 1900-01-01). Recognised longevity: activity carried on for at
least 25 years. -/
def longevity (activityStart today : Date) : Bool := decide (addMonths activityStart (25 * 12) ≤ today)

/-- Elements of art. 4 (all but longevity are judgments). -/
structure Candidate where
  activityStart : Date
  localHistory : Bool      -- art. 4 n.º 2 b)
  identity : Bool          -- art. 4 n.º 2 c)
  uniqueness : Bool        -- art. 4 n.º 2 d)
  artisticHeritage : Bool  -- art. 4 n.º 3 a)
  collection : Bool        -- art. 4 n.º 3 b)
  localReference : Bool    -- art. 4 n.º 4 a)
  safeguardNeed : Bool     -- art. 4 n.º 4 b)
  disseminationNeed : Bool -- art. 4 n.º 4 c)

/-- Source: Lei 42/2017 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Default grant rule: longevity plus one of art. 4 n.º 2
b)–d), and at least one material (n.º 3) or immaterial (n.º 4) heritage element. -/
def defaultGrant (c : Candidate) (today : Date) : Bool :=
  (longevity c.activityStart today && (c.localHistory || c.identity || c.uniqueness)) &&
  (c.artisticHeritage || c.collection || c.localReference || c.safeguardNeed || c.disseminationNeed)

/-- Source: Lei 42/2017 [corpo] art. 5 (vigor 1900-01-01). The DGPC opinion on a municipal regulation is due within at
most 60 days. -/
def dgpcOpinionOnTime (days : Nat) : Bool := days ≤ 60

/-- Source: Lei 42/2017 [corpo] art. 5 c), art. 6 n.º 4 (vigor 1900-01-01). A municipal regulation may set its own
weighting (minimum criteria, majorations), which then replaces the default rule. -/
def grant (municipalWeighting : Option (Candidate → Date → Bool)) (c : Candidate) (today : Date) : Bool :=
  match municipalWeighting with
  | some w => w c today
  | none => defaultGrant c today

/-- Who may start the procedure (art. 6 n.º 2). -/
inductive Initiator | exOfficio | holder | parishBody | heritageAssociation | other
  deriving DecidableEq, Repr

/-- Source: Lei 42/2017 [corpo] art. 6 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). The procedure starts ex officio or on
request of the holder, the parish body or a heritage association; the câmara decides after hearing the junta and after
a 20-day public consultation. -/
def procedureValid (i : Initiator) (juntaHeard : Bool) (consultationDays : Nat) : Bool :=
  i != .other && juntaHeard && 20 ≤ consultationDays

/-- Source: Lei 42/2017 [corpo] art. 6 n.º 5, n.º 6 (vigor 1900-01-01). Recognition lasts at least four years and is
renewed automatically; it ends only by revocation for changes that defeat its grounds. Returns the four-year period
(0-based) the recognition is in at `yearsSince`, or `none` if revoked. -/
def recognitionPeriod (yearsSince : Nat) (revokedAt : Option Nat) : Option Nat :=
  match revokedAt with
  | some r => if r ≤ yearsSince then none else some (yearsSince / 4)
  | none => some (yearsSince / 4)

theorem longevity_necessary_by_default (c : Candidate) (t : Date)
    (h : longevity c.activityStart t = false) : defaultGrant c t = false := by
  simp [defaultGrant, h]

/-- Source: Lei 42/2017 [corpo] art. 7 n.º 3, n.º 4 (vigor 1900-01-01). The tenant must exercise the preference right
within 30 days of receiving the sale project, or the longer period granted, under pain of lapse. -/
def preferenceExercisedOnTime (daysSinceCommunication : Nat) (grantedPeriod : Nat) : Bool :=
  daysSinceCommunication ≤ max 30 grantedPeriod

/-- Source: Lei 42/2017 [corpo] art. 7 n.º 6 (vigor 1900-01-01). Assignment of a non-residential lease to the
municipality without landlord authorisation: only for a recognised non-profit entity. -/
def assignmentToMunicipalityFree (recognised nonProfit nonResidential toLocalMunicipality : Bool) : Bool :=
  recognised && nonProfit && nonResidential && toLocalMunicipality

/-- Source: Lei 42/2017 [corpo] art. 7 n.º 7 (vigor 1900-01-01). The tenant may carry out indispensable conservation
works when the landlord, once asked, does not start them in reasonable time (a judgment). -/
def tenantMayDoWorks (recognised indispensable landlordAsked landlordFailedReasonableTime : Bool) : Bool :=
  recognised && indispensable && landlordAsked && landlordFailedReasonableTime

/-- Source: Lei 42/2017 [corpo] art. 13 n.º 1 (vigor 2023-01-10). Prior municipal recognitions must be confirmed under
art. 4 within 60 consecutive days of the law's entry into force. -/
def confirmationOnTime (entryIntoForce confirmation : Date) : Bool :=
  decide (confirmation ≤ entryIntoForce.addDays 60)

/-- Source: Lei 42/2017 [corpo] art. 13 n.º 2, n.º 3 (vigor 2023-01-10). Until 2027-12-31: tenants in the situation of
NRAU art. 51 n.º 4 d) cannot be moved to the NRAU without agreement (n.º 2), and landlords of leases already moved
cannot oppose renewal (n.º 3). -/
def nraUProtected (d : Date) (partiesAgree : Bool) : Bool :=
  decide (d ≤ ⟨2027, 12, 31⟩) && !partiesAgree

/-! ## Lei 33/2025 -/

/-- Source: Lei 33/2025 [corpo] art. 11 (vigor 2026-08-25). Seats: president (a), utentes (b), DGS professional (c),
Ordens' experts (d). -/
def councilSeats : List Nat := [1, 5, 1, 2]

/-- Source: Lei 33/2025 [corpo] art. 11 b) (vigor 2026-08-25). The five utentes' representatives are elected by the
Assembleia by absolute majority of deputies in office. -/
def utenteElected (votesFor deputiesInOffice : Nat) : Bool := deputiesInOffice < 2 * votesFor

theorem council_size_nine : councilSeats.foldl (· + ·) 0 = 9 := by decide

/-- Source: Lei 33/2025 [corpo] art. 13 (vigor 1900-01-01). Regulation within 60 days (of entry into force). -/
def lei33RegulationOnTime (daysSinceEntry : Nat) : Bool := daysSinceEntry ≤ 60

/-! ## LO 3/2006 -/

/-- Source: LO 3/2006 [corpo] art. 2 n.º 1 (vigor 2019-07-27). Minimum representation of each sex: 40 % of the list,
rounded to the nearest unit. -/
def minPerSex (n : Nat) : Nat := (4 * n + 5) / 10

/-- No more than two consecutive candidates of the same sex. -/
def noThreeInARow : List Bool → Bool
  | a :: b :: c :: rest => !(a == b && b == c) && noThreeInARow (b :: c :: rest)
  | _ => true

/-- Source: LO 3/2006 [corpo] art. 2 n.º 1 (vigor 2019-07-27). Quota check. -/
def quotaOk (l : List Bool) : Bool :=
  minPerSex l.length ≤ l.count true && minPerSex l.length ≤ l.count false

/-- Source: LO 3/2006 [corpo] art. 2 n.º 1, n.º 2 (vigor 2019-07-27). A list is paritarian iff it meets the 40 % quota
and has no more than two consecutive candidates of the same sex. -/
def listParitarian (l : List Bool) : Bool := quotaOk l && noThreeInARow l

theorem parity_no_tie (n : Nat) : (4 * n) % 10 ≠ 5 := by omega

theorem parity_satisfiable (n : Nat) : 2 * minPerSex n ≤ n := by unfold minPerSex; omega

theorem consecutive_rule_not_sufficient :
    noThreeInARow [true, true, false, true, true] = true ∧
    quotaOk [true, true, false, true, true] = false := by decide

theorem quota_not_sufficient :
    quotaOk [true, true, true, false, false] = true ∧
    noThreeInARow [true, true, true, false, false] = false := by decide

/-- Source: LO 3/2006 [corpo] art. 8 (vigor 2019-07-27). The impact report is presented every four years. -/
def reportOnTime (lastReportYear reportYear : Nat) : Bool := reportYear ≤ lastReportYear + 4

/-! ## LO 2/2023 -/

/-- Source: LO 2/2023 [decreto] art. 9 n.º 3, n.º 4 (vigor 1900-01-01). Temporary-use protocol: authorised by the
defence minister, each period of at most one year (renewable for equal periods), and only until the operation ends. -/
def protocolPeriodValid (authorised : Bool) (periodMonths : Nat) (operationConcluded : Bool) : Bool :=
  authorised && periodMonths ≤ 12 && !operationConcluded

/-- Homologation status of a valuation report. -/
inductive Homologation | express (approved : Bool) | tacit | pending
  deriving DecidableEq, Repr

/-- Source: LO 2/2023 [decreto] art. 11 n.º 6, n.º 7 (vigor 1900-01-01). Valuations are homologated by the DGTF; if it
does not pronounce within 30 working days of receiving the reports, the values are tacitly homologated. -/
def homologation (decision : Option (Nat × Bool)) (workingDaysElapsed : Nat) : Homologation :=
  match decision with
  | some (d, ok) => if d ≤ 30 then .express ok else .tacit
  | none => if 30 < workingDaysElapsed then .tacit else .pending

/-- Source: LO 2/2023 [decreto] art. 16 (vigor 1900-01-01). The DGRDN notifies unlicensed users of the regularisation
procedure within a transitional period of up to one year. -/
def unlicensedNoticeOnTime (start notice : Date) : Bool := decide (notice ≤ addMonths start 12)

/-- Source: LO 2/2023 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Revenue split (exact, units of 10⁻⁵ cent):
90 % execution of the law, 5 % DGRDN, 5 % DGTF. -/
def revenueSplit (r : Cents) : Int × Int × Int := (scaled r 90000, scaled r 5000, scaled r 5000)

/-- Source: LO 2/2023 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Funds are transferred to the DGRDN within 60 days. -/
def revenueTransferOnTime (days : Nat) : Bool := days ≤ 60

theorem revenue_split_exact (r : Cents) :
    (revenueSplit r).1 + (revenueSplit r).2.1 + (revenueSplit r).2.2 = r * 100000 := by
  simp only [revenueSplit, scaled]; omega

/-- Source: LO 2/2023 [decreto] art. 27 n.º 1, n.º 2 (vigor 1900-01-01). Exempt from land-registry fees: properties in
the art. 1 n.º 3 despacho, or properties on a DGRDN credential whose despacho is presented within 180 days. -/
def registryFeeExempt (inDespacho onCredential : Bool) (despachoPresentedAfterDays : Option Nat) : Bool :=
  inDespacho || (onCredential && match despachoPresentedAfterDays with
    | some d => d ≤ 180
    | none => false)

/-! ## Portaria 313/2009 -/

/-- Source: Portaria 313/2009 [decreto] art. 3 n.º 1, n.º 2 (vigor 2013-09-01). The prior notice is given together with
the CPC art. 750 notification/citation, warns of the 10-day period and of inclusion in the list, and is also sent
electronically to the lawyer if there is one. -/
def priorNoticeValid (simultaneous warns hasLawyer lawyerNotifiedElectronically : Bool) : Bool :=
  simultaneous && warns && (!hasLawyer || lawyerNotifiedElectronically)

/-- Source: Portaria 313/2009 [decreto] art. 3 n.º 1 (vigor 2013-09-01). Days the debtor has after extinction to pay or
join a payment plan. -/
def payOrPlanDays : Nat := 10

/-- Source: Portaria 313/2009 [decreto] art. 4 n.º 1, n.º 2, n.º 3 (vigor 2013-09-01). After the 10-day period from the
extinction notice, the agent includes the debtor unless he paid or joined a plan communicated to the agent and GRAL;
the absence of any of art. 5 n.º 2 a)–d) blocks inclusion. -/
def includeInList (daysSinceNotice : Nat) (paid planCommunicated dataAtoDPresent : Bool) : Bool :=
  decide (payOrPlanDays < daysSinceNotice) && !paid && !planCommunicated && dataAtoDPresent

/-- Entry status in the public list. -/
inductive Status | listed | suspended | excluded
  deriving DecidableEq, Repr

/-- Events of art. 6 (with the communications required). -/
inductive Event | planJoinedAndKept | planBreached | debtPaid
  deriving DecidableEq, Repr

/-- Source: Portaria 313/2009 [decreto] art. 6 n.º 1, n.º 2, n.º 3 (vigor 2013-09-01). Suspension on a plan, re-inclusion
on its breach, exclusion on payment. -/
def step : Status → Event → Status
  | .listed, .planJoinedAndKept => .suspended
  | .suspended, .planBreached => .listed
  | .excluded, _ => .excluded
  | _, .debtPaid => .excluded
  | s, _ => s

/-- Source: Portaria 313/2009 [decreto] art. 6 n.º 4 (vigor 2013-09-01). Entries of executions ended more than five
years ago are removed automatically. -/
def autoRemoved (executionEnded today : Date) : Bool := decide (addMonths executionEnded (5 * 12) < today)

/-- Source: Portaria 313/2009 [decreto] art. 10 n.º 1 (vigor 1900-01-01). If the registry has not decided the
electronic amendment/rectification request within two working days, the data are suspended until decision. -/
def suspendedPendingRequest (workingDaysSinceRequest : Nat) (decided : Bool) : Bool :=
  !decided && 2 < workingDaysSinceRequest

/-! ## Portaria 263/2014 -/

/-- Source: Portaria 263/2014 [anexo] art. 6 n.º 1, n.º 3 (vigor 1900-01-01). A regularisation plan of an instalment,
on request, with periodicity authorised by the intermediate body, cannot exceed 36 months. -/
def regularisationPlanValid (requested authorised : Bool) (months : Nat) : Bool :=
  requested && authorised && months ≤ 36

/-- Source: Portaria 263/2014 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Interest on the plan instalments at the legal
rate (Civil Code art. 559 n.º 1, a parameter in milli-percent), exact in units of 10⁻⁵ cent per year. -/
def regularisationInterest (legalRate : Rate) (balance : Cents) : Int := scaled balance legalRate

/-- Source: Portaria 263/2014 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Breach of the plan: 60 working days after the due
date, the instalment is not fully paid and no regularisation or renegotiation was requested. -/
def planBreached (workingDaysSinceDue : Nat) (fullyPaid requested : Bool) : Bool :=
  60 < workingDaysSinceDue && !fullyPaid && !requested

/-- Source: Portaria 263/2014 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Notice of the instalment within the 15 working
days before the due date. -/
def dueNoticeOnTime (workingDaysBeforeDue : Nat) : Bool := 1 ≤ workingDaysBeforeDue && workingDaysBeforeDue ≤ 15

/-- Source: Portaria 263/2014 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Non-payment within 30 working days of the due date
is arrears. -/
def inArrears (workingDaysSinceDue : Nat) (paid : Bool) : Bool := !paid && 30 < workingDaysSinceDue

/-- Source: Portaria 263/2014 [anexo] art. 9 n.º 7, n.º 8 (vigor 1900-01-01). When the instalment is not fully paid 60
days after the due date, the beneficiary is notified (CPA art. 152) and recovery under art. 8 n.º 2 is set in motion.
`days` is the count used for "60 dias" (calendar, or working days under the CPA reading). -/
def art9RecoveryTriggered (days : Nat) (fullyPaid : Bool) : Bool := 60 < days && !fullyPaid

theorem art9_recovery_before_default_calendar :
    art9RecoveryTriggered 61 false = true ∧ planBreached 43 false false = false := by decide

theorem art9_eq_art8_working_days (w : Nat) (p : Bool) :
    art9RecoveryTriggered w p = planBreached w p false := by
  simp [art9RecoveryTriggered, planBreached]

end Law.Acts.Varios.P1933
