import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 118/83 (ADSE), batch 001

## Formalized
* art. 8 (spouses and de facto partners), art. 9 (descendants and equivalents), art. 10 (ascendants and adopters),
  art. 11 (acquisition of beneficiary status, start of benefits), art. 12 and 12-A (who is enrolled as titular
  beneficiary, deadlines), art. 14 (communication of changes), art. 15 (double enrolment), art. 17 (suspension),
  art. 25 (spas), art. 46 and 47 (contributions), art. 60 (prescription), art. 62 and 63 (documents and deadlines).

## Triaged
* art. 65 (cooperation, protocols): organisational; the 30 day protocol deadline has no trigger in the text.

## Modelling choices and readings
* Judgment facts are `Bool` inputs (e.g. "incapacidade total e permanente ou doença prolongada que
  obstem à angariação de meios de subsistência"). Values outside the text are parameters: the age of
  majority (art. 9 "menores") and the minimum wage RMMG (art. 10).
* The act has no counting rule of its own. Requests, enrolments and documents are acts before ADSE:
  their periods in months end on the corresponding day (`addMonths`), and an end on a Saturday,
  Sunday or holiday passes to the next working day (`fimPeranteAdse`; CPA art. 87 f)). The 30 days
  of art. 14 n.º 3 are a duty to report, in consecutive days, and pass from a Sunday or holiday
  (`fimDoPrazo`; CC arts. 279 e) and 296); the other reading counts working days. The calendar is
  `Law.Prazos.calendario`; regional and municipal holidays are not in it.
* art. 62 n.º 1: «nunca superior a 6 meses» is read as a period for an act, whose end passes. In the
  other reading it is a limit that does not move.
* art. 11 n.º 4: the first three months of the newborn are a duration, and do not pass.
* art. 60: the year of prescription ends on the corresponding day, and an end on a Sunday or holiday
  passes to the next working day (Código Civil, arts. 279 e) and 296, `passaFim`); a Saturday does
  not move it. The other reading: a prescription is a duration, and its end does not pass.
* arts. 7 n.º 2 and 15 n.º 1: a family member covered by another social protection regime cannot
  enrol (`inscricaoFamiliarVedada`, an input of every family condition). For children only their own
  cover counts; art. 9 n.º 3 also looks at the parents of descendants beyond the 1st degree.
* art. 9 n.º 2 a) "Até aos 26 anos" is read as age in completed years `≤ 26` (the text does not say whether the 26th
  year is included); `idade26_leituras_diferem` shows the two readings differ exactly at age 26.
* art. 9 n.º 4: "que estejam a seu cargo" is read as qualifying only stepchildren and the partner's children; wards,
  adoptees and children entrusted are equivalents without a dependency requirement.
* art. 10: the income test of a couple of ascendants compares their (combined) income with the full minimum wage.
* art. 12 n.º 3 b): the proviso "desde que não tenham caráter industrial ou comercial" is read as qualifying only the
  public business entities.
* art. 12 n.º 8: the three months run from the later of the marriage and the acquisition of worker
  status. They are those of spouses only: for de facto unions n.º 9 leaves the period to a portaria.
* art. 12-A n.º 3: "salvo se vierem a celebrar um contrato sem termo" is read as qualifying only the failure to exercise
  the faculty on the first three contracts.
* art. 14 n.º 3: the 30 days run from the occurrence or, when the obliged party only learnt of it
  later, from knowledge. The pension payer of b) communicates for the retired person only: the
  survivors, which n.º 2 b) names and n.º 3 b) does not, fall under c) and communicate themselves.
* art. 17 n.º 1: the "salvo se mantiverem os descontos" exception qualifies only alínea b).
* art. 25: «pelo período mínimo de 12 dias seguidos» goes with «efectuados»: only treatments of at
  least 12 consecutive days are covered. In the other reading it is the minimum number of covered
  days, whatever the length of the treatment.
* art. 63 n.º 2: a second copy also needs the document that proves the reasons («de harmonia com a
  última parte do n.º 2 do artigo anterior»).
* art. 47: exact arithmetic in units of 10⁻⁵ cent (see `Law.Common`).

## Theorems
* `art10_monotone`, `art10_single_implies_couple`: the ascendant income test is monotone and the single limit is stricter.
* `art47_*`: the pension contribution never takes the pension below 635 €, and the net pension is monotone (no cliff
  at 635 €).
* `idade26_leituras_diferem`.

## Findings
None.

## Left out
art. 8 n.º 4, art. 12 n.os 9 and 10, art. 47 n.º 3, art. 63 n.os 6 and 7 (portarias, lists,
protocols: no decidable condition), art. 12-A n.º 4 (remission to art. 12 n.os 7 to 9), art. 14 n.os
1, 2 and 4 (form, confirmation and requests for information), the consignment of revenue in art. 46
n.º 2.
-/

namespace Law.Acts.DL_118_1983.P001

open Law
open Law.Prazos (addMonths calendario emFalta fimDiasUteis fimDoPrazo passaFim roll)

/-! ### Calendar helpers -/

/-- Last day of a period of `meses` months for an act before ADSE, passed from a Saturday, Sunday or
holiday to the next working day. Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def fimPeranteAdse (inicio : Date) (meses : Nat) : Date :=
  Date.ofDays (roll calendario.opn (addMonths inicio meses).toDays)

/-- The later of two dates. -/
def laterOf (a b : Date) : Date := if a ≤ b then b else a

/-! ### Arts. 7 and 15 n.º 1 -/

/-- Family members who benefit from another social protection regime cannot be enrolled.
Source: DL 118/1983 [corpo] art. 7 n.º 2 (vigor 2006-01-01).
Source: DL 118/1983 [corpo] art. 15 n.º 1 (vigor 1900-01-01). -/
def inscricaoFamiliarVedada (beneficiaOutroRegime : Bool) : Bool := beneficiaOutroRegime

/-! ### Art. 8 -/

/-- Source: DL 118/1983 [corpo] art. 8 n.º 1 (vigor 2006-01-01). Whether a spouse meets the
conditions: not legally separated and, after the titular's death, still a widow(er). The status is
acquired only by enrolment (art. 11 n.º 1), barred by another regime. -/
def conjugeBeneficiario (outroRegime titularActivoOuAposentado titularFaleceu separadoDeDireito
    mantemViuvez : Bool) : Bool :=
  !inscricaoFamiliarVedada outroRegime && titularActivoOuAposentado &&
    (if titularFaleceu then mantemViuvez && !separadoDeDireito else !separadoDeDireito)

/-- Source: DL 118/1983 [corpo] art. 8 n.º 2 (vigor 2006-01-01). A person living in a recognised de
facto union (Lei 7/2001) with the titular; after the titular's death, one living with them at that
date who has not married or entered a new union. Another regime bars the enrolment. -/
def uniaoFactoBeneficiario (outroRegime uniaoReconhecida titularFaleceu casouOuNovaUniao : Bool) :
    Bool :=
  !inscricaoFamiliarVedada outroRegime && uniaoReconhecida &&
    (if titularFaleceu then !casouOuNovaUniao else true)

/-- Source: DL 118/1983 [corpo] art. 8 n.º 3 (vigor 2006-01-01). The surviving spouse or partner, in
the conditions of art. 7 and n.os 1-2 but not enrolled, may request enrolment up to one year after
the titular's death. -/
def pedidoInscricaoSobrevivo (condicoesArt7ENumeros1e2 jaInscrito : Bool) (morte pedido : Date) :
    Bool :=
  condicoesArt7ENumeros1e2 && !jaInscrito && pedido ≤ fimPeranteAdse morte 12

/-- Death on 10 May 2025: 10 May 2026 is a Sunday, and Monday is the last day. -/
example : [11, 12].map (fun d => pedidoInscricaoSobrevivo true false ⟨2025, 5, 10⟩ ⟨2026, 5, d⟩) =
    [true, false] := by
  decide +kernel

/-! ### Art. 9 -/

/-- Relationship of a descendant (or equivalent) to the titular, art. 9. -/
inductive Vinculo
  | filho
  | enteadoOuFilhoDeUniaoDeFacto
  | tutelado
  | adotado
  | menorConfiado
  | descendenteAlemDoPrimeiroGrau
  deriving DecidableEq, Repr

/-- A candidate descendant. `frequentaCurso`: attends secondary or equivalent or higher education until the conclusion of
the licenciatura, mestrado or doutoramento. `incapacidade`: total and permanent incapacity or prolonged illness that
prevents earning a living. `aCargo`: dependent on the titular, spouse or de facto partner.
`outroSistema`, `outroSistemaProgenitor`: the candidate, or one of the parents, is covered by
another social protection system. -/
structure Descendente where
  vinculo : Vinculo
  idade : Nat
  frequentaCurso : Bool
  incapacidade : Bool
  aCargo : Bool
  outroSistema : Bool
  outroSistemaProgenitor : Bool
  deriving DecidableEq, Repr

/-- Source: DL 118/1983 [corpo] art. 9 n.º 2 (vigor 2009-01-01). Conditions for adult descendants: up to 26 years while
studying, or total and permanent incapacity or prolonged illness. -/
def maiorElegivel (d : Descendente) : Bool :=
  (d.idade ≤ 26 && d.frequentaCurso) || d.incapacidade

/-- Source: DL 118/1983 [corpo] art. 9 n.os 1 a 4 (vigor 2009-01-01). Whether the candidate may
enrol as a family beneficiary; `maioridade` is the age of majority (not in the article). Children:
minors, or adults meeting n.º 2; beyond the 1st degree: dependent, with no parent covered by
another system; stepchildren and the partner's children: also dependent. Another regime of the
candidate bars all. -/
def descendenteElegivel (maioridade : Nat) (d : Descendente) : Bool :=
  let n1n2 := d.idade < maioridade || maiorElegivel d
  !inscricaoFamiliarVedada d.outroSistema &&
    match d.vinculo with
    | .filho => n1n2
    | .descendenteAlemDoPrimeiroGrau => d.aCargo && !d.outroSistemaProgenitor
    | .enteadoOuFilhoDeUniaoDeFacto => d.aCargo && n1n2
    | .tutelado | .adotado | .menorConfiado => n1n2

/-- A child of 10 covered by another system cannot enrol; one whose parent is covered can. -/
example : descendenteElegivel 18 ⟨.filho, 10, false, false, true, true, false⟩ = false ∧
    descendenteElegivel 18 ⟨.filho, 10, false, false, true, false, true⟩ = true := by
  decide

/-- The alternative reading of art. 9 n.º 2 a): "até aos 26 anos" excludes the 26th year (`age < 26`). -/
def maiorElegivelEstrito (d : Descendente) : Bool :=
  (d.idade < 26 && d.frequentaCurso) || d.incapacidade

theorem idade26_leituras_diferem (d : Descendente) (h1 : d.frequentaCurso = true) (h2 : d.incapacidade = false) :
    maiorElegivel d ≠ maiorElegivelEstrito d ↔ d.idade = 26 := by
  simp [maiorElegivel, maiorElegivelEstrito, h1, h2]
  omega

/-! ### Art. 10 -/

/-- Source: DL 118/1983 [corpo] art. 10 n.º 2 (vigor 2006-01-01). Own income: income of any kind (pay, rents, pensions)
of the ascendant or of their household. -/
def rendimentoProprio (componentes : List Int) : Int := componentes.foldl (· + ·) 0

/-- Source: DL 118/1983 [corpo] art. 10 n.º 1 (vigor 2006-01-01). An ascendant may enrol if monthly
own income is below 60 % of the RMMG (a single ascendant) or below the RMMG (a couple of
ascendants); `rmmg` in cents. Another regime bars the enrolment. -/
def ascendenteElegivel (outroRegime : Bool) (rmmg : Int) (casal : Bool) (rendimentoMensal : Int) :
    Bool :=
  !inscricaoFamiliarVedada outroRegime &&
    if casal then decide (rendimentoMensal < rmmg) else decide (rendimentoMensal * 100 < 60 * rmmg)

/-- Source: DL 118/1983 [corpo] art. 10 n.º 3 (vigor 2006-01-01). Adopters of the titular are
equivalent to ascendants, under the same conditions. -/
def adotanteElegivel (outroRegime : Bool) (rmmg : Int) (casal : Bool) (rendimentoMensal : Int) :
    Bool :=
  ascendenteElegivel outroRegime rmmg casal rendimentoMensal

theorem art10_monotone (outro : Bool) (rmmg : Int) (casal : Bool) (a b : Int) (h : a ≤ b)
    (hb : ascendenteElegivel outro rmmg casal b = true) :
    ascendenteElegivel outro rmmg casal a = true := by
  cases casal <;> simp only [ascendenteElegivel, Bool.and_eq_true, decide_eq_true_eq, if_true,
    if_false, Bool.false_eq_true] at hb ⊢
  · exact ⟨hb.1, by omega⟩
  · exact ⟨hb.1, by omega⟩

theorem art10_single_implies_couple (outro : Bool) (rmmg : Int) (hpos : 0 < rmmg) (r : Int)
    (h : ascendenteElegivel outro rmmg false r = true) :
    ascendenteElegivel outro rmmg true r = true := by
  simp only [ascendenteElegivel, Bool.and_eq_true, decide_eq_true_eq, if_true, if_false,
    Bool.false_eq_true] at h ⊢
  exact ⟨h.1, by omega⟩

/-! ### Art. 11 -/

/-- Source: DL 118/1983 [corpo] art. 11 n.º 2 (vigor 2006-01-01). Benefits run from the start of the mandatory deduction
for active titulars, and from the date the enrolment request reaches ADSE in other cases. -/
def inicioBeneficios (titularNoActivo : Bool) (inicioDesconto pedidoInscricao : Date) : Date :=
  if titularNoActivo then inicioDesconto else pedidoInscricao

/-- Source: DL 118/1983 [corpo] art. 11 n.os 1 e 3 (vigor 2006-01-01). Benefits are enjoyed only after prior enrolment of
a candidate meeting the legal conditions, with the status proved, and from the start date of n.º 2. -/
def podeFruir (condicoesLegais inscrito qualidadeComprovada : Bool) (inicio dataDespesa : Date) : Bool :=
  condicoesLegais && inscrito && qualidadeComprovada && inicio ≤ dataDespesa

/-- Source: DL 118/1983 [corpo] art. 11 n.º 4 (vigor 2006-01-01). In the first three months of a newborn descendant, the
card of either parent who is a titular beneficiary serves where a beneficiary card is required. -/
def recemNascidoUsaCartaoProgenitor (progenitorTitular : Bool) (nascimento hoje : Date) : Bool :=
  progenitorTitular && hoje ≤ addMonths nascimento 3

/-! ### Art. 12 and 12-A -/

/-- Source: DL 118/1983 [corpo] art. 12 n.º 6 (vigor 2021-01-09). A titular who requests it, at any time, definitively
renounces enrolment: any past request counts. -/
def renunciouDefinitivamente (pedidosDeRenuncia : List Date) (hoje : Date) : Bool :=
  pedidosDeRenuncia.any (· ≤ hoje)

/-- Source: DL 118/1983 [corpo] art. 12 n.º 1 (vigor 2021-01-09). Workers with a definitive public employment relationship
are enrolled as titulars, unless they previously renounced. -/
def titularEmpregoPublicoDefinitivo (relacaoDefinitiva renunciou : Bool) : Bool := relacaoDefinitiva && !renunciou

/-- Source: DL 118/1983 [corpo] art. 12 n.º 3 (vigor 2021-01-09). Entities of public legal nature: those under the LTFP; public
business entities not of industrial or commercial character; public higher education institutions. -/
def entidadeNaturezaPublica (ltfp epe naoIndustrialNemComercial ensinoSuperiorPublico : Bool) : Bool :=
  ltfp || (epe && naoIndustrialNemComercial) || ensinoSuperiorPublico

/-- Source: DL 118/1983 [corpo] art. 12 n.º 2 (vigor 2021-01-09). Workers with an open-ended individual contract with an
entity of n.º 3 are enrolled as titulars, unless they previously renounced. -/
def titularContratoSemTermo (contratoSemTermo entidadeN3 renunciou : Bool) : Bool :=
  contratoSemTermo && entidadeN3 && !renunciou

/-- Source: DL 118/1983 [corpo] art. 12 n.º 4 (vigor 2021-01-09). The payroll entity communicates
the enrolment within one month of the first definitive public employment relationship or first
open-ended contract. -/
def comunicacaoInscricaoTempestiva (inicio comunicacao : Date) : Bool :=
  comunicacao ≤ fimPeranteAdse inicio 1

/-- From 31 January 2026 the month ends on 28 February, a Saturday: the last day is 2 March. -/
example : [2, 3].map (fun d => comunicacaoInscricaoTempestiva ⟨2026, 1, 31⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 118/1983 [corpo] art. 12 n.º 5 (vigor 2021-01-09). The right to enrolment is kept when further open-ended
contracts follow without interruption and with entities of n.º 3. -/
def mantemDireitoNovosContratos (semInterrupcao todasEntidadesN3 : Bool) : Bool := semInterrupcao && todasEntidadesN3

/-- The later of marriage and acquisition of worker status (the reading of art. 12 n.º 8 used here). -/
def marcoOpcao (casamento aquisicaoQualidade : Date) : Date := laterOf casamento aquisicaoQualidade

/-- Source: DL 118/1983 [corpo] art. 12 n.os 7 e 8 (vigor 2021-01-09). Workers married to a
titular of another health subsystem for State servants may opt for that subsystem (as
extraordinary beneficiaries) within three months of the marriage or of acquiring worker status. It
does not decide for de facto unions, whose period is in a portaria (n.º 9). -/
def opcaoOutroSubsistemaTempestiva (conjugeDeTitularOutroSubsistema : Bool)
    (casamento aquisicaoQualidade opcao : Date) : Bool :=
  conjugeDeTitularOutroSubsistema &&
    opcao ≤ fimPeranteAdse (marcoOpcao casamento aquisicaoQualidade) 3

/-- Married on 10 February 2026, already a worker: 10 May is a Sunday, and Monday is the last day.
-/
example : [11, 12].map (fun d =>
      opcaoOutroSubsistemaTempestiva true ⟨2026, 2, 10⟩ ⟨2020, 1, 1⟩ ⟨2026, 5, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 118/1983 [corpo] art. 12-A n.º 3 (vigor 2021-01-09). Definitive renunciation: on request; by not exercising the
faculty on the first three fixed-term contracts (unless an open-ended contract is later signed); or when the contract ends
for a cause attributable to the worker. -/
def renunciaArt12A (requereuRenuncia naoExerceuNosTresPrimeiros celebrouSemTermoDepois cessouPorFactoImputavel : Bool) : Bool :=
  requereuRenuncia || (naoExerceuNosTresPrimeiros && !celebrouSemTermoDepois) || cessouPorFactoImputavel

/-- Source: DL 118/1983 [corpo] art. 12-A n.º 1 (vigor 2021-01-09). Fixed-term workers (public
employment or contracts with entities of art. 12 n.º 3) may enrol if they have not renounced and the
end of previous contracts is involuntary (art. 9 DL 220/2006). `causaCessacaoInvoluntaria` is `true`
in a first contract, which has no previous one. -/
def podeInscreverTermoResolutivo (termoResolutivoComEntidadeAdmissivel renunciou causaCessacaoInvoluntaria : Bool) : Bool :=
  termoResolutivoComEntidadeAdmissivel && !renunciou && causaCessacaoInvoluntaria

/-- Source: DL 118/1983 [corpo] art. 12-A n.º 2 (vigor 2021-01-09). The faculty is exercised within
three months of the contract (including renewals), by request communicated by the payroll entity. -/
def pedidoTermoTempestivo (celebracaoOuRenovacao comunicacao : Date) : Bool :=
  comunicacao ≤ fimPeranteAdse celebracaoOuRenovacao 3

/-- A contract of 10 February 2026: the last day is Monday, 11 May. -/
example : [11, 12].map (fun d => pedidoTermoTempestivo ⟨2026, 2, 10⟩ ⟨2026, 5, d⟩) =
    [true, false] := by
  decide +kernel

/-! ### Art. 14 -/

/-- Whose situation changed, art. 14 n.º 3. The active staff of a), with their family, include the
survivors of one who died before enrolling (n.º 2 a)). The other survivors are in `outros`. -/
inductive CategoriaComunicante
  | activoEFamiliares
  | aposentado
  | outros
  deriving DecidableEq, Repr

inductive Comunicante
  | entidadeInscricaoActivos
  | entidadePagadoraPensao
  | proprio
  deriving DecidableEq, Repr

/-- Source: DL 118/1983 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Changes are communicated by the
enrolment entity (active staff and their family), by the pension payer (retired staff), or otherwise
by the beneficiary. -/
def comunicanteDe : CategoriaComunicante → Comunicante
  | .activoEFamiliares => .entidadeInscricaoActivos
  | .aposentado => .entidadePagadoraPensao
  | .outros => .proprio

/-- Source: DL 118/1983 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Changes are communicated to ADSE
within 30 days of the occurrence, or of knowledge when the obliged party learnt later
(`conhecimento`). -/
def comunicacaoAlteracaoTempestiva (ocorrencia : Date) (conhecimento : Option Date)
    (comunicacao : Date) : Bool :=
  comunicacao ≤ fimDoPrazo (conhecimento.getD ocorrencia) 30

/-- A change of 2 January 2026: 1 February is a Sunday, and Monday is the last day. -/
example : [2, 3].map (fun d => comunicacaoAlteracaoTempestiva ⟨2026, 1, 2⟩ none ⟨2026, 2, d⟩) =
    [true, false] := by
  decide +kernel

/-! ### Art. 15 n.os 2 and 3 -/

/-- Source: DL 118/1983 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Last day to regularise by new enrolment form: 90 days after
publication of the decree-law (Diário da República of 1983-02-25). -/
def prazoRegularizacaoDupla : Date := Date.addDays ⟨1983, 2, 25⟩ 90

/-- Source: DL 118/1983 [corpo] art. 15 n.os 2 e 3 (vigor 1900-01-01). A titular with family members
enrolled against n.º 1 incurs liability under art. 45 unless a new form was filed by the deadline
(`novoBoletim`). There is no current day as input, because the period ended on 26 May 1983. -/
def incorreResponsabilidadeArt45 (temFamiliaresIndevidos : Bool) (novoBoletim : Option Date) : Bool :=
  temFamiliaresIndevidos && !(novoBoletim.any (· ≤ prazoRegularizacaoDupla))

example : prazoRegularizacaoDupla = ⟨1983, 5, 26⟩ := by
  decide

/-! ### Art. 17 -/

/-- Kinds of leave relevant to art. 17 n.º 1. -/
inductive Licenca
  | semVencimentoAte90Dias
  | semVencimentoUmAno
  | acompanhamentoConjugeNoEstrangeiro
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 118/1983 [corpo] art. 17 n.º 1 (vigor 2006-01-01). Titular status is suspended on unpaid leave up to 90 days, and
on unpaid leave of one year or to accompany a spouse abroad unless deductions to ADSE are kept. -/
def suspensaoPorLicenca (l : Licenca) (mantemDescontos : Bool) : Bool :=
  match l with
  | .semVencimentoAte90Dias => true
  | .semVencimentoUmAno | .acompanhamentoConjugeNoEstrangeiro => !mantemDescontos
  | .outra => false

/-- Source: DL 118/1983 [corpo] art. 17 n.º 2 (vigor 2006-01-01). Status and benefits are also suspended for active staff and
retirees who infringed ADSE rules. -/
def suspensaoPorInfracao (infringiuNormasADSE : Bool) : Bool := infringiuNormasADSE

/-- Source: DL 118/1983 [corpo] art. 17 n.os 3 e 4 (vigor 2006-01-01). Payroll services must communicate the n.º 1 situations
and retain the card; failing this is a disciplinary offence. -/
def infraccaoDisciplinarSuspensao (situacaoN1 comunicou reteveCartao : Bool) : Bool :=
  situacaoN1 && !(comunicou && reteveCartao)

theorem licenca_manter_descontos (l : Licenca) :
    suspensaoPorLicenca l true = true ↔ l = .semVencimentoAte90Dias := by
  cases l <;> simp [suspensaoPorLicenca]

/-! ### Art. 25 -/

/-- Source: DL 118/1983 [corpo] art. 25 (vigor 1900-01-01). Spa treatment is covered when clinically
justified and done at a recognised spa for at least 12 consecutive days in the year, in each type of
establishment (`diasSeguidos`). -/
def termasComparticipadas (clinicamenteJustificado estanciaReconhecida : Bool)
    (diasSeguidos : Nat) : Bool :=
  clinicamenteJustificado && estanciaReconhecida && decide (12 ≤ diasSeguidos)

/-! ### Art. 46 and 47 -/

/-- Source: DL 118/1983 [corpo] art. 46 n.º 1 (vigor 2014-05-20). The base pay of titulars bears a 3.50 % deduction (milli-percent
3500); result in units of 10⁻⁵ cent. -/
def descontoRemuneracaoBase (base : Int) : Int := scaled base 3500

/-- Source: DL 118/1983 [corpo] art. 47 n.os 1 e 2 (vigor 2024-01-01). Deduction on a pension above 635,00 € at 3.50 %, never
leaving a pension below 635,00 €; in units of 10⁻⁵ cent. -/
def descontoPensao (pensao : Int) : Int :=
  if pensao > 63500 then min (scaled pensao 3500) ((pensao - 63500) * 100000) else 0

/-- Net pension in units of 10⁻⁵ cent. -/
def pensaoLiquida (pensao : Int) : Int := pensao * 100000 - descontoPensao pensao

theorem art47_minimo (p : Int) (h : 63500 ≤ p) : 63500 * 100000 ≤ pensaoLiquida p := by
  simp only [pensaoLiquida, descontoPensao, scaled]; split <;> omega

theorem art47_isento_ate_limite (p : Int) (h : p ≤ 63500) : descontoPensao p = 0 := by
  simp only [descontoPensao, scaled]; split <;> omega

theorem art47_monotona (p q : Int) (h : p ≤ q) : pensaoLiquida p ≤ pensaoLiquida q := by
  simp only [pensaoLiquida, descontoPensao, scaled]
  split <;> split <;> omega

/-! ### Art. 60, 62, 63 -/

/-- Source: DL 118/1983 [corpo] art. 60 (vigor 1900-01-01). Reimbursements prescribe one year after
the date they were put up for payment, the end passed from a Sunday or holiday. -/
def comparticipacaoPrescrita (postaAPagamento hoje : Date) : Bool :=
  passaFim (addMonths postaAPagamento 12) < hoje

/-- Put up on 8 March 2025: 8 March 2026 is a Sunday, and Monday the 9th is still in time. -/
example : [9, 10].map (fun d => comparticipacaoPrescrita ⟨2025, 3, 8⟩ ⟨2026, 3, d⟩) =
    [false, true] := by
  decide +kernel

/-- Source: DL 118/1983 [corpo] art. 62 n.os 1 e 2 (vigor 2018-05-16). ADSE only covers expenses
whose documents reach it within 6 months of the act, or later when the beneficiary could not
obtain them in time for reasons beyond their will and sends proof of the reasons. -/
def documentosAceites (dataActo dataEntrada : Date) (motivosAlheios comprovativoAnexo : Bool) :
    Bool :=
  dataEntrada ≤ fimPeranteAdse dataActo 6 || (motivosAlheios && comprovativoAnexo)

/-- An act of 10 November 2025: 10 May 2026 is a Sunday, and Monday is the last day. -/
example : [11, 12].map (fun d => documentosAceites ⟨2025, 11, 10⟩ ⟨2026, 5, d⟩ false false) =
    [true, false] := by
  decide +kernel

/-- Document kinds for art. 63 n.º 2. -/
inductive ViaDocumento
  | original
  | segundaVia
  deriving DecidableEq, Repr

/-- Source: DL 118/1983 [corpo] art. 63 n.os 1 a 3 (vigor 2020-04-01). Payment requires an invoice
with the beneficiary's NIF printed and compliant with the fiscal rules, in the original. A second
copy serves only when the beneficiary is clearly not at fault and proves the reasons. A digital
request tool dispenses with originals. -/
def pagamentoPermitido (via : ViaDocumento) (nifImpresso cumpreNormas
    semResponsabilidadeDoBeneficiario comprovativoAnexo ferramentaDigital : Bool) : Bool :=
  nifImpresso && cumpreNormas &&
    (ferramentaDigital || via == .original ||
      (semResponsabilidadeDoBeneficiario && comprovativoAnexo))

/-- A second copy without the proof of the reasons is not paid. -/
example : [false, true].map (pagamentoPermitido .segundaVia true true true · false) =
    [false, true] := by
  decide

/-- Source: DL 118/1983 [corpo] art. 63 n.º 3 (vigor 2020-04-01). With digital tools, the beneficiary keeps the originals for five
years (returns the years). -/
def anosConservacaoOriginais : Nat := 5

/-- Source: DL 118/1983 [corpo] art. 63 n.º 4 (vigor 2020-04-01). When ADSE asks for supporting
documents, they must be sent within 60 business days, otherwise the reimbursement obligation
prescribes. `envio` is `none` while they were not sent. -/
def reembolsoPrescritoPorFaltaDeDocumentos (pedidoADSE hoje : Date) (envio : Option Date) : Bool :=
  emFalta (fimDiasUteis pedidoADSE 60) hoje envio

/-- Asked on 2 March 2026 and never sent: the last day is 27 May. -/
example : [27, 28].map (fun d =>
      reembolsoPrescritoPorFaltaDeDocumentos ⟨2026, 3, 2⟩ ⟨2026, 5, d⟩ none) = [false, true] := by
  decide +kernel

/-- Source: DL 118/1983 [corpo] art. 63 n.º 5 (vigor 2020-04-01). Foreign-language documents need an authenticated translation,
which the ADSE board may waive in justified cases. -/
def traducaoAceite (redigidoEmLinguaEstrangeira traduzido autenticado dispensadoPeloConselho : Bool) : Bool :=
  !redigidoEmLinguaEstrangeira || (traduzido && (autenticado || dispensadoPeloConselho))

end Law.Acts.DL_118_1983.P001
