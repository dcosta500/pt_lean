import Law.Common
import Law.Prazos.Counting

/-!
# Lei 75/2013 (regime jurídico das autarquias locais, anexo I), batch 021

## Articles formalized
* [anexo] 97: pay of the secretariado executivo intermunicipal: first secretary 45 % of the President of the
  Republic's base pay (always paid, n.º 4); intermunicipal secretaries at the base pay of a full-time vereador of a
  municipality with 10 000 < electors < 40 000, paid only if the conselho intermunicipal so decides unanimously
  (n.º 5, at most two secretaries); representation allowances of 30 % / 20 % (n.º 3); exclusivity of paid members
  (n.º 6); bar on any office in organs of sovereignty or local authorities (n.º 7); service time counted as served
  for the employer (n.º 10); cost borne by the CIM budget (n.º 11).
* [anexo] 100: taking office before the conselho metropolitano / assembleia intermunicipal within at most five days
  after the elections of arts. 74 / 94.
* [anexo] 102: the facts that dismiss the comissão executiva metropolitana / secretariado executivo intermunicipal
  (a) censure by a majority of the municipal assemblies; b) the deliberations of arts. 71 n.º 2, 90 n.º 3, 84 f)).
* [anexo] 126: State delegation contracts: duration = Government mandate (save justified exceptions), renewal on the
  Government taking office, six-month denúncia window after the Government takes office or the autarchic organ is
  installed, no denúncia by deliberative organs.
* [anexo] 127: electronic communication with copy within 30 days of the conclusion, amendment or cessation.
* [anexo] 129: municipal delegation contracts: duration = mandate of the municipal deliberative organ, renewal on its
  installation, six-month denúncia window after that installation.

## Modelling choices and readings
* Money in cents; the President's base pay and the vereador base pay (fixed in other acts) are parameters.
  Amounts are kept exact in units of 10⁻⁵ cent (`Law.scaled`); `rep_exact_*` prove that the representation
  allowances need no rounding.
* General rule, [anexo] art. 137: «Salvo disposição em contrário, os prazos previstos na presente
  lei são contínuos.» So Saturdays, Sundays and holidays count, which departs from DL 4/2015 [anexo]
  (CPA) art. 87 c). The rest of the CPA applies to local authorities (art. 2 n.ºs 1 and 4 b)): the
  day of the event is not counted (87 b)), and an end on a day on which the service is closed moves
  to the next working day (87 f)).
* The 30 days of 127 and the six months of 126 and 129 are periods for acts sent to a public service
  or to a public contracting party: their end moves. For the contracts, art. 120 n.º 2 makes the CCP
  and the CPA subsidiary, and DL 18/2008 [anexo] art. 471 n.º 1 b) and d) has the same two rules.
  "Seis meses" uses `Law.Prazos.addMonths` (same day of the month, clamped to the month's end).
* The five days of 100 are running days whose end is not moved: taking office happens in a meeting
  of the organ, which is not a service and may meet on any day.
* The terms of the contracts (126 n.º 1, 129 n.º 1) are durations.
* Art. 102 n.º 1 says the facts determine the dismissal "da comissão executiva metropolitana e do secretariado
  executivo intermunicipal": read distributively, each fact dismissing the executive body of its own entity.
  Art. 102 a) counts assemblies only ("maioria das assembleias municipais"), strictly more than half.
* Art. 102 b)'s cross-references were checked against the DB: art. 71 n.º 2 (conselho metropolitano deliberates the
  dismissal of the comissão executiva), art. 90 n.º 3 (conselho intermunicipal deliberates the dismissal of the
  secretariado), art. 84 f) (assembleia intermunicipal approves censure motions to the secretariado). All correct.
* Art. 74 n.º 7 (election of the comissão executiva metropolitana) is restated locally to compare it with art. 102 a).

## Findings
None.

## Notes (not findings)
* `elect_dismiss_gap`: with an even number of municipalities, a list voted by exactly half of the assemblies (and a
  majority of the weighted electors) is elected under art. 74 n.º 7, while censure by exactly half of the assemblies
  does not dismiss it under art. 102 a). Different thresholds for election and censure: a design choice.
* Art. 97 n.º 5 requires unanimity for the decision of art. 90 n.º 1 o), which does not mention it: special rule,
  no conflict.
* Art. 129 has no counterpart of art. 126 n.º 4 (no denúncia by deliberative organs): an asymmetry only.

## Left out
N.º 8-9 of art. 97 (protection from prejudice, no decidable condition), n.º 12 (reference to arts.
78-79 of the Estatuto da Aposentação), art. 127 n.º 2-3 (register and consultation, organisational).
-/

namespace Law.Acts.Lei_75_2013.P021

open Law
open Law.Prazos (Cal addMonths pt roll)

/-! ## Art. 97 — pay and status of the secretariado executivo intermunicipal -/

inductive Role where
  | firstSecretary
  | intermunicipalSecretary
  deriving DecidableEq, Repr

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 1 (vigor 1900-01-01). First secretary's base pay: 45 % of the
President of the Republic's base pay `pr` (cents), in units of 10⁻⁵ cent. -/
def firstSecretaryBase (pr : Cents) : Int := scaled pr 45000

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 2 (vigor 1900-01-01). Intermunicipal secretary's base pay: equal to the
base pay `ver` of a full-time exclusive vereador of a municipality with more than 10 000 and fewer than 40 000
electors (10⁻⁵ cent). -/
def secretaryBase (ver : Cents) : Int := scaled ver 100000

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 2 (vigor 1900-01-01). The municipality class whose vereador pay is the
reference: strictly between 10 000 and 40 000 electors. -/
def referenceMunicipality (electors : Nat) : Bool := 10000 < electors && electors < 40000

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 3 (vigor 1900-01-01). Representation allowance rate: 30 % for the first
secretary, 20 % for the intermunicipal secretaries (milli-percent). -/
def repRate : Role → Rate
  | .firstSecretary => 30000
  | .intermunicipalSecretary => 20000

/-- Base pay of a role (10⁻⁵ cent). -/
def basePay (pr ver : Cents) : Role → Int
  | .firstSecretary => firstSecretaryBase pr
  | .intermunicipalSecretary => secretaryBase ver

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 3 (vigor 1900-01-01). Representation allowance: the role's rate applied
to its base pay (10⁻⁵ cent). -/
def representation (pr ver : Cents) (r : Role) : Int := basePay pr ver r * repRate r / 100000

/-- The conselho intermunicipal decision of art. 97 n.º 5. -/
structure CouncilDecision where
  unanimous : Bool
  secretaries : Nat
  paid : Bool
  deriving Repr

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 5 (vigor 1900-01-01). The decision on the existence, number and pay of
intermunicipal secretaries is valid only if unanimous and for at most two secretaries. -/
def CouncilDecision.valid (d : CouncilDecision) : Bool := d.unanimous && d.secretaries ≤ 2

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 4 (vigor 1900-01-01). The first secretary is always paid; intermunicipal
secretaries are paid only under a valid decision to pay them (n.º 5). -/
def isPaid (d : CouncilDecision) : Role → Bool
  | .firstSecretary => true
  | .intermunicipalSecretary => d.valid && d.paid

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 3 (vigor 1900-01-01). Monthly amount due to a member (base pay plus
representation allowance), zero if the member is unpaid (10⁻⁵ cent). -/
def monthlyDue (pr ver : Cents) (d : CouncilDecision) (r : Role) : Int :=
  if isPaid d r then basePay pr ver r + representation pr ver r else 0

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 11 (vigor 1900-01-01). Total monthly cost of the secretariado, borne by
the budget of the comunidade intermunicipal: the first secretary plus the decided number of secretaries. -/
def cimMonthlyCost (pr ver : Cents) (d : CouncilDecision) : Int :=
  monthlyDue pr ver d .firstSecretary + (d.secretaries : Int) * monthlyDue pr ver d .intermunicipalSecretary

inductive OtherOffice where
  | sovereignOrgan
  | localAuthorityOrgan
  | otherActivity
  deriving DecidableEq, Repr

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 7 (vigor 1900-01-01). Whether a member may hold another office: never in
organs of sovereignty or local authorities; other activities are closed to paid members by the exclusivity regime
of n.º 6, except what that regime (defined elsewhere) permits (`permittedUnderExclusivity`). -/
def mayHold (paid permittedUnderExclusivity : Bool) : OtherOffice → Bool
  | .sovereignOrgan => false
  | .localAuthorityOrgan => false
  | .otherActivity => !paid || permittedUnderExclusivity

/-- Source: Lei 75/2013 [anexo] art. 97 n.º 10 (vigor 1900-01-01). Service time counted for the employer: the time
served in the secretariado is added to the time served for the employing entity. -/
def countedServiceDays (employerDays secretariadoDays : Nat) : Nat := employerDays + secretariadoDays

/-- The representation allowances are exact: no rounding is involved for either role. -/
theorem rep_exact (pr ver : Cents) (r : Role) :
    representation pr ver r * 100000 = basePay pr ver r * repRate r := by
  cases r <;> simp only [representation, basePay, repRate, firstSecretaryBase, secretaryBase, scaled] <;> omega

/-- First secretary's total = 58,5 % of the President's base pay (45 % × 1,30). -/
theorem firstSecretary_total (pr ver : Cents) (d : CouncilDecision) :
    monthlyDue pr ver d .firstSecretary = scaled pr 58500 := by
  simp only [monthlyDue, isPaid, if_true, basePay, representation, repRate, firstSecretaryBase, scaled]
  omega

/-- Without unanimity, no intermunicipal secretary is paid, whatever was voted. -/
theorem no_unanimity_unpaid (pr ver : Cents) (d : CouncilDecision) (h : d.unanimous = false) :
    monthlyDue pr ver d .intermunicipalSecretary = 0 := by
  simp [monthlyDue, isPaid, CouncilDecision.valid, h]

/-- Upper bound on the CIM's monthly cost under a valid decision: 58,5 % of the President's pay plus two
secretaries at 120 % of the reference vereador pay. -/
theorem cimCost_le (pr ver : Cents) (hv : 0 ≤ ver) (d : CouncilDecision) (h : d.valid = true) :
    cimMonthlyCost pr ver d ≤ scaled pr 58500 + 2 * scaled ver 120000 := by
  unfold Cents at hv
  have h2 : d.secretaries ≤ 2 := by
    simp [CouncilDecision.valid] at h; exact h.2
  have h2' : (d.secretaries : Int) ≤ 2 := by exact_mod_cast h2
  have hm : 0 ≤ monthlyDue pr ver d .intermunicipalSecretary ∧
      monthlyDue pr ver d .intermunicipalSecretary ≤ ver * 120000 := by
    unfold monthlyDue
    split
    · simp only [basePay, representation, repRate, secretaryBase, scaled]; omega
    · omega
  have hmul : (d.secretaries : Int) * monthlyDue pr ver d .intermunicipalSecretary
      ≤ 2 * (ver * 120000) :=
    Int.mul_le_mul h2' hm.2 hm.1 (by omega)
  unfold cimMonthlyCost
  rw [firstSecretary_total pr ver d]
  simp only [scaled] at *
  omega

/-! ## Art. 100 — taking office -/

inductive ExecBody where
  | comissaoExecutivaMetropolitana
  | secretariadoExecutivoIntermunicipal
  deriving DecidableEq, Repr

inductive Organ where
  | conselhoMetropolitano
  | assembleiaIntermunicipal
  | conselhoIntermunicipal
  | assembleiaMunicipal
  deriving DecidableEq, Repr

/-- Source: Lei 75/2013 [anexo] art. 100 (vigor 1900-01-01). Organ before which each executive body takes office. -/
def possePerante : ExecBody → Organ
  | .comissaoExecutivaMetropolitana => .conselhoMetropolitano
  | .secretariadoExecutivoIntermunicipal => .assembleiaIntermunicipal

/-- Source: Lei 75/2013 [anexo] art. 100 and art. 137 (vigor 1900-01-01). Taking office is timely if
before the right organ, not before the election (art. 74 / 94) and within at most five running days
after it. -/
def posseTimely (b : ExecBody) (before : Organ) (election posse : Date) : Bool :=
  before == possePerante b && decide (election ≤ posse) &&
    decide (posse.toDays ≤ election.toDays + 5)

/-! ## Art. 102 — dismissal -/

/-- Source: Lei 75/2013 [anexo] art. 102 n.º 1 a) (vigor 1900-01-01). Censure motions approved by a majority (more
than half) of the municipal assemblies of the member municipalities. -/
def censureByAssemblies (municipalities censuring : Nat) : Bool := municipalities < 2 * censuring

/-- Facts of art. 102 n.º 1 b). -/
structure Deliberations where
  /-- art. 71 n.º 2: conselho metropolitano deliberates the dismissal of the comissão executiva. -/
  conselhoMetropolitano : Bool
  /-- art. 90 n.º 3: conselho intermunicipal deliberates the dismissal of the secretariado. -/
  conselhoIntermunicipal : Bool
  /-- art. 84 f): assembleia intermunicipal approves a censure motion to the secretariado. -/
  assembleiaIntermunicipalCensure : Bool

/-- Source: Lei 75/2013 [anexo] art. 102 n.º 1 (vigor 1900-01-01). Whether the executive body is dismissed: a)
assembly censure majority, or b) the deliberation of its own entity's organ (arts. 71 n.º 2, 90 n.º 3, 84 f)). -/
def dismissed (b : ExecBody) (municipalities censuring : Nat) (d : Deliberations) : Bool :=
  censureByAssemblies municipalities censuring ||
    match b with
    | .comissaoExecutivaMetropolitana => d.conselhoMetropolitano
    | .secretariadoExecutivoIntermunicipal => d.conselhoIntermunicipal || d.assembleiaIntermunicipalCensure

/-- Source: Lei 75/2013 [anexo] art. 102 n.º 2 (vigor 1900-01-01). After a dismissal a new election follows under
arts. 74 / 94 (with adaptations): a new election procedure is required exactly when the body was dismissed. -/
def newElectionRequired (b : ExecBody) (municipalities censuring : Nat) (d : Deliberations) : Bool :=
  dismissed b municipalities censuring d

/-- Source: Lei 75/2013 [anexo] art. 74 n.º 7 (vigor 1900-01-01). Election of the comissão executiva metropolitana:
favourable majority in at least half of the municipal assemblies, and weighted favourable votes representing a
majority of the total electors of the member municipalities. -/
def electedArt74 (municipalities assembliesFor : Nat) (weightedFor totalElectors : Nat) : Bool :=
  municipalities ≤ 2 * assembliesFor && totalElectors < 2 * weightedFor

/-- Exactly half of the assemblies can elect a list (art. 74 n.º 7) but cannot dismiss it (art. 102 a)). -/
theorem elect_dismiss_gap (k w e : Nat) (hw : e < 2 * w) :
    electedArt74 (2 * k) k w e = true ∧
      dismissed .comissaoExecutivaMetropolitana (2 * k) k ⟨false, false, false⟩ = false := by
  simp [electedArt74, dismissed, censureByAssemblies, hw]

/-- Censure under a) needs no elector weighting: a majority of small municipalities suffices. -/
theorem censure_count_only (n c : Nat) (h : n < 2 * c) (b : ExecBody) (d : Deliberations) :
    dismissed b n c d = true := by
  simp [dismissed, censureByAssemblies, h]

/-! ## Art. 126 — State delegation contracts -/

/-- Source: Lei 75/2013 [anexo] art. 126 n.º 1 (vigor 1900-01-01). Contract term end: the end of the Government's
mandate, unless a duly justified exceptional case fixes another end. -/
def termEnd126 (governmentMandateEnd : Date) (exceptional : Option Date) : Date :=
  exceptional.getD governmentMandateEnd

/-- Source: Lei 75/2013 [anexo] art. 126 n.º 3, art. 129 n.º 3 and art. 137 (vigor 1900-01-01);
DL 4/2015 [anexo] art. 87 b) and f). Six months after the trigger, for the denúncia. -/
def withinSixMonths (C : Cal) (trigger d : Date) : Bool :=
  decide (trigger ≤ d) && decide (d.toDays ≤ roll C.opn (addMonths trigger 6).toDays)

/-- Source: Lei 75/2013 [anexo] art. 126 n.º 3 and art. 137 (vigor 1900-01-01). Denúncia by an
outorgante is timely within six months after the Government takes office or after the autarchic
organ is installed; n.º 4: never by a deliberative organ of a local authority or intermunicipal
entity. -/
def mayDenounce126 (C : Cal) (isDeliberativeOrgan : Bool)
    (governmentPosse organInstalled d : Date) : Bool :=
  !isDeliberativeOrgan &&
    (withinSixMonths C governmentPosse d || withinSixMonths C organInstalled d)

/-- Source: Lei 75/2013 [anexo] art. 126 n.º 2 (vigor 1900-01-01). The contract is renewed after the new Government
takes office unless validly denounced under n.º 3. -/
def renewed126 (denounced : Bool) : Bool := !denounced

/-- Renewal does not close the denúncia window: on the day the new Government takes office (contract renewed under
n.º 2) a non-deliberative outorgante may still denounce, and the window ends six months later. -/
example : mayDenounce126 pt false ⟨2024, 4, 2⟩ ⟨2021, 10, 18⟩ ⟨2024, 4, 2⟩ = true ∧
    mayDenounce126 pt false ⟨2024, 4, 2⟩ ⟨2021, 10, 18⟩ ⟨2024, 10, 3⟩ = false := by
  decide +kernel

/-- A deliberative organ can never denounce, whatever the dates. -/
theorem deliberative_never (C : Cal) (g o d : Date) : mayDenounce126 C true g o d = false := by
  simp [mayDenounce126]

/-! ## Art. 127 — communication -/

inductive ContractEvent where
  | celebration
  | amendment
  | cessation
  deriving DecidableEq, Repr

/-- Source: Lei 75/2013 [anexo] art. 127 n.º 1 and art. 137 (vigor 1900-01-01). The governmental
departments' communication of the conclusion, amendment or cessation of a contract to the central
service is compliant if electronic, accompanied by a copy, and made within 30 days of the event. -/
def communicationCompliant (C : Cal) (_ev : ContractEvent) (eventDate commDate : Date)
    (electronic withCopy : Bool) : Bool :=
  electronic && withCopy && decide (eventDate ≤ commDate) &&
    decide (commDate.toDays ≤ roll C.opn (eventDate.toDays + 30))

/-! ## Art. 129 — municipal delegation contracts -/

/-- Source: Lei 75/2013 [anexo] art. 129 n.º 1 (vigor 1900-01-01). Contract term end: the end of the mandate of the
municipal deliberative organ, unless a duly justified exceptional case fixes another end. -/
def termEnd129 (assemblyMandateEnd : Date) (exceptional : Option Date) : Date :=
  exceptional.getD assemblyMandateEnd

/-- Source: Lei 75/2013 [anexo] art. 129 n.º 3 and art. 137 (vigor 1900-01-01). Denúncia is timely
within six months after the installation of the municipal deliberative organ (n.º 2: otherwise the
contract is renewed on that installation). -/
def mayDenounce129 (C : Cal) (assemblyInstalled d : Date) : Bool :=
  withinSixMonths C assemblyInstalled d

/-- Source: Lei 75/2013 [anexo] art. 129 n.º 2 (vigor 1900-01-01). Renewal after the installation of the municipal
deliberative organ unless validly denounced. -/
def renewed129 (denounced : Bool) : Bool := !denounced

/-- After an installation on 1 October 2025 the last day is 1 April 2026, a Wednesday; after one on
3 November 2025 it is Monday 4 May 2026, because 3 May is a Sunday. -/
example : mayDenounce129 pt ⟨2025, 10, 1⟩ ⟨2026, 4, 1⟩ = true ∧
    mayDenounce129 pt ⟨2025, 10, 1⟩ ⟨2026, 4, 2⟩ = false ∧
    mayDenounce129 pt ⟨2025, 11, 3⟩ ⟨2026, 5, 4⟩ = true ∧
    mayDenounce129 pt ⟨2025, 11, 3⟩ ⟨2026, 5, 5⟩ = false := by
  decide +kernel

end Law.Acts.Lei_75_2013.P021
