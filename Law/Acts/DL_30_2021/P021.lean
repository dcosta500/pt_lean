import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Counting

/-!
# DL 30/2021 (geological resources) — arts. 70, 72, 73, 78

All text read from `data/dre.sqlite3` (`DL 30/2021 [decreto]`).

## Formalized
* art. 70 n.ºs 1–4: classification of the environmental offences (muito grave: n.º 1 a)–b); grave:
  n.º 2 a)–c)), punished under the Lei 50/2006 frames (`Law.Coimas.Ambiente.eff`, reused, not
  redefined); publicity possible only when the concrete coima exceeds half of the maximum of the
  applicable abstract frame (n.º 3); accessory sanctions only for these offences and when "adequadas"
  (judgment input, n.º 4).
* art. 72 n.ºs 1–2: split of the coimas of art. 69 (25/25/25/20/5 %) and, for art. 70, referral to
  Lei 50/2006 art. 73 (`Law.Coimas.Ambiente.split73`, reused).
* art. 73 n.ºs 1, 3: deadline of two years after entry into force for the Estratégia Nacional dos
  Recursos Geológicos; five-yearly revision, or earlier when the minister so determines.
* art. 78 n.ºs 1–3: transitional regime for existing contracts (governing regime, adaptation of
  existing concession contracts, lapse of suspended contracts unless exploitation resumes within
  18 months on an approved plano de lavra).

## Modelling choices
* Entry into force: art. 81 "no dia seguinte ao da sua publicação"; publication date 2021-05-07 is
  the DR date shown in the DB header of the act (DR n.º 89/2021, Série I de 2021-05-07). Month
  periods end per CC 279 c) (`Law.Prazos.addMonths`).
* "metade do montante máximo da coima abstrata aplicável" (art. 70 n.º 3) is read as half of the
  maximum of the frame actually applicable, i.e. after the Lei 50/2006 art. 23 / 26 / 23-B
  modifications (`Mods`); with no modification this is the art. 22 table maximum. Comparison done
  exactly in the sixth-cent units of `eff`.
* Art. 72 does not say how to round; shares truncated to the cent.

## Theorems
* `art70_never_leve`: art. 70 never produces a leve offence (consistent with Lei 50/2006 art. 38
  n.º 1, which allows publicity only for grave and muito grave offences).
* `art70_publicity_threshold_inside`: for every art. 70 offence, person, culpa and modification the
  publicity threshold (half the maximum) lies strictly above the frame minimum, so both outcomes are
  reachable: the minimum coima never allows publicity, the maximum always does.
* `split72_complete`, `split72_rounding`: the art. 72 n.º 1 shares add up to 100 %; truncation loses
  at most 4 cents per coima, and 4 cents are lost on 0,19 €.
* `strategy_due`, `lapse_deadline`: concrete dates 2023-05-08 and 2022-11-08.
* `art78_lapse_iff`: an affected contract escapes lapse exactly when exploitation resumes by the
  deadline on an approved plano de lavra; a resumption without approved plan does not save it.

## Notes (no findings)
* Art. 69 n.º 6 allows publicity of every art. 69 conviction (no threshold), while art. 70 n.º 3
  requires the half-maximum threshold: two different regimes, not a conflict.
* Art. 69 n.º 2 e) punishes "suspensão não autorizada da exploração"; art. 78 n.º 3 adds lapse for
  existing contracts in that situation: cumulative, not conflicting.

## Left out
* The objectives of the Strategy (art. 73 n.º 2) and the articulation with stakeholders: programmatic.
* Content of the accessory sanctions (Lei 50/2006 arts. 29 ff.) and of the publicity (art. 38 n.º 2).
-/

namespace Law.Acts.DL_30_2021.P021

open Law Law.Coimas.Ambiente

/-! ## Art. 70 — environmental offences -/

/-- The offences listed in art. 70 n.ºs 1–2. -/
inductive EnvOffence
  | noContract        -- n.º 1 a)
  | urgentMeasures58  -- n.º 1 b)
  | plan65            -- n.º 2 a)
  | closure66         -- n.º 2 b)
  | duties15fk        -- n.º 2 c)
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 70 n.º 1 a)–b), n.º 2 a)–c) (vigor 1900-01-01). Class of each
environmental offence, punished under the Lei-Quadro (Lei 50/2006). -/
def art70Class : EnvOffence → Grav
  | .noContract | .urgentMeasures58 => .mg
  | .plan65 | .closure66 | .duties15fk => .grave

def allOff : List EnvOffence := [.noContract, .urgentMeasures58, .plan65, .closure66, .duties15fk]

theorem mem_allOff (o : EnvOffence) : o ∈ allOff := by cases o <;> decide

/-- Source: DL 30/2021 [decreto] art. 70 n.º 3 (vigor 1900-01-01). Publicity of the conviction is
possible ("pode") only when the concrete coima (cents) exceeds half the maximum of the applicable
abstract frame (`eff`, in sixths of a cent). -/
def publicityAllowed (o : EnvOffence) (w : Who) (c : Cul) (m : Mods) (coima : Nat) : Bool :=
  decide ((eff (art70Class o) w c m).hi < 2 * (6 * coima))

/-- Source: DL 30/2021 [decreto] art. 70 n.º 4 (vigor 1900-01-01). Accessory sanctions may be added
to an art. 70 offence when the competent entity finds them "adequadas" (judgment input). -/
def accessoryAllowed (isArt70Offence adequate : Bool) : Bool := isArt70Offence && adequate

theorem art70_never_leve (o : EnvOffence) : art70Class o ≠ .leve := by cases o <;> decide

theorem art70_publicity_threshold_inside (o : EnvOffence) (w : Who) (c : Cul) (m : Mods) :
    publicityAllowed o w c m ((eff (art70Class o) w c m).lo / 6) = false ∧
    publicityAllowed o w c m ((eff (art70Class o) w c m).hi / 6) = true := by
  have hm := mem_allMods m
  cases o <;> cases w <;> cases c <;> simp only [allMods, List.mem_cons, List.not_mem_nil] at hm <;>
    rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | h <;>
    first | (exact absurd h (by simp)) | decide

/-! ## Art. 72 — destination of the coimas -/

/-- Source: DL 30/2021 [decreto] art. 72 n.º 1 (vigor 2022-01-13). Split of art. 69 coimas
(cents, truncated): Estado 25 %, municípios 25 %, DGEG 25 %, Fundo dos Recursos Geológicos 20 %,
entidade autuante 5 %. -/
def split72 (p : Nat) : List Nat := [p * 25 / 100, p * 25 / 100, p * 25 / 100, p * 20 / 100, p * 5 / 100]

/-- Source: DL 30/2021 [decreto] art. 72 n.º 2 (vigor 2022-01-13). Art. 70 coimas follow Lei 50/2006
art. 73; art. 69 coimas follow n.º 1. -/
def destination (envOffence : Bool) (p : Nat) : List Nat :=
  if envOffence then split73 p else split72 p

theorem split72_complete : 25 + 25 + 25 + 20 + 5 = (100 : Nat) := rfl

theorem split72_rounding (p : Nat) :
    (split72 p).sum ≤ p ∧ p ≤ (split72 p).sum + 4 ∧ (split72 19).sum + 4 = 19 := by
  simp only [split72, List.sum_cons, List.sum_nil]; omega

/-! ## Entry into force -/

/-- Source: DL 30/2021 [decreto] art. 81 (vigor 1900-01-01): "entra em vigor no dia seguinte ao da
sua publicação"; publication 2021-05-07 (DR n.º 89/2021, Série I, per the DB header). -/
def entry : Date := Date.addDays ⟨2021, 5, 7⟩ 1

/-! ## Art. 73 — national strategy -/

/-- Source: DL 30/2021 [decreto] art. 73 n.º 1 (vigor 2022-01-13). DGEG and LNEG present the
Strategy "no prazo de dois anos após a entrada em vigor". -/
def strategyDue : Date := Prazos.addMonths entry 24

/-- Source: DL 30/2021 [decreto] art. 73 n.º 3 (vigor 2022-01-13). Revision is due five years
("quinquenalmente") after the last approval, or on the date the minister determines, if earlier. -/
def nextRevision (lastApproval : Date) (ministerial : Option Date) : Date :=
  let q := Prazos.addMonths lastApproval 60
  match ministerial with
  | some d => if d < q then d else q
  | none => q

theorem strategy_due : strategyDue = ⟨2023, 5, 8⟩ := by decide

/-! ## Art. 78 — existing contracts -/

/-- Contract kinds relevant to art. 78. -/
inductive Contract
  | existingPrivative   -- existing contract (revelação or exploração)
  | newConcessionFromPP -- concession concluded after entry, stemming from an earlier P&P contract
  | newOther
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 78 n.º 1 (vigor 1900-01-01). `true` = governed by DL 30/2021:
existing contracts are not affected ("não prejudica"), but a concession concluded after entry into
force from a previous prospeção e pesquisa contract is. -/
def governedByNewLaw : Contract → Bool
  | .existingPrivative => false
  | .newConcessionFromPP | .newOther => true

/-- Source: DL 30/2021 [decreto] art. 78 n.º 2 (vigor 1900-01-01). An existing concession contract
must be adapted to the DL if it is amended on the concessionaire's initiative or through extension
of its term. -/
def mustAdapt (existingConcession amendedByConcessionaire extended : Bool) : Bool :=
  existingConcession && (amendedByConcessionaire || extended)

/-- Source: DL 30/2021 [decreto] art. 78 n.º 3 (vigor 1900-01-01). Deadline "no prazo de 18 meses
após a entrada em vigor". -/
def lapseDeadline : Date := Prazos.addMonths entry 18

/-- Source: DL 30/2021 [decreto] art. 78 n.º 3 (vigor 1900-01-01). An existing exploitation contract
whose activity is suspended without DGEG authorization, or whose suspension period has run out,
lapses ("caducam") unless exploitation resumes within the deadline on an approved plano de lavra. -/
def lapses (existingExploitation suspendedNoAuth suspensionExpired : Bool)
    (resumed : Option Date) (planApproved : Bool) : Bool :=
  let affected := existingExploitation && (suspendedNoAuth || suspensionExpired)
  let saved := match resumed with
    | some d => decide (d ≤ lapseDeadline) && planApproved
    | none => false
  affected && !saved

theorem lapse_deadline : lapseDeadline = ⟨2022, 11, 8⟩ := by decide

theorem art78_lapse_iff (sNA sE : Bool) (h : sNA || sE) (r : Option Date) (pa : Bool) :
    lapses true sNA sE r pa = false ↔ ∃ d, r = some d ∧ d ≤ lapseDeadline ∧ pa = true := by
  cases r with
  | none => simp [lapses, h]
  | some d =>
    simp only [lapses, h, Bool.true_and]
    by_cases hd : d ≤ lapseDeadline <;> cases pa <;> simp [hd]

end Law.Acts.DL_30_2021.P021
