import Law.Common

/-!
# Portaria 52/2020 (+ CO3SO Emprego regulation, annex), part 7

## Articles formalized
Anexo: 1 (job-count limits per type of intervention, n.º 4-5), 2 (net job creation b), new firm h)), 6 (eligible
jobs and recipients, open-ended contract after application, e) only in + CO3SO Emprego Interior), 8 (beneficiary
eligibility criteria, PME certification for art. 7 a)-b) beneficiaries, conditioned access), 10 (36-month maximum
duration), 12 (non-repayable grant: full direct costs + 40 % flat rate), 13 (monthly ceilings by modality and rank of
the job, +0,5 IAS uplift), 15 (45 working-day decision deadline, one suspension, 10 working-day reply period),
18 (beneficiary obligations d)-f): 36-month maintenance, quarterly reporting, employment level), 21 (failure:
substitution within 20 working days, reduction, full revocation, contracts under one month).
Triaged: none.

## Modelling choices and readings
* Money in cents; IAS is a parameter `ias`. The art. 13 ceilings are multiples of 0,5 IAS, so they are kept exact as
  a number of half-IAS (`capMeiosIAS`) and compared in half-cents (`2 * base ≤ ias * meios`).
* Art. 13: the rank of a job (1st, 2nd, ...) is an input; rank 0 is treated as the first tier. The 0,5 IAS uplift of
  n.º 4 is read as a single uplift even when several grounds (art. 2 h), art. 2 o), art. 6 n.º 1 d)) coincide, and it
  only applies to the Interior and Urbano modalities (n.os 1 and 2), as the text says.
* Art. 13 caps the base monthly pay; the employer contributions on the eligible pay are an input (`contrib`), since
  the contribution rate is not in this regulation. Art. 12 b) adds 40 % of those direct costs.
* Art. 10 and art. 13 combined: the operation runs at most 36 months from the first job, so a job created k months
  later can be supported for at most 36 - k months (`meses_posto_tardio`). An aviso may only shorten the duration.
* Art. 2 b): the 12-month average is kept exact by working in twelfths (`criacaoLiquida12 = 12·fim − soma12`).
* Art. 2 h): "há menos de cinco anos" = the submission date is strictly before the fifth anniversary of the start.
* Art. 6 n.º 2 (open-ended contract concluded after the application) is applied to hires under b)-f); a) (own job)
  is tested on its own conditions. The twelve groups of n.º 1 d) are an enumeration; membership is an input.
* Art. 15: working days are counted as plain numbers (no holiday calendar). The suspension of n.º 5 is read as lasting
  until the candidate replies or the 10 working days of n.º 6 run out, whichever is first; `Option` makes "só pode
  ocorrer por uma vez" structural.
* Art. 21 n.º 4 a) is limited by its own words to dismissals "efetuados durante o período de duração do apoio"; outside
  that period this article attaches no consequence to them (`consequencia` returns no effect). The extension of the
  20 working-day substitution period by the AG is a `Bool` input.
* Judgement inputs: "devidamente justificados" (1 n.º 5), "determinantes" (15 n.º 6), art. 8 a)-f), h), j) are `Bool`s.
* Notes (not findings): art. 18 g) speaks of "contrato de associação", which nothing else in this batch defines;
  art. 6 n.º 3 limits e) (residents outside the Interior, "mobilidade geográfica") to Interior, which is coherent.
  With the uplift, an Interior job has exactly the Social Entrepreneurship ceiling at every tier
  (`interior_majorado_eq_social`).

## Findings
* Art. 18 f) (depends on the reading): the employment level is kept when the firm has «um número de
  trabalhadores em número igual ou superior ao que resulta da aplicação do critério disposto na
  alínea b) do artigo 2.º». The art. 2 b) criterion yields a *difference* (net job creation), not a
  headcount: «calculado pela diferença entre o número total de trabalhadores» at completion and the
  prior average.
  - If what results is that difference (`nivelMantidoLiteral`), the firm need only keep as many
    workers as the net jobs created, so the pre-existing workforce may be cut
    (`nivel_literal_mais_fraco`, `nivel_literal_permite_reducao`).
  - If it is the headcount that gives that net creation (baseline average + net creation = headcount
    at completion; `nivelMantidoProposito`), as d) suggests («o nível de emprego alcançado por via
    do apoio»), the defect disappears.

## Left out
Descriptive definitions of art. 2 (a, c-g, i-o other than as inputs); the selection criteria of the avisos (15 n.º 2);
the procedure of DL 159/2014 arts. 17, 20, 24, 26 (referred to, not restated); art. 18 a)-c), g) (qualitative).
-/

namespace Law.Acts.Portaria_52_2020.P007

open Law

/-! ## Art. 1: modalities and types of intervention -/

inductive Modalidade | interior | urbano | social
  deriving DecidableEq, Repr

inductive Intervencao | gal | cimAm | ag
  deriving DecidableEq, Repr

/-- Source: Portaria 52/2020 [anexo] art. 1 n.º 4 (vigor 1900-01-01). Default job-count limit at application:
up to 2 jobs in GAL interventions, more than 2 in CIM/AM interventions, no limit set for AG interventions. -/
def limitePostosBase : Intervencao → Nat → Bool
  | .gal, n => n ≤ 2
  | .cimAm, n => n > 2
  | .ag, _ => true

/-- Source: Portaria 52/2020 [anexo] art. 1 n.º 5 (vigor 1900-01-01). In duly justified cases the aviso may set a
different limit (only for the GAL and CIM/AM limits of n.º 4). -/
def limitePostosOK (i : Intervencao) (n : Nat) (justificado : Bool) (limiteAviso : Option (Nat → Bool)) : Bool :=
  match i, justificado, limiteAviso with
  | .ag, _, _ => true
  | _, true, some f => f n
  | _, _, _ => limitePostosBase i n

/-- Without an aviso derogation the GAL and CIM/AM ranges partition the job counts. -/
theorem gal_cim_particao (n : Nat) :
    (limitePostosBase .gal n = true) ≠ (limitePostosBase .cimAm n = true) := by
  simp [limitePostosBase]; omega

/-! ## Art. 2: definitions with a decidable test -/

/-- Source: Portaria 52/2020 [anexo] art. 2 b) (vigor 2020-05-27). Net job creation, in twelfths of a worker:
headcount in the completion month minus the average of the 12 months before submission (`soma12` = their sum). -/
def criacaoLiquida12 (fim soma12 : Nat) : Int := 12 * (fim : Int) - soma12

/-- Source: Portaria 52/2020 [anexo] art. 2 h) (vigor 2020-05-27). New firm: activity started less than five years
before the submission date. -/
def novaEmpresa (inicio submissao : Date) : Bool :=
  decide (inicio ≤ submissao) && decide (submissao < ⟨inicio.y + 5, inicio.m, inicio.d⟩)

example : novaEmpresa ⟨2020, 3, 1⟩ ⟨2025, 2, 28⟩ = true := by decide
example : novaEmpresa ⟨2020, 3, 1⟩ ⟨2025, 3, 1⟩ = false := by decide

/-! ## Art. 6: eligible jobs -/

/-- The twelve groups of art. 6 n.º 1 d) i)-xii). -/
inductive GrupoD
  | prestacaoDesemprego | rsi | deficiencia | monoparental | conjugeDesempregado | violenciaDomestica | refugiado
  | exRecluso | toxicodependente | exMilitar | semAbrigo | trafico
  deriving DecidableEq, Repr

structure Destinatario where
  proprioEmprego : Bool
  tempoInteiroRemunerado : Bool
  admitidoNaturezaJuridica : Bool
  inscritoIEFP : Bool
  mesesInscricao : Nat
  idade : Nat
  grupos : List GrupoD
  nivelQNQ : Nat
  inativoOuDesempregado : Bool
  residenteForaInterior : Bool
  semRegistosSS6Meses : Bool
  contratoSemTermo : Bool
  celebradoAposCandidatura : Bool

/-- Source: Portaria 52/2020 [anexo] art. 6 n.º 1 a) (vigor 2023-07-04). Own job, full-time and paid, where the
beneficiary's legal form allows it. -/
def alineaA (d : Destinatario) : Bool :=
  d.proprioEmprego && d.tempoInteiroRemunerado && d.admitidoNaturezaJuridica

/-- Source: Portaria 52/2020 [anexo] art. 6 n.º 1 b) c) d) (vigor 2023-07-04). Registered unemployed: 6 months,
or 2 months if aged ≤ 29 or ≥ 45, or any time if in one of the groups of d). -/
def alineasBCD (d : Destinatario) : Bool :=
  d.inscritoIEFP &&
    (decide (d.mesesInscricao ≥ 6)
      || (decide (d.mesesInscricao ≥ 2) && (decide (d.idade ≤ 29) || decide (d.idade ≥ 45)))
      || !d.grupos.isEmpty)

/-- Source: Portaria 52/2020 [anexo] art. 6 n.º 1 e) (vigor 2023-07-04). QNQ level 5-8, inactive or unemployed,
resident outside the Territórios do Interior. -/
def alineaE (d : Destinatario) : Bool :=
  decide (5 ≤ d.nivelQNQ) && decide (d.nivelQNQ ≤ 8) && d.inativoOuDesempregado && d.residenteForaInterior

/-- Source: Portaria 52/2020 [anexo] art. 6 n.º 1 f) n.º 2 n.º 3 (vigor 2023-07-04). Job eligibility: a), or one of
b)-f) with an open-ended contract concluded after the application; e) only in + CO3SO Emprego Interior. -/
def postoElegivel (m : Modalidade) (d : Destinatario) : Bool :=
  alineaA d ||
    ((alineasBCD d || (alineaE d && m == .interior) || d.semRegistosSS6Meses)
      && d.contratoSemTermo && d.celebradoAposCandidatura)

/-- Minimum registration time for a registered unemployed person under b)-d). -/
def minMesesInscricao (d : Destinatario) : Nat :=
  if !d.grupos.isEmpty then 0 else if d.idade ≤ 29 ∨ d.idade ≥ 45 then 2 else 6

theorem alineasBCD_iff_min (d : Destinatario) (h : d.inscritoIEFP = true) :
    alineasBCD d = true ↔ d.mesesInscricao ≥ minMesesInscricao d := by
  unfold alineasBCD minMesesInscricao
  cases hg : d.grupos.isEmpty <;> simp [h] <;> split <;> omega

/-- Route e) never opens a job outside the Interior modality. -/
theorem alineaE_so_interior (m : Modalidade) (d : Destinatario) (hm : m ≠ .interior)
    (hA : alineaA d = false) (hB : alineasBCD d = false) (hF : d.semRegistosSS6Meses = false) :
    postoElegivel m d = false := by
  cases m <;> simp_all [postoElegivel]

/-! ## Arts. 7-8: beneficiary eligibility -/

/-- Source: Portaria 52/2020 [anexo] art. 7 (vigor 1900-01-01). Beneficiaries: PME firms (art. 2 e) and i)) for
Interior and Urbano; social-economy entities of art. 4 of Lei 30/2013 for Social Entrepreneurship. -/
def beneficiarioTipo (m : Modalidade) (empresaPME entidadeEconomiaSocial : Bool) : Bool :=
  match m with
  | .interior | .urbano => empresaPME
  | .social => entidadeEconomiaSocial

structure Candidato where
  constituido : Bool                 -- a)
  regularizadoFiscoSSAteTermo : Bool -- b)
  podeDesenvolverAtividade : Bool    -- c)
  meiosAteAprovacao : Bool           -- d)
  reposicoesFEEIRegularizadas : Bool -- e)
  semCandidaturaDuplicada : Bool     -- f) (desistência counts as none)
  /-- g) highest share (milli-percent) held, alone or with spouse / 1st-degree relatives / partner, in a firm that
  failed to comply with an order to repay EU-funded support (0 if none). -/
  participacaoEmIncumpridora : Rate
  semSalariosAtraso : Bool           -- h)
  certificacaoPMEIAPMEI : Bool       -- i) by the funding decision
  semOperacaoAbertaMesmaModalidade : Bool -- j)
  acessoCondicionadoArt14 : Bool     -- n.º 2
  condicoesArt14Cumpridas : Bool     -- n.º 2

/-- Source: Portaria 52/2020 [anexo] art. 8 n.º 1 n.º 2 (vigor 1900-01-01). Beneficiary eligibility: a)-j); the
IAPMEI PME certificate of i) only for art. 7 a)-b) beneficiaries; the 50 % share test of g) is strict ("superior a");
beneficiaries barred or conditioned under art. 14 DL 159/2014 only on the conditions there. -/
def beneficiarioElegivel (m : Modalidade) (c : Candidato) : Bool :=
  c.constituido && c.regularizadoFiscoSSAteTermo && c.podeDesenvolverAtividade && c.meiosAteAprovacao
    && c.reposicoesFEEIRegularizadas && c.semCandidaturaDuplicada
    && decide (c.participacaoEmIncumpridora ≤ 50000)
    && c.semSalariosAtraso
    && (m == .social || c.certificacaoPMEIAPMEI)
    && c.semOperacaoAbertaMesmaModalidade
    && (!c.acessoCondicionadoArt14 || c.condicoesArt14Cumpridas)

/-! ## Arts. 10, 12, 13: duration and amount of support -/

/-- Source: Portaria 52/2020 [anexo] art. 10 (vigor 1900-01-01). Maximum duration of an operation, in months from the
creation of the first job: 36, or less if the aviso so sets. -/
def duracaoMax (aviso : Option Nat) : Nat :=
  match aviso with
  | some k => min k 36
  | none => 36

/-- Source: Portaria 52/2020 [anexo] art. 13 n.º 1 n.º 2 n.º 3 (vigor 2020-05-27). Months of a job that can be
supported: at most 36 per job, within the operation's duration (art. 10), for a job created `offset` months after the
first one and lasting `mesesContrato`. -/
def mesesApoio (aviso : Option Nat) (offset mesesContrato : Nat) : Nat :=
  min mesesContrato (min 36 (duracaoMax aviso - offset))

theorem meses_posto_tardio (aviso : Option Nat) (offset m : Nat) : mesesApoio aviso offset m ≤ 36 - offset := by
  unfold mesesApoio duracaoMax; split <;> omega

/-- Source: Portaria 52/2020 [anexo] art. 13 n.º 1 n.º 2 n.º 3 n.º 4 (vigor 2020-05-27). Monthly base-pay ceiling in
half-IAS by modality and rank of the job (1-3, 4-6, 7+): Interior 2,5 / 2 / 1,5; Urbano 2 / 1,5 / 1; Social 3 / 2,5 / 2
IAS; +0,5 IAS for Interior and Urbano when art. 2 h) or o) or art. 6 n.º 1 d) applies. -/
def capMeiosIAS (m : Modalidade) (rank : Nat) (majorado : Bool) : Nat :=
  let tier : Nat := if rank ≤ 3 then 0 else if rank ≤ 6 then 1 else 2
  let base : Nat := match m with
    | .interior => 5 - tier
    | .urbano => 4 - tier
    | .social => 6 - tier
  base + (if majorado && m != .social then 1 else 0)

/-- Source: Portaria 52/2020 [anexo] art. 13 n.º 1 (vigor 2020-05-27). Eligible base pay in half-cents: the actual base
pay capped at the ceiling. -/
def baseElegivel2 (m : Modalidade) (rank : Nat) (majorado : Bool) (ias base : Cents) : Int :=
  min (2 * base) (ias * (capMeiosIAS m rank majorado : Int))

/-- Source: Portaria 52/2020 [anexo] art. 12 b) (vigor 1900-01-01). Flat rate on direct costs for other costs. -/
def taxaFixa : Rate := 40000

/-- Source: Portaria 52/2020 [anexo] art. 12 a) b) (vigor 1900-01-01). Monthly grant for a job, in units of 10⁻⁵
half-cent: full direct costs (eligible base pay + employer contributions `contrib`, in cents) plus 40 % of them. -/
def apoioMensalScaled (m : Modalidade) (rank : Nat) (majorado : Bool) (ias base contrib : Cents) : Int :=
  let direto2 := baseElegivel2 m rank majorado ias base + 2 * contrib
  direto2 * (100000 + taxaFixa)

/-- The ceiling never rises with the rank of the job. -/
theorem cap_antitono (m : Modalidade) (maj : Bool) (r s : Nat) (h : r ≤ s) :
    capMeiosIAS m s maj ≤ capMeiosIAS m r maj := by
  cases m <;> cases maj <;> simp [capMeiosIAS] <;> split <;> split <;> (try split) <;> (try split) <;> omega

/-- Social Entrepreneurship exceeds Urbano by exactly 1 IAS at every tier (without uplift). -/
theorem social_menos_urbano (r : Nat) : capMeiosIAS .social r false = capMeiosIAS .urbano r false + 2 := by
  simp [capMeiosIAS]; split <;> (try split) <;> omega

/-- With the 0,5 IAS uplift, an Interior job has exactly the Social Entrepreneurship ceiling, which has no uplift. -/
theorem interior_majorado_eq_social (r : Nat) (maj : Bool) :
    capMeiosIAS .interior r true = capMeiosIAS .social r maj := by
  cases maj <;> simp [capMeiosIAS] <;> split <;> (try split) <;> omega

/-- The ceiling ranges from 1 IAS (Urbano, 7th job on) to 3 IAS. -/
theorem cap_limites (m : Modalidade) (r : Nat) (maj : Bool) :
    2 ≤ capMeiosIAS m r maj ∧ capMeiosIAS m r maj ≤ 6 := by
  cases m <;> cases maj <;> simp [capMeiosIAS] <;> split <;> (try split) <;> omega

/-! ## Art. 15: decision deadline -/

/-- Source: Portaria 52/2020 [anexo] art. 15 n.º 5 n.º 6 (vigor 1900-01-01). Suspension (working days) caused by the
single request for clarification: until the reply, at most the 10 working days given to the candidate. -/
def suspensao (pedido : Option Nat) : Nat :=
  match pedido with
  | some diasResposta => min diasResposta 10
  | none => 0

/-- Source: Portaria 52/2020 [anexo] art. 15 n.º 4 n.º 5 (vigor 1900-01-01). Decision deadline, in working days from
the closing of the aviso: 45, plus the suspension. -/
def prazoDecisao (pedido : Option Nat) : Nat := 45 + suspensao pedido

/-- Source: Portaria 52/2020 [anexo] art. 15 n.º 6 (vigor 1900-01-01). No reply within 10 working days: analysis goes
on with the elements available; refusal possible only if the missing elements are decisive for an unfavourable
decision. -/
def podeIndeferirPorFalta (diasResposta : Option Nat) (elementosDeterminantes : Bool) : Bool :=
  match diasResposta with
  | some d => decide (d > 10) && elementosDeterminantes
  | none => elementosDeterminantes   -- never replied

theorem prazoDecisao_max (p : Option Nat) : 45 ≤ prazoDecisao p ∧ prazoDecisao p ≤ 55 := by
  unfold prazoDecisao suspensao; split <;> omega

/-! ## Art. 18: maintenance of jobs and employment level -/

/-- Source: Portaria 52/2020 [anexo] art. 18 d) (vigor 1900-01-01). Jobs and employment level kept for at least 36
months from the start of the contract. -/
def manutencaoPrazoOK (mesesMantidos : Nat) : Bool := decide (mesesMantidos ≥ 36)

/-- Source: Portaria 52/2020 [anexo] art. 18 e) (vigor 1900-01-01). Physical and financial data with every payment
claim, at least quarterly: gap between submissions at most 3 months. -/
def periodicidadeOK (intervaloMeses : Nat) : Bool := decide (intervaloMeses ≤ 3)

/-- Source: Portaria 52/2020 [anexo] art. 18 f) (vigor 1900-01-01). Literal reading: headcount at least the result
of the art. 2 b) criterion, i.e. the net job creation (compared in twelfths). -/
def nivelMantidoLiteral (trabalhadores fim soma12 : Nat) : Bool :=
  decide (12 * (trabalhadores : Int) ≥ criacaoLiquida12 fim soma12)

/-- Source: Portaria 52/2020 [anexo] art. 18 f) (vigor 1900-01-01). Purposive reading: baseline average plus net
creation, i.e. the headcount reached in the completion month. -/
def nivelMantidoProposito (trabalhadores fim : Nat) : Bool := decide (trabalhadores ≥ fim)

/-- The purposive test implies the literal one. -/
theorem nivel_literal_mais_fraco (t fim s : Nat) :
    nivelMantidoProposito t fim = true → nivelMantidoLiteral t fim s = true := by
  simp [nivelMantidoProposito, nivelMantidoLiteral, criacaoLiquida12]; omega

/-- Finding (depends on the reading): under the literal reading a firm averaging 10 workers that
reaches 12 may fall to 2 workers and still "maintain the employment level". Under
`nivelMantidoProposito` it may not, and the defect disappears. -/
theorem nivel_literal_permite_reducao :
    nivelMantidoLiteral 2 12 120 = true ∧ nivelMantidoProposito 2 12 = false := by decide

/-- In general the readings differ whenever there was a pre-existing workforce. -/
theorem nivel_leituras_diferem (fim s : Nat) (hs : 12 ≤ s) (hf : 0 < fim) :
    nivelMantidoLiteral (fim - 1) fim s = true ∧ nivelMantidoProposito (fim - 1) fim = false := by
  simp [nivelMantidoProposito, nivelMantidoLiteral, criacaoLiquida12]; omega

/-! ## Art. 21: failure and restitution -/

inductive Motivo
  | denunciaTrabalhador          -- n.º 3 a)
  | acordo                       -- n.º 3 b)
  | despedimentoImputavelLicito  -- n.º 3 c)
  | incumprimentoNivelEmprego    -- n.º 3 d)
  | incumprimentoSuperveniente   -- n.º 3 e)
  | despedimentoColetivoExtincaoInadaptacao  -- n.º 4 a)
  | despedimentoImputavelIlicito             -- n.º 4 a)
  | periodoExperimentalEmpregador            -- n.º 4 a)
  | resolucaoLicitaTrabalhador               -- n.º 4 b)
  deriving DecidableEq, Repr

structure Consequencia where
  revogacaoIntegral : Bool   -- full revocation, all support repaid
  reducaoPosto : Bool        -- support for the job reduced from the event onwards
  nadaDevidoContrato : Bool  -- n.º 5: no support at all for the contract
  deriving DecidableEq, Repr

/-- Source: Portaria 52/2020 [anexo] art. 21 n.º 2 (vigor 2023-07-04). Substitution in time: within 20 working days
of the ground, or later if the AG authorised an extension, with the new job meeting art. 6. -/
def substituicaoValida (diasUteis : Nat) (prorrogado cumpreArt6 : Bool) : Bool :=
  (decide (diasUteis ≤ 20) || prorrogado) && cumpreArt6

/-- Source: Portaria 52/2020 [anexo] art. 21 n.º 1 n.º 2 n.º 3 n.º 4 n.º 5 (vigor 2023-07-04). Consequence of a
ground: n.º 4 cases (a) only if during the support period) revoke in full; n.º 3 a)-c) are excused by a valid
substitution, otherwise (and always for d)-e)) the job's support is reduced; a contract ending before one full month
earns nothing. -/
def consequencia (mot : Motivo) (duranteApoio substituido : Bool) (mesesCompletos : Nat) : Consequencia :=
  let nada := decide (mesesCompletos < 1)
  match mot with
  | .denunciaTrabalhador | .acordo | .despedimentoImputavelLicito =>
      ⟨false, !substituido, nada⟩
  | .incumprimentoNivelEmprego | .incumprimentoSuperveniente => ⟨false, true, nada⟩
  | .despedimentoColetivoExtincaoInadaptacao | .despedimentoImputavelIlicito | .periodoExperimentalEmpregador =>
      ⟨duranteApoio, false, nada⟩
  | .resolucaoLicitaTrabalhador => ⟨true, false, nada⟩

/-- Substitution never avoids full revocation in the cases of n.º 4. -/
theorem substituicao_nao_salva_n4 (mot : Motivo) (sub : Bool) (k : Nat)
    (h : mot = .resolucaoLicitaTrabalhador ∨ mot = .despedimentoImputavelIlicito ∨
      mot = .despedimentoColetivoExtincaoInadaptacao ∨ mot = .periodoExperimentalEmpregador) :
    (consequencia mot true sub k).revogacaoIntegral = true := by
  rcases h with h | h | h | h <;> subst h <;> rfl

/-- Cliff on the worker's own exit: a denunciation costs only the job's future support, a lawful resolution by the
worker revokes the whole grant. -/
theorem cliff_denuncia_resolucao (dur : Bool) (k : Nat) :
    (consequencia .denunciaTrabalhador dur false k).revogacaoIntegral = false ∧
    (consequencia .resolucaoLicitaTrabalhador dur false k).revogacaoIntegral = true := by
  constructor <;> rfl

end Law.Acts.Portaria_52_2020.P007
