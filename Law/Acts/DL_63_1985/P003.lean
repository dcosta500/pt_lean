import Law.Common

/-!
# DL 63/1985 (Código do Direito de Autor e dos Direitos Conexos), batch 003

## Formalized (ctx `anexo`)
arts. 219 (actos preparatórios) and 224 (tutela penal of electronic rights-management information).

## Modelling choices and readings
* Sentences are `Sentence.prison months` or `Sentence.fine days`. "pena de prisão até 6 meses ou com pena de multa até
  20 dias" is read as two alternative penalties (a court imposes one of them, not both), each bounded above; there is
  no lower bound in the text (the general minimums of the Código Penal are outside the batch). Prison is counted in
  months, fine in days (dias de multa).
* Art. 219: the offender is anyone "não estando autorizado" who does one of the listed acts (fabrico, importação,
  distribuição, venda, aluguer, publicidade para venda ou aluguer, posse para fins comerciais, or a prestação de
  serviços) with respect to devices, products, components or services meeting at least one of a), b), c). "para fins
  comerciais" qualifies only the possession (the other acts are listed without it): this is a reading. The three
  alternatives a)-c) are joined by "ou", so any one suffices.
* Art. 224 n.º 1: the unauthorised person must act "intencionalmente, sabendo ou tendo motivos razoáveis para o
  saber"; this is read as intent in the act plus a mental element satisfied by actual knowledge or by reasonable
  grounds to know (two Bool inputs, either one suffices). Alínea b) additionally requires that the offender knows that
  the act causes, allows, facilitates or conceals an infringement of intellectual property rights ("sabendo que em
  qualquer das situações indicadas está a provocar...": actual knowledge only, no "motivos razoáveis" there), and that the
  protected work had its information removed or altered without authorisation. Whether the rights-management
  information was removed "sem autorização" in b) is a Bool input.
* Art. 224 n.º 2: attempt is punishable only with a fine of up to 25 days; prison is not available for attempt.
  Whether the act reached the stage of an attempt (as opposed to preparation) is judgment and is an input.

## Findings
None.

## Left out
Which devices are "medida eficaz de carácter tecnológico" (defined elsewhere); the definition of "informação para a
gestão electrónica de direitos"; the lower bounds and conversion of fines (Código Penal).
-/

namespace Law.Acts.DL_63_1985.P003

/-- A sentence: months of prison or days of fine. -/
inductive Sentence where
  | prison (months : Nat)
  | fine (days : Nat)
  deriving DecidableEq, Repr

/-- Upper bounds of an alternative penalty frame; `none` means that penalty is unavailable. -/
structure Frame where
  maxPrisonMonths : Option Nat
  maxFineDays : Option Nat
  deriving DecidableEq, Repr

/-- A sentence is within a frame if it is the available kind of penalty and does not exceed its bound. -/
def Frame.admits (f : Frame) : Sentence → Bool
  | .prison m => match f.maxPrisonMonths with | some k => decide (m ≤ k) | none => false
  | .fine d => match f.maxFineDays with | some k => decide (d ≤ k) | none => false

/-! ## Art. 219.º — Actos preparatórios -/

/-- The acts of art. 219 (the list before "dispositivos, produtos ou componentes ou ainda ... prestações de serviços"). -/
inductive PrepAct where
  | manufacture | importation | distribution | sale | rental | advertisingForSaleOrRental
  | possession (commercialPurpose : Bool)
  | serviceProvision
  deriving DecidableEq, Repr

/-- Whether the act is one of those listed; possession counts only "para fins comerciais". -/
def PrepAct.listed : PrepAct → Bool
  | .possession c => c
  | _ => true

/-- Source: DL 63/1985 [anexo] art. 219 (vigor 2004-09-23). Elements of the offence of actos preparatórios: unauthorised
person, a listed act, and at least one of alíneas a), b), c) about the device, product, component or service. -/
def actoPreparatorio (authorized : Bool) (act : PrepAct)
    (promotedToCircumvent limitedCommercialPurpose designedToCircumvent : Bool) : Bool :=
  !authorized && act.listed && (promotedToCircumvent || limitedCommercialPurpose || designedToCircumvent)

/-- Source: DL 63/1985 [anexo] art. 219 (vigor 2004-09-23). Penalty frame: prison up to 6 months or fine up to 20 days. -/
def frame219 : Frame := { maxPrisonMonths := some 6, maxFineDays := some 20 }

/-! ## Art. 224.º — Tutela penal -/

/-- Source: DL 63/1985 [anexo] art. 224 n.º 1 (vigor 2004-09-23). Elements of the offence: unauthorised, intentional, and
(knowledge or reasonable grounds to know), plus a) removal/alteration of rights-management information, or b)
distribution etc. of works whose information was removed/altered without authorisation, knowing that this causes,
allows, facilitates or conceals an infringement. -/
def tutelaPenal (authorized intentional knows reasonableGroundsToKnow : Bool)
    (removedOrAltered : Bool)
    (distributesWorkWithInfoRemoved infoRemovedWithoutAuthorization knowsInfringement : Bool) : Bool :=
  !authorized && intentional && (knows || reasonableGroundsToKnow) &&
    (removedOrAltered ||
      (distributesWorkWithInfoRemoved && infoRemovedWithoutAuthorization && knowsInfringement))

/-- Source: DL 63/1985 [anexo] art. 224 n.º 1 (vigor 2004-09-23). Penalty frame: prison up to 1 year (12 months) or fine up to 100 days. -/
def frame224 : Frame := { maxPrisonMonths := some 12, maxFineDays := some 100 }

/-- Source: DL 63/1985 [anexo] art. 224 n.º 2 (vigor 2004-09-23). Attempt is punishable with fine up to 25 days only. -/
def frame224Attempt : Frame := { maxPrisonMonths := none, maxFineDays := some 25 }

/-- Source: DL 63/1985 [anexo] art. 224 n.º 2 (vigor 2004-09-23). Whether the conduct is punishable: the consummated
offence, or an attempt of it (the attempt being the judgment input `isAttempt`). -/
def punishable224 (consummated isAttempt : Bool) : Bool := consummated || isAttempt

/-- Frame that applies under art. 224: the attempt frame when only attempted. -/
def applicableFrame224 (consummated : Bool) : Frame := if consummated then frame224 else frame224Attempt

/-! ## Theorems -/

/-- Any one of a), b), c) suffices for art. 219, and authorisation excludes the offence. -/
theorem art219_alternatives_suffice (act : PrepAct) (h : act.listed = true) :
    actoPreparatorio false act true false false = true ∧ actoPreparatorio false act false true false = true ∧
    actoPreparatorio false act false false true = true ∧ actoPreparatorio false act false false false = false := by
  simp [actoPreparatorio, h]

/-- Possession without commercial purpose is never an art. 219 offence, whatever the device. -/
theorem art219_private_possession_not_offence (auth a b c : Bool) :
    actoPreparatorio auth (.possession false) a b c = false := by
  simp [actoPreparatorio, PrepAct.listed]

/-- Art. 219: a 6-month prison term is admitted, 7 months is not; 20 fine days admitted, 21 not. -/
theorem art219_frame_boundaries :
    frame219.admits (.prison 6) = true ∧ frame219.admits (.prison 7) = false ∧
    frame219.admits (.fine 20) = true ∧ frame219.admits (.fine 21) = false := by decide

/-- Art. 224 n.º 2: an attempt can never be punished with prison, and its fine cap is a quarter of the consummated one. -/
theorem attempt_never_prison (m : Nat) : frame224Attempt.admits (.prison m) = false := by
  simp [frame224Attempt, Frame.admits]

/-- Every sentence admitted for the attempt is admitted for the consummated offence (attempt is never punished harder). -/
theorem attempt_milder (s : Sentence) (h : frame224Attempt.admits s = true) : frame224.admits s = true := by
  cases s with
  | prison m => simp [frame224Attempt, Frame.admits] at h
  | fine d =>
    simp [frame224Attempt, frame224, Frame.admits] at h ⊢
    omega

/-- Art. 224 n.º 1 b): without actual knowledge of the infringement, distributing works stripped of information is not
the offence, even with reasonable grounds to know (the "motivos razoáveis" only reach the general element). -/
theorem art224_b_needs_actual_knowledge :
    tutelaPenal false true false true false true true false = false := by decide

/-- Art. 224 n.º 1: with a) the stripping itself, reasonable grounds to know suffice (no knowledge needed). -/
theorem art224_a_reasonable_grounds_suffice :
    tutelaPenal false true false true true false false false = true := by decide

end Law.Acts.DL_63_1985.P003
