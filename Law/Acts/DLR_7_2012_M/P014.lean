import Law.Common

/-!
# DLR 7/2012/M batch 014 — Madeira regional real-estate regime: coordination and information
duties (art. 87) and official residences occupied without title (art. 94)

## Articles formalized (text read from `data/dre.sqlite3`)
* `[corpo] art. 87`: who is bound by the information duties of n.º 2 (users of immovables of the
  RAM or of public bodies with legal personality that are not public enterprises, foundations or
  associations); the 30 March annual deadline for registry/matrix information to the DRPA
  (n.º 2 a)); the regularisation and inventory duties (n.º 2 b), c)); the nine mandatory elements
  of n.º 3; the three consequences of violation in n.º 4 (disciplinary penalties, refusal of
  applications to the Fundo de Reabilitação e Conservação Patrimonial for immovables allocated to
  the defaulting body, non-allocation of sale/encumbrance proceeds).
* `[corpo] art. 94`: notification of occupants without title of official residences ("casas de
  função") to return them, with eviction under art. 53 (n.º 1), not applicable if the occupation
  is regularised (n.º 2). Two readings of "no prazo máximo de dois anos" are encoded.

## Modelling choices and readings
* Art. 87 n.º 1 lists policy objectives only; it is not encoded.
* The exclusion "que não tenham a natureza, a forma e a designação da empresa, fundação ou
  associação pública" is read as qualifying the owning public body (it follows "organismos
  públicos com personalidade jurídica"); immovables of the RAM itself are always covered.
* "Até 30 de março de cada ano" (n.º 2 a)): information delivered on 30 March of year `y` is in
  time. N.º 2 b), c) and n.º 3 carry no date; they are `Bool` inputs.
* N.º 4 c) "nos termos legalmente previstos" points to the allocation rules elsewhere in the act;
  only the fact that allocation is withheld is encoded (`proceedsAllocated`).
* N.º 4 a) disciplinary penalties are imposed under the Estatuto Disciplinar "nos termos nele
  previstos": encoded only as "disciplinary proceedings are triggered" (`disciplinaryExposure`).
* Art. 94 n.º 1 cross-reads art. 53 n.º 1 (read from the DB): an occupant without title who does
  not vacate within 90 days of notification is subject to immediate eviction without court action.
  Art. 94's "prazo máximo de dois anos" can attach to
  - (A) the restitution period stated in the notice (at most two years from notification), with
    eviction under the art. 53 procedure once that period has run (`evictableA`); or
  - (B) the time within which the administration must notify, the restitution period then being
    the 90 days of art. 53 (`evictableB`).
  The readings give different eviction dates (`readings_differ`). Reading (A) makes art. 94 a
  special, longer period for official residences. The text gives no starting point for the
  two years under (B); the deadline is taken as a given date parameter. Kept as a note: both
  readings are coherent, and the reference to art. 53 is to its eviction procedure either way.
* "Dois anos" is counted to the same calendar day two years later (`addTwoYears`), 29 February
  falling to 28 February; the act gives no counting rule.
* Regularisation "nos termos gerais" (n.º 2) is a `Bool` input.

## Findings
None.
-/

namespace Law.Acts.DLR_7_2012_M.P014

open Law

/-! ## Art. 87 — information duties towards the DRPA -/

/-- Owner of the immovable used by a public service. -/
inductive Owner where
  /-- The Região Autónoma da Madeira itself. -/
  | ram
  /-- A public body with legal personality (with or without financial autonomy). -/
  | publicBody (isEnterpriseFoundationOrAssociation : Bool)
  deriving DecidableEq, Repr

/-- Source: DLR 7/2012/M [corpo] art. 87 n.º 2 (vigor 1900-01-01). The services and public bodies
using immovables of the RAM, or of public bodies with legal personality that are not public
enterprises, foundations or associations, are bound by the duties of n.º 2. -/
def boundByDuties : Owner → Bool
  | .ram => true
  | .publicBody efa => !efa

/-- Source: DLR 7/2012/M [corpo] art. 87 n.º 2 a) (vigor 1900-01-01). Annual deadline: 30 March of
year `y` for the registry and matrix information on RAM private-domain immovables. -/
def infoDeadline (y : Nat) : Date := ⟨y, 3, 30⟩

/-- Source: DLR 7/2012/M [corpo] art. 87 n.º 2 a) (vigor 1900-01-01). Information for year `y`
is timely when delivered on or before 30 March of that year. -/
def infoTimely (y : Nat) (delivered : Option Date) : Bool :=
  match delivered with
  | some d => decide (d ≤ infoDeadline y)
  | none => false

/-- Source: DLR 7/2012/M [corpo] art. 87 n.º 3 (vigor 1900-01-01). The nine elements that must be
indicated for each immovable. -/
inductive Element where
  | natureza | localizacaoConfrontacoes | composicaoArea | descricaoPredial
  | inscricaoMatricial | estadoConservacao | afetacao | onusEncargos | tituloAquisicao
  deriving DecidableEq, Repr

/-- Source: DLR 7/2012/M [corpo] art. 87 n.º 3 (vigor 1900-01-01). All mandatory elements. -/
def allElements : List Element :=
  [.natureza, .localizacaoConfrontacoes, .composicaoArea, .descricaoPredial,
   .inscricaoMatricial, .estadoConservacao, .afetacao, .onusEncargos, .tituloAquisicao]

/-- Source: DLR 7/2012/M [corpo] art. 87 n.º 3 (vigor 1900-01-01). A submission is complete when
every one of the nine elements is indicated. -/
def submissionComplete (indicated : Element → Bool) : Bool :=
  allElements.all indicated

/-- Conduct of one service in year `y`. -/
structure Conduct where
  owner : Owner
  /-- Date the n.º 2 a) information reached the DRPA, if ever. -/
  delivered : Option Date
  /-- N.º 2 b): own immovables' regularisation promoted and DRPA informed. -/
  regularisationDone : Bool
  /-- N.º 2 c): all inventory information supplied. -/
  inventoryInfoGiven : Bool
  /-- N.º 3: which elements were indicated. -/
  indicated : Element → Bool

/-- Source: DLR 7/2012/M [corpo] art. 87 n.os 2–4 (vigor 1900-01-01). A bound service violates
"o disposto nos números anteriores" when any of the n.º 2 duties or the n.º 3 contents fail. -/
def violates (y : Nat) (c : Conduct) : Bool :=
  boundByDuties c.owner &&
    (!infoTimely y c.delivered || !c.regularisationDone || !c.inventoryInfoGiven ||
     !submissionComplete c.indicated)

/-- Source: DLR 7/2012/M [corpo] art. 87 n.º 4 a) (vigor 1900-01-01). Violation exposes the
workers to the penalties of the Estatuto Disciplinar (Lei 58/2008), on its own terms. -/
def disciplinaryExposure (y : Nat) (c : Conduct) : Bool := violates y c

/-- Source: DLR 7/2012/M [corpo] art. 87 n.º 4 b) (vigor 1900-01-01). An application to the Fundo
de Reabilitação e Conservação Patrimonial is not admitted when its object is an immovable allocated
to a defaulting service. -/
def fundApplicationAdmissible (y : Nat) (c : Conduct) (objectAllocatedToService : Bool) : Bool :=
  !(violates y c && objectAllocatedToService)

/-- Source: DLR 7/2012/M [corpo] art. 87 n.º 4 c) (vigor 1900-01-01). The proceeds of selling or
encumbering immovables are not allocated (as otherwise legally provided) to a defaulting service. -/
def proceedsAllocated (y : Nat) (c : Conduct) : Bool := !violates y c

/-- Missing a single n.º 3 element is enough to trigger all three sanctions. -/
theorem one_missing_element_triggers (y : Nat) (c : Conduct) (e : Element)
    (hb : boundByDuties c.owner = true) (he : c.indicated e = false) :
    disciplinaryExposure y c = true ∧ fundApplicationAdmissible y c true = false ∧
      proceedsAllocated y c = false := by
  have hinc : submissionComplete c.indicated = false := by
    cases e <;> simp [submissionComplete, allElements, List.all, he]
  simp [disciplinaryExposure, fundApplicationAdmissible, proceedsAllocated, violates, hb, hinc]

/-- Bodies with the form of public enterprise, foundation or association are outside n.º 2, so
no n.º 4 consequence reaches them under this article. -/
theorem efa_never_sanctioned (y : Nat) (c : Conduct)
    (h : c.owner = .publicBody true) : violates y c = false := by
  simp [violates, h, boundByDuties]

/-- Cliff: delivery on 30 March is timely, on 31 March it is not. -/
theorem deadline_cliff (y : Nat) :
    infoTimely y (some ⟨y, 3, 30⟩) = true ∧ infoTimely y (some ⟨y, 3, 31⟩) = false := by
  constructor
  · apply decide_eq_true
    show Date.key _ ≤ Date.key _
    simp [Date.key, infoDeadline]
  · apply decide_eq_false
    show ¬ (Date.key _ ≤ Date.key _)
    simp [Date.key, infoDeadline]

/-- The fund refusal is confined to immovables allocated to the defaulting service. -/
theorem fund_refusal_scoped (y : Nat) (c : Conduct) :
    fundApplicationAdmissible y c false = true := by
  simp [fundApplicationAdmissible]

/-! ## Art. 94 — official residences occupied without title -/

/-- Source: DLR 7/2012/M [corpo] art. 53 n.º 1 (vigor 1900-01-01). Days after notification within
which an occupant without title must vacate before immediate eviction without court action. -/
def art53VacateDays : Nat := 90

/-- Two calendar years later, same day (29 February maps to 28 February). -/
def addTwoYears (t : Date) : Date :=
  let y := t.y + 2
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- Source: DLR 7/2012/M [corpo] art. 94 n.º 2 (vigor 1900-01-01). Art. 94 n.º 1 applies only to
occupation without title that has not been regularised under the general terms. -/
def art94Applies (withoutTitle regularised : Bool) : Bool := withoutTitle && !regularised

/-- Source: DLR 7/2012/M [corpo] art. 94 n.º 1 (vigor 1900-01-01). Reading (A): the notice fixes a
restitution period of at most two years from notification; it is valid if its end date is not
later than two years after notification. -/
def noticePeriodValidA (notified periodEnd : Date) : Bool :=
  decide (periodEnd ≤ addTwoYears notified)

/-- Source: DLR 7/2012/M [corpo] art. 94 n.º 1 (vigor 1900-01-01), with art. 53 n.º 1. Reading (A):
the occupant is evictable (art. 53 procedure) on day `today` if art. 94 applies, has not
returned the residence, and the restitution period stated in the notice has run. -/
def evictableA (withoutTitle regularised returned : Bool) (periodEnd today : Date) : Bool :=
  art94Applies withoutTitle regularised && !returned && decide (periodEnd < today)

/-- Source: DLR 7/2012/M [corpo] art. 94 n.º 1 (vigor 1900-01-01). Reading (B): the notification
itself must be made within the two-year maximum (deadline given as a parameter, the text naming
no starting point). -/
def notificationTimelyB (notified notifyDeadline : Date) : Bool :=
  decide (notified ≤ notifyDeadline)

/-- Source: DLR 7/2012/M [corpo] art. 94 n.º 1 (vigor 1900-01-01), with art. 53 n.º 1. Reading (B):
eviction follows the 90 days of art. 53 counted from the notification. -/
def evictableB (withoutTitle regularised returned : Bool) (notified today : Date) : Bool :=
  art94Applies withoutTitle regularised && !returned &&
    decide (notified.addDays art53VacateDays < today)

/-- Regularisation (n.º 2) blocks eviction under both readings. -/
theorem regularised_never_evicted (w r : Bool) (p n t : Date) :
    evictableA w true r p t = false ∧ evictableB w true r n t = false := by
  simp [evictableA, evictableB, art94Applies]

/-- The readings differ: an occupant notified on 2013-01-02 under a notice using the full two-year
period is evictable on 2013-06-01 under (B) but not under (A). -/
theorem readings_differ :
    noticePeriodValidA ⟨2013, 1, 2⟩ ⟨2015, 1, 2⟩ = true ∧
    evictableB true false false ⟨2013, 1, 2⟩ ⟨2013, 6, 1⟩ = true ∧
    evictableA true false false ⟨2015, 1, 2⟩ ⟨2013, 6, 1⟩ = false := by
  decide +kernel

end Law.Acts.DLR_7_2012_M.P014
