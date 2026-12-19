import Law.Prazos.Counting

/-!
# DL 107/2008 — transitional rules (decreto art. 7) and the 2008 text of DL 74/2006 art. 72

DL 107/2008 amends DL 74/2006 (legal regime of academic degrees) and, by its decreto art. 8, republishes
DL 74/2006 in its anexo. This module formalizes the transitional rules of decreto art. 7 together with the
2008 text of art. 72 (anexo), on which art. 7 n.º 3 operates.

## Formalized
* decreto art. 7 n.º 1 — arts. 46-A, 46-B and 46-C apply from the academic year 2008-2009 (`aplica46ABC`).
* decreto art. 7 n.º 2 — first Bologna report: deadline 2008-12-31, covering 2006-2007 and 2007-2008
  (`primeiroRelatorioPrazo`, `primeiroRelatorioAnos`, `primeiroRelatorioCumprido`).
* decreto art. 7 n.º 3 — which authorization requests benefit from tacit approval (art. 72 n.º 2) and from
  which day the period of art. 72 n.º 1 runs (`tacitoAplicavel`, `inicioContagem`, `dataDeferimentoTacito`).
* anexo art. 72 (2008 text) — decision periods of 4 / 7 months (n.º 1, `prazoMeses`), tacit approval (n.º 2,
  `deferidoTacito`), refusal and no recognition when a cycle runs without authorization (n.os 3-4, `resultado`).

## Modelling choices and readings
* An academic year is identified by its starting calendar year (2008 = "2008-2009").
* Month periods end on the corresponding day (CC 279 c), `Law.Prazos.addMonths`); the move of an end falling on a
  non-working day is not applied (the 2008 text gives no counting rule).
* For n.º 3 b) the "termo do prazo fixado para a apresentação dos pedidos" is fixed elsewhere: it is a parameter.
* n.º 3 says art. 72 n.º 2 applies "apenas" to cases a) and b); every other request gets no tacit approval
  (`dataDeferimentoTacito = none`).
* "Ultrapassado o prazo": a request is tacitly approved on a day strictly after the deadline when no express
  decision was given by the deadline.

## Notes (not findings)
* `sem_tacito_fim_2007`: a request aimed at 2008-2009 filed on 29-31 December 2007 falls in neither a) (window
  ends 28 December) nor b) (later years), so it never gets tacit approval. The submission deadline for that year is
  not in this batch; this is read as the window simply matching that deadline.
* `tacito_a_independente_da_entrega`: in case a) the tacit-approval date does not depend on the filing date
  (2008-08-01 for licenciatura cycles, 2008-11-01 for the others, `datas_tacito_a`).
* The whole rule is historical: per the DB, DL 74/2006 art. 72 was revoked by DL 115/2013 art. 5 (in force
  2013-09-06), and the n.os 1-2 dates are long past.

## Left out
* The other anexo articles of this batch (6, 8, 16, 20, 22, 29, 34, 39, 46-B, 57, 61, 64, 66, 66-A, 77, 81) are
  the 2008 republication of DL 74/2006, superseded by the consolidated DL 74/2006 text: triaged.
-/

namespace Law.Acts.DL_107_2008.P007
open Law Law.Date

/-! ## Art. 7 n.º 1 and n.º 2 -/

/-- Source: DL 107/2008 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Arts. 46-A, 46-B, 46-C of DL 74/2006 apply to
academic year `ano` (by starting year) only from 2008-2009 inclusive. -/
def aplica46ABC (ano : Nat) : Bool := decide (2008 ≤ ano)

/-- Source: DL 107/2008 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Deadline for publishing the first report of
art. 66-A. -/
def primeiroRelatorioPrazo : Date := ⟨2008, 12, 31⟩

/-- Source: DL 107/2008 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Academic years (by starting year) the first
report covers: 2006-2007 and 2007-2008. -/
def primeiroRelatorioAnos : List Nat := [2006, 2007]

/-- Source: DL 107/2008 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The first report complies when published by
the deadline and covering both years. -/
def primeiroRelatorioCumprido (publicado : Date) (anos : List Nat) : Bool :=
  decide (publicado ≤ primeiroRelatorioPrazo) && primeiroRelatorioAnos.all (anos.contains ·)

/-! ## Anexo art. 72 (2008 text) -/

/-- Kind of study cycle, as distinguished by art. 72 n.º 1. -/
inductive Ciclo where
  | licenciado
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 107/2008 [anexo] art. 72 n.º 1 (vigor 1900-01-01). Maximum decision period in months: four for
licenciatura cycles (a), seven for the other cycles (b). -/
def prazoMeses : Ciclo → Nat
  | .licenciado => 4
  | .outro => 7

/-- Source: DL 107/2008 [anexo] art. 72 n.º 1-2 (vigor 1900-01-01). Tacit approval: given the last day of the
period, the day of any express decision and today, the request is tacitly approved when the period is over and no
express decision was given within it. -/
def deferidoTacito (fimPrazo : Date) (decisao : Option Date) (hoje : Date) : Bool :=
  decide (fimPrazo < hoje) &&
    match decisao with
    | none => true
    | some d => decide (fimPrazo < d)

/-- Outcome of a degree-awarding study cycle under art. 72 n.os 3-4. -/
structure Resultado where
  indeferido : Bool
  reconhecivel : Bool
  deriving DecidableEq, Repr

/-- Source: DL 107/2008 [anexo] art. 72 n.º 3-4 (vigor 1900-01-01). Running a degree-awarding cycle without prior
authorization or tacit approval entails refusal of the request (n.º 3), and that teaching cannot be recognised or
given equivalence (n.º 4). -/
def resultado (funcionouAntes autorizadoOuTacito : Bool) : Resultado :=
  if funcionouAntes && !autorizadoOuTacito then ⟨true, false⟩ else ⟨false, true⟩

/-! ## Art. 7 n.º 3 -/

/-- An authorization request for a new study cycle. -/
structure Pedido where
  ciclo : Ciclo
  /-- Day the request was filed. -/
  entrega : Date
  /-- Academic year (starting year) in which the cycle is to start. -/
  anoInicio : Nat

def janelaIni : Date := ⟨2007, 1, 1⟩
def janelaFim : Date := ⟨2007, 12, 28⟩

/-- Source: DL 107/2008 [decreto] art. 7 n.º 3 a)-b) (vigor 1900-01-01). Art. 72 n.º 2 applies only to requests
filed 1 January to 28 December 2007 for 2008-2009 (a), and to requests for later years (b). -/
def tacitoAplicavel (p : Pedido) : Bool :=
  (p.anoInicio == 2008 && decide (janelaIni ≤ p.entrega) && decide (p.entrega ≤ janelaFim))
    || decide (2008 < p.anoInicio)

/-- Source: DL 107/2008 [decreto] art. 7 n.º 3 a)-b) (vigor 1900-01-01). Day from which the period of art. 72
n.º 1 runs: 1 April 2008 in case a); the end of the filing period (`termoApresentacao`) in case b). -/
def inicioContagem (p : Pedido) (termoApresentacao : Date) : Date :=
  if 2008 < p.anoInicio then termoApresentacao else ⟨2008, 4, 1⟩

/-- Source: DL 107/2008 [decreto] art. 7 n.º 3 (vigor 1900-01-01), with [anexo] art. 72 n.º 1. Last day of the
decision period after which the request is tacitly approved, or `none` when art. 72 n.º 2 does not apply. -/
def dataDeferimentoTacito (p : Pedido) (termoApresentacao : Date) : Option Date :=
  if tacitoAplicavel p then some (Law.Prazos.addMonths (inicioContagem p termoApresentacao) (prazoMeses p.ciclo))
  else none

/-! ## Theorems -/

/-- Case a): the deadlines are 2008-08-01 (licenciatura) and 2008-11-01 (other cycles). -/
theorem datas_tacito_a (t : Date) :
    dataDeferimentoTacito ⟨.licenciado, ⟨2007, 6, 1⟩, 2008⟩ t = some ⟨2008, 8, 1⟩ ∧
    dataDeferimentoTacito ⟨.outro, ⟨2007, 6, 1⟩, 2008⟩ t = some ⟨2008, 11, 1⟩ := by
  have ha : tacitoAplicavel ⟨.licenciado, ⟨2007, 6, 1⟩, 2008⟩ = true := by decide
  have hb : tacitoAplicavel ⟨.outro, ⟨2007, 6, 1⟩, 2008⟩ = true := by decide
  have hn : ¬ (2008 : Nat) < 2008 := by decide
  simp only [dataDeferimentoTacito, ha, hb, inicioContagem, if_true, hn, if_false]
  decide

/-- Case a): within the window, the filing date does not change the tacit-approval date. -/
theorem tacito_a_independente_da_entrega (c : Ciclo) (e₁ e₂ t : Date)
    (h₁ : janelaIni ≤ e₁ ∧ e₁ ≤ janelaFim) (h₂ : janelaIni ≤ e₂ ∧ e₂ ≤ janelaFim) :
    dataDeferimentoTacito ⟨c, e₁, 2008⟩ t = dataDeferimentoTacito ⟨c, e₂, 2008⟩ t := by
  simp [dataDeferimentoTacito, tacitoAplicavel, inicioContagem, h₁.1, h₁.2, h₂.1, h₂.2]

/-- A request for 2008-2009 filed on 29-31 December 2007 never gets tacit approval. -/
theorem sem_tacito_fim_2007 (c : Ciclo) (d : Nat) (hd : 29 ≤ d ∧ d ≤ 31) (t : Date) :
    dataDeferimentoTacito ⟨c, ⟨2007, 12, d⟩, 2008⟩ t = none := by
  have h : ¬ (⟨2007, 12, d⟩ : Date) ≤ janelaFim := by
    show ¬ (2007 * 10000 + 12 * 100 + d ≤ 2007 * 10000 + 12 * 100 + 28)
    omega
  simp [dataDeferimentoTacito, tacitoAplicavel, h]

/-- Requests for academic years before 2008-2009 never get tacit approval under art. 7 n.º 3. -/
theorem sem_tacito_antes_2008 (p : Pedido) (h : p.anoInicio < 2008) (t : Date) :
    dataDeferimentoTacito p t = none := by
  have h1 : p.anoInicio ≠ 2008 := by omega
  have h2 : ¬ 2008 < p.anoInicio := by omega
  simp [dataDeferimentoTacito, tacitoAplicavel, h1, h2]

/-- An express decision given within the period always excludes tacit approval. -/
theorem decisao_no_prazo_exclui_tacito (f d h : Date) (hd : d ≤ f) :
    deferidoTacito f (some d) h = false := by
  have : ¬ f < d := by
    show ¬ f.key < d.key
    have : d.key ≤ f.key := hd
    omega
  simp [deferidoTacito, this]

end Law.Acts.DL_107_2008.P007
