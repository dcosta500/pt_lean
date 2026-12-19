import Law.Common
import Law.Coimas.Frames

/-!
# DL 314/2003 (companion animals, rabies programme) — batch 007

## Articles formalized ([corpo])
* art. 2 — definitions with a decidable content: adult dog / adult cat (≥ 1 year), stray dog or cat
  (found in a public place ∧ outside the keeper's control ∧ not identified), hunting dog (current hunting
  licence ∧ declared by the keeper); the three veterinary authorities (a)–c)).
* art. 4 — shows and contests: 15-day minimum lead time for the authorisation request, the documents
  that must accompany it, the admission conditions of n.º 4 (electronic identification; health booklet and
  valid rabies vaccination for animals older than 3 months; other vaccinations valid and given more than
  8 days earlier).
* art. 5 — dogs and cats in shops (booklet, e-id label "quando aplicável", prophylaxis; certificate for
  dogs older than 3 months).
* art. 6 — entry of rabies-susceptible companion animals: required prior authorisations (DGV / ICN),
  the 2 July 2004 switch between home quarantine (6 months) and quarantine in authorised lodging, the
  owner's option of n.º 7 (return, or kennel for ≥ 6 months or until departure), slaughter without
  compensation (n.º 8) as a judgment input.
* art. 9 — captured animals: 8-day minimum stay, conditions for return to the keeper, free disposal by
  the câmara.
* art. 10 — DGV-ordered capture / elimination: only if art. 8 n.º 1 capture is not feasible, with at
  least 8 days' public notice.
* art. 14 — the coima table (who decides, minimum, natural / legal person maxima); negligence and
  attempt always punished.
* art. 15 — accessory sanctions, 2-year cap for b)–f) counted from the final decision.
* art. 16 — instructing body and the split of the coima proceeds (10/90 and 10/10/20/60).

## Modelling choices and readings
* Money in cents (`Nat`, as in `Law.Coimas.Frames`); shares in milli-percent (`Law.Rate`), exact
  (`Law.scaled`, units of 10⁻⁵ cent) because the act does not round.
* Ages: birth date and reference date. "idade igual ou superior a 1 ano" = reference ≥ birth + 12
  months; "idade superior a 3 meses" = reference > birth + 3 months. Month addition clamps the day to
  the end of the month (31 May + 3 months = 31 Aug; 30 Nov + 3 months = 28/29 Feb).
* Day periods (art. 4 n.º 3 "antecedência mínima de 15 dias", art. 4 n.º 4 c) "há mais de oito dias",
  art. 9 n.º 1 "período mínimo de oito dias", art. 10 n.º 1 "pelo menos oito dias de antecedência") are
  counted in calendar days as differences of `Date.toDays`; the act gives no counting rule.
* Art. 6: "até 2 de Julho de 2004" (n.º 3) is read inclusively and "Após 2 de Julho de 2004" (n.º 5)
  exclusively, so the two regimes partition all dates (`art6_regimes_partition`). Whether an animal
  fulfils Reg. (CE) 998/2003, whether it is covered by DL 216/95 / Portaria 1077/95 / Reg. 1282/2002,
  and the n.º 4 third-country norms are inputs.
* Art. 9 n.º 1: the 8-day minimum stay is applied literally to every exit (return to keeper, cession,
  disposal). Art. 9 n.º 5's three cases (unpaid expenses/coimas; n.º 3 conditions unmet; no claim within
  the deadlines) are read disjunctively ("Em todos os casos em que … bem como quando …").
* Art. 14: the frames do not distinguish dolo from negligence, so the negligence maximum is half the
  maximum by RGCO art. 17 n.º 4 (`Law.Coimas.n4Allows`, read from the DB in this session).
* Judgment calls (gravity and fault for art. 15, "suspeito de raiva", "meios necessários", the vet's
  decision on destination) are Bool inputs.

## Notes (not findings)
* Art. 14 maxima 3 740 € / 44 890 € are just below the RGCO art. 17 defaults 3 740,98 € / 44 891,81 €
  (`art14_within_rgco`); the minima (25 € / 50 €) exceed the RGCO 3,74 € minimum. Legal persons have the
  same minimum as natural persons.
* Art. 14 n.ºs 1–2 carry the proviso "salvo se sanção mais grave não lhe for aplicável por legislação
  especial"; n.º 3 does not. Modelled as stated.
* Art. 14 n.º 3 g) sanctions "entrada … em desrespeito pelas condições previstas no artigo 6.º"; art. 6
  n.º 7 then lets the keeper choose return or kennel — the two are cumulative, not alternative.
* Art. 6 n.º 5 imposes quarantine in authorised lodging, while n.º 7 (for any unmet condition of the
  preceding numbers) lets the keeper choose immediate return instead. Read as n.º 5 governing animals
  that stay and n.º 7 adding the return option; not claimed as a conflict.
* Art. 9 n.º 3 does not list payment among the conditions for return, but n.º 5 lets the câmara dispose
  of the animal when expenses and coimas are unpaid (`art9_unpaid_disposable`): payment is in effect a
  further condition.
* Art. 4 n.º 4 speaks only of admission "a concurso"; applied here to contests and shows alike, as
  n.º 3 c) and n.º 5 treat them together.
* Art. 16: proceeds splits add up to 100 % in both cases (`art16_split_total`). The applying authority
  gets a share only in the n.º 3 case (20 %); in n.ºs 1–2 the junta both instructs and (through its
  president) applies the coima.

## Findings
None.

## Left out
Art. 2 e), j), l), m), o), p) (classifications with no decidable criterion beyond judgment), art. 4
n.ºs 1, 5, 6 (duties of organisers and vets), art. 6 n.º 4 (DGV norms), art. 10 n.ºs 2–3 (powers and
cooperation), the content of DL 276/2001, Portaria 81/2002 and Reg. 998/2003.
-/

namespace Law.Acts.DL_314_2003.P007

open Law

/-! ## Dates and ages -/

/-- Add `k` months to a date, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Calendar days from `a` to `b` (0 if `b` is not later). -/
def daysBetween (a b : Date) : Nat := b.toDays - a.toDays

inductive Species | dog | cat | ferret | otherSusceptible
  deriving DecidableEq, Repr

/-- Source: DL 314/2003 [corpo] art. 2 f) (vigor 1900-01-01). «Cão adulto»: a dog aged ≥ 1 year;
also art. 2 g) «Gato adulto» for cats. -/
def isAdult (s : Species) (birth ref : Date) : Bool :=
  (s == .dog || s == .cat) && decide (addMonths birth 12 ≤ ref)

/-- "idade superior a 3 meses" (art. 4 n.º 4 b), art. 5 n.º 2). -/
def olderThan3Months (birth ref : Date) : Bool := decide (addMonths birth 3 < ref)

/-- Source: DL 314/2003 [corpo] art. 2 n) (vigor 1900-01-01). Stray dog or cat: found on a public road
or place, outside the keeper's control or supervision, and not identified. -/
def isStray (s : Species) (inPublicPlace outsideControl identified : Bool) : Bool :=
  (s == .dog || s == .cat) && inPublicPlace && outsideControl && !identified

/-- Source: DL 314/2003 [corpo] art. 2 i) (vigor 1900-01-01). Hunting dog: keeper holds a current
hunting licence and declares the dog as such. -/
def isHuntingDog (s : Species) (keeperHasCurrentLicence declared : Bool) : Bool :=
  s == .dog && keeperHasCurrentLicence && declared

inductive Level | national | regional | municipal
  deriving DecidableEq, Repr

inductive Authority | DGV | DRA | municipalVet
  deriving DecidableEq, Repr

/-- Source: DL 314/2003 [corpo] art. 2 a) (vigor 1900-01-01). National / regional / municipal veterinary
health authority = DGV / DRA / médico veterinário municipal (also art. 2 b), c)). -/
def vetAuthority : Level → Authority
  | .national => .DGV
  | .regional => .DRA
  | .municipal => .municipalVet

/-- Being an adult needs a full year: an animal one day short of its first birthday is not adult. -/
theorem adult_cliff : isAdult .dog ⟨2023, 5, 10⟩ ⟨2024, 5, 9⟩ = false ∧
    isAdult .dog ⟨2023, 5, 10⟩ ⟨2024, 5, 10⟩ = true := by decide

/-- A ferret is never an "adult" in the sense of art. 2 f)–g). -/
theorem ferret_never_adult (b r : Date) : isAdult .ferret b r = false := by
  simp [isAdult]

/-! ## Art. 4 — contests and shows -/

/-- Source: DL 314/2003 [corpo] art. 4 n.º 3 (vigor 2019-08-13). Minimum lead time (days) for the
authorisation request filed at the câmara municipal. -/
def art4LeadDays : Nat := 15

/-- Source: DL 314/2003 [corpo] art. 4 n.º 3 (vigor 2019-08-13). The request is admissible iff filed at
the câmara of the area at least 15 days before the event, addressed to the director regional, with site
plan (a), identification of the responsible vet(s) (b) and sanitary regulation (c). -/
def art4RequestOk (filed event : Date) (atCamaraOfArea addressedToDRA plan vets sanitaryReg : Bool) :
    Bool :=
  decide (filed.toDays + art4LeadDays ≤ event.toDays) && atCamaraOfArea && addressedToDRA &&
    plan && vets && sanitaryReg

/-- Source: DL 314/2003 [corpo] art. 4 n.º 2 (vigor 2019-08-13). A contest/show may be held only with
DRA authorisation, given after the câmara's opinion. -/
def art4MayHold (draAuthorised camaraOpinionGiven : Bool) : Bool := draAuthorised && camaraOpinionGiven

/-- Facts about an animal presented at a contest. -/
structure Entrant where
  species : Species
  birth : Date
  national : Bool
  /-- identified under SICAFE (national) / reliable origin-country system (foreign) -/
  identifiedOk : Bool
  hasBooklet : Bool
  rabiesValid : Bool
  /-- other vaccinations within validity, vignettes authenticated by a vet -/
  otherVaccValid : Bool
  /-- date of the latest of those vaccinations -/
  lastVacc : Date

/-- Source: DL 314/2003 [corpo] art. 4 n.º 4 (vigor 2019-08-13). Admission: a) electronic identification;
b) for animals older than 3 months, health booklet and valid rabies vaccination; c) other vaccinations
valid and given more than 8 days before the event. -/
def art4Admitted (e : Entrant) (event : Date) : Bool :=
  e.identifiedOk &&
  (!olderThan3Months e.birth event || (e.hasBooklet && e.rabiesValid)) &&
  e.otherVaccValid && decide (8 < daysBetween e.lastVacc event)

/-- A vaccination given exactly 8 days before the event does not count ("há mais de oito dias"). -/
theorem art4_vacc_8_days_excluded (e : Entrant) (event : Date)
    (h : daysBetween e.lastVacc event = 8) : art4Admitted e event = false := by
  simp [art4Admitted, h]

/-! ## Art. 5 — trade -/

/-- Source: DL 314/2003 [corpo] art. 5 n.º 1 (vigor 1900-01-01); also n.º 2. A dog or cat in a shop
complies iff it has its health booklet, the e-id label where applicable, the prophylaxis required; and,
for a dog older than 3 months, the prophylaxis certificate. -/
def art5Compliant (s : Species) (birth today : Date)
    (booklet eidApplicable eidLabel prophylaxis certificate : Bool) : Bool :=
  booklet && (!eidApplicable || eidLabel) && prophylaxis &&
    (!(s == .dog && olderThan3Months birth today) || certificate)

/-! ## Art. 6 — entry into national territory -/

/-- Source: DL 314/2003 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Switch date "2 de Julho de 2004". -/
def art6Switch : Date := ⟨2004, 7, 2⟩

/-- Source: DL 314/2003 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Home quarantine period (months). -/
def homeQuarantineMonths : Nat := 6

inductive Origin | eu | listedThird | otherThird
  deriving DecidableEq, Repr

structure Entry where
  species : Species
  commercial : Bool
  origin : Origin
  /-- covered by DL 216/95, Portaria 1077/95, Reg. 1282/2002 (n.º 1) -/
  coveredByTradeRules : Bool
  meetsReg998 : Bool
  date : Date

structure Auths where
  dgv : Bool
  icn : Bool
  deriving DecidableEq, Repr

/-- Source: DL 314/2003 [corpo] art. 6 n.º 1 (vigor 1900-01-01); also n.ºs 2 and 6. Prior authorisations
required: commercial entries not covered by the trade rules need DGV (+ ICN for ferrets); non-commercial
dogs/cats/ferrets from the EU or listed third countries need ICN for ferrets; other susceptible species
travelling non-commercially need DGV. -/
def requiredAuths (e : Entry) : Auths :=
  if e.commercial then
    if e.coveredByTradeRules then ⟨false, false⟩ else ⟨true, e.species == .ferret⟩
  else if e.species == .otherSusceptible then ⟨true, false⟩
  else if e.origin != .otherThird then ⟨false, e.species == .ferret⟩
  else ⟨false, false⟩   -- n.º 4: DGV norms (outside the act)

inductive Quarantine | none | home6Months | authorisedLodging
  deriving DecidableEq, Repr

/-- Source: DL 314/2003 [corpo] art. 6 n.º 3 (vigor 1900-01-01); also n.º 5. Non-commercial dogs,
cats and ferrets (n.º 2 scope) not meeting Reg. 998/2003: home quarantine for 6 months up to and
including 2 July 2004, quarantine in authorised lodging after that date. -/
def art6Quarantine (e : Entry) : Quarantine :=
  if !e.commercial && e.species != .otherSusceptible && e.origin != .otherThird && !e.meetsReg998 then
    if e.date ≤ art6Switch then .home6Months else .authorisedLodging
  else .none

/-- Every date falls under exactly one of n.º 3 ("até") and n.º 5 ("Após"). -/
theorem art6_regimes_partition (d : Date) :
    (d ≤ art6Switch ∨ art6Switch < d) ∧ ¬ (d ≤ art6Switch ∧ art6Switch < d) := by
  show (d.key ≤ art6Switch.key ∨ art6Switch.key < d.key) ∧
    ¬ (d.key ≤ art6Switch.key ∧ art6Switch.key < d.key)
  omega

inductive Fallback | returnToOrigin | kennel
  deriving DecidableEq, Repr

/-- Source: DL 314/2003 [corpo] art. 6 n.º 7 (vigor 1900-01-01). If a condition is not met, the keeper
chooses immediate return or lodging (at their expense) in a kennel/cattery; the kennel stay lasts at
least 6 months or until the animal leaves the country: the earliest release (in months) is 6, or the
departure month if earlier. -/
def art6KennelMinMonths (departureMonth : Option Nat) : Nat :=
  match departureMonth with
  | some m => min m 6
  | none => 6

/-- Source: DL 314/2003 [corpo] art. 6 n.º 8 (vigor 1900-01-01). Slaughter without compensation is
available to the national authority when the animal is suspected of rabies or another transmissible
zoonosis (judgment input). -/
def art6SlaughterNoCompensation (suspectRabiesOrZoonosis authorityDecides : Bool) : Bool :=
  suspectRabiesOrZoonosis && authorityDecides

/-! ## Art. 9 — captured animals -/

/-- Source: DL 314/2003 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Minimum stay in the municipal kennel
(days). -/
def art9MinStay : Nat := 8

/-- Source: DL 314/2003 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Return to the keeper: identified,
compulsory prophylaxis for the current year done, housing conditions assured, responsibility term signed;
and (n.º 1, literal reading) the 8-day minimum stay elapsed. -/
def art9ReturnToKeeper (daysHeld : Nat) (identified prophylaxis housing term : Bool) : Bool :=
  decide (art9MinStay ≤ daysHeld) && identified && prophylaxis && housing && term

/-- Source: DL 314/2003 [corpo] art. 9 n.º 5 (vigor 1900-01-01). The câmara may dispose freely of the
animal (cession, or painless slaughter by the municipal vet) when expenses/coimas are unpaid, or the n.º 3
conditions are unmet, or no claim was made in time — after the 8-day minimum stay of n.º 1. -/
def art9FreeDisposal (daysHeld : Nat) (paid n3Met claimedInTime : Bool) : Bool :=
  decide (art9MinStay ≤ daysHeld) && (!paid || !n3Met || !claimedInTime)

/-- A keeper who meets every n.º 3 condition and claims in time can still lose the animal for not
paying (n.º 5 with n.º 2). -/
theorem art9_unpaid_disposable (d : Nat) (h : 8 ≤ d) :
    art9ReturnToKeeper d true true true true = true ∧ art9FreeDisposal d false true true = true := by
  simp [art9ReturnToKeeper, art9FreeDisposal, art9MinStay]; omega

/-- No exit at all before day 8. -/
theorem art9_no_exit_before_8 (d : Nat) (h : d < 8) (a b c e p q r : Bool) :
    art9ReturnToKeeper d a b c e = false ∧ art9FreeDisposal d p q r = false := by
  simp [art9ReturnToKeeper, art9FreeDisposal, art9MinStay]; omega

/-! ## Art. 10 — DGV capture and elimination -/

/-- Source: DL 314/2003 [corpo] art. 10 n.º 1 (vigor 1900-01-01). DGV may order capture or elimination
only when art. 8 n.º 1 capture is not feasible, with prior notice through the DRA and public edicts at
least 8 days before. -/
def art10MayOrder (art8CaptureFeasible : Bool) (noticeDate actionDate : Date)
    (viaDRAandEdicts : Bool) : Bool :=
  !art8CaptureFeasible && viaDRAandEdicts && decide (noticeDate.toDays + 8 ≤ actionDate.toDays)

/-! ## Art. 14 — coimas -/

inductive Decider | presidenteJunta | directorGeralVet
  deriving DecidableEq, Repr

inductive Offence
  | n1a_noLicence | n1b_noMuzzleOrLeash | n1c_noCollar
  | n2_noRegistration
  | n3a_noRabiesVacc | n3b_otherZoonoses | n3c_housing | n3d_showNoAuth | n3e_showParticipation
  | n3f_trade | n3g_entry
  deriving DecidableEq, Repr

def Offence.paragraph : Offence → Nat
  | .n1a_noLicence | .n1b_noMuzzleOrLeash | .n1c_noCollar => 1
  | .n2_noRegistration => 2
  | _ => 3

def allOffences : List Offence :=
  [.n1a_noLicence, .n1b_noMuzzleOrLeash, .n1c_noCollar, .n2_noRegistration, .n3a_noRabiesVacc,
   .n3b_otherZoonoses, .n3c_housing, .n3d_showNoAuth, .n3e_showParticipation, .n3f_trade, .n3g_entry]

/-- Source: DL 314/2003 [corpo] art. 14 n.º 1 (vigor 2019-08-13); also n.ºs 2–3. Who decides:
president of the junta de freguesia for n.ºs 1–2, director-general of Veterinary for n.º 3. -/
def decider (o : Offence) : Decider :=
  if o.paragraph = 3 then .directorGeralVet else .presidenteJunta

/-- Source: DL 314/2003 [corpo] art. 14 n.º 1 (vigor 2019-08-13); also n.ºs 2–3. Minimum (cents):
25 € in n.º 1, 50 € in n.ºs 2 and 3, for natural and legal persons alike. -/
def coimaMin (o : Offence) : Nat := if o.paragraph = 1 then 2500 else 5000

/-- Source: DL 314/2003 [corpo] art. 14 n.º 1 (vigor 2019-08-13); also n.ºs 2–3. Maximum (cents):
3 740 € natural person, 44 890 € legal person. -/
def coimaMax (legal : Bool) (_o : Offence) : Nat := if legal then 4489000 else 374000

/-- Source: DL 314/2003 [corpo] art. 14 n.º 4 (vigor 2019-08-13). Negligence and attempt always
punished; negligence capped at half the maximum (RGCO art. 17 n.º 4, frames do not distinguish).
Admissible coima `c` for an offence. -/
def coimaAdmissible (legal negligent : Bool) (o : Offence) (c : Nat) : Prop :=
  coimaMin o ≤ c ∧ (if negligent then Law.Coimas.n4Allows (coimaMax legal o) c else c ≤ coimaMax legal o)

/-- All maxima stay within the RGCO art. 17 default maxima; all minima exceed the RGCO minimum. -/
theorem art14_within_rgco : ∀ o ∈ allOffences, ∀ legal ∈ [false, true],
    coimaMax legal o ≤ (if legal then Law.Coimas.rgcoMaxLeg else Law.Coimas.rgcoMaxNat) ∧
    Law.Coimas.rgcoMinNat < coimaMin o := by decide

/-- Even for negligence the frame is non-empty: the minimum is admissible for every offence. -/
theorem art14_neg_frame_nonempty (legal : Bool) (o : Offence) :
    coimaAdmissible legal true o (coimaMin o) := by
  unfold coimaAdmissible coimaMin coimaMax Law.Coimas.n4Allows
  cases legal <;> split <;> simp

/-! ## Art. 15 — accessory sanctions -/

inductive Accessory | a_forfeiture | b_profession | c_subsidy | d_fairs | e_closure | f_suspension
  deriving DecidableEq, Repr

/-- Source: DL 314/2003 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Maximum duration (months) from the
final decision: 24 for b)–f); forfeiture a) has no duration. Applying any sanction (n.º 1) depends on
gravity and fault (judgment input). -/
def accessoryMaxMonths : Accessory → Option Nat
  | .a_forfeiture => none
  | _ => some 24

/-- Source: DL 314/2003 [corpo] art. 15 n.º 2 (vigor 1900-01-01). A sanction of `k` months imposed by
a final decision on `final` is lawful iff gravity/fault justify it and `k` ≤ its cap; it ends on
`final + k months`. -/
def accessoryLawful (justified : Bool) (s : Accessory) (k : Nat) : Bool :=
  justified && match accessoryMaxMonths s with
    | none => true
    | some cap => decide (k ≤ cap)

def accessoryEnd (final : Date) (k : Nat) : Date := addMonths final k

/-! ## Art. 16 — instruction and proceeds -/

inductive Body | levyingEntity | instructingEntity | applyingEntity | state
  deriving DecidableEq, Repr

/-- Source: DL 314/2003 [corpo] art. 16 n.º 1 (vigor 2019-08-13); also n.º 2. Instructing body: junta de
freguesia for n.ºs 1–2 offences, DRA for n.º 3. -/
def instructs (o : Offence) : String := if o.paragraph = 3 then "DRA" else "junta de freguesia"

/-- Source: DL 314/2003 [corpo] art. 16 n.º 3 (vigor 2019-08-13); also n.º 4. Share of the proceeds
(milli-percent): n.ºs 1–2 offences 10 % levying / 90 % instructing; n.º 3 offences 10 % levying,
10 % instructing, 20 % applying, 60 % State. -/
def share (o : Offence) : Body → Rate
  | .levyingEntity => 10000
  | .instructingEntity => if o.paragraph = 3 then 10000 else 90000
  | .applyingEntity => if o.paragraph = 3 then 20000 else 0
  | .state => if o.paragraph = 3 then 60000 else 0

/-- Amount going to a body, exact (10⁻⁵ cent). -/
def proceeds (o : Offence) (coima : Cents) (b : Body) : Int := scaled coima (share o b)

theorem art16_split_total : ∀ o ∈ allOffences,
    share o .levyingEntity + share o .instructingEntity + share o .applyingEntity + share o .state
      = 100000 := by decide

/-- The four parts always add up to the coima (no remainder unallocated). -/
theorem art16_proceeds_total (o : Offence) (c : Cents) :
    proceeds o c .levyingEntity + proceeds o c .instructingEntity + proceeds o c .applyingEntity
      + proceeds o c .state = scaled c 100000 := by
  unfold proceeds scaled share
  by_cases h : o.paragraph = 3 <;> simp only [h, if_true, if_false] <;> rw [← Int.mul_add, ← Int.mul_add, ← Int.mul_add] <;> rfl

end Law.Acts.DL_314_2003.P007
