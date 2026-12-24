import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 12/2022 (Orçamento do Estado para 2022), batch 037: arts. 5 to 55

## Articles formalized
art. 5 (allocation of the proceeds of State and public-body real estate: 85 / 10 or 95 / 5 %, 95 / 5 %; remainder to
the State; short-term use ≤ 2 months renewable once; 50 / 20 / 10 or 80 / 10 / 10 %; transfer by the 10th working
day of the next semester), 8 (n.º 5 no reduction of national counterpart without prior authorization; n.º 6 25 % FAMI
counterpart to ACM or SEF; n.º 7 15 % MFEEE counterpart), 10 (retention of transfers for debts; 5 % cap for the
Autonomous Regions; autarquias only under Lei 73/2013; retention until information is supplied), 17 (exceptional
extension of mobility to 2022-12-31), 22 (QUAR weight ≥ 50 %, at least half for citizen evaluation), 28 (notarial
licence extended one more year when it lapses in 2022), 36 (higher-education hiring up to 5 % of 2021 personnel
expenses, prior opinion waived up to 3 % increase), 37 (SNS pay levels capped by public-function levels; INEM overtime
cap raised by 20 %), 38 (overtime of specialist doctors above 250 h: +25 % hours 251–499, +50 % from hour 500),
40 (SNS fixed-term contracts ≤ 6 months; one-for-one replacement; communication in 10 working days; nullity),
43 (retired doctors: pension + 75 % of pay, proportional to hours; effects from the first day of the next month),
48 (transition of water/sanitation concession workers), 53 (2 % cap on growth of SOE debt), 55 (arrears aggravation
test; 10 / 20 / 60-day periods).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`, 1 % = 1000). Percentages are kept exact (10⁻⁵ cent) unless
  stated; the statute never says how to round. Where a floor is taken (art. 10 n.º 2 cap, art. 43 proportional pay)
  the docstring says so.
* Judgment facts and acts of other bodies (despachos, pareceres, "necessários", purpose of the expense) are `Bool`
  inputs. The entry into force of this law, the holidays, the base overtime pay, the base remuneration and the amounts
  retained under Lei 73/2013 are parameters.
* Art. 5 n.º 1 / 3 / 7: the shares are caps ("até") or fixed shares of one product; we require them to sum to at most
  100 % (implicit: they divide one product) and the remainder is State revenue (n.º 5). In the culture case the caps
  (85 + 95 + 5 % in n.º 1, 50 + 20 + 80 + 10 + 10 % in n.º 7) cannot all be reached: an FSPC share at its cap leaves
  nothing for the service (`n1_fspc_maximo_exclui_servico`, `n7_fspc_maximo_exclui_servico`). This is how "até"
  works, not a finding.
* Art. 5 n.º 6: duration in months; "renovável uma vez pelo mesmo período" = one renewal of the same length. Compared
  with Lei 75-B/2020 [decreto] art. 5 n.º 6 (read in the DB: "não superior a dois meses, não renovável"), the 2022 rule
  admits every 2021 use and also uses up to 4 months (`utilizacao_2022_alarga_2021`).
* Art. 5 n.º 10 and art. 40 n.º 6: working days are weekdays not in a holiday list (parameter). The 10th working day of
  the next semester counts the semester's first day; the art. 40 period counts from the day after the effect date.
* Art. 10 n.º 1 / 2: "devem ser retidas" is read as: the amount retained is the debt, up to the transfer, and for a
  Region up to 5 % of the annual transfer.
* Art. 17 n.º 2: literally covers any mobility whose term ended before the entry into force, with no lower bound;
  read as carrying the 2022 frame of n.º 1 ("A prorrogação excecional prevista no número anterior") it covers only
  terms in 2022. Both readings are given (`leituras17_diferem`); not a finding (the "acordo entre as partes" and the
  2022 frame make the wide reading implausible).
* Art. 22 n.º 2: "do qual pelo menos metade corresponde à alínea c)" read as half of the actual weight of the set
  (reading A) or half of the 50 % floor (reading B). A implies B, not conversely (`quarA_implica_quarB`,
  `quarB_nao_implica_quarA`).
* Art. 37 n.º 6: the LTFP art. 120 n.º 3 limit (read in the DB: overtime pay not above 60 % of base pay) "aumentado em
  20 %" is read as 72 % (relative) or 80 % (20 points); the readings differ exactly for ratios in (72 %, 80 %]
  (`leituras37_diferem_iff`).
* Art. 38 n.º 2: hours are counted as the ordinal of the overtime hour in the year; every hour above the 250th falls in
  exactly one tier (`taxa_hora_cobre`); the total extra pay is monotone in hours (`acrescimo_monotono`).
* Art. 43 n.º 2 / 3: the weekly hours are averaged over the month (list of weeks); pay is floored to 10⁻⁵ cent.
* Art. 48 n.º 1: "por tempo indeterminado ou a termo resolutivo celebrado há pelo menos um ano" read with the one-year
  condition on both kinds (A) or only on the fixed-term one (B); they differ for a permanent contract younger than a
  year (`leituras48_diferem`). Not a finding (ordinary ambiguity).
* Art. 55. The report (n.º 4) is a duty: consecutive days, and an end on a Sunday
  or holiday passes to the next working day (Código Civil, art. 279 e)). The decision of the member
  of the Government (n.º 6) and the hearing of the board (n.º 7) are part of a procedure: working
  days (Código do Procedimento Administrativo, art. 87, `fimDiasUteis`). The other reading:
  consecutive days in both. Until the period to decide ends, the board is not dissolved.
  If the report is made on its last day, the contraditório ends before the period to decide
  (`contraditorio_antes_da_decisao_2023`, verified only for certifications on the 1st of January to
  June 2023); a report after the 40th working day lets it run past
  (`reporte_tardio_excede_2023`).

## Notes (not findings)
* Art. 37 n.º 5 cites "n.os 2 e 3 do artigo 21.º da presente lei", which in this law (read in the DB) concern
  portarias on incentives for innovative public management, unrelated to pay. Being a saving clause ("não prejudica")
  it removes no rule; likely a reference carried over from an earlier Budget law.
* Art. 8 n.º 8 c) still authorizes changes for payment "até 1 de agosto de 2012" of complementary pensions: a date
  carried over from earlier Budget laws; harmless (it can only cover arrears).
* Art. 36 is identical in substance to Lei 75-B/2020 [decreto] art. 46 n.os 1–6 and Lei 24-D/2022 [decreto] art. 24
  (read in the DB): same 5 % cap and 3 % waiver, base year moved (2020 / 2021 / 2022).
* Art. 5 n.º 1 c) / 3 b) match DL 280/2007 art. 6 n.º 2 (read in the DB: 5 % of real-estate revenue to DGTF).

## Findings
None.

## Left out
Art. 5 n.os 2, 4 (saving clauses), 6 a)–d) (content of the regulation), 9 (valuation by three experts: no decidable
amount), 11 (liability); art. 8 n.os 1–4, 8–21 (authorizations without decidable condition), n.º 14 beyond its text;
art. 10 n.º 5 (plan duty); art. 17 n.º 5; art. 22 n.os 1 (content), 3, 4; art. 36 n.os 5, 6; art. 37 n.os 3 (exceptions
by decree-law), 5, 7; art. 38 n.os 1, 3–6; art. 40 n.os 1, 3 beyond competence; art. 43 n.os 5–10; art. 48 n.os 2–9;
art. 53 n.º 2; art. 55 n.os 1–3.
-/

namespace Law.Acts.Lei_12_2022.P037

open Law
open Law.Prazos (calendario ccEnd cpaEnd emFalta)

/-- The last of `dias` working days after `inicio`, in an administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-! ## Working days (shared helper) -/

/-- A working day: Monday to Friday and not a holiday (holidays are a parameter). -/
def diaUtil (feriados : List Date) (t : Date) : Bool :=
  decide (Date.weekday t < 5) && !(feriados.contains t)

/-- The `n`-th working day (1-based) on or after `t`, searching at most `fuel` calendar days. -/
def nthDiaUtil (feriados : List Date) : Nat → Date → Nat → Option Date
  | 0, _, _ => none
  | fuel + 1, t, n =>
    if diaUtil feriados t then
      (if n ≤ 1 then some t else nthDiaUtil feriados fuel (t.addDays 1) (n - 1))
    else nthDiaUtil feriados fuel (t.addDays 1) n

/-! ## Art. 5 — proceeds of real estate -/

/-- Shares of the proceeds of a State property (art. 5 n.º 1). -/
structure AfetacaoEstado where
  servico : Rate
  fundo : Rate
  dgtf : Rate

/-- Source: Lei 12/2022 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Valid allocation of the proceeds of sale, encumbrance,
lease or assignment of State property: a) up to 85 % to the service, only for property acquisition or DL 280/2007
art. 6 n.º 1 a), b), d) expenses; b) 10 % to the FRCP, or up to 95 % to the FSPC when the property is classified or
used by culture services, by joint despacho; c) 5 % to the DGTF. Shares divide one product (sum ≤ 100 %). -/
def afetacaoEstadoValida (finalidadeQualifica cultural despachoCultura : Bool) (a : AfetacaoEstado) : Bool :=
  decide (0 ≤ a.servico) && decide (a.servico ≤ (if finalidadeQualifica then 85000 else 0)) &&
  (if cultural && despachoCultura then decide (0 ≤ a.fundo ∧ a.fundo ≤ 95000) else decide (a.fundo = 10000)) &&
  decide (a.dgtf = 5000) && decide (a.servico + a.fundo + a.dgtf ≤ cem)

/-- Source: Lei 12/2022 [corpo] art. 5 n.º 5 (vigor 1900-01-01). The remainder, if any, is State revenue. -/
def remanescenteEstado (a : AfetacaoEstado) : Rate := cem - (a.servico + a.fundo + a.dgtf)

/-- Outside the culture case, the State keeps a remainder exactly when the service takes less than 85 %. -/
theorem n1_remanescente_iff (fq : Bool) (a : AfetacaoEstado) (h : afetacaoEstadoValida fq false false a = true) :
    0 < remanescenteEstado a ↔ a.servico < 85000 := by
  unfold remanescenteEstado
  cases fq <;> simp [afetacaoEstadoValida, cem] at h ⊢ <;> unfold Rate at * <;> omega

/-- In the culture case, an FSPC share at its 95 % cap leaves nothing for the service. -/
theorem n1_fspc_maximo_exclui_servico (fq : Bool) (a : AfetacaoEstado)
    (h : afetacaoEstadoValida fq true true a = true) (hf : a.fundo = 95000) : a.servico = 0 := by
  cases fq <;> simp [afetacaoEstadoValida, cem] at h <;> unfold Rate at * <;> omega

/-- Shares of the proceeds of a public body's property (art. 5 n.º 3). -/
structure AfetacaoOrganismo where
  organismo : Rate
  dgtf : Rate

/-- Source: Lei 12/2022 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Public bodies with legal personality that are not
companies, foundations or public associations: a) up to 95 % to the owner body for property acquisition or lease or
DL 280/2007 art. 6 n.º 1 a), b), d) expenses; b) 5 % to the DGTF. -/
def afetacaoOrganismoValida (finalidadeQualifica : Bool) (a : AfetacaoOrganismo) : Bool :=
  decide (0 ≤ a.organismo) && decide (a.organismo ≤ (if finalidadeQualifica then 95000 else 0)) &&
  decide (a.dgtf = 5000)

/-- Source: Lei 12/2022 [corpo] art. 5 n.º 6 (vigor 1900-01-01). Short-term use by third parties for tourist-cultural
or sports events: initial period of at most two months, renewable once for the same period. -/
def utilizacaoCurtaPermitida2022 (meses : Nat) (_renovada : Bool) : Bool :=
  decide (meses ≤ 2)

/-- Total months of a short-term use under the 2022 rule. -/
def mesesTotais (meses : Nat) (renovada : Bool) : Nat := if renovada then 2 * meses else meses

/-- Source: Lei 75-B/2020 [decreto] art. 5 n.º 6 (vigor 1900-01-01). The 2021 rule: at most two months, not
renewable. -/
def utilizacaoCurtaPermitida2021 (meses : Nat) (renovada : Bool) : Bool :=
  decide (meses ≤ 2) && !renovada

/-- Every use allowed in 2021 is allowed in 2022; 2022 also allows four months in total, 2021 at most two. -/
theorem utilizacao_2022_alarga_2021 :
    (∀ m r, utilizacaoCurtaPermitida2021 m r = true → utilizacaoCurtaPermitida2022 m r = true) ∧
    (∀ m r, utilizacaoCurtaPermitida2022 m r = true → mesesTotais m r ≤ 4) ∧
    (∀ m r, utilizacaoCurtaPermitida2021 m r = true → mesesTotais m r ≤ 2) ∧
    utilizacaoCurtaPermitida2022 2 true = true ∧ mesesTotais 2 true = 4 := by
  refine ⟨?_, ?_, ?_, by decide, by decide⟩
  · intro m r h; cases r <;> simp [utilizacaoCurtaPermitida2021, utilizacaoCurtaPermitida2022] at * <;> omega
  · intro m r h; cases r <;> simp [utilizacaoCurtaPermitida2022, mesesTotais] at * <;> omega
  · intro m r h; cases r <;> simp [utilizacaoCurtaPermitida2021, mesesTotais] at * <;> omega

/-- Shares of the proceeds of a short-term use (art. 5 n.º 7). -/
structure AfetacaoCurta where
  servico : Rate
  programa : Rate
  fundo : Rate
  dgtf : Rate
  receitaGeral : Rate

/-- Source: Lei 12/2022 [corpo] art. 5 n.º 7 (vigor 1900-01-01). a) up to 50 % to the service; b) up to 20 % to the
ministry's budget programme; c) 10 % to the FRCP, or up to 80 % to the FSPC for classified or culture property by
joint despacho; d) 10 % to the DGTF; e) 10 % to general State revenue. -/
def afetacaoCurtaValida (cultural despachoCultura : Bool) (a : AfetacaoCurta) : Bool :=
  decide (0 ≤ a.servico ∧ a.servico ≤ 50000) && decide (0 ≤ a.programa ∧ a.programa ≤ 20000) &&
  (if cultural && despachoCultura then decide (0 ≤ a.fundo ∧ a.fundo ≤ 80000) else decide (a.fundo = 10000)) &&
  decide (a.dgtf = 10000) && decide (a.receitaGeral = 10000) &&
  decide (a.servico + a.programa + a.fundo + a.dgtf + a.receitaGeral ≤ cem)

/-- Outside the culture case the n.º 7 caps add up to exactly 100 %. -/
theorem n7_maximos_somam_cem :
    afetacaoCurtaValida false false ⟨50000, 20000, 10000, 10000, 10000⟩ = true := by decide

/-- In the culture case an FSPC share at its 80 % cap leaves nothing for the service or the programme. -/
theorem n7_fspc_maximo_exclui_servico (a : AfetacaoCurta)
    (h : afetacaoCurtaValida true true a = true) (hf : a.fundo = 80000) : a.servico = 0 ∧ a.programa = 0 := by
  simp [afetacaoCurtaValida, cem] at h
  unfold Rate at *
  omega

/-- Who receives the n.º 7 c) share. -/
inductive DestinoC where
  | frcp
  | fspc
  | propriaEntidade
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 5 n.º 8 (vigor 1900-01-01). In higher-education, research and cultural entities
the n.º 7 c) share reverts to the entity itself. -/
def destinoAlineaC (entidadeIESInvestigacaoCultura cultural despachoCultura : Bool) : DestinoC :=
  if entidadeIESInvestigacaoCultura then .propriaEntidade
  else if cultural && despachoCultura then .fspc else .frcp

/-- First day of the semester after the one containing `t`. -/
def inicioSemestreSeguinte (t : Date) : Date :=
  if t.m ≤ 6 then ⟨t.y, 7, 1⟩ else ⟨t.y + 1, 1, 1⟩

/-- Source: Lei 12/2022 [corpo] art. 5 n.º 10 (vigor 1900-01-01). The n.º 7 b) to e) amounts for a use in the
semester of `t` are due to the DGTF by the tenth working day of the next semester (search bounded to 60 days). -/
def prazoTransferenciaDGTF (feriados : List Date) (t : Date) : Option Date :=
  nthDiaUtil feriados 60 (inicioSemestreSeguinte t) 10

/-- Sanity check: a use in March 2022 with no holidays is due by Thursday 2022-07-14. -/
example : prazoTransferenciaDGTF [] ⟨2022, 3, 15⟩ = some ⟨2022, 7, 14⟩ := by decide +kernel

/-! ## Art. 8 — budget alterations -/

/-- Source: Lei 12/2022 [corpo] art. 8 n.º 5 (vigor 1900-01-01). For Mar 2020 or PDR 2020, an alteration that reduces
the budgeted national counterpart in Portugal 2020 / 2030 co-financed projects needs prior authorization of the
ministers listed. -/
def alteracaoMarPDRPermitida (marOuPDR reduzContrapartida autorizacaoPrevia : Bool) : Bool :=
  !(marOuPDR && reduzContrapartida) || autorizacaoPrevia

/-- Target budget of the FAMI counterpart (art. 8 n.º 6). -/
inductive DestinoFAMI where
  | acm
  | sef
  deriving DecidableEq, Repr

/-- FAMI project types relevant to art. 8 n.º 6. -/
inductive ProjetoFAMI where
  | migrantesRefugiados
  | asiloFluxosRetorno
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 8 n.º 6 (vigor 1900-01-01). National counterpart for private-entity FAMI
projects: 25 % of eligible expenses (exact, 10⁻⁵ cent), to the ACM budget for migrant / refugee projects or to the SEF
budget for asylum, migration-flow and return projects; none otherwise. -/
def contrapartidaFAMI (p : ProjetoFAMI) (despesasElegiveis : Cents) : Option (DestinoFAMI × Int) :=
  match p with
  | .migrantesRefugiados => some (.acm, scaled despesasElegiveis 25000)
  | .asiloFluxosRetorno => some (.sef, scaled despesasElegiveis 25000)
  | .outro => none

/-- Source: Lei 12/2022 [corpo] art. 8 n.º 7 (vigor 1900-01-01). National counterpart for MFEEE 2014-2021 projects
of the Programa Conciliação e Igualdade de Género: 15 % of eligible expenses, to the CIG budget. -/
def contrapartidaCIG (despesasElegiveis : Cents) : Int := scaled despesasElegiveis 15000

/-! ## Art. 10 — retention of transfers -/

/-- Recipient of State Budget transfers (art. 10). -/
inductive Destinatario where
  | organismoAutonomo
  | regiaoAutonoma
  | autarquia
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 10 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Amount retained from a transfer for
due and payable debts to CGA, ADSE, SNS, social security and DGTF: the debt up to the transfer; for a Region also at
most 5 % of the annual transfer (floored to the cent); for an autarquia only what Lei 73/2013 allows (parameter). -/
def retencao (d : Destinatario) (debitos transferencia transferenciaAnual retencaoLei73 : Cents) : Cents :=
  match d with
  | .organismoAutonomo => min debitos transferencia
  | .regiaoAutonoma => min (min debitos transferencia) (transferenciaAnual * 5 / 100)
  | .autarquia => min (min debitos transferencia) retencaoLei73

/-- The retention from a Region never exceeds 5 % of the annual transfer. -/
theorem retencao_regiao_teto (deb tr anual l : Cents) :
    retencao .regiaoAutonoma deb tr anual l * 100 ≤ 5 * anual := by
  show min (min deb tr) (anual * 5 / 100) * 100 ≤ 5 * anual
  have h1 : min (min deb tr) (anual * 5 / 100) ≤ anual * 5 / 100 := Int.min_le_right _ _
  have h2 : anual * 5 / 100 * 100 ≤ anual * 5 := Int.ediv_mul_le _ (by decide)
  unfold Cents at *
  omega

/-- Source: Lei 12/2022 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Transfers may be retained and advances refused while
legally required information is not supplied in time for reasons imputable to the bodies, until it is cured. -/
def podeReterPorInformacao (informacaoEmFalta imputavel sanada : Bool) : Bool :=
  informacaoEmFalta && imputavel && !sanada

/-! ## Art. 17 — mobility -/

/-- Source: Lei 12/2022 [corpo] art. 17 n.º 1 (vigor 1900-01-01). New end of an extended mobility: 31 December 2022. -/
def fimProrrogado : Date := ⟨2022, 12, 31⟩

/-- Source: Lei 12/2022 [corpo] art. 17 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). A mobility may be extended to
2022-12-31 by agreement of the parties when its maximum term falls in 2022 (existing at the entry into force), or
(n.º 2) has ended by the entry into force. `n2Ampla` selects the literal reading of n.º 2 (any earlier term) or the
reading framed by n.º 1 (terms in 2022 only). A cedência de interesse público (LTFP art. 243) also needs a favourable
parecer of the supervising minister, or in autarquias of the president of the executive body. -/
def prorrogavel (n2Ampla : Bool) (entradaVigor fimMaximo : Date) (acordo cedencia parecerFavoravel : Bool) : Bool :=
  let n1 := decide (fimMaximo.y = 2022) && decide (entradaVigor ≤ fimMaximo)
  let n2 := decide (fimMaximo ≤ entradaVigor) && (n2Ampla || decide (fimMaximo.y = 2022))
  acordo && (n1 || n2) && (!cedencia || parecerFavoravel)

/-- The two readings of n.º 2 differ for a mobility that ended before 2022. -/
theorem leituras17_diferem :
    prorrogavel true ⟨2022, 6, 28⟩ ⟨2021, 3, 1⟩ true false false = true ∧
    prorrogavel false ⟨2022, 6, 28⟩ ⟨2021, 3, 1⟩ true false false = false := by decide

/-! ## Art. 22 — QUAR -/

/-- Weights in the QUAR, milli-percent. -/
structure PesosQUAR where
  gestaoTrabalhadores : Rate
  simplexOPP : Rate
  avaliacaoCidadaos : Rate

/-- Total weight of the art. 22 n.º 1 objectives. -/
def PesosQUAR.total (p : PesosQUAR) : Rate := p.gestaoTrabalhadores + p.simplexOPP + p.avaliacaoCidadaos

/-- Source: Lei 12/2022 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Reading A: the n.º 1 objectives weigh at least 50 %
of the QUAR, and citizen evaluation (n.º 1 c)) at least half of that set's weight. -/
def quarConformeA (p : PesosQUAR) : Bool :=
  decide (50000 ≤ p.total) && decide (p.total ≤ 2 * p.avaliacaoCidadaos)

/-- Source: Lei 12/2022 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Reading B: at least 50 %, and citizen evaluation at
least half of the 50 % floor (25 %). -/
def quarConformeB (p : PesosQUAR) : Bool :=
  decide (50000 ≤ p.total) && decide (25000 ≤ p.avaliacaoCidadaos)

theorem quarA_implica_quarB (p : PesosQUAR) : quarConformeA p = true → quarConformeB p = true := by
  simp [quarConformeA, quarConformeB, PesosQUAR.total]
  unfold Rate at *
  omega

theorem quarB_nao_implica_quarA :
    quarConformeB ⟨40000, 20000, 25000⟩ = true ∧ quarConformeA ⟨40000, 20000, 25000⟩ = false := by decide

/-! ## Art. 28 — notarial licences -/

/-- Source: Lei 12/2022 [corpo] art. 28 (vigor 1900-01-01). A notary's or notarial officer's licence under Estatuto do
Notariado art. 107 n.º 4 / art. 108 n.º 2 that lapses in 2022 is extended by one more year on request. -/
def caducidadeLicenca (caducidade : Date) (requerido : Bool) : Date :=
  if requerido && caducidade.y == 2022 then ⟨caducidade.y + 1, caducidade.m, caducidade.d⟩ else caducidade

/-- 2022 and 2023 have the same month lengths, so the extended date is always a real date. -/
theorem caducidade_valida (c : Date) (r : Bool) (h : c.valid = true) : (caducidadeLicenca c r).valid = true := by
  unfold caducidadeLicenca
  split
  · rename_i hc
    simp at hc
    obtain ⟨_, hy⟩ := hc
    have : Date.daysInMonth (c.y + 1) c.m = Date.daysInMonth c.y c.m := by
      rw [hy]; unfold Date.daysInMonth; split <;> simp [Date.isLeap]
    simp only [Date.valid] at h ⊢
    rw [this]; exact h
  · exact h

/-! ## Art. 36 — higher-education hiring -/

/-- Inputs of art. 36 (cents). -/
structure ContratacaoIES where
  despesasPessoal2021 : Cents
  despesasPessoal2022 : Cents
  encargosContratacoes : Cents
  acrescimoN2 : Cents

/-- Source: Lei 12/2022 [corpo] art. 36 n.º 1, n.º 2 (vigor 1900-01-01). Hiring cost within 5 % of personnel
expenses paid in 2021, plus the PREVPAP / DL 45/2016 / DL 57/2016 charges. -/
def dentroLimiteIES (c : ContratacaoIES) : Bool :=
  decide (c.encargosContratacoes * cem ≤ scaled c.despesasPessoal2021 5000 + c.acrescimoN2 * cem)

/-- Source: Lei 12/2022 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Prior opinion of the finance and science ministers
is waived when personnel expenses rise by at most 3 % over 2021. -/
def parecerDispensado (c : ContratacaoIES) : Bool :=
  decide ((c.despesasPessoal2022 - c.despesasPessoal2021) * cem ≤ scaled c.despesasPessoal2021 3000)

/-- Source: Lei 12/2022 [corpo] art. 36 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). Hiring in 2022 is allowed within the
limit (with prior opinion unless waived), or as fixed-term teaching / research staff paid exclusively from FCT, own or
EU-fund revenue (outside n.º 1), or beyond the limits by exceptional prior opinion. -/
def contratacaoIESPermitida (c : ContratacaoIES) (parecerPrevio financiamentoExclusivo parecerExcecional : Bool) :
    Bool :=
  (dentroLimiteIES c && (parecerDispensado c || parecerPrevio)) || financiamentoExclusivo || parecerExcecional

/-! ## Art. 37 — pay in the SNS -/

/-- Source: Lei 12/2022 [corpo] art. 37 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Pay (including supplements and
night / rest-day / holiday premiums) of an SNS EPE employment contract may not exceed that of the corresponding
public-function career, unless authorized by the health minister. -/
def remuneracaoSNSPermitida (proposta correspondenteFP : Cents) (autorizacaoSaude : Bool) : Bool :=
  decide (proposta ≤ correspondenteFP) || autorizacaoSaude

/-- Source: Lei 35/2014 [anexo] art. 120 n.º 3 (vigor 1900-01-01). Overtime limits may be exceeded if overtime pay is
not above 60 % of base pay. -/
def limiteLTFP : Rate := 60000

/-- Source: Lei 12/2022 [corpo] art. 37 n.º 6 (vigor 1900-01-01). INEM, in exceptional time-limited situations
recognized by RCM: the LTFP limit "aumentado em 20 %", relative reading (60 % × 1,2 = 72 %). -/
def limiteINEMRelativo : Rate := limiteLTFP * 120 / 100

/-- Source: Lei 12/2022 [corpo] art. 37 n.º 6 (vigor 1900-01-01). Same, reading "20 %" as percentage points (80 %). -/
def limiteINEMPontos : Rate := limiteLTFP + 20000

/-- Overtime pay `ot` against base pay `base` is within a cap `lim` (milli-percent). -/
def dentroLimite (lim : Rate) (ot base : Cents) : Bool := decide (ot * cem ≤ base * lim)

/-- The readings differ exactly when overtime pay is above 72 % and at most 80 % of base pay. -/
theorem leituras37_diferem_iff (ot base : Cents) (hb : 0 ≤ base) :
    dentroLimite limiteINEMRelativo ot base ≠ dentroLimite limiteINEMPontos ot base ↔
      base * 72000 < ot * cem ∧ ot * cem ≤ base * 80000 := by
  simp only [dentroLimite, limiteINEMRelativo, limiteINEMPontos, limiteLTFP, cem]
  by_cases h1 : ot * 100000 ≤ base * 72000 <;> by_cases h2 : ot * 100000 ≤ base * 80000 <;>
    simp [h1, h2] <;> unfold Cents at * <;> omega

/-! ## Art. 38 — overtime of specialist doctors in emergency services -/

/-- Source: Lei 12/2022 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Premium on the `n`-th overtime hour of the year of a
specialist doctor in external hospital emergency: none up to the 250th, 25 % from the 251st to the 499th inclusive,
50 % from the 500th. -/
def taxaHora (n : Nat) : Rate :=
  if n ≤ 250 then 0 else if n ≤ 499 then 25000 else 50000

/-- Source: Lei 12/2022 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Total premium (10⁻⁵ cent) for `h` overtime hours,
`p` being the ordinary overtime pay per hour. -/
def acrescimoTotal (p : Cents) : Nat → Int
  | 0 => 0
  | h + 1 => acrescimoTotal p h + p * taxaHora (h + 1)

/-- Every hour above the 250th falls in exactly one tier. -/
theorem taxa_hora_cobre (n : Nat) (h : 251 ≤ n) : taxaHora n = 25000 ∨ taxaHora n = 50000 := by
  unfold taxaHora
  split
  · omega
  · split <;> simp

theorem taxa_hora_nonneg (n : Nat) : 0 ≤ taxaHora n := by
  unfold taxaHora
  split
  · decide
  · split <;> decide

/-- The total premium never decreases with more hours. -/
theorem acrescimo_monotono (p : Cents) (hp : 0 ≤ p) (h k : Nat) (hk : h ≤ k) :
    acrescimoTotal p h ≤ acrescimoTotal p k := by
  induction k with
  | zero => have : h = 0 := by omega
            subst this; exact Int.le_refl _
  | succ k ih =>
    rcases Nat.lt_or_ge h (k + 1) with hlt | hge
    · have := ih (by omega)
      have hn : 0 ≤ p * taxaHora (k + 1) := Int.mul_nonneg hp (taxa_hora_nonneg _)
      simp only [acrescimoTotal]; unfold Cents Rate at *; omega
    · have : h = k + 1 := by omega
      subst this; exact Int.le_refl _

/-- Cliff values: 250 hours carry no premium; 251 to 499 at 25 %; the 500th at 50 %. -/
example : acrescimoTotal 1 250 = 0 ∧ acrescimoTotal 1 251 = 25000 ∧ taxaHora 499 = 25000 ∧ taxaHora 500 = 50000 := by
  decide +kernel

/-! ## Art. 40 — SNS fixed-term and replacement contracts -/

/-- Contract kinds under art. 40. -/
inductive ContratoSNS where
  | termoIncertoSubstituicao   -- n.º 1
  | termoCerto (meses : Nat)   -- n.º 2
  | semTermoSubstituicao       -- n.º 3
  deriving DecidableEq, Repr

/-- Source: Lei 12/2022 [corpo] art. 40 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5, n.º 7 (vigor 1900-01-01). Lawfulness of a
contract signed by the top management body: n.º 1 to replace a temporarily absent professional; n.º 2 at most six
months, non-permanent functions, shortage that may compromise care; n.º 3 only in SEE entities, not for medical staff,
to replace a definitive departure. In n.º 1 and 3: one hire per replaced worker, no increase in headcount or costs.
Acts in breach are null (`false`). -/
def contratoSNSValido (c : ContratoSNS) (ausenciaTemporaria insuficienciaCompromete funcoesPermanentes
    entidadeSEE pessoalMedico cessacaoDefinitiva umPorUm semAumento : Bool) : Bool :=
  match c with
  | .termoIncertoSubstituicao => ausenciaTemporaria && umPorUm && semAumento
  | .termoCerto meses => decide (meses ≤ 6) && insuficienciaCompromete && !funcoesPermanentes
  | .semTermoSubstituicao => entidadeSEE && !pessoalMedico && cessacaoDefinitiva && umPorUm && semAumento

/-- Source: Lei 12/2022 [corpo] art. 40 n.º 6 (vigor 1900-01-01). Communication to ACSS and DGO within 10 working
days counted from the day after the contract takes effect (search bounded to 60 days). -/
def prazoComunicacaoContrato (feriados : List Date) (efeitos : Date) : Option Date :=
  nthDiaUtil feriados 60 (efeitos.addDays 1) 10

/-! ## Art. 43 — retired doctors -/

/-- Source: Lei 12/2022 [corpo] art. 43 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Monthly income (10⁻⁵ cent) of a
retired doctor working under DL 89/2010: the pension plus 75 % of the pay of the category held at retirement; if the
contracted weekly hours (averaged over the month's weeks) are below the regime held at retirement, the 75 % is
proportional (floored). -/
def rendimentoMedicoAposentado (pensao remuneracao : Cents) (semanas : List Nat) (regime : Nat) : Int :=
  let soma := semanas.foldl (· + ·) 0
  let n := semanas.length
  let pleno := scaled remuneracao 75000
  let parte := if n = 0 ∨ regime = 0 ∨ regime * n ≤ soma then pleno else pleno * soma / (regime * n)
  pensao * cem + parte

/-- Source: Lei 12/2022 [corpo] art. 43 n.º 4 (vigor 1900-01-01). The article applies (also to ongoing situations, on
declaration) from the first day of the month after the entry into force of the law. -/
def inicioEfeitos43 (entradaVigor : Date) : Date :=
  if entradaVigor.m = 12 then ⟨entradaVigor.y + 1, 1, 1⟩ else ⟨entradaVigor.y, entradaVigor.m + 1, 1⟩

theorem inicio_efeitos_posterior (ev : Date) (h : ev.valid = true) : ev < inicioEfeitos43 ev := by
  unfold Date.valid at h
  simp at h
  have hdm : ∀ y m, Date.daysInMonth y m ≤ 31 := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  have hd : ev.d ≤ 31 := Nat.le_trans h.2 (hdm _ _)
  unfold inicioEfeitos43
  split <;> show Date.key _ < Date.key _ <;> simp [Date.key] <;> omega

/-- Working full regime or more, the doctor gets the full 75 %. -/
theorem pleno_se_regime_cumprido (pensao rem : Cents) (r : Nat) :
    rendimentoMedicoAposentado pensao rem [r, r, r, r] r = pensao * cem + scaled rem 75000 := by
  simp [rendimentoMedicoAposentado]
  omega

/-! ## Art. 48 — water and sanitation workers -/

/-- Source: Lei 12/2022 [corpo] art. 48 n.º 1 (vigor 1900-01-01). Transition to the municipal staff map, by written
tripartite agreement: in 2022 on cedência de interesse público to the autarquia that internalized the service,
directly assigned to it and considered necessary. Contract permanent or fixed-term, "celebrado há pelo menos um ano":
`umAnoAmbos` applies the one-year condition to both kinds (reading A) or only to fixed-term ones (reading B). -/
def podeTransitar (umAnoAmbos : Bool) (permanente : Bool) (celebracao referencia : Date)
    (cedencia2022 afetoDireto necessario acordoTripartido : Bool) : Bool :=
  let umAno := decide ((⟨celebracao.y + 1, celebracao.m, celebracao.d⟩ : Date) ≤ referencia)
  (if permanente && !umAnoAmbos then true else umAno) &&
    cedencia2022 && afetoDireto && necessario && acordoTripartido

theorem leituras48_diferem :
    podeTransitar true true ⟨2022, 1, 10⟩ ⟨2022, 9, 1⟩ true true true true = false ∧
    podeTransitar false true ⟨2022, 1, 10⟩ ⟨2022, 9, 1⟩ true true true true = true := by decide

/-! ## Art. 53 — SOE debt -/

/-- Source: Lei 12/2022 [corpo] art. 53 n.º 1 (vigor 1900-01-01). Global growth of SOE debt (remunerated financing
corrected by paid-up capital, excluding investment; the measure is a parameter) limited to 2 %. -/
def endividamentoCumpre (anterior atual : Cents) : Bool := decide (atual * 100 ≤ anterior * 102)

/-! ## Art. 55 — management incentives -/

/-- Source: Lei 12/2022 [corpo] art. 55 n.º 5 (vigor 1900-01-01). Arrears worsen when payments overdue by more than 90
days at end-2022, plus additional budget appropriations over the initial budget, exceed the arrears at end-2021. -/
def agravamentoPagamentosAtraso (atraso90d2022 dotacoesAdicionais atraso2021 : Cents) : Bool :=
  decide (atraso2021 < atraso90d2022 + dotacoesAdicionais)

/-- Source: Lei 12/2022 [corpo] art. 55 n.º 4 (vigor 1900-01-01). Last day for the audit body to
report, after the legal certification of the 2022 accounts. -/
def fimReporte55 (certificacao : Date) : Date :=
  Date.ofDays (ccEnd calendario certificacao.toDays 10)

/-- The 10th day is Sunday, 30 April 2023, and Monday, 1 May, is a holiday. -/
example : fimReporte55 ⟨2023, 4, 20⟩ = ⟨2023, 5, 2⟩ := by decide +kernel

/-- Source: Lei 12/2022 [corpo] art. 55 n.º 6 (vigor 1900-01-01). Last day for the finance
minister's contrary decision. -/
def fimDecisao55 (certificacao : Date) : Date := fimDiasUteis certificacao 60

/-- Source: Lei 12/2022 [corpo] art. 55 n.º 7 (vigor 1900-01-01). Last day for the board to reply to
the n.º 4 communication. -/
def fimContraditorio55 (comunicacao : Date) : Date := fimDiasUteis comunicacao 20

/-- Source: Lei 12/2022 [corpo] art. 55 n.º 6 (vigor 1900-01-01). On the day `hoje`: management
incentives refused, and board dissolved because the period to decide is over without a contrary
decision. -/
def consequenciasAgravamento (agravamento : Bool) (certificacao hoje : Date)
    (decisaoContraria : Option Date) : Bool × Bool :=
  (agravamento, agravamento && emFalta (fimDecisao55 certificacao) hoje decisaoContraria)

/-- Accounts certified on 1 March 2023: the board is dissolved from 30 May, and not on 1 May. -/
example : [⟨2023, 5, 1⟩, ⟨2023, 5, 29⟩, ⟨2023, 5, 30⟩].map (fun hoje =>
    (consequenciasAgravamento true ⟨2023, 3, 1⟩ hoje none).2) = [false, false, true] := by
  decide +kernel

/-- Accounts certified on the first day of any month from January to June 2023: the contraditório
that follows a report made on its last day ends before the period to decide. -/
theorem contraditorio_antes_da_decisao_2023 : ∀ m ∈ [1, 2, 3, 4, 5, 6],
    fimContraditorio55 (fimReporte55 ⟨2023, m, 1⟩) < fimDecisao55 ⟨2023, m, 1⟩ := by
  decide +kernel

/-- Accounts certified on 1 March 2023: a report on the 41st working day, 2 May, leaves the
contraditório running after the period to decide. -/
theorem reporte_tardio_excede_2023 :
    fimDecisao55 ⟨2023, 3, 1⟩ < fimContraditorio55 ⟨2023, 5, 2⟩ := by
  decide +kernel

end Law.Acts.Lei_12_2022.P037
