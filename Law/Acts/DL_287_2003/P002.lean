import Law.Common
import Law.Prazos.Counting

/-!
# CIMI (DL 287/2003, anexo): complaints, second valuations, review and time limits; CIMT (anexo2): scope, exemptions

## Articles formalized
CIMI 69 (impediments of valuers), 71, 73, 74 (complaints against general valuations), 75, 76 (second valuation of
rural and urban property), 105, 111 (deadlines of the services), 115 (official review), 116 (lapse of the right to
assess), 118 (suspension of the assessment), 125 (utilities), 130, 131 (complaints against the matrix), 134, 135,
135-M. CIMT 2 (objective scope), 4 (who owes the tax), 6, 7, 8 (exemptions), 10 (recognition), 11 (loss).

## Modelling choices and readings
* Money is in integer cents (`Law.Common`). Facts left to judgment or to another act are named `Bool` inputs.
  Periods in days are nominal (last day = trigger + n, trigger excluded); periods in months or years end on the
  corresponding day (`Law.Prazos.addMonths`). Transfer of an end falling on a closed day is not applied here.
* CIMI 69 n.º 1: relatives by affinity in the direct line (sogro, genro) are taken as covered, as they are in n.º 4.
  The spouse is named in neither paragraph and is kept apart (`Vinculo.conjuge`). This is not listed as a finding: CPA 69
  n.º 1 b) (DL 4/2015) bars anyone exercising public powers where the spouse has an interest.
* CIMI 71 n.º 1: "prorrogado, até ao máximo de 60 dias" is read as 60 days in total, not 60 more.
* CIMI 71 n.º 3 and 130 n.º 3 n): the text does not say of which area the 10 % (or 5 %) is taken. The area found by
  the valuer is used; `excede_leituras` and `excede_exemplo` show that the other base accepts more complaints when
  the contested area is the smaller one.
* CIMI 74 n.º 6: "apenas é permitido um adiamento": a second absence, even justified, makes the first result final.
* CIMI 75 n.º 5: "indicando-o, o mesmo não compareça" speaks of the representative. For a taxpayer who said that he
  would sit in person and is absent without justification, no paragraph states the consequence; the model returns
  `semRegraExpressa` instead of deciding (the same solution as for the representative is the likely one).
* CIMI 76 n.º 1 and 75 n.º 1: "o primeiro" is read as the first person named, the taxpayer, so one date starts the
  period for everyone.
* CIMI 116 n.º 1: the "limite de oito anos" may limit the years that can be assessed or the date of the assessment;
  `caducidade116_leituras` gives the exact cases. The general periods of LGT 45 and 46 are not restated.
  CIMI 116 n.º 2 refers to CIMI 9 n.º 2, which is "(Revogado.)" in the consolidated text.
* CIMI 130 has two paragraphs numbered 7; the second one is an older wording of n.º 8, which is the one used.
* CIMT 2 n.º 2 d) i): property is valued at the higher of book value and VPT, and the total assets are revalued in the
  same way; `maioriaImobiliaria_leituras` gives the cases where keeping the book total would differ.
* CIMT 4 c): "bens de maior valor" does not say whether by declared value or by VPT; `permuta_leituras` is an example
  where the two point to different persons.
* CIMT 6 j): the 80 000 € are read as one amount for all the acquisitions of the first installation ("ainda que
  operadas em épocas diferentes"), with the excess taxed.
* CIMT 7 n.º 4 does not mention works; CIMT 11 n.ºs 5 and 10 do. `revenda_obras` gives the exact difference between the
  two texts; reading n.º 4 as applying only while the exemption subsists removes it.
* CIMT 10: the DB text contains two n.ºs 6 and two n.ºs 9, evidently of different dates, with contradictory lists.
  `listas10` transcribes all of them; `reconhecimento10` is the combination in which each exemption has one regime
  (n.º 6 a) and c) of the second list, n.º 6 b) of the first list, n.ºs 7 and 8). The contradictions
  (`listas10_contraditorias`) are treated as an artefact of the text and not as a finding.
  In n.º 8 a) the 300 000 € cap is read as qualifying only CIMT 8 n.º 2, as it mirrors n.º 6 b).
* CIMT 11 n.º 1 omits CIMT 6 l). Not listed as a finding: EBF 14 n.º 3 (DL 215/1989) has a general rule on diversion.

## Findings
* `limite118_lacuna`: CIMI 118 n.ºs 2 a) and 3 suspend the assessment only when the VPT is "inferior ao limite" of EBF
  46, but EBF 46 n.º 5 exempts up to and including it ("não exceda"). A property valued exactly at the limit can be
  exempt and is not covered by the suspension. Depends on reading "inferior" strictly; only the timing of the
  assessment is affected, not the exemption.
* `casal_sociedade_fundo`: CIMT 2 n.º 2 d) iii) adds up the shares of a couple only if they are the only two members;
  alínea e) adds them up always. A couple with 75 % or more between them, neither reaching it alone, and any third
  member, is caught in a fund and not in a company. Depends on "algum dos sócios" meaning one member, and on the
  shares not being held jointly; general anti-abuse rules are not considered. It may be a deliberate difference.
* `habitacao_secundaria_caduca`: CIMT 11 n.º 8 b) withdraws the benefit when the property is not used as "habitação
  própria e permanente" within six months, and the chapeau applies it also to CIMT 17 n.º 1 c), the table for housing
  that is not own permanent housing. Read literally, every such purchase loses the table after six months. Limiting
  b) to the benefits that require own permanent housing avoids this and is the sensible reading.
* `isencoes_sem_regime`: none of the lists of CIMT 10 n.ºs 6 to 9, in any of the versions in the text, includes the
  exemptions of CIMT 6 m) and CIMT 8 n.º 1. The general rule of n.º 1 (recognition on request) still applies; what is
  missing is whether they are automatic or prior, and who decides. The exemptions themselves are not affected. As the
  DB text mixes versions of this article, an omission in the text itself cannot be fully excluded.

## Left out
Purely internal or formal rules: CIMI 69 n.º 3 (posts that may be held together), 74 n.º 5 (oath), 76 n.ºs 10 and
11 a), 130 n.ºs 1 and 2 (which office gives information), CIMT 10 n.ºs 4, 5, 9 (second) and 11 (hearings, competent office).
-/

namespace Law.Acts.DL_287_2003.P002

open Law.Prazos (addMonths)

/-- `acto` takes place no later than `n` days after `inicio`. -/
def dentroDias (inicio : Date) (n : Nat) (acto : Date) : Bool := decide (acto.toDays ≤ inicio.toDays + n)

/-- `acto` takes place no later than the day corresponding to `inicio`, `k` months later. -/
def dentroMeses (inicio : Date) (k : Nat) (acto : Date) : Bool := decide (acto ≤ addMonths inicio k)

/-- The difference between `a` and `b` is more than `pct` per cent of `base`. -/
def excede (pct base a b : Nat) : Bool := decide (pct * base < 100 * ((a - b) + (b - a)))

/-! ## CIMI 69 — impediments of the valuers -/

/-- Tie between the valuer and another person. `recta`: ascendant or descendant, by blood or (`afim`) by affinity. -/
inductive Vinculo
  | recta (afim : Bool)
  | colateral (grau : Nat) (afim : Bool)
  | conjuge
  | nenhum
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 69 n.º 1 (vigor 1900-01-01). Ties that bar a valuer when that person has an
interest in the property: direct line, and collateral line up to the 4th degree. -/
def vinculoImpede69 : Vinculo → Bool
  | .recta _ => true
  | .colateral g _ => decide (g ≤ 4)
  | .conjuge | .nenhum => false

/-- Source: DL 287/2003 [anexo] art. 69 n.º 1 (vigor 1900-01-01). Whether a valuer (of any kind; also the members
named by the câmara, by CIMI 76 n.º 12) is barred from valuing a property: his own, one in which an entity that he
manages or works for has an interest of any kind, or one in which a relative (`interessados`) has an interest. -/
def impedido69 (predioProprio interessaEntidadeOndeAdministraOuColabora : Bool) (interessados : List Vinculo) : Bool :=
  predioProprio || interessaEntidadeOndeAdministraOuColabora || interessados.any vinculoImpede69

/-- Source: DL 287/2003 [anexo] art. 69 n.º 2 (vigor 1900-01-01). A valuation made by a barred valuer is annulled, of
the administration's own motion or at the request of those concerned. -/
def avaliacaoAnulavel69 (interveio impedido : Bool) : Bool := interveio && impedido

/-- Source: DL 287/2003 [anexo] art. 69 n.º 4 (vigor 1900-01-01). Ties that stop a regional valuer from sitting in a
commission with the other person: ascendant, descendant, sibling (2nd degree), uncle, aunt, nephew or niece (3rd
degree), and relatives by affinity of the same degrees. -/
def vinculoImpedeComissao69 : Vinculo → Bool
  | .recta _ => true
  | .colateral g _ => decide (g ≤ 3)
  | .conjuge | .nenhum => false

/-- The two lists of CIMI 69 differ exactly in the 4th collateral degree (cousins, great-uncles): they may sit
together, but may not value each other's property. -/
theorem vinculos69_diferem (v : Vinculo) :
    vinculoImpede69 v ≠ vinculoImpedeComissao69 v ↔ ∃ a, v = .colateral 4 a := by
  cases v with
  | colateral g a =>
    simp only [vinculoImpede69, vinculoImpedeComissao69, ne_eq, decide_eq_decide, Vinculo.colateral.injEq]
    constructor
    · intro h; exact ⟨a, by omega, rfl⟩
    · rintro ⟨_, h, _⟩; omega
  | _ => simp [vinculoImpede69, vinculoImpedeComissao69]

/-! ## CIMI 71, 73, 74 — complaints against general valuations of rural property -/

/-- Source: DL 287/2003 [anexo] art. 71 n.º 1 (vigor 1900-01-01). Lawful length in days of the complaint period: 30,
or more, up to 60 in total, if extended by the director of finance because the circumstances justify it. -/
def duracaoReclamacao71 (prorrogadoPeloDirector circunstanciasJustificam : Bool) (dias : Nat) : Bool :=
  if prorrogadoPeloDirector then circunstanciasJustificam && decide (30 < dias ∧ dias ≤ 60) else decide (dias = 30)

/-- Source: DL 287/2003 [anexo] art. 71 n.º 2 (vigor 1900-01-01). The place and period must be advertised, by notices
(editais) and other adequate means, at least 10 days before the results are open to those concerned. -/
def publicitacao71 (porEditais porOutrosMeiosAdequados : Bool) (publicado abertura : Date) : Bool :=
  porEditais && porOutrosMeiosAdequados && decide (publicado.toDays + 10 ≤ abertura.toDays)

/-- Source: DL 287/2003 [anexo] art. 71 n.º 3 (vigor 1900-01-01). Whether a complaint against the area of a rural
property is accepted. Only in municipalities without cadastre is there a filter: the difference must be more than
10 %, unless the area is proved by cartographic support under the owner's responsibility. -/
def reclamacaoArea71 (municipioComCadastro suporteCartografico : Bool) (areaPerito areaContestada : Nat) : Bool :=
  municipioComCadastro || suporteCartografico || excede 10 areaPerito areaPerito areaContestada

/-- When the contested area is below the valuer's, taking the percentage on the contested area accepts every
complaint that the other base accepts. -/
theorem excede_leituras (pct p c : Nat) (h : c ≤ p) (hp : excede pct p p c = true) : excede pct c p c = true := by
  simp only [excede, decide_eq_true_eq] at *
  exact Nat.lt_of_le_of_lt (Nat.mul_le_mul_left pct h) hp

/-- ... and strictly more: 1000 m² found, 905 m² claimed, is 9,5 % of the first and more than 10 % of the second. -/
theorem excede_exemplo : excede 10 1000 1000 905 = false ∧ excede 10 905 1000 905 = true := by decide

/-- Type of base of the valuation in the municipality or zone. -/
inductive BaseAvaliacao
  | cadastral | cadastroDiferido | naoCadastral
  deriving DecidableEq

/-- Grounds of complaint separated by CIMI 73 and 74. -/
inductive Fundamento73
  /-- wrong designation of persons, addresses, or description of the property (73 n.º 1). -/
  | designacaoMoradaDescricao
  /-- area, quality and class of the parcels (74 n.º 1). -/
  | areaQualidadeClasseParcelas
  /-- elements on which the valuation of property of CIMI 28 was based (74 n.º 1). -/
  | elementosPrediosArt28
  /-- total area of the property (74 n.º 2). -/
  | areaTotalPredio
  deriving DecidableEq

inductive Seguimento73
  | decisaoChefeFinancas | segundaAvaliacaoPorComissao
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 73 n.º 1 (vigor 1900-01-01), art. 74 n.ºs 1 e 2 (vigor 1900-01-01). What happens
to a complaint, by ground. The total area is a ground for a second valuation only in zones of deferred cadastre and
in municipalities valued without cadastre; elsewhere these articles give it no path (`none`). -/
def seguimento73 (b : BaseAvaliacao) : Fundamento73 → Option Seguimento73
  | .designacaoMoradaDescricao => some .decisaoChefeFinancas
  | .areaQualidadeClasseParcelas | .elementosPrediosArt28 => some .segundaAvaliacaoPorComissao
  | .areaTotalPredio => if b = .cadastral then none else some .segundaAvaliacaoPorComissao

/-- Source: DL 287/2003 [anexo] art. 73 n.ºs 2 e 3 (vigor 1900-01-01). When the head of finance finds omitted property
he has it valued; the result is notified and the taxpayer may complain within 30 days of the notification. -/
def reclamacaoOmisso73 (predioOmissoAvaliado : Bool) (notificacao reclamacao : Date) : Bool :=
  predioOmissoAvaliado && dentroDias notificacao 30 reclamacao

/-- Members of a valuation commission. -/
inductive Membro
  | peritoRegionalPresidente | peritoRegional | vogalCamara | sujeitoPassivoOuRepresentante
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 74 n.º 1 (vigor 1900-01-01). Commission of the second valuation: two regional
valuers appointed by the director of finance, one of whom presides, and the taxpayer or his representative. CIMI 75
n.º 2 uses the same commission for the second direct valuation. -/
def comissao74 : List Membro := [.peritoRegionalPresidente, .peritoRegional, .sujeitoPassivoOuRepresentante]

/-- Source: DL 287/2003 [anexo] art. 74 n.º 3 (vigor 1900-01-01). Result of the second valuation: the president has
only a casting vote and must adopt one of the two reports. -/
def resultado74 (laudoPerito laudoSujeitoPassivo : Cents) (presidenteSegueOPerito : Bool) : Cents :=
  if laudoPerito = laudoSujeitoPassivo then laudoPerito
  else if presidenteSegueOPerito then laudoPerito else laudoSujeitoPassivo

/-- Source: DL 287/2003 [anexo] art. 74 n.º 4 (vigor 1900-01-01). The taxpayer's representative must be named in
writing to the head of finance at least 10 days before the date set for the valuation. -/
def indicacaoRepresentante74 (porEscrito : Bool) (comunicacao avaliacao : Date) : Bool :=
  porEscrito && decide (comunicacao.toDays + 10 ≤ avaliacao.toDays)

/-- What follows from the presence or absence of the taxpayer on the day of the valuation. -/
inductive Desfecho
  | prossegue | adiamento | primeiraAvaliacaoDefinitiva
  /-- the head of finance appoints a regional valuer as representative (75 n.º 5). -/
  | prosseguePeritoNomeado
  /-- no paragraph states the consequence. -/
  | semRegraExpressa
  deriving DecidableEq

/-- The absence of day `falta` was justified within 8 days. -/
def justificadaEm8Dias (falta : Date) (justificacao : Option Date) : Bool :=
  match justificacao with
  | some j => dentroDias falta 8 j
  | none => false

/-- Source: DL 287/2003 [anexo] art. 74 n.º 6 (vigor 1900-01-01). Absence of the taxpayer or his representative makes
the first valuation final, unless justified within 8 days; then a single postponement is allowed. -/
def desfecho74 (compareceu : Bool) (dia : Date) (justificacao : Option Date) (jaHouveAdiamento : Bool) : Desfecho :=
  if compareceu then .prossegue
  else if justificadaEm8Dias dia justificacao && !jaHouveAdiamento then .adiamento
  else .primeiraAvaliacaoDefinitiva

/-! ## CIMI 75 — second direct valuation of rural property -/

/-- Source: DL 287/2003 [anexo] art. 75 n.º 1 (vigor 2012-01-01). The taxpayer may request, and the head of finance
promote, a second valuation if he disagrees with the first, within 30 days of the taxpayer's notification. -/
def segundaAvaliacao75 (naoConcorda : Bool) (notificacaoSujeitoPassivo pedido : Date) : Bool :=
  naoConcorda && dentroDias notificacaoSujeitoPassivo 30 pedido

/-- Who started the second valuation. -/
inductive Iniciativa75
  | sujeitoPassivo | chefeFinancas
  deriving DecidableEq

/-- What the taxpayer communicated in a valuation promoted by the head of finance. -/
inductive Comunicacao75
  | integraEmPessoa | indicaRepresentante
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 75 n.º 4 (vigor 2012-01-01). The communication counts only if made within 20 days
of the notification; otherwise it is as if there were none. -/
def comunicacao75 (notificacao : Date) (c : Option (Comunicacao75 × Date)) : Option Comunicacao75 :=
  match c with
  | some (x, d) => if dentroDias notificacao 20 d then some x else none
  | none => none

/-- Source: DL 287/2003 [anexo] art. 75 n.ºs 3, 5 e 6 (vigor 2012-01-01). Absence in the second valuation. Requested by
the taxpayer: the first result becomes final unless the absence is justified within 8 days (one postponement).
Promoted by the head of finance: without a timely communication, or if the named representative is absent, the head of
finance appoints a regional valuer; a justified absence also gives one postponement (n.º 6). -/
def desfecho75 (i : Iniciativa75) (comunicada : Option Comunicacao75) (compareceu : Bool) (dia : Date)
    (justificacao : Option Date) (jaHouveAdiamento : Bool) : Desfecho :=
  match i with
  | .sujeitoPassivo => desfecho74 compareceu dia justificacao jaHouveAdiamento
  | .chefeFinancas =>
    match comunicada with
    | none => .prosseguePeritoNomeado
    | some c =>
      if compareceu then .prossegue
      else if justificadaEm8Dias dia justificacao && !jaHouveAdiamento then .adiamento
      else if c = .indicaRepresentante then .prosseguePeritoNomeado else .semRegraExpressa

/-- No paragraph makes the first result final in a valuation promoted by the head of finance (reading the "parte final
do n.º 3" of n.º 6 as the postponement only; the case `semRegraExpressa` stays open), and none lets a valuation requested
by the taxpayer go on with an appointed valuer in his place. -/
theorem desfecho75_assimetria (c : Option Comunicacao75) (p a : Bool) (d : Date) (j : Option Date) :
    desfecho75 .chefeFinancas c p d j a ≠ .primeiraAvaliacaoDefinitiva ∧
    desfecho75 .sujeitoPassivo c p d j a ≠ .prosseguePeritoNomeado := by
  constructor
  · simp only [desfecho75]; split
    · decide
    · repeat' split
      all_goals decide
  · simp only [desfecho75, desfecho74]; repeat' split
    all_goals decide

/-- Source: DL 287/2003 [anexo] art. 75 n.º 7 (vigor 2012-01-01). The costs of a second valuation requested by the
taxpayer are reimbursed by him if the value stays the same or goes up. -/
def despesas75 (i : Iniciativa75) (vptPrimeira vptSegunda despesas : Cents) : Cents :=
  if i = .sujeitoPassivo ∧ vptPrimeira ≤ vptSegunda then despesas else 0

/-! ## CIMI 76 — second valuation of urban property -/

inductive Requerente76
  | sujeitoPassivo | camaraMunicipal | autoridadeTributaria | alienante
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 76 n.ºs 1, 6 e 8 (vigor 2022-06-28). Who can ask for or promote a second
valuation, within 30 days of the notification of the taxpayer (for the seller, of his own notification). The seller
can only when the valuation was made for omission in the matrix or after an onerous transfer and he has a tax
interest. A request under n.º 3 must state its grounds. -/
def segundaAvaliacao76 (r : Requerente76) (porOmissao aposTransmissaoOnerosa alienanteInteressado : Bool)
    (naoConcorda pedidoNosTermosDoN3 fundamentado : Bool) (notificacao pedido : Date) : Bool :=
  naoConcorda && dentroDias notificacao 30 pedido && (!pedidoNosTermosDoN3 || fundamentado) &&
  (r != .alienante || ((porOmissao || aposTransmissaoOnerosa) && alienanteInteressado))

/-- Source: DL 287/2003 [anexo] art. 76 n.ºs 2 e 11 b) e c) (vigor 2022-06-28). Composition of the commission on day
`hoje`: regional valuer (presides), member named by the câmara, taxpayer. If the câmara has not named its member for
more than 20 days after being asked, or its member does not attend, a regional valuer takes the place. `none`: still
waiting for the câmara. -/
def comissao76 (pedidoACamara hoje : Date) (nomeacao : Option Date) (vogalCompareceu : Bool) : Option (List Membro) :=
  let nomeadoATempo := match nomeacao with
    | some d => dentroDias pedidoACamara 20 d
    | none => false
  if nomeadoATempo then
    some [.peritoRegionalPresidente, if vogalCompareceu then .vogalCamara else .peritoRegional,
      .sujeitoPassivoOuRepresentante]
  else if dentroDias pedidoACamara 20 hoje then none
  else some comissao74

/-- Source: DL 287/2003 [anexo] art. 76 n.º 5 (vigor 2022-06-28). The VPT is distorted when it is more than 15 % above
the normal market value, or when it is more than 15 % below and the property has features that set it apart from the
normal standard of the zone (sumptuousness, unusual areas, architecture). -/
def distorcido76 (vpt valorMercado : Cents) (caracteristicasDiferenciadoras : Bool) : Bool :=
  decide (115 * valorMercado < 100 * vpt) ||
  (caracteristicasDiferenciadoras && decide (100 * vpt < 85 * valorMercado))

/-- An undervaluation of any size is never a distortion when the property has no special features, so n.º 3 cannot be
used to raise it to the market value; an overvaluation above 15 % needs no such features. -/
theorem distorcido76_assimetria (vpt vm : Cents) (h : 0 ≤ vm) (hb : vpt ≤ vm) : distorcido76 vpt vm false = false := by
  simp only [distorcido76, Bool.false_and, Bool.or_false, decide_eq_false_iff_not, Cents] at *; omega

inductive Especie76
  | edificacao | terrenoConstrucao | terrenoArt46n4
  deriving DecidableEq

inductive Metodo76
  /-- CIMI 38 and following. -/
  | formulaArt38
  /-- CIMI 46 n.º 2: added cost of the value of the land. -/
  | custoAdicionado
  | comparativoMercado
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 76 n.ºs 2 e 3 (vigor 2022-06-28). Method of the second valuation: CIMI 38 and
following, or, if the resulting VPT is distorted, CIMI 46 n.º 2 for buildings and the comparison of market values for
building land and the land of CIMI 46 n.º 4. The decision must then state its grounds. -/
def metodo76 (e : Especie76) (vptArt38 valorMercado : Cents) (caracteristicasDiferenciadoras : Bool) : Metodo76 :=
  if distorcido76 vptArt38 valorMercado caracteristicasDiferenciadoras then
    if e = .edificacao then .custoAdicionado else .comparativoMercado
  else .formulaArt38

/-- Source: DL 287/2003 [anexo] art. 76 n.º 4 (vigor 2022-06-28). Initial fee owed by the person who requests a second
valuation under n.º 3: fixed between 7,5 and 30 unidades de conta (`uc`, in cents) according to complexity. Outside
n.º 3 this paragraph sets no fee. -/
def taxaInicial76 (pedidoNosTermosDoN3 : Bool) (uc taxa : Cents) : Bool :=
  if pedidoNosTermosDoN3 then decide (15 * uc ≤ 2 * taxa ∧ taxa ≤ 30 * uc) else decide (taxa = 0)

/-- Source: DL 287/2003 [anexo] art. 76 n.º 7 (vigor 2022-06-28). CIMI 74 n.ºs 3 to 6 and 75 n.ºs 4 to 7 apply: absence
when the second valuation was asked for by the taxpayer (74 n.º 6) or promoted by the administration (75 n.ºs 4 to
6). The costs follow `despesas75` and the casting vote `resultado74`. -/
def desfecho76 (requeridaPeloSujeitoPassivo : Bool) (comunicada : Option Comunicacao75) (compareceu : Bool)
    (dia : Date) (justificacao : Option Date) (jaHouveAdiamento : Bool) : Desfecho :=
  desfecho75 (if requeridaPeloSujeitoPassivo then .sujeitoPassivo else .chefeFinancas) comunicada compareceu dia
    justificacao jaHouveAdiamento

/-- Source: DL 287/2003 [anexo] art. 76 n.º 9 (vigor 2022-06-28). When seller and buyer both take part, the presiding
regional valuer votes and, in a tie, has the deciding vote. `outros` are the votes of the other members on a proposal. -/
def aprovado76 (presidente : Bool) (outros : List Bool) : Bool :=
  let votos := presidente :: outros
  let favor := votos.count true
  let contra := votos.count false
  if contra < favor then true else if favor < contra then false else presidente

/-- With the member of the câmara, the seller and the buyer, the president prevails as soon as one of them agrees. -/
theorem presidente76_com_um_aliado (p v a b : Bool) (h : v = p ∨ a = p ∨ b = p) : aprovado76 p [v, a, b] = p := by
  revert p v a b; decide

/-- Source: DL 287/2003 [anexo] art. 76 n.º 13 (vigor 2022-06-28). A single representative must be named when more than
one co-owner asks for a second valuation, or when, after successive transfers during a valuation, more than one
seller or buyer complains. -/
def representanteUnico76 (comproprietariosRequerentes alienantesReclamantes adquirentesReclamantes : Nat)
    (transmissoesSucessivas : Bool) : Bool :=
  decide (1 < comproprietariosRequerentes) ||
  (transmissoesSucessivas && decide (1 < alienantesReclamantes ∨ 1 < adquirentesReclamantes))

/-- Source: DL 287/2003 [anexo] art. 76 n.º 14 (vigor 2022-06-28). Who pays the member of the câmara (`true`: the
câmara) and the representative of the taxpayer (`false`: the taxpayer); nothing is said here on the valuers. -/
def remuneracaoACargoDaCamara76 : Membro → Option Bool
  | .vogalCamara => some true
  | .sujeitoPassivoOuRepresentante => some false
  | _ => none

/-! ## CIMI 105, 111 — deadlines of the services -/

/-- Where each copy of the monthly list of changes goes. -/
inductive Destino105
  | direccaoGeralDosImpostos | institutoGeograficoPortugues | arquivoServicoFinancas
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 105 n.ºs 1 e 2 (vigor 1900-01-01). Last day to send the list of changes made to the
cadastral matrices in month `mes`: the 15th of the following month. -/
def prazoRelacao105 (ano mes : Nat) : Date := if mes = 12 then ⟨ano + 1, 1, 15⟩ else ⟨ano, mes + 1, 15⟩

/-- Source: DL 287/2003 [anexo] art. 105 n.ºs 1, 2 e 3 (vigor 1900-01-01). The list is made every month in triplicate
for each matrix: two copies are sent to the tax directorate, one of which goes on to the geographic institute, and
the third is kept by the finance office. -/
def exemplares105 : List Destino105 :=
  [.direccaoGeralDosImpostos, .institutoGeograficoPortugues, .arquivoServicoFinancas]

/-- Source: DL 287/2003 [anexo] art. 111 n.ºs 1 e 2 (vigor 1900-01-01). The check that the declarations of CIMI 110
cover every urban property of the parish must end within 60 days of the end of the period to deliver them. -/
def verificacao111 (fimPrazoDeclaracoes conclusao : Date) : Bool := dentroDias fimPrazoDeclaracoes 60 conclusao

/-- Source: DL 287/2003 [anexo] art. 111 n.º 3 (vigor 1900-01-01). The finance office fills in and signs the forms of
the properties for which the taxpayer delivered no declaration. `(predio, declarado)`. -/
def preenchimentoOficioso111 (predios : List (Nat × Bool)) : List Nat :=
  (predios.filter (fun p => !p.2)).map (·.1)

/-! ## CIMI 115, 116, 118 — review, lapse and suspension of the assessment -/

/-- Facts about an IMI assessment relevant to CIMI 115. -/
structure Liquidacao115 where
  /-- the matrices were updated late. -/
  atrasoNaActualizacaoDasMatrizes : Bool
  valorDiversoDoDevido : Bool
  emNomeDeOutrem : Bool
  pago : Bool
  novaAvaliacao : Bool
  erroComColectaDiferente : Bool
  isencaoDevidaNaoConsiderada : Bool

/-- Source: DL 287/2003 [anexo] art. 115 n.º 1 a) a d) (vigor 1900-01-01). Whether the assessment is reviewed of the
administration's own motion (besides LGT 78). An assessment in another person's name through late updating is
reviewed only if not yet paid. The finance office of the place of the property is competent (n.º 2). -/
def revisaoOficiosa115 (l : Liquidacao115) : Bool :=
  (l.atrasoNaActualizacaoDasMatrizes && (l.valorDiversoDoDevido || (l.emNomeDeOutrem && !l.pago))) ||
  l.novaAvaliacao || l.erroComColectaDiferente || l.isencaoDevidaNaoConsiderada

/-- Source: DL 287/2003 [anexo] art. 115 n.º 3 (vigor 1900-01-01). Amount annulled after a review: nothing when the tax
to be returned is below 10 €. -/
def anulacao115 (l : Liquidacao115) (aRestituir : Cents) : Cents :=
  if revisaoOficiosa115 l ∧ 1000 ≤ aRestituir then aRestituir else 0

/-- Source: DL 287/2003 [anexo] art. 116 n.º 1 (vigor 1900-01-01). Exemption whose conditions ceased in year `cessacao`
without the declaration of CIMI 13 n.º 1 g) (CIMI 113 n.º 5): the tax of year `ano` can be assessed if the benefit was
wrongly enjoyed in it, up to the eighth year after `cessacao`. The limit is read as one on the years assessed. In all
other cases LGT 45 and 46 apply. -/
def anoLiquidavel116 (gozouIndevidamente : Nat → Bool) (cessacao ano : Nat) : Bool :=
  gozouIndevidamente ano && decide (ano ≤ cessacao + 8)

/-- Source: DL 287/2003 [anexo] art. 116 n.º 1 (vigor 1900-01-01). Other reading: all the years wrongly enjoyed, but
only if the assessment is made (`anoDaLiquidacao`) up to the eighth year after `cessacao`. -/
def anoLiquidavel116Data (gozouIndevidamente : Nat → Bool) (cessacao anoDaLiquidacao ano : Nat) : Bool :=
  gozouIndevidamente ano && decide (anoDaLiquidacao ≤ cessacao + 8)

/-- For a past year, the two readings of the eight years differ exactly when the assessment is made after the eighth
year and concerns a year up to it: the first reading sets no time limit for assessing those years. -/
theorem caducidade116_leituras (g : Nat → Bool) (c z a : Nat) (h : a ≤ z) :
    anoLiquidavel116 g c a ≠ anoLiquidavel116Data g c z a ↔ g a = true ∧ a ≤ c + 8 ∧ c + 8 < z := by
  cases hg : g a <;> simp only [anoLiquidavel116, anoLiquidavel116Data, hg, Bool.false_and, Bool.true_and, ne_eq,
    decide_eq_decide]
  · simp
  · simp only [true_and]; omega

/-- Source: DL 287/2003 [anexo] art. 116 n.º 2 (vigor 1900-01-01). Year from which the period to assess runs: in the
case of CIMI 9 n.º 2 (now revoked), the year in which the property is put to a different use; otherwise the year of
the tax. -/
def inicioCaducidade116 (casoDoArt9n2 : Bool) (anoDoImposto anoDeDiferenteUtilizacao : Nat) : Nat :=
  if casoDoArt9n2 then anoDeDiferenteUtilizacao else anoDoImposto

/-- Source: DL 287/2003 [anexo] art. 118 n.º 1 (vigor 2017-01-01). The assessment is suspended until 30 days have passed
since the notification of the first valuation and, if a second one was requested, until its result is final. A
judicial challenge does not suspend. `segundaDefinitiva`: `none` if no second valuation was requested. -/
def suspensa118n1 (notificacaoPrimeira hoje : Date) (segundaDefinitiva : Option Bool) (impugnacaoJudicial : Bool) :
    Bool :=
  !impugnacaoJudicial && (dentroDias notificacaoPrimeira 30 hoje || segundaDefinitiva == some false)

/-- Source: DL 287/2003 [anexo] art. 118 n.º 2 a) (vigor 2017-01-01). Suspension while a request for the exemption of EBF
46 for own permanent housing is undecided, if made in time and the VPT is below the limit of that article. -/
def suspensa118n2a (pedidoPorDecidir habitacaoPropriaPermanente requeridoNoPrazo : Bool) (vpt limite46 : Cents) :
    Bool :=
  pedidoPorDecidir && habitacaoPropriaPermanente && requeridoNoPrazo && decide (vpt < limite46)

/-- Source: DL 287/2003 [anexo] art. 118 n.º 2 b) (vigor 2017-01-01). Suspension while a request under CIMI 11-A n.º 9
(taxpayer living in a home, a health institution or with relatives) is undecided, if the proof was made in time. -/
def suspensa118n2b (pedidoPorDecidir provaNoPrazo : Bool) : Bool := pedidoPorDecidir && provaNoPrazo

/-- Source: DL 287/2003 [anexo] art. 118 n.º 2 a) (vigor 2017-01-01). If the request is refused, the tax is paid in the
periods of CIMI 120 n.ºs 2 to 5, without any charges when the refusal is not attributable to the taxpayer. -/
def encargos118 (indeferimentoImputavelAoSujeitoPassivo : Bool) (encargos : Cents) : Cents :=
  if indeferimentoImputavelAoSujeitoPassivo then encargos else 0

/-- Source: DL 287/2003 [anexo] art. 118 n.º 3 (vigor 2017-01-01). Onerous acquisition of property for own permanent
housing: the assessment is suspended until the end of the period to occupy it in EBF 46 n.º 1 (six months after the
acquisition), when the VPT is below the limit of that article. -/
def suspensa118n3 (aquisicaoOnerosa habitacaoPropriaPermanente : Bool) (aquisicao hoje : Date) (vpt limite46 : Cents) :
    Bool :=
  aquisicaoOnerosa && habitacaoPropriaPermanente && dentroMeses aquisicao 6 hoje && decide (vpt < limite46)

/-- Value condition of EBF 46 n.º 5 (the exemption as a whole is in `Law.EBF.Beneficios`): the VPT does not exceed the
limit, 125 000 €. -/
def valorIsento46 (vpt limite46 : Cents) : Bool := decide (vpt ≤ limite46)

/-- With every other condition met, the value qualifies for the exemption and yet neither suspension applies exactly
when the VPT equals the limit. VPTs are multiples of 10 € (CIMI 38 n.º 2), so 125 000 € does occur. -/
theorem limite118_lacuna (aq hoje : Date) (h : dentroMeses aq 6 hoje = true) (vpt lim : Cents) :
    (valorIsento46 vpt lim = true ∧ suspensa118n2a true true true vpt lim = false ∧
      suspensa118n3 true true aq hoje vpt lim = false) ↔ vpt = lim := by
  simp only [valorIsento46, suspensa118n2a, suspensa118n3, h, Bool.and_self, Bool.true_and, decide_eq_true_eq,
    decide_eq_false_iff_not, and_self]
  simp only [Cents] at *; omega

/-! ## CIMI 125 — water, energy and telecommunications -/

inductive Distribuidora125
  | agua | energia | telecomunicacoesFixas
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 125 n.º 1 (vigor 2023-10-07). Last day to report the contracts with final
customers, and their changes, of quarter `t` (1 to 4) of year `ano`: 15 April, 15 July, 15 October, 15 January. -/
def prazo125 (ano : Nat) (t : Nat) : Date :=
  if t = 1 then ⟨ano, 4, 15⟩ else if t = 2 then ⟨ano, 7, 15⟩ else if t = 3 then ⟨ano, 10, 15⟩ else ⟨ano + 1, 1, 15⟩

/-- Source: DL 287/2003 [anexo] art. 125 n.º 2 (vigor 2023-10-07). The report must give the tax number of the customer
and the matrix article of the urban property or, if the property is not identified, the georeferenced place. -/
def comunicacaoCompleta125 (identificacaoFiscal artigoMatricial predioNaoIdentificado localGeorreferenciado : Bool) :
    Bool :=
  identificacaoFiscal && (artigoMatricial || (predioNaoIdentificado && localGeorreferenciado))

/-- Source: DL 287/2003 [anexo] art. 125 n.º 3 (vigor 2023-10-07). Who must also send, in the same report, the list of
urban properties or units without consumption or with low consumption, identified by matrix article: water and energy
companies, not telecommunications. -/
def listaConsumosBaixos125 : Distribuidora125 → Bool
  | .agua | .energia => true
  | .telecomunicacoesFixas => false

/-! ## CIMI 130, 131 — complaints against the matrix -/

/-- Grounds listed in CIMI 130 n.º 3, with the areas needed for alínea n). The list is introduced by "nomeadamente",
so any other error is also a ground. -/
inductive Fundamento130
  | a_valorDesactualizado | b_indevidaInclusao | c_erroPessoasOuDescricao | d_erroTranscricao
  | e_duplicacaoOuOmissao | f_isencaoNaoAverbada | g_alteracaoComposicao | h_valorNaoDiscriminado
  | i_propriedadeHorizontal | j_representacaoTopografica | l_mapasParcelares | m_erroActualizacaoValores
  | n_areas (rustico : Bool) (areaPerito areaContestada : Nat)
  | outraIncorreccao

/-- Source: DL 287/2003 [anexo] art. 130 n.º 3 a) a n) (vigor 2016-03-31). Grounds on which the taxpayer, the câmara or
the junta de freguesia can complain at any time. Wrong areas are a ground only if the difference exceeds 10 % (rural)
or 5 % (urban). The alteration of the value itself is subject to `esperaDirecta130` and `esperaGeral130`. -/
def fundamentoAtendivel130 : Fundamento130 → Bool
  | .n_areas rustico p c => excede (if rustico then 10 else 5) p p c
  | _ => true

/-- Source: DL 287/2003 [anexo] art. 130 n.º 4 (vigor 2016-03-31). A VPT resulting from a direct valuation can be
altered as out of date only by a valuation made once three years have passed ("decorridos": after the corresponding
day) since `marco`: the date of the request, of the official registration or of the update of the property in the matrix. -/
def esperaDirecta130 (marco hoje : Date) : Bool := decide (addMonths marco 36 < hoje)

/-- Source: DL 287/2003 [anexo] art. 130 n.º 9 (vigor 2016-03-31). A VPT resulting from a general valuation can be
altered as out of date only by valuation, from the third year after that in which it took effect for IMI. -/
def esperaGeral130 (anoEntradaEmVigor anoActual : Nat) : Bool := decide (anoEntradaEmVigor + 3 ≤ anoActual)

/-- Source: DL 287/2003 [anexo] art. 130 n.º 5 (vigor 2016-03-31). The head of the finance office can correct any error
at any time, except those changing a VPT from a direct valuation because it is out of date, where he must also wait
for the period of n.º 4. -/
def rectificacaoOficiosa130 (valorDesactualizado alteraVptDeAvaliacaoDirecta : Bool) (marco hoje : Date) : Bool :=
  !(valorDesactualizado && alteraVptDeAvaliacaoDirecta) || esperaDirecta130 marco hoje

/-- Who complains after a disaster. -/
inductive ReclamanteSinistro130
  | sujeitoPassivo | juntaDeFreguesia | camaraMunicipal
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 130 n.ºs 6 e 7 (vigor 2016-03-31). Disasters that destroy property wholly or in
part: the taxpayer may ask for the removal of the property from the matrix or the reduction of its VPT; the junta or
the câmara may complain collectively when a parish or municipality is significantly affected. -/
def reclamacaoSinistro130 (destroiNoTodoOuEmParte afectaSignificativamenteFreguesiaOuMunicipio : Bool) :
    ReclamanteSinistro130 → Bool
  | .sujeitoPassivo => destroiNoTodoOuEmParte
  | .juntaDeFreguesia | .camaraMunicipal => afectaSignificativamenteFreguesiaOuMunicipio

/-- Source: DL 287/2003 [anexo] art. 130 n.º 8 (vigor 2016-03-31). Whether the assessment for year `anoDoImposto` is the
one in which a complaint or correction takes effect: only that of the year of the request or of the correction. -/
def produzEfeito130 (pedidoOuRectificacao : Date) (anoDoImposto : Nat) : Bool :=
  anoDoImposto == pedidoOuRectificacao.y

/-- Source: DL 287/2003 [anexo] art. 131 (vigor 1900-01-01). The head of finance of the place of the property decides
the complaints of CIMI 130 within 90 days, or 180 when the ground is an exaggerated VPT. -/
def decisaoTempestiva131 (fundamentoValorExagerado : Bool) (reclamacao decisao : Date) : Bool :=
  dentroDias reclamacao (if fundamentoValorExagerado then 180 else 90) decisao

/-! ## CIMI 134, 135, 135-M -/

/-- Source: DL 287/2003 [anexo] art. 134 n.ºs 1 e 2 (vigor 1900-01-01). A second valuation must be finished within 180
days of the entry of the request. If it is not finished by then, the taxpayer must be told why and given a
foreseeable date: `true` when that duty exists on day `hoje`. -/
def deverDeInformar134 (entradaDoPedido hoje : Date) (conclusao : Option Date) : Bool :=
  match conclusao with
  | some c => !dentroDias entradaDoPedido 180 c
  | none => !dentroDias entradaDoPedido 180 hoje

/-- Who is notified of the valuation of a building in horizontal property. -/
inductive Notificado135
  | administrador | condomino (fraccao : Nat)
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo] art. 135 (vigor 1900-01-01). The result is notified to the administrator if there is
one; otherwise to each owner for his own unit. -/
def notificados135 (haAdministrador : Bool) (fraccoes : List Nat) : List Notificado135 :=
  if haAdministrador then [.administrador] else fraccoes.map .condomino

/-- Source: DL 287/2003 [anexo] art. 135 (vigor 1900-01-01). Those notified may request a second valuation within 30 days. -/
def segundaAvaliacao135 (notificacao pedido : Date) : Bool := dentroDias notificacao 30 pedido

/-- Source: DL 287/2003 [anexo] art. 135-M n.º 1 (vigor 1900-01-01). The options of CIMI 135-D (couples) and 135-E
(undivided estates) for the additional to IMI can be made or changed, with their effects, within 120 days of the end
of the period for voluntary payment. -/
def correccaoOpcao135M (fimPagamentoVoluntario declaracao : Date) : Bool := dentroDias fimPagamentoVoluntario 120 declaracao

/-- Source: DL 287/2003 [anexo] art. 135-M n.º 2 (vigor 1900-01-01). Last day to complain, to challenge in court or to ask
for a review: the late declaration cannot extend it, so it is at most the day that would apply without it. -/
def termoReacao135M (termoSemDeclaracao termoContadoDaDeclaracao : Date) : Date :=
  if termoContadoDaDeclaracao ≤ termoSemDeclaracao then termoContadoDaDeclaracao else termoSemDeclaracao

/-- With payment in September (CIMI 135-H n.º 1), the options can be corrected until 28 January of the next year, in
every year from 2017 to 2060. -/
theorem correccao135M_28_janeiro :
    ∀ k, k < 44 → Date.addDays ⟨2017 + k, 9, 30⟩ 120 = ⟨2018 + k, 1, 28⟩ := by decide

/-! ## CIMT 2 — objective scope -/

/-- A company for CIMT 2 n.º 2 d), after the acquisition, redemption of shares or other fact. -/
structure Sociedade where
  /-- em nome coletivo, em comandita simples, por quotas or anónima. -/
  tipoAbrangido : Bool
  /-- company of RCBE 4 f) (shares admitted to trading on a regulated market). -/
  excluidaPeloN7 : Bool
  imoveisBalanco : Cents
  imoveisVpt : Cents
  outrosActivos : Cents
  /-- the property is not directly used in an agricultural, industrial or commercial activity other than the buying
  and selling of property. -/
  imoveisNaoAfectosAActividade : Bool
  capital : Nat
  quotasProprias : Nat
  /-- the largest share of one member. -/
  maiorSocio : Nat
  /-- the members have been reduced to two, married or in a união de facto. -/
  soDoisSociosCasados : Bool

/-- Source: DL 287/2003 [anexo2] art. 2 n.º 2 d) i) (vigor 2022-06-28). More than 50 % of the assets are, directly or
indirectly, property in national territory, at book value or, if higher, at VPT. -/
def maioriaImobiliaria (s : Sociedade) : Bool :=
  let im := max s.imoveisBalanco s.imoveisVpt
  decide (s.outrosActivos + im < 2 * im)

/-- Source: DL 287/2003 [anexo2] art. 2 n.º 2 d) i) (vigor 2022-06-28). Other reading: the total assets stay at book
value even when the property is taken at VPT. -/
def maioriaImobiliariaBalanco (s : Sociedade) : Bool :=
  decide (s.outrosActivos + s.imoveisBalanco < 2 * max s.imoveisBalanco s.imoveisVpt)

/-- The second reading catches every company that the first does and, in addition, exactly those whose property at
VPT does not exceed the other assets but is more than half of the book total. -/
theorem maioriaImobiliaria_leituras (s : Sociedade) :
    (maioriaImobiliaria s = true → maioriaImobiliariaBalanco s = true) ∧
    (maioriaImobiliariaBalanco s = true ∧ maioriaImobiliaria s = false ↔
      max s.imoveisBalanco s.imoveisVpt ≤ s.outrosActivos ∧
      s.outrosActivos + s.imoveisBalanco < 2 * max s.imoveisBalanco s.imoveisVpt) := by
  simp only [maioriaImobiliaria, maioriaImobiliariaBalanco, decide_eq_true_eq, decide_eq_false_iff_not, Cents]
  omega

/-- Source: DL 287/2003 [anexo2] art. 2 n.º 2 d) iii) (vigor 2022-06-28). A member with `parte` has at least 75 % of the
capital once the company's own shares are imputed to the members in proportion to their holdings:
`parte + proprias × parte / (capital − proprias) ≥ 75 % × capital`, multiplied out. -/
def atinge75 (capital proprias parte : Nat) : Bool :=
  decide (3 * (capital * (capital - proprias)) ≤ 4 * (parte * (capital - proprias) + proprias * parte))

/-- The imputation of own shares amounts to measuring 75 % on the capital held by the others. -/
theorem atinge75_iff (c o p : Nat) (hc : o < c) : atinge75 c o p = true ↔ 3 * (c - o) ≤ 4 * p := by
  simp only [atinge75, decide_eq_true_eq]
  have e : p * (c - o) + o * p = c * p := by
    rw [Nat.mul_comm p, ← Nat.add_mul, Nat.sub_add_cancel (Nat.le_of_lt hc)]
  rw [e, Nat.mul_left_comm 3, Nat.mul_left_comm 4]
  exact Nat.mul_le_mul_left_iff (by omega)

/-- Source: DL 287/2003 [anexo2] art. 2 n.º 2 d) e n.º 7 (vigor 2022-06-28). Acquisition of shares treated as a transfer
of property: covered type of company, not excluded by n.º 7, and the three conditions together. -/
def partesSociais2d (s : Sociedade) : Bool :=
  s.tipoAbrangido && !s.excluidaPeloN7 && maioriaImobiliaria s && s.imoveisNaoAfectosAActividade &&
  (atinge75 s.capital s.quotasProprias s.maiorSocio || s.soDoisSociosCasados)

/-- A closed real estate fund for CIMT 2 n.º 2 e), after the acquisition or other operation. -/
structure Fundo where
  fechadoDeSubscricaoParticular : Bool
  unidades : Nat
  maiorTitular : Nat
  /-- largest sum held by two holders married or in a união de facto. -/
  maiorCasal : Nat

/-- Source: DL 287/2003 [anexo2] art. 2 n.º 2 e) (vigor 2022-06-28). Acquisition, redemption or other operation on units of
a closed fund of private subscription, wherever it is managed, after which one holder, or two holders who are married
or in a união de facto, have at least 75 % of the units. -/
def unidades2e (f : Fundo) : Bool :=
  f.fechadoDeSubscricaoParticular && decide (3 * f.unidades ≤ 4 * f.maiorTitular ∨ 3 * f.unidades ≤ 4 * f.maiorCasal)

/-- A couple holding `a` and `b`, together 75 % or more but neither alone, and at least one further member: the same
holding is a transfer in a fund and is not in a company without own shares, whatever its assets. -/
theorem casal_sociedade_fundo (s : Sociedade) (a b : Nat) (ho : s.quotasProprias = 0) (hc : 0 < s.capital)
    (hm : s.maiorSocio = max a b) (h3 : s.soDoisSociosCasados = false)
    (ha : 4 * a < 3 * s.capital) (hb : 4 * b < 3 * s.capital) (hab : 3 * s.capital ≤ 4 * (a + b)) :
    partesSociais2d s = false ∧ unidades2e ⟨true, s.capital, max a b, a + b⟩ = true := by
  have h : atinge75 s.capital s.quotasProprias s.maiorSocio = false := by
    rw [Bool.eq_false_iff, ne_eq, atinge75_iff _ _ _ (by omega)]; omega
  constructor
  · simp [partesSociais2d, h, h3]
  · simp only [unidades2e, Bool.true_and, decide_eq_true_eq]; exact Or.inr hab

/-- Facts listed in CIMT 2. Those without conditions of their own carry no data. -/
inductive Facto2
  /-- n.º 1: onerous transfer of ownership or of a part of that right. -/
  | transmissaoOnerosa
  /-- n.º 2 a): promise to buy and sell. -/
  | promessa (tradicaoOuUsufruto paraHabitacaoPropriaPermanente algumaSituacaoDoN3 : Bool)
  /-- n.º 2 b): lease under which the goods become the tenant's once all the rents are paid. -/
  | arrendamentoComAquisicao
  /-- n.º 2 c): lease or sublease; total years, agreed at the start or with extensions expressly agreed during it. -/
  | arrendamento (anos : Nat)
  | partesSociais (s : Sociedade)
  | unidadesDeFundo (f : Fundo)
  /-- n.º 3 a): promise in which the buyer may assign his position to a third party. -/
  | promessaComClausulaDeCedencia
  /-- n.º 3 b): assignment of the position under such a promise. -/
  | cessaoDaPosicao
  /-- n.º 3 c): power of attorney to sell property, or shares of n.º 2 d), that the principal can no longer revoke. -/
  | procuracao (imovelOuPartesSociais irrevogavel : Bool)
  /-- n.º 3 d): delegation of such a power of attorney. -/
  | substabelecimento (comPoderesEEfeitosDaAlineaC : Bool)
  /-- n.º 3 e) and n.º 4: assignment or resale agreement by the promised buyer, the final contract being made between
  the original seller and the third party. -/
  | ajusteDeRevenda (definitivoComTerceiro terceiroNomeado sociedadeEmConstituicaoNaPromessa titularDoCapital : Bool)
  /-- n.º 5 a): termination by mutual agreement of a sale or exchange. -/
  | resolucaoDaVenda
  /-- n.º 5 a): termination of the promise; date of the delivery or possession and of the termination. -/
  | resolucaoDaPromessa (tradicaoOuPosse resolucao : Date)
  /-- n.º 5 b). -/
  | permuta
  /-- n.º 5 c) and n.º 6: excess over the buyer's share in a division or partition. -/
  | excessoDaQuotaParte (exConjuges partilhaPorDissolucaoDoCasamento separacaoDeBens : Bool)
  /-- n.º 5 c): alienation of an inheritance, of a share of it or of the right to half of the common property. -/
  | alienacaoDeHerancaOuMeacao
  /-- n.º 5 d). -/
  | direitoAAguas
  /-- n.º 5 e): property contributed by members to companies, or delivered for units of closed funds. -/
  | entradaComImoveis
  /-- n.º 5 f): property given to members on liquidation, reduction of capital, or reimbursement. -/
  | adjudicacaoASocios
  /-- n.º 5 g): property contributed to other civil partnerships, in the part in which the others acquire a right;
  in the same terms, assignments of shares in them and the admission of new members. -/
  | entradaEmSociedadeCivil (outrosSociosAdquiremDireito : Bool)
  /-- n.º 5 h): merger or division of those companies, merger of closed funds. -/
  | fusaoOuCisao
  /-- n.º 5 i). -/
  | benfeitoriasOuAcessao

/-- Source: DL 287/2003 [anexo2] art. 2 n.ºs 1 a 7 (vigor 2022-06-28). Whether the fact is within IMT, given that it
concerns property in national territory. A promise counts once the buyer has or uses the goods, unless it is for his
own permanent housing and no situation of n.º 3 occurs. A lease counts above 30 years. The termination of a promise
counts after 10 years. The excess in a partition between ex-spouses on the dissolution of the marriage is out,
except under separation of property (n.º 6). -/
def sujeitoIMT : Facto2 → Bool
  | .promessa tradicao hpp n3 => tradicao && !(hpp && !n3)
  | .arrendamento anos => decide (30 < anos)
  | .partesSociais s => partesSociais2d s
  | .unidadesDeFundo f => unidades2e f
  | .procuracao bens irrevogavel => bens && irrevogavel
  | .substabelecimento ok => ok
  | .ajusteDeRevenda terceiro nomeado emConstituicao titular => terceiro && !(nomeado || (emConstituicao && titular))
  | .resolucaoDaPromessa tradicao resolucao => decide (addMonths tradicao 120 < resolucao)
  | .excessoDaQuotaParte ex dissolucao separacao => !(ex && dissolucao && !separacao)
  | .entradaEmSociedadeCivil adquirem => adquirem
  | .transmissaoOnerosa | .arrendamentoComAquisicao | .promessaComClausulaDeCedencia | .cessaoDaPosicao
  | .resolucaoDaVenda | .permuta | .alienacaoDeHerancaOuMeacao | .direitoAAguas | .entradaComImoveis
  | .adjudicacaoASocios | .fusaoOuCisao | .benfeitoriasOuAcessao => true

/-- Absolute difference of two amounts. -/
def diferenca (x y : Cents) : Cents := max (x - y) (y - x)

/-- Source: DL 287/2003 [anexo2] art. 2 n.º 5 b) (vigor 2022-06-28). Amount on which an exchange is taxed: the declared
difference of values or the difference between the VPTs, whichever is greater. -/
def basePermuta (declaradoA declaradoB vptA vptB : Cents) : Cents :=
  max (diferenca declaradoA declaradoB) (diferenca vptA vptB)

/-! ## CIMT 4 — who owes the tax -/

inductive Permutante
  | a | b
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo2] art. 4 c) (vigor 2024-07-26). In an exchange of property, present or future, the tax is
owed by the one who receives the goods of greater value; nobody when the values are equal. -/
def devedorPermuta (recebidoPorA recebidoPorB : Cents) : Option Permutante :=
  if recebidoPorB < recebidoPorA then some .a else if recebidoPorA < recebidoPorB then some .b else none

/-- Declared values 200 000 € and 150 000 €, VPTs 100 000 € and 180 000 €: the tax is on the VPT difference of
80 000 €, but the declared values point to `a` as debtor and the VPTs to `b`. -/
theorem permuta_leituras :
    basePermuta 20000000 15000000 10000000 18000000 = 8000000 ∧
    devedorPermuta 20000000 15000000 = some .a ∧ devedorPermuta 10000000 18000000 = some .b := by decide

/-- Source: DL 287/2003 [anexo2] art. 4 d) (vigor 2024-07-26). Promise of exchange with delivery to one party only:
`comTradicao` owes the tax at once, as in a sale. The final contract may change the debtor; the tax assessed to the
first is then annulled. Returns the debtor in the end and whether there is an annulment. -/
def promessaPermuta (comTradicao : Permutante) (devedorNoContratoDefinitivo : Option (Option Permutante)) :
    Option Permutante × Bool :=
  match devedorNoContratoDefinitivo with
  | none => (some comTradicao, false)
  | some d => (d, d != some comTradicao)

/-- Situations with a rule of their own in CIMT 4, other than exchanges. -/
inductive Situacao4
  | geral
  /-- a) divisions and partitions. -/
  | divisaoOuPartilha
  /-- b) contract for a person to be named. -/
  | pessoaANomear (nomeadaIdentificada originarioBeneficiouDeIsencao : Bool)
  /-- e) promise with assignment clause and assignments of the position (CIMT 2 n.º 3 a) and b)). -/
  | cedenciaDaPosicao
  /-- f) irrevocable power of attorney (`false`, CIMT 2 n.º 3 c)) or, as a separate taxed fact, its delegation (`true`,
  n.º 3 d)). -/
  | procuracaoIrrevogavel (substabelecida : Bool)
  /-- g) assignment or resale agreement (CIMT 2 n.º 3 e)). `declaracao`: day of the declaration that nothing was paid
  beyond the deposit of the promise; `demonstrado`: proved by documents or by authorising access to bank data. -/
  | ajusteDeRevenda (cessao : Date) (declaracao : Option Date) (demonstrado : Bool)

inductive Devedor4
  | adquirente
  /-- the one whose property exceeds his share. -/
  | adquirenteDoExcesso
  | contraenteOriginario
  | pessoaNomeada
  | promitentePrimitivo
  | cadaPromitenteSucessivo
  | procurador
  | substabelecido
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo2] art. 4 a), b), e), f), g) (vigor 2024-07-26). Who owes IMT. In b) the named person also
owes it, on a new transfer, if not identified in the contract or if the original party was exempt. In g) nobody owes
it if the original party declares within 30 days of the assignment, and proves, that no money changed hands beyond
the deposit. -/
def devedores4 : Situacao4 → List Devedor4
  | .geral => [.adquirente]
  | .divisaoOuPartilha => [.adquirenteDoExcesso]
  | .pessoaANomear identificada isento =>
    .contraenteOriginario :: (if !identificada || isento then [.pessoaNomeada] else [])
  | .cedenciaDaPosicao => [.promitentePrimitivo, .cadaPromitenteSucessivo]
  | .procuracaoIrrevogavel substabelecida => [if substabelecida then .substabelecido else .procurador]
  | .ajusteDeRevenda cessao declaracao demonstrado =>
    let excluida := match declaracao with
      | some d => dentroDias cessao 30 d && demonstrado
      | none => false
    if excluida then [] else [.contraenteOriginario]

/-- Source: DL 287/2003 [anexo2] art. 4 e), f), g) (vigor 2024-07-26). Benefits that remain available:
`(isencao, reducaoDeTaxa)`. In e) and f) neither (without prejudice to CIMT 17 n.º 5 and 22 n.º 3); in g) the text
excludes exemptions only. -/
def beneficios4 : Situacao4 → Bool × Bool
  | .cedenciaDaPosicao | .procuracaoIrrevogavel _ => (false, false)
  | .ajusteDeRevenda .. => (false, true)
  | .geral | .divisaoOuPartilha | .pessoaANomear .. => (true, true)

/-! ## CIMT 6, 7, 8 — exemptions -/

/-- Acquisitions listed in CIMT 6, with the conditions of each alínea. -/
inductive Caso6
  /-- a) State, regions, local authorities, associations of municipalities and their services and bodies. -/
  | a (caracterEmpresarial : Bool)
  /-- b) foreign States, for buildings used only as the seat of the mission or the residence of its head, and land to
  build them. -/
  | b (exclusivamenteSedeOuResidencia reciprocidade : Bool)
  /-- c) agreements between the State and other persons, kept under their own law. -/
  | c (previstaEmAcordoComOEstado : Bool)
  /-- d) bodies of public utility. -/
  | d (utilidadePublica destinoDirectoAosFins : Bool)
  /-- e) IPSS and equivalent entities. -/
  | e (ipssOuEquiparada destinoDirectoAosFins : Bool)
  /-- f) registered religious bodies. -/
  | f (pessoaColectivaReligiosaInscrita finsReligiosos : Bool)
  /-- g) property individually classified as of national, public or municipal interest. -/
  | g (individualmenteClassificado : Bool)
  /-- h) companies, in less favoured regions. -/
  | h (regiaoDesfavorecida sociedadeComercialOuCivilSobFormaComercial : Bool)
      (actividadeAgricolaOuIndustrialDeSuperiorInteresseNaRegiao : Bool)
  /-- i) associations of physical culture, for premises not normally usable for shows with paid entry. -/
  | i (associacaoDeCulturaFisica instalacoesUtilizaveisComEntradasPagas : Bool)
  /-- j) first installation of young farmers (amount: `valorIsento6j`). -/
  | j (predioRustico primeiraInstalacao candidatoAosApoios : Bool)
  /-- l) museums, libraries, schools, public companies of the school network, institutes and associations of
  education, culture, charity, assistance. -/
  | l (entidadeDaLista destinoDirectoOuIndirectoAosFins : Bool)
  /-- m) real estate funds whose units belong wholly to the entities of a). -/
  | m (unidadesIntegralmenteDetidasPorEntidadesDaAlineaA : Bool)

/-- Source: DL 287/2003 [anexo2] art. 6 a) a m) (vigor 1900-01-01). Whether the exemption of the alínea applies. For j)
it applies only up to the amount given by `valorIsento6j`. -/
def isento6 : Caso6 → Bool
  | .a empresarial => !empresarial
  | .b sede reciproco => sede && reciproco
  | .c acordo => acordo
  | .d qualidade destino | .e qualidade destino | .f qualidade destino | .l qualidade destino => qualidade && destino
  | .g classificado => classificado
  | .h regiao sociedade actividade => regiao && sociedade && actividade
  | .i associacao entradasPagas => associacao && !entradasPagas
  | .j rustico primeira candidato => rustico && primeira && candidato
  | .m detidas => detidas

/-- Source: DL 287/2003 [anexo2] art. 6 j) (vigor 1900-01-01). Exempt part of an acquisition of value `v` by a young
farmer who has already used `usado` of the 80 000 €: what is left, even if the value is higher. -/
def valorIsento6j (usado v : Cents) : Cents := min v (max 0 (8000000 - usado))

/-- Total exempt over successive acquisitions. -/
def totalIsento6j (usado : Cents) : List Cents → Cents
  | [] => 0
  | v :: vs => valorIsento6j usado v + totalIsento6j (usado + valorIsento6j usado v) vs

/-- However the purchases are divided, at most 80 000 € are exempt in all. -/
theorem totalIsento6j_le (vs : List Cents) (usado : Cents) (h : usado ≤ 8000000) :
    totalIsento6j usado vs ≤ 8000000 - usado := by
  induction vs generalizing usado with
  | nil => simp only [totalIsento6j, Cents] at *; omega
  | cons v vs ih =>
    have := ih (usado + valorIsento6j usado v) (by simp only [valorIsento6j, Cents] at *; omega)
    simp only [totalIsento6j, Cents] at *; omega

/-- A later resale of property bought for resale: its date and whether it was again for resale. -/
structure Revenda where
  data : Date
  novamenteParaRevenda : Bool

/-- What CIMT 7 gives on the day of the purchase. -/
inductive Regime7
  | semIsencao
  /-- exempt, but the tax is assessed and paid, and annulled later if the property is resold in time (n.ºs 2 and 4). -/
  | isencaoComPagamento
  /-- exempt without payment (n.º 2, final part). -/
  | isencaoSemPagamento
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo2] art. 7 n.ºs 1, 2 e 3 (vigor 2025-07-01). Purchase for resale. The declaration of
activity (CIRS 112 or CIRC 109 n.º 1 a)) must have been filed before the purchase. The tax is paid all the same unless the buyer
normally carries on the activity, shown by a certificate that in each of the two previous years
(`revendasAnoAnterior1`, `revendasAnoAnterior2`) he resold property bought for that purpose. -/
def regime7 (paraRevenda declaracaoAntesDaAquisicao certidaoDoPortal : Bool)
    (revendasAnoAnterior1 revendasAnoAnterior2 : Nat) : Regime7 :=
  if !(paraRevenda && declaracaoAntesDaAquisicao) then .semIsencao
  else if certidaoDoPortal && decide (0 < revendasAnoAnterior1) && decide (0 < revendasAnoAnterior2) then
    .isencaoSemPagamento
  else .isencaoComPagamento

/-- Source: DL 287/2003 [anexo2] art. 7 n.º 4 (vigor 2025-07-01). Tax paid on the purchase is annulled, at the request of
the buyer with proof of the sale, if the property was resold within one year and not again for resale. -/
def anulacao7 (impostoPago requeridoComProva : Bool) (aquisicao : Date) (revenda : Option Revenda) : Bool :=
  impostoPago && requeridoComProva &&
  match revenda with
  | some r => dentroMeses aquisicao 12 r.data && !r.novamenteParaRevenda
  | none => false

/-- Source: DL 287/2003 [anexo2] art. 11 n.ºs 5 e 10 (vigor 2024-07-26). On day `hoje` the purchase of CIMT 7 has lost
the exemption: the property was put to a different use (which includes finishing works or other changes that can vary
its VPT), was not resold within one year, or was resold again for resale. -/
def caduca7 (destinoDiferente obrasQuePodemVariarOVpt : Bool) (aquisicao hoje : Date) (revenda : Option Revenda) :
    Bool :=
  destinoDiferente || obrasQuePodemVariarOVpt ||
  match revenda with
  | some r => !dentroMeses aquisicao 12 r.data || r.novamenteParaRevenda
  | none => !dentroMeses aquisicao 12 hoje

/-- Once the property is resold, the annulment of CIMT 7 n.º 4 and the loss of CIMT 11 n.º 5 are opposites unless the
property was resold in time, not for resale, after a different use or works: there n.º 4, read alone, annuls the tax
paid by the occasional dealer, while the regular dealer loses the exemption. -/
theorem revenda_obras (destino obras : Bool) (aq hoje : Date) (r : Revenda) :
    (anulacao7 true true aq (some r) = true ∧ caduca7 destino obras aq hoje (some r) = true) ↔
      (dentroMeses aq 12 r.data = true ∧ r.novamenteParaRevenda = false) ∧ (destino = true ∨ obras = true) := by
  simp only [anulacao7, caduca7]
  cases destino <;> cases obras <;> cases dentroMeses aq 12 r.data <;> cases r.novamenteParaRevenda <;> simp

/-- Who acquires, for CIMT 8. -/
inductive Adquirente8
  | instituicaoDeCredito
  /-- commercial company whose capital is dominated, directly or not, by credit institutions: the purchase results
  from the assignment of the credit or guarantee by the institution, and the company is itself qualified as a credit
  institution or financial company (n.º 3). -/
  | sociedadeDominada (resultaDeCessaoDoCreditoOuFianca qualificadaInstituicaoOuSociedadeFinanceira : Bool)
  | outro
  deriving DecidableEq

/-- How the property is acquired, for CIMT 8. -/
inductive Via8
  /-- n.º 1: enforcement proceedings brought by the institution or by another creditor. -/
  | execucao
  /-- n.º 1: bankruptcy or insolvency. -/
  | falenciaOuInsolvencia
  /-- n.º 2 a) and b): giving in payment (dação em cumprimento). `primeiraFalta`: first missed payment. -/
  | dacao (urbanoExclusivamenteHabitacional : Bool) (primeiraFalta dacao : Date) (relacoesEspeciais : Bool)
  | outra

/-- Source: DL 287/2003 [anexo2] art. 8 n.ºs 1, 2 e 3 (vigor 2015-01-01). Exemption for credit institutions and the
companies they dominate, when the acquisition serves to satisfy credits from loans or guarantees. For property other
than urban housing, giving in payment is exempt only if more than one year passed since the first missed payment and
creditor and debtor have no special relations. -/
def isento8 (q : Adquirente8) (v : Via8) (realizacaoDeCreditosDeEmprestimosOuFiancas : Bool) : Bool :=
  (match q with
    | .instituicaoDeCredito => true
    | .sociedadeDominada cessao qualificada => cessao && qualificada
    | .outro => false) &&
  realizacaoDeCreditosDeEmprestimosOuFiancas &&
  (match v with
    | .execucao | .falenciaOuInsolvencia => true
    | .dacao habitacional falta dacao especiais =>
      habitacional || (decide (addMonths falta 12 < dacao) && !especiais)
    | .outra => false)

/-! ## CIMT 10 — recognition of the exemptions -/

/-- Exemptions, as CIMT 10 refers to them. -/
inductive Isencao10
  | a6 | b6 | c6 | d6 | e6 | f6 | g6 | h6 | i6 | j6 | l6 | m6
  | art7 | art8n1 | art8n2a | art8n2b
  /-- CIMT 9; `promessaComCedencia`: transfers of CIMT 2 n.º 3 a) and b). -/
  | art9 (promessaComCedencia : Bool)
  /-- Lei 2/2007, art. 12 n.º 2. -/
  | lei2de2007
  /-- exemptions outside the Code: competence given to the Minister, to the director-general, or automatic. -/
  | extravaganteMinistro | extravaganteDirectorGeral | extravaganteAutomatica
  deriving DecidableEq

inductive Reconhecimento
  /-- prior, by the member of the Government for finance. -/
  | previoGoverno
  /-- prior, by the director-general. -/
  | previoDirectorGeral
  /-- automatic, checked by the finance office or by whoever draws up the act. -/
  | automatico
  /-- under the act that grants it. -/
  | diplomaProprio
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo2] art. 10 n.ºs 6, 7, 8 e 9 (vigor 2016-03-31). Every list in the text, in order: first
n.º 6, second n.º 6, n.º 7, n.º 8, first n.º 9. `v` is the value that would be taxed (CIMT 12, rule 5) and `limite9`
the amount of CIMT 9 used by the second n.º 6. Returns all the regimes given to the exemption. -/
def listas10 (limite9 v : Cents) (e : Isencao10) : List Reconhecimento :=
  let se (c : Bool) (r : Reconhecimento) : List Reconhecimento := if c then [r] else []
  let dative := e ∈ [.art8n2a, .art8n2b]
  -- first n.º 6 a) and e), b), c), d)
  se (e ∈ [.a6, .art7, .art9 false, .art9 true]) .automatico ++
  se (dative && decide (30000000 < v)) .previoGoverno ++
  se (e = .c6) .diplomaProprio ++
  se (e ∈ [.d6, .e6, .f6, .g6, .h6, .i6, .j6, .l6]) .previoDirectorGeral ++
  -- second n.º 6 a), b), c)
  se (e = .b6) .previoGoverno ++
  se ((e = .art8n2a && decide (limite9 < v)) || e = .art8n2b) .previoGoverno ++
  se (e = .extravaganteMinistro) .previoGoverno ++
  -- n.º 7 a), b)
  se (e ∈ [.f6, .h6, .i6, .j6, .l6, .extravaganteDirectorGeral]) .previoDirectorGeral ++
  -- n.º 8 a), b), c), d)
  se (e ∈ [.a6, .c6, .d6, .e6, .g6, .art7] || (dative && decide (v ≤ 30000000))) .automatico ++
  se (e ∈ [.art9 false, .art9 true, .lei2de2007, .extravaganteAutomatica]) .automatico ++
  -- first n.º 9 a), b)
  se (e ∈ [.d6, .e6, .f6, .g6, .h6, .i6, .j6, .l6, .extravaganteDirectorGeral]) .previoDirectorGeral

/-- Two exemptions appear in none of the lists, whatever the value: CIMT 6 m) (funds wholly held by public entities)
and CIMT 8 n.º 1 (acquisitions by credit institutions in enforcement or insolvency). -/
theorem isencoes_sem_regime (l v : Cents) (e : Isencao10) : listas10 l v e = [] ↔ e = .m6 ∨ e = .art8n1 := by
  cases e with
  | art9 p => cases p <;> simp [listas10]
  | art8n2a => by_cases h : v ≤ 30000000 <;> simp [listas10, h, Int.not_le.mp, Int.not_lt]
  | _ => simp [listas10]

/-- The lists in the text contradict each other: CIMT 6 d), e) and g) are both automatic (n.º 8) and subject to prior
recognition (first n.ºs 6 d) and 9 a)), for every value. -/
theorem listas10_contraditorias (l v : Cents) (e : Isencao10) (h : e = .d6 ∨ e = .e6 ∨ e = .g6) :
    .automatico ∈ listas10 l v e ∧ .previoDirectorGeral ∈ listas10 l v e := by
  rcases h with h | h | h <;> subst h <;> simp [listas10]

/-- Source: DL 287/2003 [anexo2] art. 10 n.ºs 6, 7 e 8 (vigor 2016-03-31). One regime for each exemption: the selection
among the lists described in the header. CIMT 8 n.º 2 is automatic up to 300 000 € and needs prior recognition above. -/
def reconhecimento10 (v : Cents) : Isencao10 → Option Reconhecimento
  | .b6 | .extravaganteMinistro => some .previoGoverno
  | .art8n2a | .art8n2b => some (if v ≤ 30000000 then .automatico else .previoGoverno)
  | .f6 | .h6 | .i6 | .j6 | .l6 | .extravaganteDirectorGeral => some .previoDirectorGeral
  | .a6 | .c6 | .d6 | .e6 | .g6 | .art7 | .art9 _ | .lei2de2007 | .extravaganteAutomatica => some .automatico
  | .m6 | .art8n1 => none

/-- The selected regime is always one of those found in the text. -/
theorem reconhecimento10_no_texto (l v : Cents) (e : Isencao10) (r : Reconhecimento)
    (h : reconhecimento10 v e = some r) : r ∈ listas10 l v e := by
  cases e with
  | art9 p => cases p <;> simp_all [listas10, reconhecimento10]
  | art8n2a | art8n2b =>
    by_cases hv : v ≤ 30000000
    · simp_all [listas10, reconhecimento10]
    · have : (30000000 : Int) < v := Int.not_le.mp hv
      simp_all [listas10, reconhecimento10]
  | _ => simp_all [listas10, reconhecimento10]

/-- Source: DL 287/2003 [anexo2] art. 10 n.º 1 (vigor 2016-03-31). The request for recognition must come before the act
or contract that causes the transfer and always before the assessment that would be made. Dates are whole days, so a
request made earlier on the same day is not captured. -/
def pedidoTempestivo10 (pedido actoOuContrato liquidacao : Date) : Bool :=
  decide (pedido < actoOuContrato ∧ pedido < liquidacao)

/-- Documents required with the request. -/
inductive Documento10
  /-- from the Foreign Ministry: use of the goods and reciprocity. -/
  | negociosEstrangeiros
  /-- proof of the quality of the buyer, and certificate of the decision to buy, stating the use of the goods. -/
  | qualidadeEDeliberacao
  | entidadesCompetentes
  /-- copy of the application for the support of DL 81/91. -/
  | candidaturaJovemAgricultor
  deriving DecidableEq

/-- Source: DL 287/2003 [anexo2] art. 10 n.º 2 a) a e) (vigor 2016-03-31). Document required by exemption; the list is not
exhaustive ("designadamente"), and `none` means that n.º 2 names no specific document. -/
def documento10 : Isencao10 → Option Documento10
  | .b6 => some .negociosEstrangeiros
  | .d6 | .e6 | .f6 | .h6 | .i6 | .l6 => some .qualidadeEDeliberacao
  | .g6 => some .entidadesCompetentes
  | .j6 => some .candidaturaJovemAgricultor
  | _ => none

/-- Source: DL 287/2003 [anexo2] art. 10 n.ºs 3 e 4 (vigor 2016-03-31). The exemptions of CIMT 6 h), i), j) and l) are
recognized only if the câmara municipal has first confirmed, in a binding opinion, that the conditions are met. -/
def parecerCamara10 (e : Isencao10) (camaraComprovou : Bool) : Bool :=
  !(e ∈ [.h6, .i6, .j6, .l6]) || camaraComprovou

/-- Source: DL 287/2003 [anexo2] art. 10 n.º 10 (vigor 2016-03-31). In the cases of n.º 6 b) (CIMT 8 n.º 2 above
300 000 €), payment is suspended if the giving in payment was made by a debtor who is a natural person and the
complete request was delivered together with the declaration of CIMT 19 n.º 1. -/
def suspensaoPagamento10 (e : Isencao10) (v : Cents) (devedorPessoaSingular pedidoInstruidoComADeclaracao : Bool) :
    Bool :=
  decide (e = .art8n2a ∨ e = .art8n2b) && decide (30000000 < v) && devedorPessoaSingular &&
  pedidoInstruidoComADeclaracao

/-- Source: DL 287/2003 [anexo2] art. 10 n.º 12 (vigor 2016-03-31). Days of compensatory interest (LGT 35) added to the
tax if the exemption of n.º 10 is not recognized: those elapsed, at most 180. -/
def diasDeJuros10 (isencaoReconhecida : Bool) (diasDecorridos : Nat) : Nat :=
  if isencaoReconhecida then 0 else min diasDecorridos 180

/-! ## CIMT 11 — loss of the exemptions -/

/-- Source: DL 287/2003 [anexo2] art. 11 n.ºs 1, 3 e 4 (vigor 2024-07-26). Loss of the exemptions of CIMT 6: d), e), f),
h), i) when the goods are sold or put to another use without prior authorization of the Minister; j) when the young
farmer incurs the consequences of DL 81/91 (withdrawal, loss of support or other facts); g) when the goods are
declassified. For the other alíneas this article has no rule. -/
def caduca6 (e : Isencao10) (alienadosOuOutroDestino autorizacaoPrevia consequenciasDL81de91 desclassificados : Bool) :
    Bool :=
  if e ∈ [.d6, .e6, .f6, .h6, .i6] then alienadosOuOutroDestino && !autorizacaoPrevia
  else if e = .j6 then consequenciasDL81de91
  else if e = .g6 then desclassificados
  else false

/-- Source: DL 287/2003 [anexo2] art. 11 n.º 2 (vigor 2024-07-26). The authorization can be given only if the original use
is impossible or recognized as inconvenient and the new use, of the goods or of those bought with the proceeds, would
equally justify the exemption. -/
def autorizacao11 (impossibilidade inconvenienciaReconhecida novoDestinoJustificaIsencao : Bool) : Bool :=
  (impossibilidade || inconvenienciaReconhecida) && novoDestinoJustificaIsencao

/-- Source: DL 287/2003 [anexo2] art. 11 n.º 6 (vigor 2024-07-26). When the exemption of CIMT 7 is lost, the tax is due
since the acquisition (the date returned), with compensatory interest under CIMT 33. -/
def devidoDesde11 (caducou : Bool) (aquisicao : Date) : Option Date := if caducou then some aquisicao else none

/-- Source: DL 287/2003 [anexo2] art. 11 n.º 7 (vigor 2024-07-26). Loss of the exemption of CIMT 8 on day `hoje`: the
property was not sold within five years of the acquisition, or was sold to an entity with special relations.
`alienacao`: date, and whether the buyer has special relations (CIRC 63 n.º 4). -/
def caduca8 (aquisicao hoje : Date) (alienacao : Option (Date × Bool)) : Bool :=
  match alienacao with
  | some (d, relacoesEspeciais) => !dentroMeses aquisicao 60 d || relacoesEspeciais
  | none => !dentroMeses aquisicao 60 hoje

/-- Housing benefits named in CIMT 11 n.º 8. -/
inductive Beneficio11
  | art9n1
  /-- first home of a buyer up to 35 years old. -/
  | art9n2
  /-- table for own permanent housing. -/
  | art17a
  /-- table for buyers up to 35 years old. -/
  | art17b
  /-- table for housing not covered by a) and b), that is, not own permanent housing. -/
  | art17c
  deriving DecidableEq

/-- A change of use: its date and the facts relevant to the exceptions of n.º 8 a). -/
structure MudancaDeDestino where
  data : Date
  venda : Bool
  /-- marriage, união de facto, their dissolution, or more dependants. -/
  alteracaoDoAgregado : Bool
  /-- distance in km from the property to the new place of work; `none` if it did not change. -/
  novoLocalDeTrabalhoKm : Option Nat
  mantemExclusivamenteHabitacao : Bool

/-- Source: DL 287/2003 [anexo2] art. 11 n.º 8 a) (vigor 2024-07-26). A change of use within six years of the acquisition
loses the benefit, except a sale, a change in the household, or a change of workplace to more than 100 km away, the
last two only if the property is still used exclusively for housing. -/
def caducaPorDestino11 (aquisicao : Date) (m : MudancaDeDestino) : Bool :=
  let longe := match m.novoLocalDeTrabalhoKm with
    | some km => decide (100 < km)
    | none => false
  dentroMeses aquisicao 72 m.data &&
  !(m.venda || (m.alteracaoDoAgregado && m.mantemExclusivamenteHabitacao) ||
    (longe && m.mantemExclusivamenteHabitacao))

/-- Source: DL 287/2003 [anexo2] art. 11 n.º 8 b) (vigor 2024-07-26). On day `hoje`, the property has not been used as own
permanent housing within six months of the acquisition. -/
def caducaPorFaltaDeAfectacao11 (aquisicao hoje : Date) (afectacao : Option Date) : Bool :=
  match afectacao with
  | some d => !dentroMeses aquisicao 6 d
  | none => !dentroMeses aquisicao 6 hoje

/-- Source: DL 287/2003 [anexo2] art. 11 n.º 8 c) (vigor 2024-07-26). Only for the benefits of buyers up to 35: the buyer
was a dependant (CIRS 13) at some moment within the six years that start with the acquisition (alínea a)). Having been
a dependant before the acquisition is not a ground of loss. -/
def caducaPorDependencia11 (b : Beneficio11) (aquisicao : Date) (dependenteEm : Option Date) : Bool :=
  (b = .art9n2 || b = .art17b) &&
  match dependenteEm with
  | some d => decide (aquisicao ≤ d) && dentroMeses aquisicao 72 d
  | none => false

/-- Source: DL 287/2003 [anexo2] art. 11 n.º 8 a), b), c) (vigor 2024-07-26). Loss of the exemption of CIMT 9 or of the
reduced rates of CIMT 17 n.º 1 a), b), c), as written: alíneas a) and b) apply to all five benefits. -/
def caduca11n8 (b : Beneficio11) (aquisicao hoje : Date) (mudanca : Option MudancaDeDestino)
    (afectacao dependenteEm : Option Date) : Bool :=
  (match mudanca with
    | some m => caducaPorDestino11 aquisicao m
    | none => false) ||
  caducaPorFaltaDeAfectacao11 aquisicao hoje afectacao || caducaPorDependencia11 b aquisicao dependenteEm

/-- As written, a purchase taxed under CIMT 17 n.º 1 c) (second home, housing to let) loses the table after six months
if the property never becomes own permanent housing, even when it is kept in the very use for which it was bought and
nothing else happens. -/
theorem habitacao_secundaria_caduca (aq hoje : Date) (h : dentroMeses aq 6 hoje = false) :
    caduca11n8 .art17c aq hoje none none none = true := by
  simp [caduca11n8, caducaPorFaltaDeAfectacao11, caducaPorDependencia11, h]

/-- Source: DL 287/2003 [anexo2] art. 11 n.º 9 (vigor 2024-07-26). Public bodies that issued an opinion or document for
the recognition of an exemption must report within 30 days any fact that can make it lapse. -/
def informacao11 (emitiuParecerOuDocumento : Bool) (facto comunicacao : Date) : Bool :=
  !emitiuParecerOuDocumento || dentroDias facto 30 comunicacao

end Law.Acts.DL_287_2003.P002
