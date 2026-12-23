import Law.Common
import Law.Prazos.Counting

/-!
# RGICSF (DL 298/1992): MREL of subsidiaries, joint decisions, sale to retail investors, temporary administrators

## Articles formalized
138.º-BB (common rules on subordination), 138.º-BD (requirement of subsidiaries), 138.º-BE (waivers), 138.º-BG
(transition periods), 138.º-BH, 138.º-BJ, 138.º-BK, 138.º-BL (joint and individual decisions), 138.º-BN (reporting),
138.º-BR (sale to non-professional investors), 143.º (fiscal commission), 145.º-A and 145.º-G (administrators
appointed by the Banco de Portugal), 145.º-B (coordination in groups).

## Modelling choices and readings
* "MREL" abbreviates "requisito mínimo de fundos próprios e créditos elegíveis". Amounts are natural numbers of cents.
  Amounts fixed by Regulation (EU) 575/2013 (own-funds requirements, total risk exposure, total exposure measure) are
  inputs. Percentages are compared by cross-multiplication, without rounding.
* Assessments of the Banco de Portugal (BdP) are Boolean or numeric inputs. A `pode...` definition says that the legal
  conditions of a power are met, not that the BdP must use it.
* Periods: art. 12-A n.º 1 (vigor 2022-12-10) says «Salvo norma especial em contrário, os prazos
  estabelecidos no presente diploma são contínuos, sem prejuízo do disposto no número seguinte». The
  three and five days of 145.º-B are therefore consecutive calendar days, given as day numbers; the
  day of the triggering event is not counted. Periods in months and years run by calendar date
  (`Law.Prazos.addMonths`, Código Civil 279.º c)). The end of a period for an act (the four months
  of 138.º-BH, the month of the EBA, the three days of 145.º-B n.º 5 and the five of its n.ºs 6 and
  9) moves from a Sunday or holiday to the next open day (`fimPrazo`, Código Civil 279.º e)), for
  any calendar `C`. The three days of 145.º-B n.º 12 do not move: they are how long a decision stays
  suspended, not a period for an act. Art. 12-A n.ºs 2 and 3 interrupt only the periods «de 30 dias
  ou de um mês» for the exercise of powers of the BdP: not those of 145.º-B, nor the month of the
  EBA below.
* 138.º-BB n.º 4: "se os direitos [...] estiverem plenamente reconhecidos" is encoded as a condition, as written. The
  article does not say how derivatives are treated when the condition fails; here they are then left out.
* 138.º-BD n.º 8: the size of the reduction or increase is left to the BdP and is an input.
* 138.º-BG n.º 5: "aumento gradual" is read as non-decreasing requirements, none above the final one; an incomplete
  last period of 12 months counts as a period.
* 138.º-BJ n.º 3 and 138.º-BK n.º 3 do not say when the month of the European Banking Authority (EBA) starts; the start
  is an input.
* 138.º-BH n.º 1: the joint decision is an agreement between authorities, not an answer, so one from
  before the start of the process counts; one taken after the four months does not.
* 138.º-BJ and 138.º-BK n.º 2: until the four months end the state is `negociacao`, even if the EBA
  was asked or has already decided, because n.º 1 presupposes that those months have passed without
  a joint decision. In the other reading the BdP waits for the EBA, and follows it, from the
  request on, as `P004` does for 138.º-AF.
* 138.º-BN n.º 3: "periodicidade superior" is read as more frequent reporting. The "138.º-AO38" of n.º 5 is 138.º-AO
  with a footnote mark glued to it. Element e) is not covered by the exemption of n.º 4, which names only d).
* 138.º-BR n.º 3: the 10 % is measured on all the holdings in the covered instruments, the new purchase included (n.º 2
  makes the investor report existing ones). The minimum of 10 000 € applies to the initial investment in each one.
* 143.º n.º 6: "prorrogável até ao máximo de dois anos" is read as a total of two years; `leituras143` compares the
  reading in which the extension itself may last two years.
* 145.º-A n.º 6 and 145.º-G n.º 7: "prorrogável por igual período" is read as one extension as long as the first term.

## Findings
* `limiar_filial_base_propria`, `cumpre_montante_iff`, `exemplo138BD`: 138.º-BD n.ºs 2 and 4 divide
  the amount computed for the *subsidiary* by the exposure «da entidade de resolução» (the words of
  138.º-AV n.ºs 2 and 4, where they fit). The percentage they refer to is another: by 138.º-AO n.º 2
  a) it is «Do montante total das posições em risco da instituição de crédito». Only this mismatch
  of denominators is claimed. That a subsidiary complies with a fraction of the amount of n.º 1 or
  n.º 3 is not: it holds only if the percentage of 138.º-BD is applied to the subsidiary's own
  exposure, as the three theorems do to show the mismatch. With one denominator to compute and to
  comply, the requirement is the amount itself.
* `equivalente_literal_acima_150`, `leituras138BN`: 138.º-BN n.º 4 exempts from element d) the
  institutions whose own funds and eligible credits are «equivalente, à data da comunicação, a 150 %
  do requisito mínimo». The norm wants a minimum and the word does not say it. Only this defect of
  the wording is claimed. That an institution at 151 % must report while one at 150 % need not is
  not: it takes «equivalente» as strict equality, against the purpose of the exemption
  (`isentoPeloMenos` encodes "at least").
* `individual_antes_do_fim_da_conjunta`, `conjunta_sem_inicio` (depends on the reading): 145.º-B n.º
  6 counts the five days for a joint decision from "a notificação prevista no n.º 4", n.º 9 counts
  the five days after which the BdP may decide alone from "a notificação prevista nos n.os 1 e 3"
  (the opening of the consultation). If the first is the notification of the decision, the BdP may
  decide alone while the joint period still runs, and for a parent undertaking (n.ºs 1-2) n.º 4
  never applies, so n.º 6 has no start. If there is a single period, as n.ºs 10 b) and 11 suggest by
  citing only that of n.º 6, and "a notificação prevista no n.º 4" is the one n.º 4 itself mentions
  ("Na sequência da notificação e da consulta prevista no número anterior"), both start on the same
  day for a subsidiary; for a parent undertaking n.º 2 has the equivalent words.
* `alvo145B_4_errado`: 145.º-B n.º 4 provides for temporary administrators "para a empresa-mãe" in the case of n.º 3, where the
  conditions are met by the *subsidiary* and the BdP supervises only that subsidiary; n.º 9 speaks of "a instituição
  sujeita à sua supervisão".

## Observations (not claimed as errors)
* `carteira_minima138BR`, `maximo_quatro138BR`: the two limits of 138.º-BR n.º 3 together bar any investor with a portfolio under
  100 000 €, and allow at most four different instruments under 500 000 €; from 500 000 € neither limit applies.
* `semDesacordo_semPedido_sem_regra`: 138.º-BH n.º 7 sends every lack of a joint decision to
  138.º-BJ to 138.º-BL, but n.º 1 of 138.º-BJ and of 138.º-BK covers only the one «devido a um
  desacordo». Without a disagreement there is a rule only if the EBA was asked in time (n.º 2 does
  not require a disagreement) and answers; if it is silent, n.º 3 leads back to n.º 1.
* `consulta_esgotada_fecha_ABE`: 145.º-B n.º 10 a) closes the referral to the EBA when the three-day consultation ends, so a
  decision notified after that end can never be referred.
* `subordinacao_apos_resolucao`: after a bail-in, 138.º-BG n.º 7 suspends for two years the minimum of 138.º-AW but not the subordination
  amount of 138.º-AZ.

## Left out
* 138.º-BB n.º 1 a) to c), e), f); 138.º-BD n.º 9; 138.º-BG n.ºs 3-4: lists of matters to be weighed, without a stated effect.
* 138.º-BH n.ºs 1 a) to c), 2 and 3: which authorities take part, in what capacity, and what the joint decision may contain.
* 138.º-BN n.º 1 e) i) to iii): the detail of the information on each element.
* 143.º n.ºs 3, 4, 7, 10, 145.º-A n.ºs 2-5, 8, 12, 14 and 145.º-G n.ºs 1-3, 5-6, 9-11: duties, powers, pay and publication without a
  computable condition.
* 145.º-A n.º 11: the BdP may also appoint a fiscal commission (143.º applies). 145.º-B n.ºs 7, 8, 11: form of the joint decision, help of the EBA, matters to be weighed.
-/

namespace Law.Acts.DL_298_1992.P006
open Law
open Law.Prazos (addMonths Cal roll ccOpen)

/-- End of a period for an act whose last day is `ultimo` (a day number): that day or, if it is a
Sunday or holiday, the next open day.

Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 e)
(vigor 1900-01-01). -/
def fimPrazo (C : Cal) (ultimo : Nat) : Nat := roll (ccOpen C) ultimo

/-! ## Art. 138.º-BB: common rules on the subordination amount -/

/-- A credit that may escape the bail-in of the resolution entity. `graduacao`: rank in insolvency, a larger number
being paid earlier. `excluido`: excluded by 145.º-U n.º 6; `exclusaoProvavel`: reasonable probability of exclusion under
145.º-U n.º 9; both according to the resolution plan. -/
structure CreditoBB where
  valor : Nat
  graduacao : Nat
  excluido : Bool
  exclusaoProvavel : Bool

/-- Source: DL 298/1992 [corpo] art. 138-BB n.º 1 d) (vigor 2025-03-22). Amount of the credits excluded, or probably
excluded, from bail-in that rank equal to or below some eligible credit (`elegiveis`: ranks of the eligible credits). -/
def montanteExcluido138BB (creditos : List CreditoBB) (elegiveis : List Nat) : Nat :=
  ((creditos.filter fun c =>
    (c.excluido || c.exclusaoProvavel) && elegiveis.any (fun g => decide (c.graduacao ≤ g))).map (·.valor)).sum

/-- Source: DL 298/1992 [corpo] art. 138-BB n.º 2 (vigor 2025-03-22). Whether the amount `excluidos` is significant
compared with own funds and eligible credits `fpce`: never up to 5 %; above 5 % the BdP assesses it (`avaliacaoBdP`). -/
def significativo138BB (excluidos fpce : Nat) (avaliacaoBdP : Bool) : Bool :=
  if 100 * excluidos ≤ 5 * fpce then false else avaliacaoBdP

/-- What own funds are held for. -/
inductive Finalidade
  | subordinacaoAZ | subordinacaoBA | outra
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-BB n.º 3 (vigor 2025-03-22). Own funds held to meet the amounts set under
138.º-AZ and 138.º-BA may also be used for the combined buffer requirement. This rule says nothing on other own funds. -/
def usoCumulativo138BB (f : Finalidade) : Bool :=
  match f with
  | .subordinacaoAZ | .subordinacaoBA => true
  | .outra => false

/-- Source: DL 298/1992 [corpo] art. 138-BB n.º 3 (vigor 2025-03-22). Final part: for those own funds the restriction on
distributions of 138.º-AM does not apply, even if its own conditions (`condicoesAM`) are met. -/
def restricaoAM (f : Finalidade) (condicoesAM : Bool) : Bool :=
  !usoCumulativo138BB f && condicoesAM

/-- Source: DL 298/1992 [corpo] art. 138-BB n.º 4 (vigor 2025-03-22). Total liabilities for this section: obligations from
derivatives are included if the counterparty's netting and novation rights are fully recognised. -/
def totalPassivos138BB (outrosPassivos derivados : Nat) (compensacaoReconhecida : Bool) : Nat :=
  outrosPassivos + if compensacaoReconhecida then derivados else 0

/-! ## Art. 138.º-BD: requirement of subsidiaries -/

/-- Combined buffer requirement after write-down, conversion or resolution, by component (definition in 138.º-B n.º 2 g)). -/
structure Reservas where
  conservacao : Nat
  contraciclica : Nat
  gsii : Nat
  osii : Nat
  riscoSistemico : Nat

def Reservas.combinado (r : Reservas) : Nat :=
  r.conservacao + r.contraciclica + r.gsii + r.osii + r.riscoSistemico

/-- Source: DL 298/1992 [corpo] art. 138-BD n.º 7 (vigor 2025-03-22). The "montante adequado" of n.º 6: the combined buffer
requirement less the institution-specific countercyclical buffer. -/
def montanteAdequado138BD (r : Reservas) : Nat := r.combinado - r.contraciclica

/-- Source: DL 298/1992 [corpo] art. 138-BD n.º 8 (vigor 2025-03-22). The amount of n.º 7 is reduced (by `reducao`) if the BdP
finds it feasible and credible that the amount suffices for autonomous market funding without extraordinary public
support and for the critical functions (`suficiente`); it is increased (by `aumento`) if the BdP finds that necessary for
the same ends during at most one year (`necessario`). -/
def montanteAjustado138BD (base : Nat) (suficiente : Bool) (reducao : Nat) (necessario : Bool) (aumento : Nat) : Nat :=
  if suficiente then base - reducao else if necessario then base + aumento else base

/-- Amounts for one subsidiary covered by 138.º-BC. `...Pos`: the amount needed to keep meeting the requirement after the
write-down or conversion of 145.º-I or after the resolution of the group. `adicionais`: additional own-funds
requirements under the RGICSF; `adicionaisPos` already carries the increase or reduction of n.º 5 b). -/
structure FilialBD where
  fundosProprios : Nat
  adicionais : Nat
  fundosPropriosPos : Nat
  adicionaisPos : Nat
  alavancagem : Nat
  alavancagemPos : Nat

/-- Source: DL 298/1992 [corpo] art. 138-BD n.º 1, 5 and 6 (vigor 2025-03-22). Amount for the risk-based requirement
(138.º-AO n.º 2 a)): loss absorption, plus recapitalisation, plus `reforco`, the increase the BdP may add to point b) under
n.º 6 for market funding during at most one year (n.ºs 7-8; `none` if it adds none). The `Pos` amounts use the most recent
values reported, adjusted for the resolution strategy (n.º 5 a)). -/
def montanteRisco138BD (f : FilialBD) (reforco : Option Nat) : Nat :=
  (f.fundosProprios + f.adicionais) + (f.fundosPropriosPos + f.adicionaisPos + reforco.getD 0)

/-- Source: DL 298/1992 [corpo] art. 138-BD n.º 3 (vigor 2025-03-22). Amount for the leverage-based requirement (138.º-AO n.º 2
b)): the leverage requirement before, plus the one after write-down, conversion or resolution. -/
def montanteAlavancagem138BD (f : FilialBD) : Nat := f.alavancagem + f.alavancagemPos

/-- A requirement "expresso em termos percentuais": `montante` / `denominador`. -/
structure Percentagem where
  montante : Nat
  denominador : Nat

/-- Source: DL 298/1992 [corpo] art. 138-BD n.º 2 and 4 (vigor 2025-03-22). The percentage is the amount of n.º 1 (or n.º 3)
divided by the total risk exposure (or total exposure measure) of the *resolution entity*, as the text says. -/
def percentagem138BD (montante exposicaoEntidadeResolucao : Nat) : Percentagem :=
  ⟨montante, exposicaoEntidadeResolucao⟩

/-- An institution holding `detido` in own funds and eligible credits meets the
percentage `p` of its own exposure `exposicao` (138.º-AO n.º 2: "em percentagem [...] da instituição
de crédito"): detido / exposicao ≥ p. -/
def cumprePercentagem (p : Percentagem) (exposicao detido : Nat) : Prop :=
  p.montante * exposicao ≤ detido * p.denominador

/-- Source: DL 298/1992 [corpo] art. 138-BD n.º 10 (vigor 2025-03-22). The BdP must assess whether the instruments of 138.º-AR
suffice for the preferred strategy when the subsidiary's credits on the resolution entity of the same resolution group
are excluded from bail-in by 145.º-U n.º 6 i). -/
def deveAvaliarSuficiencia138BD (mesmoGrupoResolucao creditosExcluidosU6i : Bool) : Bool :=
  mesmoGrupoResolucao && creditosExcluidosU6i

/-- The countercyclical buffer never enters the amount of n.º 7. -/
theorem adequado_sem_contraciclica (r : Reservas) :
    montanteAdequado138BD r = r.conservacao + r.gsii + r.osii + r.riscoSistemico := by
  simp only [montanteAdequado138BD, Reservas.combinado]; omega

/-- Finding, in the denominators only. If the exposure of the resolution entity is `k` times that of
the subsidiary, the percentage of n.ºs 2 and 4, applied to the subsidiary's own exposure (138.º-AO
n.º 2), is met with one `k`-th of the amount of n.º 1 or n.º 3. This shows that the two bases do not
match; it is not what the subsidiary has to hold. -/
theorem limiar_filial_base_propria (montante expFilial detido k : Nat) (h : 0 < expFilial) :
    cumprePercentagem (percentagem138BD montante (k * expFilial)) expFilial detido ↔
      montante ≤ detido * k := by
  simp only [cumprePercentagem, percentagem138BD, ← Nat.mul_assoc]
  exact Nat.mul_le_mul_right_iff h

/-- With the percentage applied to the subsidiary's own exposure, holding exactly the amount of
n.º 1 (or 3) is enough if and only if the resolution entity's exposure is at least the subsidiary's;
the percentage reproduces the amount only when the two exposures are equal. -/
theorem cumpre_montante_iff (montante expFilial expResolucao : Nat) (h : 0 < montante) :
    cumprePercentagem (percentagem138BD montante expResolucao) expFilial montante ↔ expFilial ≤ expResolucao := by
  simp only [cumprePercentagem, percentagem138BD]
  exact Nat.mul_le_mul_left_iff h

/-- The mismatch in numbers: amount 1 600, subsidiary's exposure 10 000, resolution entity's
exposure 100 000 (any unit). With the entity's exposure as denominator, 160 would do; with the
subsidiary's own, 1 600 is needed. -/
theorem exemplo138BD :
    cumprePercentagem (percentagem138BD 1600 100000) 10000 160 ∧
    ¬ cumprePercentagem (percentagem138BD 1600 10000) 10000 1599 := by
  unfold cumprePercentagem percentagem138BD; decide

/-! ## Art. 138.º-BE: waivers -/

/-- Facts about an entity and its guarantor: the resolution entity of the same resolution group (n.º 1) or the parent
undertaking (n.º 2). -/
structure RelacaoBE where
  entidadeEmPortugal : Bool
  garanteEmPortugal : Bool
  mesmoGrupoResolucao : Bool
  /-- the guarantor meets its own MREL -/
  garanteCumpre : Bool
  /-- the guarantor meets the MREL on a consolidated basis -/
  garanteCumpreConsolidado : Bool
  /-- significant impediments of law or fact, existing or foreseen, to the prompt transfer of own funds or repayment of
  credits by the guarantor after a determination under 145.º-I n.º 2 -/
  impedimentos : Bool
  demonstraGestaoPrudente : Bool
  /-- declares, with the BdP's approval, that it guarantees the entity's commitments -/
  garanteCompromissos : Bool
  riscosNaoSignificativos : Bool
  procedimentosRiscoAbrangem : Bool
  votosDetidos : Nat
  votosTotais : Nat
  /-- right to appoint or remove the majority of the management body -/
  nomeiaMaioria : Bool

/-- Points c) to f), which n.ºs 1 and 2 of 138.º-BE state in the same terms. -/
def condicoesComunsBE (r : RelacaoBE) : Bool :=
  !r.impedimentos && ((r.demonstraGestaoPrudente && r.garanteCompromissos) || r.riscosNaoSignificativos) &&
  r.procedimentosRiscoAbrangem && (decide (r.votosTotais < 2 * r.votosDetidos) || r.nomeiaMaioria)

/-- Source: DL 298/1992 [corpo] art. 138-BE n.º 1 (vigor 2025-03-22). The BdP may waive the MREL of an entity of 138.º-BC n.ºs 1
to 3; the guarantor in `r` is the resolution entity of the same resolution group. -/
def podeDispensarN1 (r : RelacaoBE) : Bool :=
  r.entidadeEmPortugal && r.garanteEmPortugal && r.mesmoGrupoResolucao && r.garanteCumpre && condicoesComunsBE r

/-- Source: DL 298/1992 [corpo] art. 138-BE n.º 2 (vigor 2025-03-22). The same power when the guarantor in `r` is the entity's
parent undertaking, which must meet the MREL on a consolidated basis. -/
def podeDispensarN2 (r : RelacaoBE) : Bool :=
  r.entidadeEmPortugal && r.garanteEmPortugal && r.mesmoGrupoResolucao && r.garanteCumpreConsolidado &&
  condicoesComunsBE r

/-- Facts about a central body and an institution permanently affiliated to it. -/
structure OrganismoCentral where
  ambosEmPortugal : Bool
  mesmoGrupoResolucao : Bool
  responsabilidadeSolidaria : Bool
  garantiaIntegralDoCentral : Bool
  monitorizacaoConsolidada : Bool
  podeEmitirInstrucoes : Bool
  grupoCumpreConsolidado : Bool
  impedimentos : Bool

/-- Source: DL 298/1992 [corpo] art. 138-BE n.º 3 (vigor 2025-03-22). The BdP may waive, in whole or in part, the MREL of
138.º-BC n.º 5. Point d) (power to give instructions) is required only to waive the MREL of an affiliated institution
(`dispensaDaAssociada`), not that of the central body. -/
def podeDispensarN3 (o : OrganismoCentral) (dispensaDaAssociada : Bool) : Bool :=
  o.ambosEmPortugal && o.mesmoGrupoResolucao && (o.responsabilidadeSolidaria || o.garantiaIntegralDoCentral) &&
  o.monitorizacaoConsolidada && (!dispensaDaAssociada || o.podeEmitirInstrucoes) && o.grupoCumpreConsolidado &&
  !o.impedimentos

/-! ## Art. 138.º-BG: transition periods -/

/-- Dates that start a suspension under 138.º-BG (`none`: it did not happen). -/
structure FactosBG where
  /-- bail-in applied to the resolution entity (n.º 7 a)) -/
  recapitalizacaoInterna : Option Date
  /-- the entity's own capital reduction or conversion as an alternative measure (145.º-E n.º 2 b)), or the powers of 145.º-I
  used by the BdP, to avoid insolvency without resolution (n.º 7 b)) -/
  reducaoOuConversao : Option Date
  /-- the resolution entity comes to meet the conditions of 138.º-AW (n.º 8) -/
  condicoesAW : Option Date
  /-- the entity or its parent is identified as a global systemically important institution (n.º 9) -/
  identificacaoGSII : Option Date

/-- `t` falls within the `meses` months after the event. -/
def dentroDe (evento : Option Date) (meses : Nat) (t : Date) : Bool :=
  match evento with
  | none => false
  | some e => decide (e ≤ t) && decide (t ≤ addMonths e meses)

/-- Source: DL 298/1992 [corpo] art. 138-BG n.º 7 and 8 (vigor 1900-01-01). On day `t` the minimum amounts of 138.º-AW apply to a
resolution entity of relevant size: not in the two years after the events of n.º 7, nor in the three years after it
comes to meet the conditions of 138.º-AW. -/
def minimoAWAplicavel (f : FactosBG) (t : Date) : Bool :=
  !(dentroDe f.recapitalizacaoInterna 24 t || dentroDe f.reducaoOuConversao 24 t || dentroDe f.condicoesAW 36 t)

/-- Source: DL 298/1992 [corpo] art. 138-BG n.º 8 and 9 (vigor 1900-01-01). On day `t` the subordination amount of 138.º-AZ
applies: not in the three years after the entity comes to meet the conditions of 138.º-AW, nor in the three years after
the identification as a global systemically important institution. -/
def subordinacaoAZAplicavel (f : FactosBG) (t : Date) : Bool :=
  !(dentroDe f.condicoesAW 36 t || dentroDe f.identificacaoGSII 36 t)

/-- Source: DL 298/1992 [corpo] art. 138-BG n.º 1, 2, 5 and 6 (vigor 1900-01-01). The BdP sets a period of `meses` months that it finds
adequate (a new one after resolution, write-down or conversion; reviewable at any time) and communicates one MREL for
each 12 months of it, rising gradually to the requirement `final` due at the end. -/
def planoTransicao (meses final : Nat) (requisitos : List Nat) : Prop :=
  requisitos.length = (meses + 11) / 12 ∧ requisitos.Pairwise (· ≤ ·) ∧ ∀ r ∈ requisitos, r ≤ final

/-- With only a bail-in on record, the 138.º-AW minimum is suspended for two years but the 138.º-AZ amount applies at once. -/
theorem subordinacao_apos_resolucao (e t : Date) (h1 : e ≤ t) (h2 : t ≤ addMonths e 24) :
    minimoAWAplicavel ⟨some e, none, none, none⟩ t = false ∧
    subordinacaoAZAplicavel ⟨some e, none, none, none⟩ t = true := by
  simp [minimoAWAplicavel, subordinacaoAZAplicavel, dentroDe, h1, h2]

/-! ## Arts. 138.º-BH, 138.º-BJ, 138.º-BK, 138.º-BL: joint and individual decisions -/

/-- Capacity in which a resolution authority takes part. -/
inductive Papel
  | autoridadeEntidadeResolucao | autoridadeGrupo | autoridadeFilial
  deriving DecidableEq, Repr

inductive Destinatario
  | entidadeResolucao | filiaisDoGrupoResolucao | empresaMaeDoGrupo
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-BH n.º 4 (vigor 2025-03-22). Whom the BdP notifies of the joint decision, by capacity.
The group's parent is notified only if it is not the resolution entity itself. -/
def notifica138BH (p : Papel) (maeEEntidadeResolucao : Bool) : List Destinatario :=
  match p with
  | .autoridadeEntidadeResolucao => [.entidadeResolucao]
  | .autoridadeFilial => [.filiaisDoGrupoResolucao]
  | .autoridadeGrupo => if maeEEntidadeResolucao then [] else [.empresaMaeDoGrupo]

/-- Source: DL 298/1992 [corpo] art. 138-BH n.º 1 (vigor 2025-03-22). Last day for the joint, reasoned decision on the MREL of
resolution entities and subsidiaries: four months after the decision process starts. -/
def fimPrazoConjunta (C : Cal) (inicio : Date) : Nat := fimPrazo C (addMonths inicio 4).toDays

/-- Source: DL 298/1992 [corpo] art. 138-BH n.º 5 (vigor 2025-03-22). On day `t` the BdP may ask for the assistance of the EBA:
during the four months and until the joint decision is adopted. -/
def podePedirAssistencia (C : Cal) (inicio : Date) (decisaoConjunta : Option Date) (t : Date) :
    Bool :=
  decide (inicio ≤ t) && decide (t.toDays ≤ fimPrazoConjunta C inicio) &&
  (match decisaoConjunta with | none => true | some d => decide (t < d))

/-- Source: DL 298/1992 [corpo] art. 138-BH n.º 6 (vigor 2025-03-22). As authority of the resolution entity or of the group, the BdP
may not ask the EBA for *binding* mediation on a subsidiary's MREL when the level set by the subsidiary's authority
respects 138.º-BD and lies within two percentage points of the total risk exposure of the resolution entity's MREL
(rates in milli-percent of the total risk exposure). -/
def mediacaoVinculativaVedada (p : Papel) (observa138BD : Bool) (nivelFilial nivelResolucao : Rate) : Bool :=
  decide (p = .autoridadeEntidadeResolucao ∨ p = .autoridadeGrupo) && observa138BD &&
  decide (nivelFilial - nivelResolucao ≤ 2000) && decide (nivelResolucao - nivelFilial ≤ 2000)

/-- Dates of one decision process. `inicioMesABE`: start of the EBA's month (the articles do not fix it). -/
structure ProcessoMREL where
  inicio : Date
  decisaoConjunta : Option Date
  pedidoABE : Option Date
  decisaoABE : Option Date
  inicioMesABE : Date

/-- What the BdP does about a requirement on a given day. -/
inductive Passo
  | vigoraConjunta
  /-- the four months are running -/
  | negociacao
  /-- waits for the EBA -/
  | aguardaABE
  /-- decides in accordance with the EBA's decision -/
  | conformeABE
  /-- decides alone, taking into account the opinions and reservations of the other authorities -/
  | individual
  /-- no joint decision, but not because of a disagreement: not covered by 138.º-BJ to 138.º-BL -/
  | semRegra
  deriving DecidableEq, Repr

/-- By day `t` there is a joint decision, taken within the four months.

Source: DL 298/1992 [corpo] art. 138-BH n.º 1 (vigor 2025-03-22). -/
def conjuntaNoPrazo (C : Cal) (p : ProcessoMREL) (t : Date) : Bool :=
  match p.decisaoConjunta with
  | none => false
  | some d => decide (d ≤ t) && decide (d.toDays ≤ fimPrazoConjunta C p.inicio)

/-- A request was made to the EBA during the four months. -/
def pedidoTempestivo (C : Cal) (p : ProcessoMREL) : Bool :=
  match p.pedidoABE with
  | none => false
  | some d => decide (p.inicio ≤ d) && decide (d.toDays ≤ fimPrazoConjunta C p.inicio)

/-- Last day for the EBA's decision: one month from `inicioMesABE`.

Source: DL 298/1992 [corpo] arts. 138-BJ n.º 3, 138-BK n.º 3 (vigor 1900-01-01), 12-A n.º 1 (vigor
2022-12-10). -/
def limiteABE (C : Cal) (p : ProcessoMREL) : Nat := fimPrazo C (addMonths p.inicioMesABE 1).toDays

/-- By day `t` the EBA has answered the request, within its month. A decision from before the
request is not an answer to it: «aguarda pela decisão a tomar».

Source: DL 298/1992 [corpo] arts. 138-BJ n.ºs 2, 3, 138-BK n.ºs 2, 3 (vigor 1900-01-01). -/
def respostaABE (C : Cal) (p : ProcessoMREL) (t : Date) : Bool :=
  match p.pedidoABE, p.decisaoABE with
  | some pedido, some decisao =>
      decide (pedido ≤ decisao) && decide (decisao.toDays ≤ limiteABE C p) && decide (decisao ≤ t)
  | _, _ => false

/-- State of the process on day `t` (common text of 138.º-BJ and 138.º-BK; `desacordo`: the lack of
a joint decision is due to a disagreement on the requirement concerned). Only n.º 1 asks for a
disagreement: a request to the EBA made in time (n.º 2) binds without one. If the EBA is silent,
n.º 3 leads back to n.º 1.

Source: DL 298/1992 [corpo] arts. 138-BJ n.ºs 1 to 3, 138-BK n.ºs 1 to 3 (vigor 1900-01-01). -/
def passo (C : Cal) (p : ProcessoMREL) (desacordo : Bool) (t : Date) : Passo :=
  let n1 : Passo := if desacordo then .individual else .semRegra
  if conjuntaNoPrazo C p t then .vigoraConjunta
  else if t.toDays ≤ fimPrazoConjunta C p.inicio then .negociacao
  else if pedidoTempestivo C p then
    if respostaABE C p t then .conformeABE
    else if t.toDays ≤ limiteABE C p then .aguardaABE
    else n1
  else n1

/-- Process started on 1 January 2026: the four months end on 2 May, because 1 May is a holiday.
The EBA was asked on 20 April. Its decision of 10 May is waited for and then followed, with or
without a disagreement; one of 2020 is no answer, and after the month only a disagreement allows a
decision. -/
example :
    let noDia := fun decisaoABE : Date =>
      passo Law.Prazos.pt ⟨⟨2026, 1, 1⟩, none, some ⟨2026, 4, 20⟩, some decisaoABE, ⟨2026, 4, 20⟩⟩
    noDia ⟨2026, 5, 10⟩ true ⟨2026, 5, 2⟩ = .negociacao ∧
    noDia ⟨2026, 5, 10⟩ false ⟨2026, 5, 3⟩ = .aguardaABE ∧
    noDia ⟨2026, 5, 10⟩ false ⟨2026, 5, 12⟩ = .conformeABE ∧
    noDia ⟨2020, 1, 1⟩ true ⟨2026, 5, 3⟩ = .aguardaABE ∧
    noDia ⟨2020, 1, 1⟩ true ⟨2026, 5, 21⟩ = .individual ∧
    noDia ⟨2020, 1, 1⟩ false ⟨2026, 5, 21⟩ = .semRegra := by decide +kernel

/-- Source: DL 298/1992 [corpo] art. 138-BJ n.º 1 to 3 (vigor 1900-01-01). MREL of the *resolution entity*: without a joint decision in
four months because of a disagreement on it, the BdP, if it is the authority of the resolution entity (`none` otherwise),
decides alone; if any authority asked the EBA within the four months, it waits and follows the EBA's decision, or
decides alone if there is none within one month. -/
def decisao138BJ (C : Cal) (papeis : List Papel) (p : ProcessoMREL) (desacordo : Bool) (t : Date) :
    Option Passo :=
  if .autoridadeEntidadeResolucao ∈ papeis then some (passo C p desacordo t) else none

/-- Source: DL 298/1992 [corpo] art. 138-BK n.º 1 to 3 (vigor 1900-01-01). MREL of a *subsidiary* that is not a resolution entity: the
same steps, when the BdP is the resolution authority of that subsidiary; the opinions taken into account are those
given in writing by the authorities of the resolution entity and of the group. -/
def decisao138BK (C : Cal) (papeis : List Papel) (p : ProcessoMREL) (desacordo : Bool) (t : Date) :
    Option Passo :=
  if .autoridadeFilial ∈ papeis then some (passo C p desacordo t) else none

/-- Source: DL 298/1992 [corpo] art. 138-BL (vigor 1900-01-01). Disagreement on both requirements: separate individual decisions, on the
resolution entity under 138.º-BJ (first component) and on the subsidiaries under 138.º-BK (second component). -/
def decisoes138BL (C : Cal) (papeis : List Papel) (p : ProcessoMREL) (t : Date) :
    Option Passo × Option Passo :=
  (decisao138BJ C papeis p true t, decisao138BK C papeis p true t)

/-- Source: DL 298/1992 [corpo] art. 138-BH n.º 7 (vigor 2025-03-22). Without a joint decision, articles 138.º-BJ to 138.º-BL govern: the
steps for the resolution entity and for a subsidiary, each according to whether there is a disagreement on it. -/
def semConjunta138BH (C : Cal) (papeis : List Papel) (p : ProcessoMREL)
    (desResolucao desFilial : Bool) (t : Date) : Option Passo × Option Passo :=
  (decisao138BJ C papeis p desResolucao t, decisao138BK C papeis p desFilial t)

/-- The procedure always ends: once the four months and the EBA's month are over, a disagreement
leaves the BdP neither negotiating nor waiting. -/
theorem desacordo_sempre_decidido (C : Cal) (p : ProcessoMREL) (t : Date)
    (h1 : fimPrazoConjunta C p.inicio < t.toDays) (h2 : limiteABE C p < t.toDays) :
    passo C p true t = .vigoraConjunta ∨ passo C p true t = .conformeABE ∨
      passo C p true t = .individual := by
  simp only [passo, Nat.not_le.mpr h1, Nat.not_le.mpr h2, if_false, if_true]
  repeat' split
  all_goals simp

/-- Without a joint decision, a disagreement or a request to the EBA made in time, after the four
months no rule of 138.º-BJ or 138.º-BK applies. -/
theorem semDesacordo_semPedido_sem_regra (C : Cal) (p : ProcessoMREL) (t : Date)
    (h0 : p.decisaoConjunta = none) (h1 : fimPrazoConjunta C p.inicio < t.toDays)
    (h2 : pedidoTempestivo C p = false) : passo C p false t = .semRegra := by
  simp [passo, conjuntaNoPrazo, h0, h2, Nat.not_le.mpr h1]

/-! ## Art. 138.º-BN: reporting -/

/-- Elements to be reported, by point of 138.º-BN n.º 1: a) own funds that count; b) eligible credits that count; c) those
amounts as the percentages of 138.º-AO n.º 2, after deductions; d) other bail-inable credits; e) composition, ranking
and governing law of the former. -/
inductive ElementoBN
  | a | b | c | d | e
  deriving DecidableEq, Repr

inductive DeverBN
  | nenhum
  /-- content and frequency set by the BdP (n.º 6) -/
  | fixadoPeloBdP
  | cadaMeses (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-BN n.º 2 and 3 (vigor 2025-03-22). Months between reports: 6 for a) to c), 12 for d) and e); the
BdP may set more frequent reporting (`definida`, in months). -/
def periodicidade138BN (el : ElementoBN) (definida : Option Nat) : Nat :=
  let legal := match el with
    | .a | .b | .c => 6
    | .d | .e => 12
  match definida with
  | none => legal
  | some m => min m legal

/-- Source: DL 298/1992 [corpo] art. 138-BN n.º 4 (vigor 2025-03-22). Exemption for element d), literal text: on the reporting date own
funds and eligible credits are "equivalente" to 150 % of the MREL set. -/
def isentoLiteral (fpce mrel : Nat) : Bool := decide (100 * fpce = 150 * mrel)

/-- The reading "at least 150 %" of the same n.º 4. -/
def isentoPeloMenos (fpce mrel : Nat) : Bool := decide (150 * mrel ≤ 100 * fpce)

/-- Source: DL 298/1992 [corpo] art. 138-BN n.º 1 to 6 (vigor 2025-03-22). Reporting duty for one element. Liquidation entities have none, unless
the BdP set an MREL for them under 138.º-AO n.º 4, and then the BdP fixes content and frequency. The exemption of n.º 4
(`isento`, under either reading) covers only element d). -/
def dever138BN (entidadeLiquidacao mrelDeterminadoAO4 isento : Bool) (definida : Option Nat) (el : ElementoBN) : DeverBN :=
  if entidadeLiquidacao then (if mrelDeterminadoAO4 then .fixadoPeloBdP else .nenhum)
  else if isento && decide (el = .d) then .nenhum
  else .cadaMeses (periodicidade138BN el definida)

/-- Finding, in the wording only: with «equivalente» as strict equality, an institution above 150 %
would have to report element d) and one at exactly 150 % would not. The norm wants a minimum
(«equivalente» for "at least"). -/
theorem equivalente_literal_acima_150 (fpce mrel : Nat) (h : 150 * mrel < 100 * fpce) :
    dever138BN false false (isentoLiteral fpce mrel) none .d = .cadaMeses 12 ∧
    dever138BN false false (isentoLiteral (3 * mrel) (2 * mrel)) none .d = .nenhum := by
  have h1 : ¬ 100 * fpce = 150 * mrel := by omega
  have h2 : 100 * (3 * mrel) = 150 * (2 * mrel) := by omega
  simp [dever138BN, isentoLiteral, periodicidade138BN, h1, h2]

/-- The two readings of n.º 4 differ exactly for institutions above 150 %. -/
theorem leituras138BN (fpce mrel : Nat) :
    isentoLiteral fpce mrel ≠ isentoPeloMenos fpce mrel ↔ 150 * mrel < 100 * fpce := by
  simp only [isentoLiteral, isentoPeloMenos, ne_eq, decide_eq_decide]; omega

/-! ## Art. 138.º-BR: sale to non-professional investors -/

inductive InstrumentoBR
  | fundosPropriosPrincipaisNivel1
  | outrosFundosProprios
  /-- debt instruments of 8.º-A of DL 199/2006 -/
  | dividaArt8A
  | elegivelSubordinado
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 138-BR n.º 1 (vigor 1900-01-01). Instruments covered: own funds other than common equity tier 1,
the debt instruments of 8.º-A of DL 199/2006, and subordinated eligible credits. -/
def abrangido138BR : InstrumentoBR → Bool
  | .outrosFundosProprios | .dividaArt8A | .elegivelSubordinado => true
  | _ => false

/-- The investor's holding in one covered instrument after the operation, in cents: initial investment and later additions. -/
structure Posicao where
  inicial : Nat
  reforcos : Nat

def investido (ps : List Posicao) : Nat := (ps.map fun p => p.inicial + p.reforcos).sum

/-- Source: DL 298/1992 [corpo] art. 138-BR n.º 4 (vigor 1900-01-01). The investor's portfolio: financial instruments, except those given as
security, and deposits. -/
def carteira138BR (instrumentos dadosEmGarantia depositos : Nat) : Nat := (instrumentos - dadosEmGarantia) + depositos

/-- Source: DL 298/1992 [corpo] art. 138-BR n.º 3 (vigor 1900-01-01). With a portfolio under 500 000 € on the date of the purchase, on the
information given by the investor (n.º 2): total investment in covered instruments at most 10 % of the portfolio, and at
least 10 000 € of initial investment in each of them (amounts in cents). -/
def limites138BR (carteira : Nat) (ps : List Posicao) : Prop :=
  carteira < 50000000 → 10 * investido ps ≤ carteira ∧ ∀ p ∈ ps, 1000000 ≤ p.inicial

/-- Source: DL 298/1992 [corpo] art. 138-BR n.º 1 and 3 (vigor 1900-01-01). The intermediary may carry out the sale of instrument `i` to the
investor. For a covered instrument and a non-professional it must have assessed suitability (whatever the service),
concluded that the instrument is suitable, and recorded and documented that assessment, and n.º 3 must be respected. -/
def podeVender138BR (i : InstrumentoBR) (profissional avaliou concluiuAdequado registou : Bool) (carteira : Nat)
    (ps : List Posicao) : Prop :=
  abrangido138BR i = true → profissional = false →
    avaliou = true ∧ concluiuAdequado = true ∧ registou = true ∧ limites138BR carteira ps

theorem investido_ge (ps : List Posicao) (h : ∀ p ∈ ps, 1000000 ≤ p.inicial) :
    1000000 * ps.length ≤ investido ps := by
  induction ps with
  | nil => simp [investido]
  | cons a as ih =>
    have h1 := h a (by simp)
    have h2 := ih (fun p hp => h p (by simp [hp]))
    simp only [investido, List.map_cons, List.sum_cons, List.length_cons] at h2 ⊢
    omega

/-- An investor with a portfolio under 100 000 € can buy none of the covered instruments: 10 % of the portfolio is less than
the minimum of 10 000 €. -/
theorem carteira_minima138BR (carteira : Nat) (ps : List Posicao) (hc : carteira < 10000000) (hp : ps ≠ []) :
    ¬ limites138BR carteira ps := by
  intro h
  obtain ⟨h1, h2⟩ := h (by omega)
  have h3 := investido_ge ps h2
  have h4 : 0 < ps.length := List.length_pos_iff.mpr hp
  omega

/-- Under 500 000 € an investor can hold at most four different covered instruments. -/
theorem maximo_quatro138BR (carteira : Nat) (ps : List Posicao) (hc : carteira < 50000000)
    (h : limites138BR carteira ps) : ps.length ≤ 4 := by
  obtain ⟨h1, h2⟩ := h hc
  have h3 := investido_ge ps h2
  omega

/-! ## Art. 143.º: fiscal commission or sole auditor -/

/-- Qualifications of a candidate. `roc`: statutory auditor or firm of statutory auditors. -/
structure Membro where
  roc : Bool
  cursoSuperiorAdequado : Bool
  conhecimentosAuditoriaContabilidade : Bool

/-- Source: DL 298/1992 [corpo] art. 143 n.º 1 (vigor 2015-03-31). Valid fiscal commission appointed by the BdP (141.º n.º 1 e)): at least three
members, chaired by a statutory auditor, the others with a suitable degree and knowledge of auditing or accounting. -/
def comissaoValida (presidente : Membro) (restantes : List Membro) : Bool :=
  decide (3 ≤ restantes.length + 1) && presidente.roc &&
  restantes.all fun m => m.cursoSuperiorAdequado && m.conhecimentosAuditoriaContabilidade

/-- Source: DL 298/1992 [corpo] art. 143 n.º 2 (vigor 2015-03-31). Instead of a commission the BdP may appoint a sole auditor, who must be a
statutory auditor, where the institution itself is supervised by a sole auditor. -/
def fiscalUnicoAdmissivel (instituicaoTemFiscalUnico : Bool) (nomeado : Membro) : Bool :=
  instituicaoTemFiscalUnico && nomeado.roc

/-- Source: DL 298/1992 [corpo] art. 143 n.º 5 (vigor 2015-03-31). Where the institution has adopted one of the governance models of the Código
das Sociedades Comerciais (`modeloCSC`) and the auditor who certifies the accounts is outside the supervisory body, the BdP may impose
another statutory auditor, whom it designates and whose pay, set by it, the institution bears. -/
def podeSubstituirROC (modeloCSC rocIntegraOrgaoFiscalizacao : Bool) : Bool := modeloCSC && !rocIntegraOrgaoFiscalizacao

/-- Source: DL 298/1992 [corpo] art. 143 n.º 6 (vigor 2015-03-31). Term in months: at most one year, extendable to a total of two years. -/
def mandato143 (inicial prorrogacao : Nat) : Prop := inicial ≤ 12 ∧ inicial + prorrogacao ≤ 24

/-- The other reading of n.º 6: the extension itself may last up to two years. -/
def mandato143B (inicial prorrogacao : Nat) : Prop := inicial ≤ 12 ∧ prorrogacao ≤ 24

/-- Source: DL 298/1992 [corpo] art. 143 n.º 8 (vigor 2015-03-31). The BdP may at any time replace the persons it appointed, or end their
functions, if it finds a ground that justifies it ("motivo atendível"). -/
def podeSubstituir143 (motivoAtendivel : Bool) : Bool := motivoAtendivel

/-- Degree of fault of an act or omission. -/
inductive Culpa
  | semCulpa | leve | grave | dolo
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 143 n.º 9; art. 145-A n.º 9 (vigor 2015-03-31; 1900-01-01). Liability to shareholders and creditors of
the institution for damage caused in office: only for unlawful acts or omissions with intent or gross fault. Other
kinds of liability are not affected. Both articles use the same words. -/
def responde (ilicito causouDano : Bool) (c : Culpa) : Bool :=
  ilicito && causouDano && decide (c = .grave ∨ c = .dolo)

/-- The readings of 143.º n.º 6 differ exactly when the total exceeds two years and the extension alone does not; the second
allows up to three years. -/
theorem leituras143 (i p : Nat) :
    (mandato143B i p ∧ ¬ mandato143 i p ↔ i ≤ 12 ∧ p ≤ 24 ∧ 24 < i + p) ∧ mandato143B 12 24 := by
  simp only [mandato143, mandato143B]; omega

/-! ## Arts. 145.º-A and 145.º-G: administrators appointed by the Banco de Portugal -/

/-- The situations of 145.º n.º 1 a) to d). -/
structure Situacoes145 where
  violacaoGraveOuReiterada : Bool
  suspeitaIrregularidadesGestao : Bool
  suspeitaIncapacidade : Bool
  suspeitaOutrasIrregularidades : Bool

/-- Source: DL 298/1992 [corpo] art. 145-A n.º 1 and 10 (vigor 1900-01-01). The BdP may appoint temporary administrators when it considers that
suspending or dismissing the management would not be enough to resolve one of the situations of 145.º n.º 1 a) to d). No
earlier corrective measure is needed, so none is an input. -/
def podeDesignar145A (s : Situacoes145) (suspensaoInsuficiente : Bool) : Bool :=
  suspensaoInsuficiente && (s.violacaoGraveOuReiterada || s.suspeitaIrregularidadesGestao ||
    s.suspeitaIncapacidade || s.suspeitaOutrasIrregularidades)

/-- One extension, exceptional, as long as the first term; first term at most one year (months; `prorrogacao` 0: none). -/
def prazoIgualPeriodo (inicial prorrogacao : Nat) (excecional : Bool) : Prop :=
  inicial ≤ 12 ∧ (prorrogacao = 0 ∨ (excecional = true ∧ prorrogacao = inicial))

/-- Source: DL 298/1992 [corpo] art. 145-A n.º 6 (vigor 1900-01-01). Term of temporary administrators: at most one year; extendable
exceptionally for an equal period, by a duly reasoned decision, if the grounds of the appointment persist. -/
def mandato145A (inicial prorrogacao : Nat) (excecional fundamentada motivosPersistem : Bool) : Prop :=
  prazoIgualPeriodo inicial prorrogacao (excecional && fundamentada && motivosPersistem)

/-- Source: DL 298/1992 [corpo] art. 145-G n.º 7 (vigor 1900-01-01). Term of the administrators of an institution under resolution: at most
one year, extendable exceptionally for an equal period. -/
def mandato145G (inicial prorrogacao : Nat) (excecional : Bool) : Prop :=
  prazoIgualPeriodo inicial prorrogacao excecional

inductive Orgao
  | bancoDePortugal | assembleiaGeral | outroOrgaoSocial
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-A n.º 7 (vigor 1900-01-01). Only the BdP may dismiss temporary administrators or change their duties
and powers; it may do so at any time and the article asks for no ground. -/
def podeDestituir145A (o : Orgao) : Bool := decide (o = .bancoDePortugal)

/-- Source: DL 298/1992 [corpo] art. 145-G n.º 8 (vigor 1900-01-01). The BdP may at any time replace an administrator or end the functions, if it
finds a ground that justifies it. -/
def podeSubstituir145G (motivoAtendivel : Bool) : Bool := motivoAtendivel

/-- Source: DL 298/1992 [corpo] art. 145-G n.º 4 (vigor 1900-01-01). Which duty the administrator follows: the duty of n.º 3 (to pursue the aims of
resolution and carry out the measures) prevails, in a conflict, over every other duty of the law or the articles. -/
def deverPrevalecente {α : Type} [DecidableEq α] (deverN3 outroDever : α) (conflito : Bool) : List α :=
  if conflito then [deverN3] else [deverN3, outroDever]

/-- Source: DL 298/1992 [corpo] art. 145-A n.º 13 (vigor 1900-01-01). In an injunction to suspend a resolution of a management body that has
temporary administrators, the damage of the suspension is presumed greater than that of carrying the resolution out.
`prova`: what is proved on the point, if anything; the presumption is read as rebuttable (Código Civil 350.º n.º 2). -/
def danoSuspensaoSuperior (temAdministradorProvisorio : Bool) (prova : Option Bool) : Option Bool :=
  match prova with
  | some b => some b
  | none => if temAdministradorProvisorio then some true else none

/-- Both kinds of administrator serve at most two years in all, and a fiscal commission appointed with them (145.º-A n.º 11,
145.º-F n.º 2) can serve for the same time under 143.º n.º 6. -/
theorem mandatos_ate_dois_anos (i p : Nat) (e : Bool) (h : prazoIgualPeriodo i p e) :
    i + p ≤ 24 ∧ mandato143 i p := by
  obtain ⟨h1, h2 | ⟨_, h2⟩⟩ := h <;> simp only [mandato143] <;> omega

/-! ## Art. 145.º-B: coordination in groups -/

/-- The entity for which the conditions of 141.º or 145.º-A are met: an EU parent undertaking, the BdP being the consolidating
supervisor (n.ºs 1-2), or a subsidiary of one, the BdP being its supervisor on an individual basis (n.ºs 3-4). -/
inductive Entidade
  | empresaMae | filial
  deriving DecidableEq, Repr

inductive Autoridade
  | autoridadeBancariaEuropeia | supervisorConsolidado | colegio
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-B n.º 1 and 3 (vigor 1900-01-01). Before deciding the BdP notifies the EBA (first component) and consults
the other supervisors in the college, or the consolidating supervisor in the case of a subsidiary (second component). -/
def antesDeDecidir145B : Entidade → List Autoridade × List Autoridade
  | .empresaMae => ([.autoridadeBancariaEuropeia], [.colegio])
  | .filial => ([.autoridadeBancariaEuropeia], [.supervisorConsolidado])

/-- Source: DL 298/1992 [corpo] art. 145-B n.º 2 and 4 (vigor 1900-01-01). Whom the BdP notifies of its decision. -/
def notificaDecisao145B : Entidade → List Autoridade
  | .empresaMae => [.autoridadeBancariaEuropeia, .colegio]
  | .filial => [.autoridadeBancariaEuropeia, .supervisorConsolidado, .colegio]

/-- Source: DL 298/1992 [corpo] art. 145-B n.º 2 and 4 (vigor 1900-01-01). Entity for which temporary administrators are appointed, as written:
"para a empresa-mãe" in both cases. -/
def alvoLiteral145B (_verificados : Entidade) : Entidade := .empresaMae

/-- Source: DL 298/1992 [corpo] art. 145-B n.º 9 (vigor 1900-01-01). Entity for which the BdP, deciding alone, appoints temporary administrators:
"a instituição sujeita à sua supervisão", which is the one of n.º 1 or n.º 3. -/
def alvo145B_9 (verificados : Entidade) : Entidade := verificados

/-- FINDING. n.º 4 is the only case in which the entity named in the text is not the one that meets the conditions and that the
BdP supervises. -/
theorem alvo145B_4_errado (e : Entidade) : alvoLiteral145B e ≠ alvo145B_9 e ↔ e = .filial := by
  cases e <;> decide

/-- Source: DL 298/1992 [corpo] art. 145-B n.º 5 (vigor 1900-01-01). Last day for the BdP, when
consulted on day `consulta`, to send its assessment: three days. -/
def fimConsulta145B (C : Cal) (consulta : Nat) : Nat := fimPrazo C (consulta + 3)

/-- Day numbers of the notifications of one procedure: `abertura` is that of n.º 1 or n.º 3, `decisao` that of n.º 2 or n.º 4. -/
structure Notificacoes where
  entidade : Entidade
  abertura : Nat
  decisao : Nat

/-- Source: DL 298/1992 [corpo] art. 145-B n.º 6 (vigor 1900-01-01). Last day for the supervisors
who want similar measures, or administrators for several institutions of the group, to decide
jointly on coordination or on common administrators: five days from the notification "prevista no
n.º 4". That notification exists only for subsidiaries; for a parent there is no start. -/
def fimConjunta145B (C : Cal) (n : Notificacoes) : Option Nat :=
  match n.entidade with
  | .filial => some (fimPrazo C (n.decisao + 5))
  | .empresaMae => none

/-- Source: DL 298/1992 [corpo] art. 145-B n.º 9 (vigor 1900-01-01). On day `t` the BdP may decide
alone: there is no joint decision and the five days from the notification of n.ºs 1 and 3 are over.
-/
def podeDecidirSo145B (C : Cal) (n : Notificacoes) (haConjunta : Bool) (t : Nat) : Bool :=
  !haConjunta && decide (fimPrazo C (n.abertura + 5) < t)

/-- FINDING (depends on the reading). With the notification of n.º 4 read as that of the decision:
for a subsidiary, there is a day on which the BdP may already decide alone while the period for the
joint decision still runs if and only if the five days from the opening of the consultation end
before the five from the decision. That takes a decision notified after the opening. -/
theorem individual_antes_do_fim_da_conjunta (C : Cal) (a d : Nat) :
    ((∃ t fim, fimConjunta145B C ⟨.filial, a, d⟩ = some fim ∧ t ≤ fim ∧
        podeDecidirSo145B C ⟨.filial, a, d⟩ false t = true) ↔
      fimPrazo C (a + 5) < fimPrazo C (d + 5)) ∧
    (fimPrazo C (a + 5) < fimPrazo C (d + 5) → a < d) := by
  simp only [fimConjunta145B, podeDecidirSo145B, Option.some.injEq, Bool.not_false, Bool.true_and,
    decide_eq_true_eq]
  refine ⟨⟨?_, fun h => ⟨_, _, rfl, Nat.le_refl _, h⟩⟩, fun h => ?_⟩
  · rintro ⟨t, fim, h1, h2, h3⟩; omega
  · apply Nat.lt_of_not_le; intro hle
    have := Law.Prazos.roll_mono (ccOpen C) (Nat.add_le_add_right hle 5)
    unfold fimPrazo at h; omega

/-- A consultation opened on Monday 2 March 2026 and a decision notified on the 4th: the BdP may
decide alone on Monday the 9th, when the joint period is still running. With the opening on Tuesday
the 3rd both periods end on that Monday, because the 8th is a Sunday. -/
example :
    let decisao := Date.toDays ⟨2026, 3, 4⟩
    let noDia9 := fun abertura : Date =>
      podeDecidirSo145B Law.Prazos.pt ⟨.filial, abertura.toDays, decisao⟩ false
        (Date.toDays ⟨2026, 3, 9⟩)
    fimPrazo Law.Prazos.pt (decisao + 5) = Date.toDays ⟨2026, 3, 9⟩ ∧
    noDia9 ⟨2026, 3, 2⟩ = true ∧ noDia9 ⟨2026, 3, 3⟩ = false := by decide +kernel

/-- FINDING (depends on the reading). With n.º 4 read as not covering a parent undertaking, not even
by the equivalent notification of n.º 2, the five days of n.º 6 have no starting event in its
procedure, though n.º 6 expressly covers the BdP as consolidating supervisor; n.º 9 lets it decide
alone all the same. -/
theorem conjunta_sem_inicio (C : Cal) (a d : Nat) :
    fimConjunta145B C ⟨.empresaMae, a, d⟩ = none ∧
      podeDecidirSo145B C ⟨.empresaMae, a, d⟩ false (fimPrazo C (a + 5) + 1) = true := by
  simp [fimConjunta145B, podeDecidirSo145B]

/-- Source: DL 298/1992 [corpo] art. 145-B n.º 10 (vigor 1900-01-01). On day `t` the BdP, disagreeing with a decision that another supervisor
notified to it, may submit the matter to the EBA: unless the consultation of n.º 5 (opened on day `consulta`) has ended,
or the five days of n.º 6 (ending on `fimConjunta`) have ended, or a joint decision was adopted. -/
def podeSubmeterABE (C : Cal) (discorda : Bool) (notificada consulta : Nat)
    (fimConjunta : Option Nat) (haConjunta : Bool) (t : Nat) : Bool :=
  discorda && decide (notificada ≤ t) && decide (t ≤ fimConsulta145B C consulta) &&
  (match fimConjunta with | none => true | some f => decide (t ≤ f)) && !haConjunta

/-- A decision notified to the BdP after the consultation has ended can never be submitted to the
EBA. -/
theorem consulta_esgotada_fecha_ABE (C : Cal) (disc conj : Bool) (notificada consulta t : Nat)
    (f : Option Nat) (h : fimConsulta145B C consulta < notificada) :
    podeSubmeterABE C disc notificada consulta f conj t = false := by
  simp only [podeSubmeterABE]
  by_cases h1 : notificada ≤ t
  · have h2 : ¬ t ≤ fimConsulta145B C consulta := by omega
    simp [h2]
  · simp [h1]

/-- The BdP's decision is suspended on day `t` when another supervisor has disagreed and referred
it to the EBA: for three days from the communication to the EBA, or until the EBA decides, if
earlier. A decision of the EBA from before the communication does not lift the suspension: the text
asks that it «decida sobre a questão antes de decorrido aquele prazo».

Source: DL 298/1992 [corpo] art. 145-B n.º 12 (vigor 1900-01-01). -/
def suspensa145B (comunicacao : Nat) (decisaoABE : Option Nat) (t : Nat) : Bool :=
  decide (comunicacao ≤ t) && decide (t ≤ comunicacao + 3) &&
  (match decisaoABE with
   | none => true
   | some d => !(decide (comunicacao ≤ d) && decide (d ≤ t)))

/-- Communication on day 100: an EBA decision of day 50 leaves the suspension in place on day 101;
one of day 101 lifts it. -/
example : suspensa145B 100 (some 50) 101 = true ∧ suspensa145B 100 (some 101) 101 = false := by
  decide

/-- Source: DL 298/1992 [corpo] art. 145-B n.º 13 (vigor 1900-01-01). Once the EBA has decided on a referral of n.º 10 or n.º 12, the BdP decides
accordingly; otherwise its own decision stands. -/
def decisaoFinal145B {α : Type} (doBdP : α) (daABE : Option α) : α := daABE.getD doBdP

end Law.Acts.DL_298_1992.P006
