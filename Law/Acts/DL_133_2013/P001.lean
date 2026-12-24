import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Decreto-Lei n.º 133/2013 (corpo), batch 001

## Formalized
* art. 7: "empresas participadas" (permanent public holding that does not amount to dominant influence).
* art. 9: "influência dominante" (four alternatives, and the extra voting rights counted for the majority of votes).
* art. 29: indebtedness regime of non-financial public companies (ban, DGTF authorization, direct negotiation, IGCP opinion,
  30-day communication, binding opinions).
* art. 31 n.os 2, 4, 5: size of the board, finance-minister director and the 1 % of net assets approval.
* art. 33: supervisory body (max 3 members, DGTF nominee, prior opinion above 5 % of net assets).
* art. 35: forms of extinction and the duty to propose measures or extinction after three years of negative equity (90 days).
* arts. 73 and 75: entry into force (60 days after publication) and the 180-day adaptation of statutes.

## Modelling choices and readings
* Judgment facts are `Bool` inputs (e.g. whether a holding has "objetivos exclusivamente financeiros", whether size and
  complexity "justificam" another board size, whether a statute "contraria" the decree-law).
* art. 7 n.º 2: only a holding that is purely financial **and** without the intention to influence
  the company is not permanent. «sem qualquer intenção de influenciar» is read as describing that
  financial holding. The other reading, to the letter, asks for three things at once: objectives
  that are not only financial, no intention to influence, and more than one year
  (`participacaoPermanenteLiteral`). It would leave out the State that enters a company to weigh on
  its management.
* art. 9: "participação superior à maioria do capital" is read as more than half of the capital; the majority of votes as
  more than half of all votes, counting the votes of n.º 2 a) to e) (supplied already summed, the text gives no rule against
  double counting).
* art. 29: n.º 3 is read as moving a company covered by n.º 1 (and not excepted under n.º 2) to the authorization regime of
  n.º 4. A company freed by the n.º 2 exception is treated as not covered by n.º 1. A loan from a multilateral institution
  is simply not prohibited by n.º 1. Negative or positive equity is
  decided on the annual equity figure (`Int`).
* art. 33 n.º 4: two readings of whether the 5 % threshold also qualifies "operações de financiamento" are both defined.
* arts. 7 n.º 2 and 29 n.º 5: "superior a um ano" compares dates: after the same day of the next
  year (`maisDeUmAno`).
* Calendar: 60 days after publication is `Date.addDays 60`; the 180 days run from the entry into force.
* arts. 29 n.º 6, 35 n.º 3 and 73 n.º 1: the periods for the company to act follow the Código Civil,
  art. 279 (`fimPrazo`): consecutive days, and an end on a Sunday or holiday passes to the next
  working day. Those of arts. 29 n.º 6 and 35 n.º 3 bind the company towards the IGCP and its
  shareholder, outside an administrative procedure. The other reading of these two: working days, by
  the Código do Procedimento Administrativo (DL 4/2015 [anexo] art. 87 c)). That of art. 73 n.º 1 is
  for the review of the statutes, and ended in 2014, before that Código.

## Findings
* `art29_gap_zero_equity`, `art29_semRegra_iff`: art. 29 n.º 4 is about companies with «capital
  próprio negativo» and n.º 5 about those with «capital próprio positivo». Neither number names a
  company outside n.º 1 with equity of exactly zero, and the authorization of n.º 4 is not extended
  to it. Only this gap is claimed. That such a company falls under no rule is not: by n.º 5,
  «Apenas» the companies with positive equity «podem, de forma direta e autónoma, negociar e
  contrair financiamento», so it may not.

## Theorems
* `art7_n2_readings_differ`, `participacaoPermanente_of_literal`, `art9_votes_monotone`,
  `art33_n4_readings_differ`, `art29_semRegra_iff`, `art29_gap_zero_equity`.

## Left out
* art. 7 n.º 1 "direta ou indireta": any holding in the list counts, whatever the chain.
* art. 29 n.os 7 (quarterly IGCP report, organisational) and the lender type for non-n.º 1 companies.
* art. 31 n.os 1, 3, 6 (adjustment to size, statutes, gender objective) have no decidable condition.
* art. 33 n.os 1 to 3 beyond the member limit (choice of body, CSC regime).
* art. 35 n.º 2 (rules of dissolution not applicable to EPEs) and the content of the proposal.
-/

namespace Law.Acts.DL_133_2013.P001

open Law.Prazos (addMonths calendario ccEnd)

/-! ### Art. 7 and 9 -/

/-- The last of `dias` days after `inicio`, for an act.
Source: DL 47344/1966 [anexo] art. 279 b) e e) (vigor 1900-01-01). -/
def fimPrazo (inicio : Law.Date) (dias : Nat) : Law.Date :=
  Law.Date.ofDays (ccEnd calendario inicio.toDays dias)

/-- From `inicio` to `fim` there is more than one year.
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). -/
def maisDeUmAno (inicio fim : Law.Date) : Bool := decide (addMonths inicio 12 < fim)

/-- One public holding in a company. -/
structure Participacao where
  titularPublico : Bool
  /-- its objectives are only financial -/
  soFinanceira : Bool
  semIntencaoDeInfluenciar : Bool
  /-- day on which the public entity became the holder -/
  desde : Law.Date

/-- Source: DL 133/2013 [corpo] art. 7 n.º 2 (vigor 1900-01-01). A holding is permanent when it is
held for more than one year and is not a purely financial one, without the intention to influence
the management. -/
def participacaoPermanente (p : Participacao) (hoje : Law.Date) : Bool :=
  !(p.soFinanceira && p.semIntencaoDeInfluenciar) && maisDeUmAno p.desde hoje

/-- Source: DL 133/2013 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The reading to the letter: three
conditions at once. -/
def participacaoPermanenteLiteral (p : Participacao) (hoje : Law.Date) : Bool :=
  !p.soFinanceira && p.semIntencaoDeInfluenciar && maisDeUmAno p.desde hoje

/-- The State holds a part of a company for five years, for strategic reasons and to influence its
management: a permanent holding, but not to the letter. -/
theorem art7_n2_readings_differ :
    participacaoPermanente ⟨true, false, false, ⟨2020, 1, 1⟩⟩ ⟨2025, 1, 2⟩ = true ∧
      participacaoPermanenteLiteral ⟨true, false, false, ⟨2020, 1, 1⟩⟩ ⟨2025, 1, 2⟩ = false := by
  decide +kernel

/-- What is permanent to the letter is permanent. -/
theorem participacaoPermanente_of_literal (p : Participacao) (hoje : Law.Date)
    (h : participacaoPermanenteLiteral p hoje = true) : participacaoPermanente p hoje = true := by
  simp only [participacaoPermanenteLiteral, participacaoPermanente, Bool.and_eq_true] at h ⊢
  simp_all

/-- Source: DL 133/2013 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Company is "participada" when some public entity holds a
permanent holding and the public holdings together do not give dominant influence (art. 9). -/
def empresaParticipada (participacoes : List Participacao) (influenciaDominante : Bool)
    (hoje : Law.Date) : Bool :=
  participacoes.any (fun p => p.titularPublico && participacaoPermanente p hoje) &&
    !influenciaDominante

/-- Source: DL 133/2013 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Voting rights counted for art. 9 n.º 1 b): direct ones plus
those of alíneas a) to e) (third parties, controlled entities, group companies, voting agreements, influence contracts). -/
def votosContabilizados (diretos porTerceiro porEntidadeControlada porGrupo porAcordo porContratoInfluencia : Nat) : Nat :=
  diretos + porTerceiro + porEntidadeControlada + porGrupo + porAcordo + porContratoInfluencia

/-- Source: DL 133/2013 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Dominant influence when the public entity holds more than
half the capital (a), the majority of votes (b), may appoint or remove the majority of the management or supervisory
body (c), or has qualified holdings or special rights that decisively influence decisions (d). -/
def influenciaDominante (capitalDetido capitalTotal votosContados votosTotais : Nat)
    (designaOuDestituiMaioriaOrgao direitosEspeciaisDeterminantes : Bool) : Bool :=
  decide (2 * capitalDetido > capitalTotal) || decide (2 * votosContados > votosTotais)
    || designaOuDestituiMaioriaOrgao || direitosEspeciaisDeterminantes

/-- Counting more voting rights under art. 9 n.º 2 never removes dominant influence. -/
theorem art9_votes_monotone (c ct v v' vt : Nat) (o d : Bool) (h : v ≤ v')
    (hd : influenciaDominante c ct v vt o d = true) : influenciaDominante c ct v' vt o d = true := by
  unfold influenciaDominante at hd ⊢
  simp only [Bool.or_eq_true, decide_eq_true_eq] at hd ⊢
  rcases hd with ((h | h) | h) | h
  · exact Or.inl (Or.inl (Or.inl h))
  · exact Or.inl (Or.inl (Or.inr (by omega)))
  · exact Or.inl (Or.inr h)
  · exact Or.inr h

/-! ### Art. 29 -/

/-- Facts about the company for art. 29. -/
structure Empresa29 where
  /-- foi ou é integrada no sector das administrações públicas (SEC) -/
  integradaAPU : Bool
  /-- sofre influência dominante de empresa integrada nas administrações públicas -/
  sobInfluenciaDeIntegrada : Bool
  /-- annual equity, in cents -/
  capitalProprio : Int
  /-- the finance minister authorized the exception of n.º 2 -/
  excecaoN2Autorizada : Bool
  /-- por razões de concorrência não pode obter financiamento junto da DGTF -/
  semFinanciamentoDGTFPorConcorrencia : Bool

/-- A financing operation. -/
structure Operacao where
  multilateral : Bool
  /-- first and last day of the financing -/
  inicio : Law.Date
  reembolso : Law.Date
  derivadoTaxaJuroOuCambio : Bool

/-- Source: DL 133/2013 [corpo] art. 29 n.os 1 e 2 (vigor 2014-10-01). The company is under the ban of n.º 1 unless it is
under dominant influence without being integrated itself and the finance minister authorized the exception. -/
def regimeN1 (e : Empresa29) : Bool :=
  (e.integradaAPU || e.sobInfluenciaDeIntegrada)
    && !(e.sobInfluenciaDeIntegrada && !e.integradaAPU && e.excecaoN2Autorizada)

/-- Outcome of the regime of art. 29. -/
inductive Regime where
  | proibido
  | multilateralLivre
  | autorizacaoDGTF
  | negociacaoDireta (parecerIGCP : Bool)
  | semRegra
  deriving DecidableEq, Repr

/-- Source: DL 133/2013 [corpo] art. 29 n.os 1, 3, 4 e 5 (vigor 2014-10-01). Regime of a financing
operation with credit institutions.

Banned (n.º 1) except multilateral lenders; n.º 3 companies go to prior DGTF authorization (n.º 4),
as do negative-equity companies; positive-equity companies negotiate directly, with prior IGCP
opinion if the term exceeds one year or the operation is an interest or exchange derivative
(n.º 5). Neither n.º 4 nor n.º 5 names zero equity (`semRegra`); the «Apenas» of n.º 5 bars such a
company from direct financing. -/
def regime (e : Empresa29) (op : Operacao) : Regime :=
  if regimeN1 e then
    if op.multilateral then .multilateralLivre
    else if e.semFinanciamentoDGTFPorConcorrencia then .autorizacaoDGTF
    else .proibido
  else if e.capitalProprio < 0 then .autorizacaoDGTF
  else if e.capitalProprio > 0 then
    .negociacaoDireta (maisDeUmAno op.inicio op.reembolso || op.derivadoTaxaJuroOuCambio)
  else .semRegra

/-- A loan from 1 January 2024 to 1 January 2025 lasts exactly one year, and needs no opinion. One
more day does. -/
example :
    regime ⟨false, false, 1, false, false⟩ ⟨false, ⟨2024, 1, 1⟩, ⟨2025, 1, 1⟩, false⟩ =
        .negociacaoDireta false ∧
      regime ⟨false, false, 1, false, false⟩ ⟨false, ⟨2024, 1, 1⟩, ⟨2025, 1, 2⟩, false⟩ =
        .negociacaoDireta true := by decide +kernel

/-- Source: DL 133/2013 [corpo] art. 29 n.º 8 (vigor 2014-10-01). The IGCP opinions of n.os 4 and 5 are binding: where
authorization or an opinion is required the operation is allowed only with a favourable opinion (and, for n.º 4, the DGTF
authorization). `none` for `semRegra`: n.os 4 and 5 do not name zero equity, and the «Apenas» of
n.º 5 bars direct financing. -/
def operacaoPermitida (r : Regime) (autorizacaoDGTF parecerIGCPFavoravel : Bool) : Option Bool :=
  match r with
  | .proibido => some false
  | .multilateralLivre => some true
  | .autorizacaoDGTF => some (autorizacaoDGTF && parecerIGCPFavoravel)
  | .negociacaoDireta p => some (!p || parecerIGCPFavoravel)
  | .semRegra => none

/-- Source: DL 133/2013 [corpo] art. 29 n.º 6 (vigor 2014-10-01). Every financing contract must be reported to the IGCP at
most 30 days after it is concluded. -/
def comunicacaoTempestiva (celebracao comunicacao : Law.Date) : Bool :=
  decide (comunicacao ≤ fimPrazo celebracao 30)

/-- Contract of 12 September 2025: the 30 days end on Sunday, 12 October, and pass to the 13th. -/
example : comunicacaoTempestiva ⟨2025, 9, 12⟩ ⟨2025, 10, 13⟩ = true ∧
    comunicacaoTempestiva ⟨2025, 9, 12⟩ ⟨2025, 10, 14⟩ = false := by decide +kernel

/-- The companies that neither n.º 4 nor n.º 5 names (`semRegra`) are exactly those outside n.º 1
with zero equity. They are not free of any rule: the «Apenas» of n.º 5 bars them from direct
financing. -/
theorem art29_semRegra_iff (e : Empresa29) (op : Operacao) :
    regime e op = .semRegra ↔ regimeN1 e = false ∧ e.capitalProprio = 0 := by
  unfold regime
  by_cases h1 : regimeN1 e = true
  · simp only [h1, if_true]
    constructor
    · intro h
      split at h <;> (try split at h) <;> simp at h
    · intro h; simp at h
  · have h1' : regimeN1 e = false := by simpa using h1
    simp only [h1', Bool.false_eq_true, if_false]
    constructor
    · intro h
      refine ⟨trivial, ?_⟩
      split at h
      · simp at h
      · split at h
        · simp at h
        · omega
    · rintro ⟨-, h⟩
      simp [h]

/-- Finding: a company outside n.º 1 with zero equity is named neither in art. 29 n.º 4 nor in
n.º 5. The «Apenas» of n.º 5 still bars it from direct financing; `semRegra` only says that no
number names it. -/
theorem art29_gap_zero_equity :
    ∃ e op, regime e op = .semRegra :=
  ⟨⟨false, false, 0, false, false⟩, ⟨false, ⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩, false⟩, by decide⟩

/-! ### Art. 31 -/

/-- Source: DL 133/2013 [corpo] art. 31 n.º 2 (vigor 1900-01-01). The board has three members, unless size and complexity
or special regimes justify another composition; a sole director is allowed where the CSC permits it. -/
def composicaoAdministracaoValida (membros : Nat) (justificaComposicaoDiversa administradorUnicoPermitidoCSC : Bool) : Bool :=
  decide (membros = 3) || justificaComposicaoDiversa || (decide (membros = 1) && administradorUnicoPermitidoCSC)

/-- Source: DL 133/2013 [corpo] art. 31 n.º 4 (vigor 1900-01-01). A matter whose financial impact exceeds 1 % of net assets
must be expressly approved by the board member designated by the finance minister (amounts in cents). -/
def exigeAprovacaoMembroFinancas (impactoFinanceiro ativoLiquido : Int) : Bool :=
  decide (impactoFinanceiro * 100 > ativoLiquido)

/-- Who decides a matter of art. 31 n.º 4. -/
inductive Decisor where
  | boardComAnuencia
  | assembleiaGeral
  | despachoMinistros
  deriving DecidableEq, Repr

/-- Source: DL 133/2013 [corpo] art. 31 n.º 5 (vigor 1900-01-01). If that member does not agree, the
matter goes to the general meeting or, when there is none, to an order of the finance minister and
the sector minister. -/
def decisorQuandoRequerAprovacao (anuencia existeAssembleiaGeral : Bool) : Decisor :=
  if anuencia then .boardComAnuencia else if existeAssembleiaGeral then .assembleiaGeral else .despachoMinistros

/-! ### Art. 33 -/

/-- Source: DL 133/2013 [corpo] art. 33 n.º 2 (vigor 1900-01-01). The conselho fiscal has at most three effective members,
one of them designated on the DGTF's proposal. -/
def conselhoFiscalValido (membrosEfetivos : Nat) (umProposto : Bool) : Bool :=
  decide (1 ≤ membrosEfetivos) && decide (membrosEfetivos ≤ 3) && umProposto

/-- Source: DL 133/2013 [corpo] art. 33 n.º 4 (vigor 1900-01-01). Reading A: prior favourable opinion of the supervisory
board is needed for any financing operation, and for any act creating obligations above 5 % of net assets, unless approved in the
activity plans and budget. -/
def exigeParecerFiscalA (eFinanciamento : Bool) (obrigacoes ativoLiquido : Int) (aprovadoNoPlano : Bool) : Bool :=
  (eFinanciamento || decide (obrigacoes * 100 > 5 * ativoLiquido)) && !aprovadoNoPlano

/-- Source: DL 133/2013 [corpo] art. 33 n.º 4 (vigor 1900-01-01). Reading B: the 5 % threshold qualifies both financing
operations and other acts. -/
def exigeParecerFiscalB (_eFinanciamento : Bool) (obrigacoes ativoLiquido : Int) (aprovadoNoPlano : Bool) : Bool :=
  decide (obrigacoes * 100 > 5 * ativoLiquido) && !aprovadoNoPlano

/-- The readings differ: a small financing operation not in the plan needs the opinion only under reading A. -/
theorem art33_n4_readings_differ :
    ∃ f o a p, exigeParecerFiscalA f o a p ≠ exigeParecerFiscalB f o a p :=
  ⟨true, 1, 1000, false, by decide⟩

/-! ### Art. 35 -/

/-- How a public company is extinguished. -/
inductive FormaExtincao where
  | decretoLei
  | codigoSociedades
  deriving DecidableEq, Repr

/-- Source: DL 133/2013 [corpo] art. 35 n.º 1 (vigor 1900-01-01). An EPE is extinguished by decreto-lei; a commercial company
under the CSC, except one constituted by decreto-lei, which may also be extinguished by decreto-lei. -/
def formaExtincaoAdmitida (entidadePublicaEmpresarial constituidaPorDecretoLei : Bool) (f : FormaExtincao) : Bool :=
  match f with
  | .decretoLei => entidadePublicaEmpresarial || constituidaPorDecretoLei
  | .codigoSociedades => !entidadePublicaEmpresarial

/-- Source: DL 133/2013 [corpo] art. 35 n.º 3 (vigor 1900-01-01). With negative equity in three consecutive financial years
(`c3` the latest), the board must propose, within 90 days after approval of the third year's accounts, measures or extinction;
returns the last day, or the next working day, or `none` if not triggered. -/
def prazoPropostaCapitalNegativo (c1 c2 c3 : Int) (aprovacaoContasTerceiroExercicio : Law.Date) : Option Law.Date :=
  if c1 < 0 && c2 < 0 && c3 < 0 then some (fimPrazo aprovacaoContasTerceiroExercicio 90) else none

/-- Accounts approved on 31 March 2025: the 90 days end on Sunday, 29 June, and pass to the 30th. -/
example : prazoPropostaCapitalNegativo (-1) (-1) (-1) ⟨2025, 3, 31⟩ = some ⟨2025, 6, 30⟩ := by
  decide +kernel

/-! ### Arts. 73 and 75 -/

/-- Date of publication of the decree-law (Diário da República n.º 191/2013, 2013-10-03). -/
def dataPublicacao : Law.Date := ⟨2013, 10, 3⟩

/-- Source: DL 133/2013 [corpo] art. 75 (vigor 1900-01-01). Enters into force 60 days after publication. -/
def entradaEmVigor : Law.Date := dataPublicacao.addDays 60

/-- Source: DL 133/2013 [corpo] art. 73 n.º 1 (vigor 1900-01-01). Statutes contrary to the decree-law must be revised within 180
days of its entry into force; this is the last day. -/
def prazoAdaptacao : Law.Date := fimPrazo entradaEmVigor 180

/-- Source: DL 133/2013 [corpo] art. 73 n.º 2 (vigor 1900-01-01). After the deadline the decree-law prevails over statutes
that contradict it and were not adapted. -/
def decretoLeiPrevalece (hoje : Law.Date) (estatutoContraria adaptado : Bool) : Bool :=
  decide (prazoAdaptacao < hoje) && estatutoContraria && !adaptado

/-- Source: DL 133/2013 [corpo] art. 73 n.º 3 (vigor 1900-01-01). The composition rules (art. 31 n.º 2, art. 33 n.os 1 e 2)
apply from the first mandate beginning after the end of the adaptation period. -/
def composicaoAplicaSeAoMandato (inicioMandato : Law.Date) : Bool :=
  decide (prazoAdaptacao < inicioMandato)

end Law.Acts.DL_133_2013.P001
