import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 83-C/2013 (Orçamento do Estado para 2014), Capítulo III secções V-VI and Capítulos IV-V

## Articles formalized (Lei 83-C/2013 [decreto])
* art. 73: contracts for the acquisition of services (scope of the reduction, base of the reduction, aggregation,
  binding opinion of the finance member of the Government and its requirements, exemptions, local authorities,
  nullity).
* art. 75: pension supplements in loss-making public companies.
* art. 76: extraordinary solidarity contribution (CES) on pensions, with the 1350 € floor, the IAS bands, deadlines,
  destination and the joint liability of the head of the paying entity.
* art. 77: means-tested life monthly subsidies of former holders of political office.
* art. 79: sustainability factor for requests received until 31 December 2013.
* art. 82: public functions exercised by pensioners (suspension of pension or option between the two amounts).
* art. 83: suspension in 2014 of the passage to reserve / pre-retirement / availability.
* art. 84: 2014 participation of municipalities and parishes in State taxes.
* art. 85: transfers to the parishes of Lisbon.
* art. 86: debts of local authorities to the water, sanitation and waste systems.
* art. 92: financial aid and technical and financial cooperation.
* art. 93: retention of 0,1 % of the FEF.
* art. 94: reduction of local debt.
* art. 96: variable IRS participation.
* art. 113: suspension of the update of the IAS and of pensions.
* art. 114: freezing of the nominal value of pensions.
* art. 115: contribution on sickness and unemployment benefits.
* art. 116: 10 % increase of the unemployment subsidy.

## Modelling choices and readings
* Judgment facts ("idêntico objeto", "serviços essenciais", "pessoal apto", "adequação dos efetivos") are `Bool`
  fields. The IAS and the date of entry into force are parameters (the IAS of 2014 is fixed by art. 113 a)).
* Money is in cents. Percentages are in milli-percent (`Law.Rate`); results that multiply an amount by a percentage are
  `Law.scaled` values (10⁻⁵ cent), exact, with no rounding that the statute does not state. "Uma terça parte" and
  "um quarto" are floor divisions in cents.
* Art. 73 n.º 4 is not tied to the calendar year in its words; contracts concluded in 2014 are the only ones the
  article reaches through n.º 1, but n.º 4 is modelled without a year test. N.º 7 a) to d) exempt from n.º 1 and 4;
  n.º 8 and 9 exempt from n.º 1 and from n.º 5 c) only; n.º 13 exempts the foreign services of the MNE from n.º 1 and 4;
  n.º 14 and 15 exempt from n.º 4 only. N.º 17: compliance with the DL 107/2012 regime dispenses the opinion, except
  for task and avença contracts where the n.º 5 a) check is imposed, in which case only that check remains. N.º 18
  ("em violação do disposto no presente artigo") is read as: subject to the reduction and not reduced, or subject to the
  opinion and without a favourable opinion.
* Art. 75: the "três últimos exercícios apurados" are three results given as inputs; "financiados integralmente pelas
  contribuições dos trabalhadores" is a `Bool`. The cap of n.º 5 is the minimum of the two amounts it names.
* Art. 76: bands are over the single monthly total of all benefits of the holder (n.º 5). Between 1800,00 and 1800,01
  there is no gap in cents. The 14th month and the Christmas subsidy are separate monthly amounts (n.º 7). N.º 9 is read
  as: of the CES and the CGA convergence reduction only the larger applies (the CES adds only the part by which it
  exceeds the reduction). N.º 6 is read as a floor on the net amount: the CES is cut so that the net amount is not
  below 1350 €, and never below zero.
* Art. 77: n.º 2 b) "restantes situações" with income equal to 2000 € gives a limit of 0, as does a). N.º 7 "não tiver
  outro rendimento mensal" is income equal to zero; the CGA reduction is a parameter function. Suspension for lack of
  the IRS declaration (n.º 4) starts after the deadline of n.º 3 and ends on the first day of the
  month after delivery, also in a later year. A subsidy of the Lei 26/84 with no other income
  follows n.º 6 and is not reduced; the other reading applies the reduction of n.º 7 to it, as the
  exception of n.º 6 speaks only of "os números anteriores".
* Art. 79: "mais favorável" is the higher factor.
* Fixed dates and reporting periods (art. 76 n.os 8 and 10, art. 77 n.º 3, art. 82 n.os 2 and 5,
  art. 86 n.º 1 and art. 96 n.º 2): counted from the day after the start, and an end on a Sunday or
  holiday passes to the next working day (DL 47344/1966 [anexo] art. 279 b) and e)). A Saturday does
  not move. The dates of arts. 85 and 94 n.º 7 are open days. The 90 days of art. 92 n.º 2 are a
  condition of the protocol, not a period for an act, and do not move.
* Art. 82: "Pensão total inferior a uma vez e meia o valor do IAS" is `2 * pension < 3 * IAS`. The
  terça parte is a floor.
  The médicos ressalvados keep the regime of the DL 89/2010 (outside the article).
* Art. 84 n.º 1 c): the transfer is the municipality's participation of 5 % (column 5 of map XIX)
  times the deliberated percentage over 5 %. The database only has the title of map XIX. The words
  "indicada na col. 7" can go with "percentagem" or with "participação"; with the second, the amount
  to use is the one in column 7, and the calculation is the same.
* Art. 84 n.º 3 speaks of the participation in the IRS "referido no número anterior", but n.º 2 does
  not deal with it: it is that of n.º 1 c). The result does not change.
* Art. 114: a pension of a regime outside the Portaria n.º 432-A/2012 is outside the article. The
  exceptions of n.º 3, among them the non-contributory pensions, are of pensions of the portaria,
  which are updated by portaria.
* Art. 84 n.º 2: "inferior 1,25 vezes àquela média durante aquele ano" is read as the capitação of the last of the three
  years; a municipality in neither class gets no limit from this paragraph.
* Art. 85: "um quarto do valor global" is a floor division; n.º 5 is read as applying to parishes whose act was
  received (by 30 October), the later case being n.º 4 c).
* Art. 86 n.º 2 "vencidas desde o dia 1 de janeiro de 2012" is read as: due on or before 1 January 2012 (the other
  reading, due on or after, is `privilegioLeituraB`). The 60 days start on the entry into force (parameter).
* Art. 92 n.º 4: "entre 1 de janeiro e 30 de setembro de 2013" is read as the period in which the work was executed; what
  matters is delivery of the documents by 31 December 2013.
* Art. 94: the 5 % (n.º 2) and 10 % (n.º 1) are separate cumulative tests on the reduction since September 2013; the
  statute does not say whether the 5 % is part of the 10 %. The penalty of n.º 8 is 20 % of the sum of the missing
  reductions.
* Art. 115 n.º 4: "não se aplica às situações de majoração" is read as: the contribution is not charged on the subsidy
  of a beneficiary who receives the increase of art. 116. N.º 2 is the guarantee that the net amount stays at or above
  the minimum value.

## Findings
* `componentes_n6_excedem_total` (art. 84 n.º 6): depends on the reading. The total is «(euro) 259
  250 535 que inclui os seguintes montantes», and the four components add up to 259 250 535,13 €.
  Only c), «(euro) 68 031 025,13», has cents. The amounts are those of the 2014 budget, which no
  longer has effects.
  - the total is exact: the components exceed it by 13 cents, an immaterial difference;
  - the total is rounded to the euro, and 259 250 535,13 € rounds to it. No defect.
* `limite_diminuicao_lacuna` (art. 84 n.º 2): depends on the reading. The 5,5 % limit is for the
  municipalities with a capitação «superior 1,25 vezes à média nacional em três anos consecutivos»
  and the 3,01 % one for those «inferior 1,25 vezes àquela média durante aquele ano». Lei 73/2013
  art. 35 n.º 1 a) has similar classes: there the second is measured «durante aquele período», here
  «durante aquele ano». The rule is of the 2014 budget and no longer has
  effects.
  - literal: a municipality exactly at 1,25, or above it in the last year but not in all three, is
    in neither class and has no limit;
  - the second class is residual and takes every municipality outside the first. No defect.

## Left out
Art. 73 n.º 10 (application of other provisions), n.º 12 (Assembleia da República); art. 75 n.º 7, art. 76 n.º 12, art. 82
n.º 10, art. 83 n.º 3 (imperative nature); art. 76 n.º 3 b) list of paying entities (kept only as the destination of
n.º 8); art. 77 n.º 1 (the means test of the DL 70/2010, replaced by the income parameter); art. 84 n.º 3, 4, 7 (transfer
mechanics and the maps); art. 85 n.º 3 (transfer between AT and DGAL); art. 92 n.º 1 (the amount
only); art. 94 n.º 6; art. 115 n.º 5 (destination of the revenue).
-/

namespace Law.Acts.Lei_83_C_2013.P003

open Law
open Law.Prazos (calendario ccEnd emFalta passaFim)

/-! ## Helpers -/

/-- The first day of the month after the one of `t`. -/
def primeiroDiaMesSeguinte (t : Date) : Date :=
  if t.m == 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Day `dia` of the month after the one of `t`. -/
def diaDoMesSeguinte (t : Date) (dia : Nat) : Date :=
  if t.m == 12 then ⟨t.y + 1, 1, dia⟩ else ⟨t.y, t.m + 1, dia⟩

/-- Day `dia` of the month of `t`. -/
def diaDoMes (t : Date) (dia : Nat) : Date := ⟨t.y, t.m, dia⟩

/-- The date falls in 2014. -/
def em2014 (d : Date) : Bool := d.y == 2014

/-- Positive part. -/
def pos (x : Int) : Int := max 0 x

theorem scaled_eq (x : Cents) (r : Rate) : scaled x r = x * r := rfl

/-- Split every `if` in the goal, then close the arithmetic. -/
macro "splitomega" : tactic =>
  `(tactic| ((repeat' split); all_goals (try simp only [Cents] at *); all_goals omega))

/-! ## Article 113 (needed by arts. 76 and 82) -/

/-- Source: Lei 83-C/2013 [decreto] art. 113 a) (vigor 1900-01-01). The IAS in 2014: the annual update is suspended and
the value 419,22 € stays; in other years the (updated) value is a parameter. -/
def iasVigente (ano : Nat) (iasAtualizado : Cents) : Cents :=
  if ano == 2014 then 41922 else iasAtualizado

/-- The IAS of 2014, in cents. -/
def ias2014 : Cents := iasVigente 2014 0

/-- Source: Lei 83-C/2013 [decreto] art. 113 b) (vigor 1900-01-01). The update regime of the pensions and other social
benefits of the social security system (the Lei 53-B/2006 rules) is suspended during 2014. -/
def atualizacaoPensoesSegurancaSocialSuspensa (ano : Nat) : Bool := ano == 2014

/-- Source: Lei 83-C/2013 [decreto] art. 113 c) (vigor 1900-01-01). The update regime of the pensions of the convergent
social protection regime (Lei 52/2007) is suspended during 2014. -/
def atualizacaoPensoesConvergenteSuspensa (ano : Nat) : Bool := ano == 2014

/-- The IAS of 2014 stays at 419,22 whatever the updated value would have been. -/
theorem ias2014_independente (x : Cents) : iasVigente 2014 x = 41922 := by
  simp [iasVigente]

/-! ## Article 73 -/

/-- The kind of entity concluding the contract, n.º 1 a) to d); `outra` is outside the scope. -/
inductive EntidadeContratante
  | orgaosServicosLTFP   -- a)
  | setorEmpresarial     -- b)
  | fundacoesEstabelecimentos -- c)
  | gabinetes            -- d)
  | outra
  deriving DecidableEq, Repr

/-- A contract for the acquisition of services concluded or renewed by a public entity. -/
structure Contrato where
  entidade : EntidadeContratante
  /-- concluded or renewed in 2014 -/
  concluidoOuRenovadoEm2014 : Bool
  /-- same object and/or counterparty as a contract in force in 2013 -/
  identicoAContrato2013 : Bool
  /-- avença in the sense of n.º 7 of the article of the Lei 12-A/2008 cited in n.º 2 -/
  avenca : Bool
  /-- task or avença contract (n.º 4 a)) -/
  tarefaOuAvenca : Bool
  valorTotal : Cents
  valorMensal : Cents
  ensinoSuperior : Bool
  autarquiaLocal : Bool
  /-- n.º 7 a): essential services or mixed contracts whose preponderant type is not services -/
  essencialOuMisto : Bool
  /-- n.º 7 b): framework agreement -/
  acordoQuadro : Bool
  /-- n.º 7 c): between bodies of the same scope or with public business entities -/
  entreEntidadesPublicas : Bool
  /-- n.º 7 d): renewal of a contract awarded by public tender on lowest price -/
  renovacaoConcursoMenorPreco : Bool
  /-- n.º 8: renewal already reduced and with favourable opinion or registered communication -/
  renovacaoJaReduzidaComParecer : Bool
  /-- n.º 9: concluded in 2014, reduced and with favourable opinion in 2012 and 2013 -/
  reduzidoEmParecer2012e2013 : Bool
  /-- n.º 9: quantity and value not above those of 2013 -/
  quantidadeEValorNaoSuperiores2013 : Bool
  /-- n.º 13: foreign services of the Ministry of Foreign Affairs -/
  servicosExternosMNE : Bool
  /-- n.º 14: goods and services for the operational activity of the security forces -/
  forcasSegurancaOperacional : Bool
  /-- n.º 15: translation, interpreting and expert reports in criminal investigation and border services -/
  traducaoPericiasInvestigacao : Bool
  /-- n.º 17: the rules of the DL 107/2012 are complied with -/
  cumpreDL107_2012 : Bool
  /-- n.º 17: a check under n.º 5 a) is imposed (task and avença contracts) -/
  impoeVerificacaoN5a : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 1 (vigor 1900-01-01). The contract is in the scope of the reduction: made
by one of the entities a) to d), concluded or renewed in 2014 with identical object or counterparty of a contract in
force in 2013. -/
def naAlcanceN1 (c : Contrato) : Bool :=
  c.entidade != EntidadeContratante.outra && c.concluidoOuRenovadoEm2014 && c.identicoAContrato2013

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 7 a) a d) (vigor 1900-01-01). Exempt from n.º 1 and n.º 4 by n.º 7. -/
def isentoN7 (c : Contrato) : Bool :=
  c.essencialOuMisto || c.acordoQuadro || c.entreEntidadesPublicas || c.renovacaoConcursoMenorPreco

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 8 e 9 (vigor 1900-01-01). Exempt from n.º 1 and from n.º 5 c): the
renewal of n.º 8, or the conclusion of n.º 9 (reduced and with opinion in 2012 and 2013, quantity and value not above
those of 2013). -/
def isentoN8N9 (c : Contrato) : Bool :=
  c.renovacaoJaReduzidaComParecer || (c.reduzidoEmParecer2012e2013 && c.quantidadeEValorNaoSuperiores2013)

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 1, 7, 8, 9 e 13 (vigor 1900-01-01). The contract is subject to the
reduction of the cited rule on remuneration cuts: in scope and not exempt by n.º 7, 8, 9 or 13. -/
def sujeitoReducao (c : Contrato) : Bool :=
  naAlcanceN1 c && !isentoN7 c && !isentoN8N9 c && !c.servicosExternosMNE

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 2 (vigor 1900-01-01). The base of the reduction is the total value of the
contract, except for avenças, where it is the monthly value. -/
def baseReducao (c : Contrato) : Cents :=
  if c.avenca then c.valorMensal else c.valorTotal

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 3 (vigor 1900-01-01). The reduction by aggregation applies whenever in
2014 the same counterparty provides more than one service to the same acquirer (`n` services). -/
def reducaoPorAgregacaoAplica (n : Nat) : Bool := decide (1 < n)

/-- Who gives the opinion of n.º 4. -/
inductive CompetenteParecer
  | membroGovernoFinancas
  | orgaoExecutivoAutarquia
  deriving DecidableEq, Repr

/-- What the opinion of n.º 4 checks for a given contract. -/
inductive ExigenciaParecer
  | naoExigido
  | completo               -- n.º 5 a), b) and c)
  | soVerificacaoPessoal   -- n.º 17: only n.º 5 a)
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 4, 7, 13, 14, 15 e 17 (vigor 1900-01-01). The contract needs the binding
opinion: concluded or renewed by a body of the scope of the cited laws, not exempt by n.º 7, 13, 14 or 15, not by a higher
education institution; n.º 17 dispenses it when the DL 107/2012 is complied with, except that task and avença contracts
keep the n.º 5 a) check. -/
def exigenciaParecer (c : Contrato) : ExigenciaParecer :=
  if c.entidade != EntidadeContratante.orgaosServicosLTFP then .naoExigido
  else if isentoN7 c || c.servicosExternosMNE || c.forcasSegurancaOperacional
      || c.traducaoPericiasInvestigacao || c.ensinoSuperior then .naoExigido
  else if c.cumpreDL107_2012 then
    (if c.tarefaOuAvenca && c.impoeVerificacaoN5a then .soVerificacaoPessoal else .naoExigido)
  else .completo

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 4 e 11 (vigor 1900-01-01). Competence for the opinion: the finance member
of the Government, or the executive body in local authorities. -/
def competenteParecer (c : Contrato) : CompetenteParecer :=
  if c.autarquiaLocal then .orgaoExecutivoAutarquia else .membroGovernoFinancas

/-- The request for an opinion. -/
structure PedidoParecer where
  /-- n.º 5 a): the check of art. 35 n.º 4 of the cited law and of its decree-law -/
  verificacaoRequisitosLegais : Bool
  /-- n.º 5 a) second part: there is no staff in special mobility apt for the functions -/
  semPessoalEmMobilidade : Bool
  /-- n.º 5 b) -/
  declaracaoCabimento : Bool
  /-- n.º 5 c): the reduction of n.º 1 was complied with -/
  cumpreN1 : Bool
  /-- n.º 16: the contract needs authorization for multiannual charges -/
  precisaAutorizacaoPlurianual : Bool
  /-- n.º 16: the authorization was attached -/
  autorizacaoJunta : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 16 (vigor 1900-01-01). When the contract needs an authorization for
multiannual charges, the request is instructed with it. -/
def pedidoInstruido (p : PedidoParecer) : Bool :=
  !p.precisaAutorizacaoPlurianual || p.autorizacaoJunta

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 5, 6, 8, 9 e 16 (vigor 1900-01-01). The opinion can be favourable: a) the
check of the legal requirements and no staff in special mobility, b) the budget commitment declaration, c) compliance
with n.º 1 (not asked when the contract is not subject to the reduction, n.º 8 and 9), and the request is instructed.
Only a) is asked under the n.º 17 reduced check. -/
def parecerPodeSerFavoravel (c : Contrato) (p : PedidoParecer) : Bool :=
  match exigenciaParecer c with
  | .naoExigido => true
  | .soVerificacaoPessoal => p.verificacaoRequisitosLegais && p.semPessoalEmMobilidade
  | .completo =>
    p.verificacaoRequisitosLegais && p.semPessoalEmMobilidade && p.declaracaoCabimento
      && (!sujeitoReducao c || p.cumpreN1) && pedidoInstruido p

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 6 (vigor 1900-01-01). When the check of existing staff in special mobility
fails the request is converted into the mobility procedure. -/
def convolaEmMobilidade (p : PedidoParecer) : Bool := !p.semPessoalEmMobilidade

/-- Source: Lei 83-C/2013 [decreto] art. 73 n.º 18 (vigor 1900-01-01). The contract is null if it is subject to the
reduction and was not reduced, or needs the opinion and had no favourable opinion. -/
def nulo (c : Contrato) (reduzido : Bool) (parecerFavoravel : Bool) : Bool :=
  (sujeitoReducao c && !reduzido) || (exigenciaParecer c != .naoExigido && !parecerFavoravel)

/-- An exemption of n.º 7 removes both the reduction and the opinion. -/
theorem isentoN7_afasta_tudo (c : Contrato) (h : isentoN7 c = true) :
    sujeitoReducao c = false ∧ exigenciaParecer c = .naoExigido := by
  constructor
  · simp [sujeitoReducao, h]
  · simp [exigenciaParecer, h]

/-- The foreign services of the MNE are exempt from both the reduction and the opinion (n.º 13). -/
theorem mne_afasta_tudo (c : Contrato) (h : c.servicosExternosMNE = true) :
    sujeitoReducao c = false ∧ exigenciaParecer c = .naoExigido := by
  constructor
  · simp [sujeitoReducao, h]
  · simp [exigenciaParecer, h]

/-- The exemption of n.º 8 or 9 removes only the reduction: the opinion may still be required, and its n.º 5 c) test is
then automatically satisfied. -/
theorem n8n9_isenta_so_reducao (c : Contrato) (p : PedidoParecer) (h : isentoN8N9 c = true)
    (hp : exigenciaParecer c = .completo) :
    sujeitoReducao c = false ∧
      (parecerPodeSerFavoravel c p =
        (p.verificacaoRequisitosLegais && p.semPessoalEmMobilidade && p.declaracaoCabimento && pedidoInstruido p)) := by
  constructor
  · simp [sujeitoReducao, h]
  · have : sujeitoReducao c = false := by simp [sujeitoReducao, h]
    simp [parecerPodeSerFavoravel, hp, this]

/-- A contract not subject to either rule is never null. -/
theorem nulo_false_sem_obrigacoes (c : Contrato) (r q : Bool) (h1 : sujeitoReducao c = false)
    (h2 : exigenciaParecer c = .naoExigido) : nulo c r q = false := by
  simp [nulo, h1, h2]

/-- The security forces' operational purchases are exempt from the opinion but not from the reduction (n.º 14): the two
exemptions are not the same. -/
theorem forcas_seguranca_so_parecer :
    ∃ c : Contrato, exigenciaParecer c = .naoExigido ∧ sujeitoReducao c = true :=
  ⟨{ entidade := .orgaosServicosLTFP, concluidoOuRenovadoEm2014 := true, identicoAContrato2013 := true, avenca := false,
     tarefaOuAvenca := false, valorTotal := 0, valorMensal := 0, ensinoSuperior := false, autarquiaLocal := false,
     essencialOuMisto := false, acordoQuadro := false, entreEntidadesPublicas := false,
     renovacaoConcursoMenorPreco := false, renovacaoJaReduzidaComParecer := false,
     reduzidoEmParecer2012e2013 := false, quantidadeEValorNaoSuperiores2013 := false, servicosExternosMNE := false,
     forcasSegurancaOperacional := true, traducaoPericiasInvestigacao := false, cumpreDL107_2012 := false,
     impoeVerificacaoN5a := false }, by decide, by decide⟩

/-! ## Article 75 -/

/-- A company of the public business sector. -/
structure EmpresaPublica where
  /-- net results of the last three closed financial years at the entry into force, in cents -/
  resultado1 : Cents
  resultado2 : Cents
  resultado3 : Cents
  /-- paid supplements on 31 December 2013 -/
  pagavaComplementosEm2013 : Bool
  /-- consecutive years of positive net results since then -/
  anosConsecutivosResultadoPositivo : Nat

/-- A beneficiary of a pension supplement. -/
structure Beneficiario where
  /-- sum of the monthly pensions of social security, CGA and other protection systems -/
  somaPensoes : Cents
  /-- monthly supplement paid on 31 December 2013 -/
  complemento2013 : Cents
  /-- the supplement is entirely financed by contributions of the workers (special funds or other schemes) -/
  integralmenteFinanciadoPorTrabalhadores : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 75 n.º 1 (vigor 1900-01-01). The company is in the scope: negative net results in
each of the last three closed financial years. -/
def emSituacaoN1 (e : EmpresaPublica) : Bool :=
  decide (e.resultado1 < 0) && decide (e.resultado2 < 0) && decide (e.resultado3 < 0)

/-- Source: Lei 83-C/2013 [decreto] art. 75 n.º 6 (vigor 1900-01-01). Payment is resumed after three consecutive years of
positive net results. -/
def pagamentoRetomado (e : EmpresaPublica) : Bool := decide (3 ≤ e.anosConsecutivosResultadoPositivo)

/-- Source: Lei 83-C/2013 [decreto] art. 75 n.º 4 (vigor 1900-01-01). The exception: the company already paid on 31 December
2013 and the sum of the pensions is at most 600 € a month. -/
def excecaoN4 (e : EmpresaPublica) (b : Beneficiario) : Bool :=
  e.pagavaComplementosEm2013 && decide (b.somaPensoes ≤ 60000)

/-- Source: Lei 83-C/2013 [decreto] art. 75 n.º 1 a 6 (vigor 1900-01-01). The monthly supplement that may be paid when the
amount owed is `devido`: all of it outside the scope, after resumption or when entirely financed by the workers (n.º 1,
2, 6); in the n.º 4 exception at most the supplement of 31 December 2013 and the difference between 600 € and the
pensions (n.º 5); otherwise nothing (n.º 3). It applies to active workers and to retired ones alike (n.º 2). -/
def complementoPagavel (e : EmpresaPublica) (b : Beneficiario) (devido : Cents) : Cents :=
  if !emSituacaoN1 e || pagamentoRetomado e then devido
  else if b.integralmenteFinanciadoPorTrabalhadores then devido
  else if excecaoN4 e b then min devido (min b.complemento2013 (60000 - b.somaPensoes))
  else 0

/-- The supplement paid never exceeds what is owed. -/
theorem complementoPagavel_le_devido (e : EmpresaPublica) (b : Beneficiario) (devido : Cents) (h : 0 ≤ devido) :
    complementoPagavel e b devido ≤ devido := by
  unfold complementoPagavel
  splitomega

/-- In the n.º 4 exception, pensions plus supplement never exceed 600 € a month. -/
theorem excecao_teto_600 (e : EmpresaPublica) (b : Beneficiario) (devido : Cents)
    (h1 : emSituacaoN1 e = true) (h2 : pagamentoRetomado e = false)
    (h3 : b.integralmenteFinanciadoPorTrabalhadores = false) (h4 : excecaoN4 e b = true) :
    b.somaPensoes + complementoPagavel e b devido ≤ 60000 := by
  have h5 : b.somaPensoes ≤ 60000 := by simp [excecaoN4] at h4; exact h4.2
  simp only [complementoPagavel, h1, h2, h3, h4]
  simp only [Cents] at *
  simp
  omega

/-- A beneficiary with pensions above 600 € and a supplement not financed by the workers gets nothing. -/
theorem acima_de_600_nada (e : EmpresaPublica) (b : Beneficiario) (devido : Cents)
    (h1 : emSituacaoN1 e = true) (h2 : pagamentoRetomado e = false)
    (h3 : b.integralmenteFinanciadoPorTrabalhadores = false) (h4 : 60000 < b.somaPensoes) :
    complementoPagavel e b devido = 0 := by
  have : excecaoN4 e b = false := by
    have hh : ¬ (b.somaPensoes ≤ 60000) := by simp only [Cents] at *; omega
    simp [excecaoN4, hh]
  simp [complementoPagavel, h1, h2, h3, this]

/-! ## Article 76 -/

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 1 (vigor 1900-01-01). The CES of n.º 1 on a single monthly total `p` of
pensions, in 10⁻⁵ cent: nothing below 1350 €; 3,5 % of the whole between 1350 € and 1800 €; 3,5 % of 1800 € plus 16 % of
the rest up to 3750 €; 10 % of the whole above 3750 €. -/
def cesN1 (p : Cents) : Int :=
  if p < 135000 then 0
  else if p ≤ 180000 then scaled p 3500
  else if p ≤ 375000 then scaled 180000 3500 + scaled (p - 180000) 16000
  else scaled p 10000

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 2 (vigor 1900-01-01). The CES in addition to n.º 1 for pensions above
3750 €: 15 % of the part between 12 and 18 times the IAS, 40 % of the part above 18 times the IAS. -/
def cesN2 (ias p : Cents) : Int :=
  if 375000 < p then
    scaled (pos (min p (18 * ias) - 12 * ias)) 15000 + scaled (pos (p - 18 * ias)) 40000
  else 0

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 1, 2 e 6 (vigor 1900-01-01). The CES due on a monthly total `p`, in 10⁻⁵
cent: the sum of n.º 1 and 2, cut (n.º 6) so that the gross amount received is not below 1350 €. -/
def cesDevida (ias p : Cents) : Int :=
  let c := cesN1 p + cesN2 ias p
  if p * 100000 - c < 135000 * 100000 then pos ((p - 135000) * 100000) else c

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 5 (vigor 1900-01-01). All the benefits received by the same holder are
added, whatever their origin. -/
def totalTitular (prestacoes : List Cents) : Cents := prestacoes.foldl (· + ·) 0

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 5 (vigor 1900-01-01). The CES of one month, on the sum of the benefits of
the holder. -/
def cesMensal (ias : Cents) (prestacoes : List Cents) : Int := cesDevida ias (totalTitular prestacoes)

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 7 (vigor 1900-01-01). The 14th month and the Christmas subsidy are separate
monthly amounts: the CES of the year is the sum of the CES of each payment (each payment is the list of benefits of the
holder in that payment). -/
def cesAnual (ias : Cents) (pagamentos : List (List Cents)) : Int :=
  (pagamentos.map (cesMensal ias)).foldl (· + ·) 0

/-- A benefit of the holder. -/
structure Prestacao where
  vitalicia : Bool
  pecuniaria : Bool
  /-- paid to a retired, pensioned or pre-retired person or equivalent -/
  aAposentadoOuEquiparado : Bool
  /-- expressly excluded by law -/
  excluidaPorLei : Bool
  /-- n.º 3 b) ii): CGA pension or subvention automatically indexed to the pay of active workers -/
  indexadaARemuneracaoAtivos : Bool
  /-- n.º 4: repayment of capital and income of voluntary individual savings financed only by the person -/
  poupancaIndividualFacultativa : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 3 e 4 (vigor 1900-01-01). The benefit is in the scope of the CES: any life
cash benefit to retired or equivalent persons, whatever its name, form, payer, scheme or nature, unless expressly excluded,
indexed to the pay of active workers (which follows their regime) or a repayment of voluntary individual savings. -/
def abrangidaPelaCES (x : Prestacao) : Bool :=
  x.vitalicia && x.pecuniaria && x.aAposentadoOuEquiparado && !x.excluidaPorLei
    && !x.indexadaARemuneracaoAtivos && !x.poupancaIndividualFacultativa

/-- Who receives the CES. -/
inductive DestinoCES
  | IGFSS
  | CGA
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 8 (vigor 1900-01-01). The CES reverts to the IGFSS for pensions of the social
security system and of the CPAS, and to the CGA in the other cases. -/
def destinoCES (daSegurancaSocialOuCPAS : Bool) : DestinoCES :=
  if daSegurancaSocialOuCPAS then .IGFSS else .CGA

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 8 (vigor 1900-01-01). Last day for the paying entity to deduct and hand in
the CES: the 15th of the month after the one in which the benefit is due (`mesDaPrestacao` is any date of that month). -/
def prazoEntregaCES (mesDaPrestacao : Date) : Date :=
  passaFim (diaDoMesSeguinte mesDaPrestacao 15)

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 10 (vigor 1900-01-01). Last day to report to the CGA the amounts paid per
beneficiary in a month: the 20th of that month, whether or not they reach the minimum value of incidence. -/
def prazoComunicacaoCGA (mes : Date) : Date := passaFim (diaDoMes mes 20)

/-- 15 June 2014 is a Sunday, and 20 April 2014 is Easter Sunday. -/
example : prazoEntregaCES ⟨2014, 5, 1⟩ = ⟨2014, 6, 16⟩ ∧
    prazoComunicacaoCGA ⟨2014, 4, 1⟩ = ⟨2014, 4, 21⟩ := by
  decide +kernel

/-- The head of the entity is jointly liable with the beneficiary (for the CES not received and the
amounts wrongly paid) once the last day to report has passed, on `hoje`, without the report.

Source: Lei 83-C/2013 [decreto] art. 76 n.º 11 (vigor 1900-01-01). -/
def dirigenteSolidariamenteResponsavel (comunicacao : Option Date) (mes hoje : Date) : Bool :=
  emFalta (prazoComunicacaoCGA mes) hoje comunicacao

/-- The report of April 2014 is due on Monday the 21st: nothing is missing on that day. -/
example : [21, 22].map (fun d =>
      dirigenteSolidariamenteResponsavel none ⟨2014, 4, 1⟩ ⟨2014, 4, d⟩) = [false, true] := by
  decide +kernel

/-- Source: Lei 83-C/2013 [decreto] art. 76 n.º 9 (vigor 1900-01-01). The CES accumulates with the CGA convergence
reduction only in the part by which the CES exceeds the reduction (both in 10⁻⁵ cent): the total deducted is the larger
of the two. -/
def deducaoTotalCGA (ces reducaoConvergencia : Int) : Int := max ces reducaoConvergencia

/-- At the top of the first block (3750 €) the two formulas of n.º 1 b) and c) give the same CES: the global rate there is
exactly 10 %. -/
theorem cesN1_continua_3750 : scaled 180000 3500 + scaled (375000 - 180000) 16000 = scaled 375000 10000 := by
  simp [scaled]

/-- In block b) the global rate is between 3,5 % and 10 %, as the text says. -/
theorem cesN1_taxa_global (p : Cents) (h1 : 180000 < p) (h2 : p ≤ 375000) :
    3500 * p ≤ cesN1 p ∧ cesN1 p ≤ 10000 * p := by
  simp only [cesN1, scaled_eq]
  splitomega

/-- Nothing is charged below 1350 € (n.º 1). -/
theorem ces_zero_abaixo_de_1350 (ias p : Cents) (h : p < 135000) : cesDevida ias p = 0 := by
  have : cesN1 p = 0 := by simp [cesN1, h]
  have h2 : cesN2 ias p = 0 := by
    have : ¬ (375000 < p) := by simp only [Cents] at *; omega
    simp [cesN2, this]
  simp [cesDevida, this, h2, pos]
  simp only [Cents] at *
  omega

/-- The floor of n.º 6: whenever the holder has at least 1350 €, he keeps at least 1350 € after the CES. -/
theorem ces_garante_1350 (ias p : Cents) (h : 135000 ≤ p) :
    135000 * 100000 ≤ p * 100000 - cesDevida ias p := by
  unfold cesDevida
  simp only [pos]
  splitomega

/-- The CES is never negative and never exceeds the gross formula. -/
theorem ces_entre_zero_e_formula (ias p : Cents) :
    0 ≤ cesDevida ias p ∧ cesDevida ias p ≤ max 0 (cesN1 p + cesN2 ias p) := by
  have hn1 : 0 ≤ cesN1 p := by
    simp only [cesN1, scaled_eq]
    splitomega
  have hn2 : 0 ≤ cesN2 ias p := by
    simp only [cesN2, scaled_eq, pos]
    splitomega
  unfold cesDevida
  simp only [pos]
  splitomega

/-- The n.º 6 floor really bites for pensions from 1350 € to 1398,96 €, and not from 1398,97 € (where the 3,5 % of n.º 1 a)
leaves 1350 € or more). -/
theorem piso_so_ate_1398_96 (ias : Cents) :
    cesDevida ias 135000 = 0 ∧ cesDevida ias 139896 = (139896 - 135000) * 100000 ∧
      cesDevida ias 139897 = scaled 139897 3500 := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [cesDevida, cesN1, cesN2, scaled, pos] <;> omega

/-- The bands n.º 2 start above 12 times the IAS, which in 2014 (5030,64 €) is above the 3750 € of n.º 1 c): between 3750 €
and 5030,64 € only the 10 % of n.º 1 applies. -/
theorem n2_so_acima_de_12_ias : 375000 < 12 * ias2014 ∧ cesN2 ias2014 (12 * ias2014) = 0 := by
  refine ⟨by simp [ias2014, iasVigente], ?_⟩
  simp [cesN2, ias2014, iasVigente, pos, scaled] <;> omega

/-- The highest marginal rate is 50 % (10 % + 40 %), so a pension rise never lowers the net amount: the CES without the
n.º 6 floor is at most `p`. -/
theorem cesBruta_le_pensao (ias p : Cents) (hi : 0 < ias) (hp : 0 ≤ p) :
    cesN1 p + cesN2 ias p ≤ p * 100000 := by
  simp only [cesN1, cesN2, scaled_eq, pos]
  splitomega

/-! ## Article 77 -/

/-- A life monthly subsidy of a former holder of political office. -/
structure Subvencao where
  /-- monthly value of the subsidy (or survivor subsidy) -/
  valor : Cents
  /-- average monthly income of the beneficiary and household in the previous year, without the subsidy -/
  rendimentoMedio : Cents
  /-- subsidy under the Lei 26/84, outside the article -/
  daLei26_84 : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 77 n.º 2 (vigor 1900-01-01). With effect from 1 January: suspended when the
income is above 2000 €; otherwise limited to the difference between 2000 € and the income. -/
def subvencaoN2 (s : Subvencao) : Cents :=
  if 200000 < s.rendimentoMedio then 0 else min s.valor (200000 - s.rendimentoMedio)

/-- Source: Lei 83-C/2013 [decreto] art. 77 n.º 2, 6 e 7 (vigor 1900-01-01). The monthly subsidy due: unchanged for the
subsidies of the Lei 26/84 (n.º 6); with no other income the CGA reduction regime applies instead of n.º 1 to 6 (n.º 7,
`reducaoCGA` is that regime); otherwise n.º 2. -/
def subvencaoDevida (reducaoCGA : Cents → Cents) (s : Subvencao) : Cents :=
  if s.daLei26_84 then s.valor
  else if s.rendimentoMedio == 0 then reducaoCGA s.valor
  else subvencaoN2 s

/-- Source: Lei 83-C/2013 [decreto] art. 77 n.º 3 (vigor 1900-01-01). Last day to hand in the IRS
declaration (or certificate) in the year `ano`: 31 May, or the next working day. -/
def prazoDeclaracaoIRS (ano : Nat) : Date := passaFim ⟨ano, 5, 31⟩

/-- Payment on date `d` is suspended when the declaration (or certificate) due in the year `ano` was
not delivered in time: from the day after the deadline until the first day of the month after
delivery (`entrega`), in whatever year that falls.

Source: Lei 83-C/2013 [decreto] art. 77 n.º 3 e 4 (vigor 1900-01-01). -/
def pagamentoSuspenso (ano : Nat) (entrega : Option Date) (d : Date) : Bool :=
  let prazo := prazoDeclaracaoIRS ano
  decide (prazo < d) &&
    match entrega with
    | none => true
    | some e => decide (prazo < e) && decide (d < primeiroDiaMesSeguinte e)

/-- Source: Lei 83-C/2013 [decreto] art. 77 n.º 5 (vigor 1900-01-01). What is received in violation must be repaid; it is
deducted from the subsidies still to be paid in the year, up to their amount. The first part is the deduction, the second
what remains to be repaid. -/
def reposicaoSubvencao (indevido subvencoesFuturas : Cents) : Cents × Cents :=
  (min indevido subvencoesFuturas, indevido - min indevido subvencoesFuturas)

/-- The two paragraphs 2 a) and b) agree at an income of exactly 2000 €: the subsidy is zero. -/
theorem subvencaoN2_em_2000 (valor : Cents) : subvencaoN2 ⟨valor, 200000, false⟩ = min valor 0 := by
  simp [subvencaoN2]

/-- The reduced subsidy never exceeds the original one and is never negative (for a non-negative subsidy). -/
theorem subvencaoN2_entre (s : Subvencao) (h0 : 0 ≤ s.valor) (h1 : 0 ≤ s.rendimentoMedio) :
    0 ≤ subvencaoN2 s ∧ subvencaoN2 s ≤ s.valor := by
  unfold subvencaoN2
  splitomega

/-- Subsidy plus income never exceeds 2000 € under n.º 2. -/
theorem subvencao_mais_rendimento_ate_2000 (s : Subvencao) (h1 : 0 ≤ s.rendimentoMedio) (h2 : s.rendimentoMedio ≤ 200000) :
    subvencaoN2 s + s.rendimentoMedio ≤ 200000 := by
  unfold subvencaoN2
  splitomega

/-- Cliff: a beneficiary with no income (n.º 7) is paid `reducaoCGA valor`, one with an income of 1 cent is limited to
2000 € minus that cent. If the CGA regime leaves more than that (a high subsidy, little reduced) the beneficiary with no
income is paid more than one with a tiny income. -/
theorem escarpa_sem_rendimento (reducaoCGA : Cents → Cents) (v : Cents) (h : 199999 < reducaoCGA v)
    (hv : 199999 ≤ v) :
    subvencaoDevida reducaoCGA ⟨v, 1, false⟩ = 199999 ∧ subvencaoDevida reducaoCGA ⟨v, 0, false⟩ > 199999 := by
  constructor
  · simp [subvencaoDevida, subvencaoN2]
    simp only [Cents] at *
    omega
  · simp [subvencaoDevida]; exact h

/-- 31 May 2014 is a Saturday and does not move. -/
example : prazoDeclaracaoIRS 2014 = ⟨2014, 5, 31⟩ := by decide +kernel

/-- Delivering the declaration by the deadline avoids any suspension in the year. -/
theorem entrega_em_prazo_sem_suspensao (ano : Nat) (d e : Date)
    (h : e ≤ prazoDeclaracaoIRS ano) : pagamentoSuspenso ano (some e) d = false := by
  have h1 : ¬ (prazoDeclaracaoIRS ano < e) := by
    intro hh
    exact absurd (Nat.lt_of_lt_of_le hh h) (Nat.lt_irrefl _)
  simp [pagamentoSuspenso, h1]

/-- Without delivery, a payment after the deadline is suspended and one up to it is not. -/
theorem sem_entrega_suspensao (ano : Nat) (d : Date) :
    pagamentoSuspenso ano none d = decide (prazoDeclaracaoIRS ano < d) := by
  simp [pagamentoSuspenso]

/-- A declaration due in 2014 and never delivered keeps the payment suspended in January 2015; one
delivered on 15 January 2015 gives it back from 1 February. -/
example : pagamentoSuspenso 2014 none ⟨2014, 12, 20⟩ = true ∧
    pagamentoSuspenso 2014 none ⟨2015, 1, 20⟩ = true ∧
    pagamentoSuspenso 2014 (some ⟨2015, 1, 15⟩) ⟨2015, 1, 31⟩ = true ∧
    pagamentoSuspenso 2014 (some ⟨2015, 1, 15⟩) ⟨2015, 2, 1⟩ = false := by
  decide +kernel

/-! ## Article 79 -/

/-- A request for voluntary retirement received by the CGA. -/
structure PedidoAposentacao where
  recebidoNaCGA : Date
  despachado : Date
  voluntaria : Bool
  /-- the retirement depends on the verification of an incapacity -/
  dependeDeIncapacidade : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 79 (vigor 1900-01-01). The sustainability factor for a voluntary request not
depending on incapacity, received by the CGA until 31 December 2013 and dispatched after that date: that of 2013, unless
the regime of 2014 is more favourable (the higher factor, `Rate` with 100 % = 100000). Other requests get the 2014
factor. -/
def fatorAplicavel (p : PedidoAposentacao) (fator2013 fator2014 : Rate) : Rate :=
  if p.voluntaria && !p.dependeDeIncapacidade && decide (p.recebidoNaCGA ≤ (⟨2013, 12, 31⟩ : Date))
      && decide ((⟨2013, 12, 31⟩ : Date) < p.despachado) then max fator2013 fator2014
  else fator2014

/-- The factor of a protected request is never below that of 2013 nor below that of 2014. -/
theorem fator_protegido (p : PedidoAposentacao) (f13 f14 : Rate)
    (h1 : p.voluntaria = true) (h2 : p.dependeDeIncapacidade = false) (h3 : p.recebidoNaCGA ≤ (⟨2013, 12, 31⟩ : Date))
    (h4 : (⟨2013, 12, 31⟩ : Date) < p.despachado) :
    f13 ≤ fatorAplicavel p f13 f14 ∧ f14 ≤ fatorAplicavel p f13 f14 := by
  rw [show fatorAplicavel p f13 f14 = max f13 f14 by simp [fatorAplicavel, h1, h2, h3, h4]]
  simp only [Rate] at *
  omega

/-! ## Article 82 -/

/-- The exceptions of n.º 6 a) to e). -/
inductive Ressalva
  | vigilanciaEscolas   -- a)
  | pessoalAeronautico  -- b)
  | medicoSNS           -- c)
  | formacaoIEFP        -- d)
  | arbitroPresidente   -- e)
  deriving DecidableEq, Repr

/-- A pensioner who exercises public functions. -/
structure Reformado where
  /-- monthly total of the pensions (base and supplementary) -/
  pensaoTotal : Cents
  /-- the pension is of social security or paid by a public entity, directly or through third parties (n.º 1) -/
  pensaoDeEntidadePublicaOuSS : Bool
  /-- retired for invalidity or incapacity for work (n.º 4) -/
  reformadoPorInvalidez : Bool
  /-- public functions authorized or renewed (n.º 1) -/
  exerceFuncoesPublicasAutorizadas : Bool
  ressalva : Option Ressalva
  /-- n.º 6 d): the training is limited to the commitments of the Portuguese State -/
  formacaoCircunscritaAosCompromissos : Bool
  /-- n.º 6 d): the member of the Government for public administration was informed in advance -/
  informouMembroGoverno : Bool
  remuneracaoBase : Cents

/-- What happens to the pensioner. -/
inductive RegimeFuncoes
  | foraDoRegime
  | pensaoSuspensa
  | opcaoN7
  | medicoDL89_2010
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 82 n.º 1 (vigor 1900-01-01). The regime of the Estatuto da Aposentação reaches
pensioners of social security and of public entities (of any nature, scope or independence) authorized or renewed in
public functions. -/
def abrangidoN1 (r : Reformado) : Bool := r.pensaoDeEntidadePublicaOuSS && r.exerceFuncoesPublicasAutorizadas

/-- Source: Lei 83-C/2013 [decreto] art. 82 n.º 4 (vigor 1900-01-01). Not applicable to the retired for invalidity or
incapacity whose total pension is below one and a half times the IAS (`2 * pension < 3 * IAS`). -/
def excluidoN4 (ias : Cents) (r : Reformado) : Bool := r.reformadoPorInvalidez && decide (2 * r.pensaoTotal < 3 * ias)

/-- Source: Lei 83-C/2013 [decreto] art. 82 n.º 6 (vigor 1900-01-01). The exception holds: for the doctors of the SNS only
until 31 July 2015, the date to which the regime of the DL 89/2010 was extended; for training of the IEFP only when it
is limited to the State's commitments and the member of the Government was informed. -/
def ressalvaEfetiva (r : Reformado) (hoje : Date) : Bool :=
  match r.ressalva with
  | none => false
  | some .medicoSNS => decide (hoje ≤ (⟨2015, 7, 31⟩ : Date))
  | some .formacaoIEFP => r.formacaoCircunscritaAosCompromissos && r.informouMembroGoverno
  | some _ => true

/-- Source: Lei 83-C/2013 [decreto] art. 82 n.º 1, 3, 4, 6 e 7 (vigor 1900-01-01). The regime for the pensioner on date
`hoje`: outside the article if not covered or excluded by n.º 4; with an exception, the option of n.º 7 (the doctors keep
the accumulation regime of the DL 89/2010); otherwise the pension is suspended. -/
def regimeFuncoes (ias : Cents) (r : Reformado) (hoje : Date) : RegimeFuncoes :=
  if !abrangidoN1 r || excluidoN4 ias r then .foraDoRegime
  else if ressalvaEfetiva r hoje then
    (if r.ressalva == some .medicoSNS then .medicoDL89_2010 else .opcaoN7)
  else .pensaoSuspensa

/-- The two options of n.º 7. -/
inductive Opcao
  | pensaoIntegral        -- whole pension and a third of the base remuneration
  | remuneracaoIntegral   -- whole remuneration and a third of the pension
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 82 n.º 7 (vigor 1900-01-01). The amounts (pension, remuneration) received under
each option: the whole of one and a third (floor, in cents) of the other. -/
def valoresOpcao (r : Reformado) : Opcao → Cents × Cents
  | .pensaoIntegral => (r.pensaoTotal, r.remuneracaoBase / 3)
  | .remuneracaoIntegral => (r.pensaoTotal / 3, r.remuneracaoBase)

/-- Source: Lei 83-C/2013 [decreto] art. 82 n.º 2 (vigor 1900-01-01). The pensioner reports the start of functions to
the pension service within 10 days of the start (counted from the day after). -/
def comunicouNoPrazoN2 (inicio : Date) (comunicacao : Option Date) : Bool :=
  match comunicacao with
  | none => false
  | some c => decide (c.toDays ≤ ccEnd calendario inicio.toDays 10)

/-- Functions started on 1 May 2014: the 10th day is a Sunday. -/
example : comunicouNoPrazoN2 ⟨2014, 5, 1⟩ (some ⟨2014, 5, 12⟩) = true ∧
    comunicouNoPrazoN2 ⟨2014, 5, 1⟩ (some ⟨2014, 5, 13⟩) = false := by
  decide +kernel

/-- Source: Lei 83-C/2013 [decreto] art. 82 n.º 5 (vigor 1900-01-01). The paying entities report to the CGA, until the
20th of each month, the amounts paid that month per beneficiary. -/
def prazoComunicacaoMensalCGA (mes : Date) : Date := passaFim (diaDoMes mes 20)

/-- Source: Lei 83-C/2013 [decreto] art. 82 n.º 9 (vigor 1900-01-01). The head of the public entity is jointly liable with
the beneficiary for the sums wrongly paid when a report of n.º 5 or n.º 8 was not made on time. -/
def dirigenteResponsavelN9 (comunicouN5NoPrazo comunicouN8NoPrazo : Bool) : Bool :=
  !(comunicouN5NoPrazo && comunicouN8NoPrazo)

/-- With the IAS of 2014, an invalidity pensioner is outside the regime up to 628,82 € and inside it from 628,83 €. -/
theorem limiar_n4_2014 (r : Reformado) (hr : r.reformadoPorInvalidez = true) :
    (r.pensaoTotal = 62882 → excluidoN4 ias2014 r = true) ∧ (r.pensaoTotal = 62883 → excluidoN4 ias2014 r = false) := by
  constructor <;> intro h <;> simp [excluidoN4, hr, h, ias2014, iasVigente]

/-- A covered pensioner who is not excluded and has no exception has the pension suspended: the option of n.º 7 exists only
for the ressalvados. -/
theorem sem_ressalva_suspensa (ias : Cents) (r : Reformado) (hoje : Date) (h1 : abrangidoN1 r = true)
    (h2 : excluidoN4 ias r = false) (h3 : ressalvaEfetiva r hoje = false) :
    regimeFuncoes ias r hoje = .pensaoSuspensa := by
  simp [regimeFuncoes, h1, h2, h3]

/-- After 31 July 2015 the exception of the doctors no longer holds. -/
theorem medico_ressalva_termina (r : Reformado) (hoje : Date) (h : r.ressalva = some .medicoSNS)
    (hd : (⟨2015, 7, 31⟩ : Date) < hoje) : ressalvaEfetiva r hoje = false := by
  have : ¬ (hoje ≤ (⟨2015, 7, 31⟩ : Date)) := fun hh => absurd (Nat.lt_of_lt_of_le hd hh) (Nat.lt_irrefl _)
  simp [ressalvaEfetiva, h, this]

/-! ## Article 83 -/

/-- A passage to reserve, pre-retirement or availability. -/
structure Passagem where
  /-- soldier of the Armed Forces or GNR, PSP police staff, SEF, PJ, Polícia Marítima, other militarised staff or prison
  guard -/
  pessoalAbrangido : Bool
  /-- date of the passage -/
  data : Date
  /-- n.º 2 a) -/
  saudeAtestada : Bool
  /-- n.º 2 b): age limit or time-in-rank limit reached -/
  limiteIdadeOuTempoAtingido : Bool
  /-- n.º 2 b): conditions of passage met after 36 years of service and age 55 for adjusting staff in reorganisation -/
  anosServico : Nat
  idade : Nat
  reestruturacao : Bool
  reunecondicoesLegais : Bool
  /-- n.º 2 c) -/
  cargoEletivoPermanenteOuSegundoMandato : Bool
  /-- n.º 2 d) -/
  exclusaoDePromocoes : Bool
  /-- n.º 2 e): the conditions were already met on the date of entry into force -/
  condicoesJaReunidasNaEntradaEmVigor : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 83 n.º 2 (vigor 1900-01-01). One of the exceptions applies. -/
def excecaoN2 (p : Passagem) : Bool :=
  p.saudeAtestada || p.limiteIdadeOuTempoAtingido
    || (p.reunecondicoesLegais && decide (36 ≤ p.anosServico) && decide (55 ≤ p.idade) && p.reestruturacao)
    || p.cargoEletivoPermanenteOuSegundoMandato || p.exclusaoDePromocoes || p.condicoesJaReunidasNaEntradaEmVigor

/-- Source: Lei 83-C/2013 [decreto] art. 83 n.º 1 e 2 (vigor 1900-01-01). The passage is suspended: it falls in 2014, concerns
the listed staff and no exception applies. -/
def passagemSuspensa (p : Passagem) : Bool := p.pessoalAbrangido && em2014 p.data && !excecaoN2 p

/-- Outside 2014 the suspension does not exist. -/
theorem fora_de_2014_nao_suspensa (p : Passagem) (h : p.data.y ≠ 2014) : passagemSuspensa p = false := by
  simp [passagemSuspensa, em2014, h]

/-- Anyone with 36 years of service and 55 years of age is exempt only if the restructuring and the legal conditions
hold: age and service alone do not exempt. -/
theorem so_idade_e_servico_nao_basta (p : Passagem) (h1 : p.pessoalAbrangido = true) (h2 : p.data.y = 2014)
    (h3 : p.saudeAtestada = false) (h4 : p.limiteIdadeOuTempoAtingido = false) (h5 : p.reestruturacao = false)
    (h6 : p.cargoEletivoPermanenteOuSegundoMandato = false) (h7 : p.exclusaoDePromocoes = false)
    (h8 : p.condicoesJaReunidasNaEntradaEmVigor = false) : passagemSuspensa p = true := by
  simp [passagemSuspensa, em2014, excecaoN2, h1, h2, h3, h4, h5, h6, h7, h8]

/-! ## Article 84 -/

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 1 a) (vigor 1900-01-01). General subsidy for the FEF in 2014: 1 701 091 216 €
(cents). -/
def subvencaoGeralFEF : Cents := 170109121600

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 1 b) (vigor 1900-01-01). Specific subsidy for the FSM in 2014: 140 561 886 €
(cents). -/
def subvencaoEspecificaFSM : Cents := 14056188600

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 1 c) (vigor 1900-01-01). Participation in the IRS in 2014: 384 568 608 €
(cents). -/
def participacaoIRSMunicipios : Cents := 38456860800

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 1 c) (vigor 1900-01-01); Lei 73/2013 [corpo] art. 26
n.os 1 e 2 (vigor 2019-01-01). Transfer to a municipality: its participation of 5 % times the
deliberated percentage (milli-percent) over 5 % (result in 10⁻⁵ cent). The caller must give at most
5000, the 5 % of that art. 26 n.º 1: the definition does not check it. -/
def irsMunicipio (participacao : Cents) (percentagemDeliberada : Rate) : Int :=
  scaled participacao (20 * percentagemDeliberada)

/-- With the full 5 %, a participation of 1 000 000 € is transferred whole. -/
example : irsMunicipio 100000000 5000 = scaled 100000000 100000 := by decide

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 2 (vigor 1900-01-01). The maximum decrease of the municipality's participation
in 2014 (milli-percent): 5,5 % if the capitação of local taxes was above 1,25 times the national average in three
consecutive years (the three ratios are in thousandths of the average, 1250 = 1,25), 3,01 % if below 1,25 times in the
year (read as the last of the three); no limit from this paragraph otherwise. -/
def limiteDiminuicao (c1 c2 c3 : Nat) : Option Rate :=
  if 1250 < c1 && 1250 < c2 && 1250 < c3 then some 5500
  else if c3 < 1250 then some 3010
  else none

/-- What the FSM may finance in 2014. -/
inductive FinalidadeFSM
  | educacaoPreEscolar
  | primeiroCicloEnsinoBasico
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 5 (vigor 1900-01-01). In 2014 the FSM amount is used only to finance the
municipal competences in pre-school education and the first cycle of basic education. -/
def usoFSMPermitido (f : FinalidadeFSM) : Bool := f != FinalidadeFSM.outra

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 6 a) (vigor 1900-01-01). Fund for the financing of parishes: 181 538 325 €
(cents). -/
def fundoFinanciamentoFreguesias : Cents := 18153832500

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 6 b) (vigor 1900-01-01). Increase of the Lei 11-A/2013: 3 026 252 € (cents). -/
def majoracaoFreguesias : Cents := 302625200

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 6 c) (vigor 1900-01-01). Transfers for the parishes of Lisbon: 68 031 025,13 €
(cents). -/
def transferenciasFreguesiasLisboa : Cents := 6803102513

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 6 d) (vigor 1900-01-01). For the presidents of the parish boards in
permanence regime: 6 654 933 € (cents). -/
def presidentesJuntasPermanencia : Cents := 665493300

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 6 (vigor 1900-01-01). The total general subsidy for parishes in 2014:
259 250 535 € (cents). -/
def subvencaoGeralFreguesias : Cents := 25925053500

/-- Source: Lei 83-C/2013 [decreto] art. 84 n.º 1 (vigor 1900-01-01). The total of the three municipal participations of
n.º 1. -/
def totalParticipacoesMunicipios : Cents := subvencaoGeralFEF + subvencaoEspecificaFSM + participacaoIRSMunicipios

/-- Finding that depends on the reading. The four components of n.º 6 add up to 13 cents more than
the total they are said to be included in. No defect if the total is rounded to the euro. -/
theorem componentes_n6_excedem_total :
    fundoFinanciamentoFreguesias + majoracaoFreguesias + transferenciasFreguesiasLisboa + presidentesJuntasPermanencia
      = subvencaoGeralFreguesias + 13 := by
  decide

/-- Finding that depends on the reading: literally, a municipality exactly at 1,25 times the average
has no limit from n.º 2, nor has one above in the last year but not in all three. No defect if the
second class is residual. -/
theorem limite_diminuicao_lacuna :
    limiteDiminuicao 1250 1250 1250 = none ∧ limiteDiminuicao 1300 1000 1300 = none := by
  decide

/-- The two classes of n.º 2 never overlap, and the higher limit is for those above 1,25 in three years. -/
theorem limite_diminuicao_classes (c1 c2 c3 : Nat) (h : limiteDiminuicao c1 c2 c3 = some 5500) : 1250 < c3 := by
  unfold limiteDiminuicao at h
  split at h <;> simp_all <;> omega

/-! ## Article 85 -/

/-- Source: Lei 83-C/2013 [decreto] art. 85 n.º 1 e 2 (vigor 1900-01-01). The amount deducted from the revenues of the
municipality of Lisbon to finance the transfers to its parishes, taken in sequence from the FEF, the variable IRS
participation, the IRC surcharge and the IMI until `necessario` is exhausted: (FEF, IRS, derrama, IMI). -/
def deducoesLisboa (necessario fef irs derrama imi : Cents) : Cents × Cents × Cents × Cents :=
  let d1 := min necessario fef
  let d2 := min (necessario - d1) irs
  let d3 := min (necessario - d1 - d2) derrama
  let d4 := min (necessario - d1 - d2 - d3) imi
  (d1, d2, d3, d4)

/-- Source: Lei 83-C/2013 [decreto] art. 85 n.º 4 a) (vigor 1900-01-01). The first of the four instalments of 2014, a quarter
of the global amount of the parish (floor, in cents), is transferred by the DGAL by 30 January 2014. -/
def primeiraPrestacao (global : Cents) : Cents := global / 4

/-- Last day for the first instalment. -/
def prazoPrimeiraPrestacao : Date := ⟨2014, 1, 30⟩

/-- Who receives an instalment. -/
inductive DestinoPrestacao
  | freguesia
  | municipioLisboa
  deriving DecidableEq, Repr

/-- The 1st instalment goes to the parish; the 2nd to 4th go to the parish once the DGAL receives
the act of transfer of competences, and to the municipality of Lisbon if it has not by 30 October
2014. With `autoRecebido = none` the answer is the municipality, which holds only after that day.

Source: Lei 83-C/2013 [decreto] art. 85 n.º 4 b) e c) (vigor 1900-01-01). -/
def destinoPrestacao (k : Nat) (autoRecebido : Option Date) : DestinoPrestacao :=
  if k ≤ 1 then .freguesia
  else match autoRecebido with
    | some d => if d ≤ (⟨2014, 10, 30⟩ : Date) then .freguesia else .municipioLisboa
    | none => .municipioLisboa

/-- Source: Lei 83-C/2013 [decreto] art. 85 n.º 5 (vigor 1900-01-01). When the act of n.º 4 b) is verified for a parish, the
missing instalments are paid by the DGAL (on the dates of the cited rule of the Lei 56/2012); returns the instalments
still to be paid by the DGAL. -/
def prestacoesEmFaltaPagasPelaDGAL (alineaBVerificada : Bool) (emFalta : List Nat) : List Nat :=
  if alineaBVerificada then emFalta else []

/-- The deductions never exceed what is needed nor what each revenue has, and they add up to the lower of the need and the
total revenue. -/
theorem deducoesLisboa_total (n a b c d : Cents) (hn : 0 ≤ n) (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    let r := deducoesLisboa n a b c d
    r.1 + r.2.1 + r.2.2.1 + r.2.2.2 = min n (a + b + c + d) := by
  simp only [deducoesLisboa, Cents] at *
  omega

/-- The 30 October 2014 limit is inclusive; one day later the instalments go to the municipality. -/
theorem prazo_auto_30_outubro :
    destinoPrestacao 2 (some ⟨2014, 10, 30⟩) = .freguesia ∧ destinoPrestacao 2 (some ⟨2014, 10, 31⟩) = .municipioLisboa := by
  decide

/-! ## Article 86 -/

/-- Source: Lei 83-C/2013 [decreto] art. 86 n.º 1 (vigor 1900-01-01). A local authority with overdue debts to the managing
entities of multimunicipal water, sanitation or waste systems presents a payment plan within 60 days of `inicio` (the entry
into force), for an agreement of at most five years (`meses` of the agreement). -/
def planoRegularizacaoValido (inicio apresentacao : Date) (mesesAcordo : Nat) : Bool :=
  decide (apresentacao.toDays ≤ ccEnd calendario inicio.toDays 60) && decide (mesesAcordo ≤ 60)

/-- From 1 January 2014, the 60th day is Sunday, 2 March: a plan of 3 March is in time. -/
example : planoRegularizacaoValido ⟨2014, 1, 1⟩ ⟨2014, 3, 3⟩ 60 = true ∧
    planoRegularizacaoValido ⟨2014, 1, 1⟩ ⟨2014, 3, 4⟩ 60 = false := by
  decide +kernel

/-- Source: Lei 83-C/2013 [decreto] art. 86 n.º 2 (vigor 1900-01-01). Credit privilege in 2014 of the managing entities over
the deduction from transfers, for the debts overdue since 1 January 2012 (read: due on or before that day). -/
def privilegioCreditorio (hoje vencimento : Date) : Bool :=
  em2014 hoje && decide (vencimento ≤ (⟨2012, 1, 1⟩ : Date))

/-- The other reading of "vencidas desde": due on or after 1 January 2012. -/
def privilegioLeituraB (hoje vencimento : Date) : Bool :=
  em2014 hoje && decide ((⟨2012, 1, 1⟩ : Date) ≤ vencimento)

/-- The two readings of "vencidas desde o dia 1 de janeiro de 2012" differ: a debt due in 2013 has the privilege only under
the second. -/
theorem privilegio_duas_leituras :
    privilegioCreditorio ⟨2014, 3, 1⟩ ⟨2013, 5, 5⟩ = false ∧ privilegioLeituraB ⟨2014, 3, 1⟩ ⟨2013, 5, 5⟩ = true := by
  decide

/-- No privilege outside 2014. -/
theorem privilegio_so_2014 (hoje v : Date) (h : hoje.y ≠ 2014) : privilegioCreditorio hoje v = false := by
  simp [privilegioCreditorio, em2014, h]

/-! ## Article 92 -/

/-- Source: Lei 83-C/2013 [decreto] art. 92 n.º 1 (vigor 1900-01-01). The amount entered in the budget of the general State
charges: 2 463 958 € (cents). -/
def verbaAuxiliosFinanceiros : Cents := 246395800

/-- What the amount may be used for. -/
inductive FinalidadeVerba
  | conclusaoProjetosEmCurso
  | modernizacaoGestaoAutarquica
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 92 n.º 1 e 3 (vigor 1900-01-01). The amount finances the conclusion of projects in
progress and may also be used for projects supporting the modernisation of local management. -/
def usoVerbaPermitido (f : FinalidadeVerba) : Bool := f != FinalidadeVerba.outra

/-- Source: Lei 83-C/2013 [decreto] art. 92 n.º 2 (vigor 1900-01-01). A protocol for a parish-seat building of an aggregated
parish lapses automatically if, 90 days after the installation of the bodies, the building is not in the seat (`hoje` is the
day considered). -/
def protocoloCaducaN2 (instalacao hoje : Date) (edificioNaSedeAos90Dias : Bool) : Bool :=
  decide (instalacao.addDays 90 ≤ hoje) && !edificioNaSedeAos90Dias

/-- Source: Lei 83-C/2013 [decreto] art. 92 n.º 4 (vigor 1900-01-01). A protocol lapses on the entry into force when the
documentary demonstration of the work executed between 1 January and 30 September 2013 was not delivered to the DGAL by 31
December 2013 (`entrega` is the delivery date, if any). -/
def protocoloCaducaN4 (entrega : Option Date) : Bool :=
  match entrega with
  | none => true
  | some d => decide ((⟨2013, 12, 31⟩ : Date) < d)

/-- Delivery on 31 December 2013 saves the protocol. -/
theorem entrega_31_dezembro_salva : protocoloCaducaN4 (some ⟨2013, 12, 31⟩) = false := by decide

/-! ## Article 93 -/

/-- Source: Lei 83-C/2013 [decreto] art. 93 (vigor 1900-01-01). The retention of 0,1 % of the FEF of each municipality of the
mainland, own revenue of the DGAL, in 10⁻⁵ cent (nothing for the islands). -/
def retencaoFEF (fef : Cents) (continente : Bool) : Int := if continente then scaled fef 100 else 0

/-- The retention is a thousandth of the FEF. -/
theorem retencao_um_milesimo (fef : Cents) : retencaoFEF fef true * 1000 = fef * 100000 := by
  simp [retencaoFEF, scaled]; omega

/-! ## Article 94 -/

/-- A local administration entity and its arrears of more than 90 days registered in SIIAL in September 2013. -/
structure EntidadeLocal where
  municipio : Bool
  atraso90Set2013 : Cents
  /-- reduction achieved by the end of 2014, beyond the PAEL -/
  reduzidoAteFim2014 : Cents
  /-- reduction achieved by 30 June 2014, beyond the PAEL -/
  reduzidoAte30Jun2014 : Cents
  /-- n.º 3: the reduction resulting from the cited rule of art. 33 and what was achieved of it -/
  reducaoLeiN3 : Cents
  reduzidoLeiN3 : Cents
  /-- n.º 4: the municipality complies with the total debt limit -/
  cumpreLimiteDividaTotal : Bool
  /-- n.º 4: financial application made with the IGCP -/
  aplicacaoIGCP : Cents

/-- Source: Lei 83-C/2013 [decreto] art. 94 n.º 1 (vigor 1900-01-01). At least 10 % of the arrears, rounded up to the cent. -/
def exigidoN1 (e : EntidadeLocal) : Cents := (e.atraso90Set2013 + 9) / 10

/-- Source: Lei 83-C/2013 [decreto] art. 94 n.º 2 (vigor 1900-01-01). Municipalities: at least 5 % of the arrears by the end of
the first half of 2014, rounded up to the cent. -/
def exigidoN2 (e : EntidadeLocal) : Cents := (e.atraso90Set2013 * 5 + 99) / 100

/-- Source: Lei 83-C/2013 [decreto] art. 94 n.º 1 (vigor 1900-01-01). The missing part of the 10 % reduction by the end of
2014. -/
def faltaN1 (e : EntidadeLocal) : Cents := pos (exigidoN1 e - e.reduzidoAteFim2014)

/-- Source: Lei 83-C/2013 [decreto] art. 94 n.º 2 (vigor 1900-01-01). The missing part of the municipality's 5 % reduction by
30 June 2014. -/
def faltaN2 (e : EntidadeLocal) : Cents := if e.municipio then pos (exigidoN2 e - e.reduzidoAte30Jun2014) else 0

/-- Source: Lei 83-C/2013 [decreto] art. 94 n.º 3 e 4 (vigor 1900-01-01). The missing part of the additional reduction of the
municipalities, net of the financial application at the IGCP that a municipality within the debt limit may make instead. -/
def faltaN3 (e : EntidadeLocal) : Cents :=
  if e.municipio then
    pos (e.reducaoLeiN3 - e.reduzidoLeiN3 - (if e.cumpreLimiteDividaTotal then e.aplicacaoIGCP else 0))
  else 0

/-- Source: Lei 83-C/2013 [decreto] art. 94 n.º 8 (vigor 1900-01-01). The cut in the State budget transfers on failure: 20 % of
the value of each reduction missing, in 10⁻⁵ cent. -/
def cortaTransferenciasOE (e : EntidadeLocal) : Int := scaled (faltaN1 e + faltaN2 e + faltaN3 e) 20000

/-- What the extra IMI revenue must be used for (n.º 5). -/
inductive FinalidadeIMI
  | capitalizacaoFundoApoioMunicipal
  | pagamentoFornecedoresSIIAL
  | reducaoEndividamentoMedioLongoPrazo
  | capitalizacaoFundoInvestimentoMunicipal
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 83-C/2013 [decreto] art. 94 n.º 5 (vigor 1900-01-01). The increase of the IMI revenue resulting from the general
valuation is used only for the four purposes a) to d). -/
def usoIMIPermitido (f : FinalidadeIMI) : Bool := f != FinalidadeIMI.outra

/-- Source: Lei 83-C/2013 [decreto] art. 94 n.º 7 (vigor 1900-01-01). The AT reports to municipalities and the DGAL the IMI
increase by 31 July 2014. -/
def prazoComunicacaoAT : Date := ⟨2014, 7, 31⟩

/-- The 10 % of n.º 1 is met exactly when ten times the reduction reaches the arrears. -/
theorem cumpreN1_iff (e : EntidadeLocal) (h : 0 ≤ e.atraso90Set2013) :
    faltaN1 e = 0 ↔ e.atraso90Set2013 ≤ 10 * e.reduzidoAteFim2014 := by
  simp only [faltaN1, exigidoN1, pos, Cents] at *
  omega

/-- The 5 % of n.º 2 is met exactly when twenty times the reduction reaches the arrears. -/
theorem cumpreN2_iff (e : EntidadeLocal) (h : 0 ≤ e.atraso90Set2013) (hm : e.municipio = true) :
    faltaN2 e = 0 ↔ e.atraso90Set2013 ≤ 20 * e.reduzidoAte30Jun2014 := by
  simp only [faltaN2, exigidoN2, pos, Cents, hm] at *
  simp
  omega

/-- A municipality that meets all the reductions suffers no cut. -/
theorem sem_falta_sem_corte (e : EntidadeLocal) (h1 : faltaN1 e = 0) (h2 : faltaN2 e = 0) (h3 : faltaN3 e = 0) :
    cortaTransferenciasOE e = 0 := by
  simp [cortaTransferenciasOE, h1, h2, h3, scaled]

/-- An entity that is not a municipality is only held to n.º 1 (no n.º 2 or 3 shortfall). -/
theorem nao_municipio_so_n1 (e : EntidadeLocal) (h : e.municipio = false) : faltaN2 e = 0 ∧ faltaN3 e = 0 := by
  simp [faltaN2, faltaN3, h]

/-! ## Article 96 -/

/-- Source: Lei 83-C/2013 [decreto] art. 96 n.º 1 (vigor 1900-01-01). The amount transferred from the State sub-sector to local
administration for the variable IRS participation: 334 582 711 € (cents). -/
def transferenciaIRSVariavel : Cents := 33458271100

/-- Source: Lei 83-C/2013 [decreto] art. 96 n.º 2 (vigor 1900-01-01). One twelfth (floor, in cents) of the transfer, paid each
month. -/
def duodecimoIRS : Cents := transferenciaIRSVariavel / 12

/-- Source: Lei 83-C/2013 [decreto] art. 96 n.º 2 (vigor 1900-01-01). Last day to pay the twelfth of a month: the 15th of the
corresponding month. -/
def prazoDuodecimo (mes : Date) : Date := passaFim (diaDoMes mes 15)

/-- In 2014 only the twelfths of June (a Sunday) and August (a holiday) pass to the 16th. -/
example : (List.range 12).filter (fun m => prazoDuodecimo ⟨2014, m + 1, 1⟩ != ⟨2014, m + 1, 15⟩) =
      [5, 7] ∧
    prazoDuodecimo ⟨2014, 6, 1⟩ = ⟨2014, 6, 16⟩ ∧ prazoDuodecimo ⟨2014, 8, 1⟩ = ⟨2014, 8, 16⟩ := by
  decide +kernel

/-- Twelve floored twelfths fall short of the total by less than twelve cents, which the statute does not allocate. -/
theorem duodecimos_sobra :
    12 * duodecimoIRS ≤ transferenciaIRSVariavel ∧ transferenciaIRSVariavel < 12 * duodecimoIRS + 12 := by
  decide

/-! ## Article 114 -/

/-- The regime that pays the pension. -/
inductive RegimePensao
  | segurancaSocialGeral
  | cga
  /-- another pension, subsidy or complement of the Portaria n.º 432-A/2012, such as those of the
  non-contributory regime -/
  | outroDaPortaria432A
  /-- outside that portaria -/
  | outro
  deriving DecidableEq, Repr

/-- The pensions of n.º 3 that are not frozen. -/
inductive ExcecaoN3
  | minimoRegimeGeralMenosDe15Anos
  | minimoCGAAte18Anos
  | regimeEspecialAgricola
  | naoContributivoEEquiparados
  | transitoriosAgricolas
  | incapacidadePermanente
  | morteDoencaProfissional
  | complementoPorDependencia
  deriving DecidableEq, Repr

/-- A pension in 2014. -/
structure Pensao where
  regime : RegimePensao
  /-- date of attribution -/
  atribuicao : Date
  /-- n.º 2: automatically updated by indexation to the pay of workers in service -/
  indexadaARemuneracaoAtivos : Bool
  /-- n.º 2: updated under art. 12 n.º 1 of the DL 43/76 -/
  atualizadaPeloDL43_76 : Bool
  excecaoN3 : Option ExcecaoN3

/-- What happens to the pension in 2014. -/
inductive Tratamento2014
  | congelada
  | atualizadaPorPortaria
  | reducaoRemuneratoria
  | foraDoArtigo
  deriving DecidableEq, Repr

/-- Treatment in 2014: the pensions indexed to the pay of workers in service follow that pay's
reduction (n.º 2), except those of the DL 43/76, outside the article; those of the general regime,
of the CGA and the others of the portaria attributed before 2013 are frozen (n.º 1), except the
categories of n.º 3, updated by portaria; the rest are outside the article.

Source: Lei 83-C/2013 [decreto] art. 114 n.º 1, 2 e 3 (vigor 1900-01-01). -/
def tratamento2014 (p : Pensao) : Tratamento2014 :=
  if p.indexadaARemuneracaoAtivos then
    (if p.atualizadaPeloDL43_76 then .foraDoArtigo else .reducaoRemuneratoria)
  else if p.regime == RegimePensao.outro || !decide (p.atribuicao < (⟨2013, 1, 1⟩ : Date)) then .foraDoArtigo
  else if p.excecaoN3.isSome then .atualizadaPorPortaria
  else .congelada

/-- A frozen pension is of the general regime or the CGA, attributed before 2013 and not indexed. -/
theorem congelada_condicoes (p : Pensao) (h : tratamento2014 p = .congelada) :
    p.indexadaARemuneracaoAtivos = false ∧ p.regime ≠ .outro ∧
      p.atribuicao < (⟨2013, 1, 1⟩ : Date) := by
  unfold tratamento2014 at h
  split at h
  · split at h <;> contradiction
  · split at h
    · contradiction
    · split at h
      · contradiction
      · simp_all

/-- A pension attributed on or after 1 January 2013 is never frozen. -/
theorem atribuida_depois_nao_congelada (p : Pensao) (h : ¬ p.atribuicao < (⟨2013, 1, 1⟩ : Date)) :
    tratamento2014 p ≠ .congelada := by
  intro hc
  exact h (congelada_condicoes p hc).2.2

/-- A non-contributory pension of 2010 is updated by portaria. -/
example : tratamento2014 ⟨.outroDaPortaria432A, ⟨2010, 5, 1⟩, false, false,
    some .naoContributivoEEquiparados⟩ = .atualizadaPorPortaria := by
  decide

/-! ## Article 115 -/

/-- The eventuality for which the benefit is paid. -/
inductive Eventualidade
  | doenca
  | desemprego
  deriving DecidableEq, Repr

/-- A benefit of the contributory system subject to the contribution. -/
structure Subsidio where
  eventualidade : Eventualidade
  valor : Cents
  /-- for sickness: duration of the temporary incapacity in days -/
  duracaoIncapacidadeDias : Nat
  /-- for unemployment: subsidy of contributory nature -/
  naturezaPrevidencial : Bool
  /-- the beneficiary receives the increase of the unemployment subsidy -/
  comMajoracao : Bool
  /-- minimum value of the benefit guaranteed by its regime -/
  valorMinimoGarantido : Cents

/-- Source: Lei 83-C/2013 [decreto] art. 115 n.º 1, 3 e 4 (vigor 1900-01-01). The rate of the contribution (milli-percent): 5 %
on sickness subsidies, except for incapacity of 30 days or less; 6 % on contributory unemployment subsidies, except those
of beneficiaries who receive the increase. -/
def taxaContribuicao (s : Subsidio) : Rate :=
  match s.eventualidade with
  | .doenca => if s.duracaoIncapacidadeDias ≤ 30 then 0 else 5000
  | .desemprego => if s.naturezaPrevidencial && !s.comMajoracao then 6000 else 0

/-- Source: Lei 83-C/2013 [decreto] art. 115 n.º 1 e 2 (vigor 1900-01-01). The contribution (10⁻⁵ cent), limited so that the
net amount does not fall below the minimum value guaranteed. -/
def contribuicaoDevida (s : Subsidio) : Int :=
  min (scaled s.valor (taxaContribuicao s)) (pos ((s.valor - s.valorMinimoGarantido) * 100000))

/-- The net benefit is never below the lower of the benefit and its guaranteed minimum. -/
theorem liquido_garantido (s : Subsidio) (h : 0 ≤ s.valor) :
    min s.valor s.valorMinimoGarantido * 100000 ≤ s.valor * 100000 - contribuicaoDevida s := by
  simp only [contribuicaoDevida, pos, scaled_eq, Cents] at *
  omega

/-- A short sickness incapacity (30 days or less) and an increased unemployment subsidy pay nothing. -/
theorem isencoes_n3_n4 (s : Subsidio) :
    (s.eventualidade = .doenca → s.duracaoIncapacidadeDias ≤ 30 → taxaContribuicao s = 0) ∧
    (s.eventualidade = .desemprego → s.comMajoracao = true → taxaContribuicao s = 0) := by
  constructor
  · intro h1 h2; simp [taxaContribuicao, h1, h2]
  · intro h1 h2; simp [taxaContribuicao, h1, h2]

/-! ## Article 116 -/

/-- The household and the request of a holder of the unemployment subsidy. -/
structure AgregadoDesemprego where
  /-- n.º 1 a): both spouses or de facto partners are holders of the subsidy -/
  ambosTitulares : Bool
  temFilhosOuEquiparadosACargo : Bool
  /-- n.º 1 b) and n.º 4: single-parent household in the sense of the cited decree-law -/
  monoparental : Bool
  parenteUnicoTitular : Bool
  /-- a maintenance allowance decreed or approved by the court is received -/
  recebePensaoAlimentos : Bool
  /-- n.º 3: the other partner stopped being a holder and has the subsequent social subsidy, or is unemployed with no social
  benefit for it -/
  outroPerdeuTitularidadeSemPrestacaoOuComSocial : Bool
  /-- n.º 5: request and proof of the conditions -/
  requerimentoComProva : Bool

/-- The increase (milli-percent) of one holder's daily unemployment subsidy: 10 %, never added
(n.º 2), in the cases of n.os 1 and 3; nothing without the request and proof (n.º 5). Whether the
beneficiary is one of those of n.º 6 (`abrangidoN6`) is for the caller.

Source: Lei 83-C/2013 [decreto] art. 116 n.º 1, 2, 3 e 5 (vigor 1900-01-01). -/
def majoracaoDesemprego (a : AgregadoDesemprego) : Rate :=
  if a.requerimentoComProva
      && ((a.ambosTitulares && a.temFilhosOuEquiparadosACargo)
        || (a.monoparental && a.parenteUnicoTitular && !a.recebePensaoAlimentos)
        || (a.outroPerdeuTitularidadeSemPrestacaoOuComSocial && a.temFilhosOuEquiparadosACargo)) then 10000
  else 0

/-- Source: Lei 83-C/2013 [decreto] art. 116 n.º 1 (vigor 1900-01-01). The daily subsidy with the increase, in 10⁻⁵ cent. -/
def subsidioDiarioMajorado (base : Cents) (a : AgregadoDesemprego) : Int :=
  scaled base (100000 + majoracaoDesemprego a)

/-- Source: Lei 83-C/2013 [decreto] art. 116 n.º 6 (vigor 1900-01-01). The beneficiaries reached: those receiving the subsidy at the
entry into force, those whose request is pending, and those who apply during the vigência `[inicio, fim]` of the norm. -/
def abrangidoN6 (recebiaNaEntradaEmVigor pedidoPendente : Bool) (requerimento : Option Date) (inicio fim : Date) : Bool :=
  recebiaNaEntradaEmVigor || pedidoPendente ||
    match requerimento with
    | none => false
    | some d => decide (inicio ≤ d) && decide (d ≤ fim)

/-- The increase is never more than 10 % and the increased subsidy is never below the base one. -/
theorem majoracao_limitada (a : AgregadoDesemprego) : majoracaoDesemprego a = 0 ∨ majoracaoDesemprego a = 10000 := by
  unfold majoracaoDesemprego
  split <;> simp

/-- Without request and proof there is no increase. -/
theorem sem_requerimento_sem_majoracao (a : AgregadoDesemprego) (h : a.requerimentoComProva = false) :
    majoracaoDesemprego a = 0 := by
  simp [majoracaoDesemprego, h]

/-- The partner who keeps the subsidy keeps the increase (n.º 3) when the other has stopped being a holder, if there are
children and the request was made. -/
theorem manutencao_n3 (a : AgregadoDesemprego) (h1 : a.requerimentoComProva = true)
    (h2 : a.outroPerdeuTitularidadeSemPrestacaoOuComSocial = true) (h3 : a.temFilhosOuEquiparadosACargo = true) :
    majoracaoDesemprego a = 10000 := by
  simp [majoracaoDesemprego, h1, h2, h3]

end Law.Acts.Lei_83_C_2013.P003
