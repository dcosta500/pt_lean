import Law.Common

/-!
# Decreto Regulamentar n.º 84/2007 (regulation of the Foreigners Act, Lei 23/2007), arts. 63 to 92-D — batch 003

## Formalized
63 (renewal of a temporary permit: documents by purpose, social-security gap, same validity on document renewal,
six-month grace, 90 to 30 day window), 64 (permanent residence: documents, five-year title), 65 (renewal of the permanent
title), 65-A (investment: low-density reduction, forms, timing, commercial register certificate, tax numbers), 65-B (five
years counted from the grant), 65-C (minimum stays), 65-D (proof of the investment), 67 (family reunification file),
68 (communication of approval, 8 and 90 days, lapse), 72 (complaints, 30 days for a free new title), 74 (long-term
resident file, five-year title), 80 (return after voluntary-return support, 3 years, 30 days), 82 (execution of removal,
registrations, 60 days notice), 86 and 87 (reimbursement between Member States: 4 years, 1 year, 3 months, grounds of
refusal), 88 (eligible expenses), 91 (transitional rules), 92-D (communications on foreign students).

## Modelling choices
* A file is a function `Elem → Bool`: "the information is in the file". A requirement is a list of alternatives
  (`ou`); a file is complete when every requirement has an alternative that is in it. Under article 42-A the applicant is
  excused from handing in what AIMA can consult (see batch 002), so a missing element is missing information, whoever
  provides it. "Quando aplicável" is an input `Bool` (`propinasAplicavel`, `estagioAplicavel`, `destacamentoAplicavel`,
  `portuguesAplicavel`, ...).
* Dates are `Law.Date`. A period "de N dias" counts from the stated trigger, both ends inclusive (`dentroDoPrazo`);
  periods in months or years use `addMonths` (day clamped to the month length). Working-day rules of the administrative
  procedure code are not modelled.
* Amounts of the Act (the legal minimum investment in each subalínea of Lei 23/2007 article 3 d)) are parameters.
* Where a period has no stated start (68 n.º 2, 80 n.º 5, 87 n.ºs 3 and 5) the natural trigger is used and stated in the
  docstring.

## Readings
* 63 n.º 2 c) says that the request "deve ser ainda acompanhado" of proof of an employment link or independent activity,
  with no restriction to professional permits. Reading `todos` applies it literally to every renewal (students,
  researchers, family); reading `soProfissional` takes it to be the same requirement as n.º 5
  (`Leitura`).
  `n2c_leituras_coincidem` and `n2c_leituras_diferem` show where they differ.
* 65-A n.º 10: "os definidos na Portaria ..., com menos de 100 habitantes por km2 ou ... PIB per capita inferior a 75 %":
  a territory must be defined in the Portaria and meet one of the two thresholds.
* 65-A n.º 9: "inferiores em 20 %" is read as a minimum lowered to 80 %, rounded up.
* 68 n.º 2: the 90 days start with the notification of the holder.
* 80 n.º 5: the 30 days of the elimination of the non-admission measure start when AIMA receives the bank document (n.º 4).
* 91 n.º 14: offers "não preenchidas no prazo de 30 dias" are those still open after 30 days.

## Findings
* `n2c_leituras_diferem`, `n2c_leituras_coincidem`: depends on the reading. 63 n.º 2 c) asks for
  proof «da manutenção de vínculo laboral ou do exercício de atividade profissional independente»,
  without naming a purpose of the permit.
  - it applies to every renewal: a student would have to show an employment link;
  - it applies to the permits «para o exercício de uma atividade profissional» of n.º 5, whose
    requirement it repeats. The repetition is harmless. No defect.
* `temporal_nao_cumprido_no_pedido`: depends on the reading. 65-D n.º 15 asks for a declaration «sob
  compromisso de honra, atestando o cumprimento do requisito quantitativo e temporal mínimos»,
  handed in with the request (n.º 16), while 65-B counts the five years «a partir da data da
  concessão da autorização de residência».
  - the declaration states a fact: at the time of the request the minimum time cannot have been met;
  - the declaration is a commitment to keep the investment for that time. No defect.

## Observations (not counted as findings)
* `quatro_anos_exatos`: 86 covers executions less than four years after the decision and 87 n.º 4 a)
  allows refusal when it took place more than four years after it; at exactly four years neither
  applies. Not a gap: 86 is about the requests that AIMA sends and 87 about those it receives, and
  each answers that case. At exactly four years AIMA does not ask for reimbursement, and a request
  it receives is not refused under a).
* 63 n.º 16: the window of 90 to 30 days does not cover a request made later, while n.º 14 keeps the
  right alive six months after expiry. Not a gap: Lei 23/2007 article 201 answers the late request,
  which is an offence «punível com uma coima de (euro) 75 a (euro) 300», not a ground to refuse it.

## Left out
65-H (triaged: organisational). 65-D n.º 17 (competence of the conselho diretivo), n.º 18 (optional opinion), 63 n.º 13
beyond the proof it requires, 67 n.º 4 (complementary proof "em caso de dúvida"), 74 n.º 3 (consultation of databases),
80 n.ºs 1 and 6 (information duties), 82 n.º 4 (revoked) and the content of the referred articles of Lei 23/2007, 87 n.º 2,
88 n.º 3 (consultation), 91 n.º 13 (calendar fixed by despacho) and the substance of the old Decreto-Lei 244/98 titles.
-/

namespace Law.Acts.DR_84_2007.P003

open Law

/-! ## Common helpers -/

/-- `t` plus `k` calendar months, the day clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `x` falls within `dias` days after `inicio`, both ends included. -/
def dentroDoPrazo (inicio x : Date) (dias : Nat) : Bool :=
  decide (inicio.toDays ≤ x.toDays ∧ x.toDays ≤ inicio.toDays + dias)

/-- Elements of information that the files of these articles are made of. -/
inductive Elem
  | identificacao | subsistencia | alojamento | antecedentesPT | antecedentesEstrangeiros
  | contributivaFiscal | contributivaSS | portuguesBasico | protecaoDoenca
  | vinculoLaboral | atividadeIndependente | prestacaoServicos | atividadeCultural
  | matricula | propinas | estagio | incubacao | bolsaInvestigacao | atividadeInvestigacao
  | recursosEstaveis | destacamento
  | lacosFamiliares | identificacaoFamiliares | subsistenciaFamilia | incapacidadeFilhoMaior | adocao
  | certidaoNascimentoDependenciaMatricula | dependenciaAscendente | tutelaIrmaoMenor
  | autorizacaoProgenitor | uniaoFacto | decisaoCPCJ
  deriving DecidableEq, Repr

/-- A file: which elements of information it contains. -/
abbrev Dossier := Elem → Bool

/-- A requirement is a list of alternatives (ou); a file is complete if each requirement has one in the file. -/
def completo (f : Dossier) (reqs : List (List Elem)) : Bool := reqs.all fun r => r.any f

/-! ## Article 63 -/

/-- Why the permit being renewed was issued (63 n.ºs 5 to 11, 15), with the "quando aplicável" conditions. -/
structure Finalidade63 where
  profissional : Bool
  docenciaAltaQualificacaoCultural : Bool
  estudos : Bool
  propinasAplicavel : Bool
  estagioAplicavel : Bool
  empreendedor : Bool
  investigacao : Bool
  /-- permit under Lei 23/2007 art. 122 n.º 1 p) or 61 n.º 18 (n.º 15) -/
  art122p : Bool
  deriving Repr

/-- Scope of 63 n.º 2 c). -/
inductive Leitura | todos | soProfissional
  deriving DecidableEq, Repr

/-- 63 n.º 4: insufficient information in the social-security system for a cause not attributable to the worker,
with proof of a complaint to the competent authorities. -/
def lacunaSSNaoImputavel (insuficienciaSS naoImputavel queixaApresentada : Bool) : Bool :=
  insuficienciaSS && naoImputavel && queixaApresentada

/-- Source: DR 84/2007 [corpo] art. 63 n.ºs 1, 2, 3, 5, 6, 7, 10, 11 and 15 (vigor 2024-01-18). The requirements of a
renewal request for a temporary residence permit: n.º 1 a) to d); n.º 2 c) (see `Leitura`); n.º 3 (tax and social
security); n.º 5 (employment link or independent activity, professional permits); n.º 6 (teaching, highly qualified or
cultural); n.º 7 (students, with tuition and traineeship when applicable); n.º 10 (incubation); n.º 11 (research
grant, contract or activity); n.º 15 (labour link or services). Under n.º 4 the social-security half of n.º 3 is
not required when `lacuna` holds. -/
def exigencias63 (l : Leitura) (p : Finalidade63) (lacuna : Bool) : List (List Elem) :=
  [[.identificacao], [.subsistencia], [.alojamento], [.antecedentesPT]]
  ++ (if l = .todos then [[.vinculoLaboral, .atividadeIndependente]] else [])
  ++ [[.contributivaFiscal]] ++ (if lacuna then [] else [[.contributivaSS]])
  ++ (if p.profissional then [[.vinculoLaboral, .atividadeIndependente]] else [])
  ++ (if p.docenciaAltaQualificacaoCultural then [[.vinculoLaboral, .prestacaoServicos, .atividadeCultural]] else [])
  ++ (if p.estudos then
        [[.matricula]] ++ (if p.propinasAplicavel then [[.propinas]] else []) ++ [[.protecaoDoenca]]
          ++ (if p.estagioAplicavel then [[.estagio]] else [])
      else [])
  ++ (if p.empreendedor then [[.incubacao]] else [])
  ++ (if p.investigacao then [[.bolsaInvestigacao, .vinculoLaboral, .atividadeInvestigacao]] else [])
  ++ (if p.art122p then [[.vinculoLaboral, .prestacaoServicos]] else [])

/-- Source: DR 84/2007 [corpo] art. 63 n.ºs 1 to 7, 10, 11 and 15 (vigor 2024-01-18). The file for a renewal is complete. -/
def pedidoRenovacaoCompleto63 (l : Leitura) (p : Finalidade63) (lacuna : Bool) (f : Dossier) : Bool :=
  completo f (exigencias63 l p lacuna)

/-- The two readings of n.º 2 c) agree on professional permits. -/
theorem n2c_leituras_coincidem (p : Finalidade63) (lacuna : Bool) (f : Dossier) (h : p.profissional = true) :
    pedidoRenovacaoCompleto63 .todos p lacuna f = pedidoRenovacaoCompleto63 .soProfissional p lacuna f := by
  simp [pedidoRenovacaoCompleto63, completo, exigencias63, h, List.all_append]
  cases f .vinculoLaboral <;> cases f .atividadeIndependente <;> simp

/-- They differ for a student whose file has every study document but no employment link. -/
theorem n2c_leituras_diferem :
    let p : Finalidade63 := ⟨false, false, true, true, false, false, false, false⟩
    let f : Dossier := fun e => match e with
      | .vinculoLaboral | .atividadeIndependente => false
      | _ => true
    pedidoRenovacaoCompleto63 .todos p false f = false ∧
    pedidoRenovacaoCompleto63 .soProfissional p false f = true := by
  decide

/-- n.º 4 lifts only the social-security element; the tax element is still required. -/
theorem lacuna_nao_dispensa_fiscal (l : Leitura) (p : Finalidade63) :
    [Elem.contributivaFiscal] ∈ exigencias63 l p true := by
  simp [exigencias63]

/-- Reason for renewing a title. -/
inductive Motivo | alteracaoIdentificacao | furto | extravio | deterioracao | fimDeValidade
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 63 n.º 12 (vigor 2024-01-18). Renewal for a change of identification, theft, loss
or damage keeps the expiry date of the title; a renewal at expiry gets the normal new expiry. -/
def validadeAposRenovacao (m : Motivo) (fimAtual novoNormal : Date) : Date :=
  match m with
  | .fimDeValidade => novoNormal
  | _ => fimAtual

/-- Source: DR 84/2007 [corpo] art. 63 n.º 13 (vigor 2024-01-18). For a change of identification the foreigner must prove
the change; the other reasons need no such proof. -/
def renovacaoDocumentalAdmissivel (m : Motivo) (provaAlteracao : Bool) : Bool :=
  match m with
  | .alteracaoIdentificacao => provaAlteracao
  | _ => true

/-- Source: DR 84/2007 [corpo] art. 63 n.º 14 (vigor 2024-01-18). The right of residence does not lapse (for lack of
renewal) before six months have elapsed since the end of validity of the title. -/
def direitoNaoCaduca (fimValidade hoje : Date) : Bool :=
  decide (hoje < addMonths fimValidade 6)

/-- Source: DR 84/2007 [corpo] art. 63 n.º 16 (vigor 2024-01-18).
Source: DR 84/2007 [corpo] art. 65 n.º 5 (vigor 2024-01-18). The request may be made from 90 to 30 days before the title
lapses. -/
def janelaRenovacao (caducidade pedido : Date) : Bool :=
  decide (pedido.toDays + 30 ≤ caducidade.toDays ∧ caducidade.toDays ≤ pedido.toDays + 90)

/-! ## Article 64 -/

/-- 64 n.º 1 e) and 74 n.º 1 g): basic Portuguese, in the cases where it is required. -/
structure Condicoes74 where
  destacamentoAplicavel : Bool
  portuguesAplicavel : Bool

/-- Source: DR 84/2007 [corpo] art. 64 n.ºs 1 and 4 (vigor 2024-01-18). The request for permanent residence comes from a
holder of a temporary permit for at least five years (`meses` of holding), with identification, means of subsistence,
accommodation, criminal record in Portugal (obtained by AIMA), basic Portuguese, and tax and social-security
standing. -/
def pedidoPermanenteCompleto (meses : Nat) (f : Dossier) : Bool :=
  decide (60 ≤ meses) &&
  completo f [[.identificacao], [.subsistencia], [.alojamento], [.antecedentesPT], [.portuguesBasico],
    [.contributivaFiscal], [.contributivaSS]]

/-- Source: DR 84/2007 [corpo] art. 64 n.º 5 (vigor 2024-01-18). The permanent-residence title is valid five years and
is renewed for equal periods. -/
def fimValidadeTituloPermanente (emissaoOuRenovacao : Date) : Date := addMonths emissaoOuRenovacao 60

/-! ## Article 65 -/

/-- Facts of a request to renew the permanent title. -/
structure Pedido65 where
  requerimentoConsultaAntecedentes : Bool
  duvidaIdentidade : Bool
  ausenciaLongaPeriodos : Bool
  /-- AIMA considers the circumstances exceptional (a judgment) -/
  excecional : Bool
  apresentadoAposValidade : Bool
  provaPermanencia : Bool
  comprovativoMotivosAusencia : Bool

/-- Source: DR 84/2007 [corpo] art. 65 n.ºs 1 and 3 (vigor 2024-01-18). The request carries the application to consult the
criminal record in Portugal; if made after the title expired, also proof of stay in Portugal or of the reasons for
absence. -/
def pedido65Instruido (p : Pedido65) : Bool :=
  p.requerimentoConsultaAntecedentes &&
  (!p.apresentadoAposValidade || p.provaPermanencia || p.comprovativoMotivosAusencia)

/-- Source: DR 84/2007 [corpo] art. 65 n.º 2 (vigor 2024-01-18). In exceptional circumstances tied to doubts about
identity or long absences AIMA may require a valid travel document or a certified copy. -/
def podeExigirDocumentoViagem (p : Pedido65) : Bool :=
  p.excecional && (p.duvidaIdentidade || p.ausenciaLongaPeriodos)

/-! ## Article 65-A -/

/-- Subalíneas of Lei 23/2007 article 3 d) n.º 1 (investment). -/
inductive Subalinea | i | ii | iii | iv | v | vi | vii | viii
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 65-A n.º 9 (vigor 2024-01-18). Only ii), v) and vi) may be reduced. -/
def reduzivel : Subalinea → Bool
  | .ii | .v | .vi => true
  | _ => false

/-- Source: DR 84/2007 [corpo] art. 65-A n.ºs 9 and 10 (vigor 2024-01-18). A low-density territory: defined in the
Portaria 208/2017 and with fewer than 100 inhabitants per km2 or GDP per capita below 75 % of the national average. -/
def baixaDensidade (naPortaria : Bool) (habPorKm2 : Nat) (pibPerCapita mediaNacional : Cents) : Bool :=
  naPortaria && (decide (habPorKm2 < 100) || decide (100 * pibPerCapita < 75 * mediaNacional))

/-- Source: DR 84/2007 [corpo] art. 65-A n.º 9 (vigor 2024-01-18). The minimum investment (`legal`, an amount or a number
of jobs fixed by Lei 23/2007) may be 20 % lower for ii), v) and vi) carried out in a low-density territory; rounded
up. -/
def minimoAplicavel (baixaDens : Bool) (s : Subalinea) (legal : Nat) : Nat :=
  if baixaDens && reduzivel s then (legal * 80 + 99) / 100 else legal

theorem minimo_le_legal (b : Bool) (s : Subalinea) (legal : Nat) : minimoAplicavel b s legal ≤ legal := by
  unfold minimoAplicavel; split <;> omega

theorem minimo_sem_baixa_densidade (s : Subalinea) (legal : Nat) : minimoAplicavel false s legal = legal := by
  simp [minimoAplicavel]

/-- The reduction never reaches vii) or viii) (nor i), iii), iv)). -/
theorem minimo_nunca_reduzido (b : Bool) (s : Subalinea) (legal : Nat) (h : reduzivel s = false) :
    minimoAplicavel b s legal = legal := by
  simp [minimoAplicavel, h]

theorem minimo_monotono (b : Bool) (s : Subalinea) {a c : Nat} (h : a ≤ c) :
    minimoAplicavel b s a ≤ minimoAplicavel b s c := by
  unfold minimoAplicavel; split <;> omega

/-- Source: DR 84/2007 [corpo] art. 65-A n.º 1 (vigor 2024-01-18). The minimum quantitative requirement is met when at
least one of the situations of Lei 23/2007 article 3 n.º 1 d) is verified in Portugal. -/
def requisitoQuantitativoMinimo (situacoesVerificadas : List Bool) : Bool := situacoesVerificadas.any id

/-- Facts of an investment application under 65-A. -/
structure Candidatura65A where
  individual : Bool
  viaUnipessoal : Bool
  requerenteESocio : Bool
  realizacao : Date
  pedido : Date
  certidaoComercialAtualizada : Bool
  nifPessoaisOuEquivalentes : Bool

/-- Source: DR 84/2007 [corpo] art. 65-A n.ºs 7, 12, 13 and 14 (vigor 2024-01-18). The investment is made individually or
through a sociedade unipessoal por quotas of which the applicant is the member (n.º 7); it is carried out when the
request is filed (n.º 12); through such a company, an up-to-date commercial-register certificate showing the applicant
as member is presented (n.º 13); tax identification numbers of the country of origin, residence or tax residence
are presented (n.º 14). -/
def candidatura65AOk (c : Candidatura65A) : Bool :=
  (c.individual || (c.viaUnipessoal && c.requerenteESocio)) &&
  decide (c.realizacao ≤ c.pedido) &&
  (!c.viaUnipessoal || (c.certidaoComercialAtualizada && c.requerenteESocio)) &&
  c.nifPessoaisOuEquivalentes

/-! ## Articles 65-B and 65-C -/

/-- Source: DR 84/2007 [corpo] art. 65-B (vigor 1900-01-01). The five-year minimum period of investment activity runs
from the date of the grant of the residence permit: it is met if the activity was maintained to the date five years
after the grant. -/
def requisitoTemporalCumprido (concessao mantidaAte : Date) : Bool :=
  decide (addMonths concessao 60 ≤ mantidaAte)

/-- The temporal requirement cannot be met on or before the grant. If the declaration of 65-D
n.º 15 states a fact, it cannot be attested at the request; if it is a commitment, there is no
defect, as the header says. -/
theorem temporal_nao_cumprido_no_pedido (concessao pedido : Date) (hm : concessao.m ≤ 12) (hd : concessao.d ≤ 31)
    (h : pedido ≤ concessao) : requisitoTemporalCumprido concessao pedido = false := by
  have h' : pedido.key ≤ concessao.key := h
  simp only [requisitoTemporalCumprido, addMonths, decide_eq_false_iff_not]
  intro hle
  have hle' : (⟨(concessao.y * 12 + (concessao.m - 1) + 60) / 12, (concessao.y * 12 + (concessao.m - 1) + 60) % 12 + 1,
      min concessao.d (Date.daysInMonth ((concessao.y * 12 + (concessao.m - 1) + 60) / 12)
        ((concessao.y * 12 + (concessao.m - 1) + 60) % 12 + 1))⟩ : Date).key ≤ pedido.key := hle
  simp only [Date.key] at hle' h'
  omega

/-- Minimum days of presence in the `k`-th period (0 is the first year; k ≥ 1 are the following two-year periods). -/
def minDiasPeriodo : Nat → Nat
  | 0 => 7
  | _ + 1 => 14

/-- Number of periods completed after `meses` months from the grant. -/
def periodosCompletos (meses : Nat) : Nat := if meses < 12 then 0 else 1 + (meses - 12) / 24

/-- Source: DR 84/2007 [corpo] art. 65-C (vigor 1900-01-01). For renewal, requesters under Lei 23/2007 article 90-A must
have stayed (consecutively or not) 7 days in the first year and 14 days in each following period of two years;
`dias k` is the presence in period `k`, and only completed periods count. -/
def cumprePermanenciaMinima (mesesDesdeConcessao : Nat) (dias : Nat → Nat) : Bool :=
  (List.range (periodosCompletos mesesDesdeConcessao)).all fun k => decide (minDiasPeriodo k ≤ dias k)

/-- Over the five years of 65-B the required presence is 7 + 14 + 14 = 35 days. -/
theorem minimo_total_cinco_anos :
    ((List.range (periodosCompletos 60)).map minDiasPeriodo).sum = 35 := by decide

/-- Nothing is required in the first twelve months, and an incomplete two-year period is not required. -/
theorem sem_periodo_completo_nada_exigido (m : Nat) (h : m < 12) (dias : Nat → Nat) :
    cumprePermanenciaMinima m dias = true := by
  simp [cumprePermanenciaMinima, periodosCompletos, h]

/-! ## Article 65-D -/

/-- Documents of proof of the investment. -/
inductive Doc65D
  | contratosTrabalho | declInstituicaoCientifica | declEntidadeBeneficiaria | declGEPAC
  | certTitularidadeUP | declSociedadeGestora | constituicaoSociedade | participacaoDetida | contratoAquisicao
  | declBancaria | declNegativaAT | declNegativaSS | declNaoExistenciaRegisto | declCompromissoHonra
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 65-D n.º 9 b) (vigor 2024-01-18). Content of the management company's declaration:
viability of the capitalisation plan, maturity of at least 5 years, and at least 60 % of the investment in companies
seated in Portugal (`investidoPT` of `investido`). -/
def declSociedadeGestoraAdequada (viavel : Bool) (maturidadeAnos : Nat) (investidoPT investido : Cents) : Bool :=
  viavel && decide (5 ≤ maturidadeAnos) && decide (60 * investido ≤ 100 * investidoPT)

/-- Source: DR 84/2007 [corpo] art. 65-D n.ºs 2, 7, 8, 9 and 10 (vigor 2024-01-18). Proof of each subalíneas of Lei
23/2007 article 3 d): ii) employment contracts; v) declaration of the research institution; vi) declarations of the
beneficiary and of GEPAC; vii) certificate of units and declaration of the management company; viii) proof of the
incorporation of a company, or of the holding plus the acquisition contract. The other subalíneas have no rule here
(their paragraphs are revoked), so nothing is required by this article. -/
def provaSubalinea (f : Doc65D → Bool) : Subalinea → Bool
  | .ii => f .contratosTrabalho
  | .v => f .declInstituicaoCientifica
  | .vi => f .declEntidadeBeneficiaria && f .declGEPAC
  | .vii => f .certTitularidadeUP && f .declSociedadeGestora
  | .viii => f .constituicaoSociedade || (f .participacaoDetida && f .contratoAquisicao)
  | _ => true

/-- Source: DR 84/2007 [corpo] art. 65-D n.ºs 11, 14, 15 and 16 (vigor 2024-01-18). The file is complete: proof of the
subalínea; bank declaration of the effective transfer (n.º 11); a negative-debt declaration of AT and of social security
or, where impossible, a declaration of no registration (n.º 14); declaration under honour (n.º 15); all presented
with the request after electronic registration (n.º 16). -/
def prova65DCompleta (f : Doc65D → Bool) (s : Subalinea) (impossivelDeclNegativa registoEletronicoPrevio : Bool) : Bool :=
  provaSubalinea f s && f .declBancaria &&
  ((f .declNegativaAT && f .declNegativaSS) || (impossivelDeclNegativa && f .declNaoExistenciaRegisto)) &&
  f .declCompromissoHonra && registoEletronicoPrevio

/-! ## Article 67 -/

/-- Facts that select the elements of a family-reunification file. -/
structure Familia where
  familiarEstevePTMaisUmAnoEm5 : Bool
  filhoMaiorIncapaz : Bool
  adotado : Bool
  filhoMaiorACargo : Bool
  ascendente1Grau : Bool
  irmaoMenorTutela : Bool
  filhoMenorProgenitorOuConfianca : Bool
  uniaoFacto : Bool
  /-- minor of art. 99 b) or g) of Lei 23/2007 who entered legally (n.º 3) -/
  menorProtegidoEntradaLegal : Bool

/-- Source: DR 84/2007 [corpo] art. 67 n.º 1 (vigor 2024-01-18). Elements of every request: family ties, identification of
the relatives, accommodation, means of subsistence, Portuguese criminal record if the relative stayed in Portugal more
than a year in the last five, and foreign criminal records. -/
def exigencias67n1 (fam : Familia) : List (List Elem) :=
  [[.lacosFamiliares], [.identificacaoFamiliares], [.alojamento], [.subsistenciaFamilia]]
  ++ (if fam.familiarEstevePTMaisUmAnoEm5 then [[.antecedentesPT]] else [])
  ++ [[.antecedentesEstrangeiros]]

/-- Source: DR 84/2007 [corpo] art. 67 n.º 2 (vigor 2024-01-18). Elements added by the situation of the relative:
a) adult disabled child; b) adoption; c) adult dependent child; d) first-degree ascendant; e) minor sibling under
guardianship; f) child with a non-resident parent or confided; g) de facto union. -/
def exigencias67n2 (fam : Familia) : List (List Elem) :=
  (if fam.filhoMaiorIncapaz then [[.incapacidadeFilhoMaior]] else [])
  ++ (if fam.adotado then [[.adocao]] else [])
  ++ (if fam.filhoMaiorACargo then [[.certidaoNascimentoDependenciaMatricula]] else [])
  ++ (if fam.ascendente1Grau then [[.dependenciaAscendente]] else [])
  ++ (if fam.irmaoMenorTutela then [[.tutelaIrmaoMenor]] else [])
  ++ (if fam.filhoMenorProgenitorOuConfianca then [[.autorizacaoProgenitor]] else [])
  ++ (if fam.uniaoFacto then [[.uniaoFacto]] else [])

/-- Source: DR 84/2007 [corpo] art. 67 n.ºs 1, 2 and 3 (vigor 2024-01-18). The file is complete when n.º 1 is met and
either n.º 2 is met or (n.º 3) the relative is a protected minor who entered legally and the file has the decision of the
Comissão de Proteção de Crianças e Jovens in its place. -/
def pedido67Completo (fam : Familia) (f : Dossier) : Bool :=
  completo f (exigencias67n1 fam) &&
  (completo f (exigencias67n2 fam) || (fam.menorProtegidoEntradaLegal && f .decisaoCPCJ))

/-! ## Article 68 -/

/-- Source: DR 84/2007 [corpo] art. 68 n.º 1 (vigor 2013-03-19). A residence visa is to be given to the applicants unless
facts are found that, if known, would have barred recognition of the right to family reunification. -/
def vistoDeveSerFacultado (factosObstativos : Bool) : Bool := !factosObstativos

/-- Source: DR 84/2007 [corpo] art. 68 n.º 2 (vigor 2013-03-19). The holder is notified within 8 days of the despacho. -/
def notificacaoAtempada68 (despacho notificacao : Date) : Bool := dentroDoPrazo despacho notificacao 8

/-- Source: DR 84/2007 [corpo] art. 68 n.ºs 2 and 3 (vigor 2013-03-19). The decision lapses unless the relatives, within 90
days of the notification, apply for the visa at the competent mission or consular post (`pedido = some data`). -/
def decisaoCaduca68 (notificacao : Date) (pedido : Option Date) (noPostoCompetente : Bool) : Bool :=
  match pedido with
  | none => true
  | some d => !(dentroDoPrazo notificacao d 90 && noPostoCompetente)

/-! ## Article 72 -/

/-- Source: DR 84/2007 [corpo] art. 72 n.ºs 1 and 2 (vigor 1900-01-01). A complaint upheld for error of the issuing
services leads to a new title, free of charge if the complaint was lodged within 30 days of delivery of the title. -/
def novoTituloGratuito (entregaTitulo reclamacao : Date) (deferida erroDosServicos : Bool) : Bool :=
  deferida && erroDosServicos && dentroDoPrazo entregaTitulo reclamacao 30

/-! ## Article 74 -/

/-- Source: DR 84/2007 [corpo] art. 74 n.ºs 1 and 2 (vigor 1900-01-01). The long-term resident request carries:
identification, stable and regular resources, accommodation, health protection, Portuguese criminal record obtained by
AIMA, secondment where Lei 23/2007 art. 126 n.º 5 applies, basic Portuguese where applicable, and tax and
social-security standing. -/
def pedidoLongaDuracaoCompleto (c : Condicoes74) (f : Dossier) : Bool :=
  completo f ([[.identificacao], [.recursosEstaveis], [.alojamento], [.protecaoDoenca], [.antecedentesPT]]
    ++ (if c.destacamentoAplicavel then [[.destacamento]] else [])
    ++ (if c.portuguesAplicavel then [[.portuguesBasico]] else [])
    ++ [[.contributivaFiscal], [.contributivaSS]])

/-- Source: DR 84/2007 [corpo] art. 74 n.º 4 (vigor 1900-01-01). The long-term resident title is valid five years. -/
def fimValidadeTituloLongaDuracao (emissao : Date) : Date := addMonths emissao 60

/-! ## Article 80 -/

/-- Source: DR 84/2007 [corpo] art. 80 n.º 2 (vigor 1900-01-01). A beneficiary of voluntary-return support who wants to
return within three years of leaving must apply at a diplomatic mission or consular post. -/
def deveRequererNoConsulado (saida regresso : Date) : Bool := decide (regresso ≤ addMonths saida 36)

/-- Source: DR 84/2007 [corpo] art. 80 n.ºs 4 and 5 (vigor 1900-01-01). The non-admission measure is eliminated on the
shortest term, never more than 30 days after AIMA receives the bank document proving the refund. -/
def eliminacaoNoPrazo (recebidoComprovativo eliminacao : Date) : Bool := dentroDoPrazo recebidoComprovativo eliminacao 30

/-! ## Article 82 -/

/-- Records that the execution of a removal brings about. -/
inductive Registo | siiUcfeRecusa | schengenRecusa | siiUcfeRegresso | schengenRegresso
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 82 n.ºs 1 and 2 (vigor 1900-01-01). After notification of the removal decision, the
police execute it (taking the person to the border) once the period of art. 160 n.º 1 of Lei 23/2007 has run, or at
once in the circumstances of n.º 2 of that article. -/
def forcaPodeExecutar (notificada prazoDecorrido circunstanciaN2 : Bool) : Bool :=
  notificada && (prazoDecorrido || circunstanciaN2)

/-- Source: DR 84/2007 [corpo] art. 82 n.ºs 3 and 5 (vigor 1900-01-01). Execution means entry in the SII UCFE and in the
Schengen Information System for refusal of entry and stay; if the person, after notification, did not leave the
territory as soon as possible, also entries for return. -/
def registosDaExecucao (executada naoAbandonou : Bool) : List Registo :=
  (if executada then [.siiUcfeRecusa, .schengenRecusa] else [])
  ++ (if executada && naoAbandonou then [.siiUcfeRegresso, .schengenRegresso] else [])

/-- Source: DR 84/2007 [corpo] art. 82 n.º 6 (vigor 1900-01-01). The identification data of persons eligible for early
expulsion at the legal end of their prison term must reach the police at least 60 days before. -/
def comunicacaoAtempada82 (comunicacao fimPrazoPena : Date) : Bool :=
  decide (comunicacao.toDays + 60 ≤ fimPrazoPena.toDays)

/-! ## Articles 86 and 87 -/

/-- Source: DR 84/2007 [corpo] art. 86 (vigor 1900-01-01). The case of article 86: Portugal executes, after a recognition
decision, an expulsion taken by another State less than four years earlier. -/
def caso86 (decisao execucao : Date) : Bool := decide (execucao < addMonths decisao 48)

/-- Source: DR 84/2007 [corpo] art. 86 (vigor 1900-01-01). AIMA's reimbursement request is in writing, with documents of the
costs, and within one year of the execution. -/
def pedido86Atempado (execucao pedido : Date) (porEscrito comDocumentos : Bool) : Bool :=
  porEscrito && comDocumentos && decide (execucao ≤ pedido ∧ pedido ≤ addMonths execucao 12)

/-- A reimbursement request received by AIMA. -/
structure PedidoRecebido where
  decisao : Date
  execucao : Date
  pedido : Date
  porEscrito : Bool
  comDocumentos : Bool
  despesasElegiveis : Bool

/-- The listed grounds of refusal. -/
inductive Fundamento | execucaoApos4Anos | pedidoApos1Ano | decisaoAntes2004 | despesasInelegiveis | formaOuDocumentos
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 87 n.º 4 (vigor 1900-01-01). The grounds of refusal that apply ("designadamente": the
list is not exhaustive): a) execution more than four years after the decision; b) request more than a year after
execution; c) decision before 28 February 2004; d) expenses not eligible under 88; e) request not in writing or without
documents. -/
def fundamentosRecusa (p : PedidoRecebido) : List Fundamento :=
  (if addMonths p.decisao 48 < p.execucao then [.execucaoApos4Anos] else [])
  ++ (if addMonths p.execucao 12 < p.pedido then [.pedidoApos1Ano] else [])
  ++ (if p.decisao < ⟨2004, 2, 28⟩ then [.decisaoAntes2004] else [])
  ++ (if p.despesasElegiveis then [] else [.despesasInelegiveis])
  ++ (if p.porEscrito && p.comDocumentos then [] else [.formaOuDocumentos])

/-- Source: DR 84/2007 [corpo] art. 87 n.º 3 (vigor 1900-01-01). AIMA answers within three months (of receipt). -/
def respostaAtempada87 (rececao resposta : Date) : Bool :=
  decide (rececao ≤ resposta ∧ resposta ≤ addMonths rececao 3)

/-- Source: DR 84/2007 [corpo] art. 87 n.º 5 (vigor 1900-01-01). Payment, if accepted, within three months of the answer. -/
def pagamentoAtempado87 (resposta pagamento : Date) : Bool :=
  decide (resposta ≤ pagamento ∧ pagamento ≤ addMonths resposta 3)

/-- At exactly four years neither article 86 (less than four years) nor ground a) of 87 n.º 4 (more
than four years) applies. Not a gap: they rule requests in opposite directions, those that AIMA
sends and those it receives. -/
theorem quatro_anos_exatos :
    let decisao : Date := ⟨2020, 3, 1⟩
    let execucao : Date := ⟨2024, 3, 1⟩
    caso86 decisao execucao = false ∧
    Fundamento.execucaoApos4Anos ∉ fundamentosRecusa ⟨decisao, execucao, execucao, true, true, true⟩ := by
  decide

/-! ## Article 88 -/

/-- Expenses of an expulsion measure. -/
inductive Despesa
  /-- air transport: real cost and the official IATA fare at the time of execution -/
  | transporteAereo (real iata : Cents)
  /-- road, rail or sea: real cost and the 2nd-class fare for the distance -/
  | transporteTerrestre (real tarifa2aClasse : Cents)
  | custosAdministrativos (real : Cents)
  /-- daily allowances per national rules, in the amount those rules give -/
  | ajudasDeCusto (real regraNacional : Cents)
  /-- accommodation of escorts: cost per escort, escorts, expelled persons, exception approved -/
  | alojamentoEscolta (custoPorElemento : Cents) (elementos expulsos : Nat) (excecaoAcordada : Bool)
  /-- accommodation of the foreigner: cost per month, months stayed, excess agreed under n.º 2 -/
  | alojamentoEstrangeiro (custoMensal : Cents) (meses : Nat) (excedenteAcordado : Cents)
  | saude (real : Cents)

/-- Source: DR 84/2007 [corpo] art. 88 n.ºs 1 and 2 (vigor 1900-01-01). The part of an expense that may be claimed: air fare
up to the IATA fare; other transport up to the 2nd-class fare; visa and document costs as incurred; allowances per
the national rule; escort accommodation for at most two escorts per expelled person unless more are agreed; the
foreigner's accommodation up to three months, plus any excess agreed by AIMA and the other State; health costs as
incurred. -/
def montanteElegivel : Despesa → Cents
  | .transporteAereo real iata => min real iata
  | .transporteTerrestre real tarifa => min real tarifa
  | .custosAdministrativos real => real
  | .ajudasDeCusto real regra => min real regra
  | .alojamentoEscolta custo n m excecao => custo * ((if excecao then n else min n (2 * m) : Nat) : Int)
  | .alojamentoEstrangeiro custo meses excedente => custo * ((min meses 3 : Nat) : Int) + excedente
  | .saude real => real

/-- Plain transport expenses are never eligible beyond what was spent. -/
theorem transporte_elegivel_le_real (real tarifa : Cents) :
    montanteElegivel (.transporteAereo real tarifa) ≤ real ∧
    montanteElegivel (.transporteTerrestre real tarifa) ≤ real := by
  refine ⟨?_, ?_⟩ <;> simp only [montanteElegivel] <;> exact Int.min_le_left _ _

/-- Without agreement, at most two escorts per expelled person are counted. -/
theorem escolta_sem_excecao (custo : Cents) (n m : Nat) (hc : 0 ≤ custo) :
    montanteElegivel (.alojamentoEscolta custo n m false) ≤ custo * ((2 * m : Nat) : Int) := by
  simp only [montanteElegivel, Bool.false_eq_true, if_false]
  exact Int.mul_le_mul_of_nonneg_left (by omega) hc

/-- Without an agreed excess, the foreigner's accommodation is limited to three months. -/
theorem alojamento_ate_tres_meses (custo : Cents) (meses : Nat) :
    montanteElegivel (.alojamentoEstrangeiro custo meses 0) = custo * ((min meses 3 : Nat) : Int) := by
  simp [montanteElegivel]

/-! ## Article 91 -/

/-- Titles of the old regime (Decreto-Lei 244/98) named in n.ºs 1 and 4 to 10. -/
inductive TituloAntigo
  | vistoTrabalho36 | autorizacaoPermanencia | vistoEstadaTemporariaProfissional | prorrogacaoPermanenciaProfissional
  | vistoEstudo
  /-- art. 38 a) visa (n.º 4) -/
  | estadaTemporaria38a
  /-- art. 38 b) visa, relatives of a holder staying for medical treatment (n.º 5) -/
  | estadaTemporaria38bMedico
  /-- art. 38 b) visa, relatives of a work or study visa holder (n.º 6) -/
  | estadaTemporaria38bTrabalhoEstudo
  /-- art. 38 c) visa, relatives of a holder of a permanence authorization (n.º 7) -/
  | estadaTemporaria38c
  /-- work visa under art. 36 (n.º 8) -/
  | vistoTrabalhoExtensao36
  /-- study visa under art. 35 a) or b) (n.º 9) -/
  | vistoEstudo35ab
  /-- study visa under art. 35 c) or d) (n.º 10) -/
  | vistoEstudo35cd
  deriving DecidableEq, Repr

/-- Regime applied to a request for extension of such a title. -/
inductive Regime
  | art49n1 | art49n6 | reagrupamentoFamiliar | renovacao78 | renovacao78Art95 | renovacao78Art93
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 91 n.ºs 4 to 10 (vigor 1900-01-01). The regime for the extension requested by holders of
old titles: n.º 4 art. 49 n.º 1; n.º 5 art. 49 n.º 6; n.ºs 6 and 7 reunification (arts. 99 ff of Lei 23/2007 and 67);
n.º 8 renewal (78, 63); n.º 9 renewal with art. 95; n.º 10 renewal with art. 93. `none` for the titles that these
numbers do not mention. -/
def regimeProrrogacao : TituloAntigo → Option Regime
  | .estadaTemporaria38a => some .art49n1
  | .estadaTemporaria38bMedico => some .art49n6
  | .estadaTemporaria38bTrabalhoEstudo => some .reagrupamentoFamiliar
  | .estadaTemporaria38c => some .reagrupamentoFamiliar
  | .vistoTrabalhoExtensao36 => some .renovacao78
  | .vistoEstudo35ab => some .renovacao78Art95
  | .vistoEstudo35cd => some .renovacao78Art93
  | _ => none

/-- Source: DR 84/2007 [corpo] art. 91 n.º 1 (vigor 1900-01-01). Holders of a work visa, permanence authorization,
temporary-stay visa with subordinate work, extension of stay for subordinate work, or study visa granted under
Decreto-Lei 244/98 are deemed holders of a residence permit. -/
def consideradoTitular (t : TituloAntigo) : Bool :=
  match t with
  | .vistoTrabalho36 | .autorizacaoPermanencia | .vistoEstadaTemporariaProfissional
  | .prorrogacaoPermanenciaProfissional | .vistoEstudo => true
  | _ => false

/-- Source: DR 84/2007 [corpo] art. 91 n.º 3 (vigor 1900-01-01). A request for a duplicate (change of identification, theft,
loss, damage) gives a copy of the same nature and with the same validity until the title lapses. -/
def segundaViaValidade (fimTitulo : Date) : Date := fimTitulo

/-- Source: DR 84/2007 [corpo] art. 91 n.ºs 11 and 12 (vigor 1900-01-01). Permanent residence may be granted (n.º 11, with
Lei 23/2007 art. 80 and art. 64) to holders of the titles above for at least five years; long-term resident status
(n.º 12) to holders of the titles of n.ºs 4 to 8 for not less than five years. -/
def podeConcederLongaDuracao (t : TituloAntigo) (anosDeTitulo : Nat) : Bool :=
  decide (5 ≤ anosDeTitulo) &&
  match t with
  | .estadaTemporaria38a | .estadaTemporaria38bMedico | .estadaTemporaria38bTrabalhoEstudo
  | .estadaTemporaria38c | .vistoTrabalhoExtensao36 => true
  | _ => false

/-- Source: DR 84/2007 [corpo] art. 91 n.º 11 (vigor 1900-01-01). Permanent residence may be granted to holders of the
titles mentioned (n.ºs 1 to 10) for at least five years. -/
def podeConcederPermanente (t : TituloAntigo) (anosDeTitulo : Nat) : Bool :=
  decide (5 ≤ anosDeTitulo) && (consideradoTitular t || (regimeProrrogacao t).isSome)

/-- The long-term resident status of n.º 12 is not open to holders of the study-visa titles of n.ºs 9 and 10. -/
theorem longa_duracao_exclui_estudo (n : Nat) :
    podeConcederLongaDuracao .vistoEstudo35ab n = false ∧ podeConcederLongaDuracao .vistoEstudo35cd n = false := by
  simp [podeConcederLongaDuracao]

/-- Source: DR 84/2007 [corpo] art. 91 n.ºs 14 and 15 (vigor 1900-01-01). Until the quota of job opportunities (Lei 23/2007
art. 59) is set, IEFP publishes the offers still unfilled after 30 days by workers with legal preference, and residence
visas for subordinate work may be granted up to the number of those offers, if the other conditions are met. -/
def ofertaDeveSerPublicada (contingenteDeterminado : Bool) (diasEmAberto : Nat) (preferenciaSemCandidato : Bool) : Bool :=
  !contingenteDeterminado && preferenciaSemCandidato && decide (30 ≤ diasEmAberto)

/-- Source: DR 84/2007 [corpo] art. 91 n.º 15 (vigor 1900-01-01). A visa may be granted while the number granted is below the
number of published offers (other legal conditions met, quota not yet set). -/
def vistoPodeSerConcedido (contingenteDeterminado : Bool) (ofertasPublicadas jaConcedidos : Nat) (demaisCondicoes : Bool) : Bool :=
  !contingenteDeterminado && demaisCondicoes && decide (jaConcedidos < ofertasPublicadas)

/-- Source: DR 84/2007 [corpo] art. 91 n.º 16 (vigor 1900-01-01). Foreigners who registered under article 71 of Decreto
Regulamentar 6/2004, meet its conditions and had no decision at the entry into force, keep the old rights within the limit of
Lei 23/2007 art. 217 n.º 4 (`dentroDoLimite`). -/
def mantemDireitosAnteriores (registou cumpriaCondicoes semDecisao dentroDoLimite : Bool) : Bool :=
  registou && cumpriaCondicoes && semDecisao && dentroDoLimite

/-! ## Article 92-D -/

/-- Cases that higher-education institutions report. -/
inductive CasoEstudante | naoMatriculaInternacional | naoMatriculaRegimeEspecial | anulacao | abandono
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 92-D n.º 1 (vigor 1900-01-01). The last day of the year `ano` for communicating a case
to DGES: 31 October for non-enrolment of international students; 31 December for those placed under the special access
regimes; no date for annulments and abandonment. -/
def prazoComunicacao (c : CasoEstudante) (ano : Nat) : Option Date :=
  match c with
  | .naoMatriculaInternacional => some ⟨ano, 10, 31⟩
  | .naoMatriculaRegimeEspecial => some ⟨ano, 12, 31⟩
  | _ => none

/-- Source: DR 84/2007 [corpo] art. 92-D n.º 1 (vigor 1900-01-01). A communication is in time if there is no deadline or it
is made by the deadline. -/
def comunicacaoDentroDoPrazo (c : CasoEstudante) (ano : Nat) (data : Date) : Bool :=
  match prazoComunicacao c ano with
  | some p => decide (data ≤ p)
  | none => true

/-- Source: DR 84/2007 [corpo] art. 92-D n.ºs 2 and 3 (vigor 1900-01-01). DGES passes the cases on to AIMA, and the
entities communicate by a suitable electronic means. -/
def comunicacaoValida (viaDGES meioEletronico : Bool) : Bool := viaDGES && meioEletronico

/-- The deadline for the special regimes is two months after that of the international students. -/
theorem prazo_regime_especial_depois (ano : Nat) :
    prazoComunicacao .naoMatriculaInternacional ano = some ⟨ano, 10, 31⟩ ∧
    prazoComunicacao .naoMatriculaRegimeEspecial ano = some ⟨ano, 12, 31⟩ := ⟨rfl, rfl⟩

end Law.Acts.DR_84_2007.P003
