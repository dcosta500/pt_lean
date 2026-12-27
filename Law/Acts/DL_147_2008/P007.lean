import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Auxiliares

/-!
# DL 147/2008 (environmental liability), arts. 15, 16, 18, 19, 23, 27, 33

All text read from `data/dre.sqlite3`, `DL 147/2008 [decreto]` (vigor 1900-01-01).

## Formalized
* art. 15 n.º 1 a)–c), n.º 2, n.º 3 f): operator duties after a damage (information within 24 hours,
  immediate containment, reparation), reparation owed whether or not the prevention duties of art. 14
  were met, and subsidiary execution by the authority.
* art. 16 n.º 1 (10-day proposal of reparation measures, unless already defined or executed by the
  authority), n.º 2 (hearing before fixing), n.º 3 (health-risk measures first).
* art. 18 n.º 2 (who is "interessado"), n.º 4 (20 days for the viability assessment and its two
  named criteria), n.º 5 (10 days for the operator), n.º 6 (health authority heard).
* art. 19 n.ºs 1, 3, 4: costs on the operator; 5-year prescription of the recovery right running from
  the conclusion of the measures or, if later, from the identification of the responsible party; the
  two cases in which the authority may waive full recovery.
* art. 23 n.ºs 2 and 4: tax of at most 1 % on financial guarantees (mandatory or not), revenue to the FIA.
* art. 27 n.ºs 1–3: accessory sanctions and seizure as judgment inputs; publicity of the conviction
  (all muito graves of art. 26 n.º 1; graves of art. 26 n.º 2 only when the concrete coima exceeds half
  of the abstract maximum), using the frames of `Law.Coimas.Ambiente` (Lei 50/2006).
* art. 33: damages from events more than 30 years old are prescribed.

## Modelling choices
* Periods: art. 32 says «Os prazos previstos no presente decreto-lei são contínuos, não se
  suspendendo em qualquer circunstância». The 10 days of art. 16, the 20 and 10 of art. 18 and the
  24 hours of art. 15 therefore run through weekends and holidays, with the day of the event
  excluded (Código Civil art. 279 b)). In arts. 16 and 18 the end that falls on a Sunday or holiday
  passes to the next working day (Código Civil, arts. 279 e) and 296, `fimDoPrazo`); in the other
  reading art. 32 keeps it where it falls. Hours are on an hour index: the 24 hours of art. 15 do
  not pass.
* The prescription of art. 19 n.º 3 passes from a Sunday or holiday to the next working day (Código
  Civil, arts. 279 e) and 296, `passaFim`). Other readings: art. 32 («contínuos, não se suspendendo
  em qualquer circunstância») keeps the end where it falls, or a prescription is a duration.
* The 24 hours of art. 15 n.º 1 a) are counted from a `trigger` passed as input: the text gives no
  start ("Sempre que ocorram danos ambientais"); occurrence or knowledge are both possible readings.
* Art. 19 n.º 3 counts the 5 years with `Law.Prazos.addMonths` (from 29 February, to 28 February);
  the right is alive on the last day. Art. 33 adds years to the same month/day (`addYears`); a 29
  February start gives an invalid date, left as is. There "há mais de 30 anos" is strict.
* Judgment ("gravidade", "interesse suficiente", "adequadas", "necessário") are `Bool` inputs.
* Art. 27 n.º 2 compares in sixths of a cent, the unit of `Law.Coimas.Ambiente.eff`, so that the
  "abstract maximum" includes arts. 23 / 23-B / 26 of Lei 50/2006 when they apply.

## Theorems
* `proposal_impossible_if_late_discovery`: art. 16 n.º 1 runs from "data da ocorrência do dano", so a
  damage that becomes known after the last of the 10 days can never be met by a timely proposal.
  Note, not a finding: the 10-day duty has its own exception (authority already defined the
  measures) and n.º 2 lets the authority fix the measures anyway.
* `healthFirst_partition`: putting health-risk measures first always yields an order valid under
  art. 16 n.º 3, whatever the authority's ranking of the rest.
* `tax_le_cap`: the tax is at most 1 % of the guaranteed value.
* `grave_publicity_never_at_minimum`, `grave_publicity_threshold_inside_frame`: for every grave frame
  (person, culpa, and any combination of the Lei 50/2006 modifiers), the "metade do máximo" threshold
  lies strictly inside the frame, so both outcomes are reachable and the minimum never triggers it.

## Findings
None.

## Notes (not findings)
* art. 19 n.º 5 says the part of the costs not borne by the operator is financed "nos termos do
  artigo 22.º"; art. 22 is the mandatory financial guarantee, while art. 23 n.º 1 is the FIA funding
  rule. Read literally the cross-reference points to the wrong article, but art. 23 n.º 1 still assigns
  the public intervention costs to the FIA, so no rule is lost.
* art. 33 "sobre a efectivação do mesmo": the masculine "mesmo" fits "acontecimento"/"incidente";
  the period is taken from the event.
* art. 18: n.º 5 sets no deadline for the authority to notify the operator, nor n.º 6 for the final
  decision, so the procedure has no overall time bound.

## Left out
* art. 15 n.º 3 a)–e) and art. 16 n.º 4: powers "em qualquer momento" / cooperation of other bodies,
  with no condition to decide. Anexos ii, v and vi (content of the measures) are not in this batch.
-/

namespace Law.Acts.DL_147_2008.P007

open Law
open Law.Coimas.Ambiente (Grav Who Cul Mods eff)
open Law.Prazos (passaFim fimDoPrazo)

/-! ## Art. 15 — duties after a damage -/

/-- Source: DL 147/2008 [decreto] art. 15 n.º 1 a) (vigor 1900-01-01). "no prazo máximo de vinte e
quatro horas": hours to inform the competent authority. -/
def infoHours : Nat := 24

/-- What an operator responsible under arts. 12/13 did after an environmental damage. -/
structure RepairConduct where
  /-- hour index from which the 24 hours run (reading: occurrence or knowledge) -/
  trigger : Nat
  /-- hour at which the authority was informed, if ever -/
  informedAt : Option Nat
  /-- information kept up to date -/
  infoKeptUpdated : Bool
  /-- all viable containment measures adopted immediately, without waiting for notification -/
  containedImmediately : Bool
  /-- necessary reparation measures adopted under art. 16 -/
  repairAdopted : Bool
  deriving Repr

/-- Source: DL 147/2008 [decreto] art. 15 n.º 1 a)–c) (vigor 1900-01-01). The operator complies iff
it informed within 24 hours of the trigger and keeps the information updated (a), contained
immediately (b) and adopted the reparation measures (c). -/
def art15Compliant (c : RepairConduct) : Bool :=
  (match c.informedAt with
   | some h => decide (h ≤ c.trigger + infoHours)
   | none => false)
  && c.infoKeptUpdated && c.containedImmediately && c.repairAdopted

/-- Source: DL 147/2008 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Reparation is owed by every
operator responsible for a damage, "mesmo quando não hajam sido cumpridas as obrigações de
prevenção": the prevention record is an input that has no effect. -/
def repairOwed (damage responsible : Bool) (_preventionComplied : Bool) : Bool :=
  damage && responsible

/-- Source: DL 147/2008 [decreto] art. 15 n.º 3 f) (vigor 1900-01-01). The authority may execute the
reparation itself, at the expense of the responsible party, "quando a gravidade e as consequências
dos danos assim o exijam" (judgment input). -/
def subsidiaryRepairAllowed (gravityRequires : Bool) : Bool := gravityRequires

/-! ## Art. 16 — determination of reparation measures -/

/-- Source: DL 147/2008 [decreto] art. 16 n.º 1 (vigor 1900-01-01). "no prazo de 10 dias a contar da
data da ocorrência do dano": last day for the operator's proposal, the end passed from a Sunday or
holiday. -/
def proposalDue (occurrence : Date) : Date := fimDoPrazo occurrence 10

/-- Source: DL 147/2008 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The proposal is owed "excepto se
esta [a autoridade] já as tiver definido ou executado". -/
def proposalOwed (authorityAlreadyDefinedOrExecuted : Bool) : Bool := !authorityAlreadyDefinedOrExecuted

/-- Source: DL 147/2008 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Proposal filed on `filed`
is timely. -/
def proposalTimely (occurrence filed : Date) : Bool := decide (filed ≤ proposalDue occurrence)

/-- If the damage is discovered after the last day for the proposal, no proposal filed after
discovery can be timely. -/
theorem proposal_impossible_if_late_discovery (occ known filed : Date)
    (hlate : proposalDue occ < known) (hafter : known ≤ filed) :
    proposalTimely occ filed = false := by
  have h1 : (proposalDue occ).key < known.key := hlate
  have h2 : known.key ≤ filed.key := hafter
  refine decide_eq_false fun h => ?_
  have h3 : filed.key ≤ (proposalDue occ).key := h
  omega

/-- The 10 days from 26 February 2026 end on Sunday, 8 March: a proposal of the 9th is in time. -/
example : [9, 10].map (fun d => proposalTimely ⟨2026, 2, 26⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 147/2008 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The authority may fix the
measures only after hearing the operator and the other interested parties, landowners included. -/
def fixingAllowed (operatorHeard othersHeard landownersHeard : Bool) : Bool :=
  operatorHeard && othersHeard && landownersHeard

/-- A reparation measure in a set of simultaneous damages. -/
structure Measure where
  /-- measure aimed at eliminating risks to human health -/
  healthRisk : Bool
  id : Nat
  deriving DecidableEq, Repr

/-- Source: DL 147/2008 [decreto] art. 16 n.º 3 (vigor 1900-01-01). When the measures cannot be
adopted simultaneously, "em qualquer caso, prioritária a aplicação das medidas destinadas à
eliminação de riscos para a saúde humana": no non-health measure comes before a health measure.
The rest of the order is the authority's judgment (nature, extent, gravity, natural regeneration). -/
def healthFirst : List Measure → Bool
  | [] => true
  | m :: rest => if m.healthRisk then healthFirst rest else rest.all (fun x => !x.healthRisk)

/-- Source: DL 147/2008 [decreto] art. 16 n.º 3 (vigor 1900-01-01). An order is admissible iff
either simultaneous adoption is possible (no ordering needed) or health measures come first. -/
def orderAdmissible (simultaneousPossible : Bool) (order : List Measure) : Bool :=
  simultaneousPossible || healthFirst order

theorem healthFirst_nonhealth (l : List Measure) (h : l.all (fun x => !x.healthRisk) = true) :
    healthFirst l = true := by
  induction l with
  | nil => rfl
  | cons m rest ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    simp only [healthFirst]
    have hm : m.healthRisk = false := by simpa using h.1
    simp [hm, h.2]

/-- Health-risk measures first, then the rest in any order: always admissible. -/
theorem healthFirst_partition (l : List Measure) :
    healthFirst (l.filter (·.healthRisk) ++ l.filter (fun x => !x.healthRisk)) = true := by
  have hrest : (l.filter (fun x => !x.healthRisk)).all (fun x => !x.healthRisk) = true := by
    simp only [List.all_eq_true, List.mem_filter]
    intro x hx; exact hx.2
  generalize l.filter (fun x => !x.healthRisk) = r at hrest
  induction l with
  | nil => simpa using healthFirst_nonhealth r hrest
  | cons m rest ih =>
    by_cases hm : m.healthRisk = true
    · simp [hm, healthFirst, ih]
    · simp [hm, ih]

/-! ## Art. 18 — request for intervention -/

/-- Source: DL 147/2008 [decreto] art. 18 n.º 2 a)–c) (vigor 1900-01-01). "Interessado": affected or
possibly affected (a), with sufficient interest in the decision (b), or invoking a protected right
or legitimate interest (c). -/
def interessado (affectedOrMayBe sufficientInterest invokesRight : Bool) : Bool :=
  affectedOrMayBe || sufficientInterest || invokesRight

/-- Source: DL 147/2008 [decreto] art. 18 n.º 4 (vigor 1900-01-01). "no prazo de 20 dias": last day
for the viability assessment of a request filed on `filed`, the end passed from a Sunday or
holiday. -/
def viabilityDue (filed : Date) : Date := fimDoPrazo filed 20

/-- Source: DL 147/2008 [decreto] art. 18 n.º 4 (vigor 1900-01-01). The request is granted only if
there is an environmental damage and the requester has standing; "designadamente" leaves other
criteria to the authority (`otherCriteriaMet`). -/
def requestGranted (damageExists requesterInteressado otherCriteriaMet : Bool) : Bool :=
  damageExists && requesterInteressado && otherCriteriaMet

/-- Source: DL 147/2008 [decreto] art. 18 n.º 5 (vigor 1900-01-01). "para que se pronuncie, no prazo
de 10 dias": last day for the operator's reply, from notification, the end passed from a Sunday or
holiday. -/
def operatorReplyDue (notified : Date) : Date := fimDoPrazo notified 10

/-- Both periods end on Sunday, 8 March 2026, and pass to Monday the 9th. -/
example : viabilityDue ⟨2026, 2, 16⟩ = ⟨2026, 3, 9⟩ ∧
    operatorReplyDue ⟨2026, 2, 26⟩ = ⟨2026, 3, 9⟩ := by
  decide +kernel

/-- Source: DL 147/2008 [decreto] art. 18 n.º 6 (vigor 1900-01-01). The decision on the measures
requires the operator to have been heard, and the territorial health authority too when public
health is at stake. -/
def decisionAllowed (operatorHeard publicHealth healthAuthorityHeard : Bool) : Bool :=
  operatorHeard && (!publicHealth || healthAuthorityHeard)

/-! ## Art. 19 — costs -/

/-- Same month and day, `n` years later. -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Source: DL 147/2008 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Costs of prevention and
reparation measures are borne by the operator: share of `costs` charged to the operator. -/
def operatorCostShare (costs : Cents) : Cents := costs

/-- Source: DL 147/2008 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Start of the 5-year period: the
conclusion of the measures, "excepto se a identificação dos operadores ou dos terceiros responsáveis
ocorrer posteriormente", then the identification date. -/
def recoveryStart (conclusion : Date) (identification : Date) : Date :=
  if conclusion < identification then identification else conclusion

/-- Source: DL 147/2008 [decreto] art. 19 n.º 3 (vigor 1900-01-01). "prescreve no prazo de cinco
anos": the last day on which the recovery right can be exercised, passed from a Sunday or
holiday. -/
def recoveryEnd (conclusion identification : Date) : Date :=
  passaFim (Law.Prazos.addMonths (recoveryStart conclusion identification) 60)

/-- Source: DL 147/2008 [decreto] art. 19 n.º 3 (vigor 1900-01-01). The right is prescribed on `now`. -/
def recoveryPrescribed (conclusion identification now : Date) : Bool :=
  decide (recoveryEnd conclusion identification < now)

theorem recovery_start_ge_conclusion (c i : Date) :
    c.key ≤ (recoveryStart c i).key ∧ i.key ≤ (recoveryStart c i).key := by
  unfold recoveryStart
  by_cases h : c < i
  · simp only [h, if_true]; exact ⟨Nat.le_of_lt h, Nat.le_refl _⟩
  · simp only [h, if_false]
    exact ⟨Nat.le_refl _, Nat.le_of_not_lt h⟩

/-- Measures concluded and operator known on 8 March 2021: Sunday, 8 March 2026, passes to Monday.
With the operator identified only on 8 March 2030, the right is still alive in 2035. -/
example :
    [9, 10].map (fun d => recoveryPrescribed ⟨2021, 3, 8⟩ ⟨2021, 3, 8⟩ ⟨2026, 3, d⟩) =
      [false, true] ∧
    recoveryPrescribed ⟨2021, 3, 8⟩ ⟨2030, 3, 8⟩ ⟨2035, 3, 8⟩ = false := by
  decide +kernel

/-- Source: DL 147/2008 [decreto] art. 19 n.º 4 (vigor 1900-01-01). The authority may decide not to
recover the costs in full only "quando o custo da recuperação for superior ao montante a recuperar
ou quando o operador não puder ser identificado". -/
def mayWaiveFullRecovery (recoveryCost amountToRecover : Cents) (operatorIdentifiable : Bool) : Bool :=
  decide (amountToRecover < recoveryCost) || !operatorIdentifiable

/-! ## Art. 23 — FIA and tax on financial guarantees -/

/-- Source: DL 147/2008 [decreto] art. 23 n.º 2 (vigor 1900-01-01). "no montante máximo de 1 % do
respectivo valor": cap on the tax rate, milli-percent. -/
def taxCap : Rate := 1000

/-- Source: DL 147/2008 [decreto] art. 23 n.º 2 (vigor 1900-01-01). A rate fixed by the portaria of
n.º 3 is lawful iff within [0, 1 %]; it applies to every guarantee, "obrigatórias ou não". -/
def taxRateLawful (r : Rate) : Bool := decide (0 ≤ r ∧ r ≤ taxCap)

/-- Source: DL 147/2008 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Tax on a guarantee of `value`
cents at rate `r`, exact, in 10⁻⁵ cent; settled by the insurers, banks and financial entities that
intervene in the guarantee. Source: DL 147/2008 [decreto] art. 23 n.º 4 (vigor 1900-01-01): its
whole revenue goes to the FIA. -/
def taxAmount (value : Cents) (r : Rate) : Int := scaled value r

theorem tax_le_cap (value : Cents) (r : Rate) (hv : 0 ≤ value) (hr : taxRateLawful r = true) :
    0 ≤ taxAmount value r ∧ taxAmount value r ≤ value * 1000 := by
  unfold taxRateLawful taxCap at hr
  simp only [decide_eq_true_eq] at hr
  unfold taxAmount scaled
  constructor
  · exact Int.mul_nonneg hv hr.1
  · exact Int.mul_le_mul_of_nonneg_left hr.2 hv

/-! ## Art. 27 — accessory sanctions, publicity, seizure -/

/-- Source: DL 147/2008 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Accessory sanctions only together
with the coima and "sempre que a gravidade da infracção o justifique" (judgment). Source: DL 147/2008
[decreto] art. 27 n.º 3 (vigor 1900-01-01): provisional seizure "sempre que necessário" (judgment). -/
def accessoryAllowed (coimaApplied gravityJustifies : Bool) : Bool := coimaApplied && gravityJustifies

/-- Source: DL 147/2008 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Publicity of the conviction may be
ordered for every muito grave offence of art. 26 n.º 1, and for a grave offence of art. 26 n.º 2 only
"quando a medida concreta da coima aplicada ultrapasse metade do montante máximo da coima abstracta
aplicável". `concrete6` is the concrete coima in sixths of a cent; the abstract maximum is the
effective frame of Lei 50/2006 (`Law.Coimas.Ambiente.eff`). Leve offences (art. 26 n.º 3): never. -/
def publicityAllowed (g : Grav) (w : Who) (c : Cul) (m : Mods) (concrete6 : Nat) : Bool :=
  match g with
  | .mg => true
  | .grave => decide ((eff .grave w c m).hi < 2 * concrete6)
  | .leve => false

/-- For every grave frame, half of the maximum lies strictly above the minimum. -/
theorem grave_publicity_threshold_inside_frame (w : Who) (c : Cul) (m : Mods) :
    2 * (eff .grave w c m).lo < (eff .grave w c m).hi := by
  have hm := Law.Coimas.Ambiente.mem_allMods m
  cases w <;> cases c <;>
    simp only [Law.Coimas.Ambiente.allMods, List.mem_cons, List.mem_nil_iff, or_false] at hm <;>
    rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide

/-- A grave coima at the minimum never allows publicity; one at the maximum always does. -/
theorem grave_publicity_never_at_minimum (w : Who) (c : Cul) (m : Mods) :
    publicityAllowed .grave w c m (eff .grave w c m).lo = false ∧
    publicityAllowed .grave w c m (eff .grave w c m).hi = true := by
  have h := grave_publicity_threshold_inside_frame w c m
  simp only [publicityAllowed, decide_eq_false_iff_not, decide_eq_true_eq]
  omega

/-! ## Art. 33 — prescription of damages -/

/-- Source: DL 147/2008 [decreto] art. 33 (vigor 1900-01-01). Damages caused by emissions, events or
incidents that took place "há mais de 30 anos" are prescribed (strictly more than 30 years). -/
def damagePrescribed (event now : Date) : Bool := decide (addYears event 30 < now)

end Law.Acts.DL_147_2008.P007
