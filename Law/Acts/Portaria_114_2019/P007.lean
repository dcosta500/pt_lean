import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 114/2019 (PEPAL, estágios profissionais na administração local), batch 007

## Articles formalized
[corpo] 3 (publication window, content of the aviso de abertura, prior registration on the Portal Autárquico),
5 (mandatory fields of the application form, disability claim, classification used for licenciados),
6 (proof of requirements, documents before the contract, exclusion), 7 n.º 4 (exclusion below 9,5 valores),
9 (quota of places for persons with disability: national 5 %, per-entity places, two-phase filling,
tie preference), 11 (start within 30 days of acceptance), 13 (substitution of a trainee who leaves in the first
30 days), 15 (data registration, revocation ground, 3 / 15 working-day deadlines).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). Working days use `Law.Prazos.addC` over a calendar predicate `isWorking`
  supplied as a parameter; no holiday calendar is assumed.
* Scores (7 n.º 4) are in hundredths of a valor: 9,5 valores = 950. The methods are those of DL 166/2014 art. 8
  n.º 4 (read from the DB): curricular evaluation and individual interview.
* 9 n.º 1 a) «5 % ... arredondado à unidade»: read as rounding half up, `(5 · total + 50) / 100`. With this
  rounding the quota can fall below 5 % (e.g. 29 places give 1); note only, «arredondado» allows it.
* 9 n.º 1 b): two readings are encoded, and both take b) as the whole rule of the distribution (the
  findings give the others). Exact: each entity receives exactly the b) number. Cap: b) is the most
  an entity can receive, and c) hands out the a) places by decreasing size until they run out. c)
  («distribuídos ... por ordem decrescente ... cumprindo o disposto na alínea b)») suggests the cap
  reading.
* 9 n.ºs 3–4: the ranking is a list of candidates in final order; n.º 4 («podem») is a `Bool` choice of the
  entity. 9 n.º 5's overriding preference is encoded as a comparison where it beats any other legal preference.
* 11: «no prazo máximo de 30 dias após a aceitação», calendar days, start not before acceptance.
* 13: «nos primeiros 30 dias após o seu início»: the start day is day 1, so the cessation day must be
  `< start + 30`.
* 15 n.º 2 «constitui fundamento para a revogação»: a ground, not an automatic revocation.

## Findings
* `small_entities_quota_unplaceable`, `large_entity_quota_unplaceable` (depends on the reading): 9
  n.º 1 a) fixes the number of reserved places at 5 % of all places (the quota DL 166/2014 art. 5
  n.º 6 says «é assegurada»), and c) distributes them «cumprindo o disposto na alínea b)». If that
  quota is always due and b) is the whole rule of the distribution, b) gives 0 places to an entity
  with fewer than 3 places and at most 2 to any entity. When places are spread over entities of
  fewer than 3 (≥ 10 places in total), or concentrated in an entity of ≥ 50, the a) quota cannot be
  distributed, with b) read as exact or as a cap. The defect disappears if b) only sets the minimum
  each entity reserves, because c) can then give an entity more places, or if b) limits a), because
  the places that do not fit are then not distributed. No definition encodes these two readings.

## Left out
3 n.º 1 competence; 5 n.ºs 3–6 and 8, 6 n.ºs 1–2 and 4 (which documents are submitted is kept only as proof
flags); 7 n.ºs 1–3 (factors and weights left to each entity); 15 n.º 1 (list of data) beyond the registration
flag, n.ºs 5–6 (trainee evaluation at six months and at the end, surveys: no deadline or consequence).
-/

namespace Law.Acts.Portaria_114_2019.P007

open Law Law.Prazos

/-! ## Art. 3 — Publication of the selection procedure -/

/-- The aviso de abertura as registered by the promoting entity. -/
structure Aviso where
  numbered : Bool
  dated : Bool
  validityStated : Bool
  reservedPlacesStated : Bool
  dispensaStated : Bool
  euFundingStated : Bool
  registeredOnPortal : Bool

/-- Source: Portaria 114/2019 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Mandatory content of the aviso: numbered,
dated, validity period, reserved places for disability ≥ 60 % and dispensed requirements when applicable;
n.º 4 adds the reference to EU funding if applicable. -/
def avisoContentOk (a : Aviso) (hasReserved hasDispensa euFunded : Bool) : Bool :=
  a.numbered && a.dated && a.validityStated && (!hasReserved || a.reservedPlacesStated) &&
    (!hasDispensa || a.dispensaStated) && (!euFunded || a.euFundingStated)

/-- Source: Portaria 114/2019 [corpo] art. 3 n.º 1 (vigor 1900-01-01). The aviso may be published only within
the period fixed by the despacho (`windowStart`..`windowEnd`), with the content of n.ºs 2 and 4, and, under
n.º 3, only after its registration on the Portal Autárquico (a mandatory prior requirement). -/
def mayPublish (a : Aviso) (hasReserved hasDispensa euFunded : Bool) (windowStart windowEnd day : Nat) : Bool :=
  decide (windowStart ≤ day) && decide (day ≤ windowEnd) &&
    avisoContentOk a hasReserved hasDispensa euFunded && a.registeredOnPortal

theorem no_publication_without_registration (a : Aviso) (r d e : Bool) (s w x : Nat)
    (h : a.registeredOnPortal = false) : mayPublish a r d e s w x = false := by
  simp [mayPublish, h]

/-! ## Art. 5 — Application form -/

/-- The identification fields of 5 n.º 1 a)–g), and the curricular elements of n.º 6 a), c), d). -/
structure Form where
  name : Bool
  birthDate : Bool
  civilId : Bool
  taxId : Bool
  emailAndPhone : Bool
  address : Bool
  municipality : Bool
  qualificationAndGrade : Bool
  areaIfLicenciado : Bool
  experience : Bool
  training : Bool
  higherDegreesIfAny : Bool
  publicTraineeshipsField : Bool
  educationEnrolmentField : Bool
  employmentSituationField : Bool

/-- Source: Portaria 114/2019 [corpo] art. 5 n.º 1 (vigor 1900-01-01). The form is complete only when all
identification fields a)–g), the curricular elements of n.º 6 (area of training only for licenciados,
n.º 6 b) only when applicable), and the statements of n.ºs 3–5 are filled in. -/
def formComplete (f : Form) (isLicenciado : Bool) : Bool :=
  f.name && f.birthDate && f.civilId && f.taxId && f.emailAndPhone && f.address && f.municipality &&
    f.qualificationAndGrade && (!isLicenciado || f.areaIfLicenciado) && f.higherDegreesIfAny &&
    f.experience && f.training && f.publicTraineeshipsField && f.educationEnrolmentField &&
    f.employmentSituationField

/-- Source: Portaria 114/2019 [corpo] art. 5 n.º 2 (vigor 1900-01-01). A candidate competes for the reserved
places of DL 166/2014 art. 5 n.º 6 only with a degree of incapacity ≥ 60 % and the field marked. -/
def claimsDisabilityQuota (incapacityPct : Nat) (marked : Bool) : Bool :=
  decide (60 ≤ incapacityPct) && marked

/-- Source: Portaria 114/2019 [corpo] art. 5 n.º 7 (vigor 1900-01-01). For licenciados the classification used
in the curricular evaluation is the final classification of the licenciatura (and the application is made in
its area of training). -/
def curricularClassification (isLicenciado : Bool) (licClass otherClass : Nat) : Nat :=
  if isLicenciado then licClass else otherClass

/-! ## Art. 6 — Proof of requirements -/

/-- Source: Portaria 114/2019 [corpo] art. 6 n.º 7 (vigor 1900-01-01). Failure to prove the requirements or the
complementary information requested under n.º 4 excludes the candidate from the PEPAL edition. -/
def excludedForProof (requirementsProven complementaryProven : Bool) : Bool :=
  !requirementsProven || !complementaryProven

/-- Source: Portaria 114/2019 [corpo] art. 6 n.ºs 3, 5 and 6 (vigor 1900-01-01). A selected candidate may sign
the contract only after showing the documents for 5 n.º 1 a)–d) and the originals of 6 n.º 4 b)–f), both
validated by the entity, and, if selected under the residence preference of DL 166/2014 art. 8 n.º 6, after the
junta de freguesia proves address and municipality (5 n.º 1 f), g)); and only if not excluded (n.º 7). -/
def mayContract (selected idDocsShown originalsShown validated byResidencePreference juntaProof
    requirementsProven complementaryProven : Bool) : Bool :=
  selected && idDocsShown && originalsShown && validated && (!byResidencePreference || juntaProof) &&
    !excludedForProof requirementsProven complementaryProven

/-! ## Art. 7 — Curricular evaluation -/

/-- Source: Portaria 114/2019 [corpo] art. 7 n.º 4 (vigor 1900-01-01). A candidate scoring below 9,5 valores
(950 hundredths) in either selection method (curricular evaluation, individual interview) is excluded. -/
def excludedForScore (curricular interview : Nat) : Bool :=
  decide (curricular < 950) || decide (interview < 950)

theorem score_exclusion_iff (c i : Nat) : excludedForScore c i = false ↔ 950 ≤ c ∧ 950 ≤ i := by
  simp [excludedForScore]

/-- A high curricular score never compensates for a failing interview (no averaging). -/
theorem no_compensation (c i : Nat) (h : i < 950) : excludedForScore c i = true := by
  simp [excludedForScore, h]

/-! ## Art. 9 — Places for persons with disability -/

/-- Source: Portaria 114/2019 [corpo] art. 9 n.º 1 a) (vigor 1900-01-01). National number of reserved places:
5 % of all places attributed, rounded to the unit (half up). -/
def nationalQuota (total : Nat) : Nat := (total * 5 + 50) / 100

/-- Source: Portaria 114/2019 [corpo] art. 9 n.º 1 b) (vigor 1900-01-01). Places per promoting entity: 1 when it
has 3 to 10 places, 2 when it has more than 10, none below 3. -/
def entityQuota (n : Nat) : Nat := if n < 3 then 0 else if n ≤ 10 then 1 else 2

def totalPlaces : List Nat → Nat
  | [] => 0
  | n :: ns => n + totalPlaces ns

def sumEntityQuotas : List Nat → Nat
  | [] => 0
  | n :: ns => entityQuota n + sumEntityQuotas ns

/-- Source: Portaria 114/2019 [corpo] art. 9 n.º 1 c) (vigor 1900-01-01). Exact reading of b): the a) places
distributed by c) are exactly the b) places of every entity. -/
def distributableExact (ns : List Nat) : Bool :=
  nationalQuota (totalPlaces ns) == sumEntityQuotas ns

/-- Source: Portaria 114/2019 [corpo] art. 9 n.º 1 c) (vigor 1900-01-01). Cap reading of b): the a) places can
be handed out (by decreasing size) without any entity exceeding its b) number. -/
def distributableCap (ns : List Nat) : Bool :=
  decide (nationalQuota (totalPlaces ns) ≤ sumEntityQuotas ns)

theorem sumEntityQuotas_small (ns : List Nat) (h : ∀ n ∈ ns, n < 3) : sumEntityQuotas ns = 0 := by
  induction ns with
  | nil => rfl
  | cons n ns ih =>
    have hn := h n (by simp)
    have := ih (fun m hm => h m (by simp [hm]))
    simp [sumEntityQuotas, entityQuota, hn, this]

/-- FINDING (depends on the reading): entities all below 3 places, ≥ 10 places in total. If the
quota of a) is always due and b) is the whole rule, a) requires at least one reserved place and b)
gives none. If b) is only a minimum, or limits a), there is no conflict. -/
theorem small_entities_quota_unplaceable (ns : List Nat) (h : ∀ n ∈ ns, n < 3) (ht : 10 ≤ totalPlaces ns) :
    distributableExact ns = false ∧ distributableCap ns = false := by
  have h0 := sumEntityQuotas_small ns h
  have h1 : 1 ≤ nationalQuota (totalPlaces ns) := by unfold nationalQuota; omega
  simp [distributableExact, distributableCap, h0]
  omega

/-- FINDING (depends on the reading): a single entity with ≥ 50 places needs ≥ 3 reserved places
under a), but b) gives it 2 if b) is the whole rule. If b) is only a minimum, or limits a), there is
no conflict. -/
theorem large_entity_quota_unplaceable (n : Nat) (h : 50 ≤ n) :
    distributableExact [n] = false ∧ distributableCap [n] = false := by
  have hq : entityQuota n = 2 := by
    unfold entityQuota
    rw [if_neg (by omega), if_neg (by omega)]
  have h3 : 3 ≤ nationalQuota n := by unfold nationalQuota; omega
  simp [distributableExact, distributableCap, totalPlaces, sumEntityQuotas, hq]
  omega

/-- The readings also part when b) overshoots a): 20 entities of 5 places give 5 national places but 20 under b)
(placeable under the cap reading, not under the exact one). -/
theorem readings_differ_overshoot :
    distributableExact (List.replicate 20 5) = false ∧ distributableCap (List.replicate 20 5) = true := by
  decide

structure Cand where
  id : Nat
  disabled : Bool
deriving DecidableEq

/-- Source: Portaria 114/2019 [corpo] art. 9 n.º 3 (vigor 1900-01-01). First phase: the `n` non-reserved places
go to the first `n` candidates of the final ranking, disabled or not. -/
def phase1 (rank : List Cand) (n : Nat) : List Cand := rank.take n

/-- Source: Portaria 114/2019 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Second phase: the `r` reserved places go
to disabled candidates not placed in the first phase, in ranking order. -/
def phase2 (rank : List Cand) (n r : Nat) : List Cand := ((rank.drop n).filter (·.disabled)).take r

/-- Source: Portaria 114/2019 [corpo] art. 9 n.º 4 (vigor 1900-01-01). If too few disabled candidates, the
entity may (`useRemaining`) fill the remaining reserved places by the ranking order of the first phase. -/
def phase3 (rank : List Cand) (n r : Nat) (useRemaining : Bool) : List Cand :=
  if useRemaining then
    ((rank.drop n).filter (fun c => !c.disabled)).take (r - (phase2 rank n r).length)
  else []

theorem phase2_all_disabled (rank : List Cand) (n r : Nat) : ∀ c ∈ phase2 rank n r, c.disabled = true := by
  intro c h
  unfold phase2 at h
  exact (List.mem_filter.mp (List.mem_of_mem_take h)).2

theorem appointed_le (rank : List Cand) (n r : Nat) (u : Bool) :
    (phase1 rank n).length + (phase2 rank n r).length + (phase3 rank n r u).length ≤ n + r := by
  unfold phase3
  cases u <;> simp [phase1, phase2, List.length_take] <;> omega

/-- Source: Portaria 114/2019 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Where no places are reserved, a disabled
candidate (≥ 60 %) is preferred on equal classification, over any other legal preference (`otherPref`). -/
def ranksAbove (noReserved : Bool) (scoreA scoreB : Nat) (disA disB otherPref : Bool) : Bool :=
  decide (scoreA > scoreB) ||
    (decide (scoreA = scoreB) && (if noReserved && disA != disB then disA else otherPref))

theorem disability_beats_other_preference (s : Nat) :
    ranksAbove true s s true false false = true ∧ ranksAbove true s s false true true = false := by
  simp [ranksAbove]

/-! ## Art. 11 — Start of the traineeship -/

/-- Source: Portaria 114/2019 [corpo] art. 11 (vigor 1900-01-01). The traineeship starts at most 30 days after
the candidate accepts the place. -/
def startInTime (acceptance start : Nat) : Bool :=
  decide (acceptance ≤ start) && decide (start ≤ acceptance + 30)

/-! ## Art. 13 — Substitution -/

/-- Source: Portaria 114/2019 [corpo] art. 13 (vigor 1900-01-01). The entity may sign a new contract, following
the final ranking, only when the trainee ends the contract on their own initiative within the first 30 days. -/
def maySubstitute (byTrainee : Bool) (start cessation : Nat) : Bool :=
  byTrainee && decide (start ≤ cessation) && decide (cessation < start + 30)

theorem no_substitution_after_30_days (b : Bool) (s c : Nat) (h : s + 30 ≤ c) : maySubstitute b s c = false := by
  simp [maySubstitute]; omega

theorem no_substitution_if_entity_ends (s c : Nat) : maySubstitute false s c = false := rfl

/-! ## Art. 15 — Information on the traineeship -/

/-- Source: Portaria 114/2019 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Missing registration of the n.º 1 data
is a ground for revoking the financing of the traineeships, where financing applies. -/
def revocationGround (dataRegistered financed : Bool) : Bool := !dataRegistered && financed

/-- Source: Portaria 114/2019 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Data a)–d) go to the DGAL within 3
working days after the contract is signed. -/
def identDeadline (isWorking : Nat → Bool) (contractDay : Nat) : Nat := addC isWorking contractDay 3

/-- Source: Portaria 114/2019 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Monitoring reports f) are due 15 working
days after the end of each four-month period, the final evaluation g) 15 working days after the end of the
traineeship. -/
def reportDeadline (isWorking : Nat → Bool) (periodOrTraineeshipEnd : Nat) : Nat :=
  addC isWorking periodOrTraineeshipEnd 15

def sentInTime (deadline sendDay : Nat) : Bool := decide (sendDay ≤ deadline)

theorem identDeadline_ge (w : Nat → Bool) (d : Nat) : d + 3 ≤ identDeadline w d := addC_ge w d 3

theorem reportDeadline_ge (w : Nat → Bool) (d : Nat) : d + 15 ≤ reportDeadline w d := addC_ge w d 15

end Law.Acts.Portaria_114_2019.P007
