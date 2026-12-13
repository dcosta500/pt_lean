import Law.Common

/-!
# DL 79/2011 (anexo XII, cap. III): produto das coimas (art. 24.º) e sanções acessórias (art. 25.º)

## Articles formalized
* 24.º n.ºs 1 and 2: split of the product of a coima among Estado and the three entities; autonomous regions.
* 25.º n.ºs 1 and 2: the four accessory sanctions, the conditions for imposing them and the two-year cap on b) to d).

## Modelling choices and readings
* Money is `Cents`; percentages are milli-percent (`Rate`), so 60 % = `60000`. Shares are exact, in units of 10⁻⁵ cent
  (`Law.scaled`); the statute says nothing about rounding.
* Art. 24.º n.º 2 ("A afectação do produto das coimas, quando aplicadas nas Regiões Autónomas constitui receita própria
  das mesmas") is ambiguous. Reading `wholeProduct`: the entire product of a coima applied in an autonomous region is the
  region's own revenue. Reading `stateShareOnly`: only the part that n.º 1 a) assigns to the Estado becomes the region's.
  Both are encoded; they differ exactly when the amount is positive and the region is autonomous.
* Art. 25.º n.º 1: "em função da gravidade da infracção e da culpa do agente" is a judgment, so it is a `Bool` input
  (`justified`); the sanction can only be imposed together with a coima (`withCoima`).
* Art. 25.º n.º 2: the maximum duration of two years runs from the "decisão condenatória definitiva". It is read as
  "end date is not after the same calendar day two years later"; sanction a) (perda) has no duration and is not capped.

## Findings
None.

## Left out
Which entity levanta o auto / instrui / decide is a fact of the case (input), not decided here.
-/

namespace Law.Acts.DL_79_2011.P004

open Law

/-- The recipients of the product of a coima. -/
inductive Recipient
  | estado
  | autuante   -- entidade que levantou o auto
  | instrutora -- entidade que procede à instrução
  | decisora   -- entidade que decide
  | regiao     -- Região Autónoma (n.º 2)
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo18] art. 24 n.º 1 (vigor 1900-01-01). Share in milli-percent of the product of the coimas: a) 60 % Estado, b) 10 % autuante, c) 10 % instrução, d) 20 % decisão. -/
def share : Recipient → Rate
  | .estado => 60000
  | .autuante => 10000
  | .instrutora => 10000
  | .decisora => 20000
  | .regiao => 0

/-- Source: DL 79/2011 [anexo18] art. 24 n.º 1 (vigor 1900-01-01). Amount (units of 10⁻⁵ cent) that recipient `r` receives from a coima of `amount` cents under n.º 1. -/
def amountOf (amount : Cents) (r : Recipient) : Int := scaled amount (share r)

/-- Two readings of art. 24.º n.º 2. -/
inductive Reading
  | wholeProduct
  | stateShareOnly
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo18] art. 24 n.º 2 (vigor 1900-01-01). Amount received by `r` when the coima is applied in an autonomous region (`autonomousRegion`) or not; in a region the product (or the Estado share, by reading) is "receita própria" of the region. -/
def distribution (rd : Reading) (autonomousRegion : Bool) (amount : Cents) (r : Recipient) : Int :=
  if autonomousRegion then
    match rd with
    | .wholeProduct =>
        match r with
        | .regiao => amount * 100000
        | _ => 0
    | .stateShareOnly =>
        match r with
        | .estado => 0
        | .regiao => amountOf amount .estado
        | _ => amountOf amount r
  else amountOf amount r

/-- The shares of n.º 1 add up to 100 %. -/
theorem shares_total :
    share .estado + share .autuante + share .instrutora + share .decisora = 100000 := by decide

/-- Under every reading, in every case, the whole product is distributed: nothing is lost or created. -/
theorem distribution_total (rd : Reading) (reg : Bool) (amount : Cents) :
    distribution rd reg amount .estado + distribution rd reg amount .autuante
      + distribution rd reg amount .instrutora + distribution rd reg amount .decisora
      + distribution rd reg amount .regiao = amount * 100000 := by
  cases rd <;> cases reg <;>
    simp [distribution, amountOf, scaled, share] <;> omega

/-- The two readings of n.º 2 give different results exactly for positive amounts in an autonomous region. -/
theorem readings_differ (amount : Cents) (h : 0 < amount) :
    distribution .wholeProduct true amount .autuante ≠ distribution .stateShareOnly true amount .autuante := by
  simp [distribution, amountOf, scaled, share]
  have h' : (0:Int) < amount := h
  omega

/-- Outside the regions the two readings coincide. -/
theorem readings_agree_on_mainland (amount : Cents) (r : Recipient) :
    distribution .wholeProduct false amount r = distribution .stateShareOnly false amount r := rfl

/-- The accessory sanctions of art. 25.º n.º 1. -/
inductive Sanction
  | perdaAnimaisOuProdutos       -- a)
  | interdicaoProfissao          -- b)
  | encerramentoEstabelecimento  -- c)
  | suspensaoAutorizacoes        -- d)
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo18] art. 25 n.º 1 (vigor 1900-01-01). A sanction may be applied only together with a coima and as warranted by the gravity of the infraction and the agent's culpa (`justified`, a judgment). -/
def canApply (withCoima justified : Bool) (_s : Sanction) : Bool := withCoima && justified

/-- Source: DL 79/2011 [anexo18] art. 25 n.º 2 (vigor 1900-01-01). Sanctions b) to d) last at most two years from the final conviction decision; a) is not limited. -/
def durationOk (s : Sanction) (decision end_ : Date) : Bool :=
  match s with
  | .perdaAnimaisOuProdutos => true
  | _ => decide (end_.key ≤ (Date.mk (decision.y + 2) decision.m decision.d).key)

/-- A sanction is lawfully imposed when art. 25.º n.º 1 allows it and, for b) to d), n.º 2's cap holds. -/
def lawful (withCoima justified : Bool) (s : Sanction) (decision end_ : Date) : Bool :=
  canApply withCoima justified s && durationOk s decision end_

/-- Without a coima no accessory sanction is lawful. -/
theorem no_sanction_without_coima (j : Bool) (s : Sanction) (d e : Date) :
    lawful false j s d e = false := by
  simp [lawful, canApply]

/-- Perda (a) is never limited by the two-year cap, however late the end date. -/
theorem perda_uncapped (d e : Date) : durationOk .perdaAnimaisOuProdutos d e = true := rfl

/-- Sanctions b) to d) cannot run past two years. -/
theorem capped (s : Sanction) (hs : s ≠ .perdaAnimaisOuProdutos) (d e : Date)
    (h : durationOk s d e = true) : e.key ≤ (Date.mk (d.y + 2) d.m d.d).key := by
  cases s <;> simp_all [durationOk]

example : durationOk .interdicaoProfissao ⟨2024, 5, 1⟩ ⟨2026, 5, 1⟩ = true := by decide
example : durationOk .interdicaoProfissao ⟨2024, 5, 1⟩ ⟨2026, 5, 2⟩ = false := by decide

end Law.Acts.DL_79_2011.P004
