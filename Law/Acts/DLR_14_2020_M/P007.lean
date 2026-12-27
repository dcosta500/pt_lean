import Law.Common
import Law.Prazos.Suspensos

/-!
# DLR 14/2020/M (Madeira adaptation of the RJTVDE, Lei 45/2018), batch 007

## Articles formalized
DLR 14/2020/M arts. 3 (tax and declarative duties of platforms, suspension/revocation), 4 (regional regulation and
supervision contribution: rate band, self-assessment deadlines, 40/30/30 allocation), 5 (80/20 split of coimas),
6 (TVDE operators: averbamento / licensing, tacit approval, instructive elements, licence term), 7 (regional TVDE
driver certificate), 10 (platform operators: averbamento / licensing, representative, public information), 11 (fleet
contingent), 14 (three-year evaluation), 15 (transitional deadlines).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). The contribution is kept exact (`Law.scaled`, units of
  10⁻⁵ cent); the statute does not say how to round. The rate actually applied is fixed by despacho: a parameter
  constrained to the art. 4 n.º 2 band.
* Allocation rounding (art. 4 n.º 8, art. 5 n.º 2) is not stated: the named shares are floored and the remainder goes
  to the Região, so the parts always add up to the amount (`art4_alloc_sum`, `art5_split_sum`).
* Decision periods in arts. 6 and 10 are in working days ("dias úteis"); the number of working days
  until the decision is an input. A decision issued after the period is too late: the request is
  already tacitly approved, even when a requirement is missing (`art6_tacit_despite_unmet`). This is
  the ordinary effect of tacit approval, not a finding.
* Art. 3 n.º 3: suspension is a power ("constitui fundamento"), a `Bool` input; revocation only
  after the 60-day notice ran out and the prior hearing took place. The text does not say that
  delivering the missing documents lifts the suspension; modelled as "suspended" (not revoked).
  The 60 days are days of an administrative procedure (CPA art. 87), so working days:
  `deliveredOnDay` and `daysElapsed` of `art3_status` count working days. The other reading,
  calendar days, rests on arts. 6 and 10 writing "dias úteis" where art. 3 n.º 3 writes only
  "no prazo de 60 dias".
* Dates: publication 2020-10-02 (DB header); entry into force the next day, 2020-10-03 (art. 16,
  read from the DB). Day periods of art. 15 are counted as calendar days from the start date.
* The ends of arts. 3 n.º 2 b), 4 n.os 3 and 4 and 15 pass from a Sunday or holiday to the next
  working day (`passaFim`, Código Civil art. 279 e)). The entry into force and the licence terms do
  not pass. Other reading for art. 15 n.os 3 to 5, deadlines of the Administration: working days of
  the Código do Procedimento Administrativo, art. 87; not encoded.
* The calendar (`Law.Prazos.calendario`) has the national holidays. The regional holidays of
  Madeira and the municipal ones are not in it.
* Art. 4 vs RJTVDE: Lei 45/2018 art. 15 n.º 3 (read from the DB, vigor 2026-09-01) caps the intermediation fee at
  25 % of the trip value, so the regional contribution is at most 0,5 % of the trip value (`art4_contribution_le_half_pct_trip`).
  Lei 45/2018 art. 30 n.º 2 (same version) sets the national contribution at a single 5 %; the regional maximum 2 %
  is below it (`art4_regional_max_below_national`). Whether a platform in Madeira also owes the national
  contribution on its regional operations is not settled by these texts; not modelled.

## Notes (not findings)
* Art. 7 n.º 1 says platforms "averbada ou licenciada na Região, nos termos do artigo 4.º"; licensing of platforms is
  in art. 10 (art. 4 is the contribution, which does mention platforms "averbados ou licenciados"). Read as art. 10.
* Art. 10 n.º 4 c) asks for "Sede, com estabelecimento efetivo e estável na Região" while n.º 5 (and art. 3 n.º 2
  iv), v)) contemplate platforms without seat in the Region. Read as an information element (indicate the seat and
  the regional establishment), not as a requirement; under the strict reading the n.º 5 representative rule could
  never apply (`art10_strict_reading_n5_dead`).
* Art. 6 n.º 3 names only refusal of the "averbamento"; for the licence route of n.º 2 refusal on the same ground is
  assumed.
* Art. 7 n.º 7 (apprehension) covers only alíneas a) to c) of n.º 2: losing the contract (d) does not lead to
  apprehension (`art7_contract_loss_no_apprehension`); this mirrors Lei 45/2018 art. 10 n.º 13.
* Art. 15 n.º 4: the despacho fixing the contribution rate is due within 60 days of publication, so between entry into
  force and that despacho the art. 4 contribution has no rate.

## Findings
* Art. 7 n.º 6 (depends on the reading): an exclusively regional driver certificate (route of
  alíneas a) to d) of n.º 2, without an IMT certificate) is «renovável por iguais períodos», but the
  renewal depends on the «comprovação da manutenção de certificado válido emitido pelo IMT, I. P.».
  If that condition applies to every renewal, a driver certified on the regional-only route can
  never renew without first obtaining the IMT certificate that the route did not ask for
  (`art7_regional_only_never_renewable`). In favour of this reading, the regional-only certificates
  are the ones that are renewed; IMT-linked certificates simply follow the IMT validity. If the
  condition applies only to whoever already had an IMT certificate, because «manutenção» presupposes
  one, the regional-only certificate is renewed without it and the defect disappears.
  `art7_renewable` encodes the first reading; no definition encodes the second.

## Left out
Art. 2 (organisational, triaged). Art. 4 n.os 5 to 7 and 9 (audit, correction, coercive collection, monthly transfer),
art. 5 n.os 1 and 3, art. 6 n.º 8 / art. 10 n.os 10 to 12 (continuing duties without a decidable condition), art. 7
n.os 3 to 5 (course contents fixed by despacho), art. 11 n.º 2, art. 14 n.os 2 and 3 (report procedure).
-/

namespace Law.Acts.DLR_14_2020_M.P007

open Law
open Law.Prazos (passaFim)

/-! ## Dates -/

/-- Last day of the month following the month of `t`. -/
def endOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 31⟩ else ⟨t.y, t.m + 1, Date.daysInMonth t.y (t.m + 1)⟩

/-- Publication date of the act (DB header: DR n.º 193/2020, Série I, 2020-10-02). -/
def publication : Date := ⟨2020, 10, 2⟩

/-- Entry into force: day after publication (DLR 14/2020/M art. 16, read from the DB). -/
def entryIntoForce : Date := Date.addDays publication 1

/-! ## Art. 3 — tax and declarative duties -/

inductive IncomeForm | modelo3 | modelo22
  deriving DecidableEq, Repr

inductive Art3Doc
  | modelo3 | modelo22AnexoC | modelo10DMR | iesAnexosQR | ivaAnexoR | alteracaoAtividade
  deriving DecidableEq, Repr

/-- Source: DLR 14/2020/M [corpo] art. 3 n.º 2 b) (vigor 1900-01-01). Documents a licensed platform sends to DRETT; iv) and v) only without seat in the Region. -/
def art3_requiredDocs (form : IncomeForm) (seatInRegion : Bool) : List Art3Doc :=
  [match form with | .modelo3 => .modelo3 | .modelo22 => .modelo22AnexoC,
   .modelo10DMR, .iesAnexosQR] ++
  (if seatInRegion then [] else [.ivaAnexoR, .alteracaoAtividade])

/-- Source: DLR 14/2020/M [corpo] art. 3 n.º 2 b) (vigor 1900-01-01).
Last day to send the proof: the end of the month after the one in which the legal filing period
ends, passed from a Sunday or holiday. -/
def art3ProofDeadline (legalFilingDeadline : Date) : Date :=
  passaFim (endOfNextMonth legalFilingDeadline)

/-- Source: DLR 14/2020/M [corpo] art. 3 n.º 3 (vigor 1900-01-01). Working days
given to the defaulting operator to deliver the missing elements. -/
def art3_cureDays : Nat := 60

inductive LicenceStatus | active | suspended | revoked
  deriving DecidableEq, Repr

/-- Source: DLR 14/2020/M [corpo] art. 3 n.º 3 (vigor 1900-01-01). Effect of breach of n.º 2:
optional suspension, notice of 60 days, revocation only after expiry and prior hearing.
`deliveredOnDay` and `daysElapsed` count working days after notification. -/
def art3_status (breach drettSuspends : Bool) (deliveredOnDay : Option Nat) (daysElapsed : Nat)
    (priorHearingHeld : Bool) : LicenceStatus :=
  if !breach || !drettSuspends then .active
  else match deliveredOnDay with
    | some d => if d ≤ art3_cureDays then .suspended
                else if priorHearingHeld then .revoked else .suspended
    | none => if daysElapsed > art3_cureDays && priorHearingHeld then .revoked else .suspended

/-- Source: DLR 14/2020/M [corpo] art. 3 n.º 4 (vigor 1900-01-01). Communication to AT-RAM when the anexo C turnover split differs from the art. 4 values. -/
def art3_communicateATRAM (anexoCRegional art4Regional : Cents) : Bool := anexoCRegional != art4Regional

theorem art3_no_revocation_within_cure (b : Bool) (d : Option Nat) (e : Nat) (h : Bool)
    (he : e ≤ art3_cureDays) (hd : ∀ k, d = some k → k ≤ art3_cureDays) :
    art3_status true b d e h ≠ .revoked := by
  unfold art3_status
  cases b with
  | false => simp
  | true =>
    cases d with
    | none =>
      have : ¬ (e > art3_cureDays) := by omega
      simp [this]
    | some k => have := hd k rfl; simp [this]

/-! ## Art. 4 — regional regulation and supervision contribution -/

/-- Source: DLR 14/2020/M [corpo] art. 4 n.º 2 (vigor 1900-01-01). Minimum rate: 0,1 % of the intermediation fees. -/
def art4_rateMin : Rate := 100
/-- Source: DLR 14/2020/M [corpo] art. 4 n.º 2 (vigor 1900-01-01). Maximum rate: 2 % of the intermediation fees. -/
def art4_rateMax : Rate := 2000

/-- Source: DLR 14/2020/M [corpo] art. 4 n.º 2 (vigor 1900-01-01). A rate fixed by despacho is lawful only inside [0,1 %, 2 %]. -/
def art4_rateValid (r : Rate) : Prop := art4_rateMin ≤ r ∧ r ≤ art4_rateMax

/-- Source: DLR 14/2020/M [corpo] art. 4 n.os 2, 3 (vigor 1900-01-01). Monthly self-assessed contribution: rate × sum of intermediation fees charged in the Region in the previous month (exact, 10⁻⁵ cent). -/
def art4_contribution (feesPrevMonth : List Cents) (r : Rate) : Int :=
  scaled feesPrevMonth.sum r

/-- Source: DLR 14/2020/M [corpo] art. 4 n.os 3, 4 (vigor 1900-01-01).
Last day for the payment and the activity report of month (y, m): the last day of the following
month, passed from a Sunday or holiday. -/
def art4DueDate (y m : Nat) : Date := passaFim (endOfNextMonth ⟨y, m, 1⟩)

/-- For September 2021 the month ends on Sunday, 31 October, and 1 November is a holiday. -/
example : art4DueDate 2021 9 = ⟨2021, 11, 2⟩ := by
  decide +kernel

/-- Source: DLR 14/2020/M [corpo] art. 4 n.º 8 a) (vigor 1900-01-01). 40 % to the Fundo Regional de Apoio ao Transporte Público de Passageiros (floored). -/
def art4_fundShare (a : Cents) : Cents := a * 40 / 100
/-- Source: DLR 14/2020/M [corpo] art. 4 n.º 8 b) (vigor 1900-01-01). 30 % to the AMT (floored). -/
def art4_amtShare (a : Cents) : Cents := a * 30 / 100
/-- Source: DLR 14/2020/M [corpo] art. 4 n.º 8 c) (vigor 1900-01-01). 30 % to the Região (here: the remainder). -/
def art4_regionShare (a : Cents) : Cents := a - art4_fundShare a - art4_amtShare a

theorem art4_alloc_sum (a : Cents) : art4_fundShare a + art4_amtShare a + art4_regionShare a = a := by
  unfold art4_regionShare; unfold Cents at *; omega

theorem art4_alloc_exact (a : Cents) (h : a % 10 = 0) :
    10 * art4_fundShare a = 4 * a ∧ 10 * art4_amtShare a = 3 * a ∧ 10 * art4_regionShare a = 3 * a := by
  unfold art4_regionShare art4_fundShare art4_amtShare; unfold Cents at *; omega

/-- Source: Lei 45/2018 [corpo] art. 15 n.º 3 (vigor 2026-09-01). The intermediation fee may not exceed 25 % of the trip value (without VAT). -/
def rjtvde_feeOk (fee tripValue : Cents) : Prop := 0 ≤ fee ∧ 100 * fee ≤ 25 * tripValue

/-- Source: Lei 45/2018 [corpo] art. 30 n.º 2 (vigor 2026-09-01). National contribution: single 5 % of intermediation fees. -/
def rjtvde_nationalRate : Rate := 5000

theorem art4_regional_max_below_national :
    art4_rateMax < rjtvde_nationalRate ∧ 20 * art4_rateMin = art4_rateMax := by decide

/-- Regional contribution on a trip is at most 0,5 % (500 milli-percent) of the trip value. -/
theorem art4_contribution_le_half_pct_trip (fee trip : Cents) (r : Rate)
    (hf : rjtvde_feeOk fee trip) (hr : art4_rateValid r) :
    art4_contribution [fee] r ≤ scaled trip 500 := by
  unfold rjtvde_feeOk at hf; unfold art4_rateValid art4_rateMin art4_rateMax at hr
  unfold art4_contribution scaled
  simp only [List.sum_cons, List.sum_nil, Int.add_zero]
  unfold Cents Rate at *
  have h1 : fee * r ≤ fee * 2000 := Int.mul_le_mul_of_nonneg_left hr.2 hf.1
  have : (fee * 2000 : Int) ≤ trip * 500 := by omega
  omega

/-! ## Art. 5 — product of coimas -/

/-- Source: DLR 14/2020/M [corpo] art. 5 n.º 2 b) (vigor 1900-01-01). 20 % to the inspecting entity (floored). -/
def art5_inspectorShare (a : Cents) : Cents := a * 20 / 100
/-- Source: DLR 14/2020/M [corpo] art. 5 n.º 2 a) (vigor 1900-01-01). 80 % to the Região (here: the remainder). -/
def art5_regionShare (a : Cents) : Cents := a - art5_inspectorShare a

theorem art5_split_sum (a : Cents) : art5_regionShare a + art5_inspectorShare a = a := by
  unfold art5_regionShare; unfold Cents at *; omega

theorem art5_split_exact (a : Cents) (h : a % 5 = 0) :
    5 * art5_regionShare a = 4 * a ∧ 5 * art5_inspectorShare a = a := by
  unfold art5_regionShare art5_inspectorShare; unfold Cents at *; omega

/-! ## Arts. 6 and 10 — access to the activity (operators and platforms) -/

inductive AccessRoute
  | averbamento   -- already licensed by IMT: prior communication (n.º 1)
  | licenciamento -- not licensed by IMT: DRETT licence (n.º 2)
  deriving DecidableEq, Repr

/-- Source: DLR 14/2020/M [corpo] art. 6 n.os 1, 2 (vigor 1900-01-01). Decision period in working days for TVDE operators: 20 (averbamento), 30 (licensing). -/
def art6_period : AccessRoute → Nat
  | .averbamento => 20
  | .licenciamento => 30

/-- Source: DLR 14/2020/M [corpo] art. 10 n.os 1, 2 (vigor 1900-01-01). Same decision periods for platform operators: 20 and 30 working days. -/
def art10_period : AccessRoute → Nat := art6_period

inductive AccessOutcome | granted | refused | tacitlyGranted
  deriving DecidableEq, Repr

/-- Source: DLR 14/2020/M [corpo] art. 6 n.os 1 to 3 (vigor 1900-01-01). Explicit decision in time (refusal iff a requirement fails), otherwise tacit approval. `decidedOnDay` in working days. -/
def art6_outcome (route : AccessRoute) (requirementsMet : Bool) (decidedOnDay : Option Nat) : AccessOutcome :=
  match decidedOnDay with
  | some d => if d ≤ art6_period route then (if requirementsMet then .granted else .refused) else .tacitlyGranted
  | none => .tacitlyGranted

/-- Source: DLR 14/2020/M [corpo] art. 10 n.os 1 to 3 (vigor 1900-01-01). Platform operators: same outcome rule. -/
def art10_outcome (route : AccessRoute) (requirementsMet : Bool) (decidedOnDay : Option Nat) : AccessOutcome :=
  match decidedOnDay with
  | some d => if d ≤ art10_period route then (if requirementsMet then .granted else .refused) else .tacitlyGranted
  | none => .tacitlyGranted

theorem art6_tacit_despite_unmet (route : AccessRoute) :
    art6_outcome route false (some (art6_period route + 1)) = .tacitlyGranted := by
  cases route <;> decide

theorem art6_refusal_only_in_time (route : AccessRoute) (met : Bool) (d : Option Nat) :
    art6_outcome route met d = .refused → met = false ∧ ∃ k, d = some k ∧ k ≤ art6_period route := by
  unfold art6_outcome
  cases d with
  | none => simp
  | some k => by_cases h : k ≤ art6_period route <;> cases met <;> simp [h]

theorem art10_eq_art6 : art10_outcome = art6_outcome := rfl

inductive Element | denominacao | nif | sede | marcas | email | titularesRegistoCriminal | pactoSocial | registos
  deriving DecidableEq, Repr

/-- Source: DLR 14/2020/M [corpo] art. 6 n.º 4 (vigor 1900-01-01). Instructive elements a) to h) (identical in art. 10 n.º 4). -/
def art6_elements : List Element :=
  [.denominacao, .nif, .sede, .marcas, .email, .titularesRegistoCriminal, .pactoSocial, .registos]

/-- Source: DLR 14/2020/M [corpo] art. 6 n.º 5 (vigor 1900-01-01). An element must be submitted unless held by a public authority and the applicant consents to DRETT obtaining it (same in art. 10 n.º 6). -/
def art6_mustSubmit (heldByAuthority consents : Bool) : Bool := !(heldByAuthority && consents)

/-- Source: DLR 14/2020/M [corpo] art. 10 n.º 5 (vigor 1900-01-01). A platform operator without seat in the Region must also name a regional representative. -/
def art10_needsRepresentative (seatInRegion : Bool) : Bool := !seatInRegion

/-- Source: DLR 14/2020/M [corpo] art. 10 n.º 8 (vigor 1900-01-01). Elements published on the platform: all except the managers (f) and the pacto social (g). -/
def art10_publicOnPlatform (e : Element) : Bool :=
  e != .titularesRegistoCriminal && e != .pactoSocial

/-- Source: DLR 14/2020/M [corpo] art. 10 n.º 9 (vigor 1900-01-01). Elements in DRETT's public register: alíneas a) to d). -/
def art10_inRegister (e : Element) : Bool :=
  e == .denominacao || e == .nif || e == .sede || e == .marcas

theorem art10_register_subset_public : ∀ e, art10_inRegister e = true → art10_publicOnPlatform e = true := by
  intro e; cases e <;> decide

/-- Strict reading of art. 10 n.º 4 c) (seat in the Region required) leaves the n.º 5 rule without a case. -/
theorem art10_strict_reading_n5_dead (seat : Bool) (hStrict : seat = true) :
    art10_needsRepresentative seat = false := by subst hStrict; rfl

/-- Source: DLR 14/2020/M [corpo] art. 6 n.º 7 (vigor 1900-01-01). Maximum initial term of a DRETT operator licence: 10 years. -/
def art6_maxInitialYears : Nat := 10
/-- Source: DLR 14/2020/M [corpo] art. 6 n.º 7 (vigor 1900-01-01). Each renewal adds 5 years, if access requirements remain met. -/
def art6_renewalYears : Nat := 5

/-- Source: DLR 14/2020/M [corpo] art. 6 n.º 7 (vigor 1900-01-01). Validity: averbamento follows the IMT licence; DRETT licence runs its term (≤ 10 y) plus 5 y per renewal. -/
def art6_valid (route : AccessRoute) (imtLicenceValid : Bool) (initialYears renewals yearsSinceIssue : Nat) : Bool :=
  match route with
  | .averbamento => imtLicenceValid
  | .licenciamento => yearsSinceIssue < min initialYears art6_maxInitialYears + art6_renewalYears * renewals

theorem art6_licence_without_renewal_le10 (i n : Nat) (imt : Bool) :
    art6_valid .licenciamento imt i 0 n = true → n < 10 := by
  simp [art6_valid, art6_maxInitialYears]; omega

/-! ## Art. 7 — regional TVDE driver certificate -/

structure Driver where
  imtCert : Bool          -- valid IMT TVDE driver certificate
  regionalCourse : Bool   -- regional road-training course certificate
  taxiCertRAM : Bool      -- regional taxi-driver certificate (Lei 6/2013), n.º 8
  licenceBYears : Nat     -- years holding category B licence
  group2 : Bool           -- group 2 endorsement
  idoneo : Bool           -- art. 8 (judgment input)
  contract : Bool         -- written contract with a regional TVDE operator
  deriving DecidableEq, Repr

/-- Source: DLR 14/2020/M [corpo] art. 7 n.º 8 (vigor 1900-01-01). Regional course requirement, waived for holders of a regional taxi-driver certificate. -/
def art7_courseOk (d : Driver) : Bool := d.regionalCourse || d.taxiCertRAM

/-- Source: DLR 14/2020/M [corpo] art. 7 n.º 2 (vigor 1900-01-01). Eligibility for the regional certificate: IMT certificate + course, or a) to d) cumulatively. -/
def art7_eligible (d : Driver) : Bool :=
  (d.imtCert && art7_courseOk d) ||
  (decide (d.licenceBYears > 3) && d.group2 && art7_courseOk d && d.idoneo && d.contract)

/-- Source: DLR 14/2020/M [corpo] art. 7 n.os 1, 9, 10 (vigor 1900-01-01). May drive TVDE in the Region: on an authorised platform, holding the regional certificate or a DRETT guia. -/
def art7_mayDrive (platformAuthorised regionalCert guia : Bool) : Bool :=
  platformAuthorised && (regionalCert || guia)

inductive CertKind | imtLinked | regionalOnly
  deriving DecidableEq, Repr

/-- Source: DLR 14/2020/M [corpo] art. 7 n.º 6 (vigor 1900-01-01). Validity: IMT-linked follows the IMT certificate; regional-only lasts 5 years from issue. -/
def art7_valid (k : CertKind) (imtValid : Bool) (yearsSinceIssue : Nat) : Bool :=
  match k with
  | .imtLinked => imtValid
  | .regionalOnly => decide (yearsSinceIssue < 5)

/-- Source: DLR 14/2020/M [corpo] art. 7 n.º 6 (vigor 1900-01-01). Renewal requires a valid IMT
certificate, idoneidade and the update course. Reads the IMT condition as applying to every renewal.
-/
def art7_renewable (imtValid idoneo updateCourse : Bool) : Bool := imtValid && idoneo && updateCourse

/-- Finding (depends on the reading): if the IMT condition of art. 7 n.º 6 applies to every renewal,
a driver certified only on the regional route (no IMT certificate) is eligible but can never renew.
If it applies only to whoever already had an IMT certificate, there is no such defect. -/
theorem art7_regional_only_never_renewable :
    (∀ i u, art7_renewable false i u = false) ∧
    ∃ d : Driver, d.imtCert = false ∧ art7_eligible d = true ∧ art7_renewable d.imtCert d.idoneo true = false := by
  refine ⟨by decide, ⟨⟨false, true, false, 4, true, true, true⟩, rfl, by decide, by decide⟩⟩

structure Art7Reqs where
  licenceOk : Bool  -- a)
  courseOk : Bool   -- b)
  idoneo : Bool     -- c)
  contract : Bool   -- d)

/-- Source: DLR 14/2020/M [corpo] art. 7 n.º 7 (vigor 1900-01-01). Apprehension on supervening loss of a), b) or c) of n.º 2. -/
def art7_apprehend (before now : Art7Reqs) : Bool :=
  (before.licenceOk && !now.licenceOk) || (before.courseOk && !now.courseOk) || (before.idoneo && !now.idoneo)

theorem art7_contract_loss_no_apprehension (a b c : Bool) :
    art7_apprehend ⟨a, b, c, true⟩ ⟨a, b, c, false⟩ = false := by
  cases a <;> cases b <;> cases c <;> rfl

/-! ## Art. 11 — contingent -/

/-- Source: DLR 14/2020/M [corpo] art. 11 n.º 1 (vigor 1900-01-01). Regional cap on TVDE vehicles under DRETT averbamentos/licences. -/
def art11_totalCap : Nat := 40
/-- Source: DLR 14/2020/M [corpo] art. 11 n.º 1 (vigor 1900-01-01). Maximum vehicles per operator. -/
def art11_perOperatorCap : Nat := 3

/-- Source: DLR 14/2020/M [corpo] art. 11 n.º 1 (vigor 1900-01-01). A distribution of vehicles per operator is admissible iff each ≤ 3 and total ≤ 40. -/
def art11_admissible (fleet : List Nat) : Bool :=
  fleet.all (· ≤ art11_perOperatorCap) && decide (fleet.sum ≤ art11_totalCap)

theorem sum_le_three_mul_length : ∀ l : List Nat, l.all (· ≤ 3) = true → l.sum ≤ 3 * l.length
  | [], _ => by simp
  | x :: xs, h => by
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have := sum_le_three_mul_length xs h.2
    simp only [List.sum_cons, List.length_cons]; omega

/-- Filling the whole contingent needs at least 14 operators. -/
theorem art11_full_needs_14 (fleet : List Nat) (h : art11_admissible fleet = true) (hf : fleet.sum = 40) :
    14 ≤ fleet.length := by
  simp only [art11_admissible, Bool.and_eq_true, art11_perOperatorCap] at h
  have := sum_le_three_mul_length fleet h.1
  omega

/-! ## Arts. 14 and 15 — evaluation and transition -/

/-- Source: DLR 14/2020/M [corpo] art. 14 n.º 1 (vigor 1900-01-01). Evaluation by DRETT once three years have passed since entry into force. -/
def art14_evaluationDate : Date := ⟨entryIntoForce.y + 3, entryIntoForce.m, entryIntoForce.d⟩

/-- Source: DLR 14/2020/M [corpo] art. 15 n.º 1 (vigor 1900-01-01).
Activities already running must conform within 180 days of entry into force. -/
def art15ConformDeadline : Date := passaFim (Date.addDays entryIntoForce 180)

/-- Source: DLR 14/2020/M [corpo] art. 15 n.º 2 (vigor 1900-01-01).
DRETT may extend by up to 180 more days, by reasoned decision on justifying facts. -/
def art15Deadline (justified : Bool) (extensionDays : Nat) : Date :=
  if justified then passaFim (Date.addDays entryIntoForce (180 + min extensionDays 180))
  else art15ConformDeadline

/-- Source: DLR 14/2020/M [corpo] art. 15 n.os 3, 4 (vigor 1900-01-01).
Forms, vehicle specifications and the despachos (contribution rate, fees, certificate model,
course, contingents): 60 days from publication. -/
def art15DespachoDeadline : Date := passaFim (Date.addDays publication 60)

/-- Source: DLR 14/2020/M [corpo] art. 15 n.º 5 (vigor 1900-01-01).
Regulation of the regional passenger-transport fund: 90 days from publication. -/
def art15FundDeadline : Date := passaFim (Date.addDays publication 90)

theorem art15_dates :
    entryIntoForce = ⟨2020, 10, 3⟩ ∧ art15ConformDeadline = ⟨2021, 4, 1⟩ ∧
    art15Deadline true 1000 = ⟨2021, 9, 28⟩ ∧ art15DespachoDeadline = ⟨2020, 12, 2⟩ ∧
    art15FundDeadline = ⟨2020, 12, 31⟩ ∧ art14_evaluationDate = ⟨2023, 10, 3⟩ := by
  decide +kernel

/-- An extension of 3 days would end on Easter Sunday, 4 April 2021. -/
example : art15Deadline true 3 = ⟨2021, 4, 5⟩ := by
  decide +kernel

/-- The longest transitional deadline ends before the three-year evaluation. -/
theorem art15_before_evaluation (j : Bool) (e : Nat) :
    art15Deadline j e < art14_evaluationDate := by
  have h : ∀ k : Fin 181,
      passaFim (Date.addDays entryIntoForce (180 + k.val)) < art14_evaluationDate := by
    decide +kernel
  unfold art15Deadline
  cases j
  · exact h ⟨0, by omega⟩
  · exact h ⟨min e 180, by omega⟩

end Law.Acts.DLR_14_2020_M.P007
