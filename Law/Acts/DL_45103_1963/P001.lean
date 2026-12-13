import Law.Common

/-!
# Decreto-Lei n.º 45103 (1963), batch 001: Código da Contribuição Industrial and its transitional decree

## Formalized
* decreto arts. 2, 3, 7, 11, 13, 14, 15, 16, 17, 20 (transitional rules for 1963/1964).
* anexo (Código) arts. 7, 8, 9 (groups A and B), 17, 18 (temporary exemptions), 33 (provisions), 36 (donations),
  42 (deductions to net profit), 43 (loss carry-forward), 44 (reinvested profits), 47 (cessation declaration),
  49 (clarifications), 53 (accountant communication).

## Modelling choices and readings
* Amounts are integer escudos (`Escudos`), the currency of the text; 1 conto = 1000 escudos. `Law.Common.Cents` is not
  used because it means euro cents. Percentages are milli-percent (`Rate`) as in `Law.Common`.
* Where the statute does not say how to round a percentage cap, caps are floored (`minPct`).
* "decorridos 30 dias sobre a data deste diploma" (decreto art. 2) is read as `data + 30 dias`, and the diploma date is
  the Diário do Governo date 1963-07-01.
* "agravamento superior a 100 por cento" (decreto arts. 2 and 16): the increase of the 1962 colecta caused by higher
  rates is an input (`agravamento`); it exceeds 100 % when it exceeds the 1961 colecta.
* Decreto art. 16: the "título de anulação" amount is read as the difference between the old-law colecta and the lower
  code colecta; the "excedente" of § 1 is deducted from the code colecta with a floor of zero.
* Anexo art. 8: "no mês de Dezembro do ano anterior ... ou no mês em que o contribuinte tenha cessado" is read as a
  disjunction: the circumstance may hold in either month.
* Anexo art. 33 (c) and (d): the rates/limits fixed by the Minister (§ 1) are an input cap; when none is fixed yet
  (`none`) the text states no cap and the provision is not limited.
* Anexo art. 43 and 44: profits of the later years are given as lists; deductions are applied year by year and what is
  not absorbed within the window is lost, as the text says.
* Anexo art. 44: "dentro dos três exercícios seguintes" is read on the year in which the investment is concluded
  (§ 4: first use); the annual quotas of the deduction are set by the ministerial despacho, so they are inputs.
* The anexo texts of art. 18 contain, before n.º 3, two unnumbered "§ 1.º"/"§ 2.º" blocks that duplicate the numbered
  §§ 1 and 2 later in the same article (older wording, "Ministério da Economia"); this looks like a DB artefact and the
  later wording is used.

## What the theorems show
* Arts. 16: the new-liquidation and annulment amounts are never both positive and differ by exactly the change in colecta.
* Art. 8 § 2 against art. 7 f): three years each below 300 contos is incompatible with the f) condition
  (`art8_p2_implica_fora_de_f`).
* Arts. 43/44: the carry-forward leaves no negative remainder and never touches years outside the window.

## Findings
None.

## Left out
* Decreto art. 18 (triaged: reference-only). Decreto art. 17 § 2 (deeming provision, reference to legislation not in text).
* Anexo art. 18 § 1 and unnumbered discretionary grants of the Government (no decidable condition); n.º 3 and 7 are only
  kept as a flat exemption flag. Anexo art. 33 § 1 rates themselves (set by Minister, not in the text).
-/

namespace Law.Acts.DL_45103_1963.P001

open Law

/-- Amounts in escudos. -/
abbrev Escudos := Int

/-- 1 conto = 1000 escudos. -/
def conto : Escudos := 1000

/-- Floor of `pct` percent of `base`, unless `m` already fits under it, in which case `m`. -/
def minPct (m base pct : Int) : Int := if m * 100 ≤ base * pct then m else base * pct / 100

/-- A window of ten years counted from `inicio` (inclusive), up to the same day ten years later (exclusive). -/
def dentroDeDezAnos (inicio d : Date) : Bool :=
  decide (inicio ≤ d ∧ d < ⟨inicio.y + 10, inicio.m, inicio.d⟩)

/-! ## Decreto (transitional rules) -/

/-- Date of the diploma (Diário do Governo n.º 153/1963). -/
def dataDiploma : Date := ⟨1963, 7, 1⟩

/-- Source: DL 45103/1963 [decreto] art. 2 (vigor 1900-01-01). The code starts to apply 30 days after the diploma date. -/
def art2_inicioVigenciaCodigo : Date := dataDiploma.addDays 30

/-- Which law governs the contribuição industrial paid or collectable in 1963. -/
inductive Regime1963 | legislacaoAnterior | codigo
  deriving DecidableEq, Repr

/-- Source: DL 45103/1963 [decreto] art. 2 (vigor 1900-01-01). The 1963 contribuição follows the previous legislation,
except for taxpayers whose 1962 colecta rose, through higher rates, by more than 100 % over 1961: for them the code applies. -/
def art2_regime1963 (colecta1961 agravamento : Escudos) : Regime1963 :=
  if agravamento > colecta1961 then .codigo else .legislacaoAnterior

/-- Source: DL 45103/1963 [decreto] art. 3 (vigor 1900-01-01). Special assessment regimes are abolished from 1964-01-01,
except for public servants' emoluments and insurance contracts with insurers not authorised in Portugal. -/
def art3_regimeEspecialSubsiste (d : Date) (emolumentosFuncionariosPublicos seguroSociedadeNaoAutorizada : Bool) : Bool :=
  decide (d < ⟨1964, 1, 1⟩) || emolumentosFuncionariosPublicos || seguroSociedadeNaoAutorizada

/-- Source: DL 45103/1963 [decreto] art. 3 (vigor 1900-01-01). Rate (milli-percent) for contracts with insurers not
authorised in Portugal: 1 %, replacing the 3,48 % of art. 3 § 1 of DL 30690 (plus the adicionais). -/
def art3_taxaSegurosNaoAutorizados : Rate := 1000

/-- The 3,48 % rate that art. 3 replaces. -/
def art3_taxaAnterior : Rate := 3480

/-- Source: DL 45103/1963 [decreto] art. 7 (vigor 1900-01-01). For the three-year average of art. 7 f) of the code, a year
without a determined lucro tributável uses the rendimento colectável of group C. -/
def art7dec_valorDoAno (lucroTributavel : Option Escudos) (rendimentoColectavelC : Escudos) : Escudos :=
  lucroTributavel.getD rendimentoColectavelC

/-- Source: DL 45103/1963 [decreto] art. 7 (vigor 1900-01-01). Sum of the three yearly values entering the average. -/
def art7dec_soma3 (a b c : Option Escudos × Escudos) : Escudos :=
  art7dec_valorDoAno a.1 a.2 + art7dec_valorDoAno b.1 b.2 + art7dec_valorDoAno c.1 c.2

/-- Source: DL 45103/1963 [decreto] art. 7 § único (vigor 1900-01-01). The finance offices pool ("englobamento") the
rendimentos colectáveis assigned to a taxpayer throughout the country. -/
def art7dec_englobamento (rendimentos : List Escudos) : Escudos := rendimentos.foldl (· + ·) 0

/-- Source: DL 45103/1963 [decreto] art. 11 (vigor 1900-01-01). Group A taxpayers with taxable activity in 1963 must make
the art. 53 communication by 1964-03-15; this says whether a communication on `d` is in time. -/
def art11_comunicacaoEmPrazo (d : Date) : Bool := decide (d ≤ ⟨1964, 3, 15⟩)

/-- Source: DL 45103/1963 [decreto] art. 11 (vigor 1900-01-01). Only group A taxpayers that exercised taxable activity in 1963 are bound. -/
def art11_obrigado (grupoA exerceuAtividadeTributavel1963 : Bool) : Bool := grupoA && exerceuAtividadeTributavel1963

/-- Taxa-base of art. 80 of the code as quoted by the decree: 15 %. -/
def taxaBase80 : Rate := 15000

/-- Source: DL 45103/1963 [decreto] art. 13 (vigor 1900-01-01). Highest rate the Government may fix for 1964: 20 % if
applying 15 % would give a global liquidation below that of 1963, otherwise 15 %. -/
def art13_taxaMaxima1964 (liquidacaoGlobalA15 liquidacao1963 : Escudos) : Rate :=
  if liquidacaoGlobalA15 < liquidacao1963 then 20000 else taxaBase80

/-- Source: DL 45103/1963 [decreto] art. 13 (vigor 1900-01-01). A rate fixed by decree for 1964 is admissible when it lies
between 15 % and the maximum of `art13_taxaMaxima1964`. -/
def art13_taxa1964Admissivel (t : Rate) (liquidacaoGlobalA15 liquidacao1963 : Escudos) : Bool :=
  decide (taxaBase80 ≤ t ∧ t ≤ art13_taxaMaxima1964 liquidacaoGlobalA15 liquidacao1963)

/-- Source: DL 45103/1963 [decreto] art. 13 § único (vigor 1900-01-01). In later years the rate may be successively
reduced by decree down to the limit fixed in the code (15 %). -/
def art13_reducaoAdmissivel (anterior nova : Rate) : Bool := decide (taxaBase80 ≤ nova ∧ nova ≤ anterior)

/-- Source: DL 45103/1963 [decreto] art. 14 (vigor 1900-01-01). Provisional liquidation in 1963 under art. 85 of the code
is 80 % of the colecta liquidated in 1963 under the old legislation (exact, in units of 10⁻⁵ escudo). -/
def art14_liquidacaoProvisoria (colecta1963Antiga : Escudos) : Int := scaled colecta1963Antiga 80000

/-- Source: DL 45103/1963 [decreto] art. 15 (vigor 1900-01-01). Cost of the 1963 exercício: the contribuição industrial
(with receitas liquidated with it) plus, only when the prédios are under art. 3 § 1 of the Código da Contribuição Predial,
the contribuição predial. -/
def art15_custoExercicio1963 (contribuicaoIndustrial receitasConjuntas contribuicaoPredial : Escudos)
    (prediosNasCondicoes : Bool) : Escudos :=
  contribuicaoIndustrial + receitasConjuntas + (if prediosNasCondicoes then contribuicaoPredial else 0)

/-- Source: DL 45103/1963 [decreto] art. 15 (vigor 1900-01-01). The 1964 liquidation under the code is based on the 1963
lucro tributável, computed after taking `art15_custoExercicio1963` as a cost. -/
def art15_baseLiquidacao1964 (lucroAntesDestesCustos : Escudos) (custo : Escudos) : Escudos := lucroAntesDestesCustos - custo

/-- Source: DL 45103/1963 [decreto] art. 15 § 2 (vigor 1900-01-01). No liquidation under the code for taxpayers that
ceased activity on or before 1963-06-30. -/
def art15_sujeitoLiquidacaoCodigo (cessouEm : Option Date) : Bool :=
  match cessouEm with
  | none => true
  | some d => decide (⟨1963, 6, 30⟩ < d)

/-- Source: DL 45103/1963 [decreto] art. 16 § 1 (vigor 1900-01-01). Excess of the 1962 rate-driven increase over 100 % of
the 1961 colecta (zero if none). -/
def art16_excedenteAgravamento (colecta1961 agravamento : Escudos) : Escudos := max 0 (agravamento - colecta1961)

/-- Source: DL 45103/1963 [decreto] art. 16 § 1 (vigor 1900-01-01). Code colecta of 1963 after discounting the excess, floored at zero. -/
def art16_colectaCodigoAjustada (colectaCodigo colecta1961 agravamento : Escudos) : Escudos :=
  max 0 (colectaCodigo - art16_excedenteAgravamento colecta1961 agravamento)

/-- Source: DL 45103/1963 [decreto] art. 16 (vigor 1900-01-01). New "conhecimento" is issued only for the difference, if the
adjusted code colecta exceeds what was liquidated under the old legislation. -/
def art16_novoConhecimento (ajustada antiga : Escudos) : Escudos := max 0 (ajustada - antiga)

/-- Source: DL 45103/1963 [decreto] art. 16 § 2 (vigor 1900-01-01). Annulment title issued ex officio in the taxpayer's favour
when the code gives no colecta or a lower one than the old legislation: the difference. -/
def art16_anulacao (ajustada antiga : Escudos) : Escudos := max 0 (antiga - ajustada)

/-- Source: DL 45103/1963 [decreto] art. 17 § 1 (vigor 1900-01-01). For taxpayers in professions outside the Imposto
Profissional table, liquidation must be made by 1963-09-15. -/
def art17_liquidacaoEmPrazo (d : Date) : Bool := decide (d ≤ ⟨1963, 9, 15⟩)

/-- Source: DL 45103/1963 [decreto] art. 17 § 1 (vigor 1900-01-01). Payment is a single instalment, in October 1963. -/
def art17_pagamentoNoMes (d : Date) : Bool := d.y == 1963 && d.m == 10

/-- Source: DL 45103/1963 [decreto] art. 20 (vigor 1900-01-01). Persons newly subject to the contribuição by the code must
file the declarations of art. 111 by 1964-03-15: obligation, and whether a filing on `d` is in time. -/
def art20_entregaEmPrazo (novoContribuinte : Bool) (d : Date) : Bool := !novoContribuinte || decide (d ≤ ⟨1964, 3, 15⟩)

/-! ## Anexo (Código): groups A and B -/

/-- Source: DL 45103/1963 [anexo] art. 7 f) (vigor 1976-07-05). Three-year average of rendimentos colectáveis above 300
contos, stated on the sum of the three years (strictly above 900 contos). -/
def art7_f (soma3Anos : Escudos) : Bool := decide (soma3Anos > 3 * (300 * conto))

/-- Facts about a taxpayer relevant for group A. -/
structure Contribuinte where
  anonimaOuComanditaPorAcoes : Bool
  cooperativa : Bool
  sociedadeComercialOuCivilFormaComercial : Bool
  capital : Escudos
  instituicaoCreditoOuSeguros : Bool
  /-- regime of art. 2 § único, or the conditions of arts. 3, 4 or 5 -/
  regimeArt2UnicoOuArts345 : Bool
  /-- sum of the rendimentos colectáveis (group B basis) over the last three years -/
  soma3Anos : Escudos

/-- Source: DL 45103/1963 [anexo] art. 7 (vigor 1976-07-05). Taxed under group A: a) sociedades anónimas e em comandita por
acções; b) cooperativas; c) other sociedades with capital above 3000 contos; d) credit institutions and insurers; e) art. 2
§ único and arts. 3-5 cases; f) average rendimento above 300 contos (g is eliminated). -/
def art7_grupoA (c : Contribuinte) : Bool :=
  c.anonimaOuComanditaPorAcoes || c.cooperativa
  || (c.sociedadeComercialOuCivilFormaComercial && decide (c.capital > 3000 * conto))
  || c.instituicaoCreditoOuSeguros || c.regimeArt2UnicoOuArts345 || art7_f c.soma3Anos

/-- Source: DL 45103/1963 [anexo] art. 8 (vigor 1900-01-01). The circumstances for group A are tested in December of the
year before the contribuição year, or in the month of cessation (read as either month). -/
def art8_pertenceGrupoA (anoContribuicao : Nat) (cessouEm : Option Date) (condicaoNoMes : Nat → Nat → Bool) : Bool :=
  condicaoNoMes (anoContribuicao - 1) 12
  || (match cessouEm with
      | none => false
      | some c => condicaoNoMes c.y c.m)

/-- Source: DL 45103/1963 [anexo] art. 8 § 1 (vigor 1900-01-01). The finance office notifies the f) taxpayers of their
inclusion in group A within eight days of the definitive fixing of the last year's taxable income. -/
def art8_p1_notificacaoEmPrazo (fixacaoDefinitiva notificacao : Date) : Bool := decide (notificacao ≤ fixacaoDefinitiva.addDays 8)

/-- Source: DL 45103/1963 [anexo] art. 8 § 2 (vigor 1900-01-01). An f) taxpayer may ask to move to group B when, in three
consecutive years, the rendimentos colectados by group A are each below 300 contos. -/
def art8_p2_podeRequererGrupoB (taxpayerAlineaF : Bool) (r1 r2 r3 : Escudos) : Bool :=
  taxpayerAlineaF && decide (r1 < 300 * conto) && decide (r2 < 300 * conto) && decide (r3 < 300 * conto)

/-- Source: DL 45103/1963 [anexo] art. 9 (vigor 1900-01-01). A group B taxpayer may opt for group A if it says so in the
art. 45 declaration. -/
def art9_podeOptarGrupoA (grupoB mencionouNaDeclaracao : Bool) : Bool := grupoB && mencionouNaDeclaracao

/-- Source: DL 45103/1963 [anexo] art. 9 § único (vigor 1900-01-01). Return to group B can be requested only after three
years from the option. -/
def art9_p_podeRegressarGrupoB (anosDesdeOpcao : Nat) : Bool := decide (anosDesdeOpcao ≥ 3)

/-- Source: DL 45103/1963 [anexo] art. 17 (vigor 1900-01-01). Workers' production cooperatives get the exemption of art. 14
n.º 8 only if at least three quarters of the workers are members and no member holds more than 10 % of the capital. -/
def art17_isencaoCooperativaOperaria (socios trabalhadores : Nat) (maiorParticipacao : Rate) : Bool :=
  decide (4 * socios ≥ 3 * trabalhadores) && decide (maiorParticipacao ≤ 10000)

/-! ## Anexo (Código): exemptions -/

/-- Source: DL 45103/1963 [anexo] art. 18 n.os 3 e 7 (vigor 1976-07-05). Temporary exemption for the pousadas regionais
(art. 5 of DL 31259) and for Lisnave (art. 9 of DL 44708). -/
def art18_n3_n7_isento (pousadaRegional lisnave : Bool) : Bool := pousadaRegional || lisnave

/-- Source: DL 45103/1963 [anexo] art. 18 n.º 8 (vigor 1976-07-05). Metallurgical establishments are exempt for the part of
profits from treating national ores and coals, during ten years from installation: the exempt amount on `d`. -/
def art18_n8_isencao (lucroMineriosCarvoesNacionais : Escudos) (instalacao d : Date) : Escudos :=
  if dentroDeDezAnos instalacao d then max lucroMineriosCarvoesNacionais 0 else 0

/-- Source: DL 45103/1963 [anexo] art. 18 n.º 9 (vigor 1976-07-05). Mine operators are exempt for ten years from the date
the adequacy of the equipment is recognised by despacho of the Secretário de Estado da Energia e Minas. -/
def art18_n9_isento (despachoReconhecimento : Option Date) (d : Date) : Bool :=
  match despachoReconhecimento with
  | none => false
  | some r => dentroDeDezAnos r d

/-- Source: DL 45103/1963 [anexo] art. 18 § 2 (vigor 1976-07-05). The Minister may exempt profits from licensing patents,
trademarks and the like used in industrial units in disadvantaged regions or exploiting local resources, only within the
first ten years of the unit's operation, and on a reasoned opinion. -/
def art18_p2_isencaoPossivel (parecerFundamentado unidadeRegiaoDesfavorecidaOuRecursosLocais : Bool)
    (inicioExploracao d : Date) : Bool :=
  parecerFundamentado && unidadeRegiaoDesfavorecidaOuRecursosLocais && dentroDeDezAnos inicioExploracao d

/-- Source: DL 45103/1963 [anexo] art. 18 § 3 (vigor 1976-07-05). The Minister may exempt all or part of the profits of
occasional activities raising funds for social purposes, on a reasoned opinion: exempt amount. -/
def art18_p3_isencao (parecerFundamentado atividadeOcasionalFimSocial : Bool) (lucros parteConcedida : Escudos) : Escudos :=
  if parecerFundamentado && atividadeOcasionalFimSocial then min (max parteConcedida 0) (max lucros 0) else 0

/-! ## Anexo (Código): determination of taxable profit -/

/-- Kinds of provision of art. 33. -/
inductive ProvisaoTipo
  | processosJudiciais | acidentesTrabalho | creditosDuvidosos | existencias | disciplinaSupervisao | outra
  deriving DecidableEq, Repr

/-- Source: DL 45103/1963 [anexo] art. 33 (vigor 1976-07-05). Amount of a provision accepted for art. 26 n.º 8: only types
a) to e); b) capped at 80 % of the premiums that would be due to a national insurer; c) and d) within the Minister's limit
(§ 1); `finalidadeCumprida` says the provision serves its stated purpose. -/
def art33_provisaoAdmitida (t : ProvisaoTipo) (finalidadeCumprida : Bool) (montante premiosHipoteticos : Escudos)
    (limiteMinisterial : Option Escudos) : Escudos :=
  let m := max montante 0
  if !finalidadeCumprida then 0 else
  match t with
  | .acidentesTrabalho => if m * 100 ≤ premiosHipoteticos * 80 then m else premiosHipoteticos * 80 / 100
  | .creditosDuvidosos | .existencias =>
      match limiteMinisterial with
      | some l => min m (max l 0)
      | none => m
  | .processosJudiciais | .disciplinaSupervisao => m
  | .outra => 0

/-- Source: DL 45103/1963 [anexo] art. 33 § 2 (vigor 1976-07-05). A provision that is not needed because the events did not
occur, or that was used for other purposes, becomes a proveito of the exercício. -/
def art33_p2_proveito (naoSubsiste usadaParaOutroFim : Bool) (montante : Escudos) : Escudos :=
  if naoSubsiste || usadaParaOutroFim then montante else 0

/-- Beneficiary classes of art. 36. -/
inductive BeneficiarioDonativo
  | estadoOuAutarquia | ensinoInvestigacaoReconhecida | entidadeUtilidadePublicaEnsinoCulturaAssistencia | outro
  deriving DecidableEq, Repr

/-- Source: DL 45103/1963 [anexo] art. 36 (vigor 1976-07-05). Donation counted as cost: up to 10 % of the previous year's
taxed income for recognised education/research institutions (a), 5 % for the entities of b), all of it for the State and
local authorities (§ único), nothing for other beneficiaries. -/
def art36_donativoCusto (b : BeneficiarioDonativo) (donativo rendimentoAnoAnterior : Escudos) : Escudos :=
  match b with
  | .estadoOuAutarquia => donativo
  | .ensinoInvestigacaoReconhecida => minPct donativo rendimentoAnoAnterior 10
  | .entidadeUtilidadePublicaEnsinoCulturaAssistencia => minPct donativo rendimentoAnoAnterior 5
  | .outro => 0

/-- An income item eligible (or not) for the deductions of art. 42: (eligible, gross amount, tax due). -/
abbrev ItemArt42 := Bool × Escudos × Escudos

/-- Source: DL 45103/1963 [anexo] art. 42 a) e § 1 (vigor 1976-07-05). Dividends from national companies subject to the
tax: holder is a commercial company (or civil in commercial form), held two consecutive years (or since a foundation less
than two years ago), with a stake of at least 25 %. -/
def art42_a_elegivel (titularSociedadeComercial participadaNacionalSujeita detidaDoisAnos detidaDesdeFundacaoRecente : Bool)
    (participacao : Rate) : Bool :=
  titularSociedadeComercial && participadaNacionalSujeita && (detidaDoisAnos || detidaDesdeFundacaoRecente)
  && decide (participacao ≥ 25000)

/-- Source: DL 45103/1963 [anexo] art. 42 b) (vigor 1976-07-05). Dividends and interest from national securities in which
insurers' technical reserves are invested, or held by companies that merely manage a portfolio and have capital above
100000 contos. -/
def art42_b_elegivel (titulosNacionais reservasTecnicasSeguros gestaoDeCarteira : Bool) (capital : Escudos) : Bool :=
  titulosNacionais && (reservasTecnicasSeguros || (gestaoDeCarteira && decide (capital > 100000 * conto)))

/-- Source: DL 45103/1963 [anexo] art. 42 § 2 (vigor 1976-07-05). Amounts to deduct are net of tax when due. -/
def art42_somaLiquida (itens : List ItemArt42) : Escudos :=
  itens.foldl (fun s (i : ItemArt42) => if i.1 then s + (i.2.1 - i.2.2) else s) 0

/-- Source: DL 45103/1963 [anexo] art. 42 (vigor 1976-07-05). Deduction from the lucro líquido, up to its amount. -/
def art42_deducao (lucroLiquido : Escudos) (itens : List ItemArt42) : Escudos :=
  min (max lucroLiquido 0) (art42_somaLiquida itens)

/-- Source: DL 45103/1963 [anexo] art. 43 (vigor 1968-04-10). A loss is deducted from the taxable profits of one or more of
the next three years; the first component is the loss left unabsorbed (lost), the second the profits after deduction. -/
def art43_aplicar (prejuizo : Escudos) : List Escudos → Escudos × List Escudos
  | [] => (prejuizo, [])
  | l :: ls =>
    let d := min prejuizo (max l 0)
    let r := art43_aplicar (prejuizo - d) ls
    (r.1, (l - d) :: r.2)

/-- Source: DL 45103/1963 [anexo] art. 43 § 1 (vigor 1968-04-10). Losses of an exempt or reduced-rate activity are not
deducted from profits of other activities under the general regime. -/
def art43_p1_aproveita (prejuizoDeAtividadeIsentaOuReduzida lucroDeOutraAtividadeRegimeGeral : Bool) : Bool :=
  !(prejuizoDeAtividadeIsentaOuReduzida && lucroDeOutraAtividadeRegimeGeral)

/-- Source: DL 45103/1963 [anexo] art. 43 § 3 (vigor 1968-04-10). Except for succession by death, the deduction does not
benefit a taxpayer who replaces the one who suffered the loss. -/
def art43_p3_aproveita (mesmoContribuinte sucessaoPorMorte : Bool) : Bool := mesmoContribuinte || sucessaoPorMorte

/-- Source: DL 45103/1963 [anexo] art. 43 (vigor 1968-04-10). Loss carry-forward over the three following years' profits
(`l1 l2 l3`), applied only when §§ 1 and 3 allow it. -/
def art43_reporte (prejuizo : Escudos) (aproveita : Bool) (l1 l2 l3 : Escudos) : Escudos × List Escudos :=
  if aproveita then art43_aplicar prejuizo [l1, l2, l3] else (prejuizo, [l1, l2, l3])

/-- Source: DL 45103/1963 [anexo] art. 44 (vigor 1976-07-05). Profits taken to reserves count for the deduction when the
reinvestment in new installations or equipment of national interest is concluded within the three following years. -/
def art44_reinvestimentoNoPrazo (anoReserva anoConclusao : Nat) (interesseParaFomento : Bool) : Bool :=
  interesseParaFomento && decide (anoReserva < anoConclusao ∧ anoConclusao ≤ anoReserva + 3)

/-- Source: DL 45103/1963 [anexo] art. 44 (vigor 1976-07-05). The deduction may be taken in the three years right after the
conclusion of the investment. -/
def art44_anoNaJanela (anoConclusao ano : Nat) : Bool := decide (anoConclusao < ano ∧ ano ≤ anoConclusao + 3)

/-- Source: DL 45103/1963 [anexo] art. 44 § 3 (vigor 1976-07-05). The request must be filed in January of the year after the
conclusion of the investment. -/
def art44_p3_tardio (conclusao entrega : Date) : Bool := decide (⟨conclusao.y + 1, 1, 31⟩ < entrega)

/-- Source: DL 45103/1963 [anexo] art. 44 § 3 (vigor 1976-07-05). A late request loses the deduction for the years elapsing
up to the end of the year in which it was filed. -/
def art44_p3_anoPerdido (conclusao entrega : Date) (ano : Nat) : Bool :=
  art44_p3_tardio conclusao entrega && decide (ano ≤ entrega.y)

/-- Source: DL 45103/1963 [anexo] art. 44 § 2 (vigor 1976-07-05). Annual quotas over the three-year window; the part that
cannot be deducted in a year for lack of profit is carried to the following years but not beyond the window. Items are
(quota, profit, year admissible); result is the unused remainder (lost) and the profits after deduction. -/
def art44_p2_aplicar (carry : Escudos) : List (Escudos × Escudos × Bool) → Escudos × List Escudos
  | [] => (carry, [])
  | (q, l, e) :: rest =>
    let cap := carry + (if e then max q 0 else 0)
    let d := min cap (max l 0)
    let r := art44_p2_aplicar (cap - d) rest
    (r.1, (l - d) :: r.2)

/-- Source: DL 45103/1963 [anexo] art. 44 § 1 (vigor 1976-07-05). Deduction depends on a despacho of the Minister on request
after examining the books. -/
def art44_p1_deducaoConcedida (requerimento despachoMinistro exameEscrita : Bool) : Bool :=
  requerimento && despachoMinistro && exameEscrita

/-- Source: DL 45103/1963 [anexo] art. 44 § 4 (vigor 1976-07-05). Conclusion of the investment is the date installations or
equipment start to be used. -/
def art44_p4_conclusao (inicioUtilizacao : Date) : Date := inicioUtilizacao

/-! ## Anexo (Código): declarations and procedure -/

/-- Source: DL 45103/1963 [anexo] art. 47 e § 3 (vigor 1976-07-05). Date of cessation: for a regular company seated in
Portugal, the approval of the liquidator's accounts; otherwise the closing of accounts, or, with no books and not such a
company, the date on which art. 58 § 2 is met. -/
def art47_dataCessacao (sociedadeRegularComSedeNoContinente semEscrita : Bool)
    (encerramentoContas aprovacaoContasLiquidatario requisitosArt58p2 : Date) : Date :=
  if sociedadeRegularComSedeNoContinente then aprovacaoContasLiquidatario
  else if semEscrita then requisitosArt58p2 else encerramentoContas

/-- Source: DL 45103/1963 [anexo] art. 47 (vigor 1976-07-05). The model 2 declaration is due within thirty days from the
total cessation of activity. -/
def art47_entregaEmPrazo (cessacao entrega : Date) : Bool := decide (entrega ≤ cessacao.addDays 30)

/-- Source: DL 45103/1963 [anexo] art. 47 § 2 (vigor 1976-07-05). Taxpayers of arts. 3 and 5 are bound only when they cease
all activity in the continent and islands; others on total cessation. -/
def art47_obrigado (art3Ou5 cessouTotalmente cessouTotalNoContinenteEIlhas : Bool) : Bool :=
  if art3Ou5 then cessouTotalNoContinenteEIlhas else cessouTotalmente

/-- Source: DL 45103/1963 [anexo] art. 47 § 1 (vigor 1976-07-05). Documents that form part of the declaration: a) list of
liquidators, b) minutes or court decision certificate, c) liquidation result map, d) elements of art. 46 d) to g), e) final
balance sheet; plus, in the corpo, two copies and the elements of art. 45. -/
def art47_p1_documentosCompletos (emDuplicado elementosArt45 relacaoLiquidatarios copiaAtaOuCertidao mapaResultados
    elementosArt46 balancoFinal : Bool) : Bool :=
  emDuplicado && elementosArt45 && relacaoLiquidatarios && copiaAtaOuCertidao && mapaResultados && elementosArt46 && balancoFinal

/-- Source: DL 45103/1963 [anexo] art. 49 (vigor 1900-01-01). The finance office may ask for written clarification only
when the declaration is not clear enough, and the deadline fixed cannot exceed fifteen days. -/
def art49_pedidoValido (declaracaoSuficientementeClara : Bool) (prazoFixadoDias : Nat) : Bool :=
  !declaracaoSuficientementeClara && decide (prazoFixadoDias ≤ 15)

/-- Source: DL 45103/1963 [anexo] art. 53 (vigor 1900-01-01). Group A taxpayers communicate the identification of their
responsible técnico de contas within 30 days after admission. -/
def art53_comunicacaoEmPrazo (admissao comunicacao : Date) : Bool := decide (comunicacao ≤ admissao.addDays 30)

/-! ## Theorems -/

/-- The code starts on 1963-07-31 on the reading "data + 30 dias". -/
theorem art2_inicio_1963_07_31 : art2_inicioVigenciaCodigo = ⟨1963, 7, 31⟩ := by decide

/-- The 1 % rate is lower than the 3,48 % it replaces. -/
theorem art3_taxa_reduzida : art3_taxaSegurosNaoAutorizados < art3_taxaAnterior := by decide

/-- From 1964 the only special regimes left are the two exceptions. -/
theorem art3_so_excecoes (d : Date) (h : ¬ d < ⟨1964, 1, 1⟩) (a b : Bool) :
    art3_regimeEspecialSubsiste d a b = (a || b) := by
  simp [art3_regimeEspecialSubsiste, h]

/-- The 20 % ceiling is available only when 15 % would lower the global liquidation. -/
theorem art13_vinte_so_se_baixa (a b : Escudos) (h : art13_taxaMaxima1964 a b = 20000) : a < b := by
  unfold art13_taxaMaxima1964 taxaBase80 at h
  split at h
  · assumption
  · omega

/-- The provisional liquidation of art. 14 never exceeds the old colecta (in the same 10⁻⁵ scale) when it is non-negative. -/
theorem art14_nao_excede (c : Escudos) (h : 0 ≤ c) : art14_liquidacaoProvisoria c ≤ scaled c 100000 := by
  simp only [art14_liquidacaoProvisoria, scaled]
  omega

/-- A taxpayer whose rate-driven increase is at most 100 % stays under the old legislation. -/
theorem art2_ate_100_fica_na_lei_antiga (c a : Escudos) (h : a ≤ c) : art2_regime1963 c a = .legislacaoAnterior := by
  simp [art2_regime1963]; omega

/-- Art. 16: a new conhecimento and an annulment are never both positive. -/
theorem art16_nao_ambos (a b : Escudos) : art16_novoConhecimento a b = 0 ∨ art16_anulacao a b = 0 := by
  unfold art16_novoConhecimento art16_anulacao; omega

/-- Art. 16: new minus annulment is exactly the change in colecta. -/
theorem art16_diferenca (a b : Escudos) : art16_novoConhecimento a b - art16_anulacao a b = a - b := by
  unfold art16_novoConhecimento art16_anulacao; omega

/-- A taxpayer within the 100 % limit gets no discount under art. 16 § 1. -/
theorem art16_sem_excedente (c a : Escudos) (h : a ≤ c) (k : Escudos) (hk : 0 ≤ k) :
    art16_colectaCodigoAjustada k c a = k := by
  unfold art16_colectaCodigoAjustada art16_excedenteAgravamento; omega

/-- Art. 8 § 2 against art. 7 f): three years each below 300 contos never satisfy the f) condition. -/
theorem art8_p2_implica_fora_de_f (r1 r2 r3 : Escudos) (h : art8_p2_podeRequererGrupoB true r1 r2 r3 = true) :
    art7_f (r1 + r2 + r3) = false := by
  simp [art8_p2_podeRequererGrupoB, art7_f, conto] at h ⊢
  omega

/-- An average of exactly 300 contos is not enough for group A under f). -/
theorem art7_f_fronteira : art7_f (3 * (300 * conto)) = false := by decide

/-- A capital of exactly 3000 contos is not "superior a 3000 contos". -/
theorem art7_c_fronteira (c : Contribuinte) (h1 : c.anonimaOuComanditaPorAcoes = false) (h2 : c.cooperativa = false)
    (h3 : c.instituicaoCreditoOuSeguros = false) (h4 : c.regimeArt2UnicoOuArts345 = false) (h5 : c.soma3Anos = 0)
    (h6 : c.capital = 3000 * conto) : art7_grupoA c = false := by
  simp [art7_grupoA, art7_f, h1, h2, h3, h4, h5, h6, conto]

/-- Donations to the State are fully a cost; a recognised education body gets a higher cap than the b) entities. -/
theorem art36_a_maior_que_b (d r : Escudos) (hr : 0 ≤ r) (hd : 0 ≤ d) :
    art36_donativoCusto .entidadeUtilidadePublicaEnsinoCulturaAssistencia d r
      ≤ art36_donativoCusto .ensinoInvestigacaoReconhecida d r := by
  simp only [art36_donativoCusto, minPct]
  split <;> split <;> omega

/-- A donation never counts for more than was given (for non-negative donations and income). -/
theorem art36_nao_excede (b : BeneficiarioDonativo) (d r : Escudos) (hr : 0 ≤ r) (hd : 0 ≤ d) :
    art36_donativoCusto b d r ≤ d := by
  cases b <;> simp only [art36_donativoCusto, minPct] <;> (try split) <;> omega

/-- Art. 33: the accident-reserve provision never exceeds 80 % of the hypothetical premiums. -/
theorem art33_b_limite (m p : Escudos) (hp : 0 ≤ p) :
    (art33_provisaoAdmitida .acidentesTrabalho true m p none) * 100 ≤ p * 80 := by
  simp only [art33_provisaoAdmitida]
  simp
  split <;> omega

/-- Art. 33: provisions of other kinds are not admitted. -/
theorem art33_outra_zero (f : Bool) (m p : Escudos) (l : Option Escudos) :
    art33_provisaoAdmitida .outra f m p l = 0 := by
  cases f <;> simp [art33_provisaoAdmitida]

/-- Art. 42: the deduction never exceeds the lucro líquido. -/
theorem art42_nao_excede_lucro (l : Escudos) (is : List ItemArt42) (h : 0 ≤ l) : art42_deducao l is ≤ l := by
  unfold art42_deducao; omega

/-- Art. 43: the unabsorbed loss is never negative and never larger than the loss. -/
theorem art43_resto_limites (p : Escudos) (ls : List Escudos) (h : 0 ≤ p) :
    0 ≤ (art43_aplicar p ls).1 ∧ (art43_aplicar p ls).1 ≤ p := by
  induction ls generalizing p with
  | nil => simp [art43_aplicar]; omega
  | cons l ls ih =>
    have := ih (p - min p (max l 0)) (by omega)
    simp only [art43_aplicar]
    omega

/-- Art. 43: the deduction keeps the number of years, so a fourth year is never reached. -/
theorem art43_tres_anos (p l1 l2 l3 : Escudos) (b : Bool) : ((art43_reporte p b l1 l2 l3).2).length = 3 := by
  cases b <;> simp [art43_reporte, art43_aplicar]

/-- Art. 43: a loss of 100 against profits 30, 30, 30 leaves 10 lost after three years. -/
theorem art43_exemplo : art43_aplicar 100 [30, 30, 30] = (10, [0, 0, 0]) := by decide

/-- Art. 43 § 1 and § 3: losses of an exempt activity against general-regime profit are never carried. -/
theorem art43_p1_exclui : art43_p1_aproveita true true = false := by decide

/-- Art. 44: filing late in the year after conclusion loses the first deduction year. -/
theorem art44_entrega_tardia_perde_primeiro_ano (c e : Date) (h : (⟨c.y + 1, 1, 31⟩ : Date) < e) (hy : e.y = c.y + 1) :
    art44_p3_anoPerdido c e (c.y + 1) = true := by
  simp [art44_p3_anoPerdido, art44_p3_tardio, h, hy]

/-- Art. 44: a request in January of the year after conclusion loses no year. -/
theorem art44_entrega_em_janeiro_nao_perde (c e : Date) (h : e.y = c.y + 1) (hm : e.m = 1) (hd : e.d ≤ 31) (ano : Nat) :
    art44_p3_anoPerdido c e ano = false := by
  have : ¬ ((⟨c.y + 1, 1, 31⟩ : Date) < e) := by
    show ¬ (Date.key ⟨c.y + 1, 1, 31⟩ < Date.key e)
    simp [Date.key, h, hm]
    omega
  simp [art44_p3_anoPerdido, art44_p3_tardio, this]

/-- Art. 44 § 2: the unused remainder is never negative. -/
theorem art44_resto_nao_negativo (c : Escudos) (xs : List (Escudos × Escudos × Bool)) (h : 0 ≤ c) :
    0 ≤ (art44_p2_aplicar c xs).1 := by
  induction xs generalizing c with
  | nil => simpa [art44_p2_aplicar] using h
  | cons x xs ih =>
    obtain ⟨q, l, e⟩ := x
    simp only [art44_p2_aplicar]
    apply ih
    cases e <;> simp <;> omega

/-- Art. 44: the three-year window starts the year after conclusion and does not include the year of conclusion. -/
theorem art44_janela (c : Nat) : art44_anoNaJanela c c = false ∧ art44_anoNaJanela c (c + 3) = true
    ∧ art44_anoNaJanela c (c + 4) = false := by
  simp [art44_anoNaJanela]

/-- Art. 47: cessation date of a regular company is the approval of the liquidator's accounts. -/
theorem art47_sociedade_aprovacao (s : Bool) (e a r : Date) (h : s = true) :
    art47_dataCessacao s false e a r = a := by
  simp [art47_dataCessacao, h]

/-- Art. 49: a clarification request with a 16-day deadline is invalid. -/
theorem art49_16_dias_invalido : art49_pedidoValido false 16 = false := by decide
