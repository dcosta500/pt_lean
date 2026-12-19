import Law.Common
import Law.Coimas.Frames

/-!
# DL 245/1999 (official controls of animal feed), articles 2-7, 18, 20-22

## Articles formalized
* 2 q), r): mineral feed (complementary feed, mainly minerals, at least 40 % total ash) and the 12 % moisture
  reference of the daily ration; the classification complete / complementary / mineral of o)-q).
* 3 (intra-Community operators/receivers) and 4 (third-country importers): registration within 60 days of the
  entry into force of the decree or of the start of activity (n.º 2); arrival notice at least 48 hours ahead
  (n.º 3), to the DGV (art. 3) or to the DGAIEC (art. 4).
* 5, 6, 7: annual return to the DGV by 15 February on the previous calendar year (manufacture, intra-Community
  trade, third-country imports), with the content items of each alínea as a checklist per product category.
* 18 n.º 1: national control programme drawn up by the DGV by 1 October of each year.
* 20: the contra-ordenações (which provisions, subsidiarity to DL 28/84) and the coima frame
  249,40 € - 3 740,98 € / 44 891,81 €; negligence and attempt always punishable (n.º 2).
* 21: accessory sanctions; the two-year ceiling for b)-g) counted from the trânsito em julgado (n.º 2).
* 22 n.º 3: distribution of coima proceeds 10 / 10 / 20 / 60 %.

## Modelling choices and readings
* Dates use `Law.Date`; time-of-day deadlines (48 hours) use hours on an arbitrary common clock (`Nat`).
* Art. 3 / 4 n.º 2: "a contar da data de entrada em vigor do presente diploma ou do início da sua actividade" is
  read as: from entry into force for operators already active then, otherwise from the start of activity, i.e. from
  the later of the two dates. The article does not say how the 60 days are counted; calendar days are used
  (`Date.addDays`), and the entry-into-force date is a parameter (not stated in the batch text).
* Arts. 5-7 and 18: "até 15 de Fevereiro de cada ano" / "até 1 de Outubro de cada ano" are read inclusively.
  Art. 18 does not say which year's programme is due on 1 October; only the date is encoded.
* Art. 20: whether the facts are punishable under DL 28/84 (not read) is a `Bool` input. The minimum 249,40 €
  applies to both natural and legal persons. Art. 20 does not distinguish the maximum for negligence, so
  RGCO art. 17 n.º 4 (read in this session, reused from `Law.Coimas.Frames`) halves it: `negligentAllows`.
* Art. 21 n.º 1 "consoante a gravidade ... e a culpa" is judgment; only the duration ceiling of n.º 2 is
  decidable. Durations are in days with a `twoY` parameter (the day length of the two years from the start).
* Art. 22 n.º 3: shares in milli-percent; the statute fixes no rounding, so amounts are kept exact (10⁻⁵ cent).

## Notes (not findings)
* Art. 2 f) abbreviates the Direcção-Geral de Veterinária as "(DEV)"; arts. 3 ff. use "DGV". Harmless slip.
* Art. 20 n.º 1 sanctions art. 3 n.ºs 2-3 and art. 4 n.ºs 2-3 but not the n.º 1 registration duty as such; since
  n.º 2 is where the registration is actually required, nothing is lost.
* Art. 20's maxima are the RGCO art. 17 n.ºs 1-2 default maxima (`art20_max_eq_rgco`); the 249,40 € minimum is
  the euro rounding of 50 000$00 (`art20_min_from_pte`).
* Art. 22 n.ºs 1-2: DGV applies the coimas, the regional directorate (DRA) instructs; if the entity that levied the
  auto also instructs, it collects both shares (20 %).

## Findings
None.

## Left out
* Art. 2 a)-p): the remaining definitions turn on qualitative facts; they are inputs where used.
* Arts. 3 n.º 2 a)-f) / 4 n.º 2 a)-f): the form content is a checklist of identification items (encoded as a count).
* Art. 18 n.º 2 (content of the programme: judgment).
-/

namespace Law.Acts.DL_245_1999.P007

open Law

/-! ## Art. 2 — definitions with thresholds -/

/-- Source: DL 245/1999 [decreto] art. 2 q) (vigor 2002-11-09). Minimum total ash of a mineral feed: 40 %
(milli-percent). -/
def mineralAshMin : Rate := 40000

/-- Source: DL 245/1999 [decreto] art. 2 r) (vigor 2002-11-09). Reference moisture content of the daily ration:
12 % (milli-percent). -/
def dailyRationMoisture : Rate := 12000

/-- A mixture of feed materials as relevant to art. 2 n)-q). Judgment facts are inputs. -/
structure Mixture where
  /-- n): mixture of feed materials, with or without additives, for oral feeding. -/
  compound : Bool
  /-- o): its composition suffices for the daily ration. -/
  sufficientForRation : Bool
  /-- p): contains high levels of certain substances. -/
  highContent : Bool
  /-- q): consists mainly of minerals. -/
  mainlyMinerals : Bool
  /-- total ash, milli-percent. -/
  ash : Rate

/-- Source: DL 245/1999 [decreto] art. 2 o) (vigor 2002-11-09). Complete feed. -/
def isComplete (x : Mixture) : Bool := x.compound && x.sufficientForRation

/-- Source: DL 245/1999 [decreto] art. 2 p) (vigor 2002-11-09). Complementary feed: high levels of certain
substances, not sufficient for the daily ration on its own. -/
def isComplementary (x : Mixture) : Bool := x.compound && x.highContent && !x.sufficientForRation

/-- Source: DL 245/1999 [decreto] art. 2 q) (vigor 2002-11-09). Mineral feed: complementary, mainly minerals,
"contendo, pelo menos, 40% de cinza total". -/
def isMineral (x : Mixture) : Bool :=
  isComplementary x && x.mainlyMinerals && decide (mineralAshMin ≤ x.ash)

/-- Complete and complementary feeds are disjoint, so a mineral feed is never complete. -/
theorem mineral_not_complete (x : Mixture) : isMineral x = true → isComplete x = false := by
  cases x; simp [isMineral, isComplementary, isComplete]; intros; simp_all

/-- Raising the ash content never removes the mineral classification (40 % is a floor). -/
theorem mineral_mono_ash (x : Mixture) (a : Rate) (h : x.ash ≤ a) :
    isMineral x = true → isMineral { x with ash := a } = true := by
  cases x
  simp only [isMineral, isComplementary, mineralAshMin, Bool.and_eq_true, decide_eq_true_eq] at *
  exact fun ⟨h1, h2⟩ => ⟨h1, Int.le_trans h2 h⟩

/-! ## Arts. 3 and 4 — registration and arrival notice -/

/-- Which regime: intra-Community receipt (art. 3, notice to DGV) or third-country import (art. 4, notice to
DGAIEC). -/
inductive Regime | intraEU | thirdCountry
  deriving DecidableEq, Repr

/-- Authority to which the arrival notice of n.º 3 is given. -/
inductive Authority | DGV | DGAIEC
  deriving DecidableEq, Repr

/-- Source: DL 245/1999 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Intra-Community arrivals are notified to the DGV.
Source: DL 245/1999 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Third-country arrivals are notified to the DGAIEC. -/
def noticeAuthority : Regime → Authority
  | .intraEU => .DGV
  | .thirdCountry => .DGAIEC

/-- Source: DL 245/1999 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Registration period: 60 days.
Source: DL 245/1999 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Same 60 days for importers. -/
def registrationDays : Nat := 60

/-- Start of the registration period: entry into force for operators already active, otherwise start of activity
(the later of the two). -/
def registrationStart (entryIntoForce activityStart : Date) : Date :=
  if activityStart ≤ entryIntoForce then entryIntoForce else activityStart

/-- Source: DL 245/1999 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Last day to file the registration (calendar days).
Source: DL 245/1999 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Same for third-country importers. -/
def registrationDeadline (entryIntoForce activityStart : Date) : Date :=
  (registrationStart entryIntoForce activityStart).addDays registrationDays

/-- Number of identification items of n.º 2 a)-f) (name, seat, legal nature, NIPC/NIF, storage places,
persons responsible). -/
def registrationItems : Nat := 6

/-- Source: DL 245/1999 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Timely and complete registration.
Source: DL 245/1999 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Same for importers. -/
def registrationOk (entryIntoForce activityStart filed : Date) (itemsGiven : Nat) : Bool :=
  decide (filed.toDays ≤ (registrationDeadline entryIntoForce activityStart).toDays) &&
  decide (registrationItems ≤ itemsGiven)

/-- Source: DL 245/1999 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Minimum advance of the arrival notice: 48 hours.
Source: DL 245/1999 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Same 48 hours for importers. -/
def noticeHours : Nat := 48

/-- Source: DL 245/1999 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Notice given at hour `t`, arrival at hour `a`,
to authority `to`: compliant iff at least 48 h before and to the right authority.
Source: DL 245/1999 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Same for third-country imports (DGAIEC). -/
def noticeOk (r : Regime) (to : Authority) (t a : Nat) : Bool :=
  decide (to = noticeAuthority r) && decide (t + noticeHours ≤ a)

/-- A notice given to the DGV for a third-country import does not satisfy art. 4 n.º 3, whatever its timing. -/
theorem import_notice_to_dgv_fails (t a : Nat) : noticeOk .thirdCountry .DGV t a = false := by
  simp [noticeOk, noticeAuthority]

/-- An operator already active at entry into force has the same deadline whenever it started. -/
theorem registration_existing_operator (e s : Date) (h : s ≤ e) :
    registrationDeadline e s = e.addDays 60 := by
  simp [registrationDeadline, registrationStart, h, registrationDays]

/-! ## Arts. 5-7 — annual returns -/

/-- Source: DL 245/1999 [decreto] art. 5 (vigor 1900-01-01). Annual return on manufacture of year `y`: by
15 February of `y + 1`.
Source: DL 245/1999 [decreto] art. 6 (vigor 1900-01-01). Same date for intra-Community trade of year `y`.
Source: DL 245/1999 [decreto] art. 7 (vigor 1900-01-01). Same date for third-country imports of year `y`. -/
def annualReturnDeadline (y : Nat) : Date := ⟨y + 1, 2, 15⟩

/-- Which return. -/
inductive ReturnKind | manufacture | intraEU | imports
  deriving DecidableEq, Repr

/-- Product categories of the alíneas. -/
inductive Product | additive | premix | protein | feedMaterial | compound
  deriving DecidableEq, Repr

/-- Data items asked for. -/
inductive Item | name | brand | quantity | compositionOrInputs | species
  deriving DecidableEq, Repr

/-- Source: DL 245/1999 [decreto] art. 5 a)-d) (vigor 1900-01-01). Items for manufacturers (no feed materials).
Source: DL 245/1999 [decreto] art. 6 a)-e) (vigor 1900-01-01). Items for intra-Community operators.
Source: DL 245/1999 [decreto] art. 7 a)-e) (vigor 1900-01-01). Items for importers.
`none` = the category is not reported in that return. -/
def requiredItems : ReturnKind → Product → Option (List Item)
  | .manufacture, .additive => some [.name, .brand, .quantity]
  | .manufacture, .premix => some [.quantity, .compositionOrInputs, .brand, .species]
  | .manufacture, .protein => some [.name, .brand, .quantity]
  | .manufacture, .feedMaterial => none
  | .manufacture, .compound => some [.compositionOrInputs, .quantity, .brand, .species]
  | _, .additive => some [.name, .brand, .quantity]
  | _, .premix => some [.quantity, .compositionOrInputs, .brand, .species]
  | _, .protein => some [.name, .brand, .quantity]
  | _, .feedMaterial => some [.name, .quantity]
  | _, .compound => some [.quantity, .brand, .species]

/-- Source: DL 245/1999 [decreto] art. 5 (vigor 1900-01-01). Return for year `y` filed on `d` with items `given`
for product `p` is compliant.
Source: DL 245/1999 [decreto] art. 6 (vigor 1900-01-01). Same test.
Source: DL 245/1999 [decreto] art. 7 (vigor 1900-01-01). Same test. -/
def returnOk (k : ReturnKind) (p : Product) (y : Nat) (d : Date) (given : List Item) : Bool :=
  decide (d ≤ annualReturnDeadline y) &&
  match requiredItems k p with
  | none => true
  | some req => req.all (fun i => given.contains i)

/-- Arts. 6 and 7 ask for exactly the same items: the two returns differ only in the trade they cover. -/
theorem art6_eq_art7 (p : Product) : requiredItems .intraEU p = requiredItems .imports p := by
  cases p <;> rfl

/-! ## Art. 18 — national control programme -/

/-- Source: DL 245/1999 [decreto] art. 18 n.º 1 (vigor 2002-11-09). The DGV draws up the national control
programme by 1 October of each year. -/
def programmeDeadline (y : Nat) : Date := ⟨y, 10, 1⟩

/-- Source: DL 245/1999 [decreto] art. 18 n.º 1 (vigor 2002-11-09). Programme for year-cycle `y` adopted on `d`
in time. -/
def programmeOnTime (y : Nat) (d : Date) : Bool := decide (d ≤ programmeDeadline y)

/-! ## Art. 20 — contra-ordenações and coima frame -/

/-- The provisions whose breach art. 20 n.º 1 lists. -/
inductive Provision
  | art3n1 | art3n2 | art3n3 | art4n1 | art4n2 | art4n3 | art5 | art6 | art7 | art9n2 | other
  deriving DecidableEq, Repr

/-- Source: DL 245/1999 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Provisions whose breach is a contra-ordenação
(arts. 3 n.ºs 2-3, 4 n.ºs 2-3, 5, 6, 7, 9 n.º 2). -/
def listed : Provision → Bool
  | .art3n2 | .art3n3 | .art4n2 | .art4n3 | .art5 | .art6 | .art7 | .art9n2 => true
  | _ => false

/-- Source: DL 245/1999 [decreto] art. 20 n.º 1 (vigor 1900-01-01). A contra-ordenação "sempre que não sejam
puníveis nos termos do Decreto-Lei n.º 28/84" (that punishability is an input). -/
def isContraOrdenacao (p : Provision) (punishableUnderDL28_84 : Bool) : Bool :=
  listed p && !punishableUnderDL28_84

/-- Source: DL 245/1999 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Minimum coima 249,40 € (cents), both persons. -/
def coimaMin : Nat := 24940
/-- Source: DL 245/1999 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Maximum, natural person: 3 740,98 €. -/
def coimaMaxNat : Nat := 374098
/-- Source: DL 245/1999 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Maximum, legal person: 44 891,81 €. -/
def coimaMaxLeg : Nat := 4489181

/-- Source: DL 245/1999 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Maximum by kind of agent. -/
def coimaMax (legal : Bool) : Nat := if legal then coimaMaxLeg else coimaMaxNat

/-- Source: DL 245/1999 [decreto] art. 20 n.º 1 (vigor 1900-01-01). A coima `c` (cents) is within the frame
(intentional conduct). -/
def dolusAllows (legal : Bool) (c : Nat) : Prop := coimaMin ≤ c ∧ c ≤ coimaMax legal

/-- Source: DL 245/1999 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Negligence is always punishable; art. 20 does
not distinguish its maximum, so RGCO art. 17 n.º 4 caps it at half the maximum (`Law.Coimas.n4Allows`). -/
def negligentAllows (legal : Bool) (c : Nat) : Prop := coimaMin ≤ c ∧ Law.Coimas.n4Allows (coimaMax legal) c

/-- The maxima coincide with the RGCO art. 17 n.ºs 1-2 defaults. -/
theorem art20_max_eq_rgco : coimaMaxNat = Law.Coimas.rgcoMaxNat ∧ coimaMaxLeg = Law.Coimas.rgcoMaxLeg := by
  decide

/-- 249,40 € is the cent-rounding of 50 000$00 (and the maxima of 750 000$00 / 9 000 000$00). -/
theorem art20_min_from_pte :
    Law.Coimas.roundsFromPTE coimaMin 50000 ∧ Law.Coimas.roundsFromPTE coimaMaxNat 750000 ∧
    Law.Coimas.roundsFromPTE coimaMaxLeg 9000000 := by decide

/-- Even after RGCO halving, the negligence frame is non-empty for both kinds of agent: half the
natural-person maximum (1 870,49 €) is still above the 249,40 € minimum. -/
theorem negligence_frame_nonempty (legal : Bool) : negligentAllows legal coimaMin := by
  cases legal <;> simp [negligentAllows, Law.Coimas.n4Allows, coimaMax, coimaMin, coimaMaxLeg, coimaMaxNat]

/-- Negligent coimas are a sub-frame of the intentional ones. -/
theorem negligent_sub_dolus (legal : Bool) (c : Nat) : negligentAllows legal c → dolusAllows legal c := by
  cases legal <;> simp [negligentAllows, dolusAllows, Law.Coimas.n4Allows, coimaMax, coimaMin,
    coimaMaxLeg, coimaMaxNat] <;> omega

/-- Breach of the bare registration duty of n.º 1 (as opposed to n.º 2) is not itself listed. -/
theorem art3n1_not_listed (b : Bool) : isContraOrdenacao .art3n1 b = false := rfl

/-! ## Art. 21 — accessory sanctions -/

/-- Accessory sanctions of n.º 1 a)-g). -/
inductive Accessory
  | lossOfObjects | professionBan | subsidyLoss | fairsBan | tendersBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 245/1999 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Sanctions b) onwards last at most two years
from the trânsito em julgado; a) (loss of objects) has no duration. `twoY` = day length of the two years. -/
def durationOk (s : Accessory) (twoY days : Nat) : Bool :=
  match s with
  | .lossOfObjects => true
  | _ => decide (days ≤ twoY)

/-- Source: DL 245/1999 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Accessory sanctions are applied "simultaneamente
com a coima": only when a coima is imposed, and on the judgment-based gravity/culpa assessment. -/
def accessoryAllowed (coimaImposed graveEnough : Bool) : Bool := coimaImposed && graveEnough

/-! ## Art. 22 — destination of the proceeds -/

/-- Recipients of n.º 3 a)-d). -/
inductive Recipient | levied | instructed | applied | state
  deriving DecidableEq, Repr

/-- Source: DL 245/1999 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Shares in milli-percent: 10 / 10 / 20 / 60 %. -/
def share : Recipient → Rate
  | .levied => 10000
  | .instructed => 10000
  | .applied => 20000
  | .state => 60000

/-- Source: DL 245/1999 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Amount (10⁻⁵ cent, exact) for recipient `r`
of a collected coima `x` cents. -/
def amountFor (x : Cents) (r : Recipient) : Int := scaled x (share r)

/-- The four shares exhaust the proceeds exactly (no remainder, no over-allocation). -/
theorem shares_exhaust (x : Cents) :
    amountFor x .levied + amountFor x .instructed + amountFor x .applied + amountFor x .state
      = scaled x 100000 := by
  simp only [amountFor, scaled, share]; omega

/-- Source: DL 245/1999 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Share of one entity that plays several roles
(e.g. levies the auto and instructs the process): the sum of its role shares. -/
def entityShare (roles : List Recipient) : Rate := (roles.eraseDups.map share).foldl (· + ·) 0

end Law.Acts.DL_245_1999.P007
