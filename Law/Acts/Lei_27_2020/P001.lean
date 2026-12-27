import Law.Common
import Law.Prazos.Counting

/-!
# Lei 27/2020 (Regime Jurídico dos Fundos de Pensões, "RJFP"): transitional rules, authorisations and notifications,
# plan changes, extinction by transfer, units of participation, investment, excess funding, governance

## Articles formalized (source: `Lei 27/2020`, consolidated text in `data/dre.sqlite3`)
* `[decreto]` art. 3 (n.ºs 1-4: insurance-financed plans, 30-day notice to insured persons who leave) and art. 6 (n.ºs 1-5:
  transitional deadlines, counted from "a data prevista no n.º 1 do artigo 12.º", which is a parameter `d12`).
* `[anexo]` (the RJFP): art. 23 (authorisation v. notification of constitution, 90-day tacit authorisation), 26 (management
  contract), 30 (changes to a pension plan), 31 (contract changes), 40 (extinction by transfer), 45 (liquidation procedure),
  48 (units of participation), 53 (investment rules), 57 (investment policy), 63 (excess funding), 70 (examination of the
  authorisation request), 73 (registration), 74 (refusal of registration), 81 (attribution of voting rights), 90 (statutes),
  91 (revocation of authorisation), 101 (regulatory own funds), 106 (forbidden acts), 108 (governance).
* Nothing is triaged: every article of the batch has at least one decidable rule (a deadline, a threshold, a list of cases).

## Modelling choices and readings
* Periods "de X dias" and "de X meses" "a contar de" an event are read as: the act is on time when its date is at most
  `event + X days` (`Date.addDays`) or `event + X months` (`Law.Prazos.addMonths`). The rules on counting periods
  (`Law.Prazos.Counting`) are not applied, and days are calendar days.
* Art. 91 n.º 1 b) "período ininterrupto superior a 12 meses" runs from the day the activity ceased
  to the day of assessment or of resumption, date to date (DL 47344/1966 [anexo] art. 279 c)).
* "Considera-se autorizada" after 90 days of silence (art. 23 n.º 3) is read as: the ASF may still decide on day 90 itself; the
  tacit authorisation exists on the following days. Same for the 30 days of art. 73 n.º 7.
* Facts left to judgment ("por razões estruturais", "redução drástica", "equitativas", "prudencialmente justificadas",
  "níveis prudentes") are `Bool` inputs. Percentages set by the ASF case by case (art. 63) are parameters in milli-percent.
* Art. 6 n.º 2: the default "entidade gestora responsável pela gestão do fundo de pensões com o maior valor de ativos
  afetos ao plano" is modelled on a list of (manager, assets); the text does not say what happens on a tie
  (`gestoraPorOmissao_empate_depende_da_ordem`).
* Art. 23: a plan is decomposed as in art. 11 n.º 2 of the RJFP: a mixed plan has a defined-benefit part and a
  defined-contribution part. Authorisation is needed when the plan has a defined-benefit part, or a defined-contribution part
  resulting from a collective labour instrument ("IRCT"); notification applies to the remaining defined-contribution plans.
* Art. 30 n.º 1: the values are those of one participant or one pension; "as condições dos direitos adquiridos" is a Bool.
  Art. 30 n.º 2 uses "ou": read literally the individual account must reach the lower of the two amounts; see
  `n2_ou_literal_equivale_a_direitosAdquiridos`.
* Art. 63: the excess is `patrimonio - pct × (soma das responsabilidades)`; the ASF's percentages are two inputs (excess
  threshold and minimum funding). ASF authorisation is modelled as a *possibility* (`devolucaoPodeSerAutorizada`), since the
  text says "pode" and "não autoriza" but never obliges the ASF to authorise.
* Art. 53 n.º 3 a): the 5 % cap is read as applying to each entity (the associate and each company in its group) and the 10 %
  cap to their sum.
* Art. 90 n.º 2: "no prazo de cinco dias" has no starting point in the text; it is read as running from the statutory change.
* Art. 81: the attribution criteria are Bool inputs per holder of votes; the 5 % of art. 81 n.º 6 d) is applied only to holdings
  of a market maker, as the text says.

## Findings
None. Cross-references checked: art. 31 n.ºs 1-3 point to letters of arts. 25, 27 and 28 n.º 1, which exist; the gap
that a plan with neither a defined-benefit nor a defined-contribution part would fall in neither art. 23 regime is not
claimed, since art. 11 of the RJFP classifies every plan as defined-benefit, defined-contribution or mixed.

## Left out
Art. 3 n.º 1 only as the list of provisions made applicable; art. 26 n.º 1's content is a checklist of Bool fields; art. 30 n.º 7
only the 30-day wait; art. 31 n.ºs 6 (publication) and 7 (written agreement) are not computable beyond a Bool; art. 40 n.º 3
(publication); art. 45 n.º 8 (communication to the ISS) is a Bool; art. 53 n.ºs 4-6 (ASF powers, ESG) and art. 108 n.º 8 (ASF
power to demand improvements and to regulate) have no decidable condition beyond the flags given; art. 70 n.ºs 2, 4, 7 and
art. 73 n.ºs 4, 5, 10 (ASF discretion and regulation).
-/

namespace Law.Acts.Lei_27_2020.P001

open Law
open Law.Prazos (addMonths)

/-- `fim` is at most `n` days after `inicio` ("no prazo de n dias a contar de"). -/
def ateDias (inicio fim : Date) (n : Nat) : Bool := decide (fim ≤ inicio.addDays n)

/-- `fim` is at most `n` months after `inicio` ("no prazo de n meses a contar de"). -/
def ateMeses (inicio fim : Date) (n : Nat) : Bool := decide (fim ≤ addMonths inicio n)

/-! ## Decreto, art. 3: insurance contracts financing occupational pension plans -/

/-- Source: Lei 27/2020 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Provisions of the RJFP made applicable to vested rights under
life insurance financing occupational plans: n.ºs 1-5 of RJFP art. 20; n.º 1 a) and n.º 3 of art. 32; art. 159 (whole);
n.ºs 1 and 2 of art. 160; n.º 5 of art. 162; n.º 2 of art. 163. `n` is the number, `alinea` the alínea. -/
def artigoRJFPAplicavelAosSeguros (art : Nat) (n : Option Nat) (alinea : Option Char) : Bool :=
  (art == 20 && (match n with | some k => decide (1 ≤ k ∧ k ≤ 5) | none => false)) ||
  (art == 32 && ((n == some 1 && alinea == some 'a') || n == some 3)) ||
  art == 159 ||
  (art == 160 && (n == some 1 || n == some 2)) ||
  (art == 162 && n == some 5) ||
  (art == 163 && n == some 2)

/-- Source: Lei 27/2020 [decreto] art. 3 n.º 2 (vigor 1900-01-01). The policy of a life insurance contract financing an occupational
plan must state, if applicable, the regime of vested rights, specifying the right to keep the cover when the link with the
policyholder ends. -/
def apoliceIncluiDireitosAdquiridos (aplicavel regimeConsta especificaManutencaoCobertura : Bool) : Bool :=
  !aplicavel || (regimeConsta && especificaManutencaoCobertura)

/-- Source: Lei 27/2020 [decreto] art. 3 n.º 3 (vigor 1900-01-01). An insured person whose link with the policyholder ends is notified
individually, within 30 days of the insurer learning of the end of the link, of the amount due and of the policy conditions in
force. -/
def notificacaoDeCessacaoConforme (conhecimento notificacao : Date) (individual informouValor informouCondicoes : Bool) : Bool :=
  individual && informouValor && informouCondicoes && ateDias conhecimento notificacao 30

/-- The two examples of equitable treatment given by art. 3 n.º 4 of the Decreto. -/
inductive FormaDireito
  /-- the plan acquires rights as a nominal amount (alínea a) -/
  | montanteNominal
  /-- the accumulated value of the rights evolves over time (alínea b) -/
  | valorEvolutivo
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Vested rights of persons who left, or of their survivors, are
treated in line with those of the other insured persons, or in another way considered equitable; examples: (a) nominal
amount: the nominal value is safeguarded; (b) evolving value: the rights are adjusted as the contract establishes. -/
def tratamentoDireitosCessados (consonanteComDemais outraFormaEquitativa : Bool) (forma : FormaDireito)
    (valorNominal valorSegundoContrato valorEfetivo : Cents) : Bool :=
  consonanteComDemais || outraFormaEquitativa ||
  (match forma with
   | .montanteNominal => decide (valorNominal ≤ valorEfetivo)
   | .valorEvolutivo => decide (valorEfetivo = valorSegundoContrato))

/-! ## Decreto, art. 6: transitional deadlines (all counted from the date of art. 12 n.º 1, `d12`) -/

/-- Source: Lei 27/2020 [decreto] art. 6 n.º 1 a) (vigor 1900-01-01). Pension fund managers must amend constitutive and management contracts
of closed funds, management regulations of open funds and collective and individual adhesion contracts within 12 months of
`d12`. -/
def alteracaoContratosNoPrazo (d12 data : Date) : Bool := ateMeses d12 data 12

/-- Source: Lei 27/2020 [decreto] art. 6 n.º 1 b) (vigor 1900-01-01). Closed funds' assets must be divided into units of participation within
three months of `d12`. -/
def divisaoEmUnidadesNoPrazo (d12 data : Date) : Bool := ateMeses d12 data 3

/-- Source: Lei 27/2020 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Associates have one month from `d12` to appoint the manager responsible for
the global administrative and actuarial functions of a plan financed by funds with different managers. -/
def nomeacaoGestoraGlobalNoPrazo (d12 data : Date) : Bool := ateMeses d12 data 1

/-- Manager with the largest assets (first one in the list on a tie); each entry is (manager, assets of the plan's fund). -/
def maisAtivos (fundos : List (Nat × Cents)) : Option Nat :=
  (fundos.foldl (fun (acc : Option (Nat × Cents)) f =>
      match acc with
      | none => some f
      | some a => if f.2 > a.2 then some f else some a) none).map (·.1)

/-- Source: Lei 27/2020 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The manager in charge of the global functions: the one appointed within one month of
`d12`; failing a timely appointment, the manager of the fund with the largest assets assigned to the plan. -/
def gestoraGlobal (d12 : Date) (nomeacao : Option (Nat × Date)) (fundos : List (Nat × Cents)) : Option Nat :=
  match nomeacao with
  | some (e, dt) => if nomeacaoGestoraGlobalNoPrazo d12 dt then some e else maisAtivos fundos
  | none => maisAtivos fundos

/-- Source: Lei 27/2020 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Managers must adapt to the information requirements of the RJFP within three
months of `d12`. -/
def adaptacaoInformacaoNoPrazo (d12 data : Date) : Bool := ateMeses d12 data 3

/-- Source: Lei 27/2020 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Insurers must amend the policies in force financing occupational plans to
comply with art. 3 n.º 2 within 12 months of `d12`. -/
def alteracaoApolicesNoPrazo (d12 data : Date) : Bool := ateMeses d12 data 12

/-- Source: Lei 27/2020 [decreto] art. 6 n.º 5 (vigor 1900-01-01). Managers have six months from `d12` to comply with the RJFP provision on
the matter of its art. 172 n.º 2. -/
def cumprimentoRJFP172n2NoPrazo (d12 data : Date) : Bool := ateMeses d12 data 6

/-- A timely appointment is respected; a late one is ignored. -/
theorem nomeacaoTardia_ignorada (d12 dt : Date) (e : Nat) (fundos : List (Nat × Cents))
    (h : nomeacaoGestoraGlobalNoPrazo d12 dt = false) :
    gestoraGlobal d12 (some (e, dt)) fundos = maisAtivos fundos := by
  simp [gestoraGlobal, h]

/-- The text names no tie-breaker: two funds with equal assets give a different manager depending on the order of the list. -/
theorem gestoraPorOmissao_empate_depende_da_ordem :
    maisAtivos [(1, 100), (2, 100)] ≠ maisAtivos [(2, 100), (1, 100)] := by decide

/-! ## Anexo, art. 23: authorisation and notification of constitution -/

/-- What is being constituted. -/
inductive Constituicao
  | fundoAberto
  | fundoFechado
  | adesaoColetiva
  deriving DecidableEq, Repr

/-- A pension plan as split by art. 11 n.º 2 of the RJFP: a mixed plan has both parts. -/
structure Plano where
  /-- has a defined-benefit part -/
  beneficioDefinido : Bool
  /-- has a defined-contribution part -/
  contribuicaoDefinida : Bool
  /-- results from a collective labour regulation instrument -/
  deIRCT : Bool

/-- Source: Lei 27/2020 [anexo] art. 23 n.º 1 (vigor 1900-01-01). The ASF authorises the constitution of open funds, and of closed funds and collective
adhesions financing defined-benefit plans or defined-contribution plans resulting from a collective labour instrument. -/
def dependeDeAutorizacao (c : Constituicao) (p : Plano) : Bool :=
  match c with
  | .fundoAberto => true
  | _ => p.beneficioDefinido || (p.contribuicaoDefinida && p.deIRCT)

/-- Source: Lei 27/2020 [anexo] art. 23 n.º 4 (vigor 1900-01-01). The constitution of closed funds and collective adhesions financing defined-contribution
plans not resulting from a collective labour instrument is notified to the ASF (within 30 days, see `notificacaoConstituicaoNoPrazo`). -/
def sujeitoANotificacao (c : Constituicao) (p : Plano) : Bool :=
  match c with
  | .fundoAberto => false
  | _ => p.contribuicaoDefinida && !p.beneficioDefinido && !p.deIRCT

/-- Source: Lei 27/2020 [anexo] art. 23 n.º 4 (vigor 1900-01-01). The notification is due within 30 days of the signing of the constitutive or adhesion
contract. -/
def notificacaoConstituicaoNoPrazo (celebracao notificacao : Date) : Bool := ateDias celebracao notificacao 30

/-- Source: Lei 27/2020 [anexo] art. 23 n.º 2 (vigor 1900-01-01). The authorisation request comes from the manager with the draft management regulation,
constitutive contract or adhesion contract and, for defined-benefit plans, the technical-actuarial plan. -/
def requerimentoAutorizacaoInstruido (projetoDocumento planoTecnicoAtuarial : Bool) (p : Plano) : Bool :=
  projetoDocumento && (!p.beneficioDefinido || planoTecnicoAtuarial)

/-- Source: Lei 27/2020 [anexo] art. 23 n.º 3 (vigor 1900-01-01). If the ASF does not pronounce within 90 days of receiving the request (or of the amendments or
supplementary documents), the constitution is deemed authorised as requested. `ultimoRecebimento` is the latest receipt;
`pronunciamento` the date of the ASF decision, if any. -/
def autorizadoPorDecurso (ultimoRecebimento : Date) (pronunciamento : Option Date) (hoje : Date) : Bool :=
  (match pronunciamento with
   | some p => !ateDias ultimoRecebimento p 90
   | none => true) && decide (ultimoRecebimento.addDays 90 < hoje)

/-- For a closed fund or collective adhesion with a defined-benefit or defined-contribution part exactly one of the regimes of
art. 23 applies (authorisation n.º 1, or notification n.º 4): no gap and no overlap. -/
theorem autorizacao_ou_notificacao_exatamente_uma (c : Constituicao) (hc : c ≠ .fundoAberto)
    (bd cd irct : Bool) (h : bd = true ∨ cd = true) :
    (dependeDeAutorizacao c ⟨bd, cd, irct⟩ = true) ≠ (sujeitoANotificacao c ⟨bd, cd, irct⟩ = true) := by
  cases c
  · exact absurd rfl hc
  all_goals
    cases bd <;> cases cd <;> cases irct <;> simp_all [dependeDeAutorizacao, sujeitoANotificacao]

/-- A mixed plan with a defined-benefit part always needs authorisation, even if its defined-contribution part is not from a
collective instrument. -/
theorem planoMistoComBeneficioDefinido_precisaAutorizacao (c : Constituicao) (cd irct : Bool) :
    dependeDeAutorizacao c ⟨true, cd, irct⟩ = true := by
  cases c <;> simp [dependeDeAutorizacao]

/-! ## Anexo, art. 26: management contract of closed funds -/

/-- The elements of art. 26 n.º 1 (alíneas a to k) as presence flags. -/
structure ElementosContratoGestao where
  denominacaoFundo : Bool
  entidadesGestoras : Bool
  depositarios : Bool
  politicaInvestimento : Bool
  remuneracaoMaxima : Bool
  condicoesModificacao : Bool
  penalidadesDescontinuidade : Bool
  direitosObrigacoesFuncoes : Bool
  articulacaoEntreGestoras : Bool
  mandatosGestao : Bool
  gestorasOIC : Bool

/-- Source: Lei 27/2020 [anexo] art. 26 n.º 1 (vigor 1900-01-01). A management contract must contain the elements listed in alíneas a) to j), and
alínea k) (managers of the collective investment undertakings) when the fund invests more than half of its assets in
undertakings managed by entities of the same group. -/
def contratoGestaoCompleto (e : ElementosContratoGestao) (maisDeMetadeEmOICDoGrupo : Bool) : Bool :=
  e.denominacaoFundo && e.entidadesGestoras && e.depositarios && e.politicaInvestimento && e.remuneracaoMaxima &&
  e.condicoesModificacao && e.penalidadesDescontinuidade && e.direitosObrigacoesFuncoes && e.articulacaoEntreGestoras &&
  e.mandatosGestao && (!maisDeMetadeEmOICDoGrupo || e.gestorasOIC)

/-- Source: Lei 27/2020 [anexo] art. 26 n.º 2 (vigor 1900-01-01). The management contract may not derogate from or alter the constitutive contract. -/
def contratoGestaoValido (completo derrogaContratoConstitutivo : Bool) : Bool := completo && !derrogaContratoConstitutivo

/-- Source: Lei 27/2020 [anexo] art. 26 n.º 3 (vigor 1900-01-01). The elements of n.º 1 may be in an individual contract between each associate and
each manager only when the fund has more than one manager. -/
def elementosEmContratoIndividualAdmitido (emContratoIndividual maisDeUmaGestora : Bool) : Bool :=
  !emContratoIndividual || maisDeUmaGestora

/-- Source: Lei 27/2020 [anexo] art. 26 n.º 4 (vigor 1900-01-01). Changes to the investment policy are notified to the ASF within 30 days of being
formalised. -/
def alteracaoPoliticaInvestimentoNotificadaNoPrazo (formalizacao notificacao : Date) : Bool :=
  ateDias formalizacao notificacao 30

/-! ## Anexo, art. 30: changes to a pension plan -/

/-- Values of one participant or one pension, in cents, before or after a change. -/
structure Valores where
  pensaoEmPagamento : Cents
  contaContribuicoesProprias : Cents
  direitosAdquiridos : Cents
  responsabilidadesServicosPassados : Cents
  contaIndividual : Cents

/-- Source: Lei 27/2020 [anexo] art. 30 n.º 1 (vigor 1900-01-01). A plan change may not reduce pensions in payment, the account from own contributions, the
conditions and value of vested rights and, unless the collective instrument provides otherwise, the present value of past-service
liabilities or the individual account. n.º 5 is included: the ASF may authorise a reduction of past-service liabilities of a
participant without vested rights below retirement age when the change is better than extinction. -/
def alteracaoPlanoAdmissivel (antes depois : Valores) (condicoesDireitosAdquiridosMantidas irctDispoeDiversamente : Bool)
    (semDireitosAdquiridos idadeAbaixoDaReforma maisBeneficaQueExtincao asfAutoriza : Bool) : Bool :=
  decide (antes.pensaoEmPagamento ≤ depois.pensaoEmPagamento) &&
  decide (antes.contaContribuicoesProprias ≤ depois.contaContribuicoesProprias) &&
  condicoesDireitosAdquiridosMantidas &&
  decide (antes.direitosAdquiridos ≤ depois.direitosAdquiridos) &&
  (irctDispoeDiversamente || decide (antes.responsabilidadesServicosPassados ≤ depois.responsabilidadesServicosPassados) ||
    (semDireitosAdquiridos && idadeAbaixoDaReforma && maisBeneficaQueExtincao && asfAutoriza)) &&
  (irctDispoeDiversamente || decide (antes.contaIndividual ≤ depois.contaIndividual))

/-- Source: Lei 27/2020 [anexo] art. 30 n.º 2 (vigor 1900-01-01). Defined-benefit to defined-contribution: at the date of the change the individual account is not
less than the liabilities for vested rights "ou" the present value of past-service liabilities (read literally: the lower of the two). -/
def transformacaoBDemCD (conta responsabilidadesDireitosAdquiridos responsabilidadesServicosPassados : Cents) : Bool :=
  decide (min responsabilidadesDireitosAdquiridos responsabilidadesServicosPassados ≤ conta)

/-- Source: Lei 27/2020 [anexo] art. 30 n.º 3 (vigor 1900-01-01). Defined-contribution to defined-benefit: the account already constituting vested rights is not
less than the vested-rights liabilities granted by the defined-benefit plan. -/
def transformacaoCDemBD (contaQueConstituiDireitosAdquiridos responsabilidadesDireitosAdquiridosBD : Cents) : Bool :=
  decide (responsabilidadesDireitosAdquiridosBD ≤ contaQueConstituiDireitosAdquiridos)

/-- Source: Lei 27/2020 [anexo] art. 30 n.º 4 (vigor 1900-01-01). For defined-benefit plans the values of n.º 1 may not be computed with methods or assumptions
that give amounts below those of the scenario used to finance the plan. -/
def calculoNaoInferiorAoCenarioDeFinanciamento (valorCalculado valorCenarioFinanciamento : Cents) : Bool :=
  decide (valorCenarioFinanciamento ≤ valorCalculado)

/-- Source: Lei 27/2020 [anexo] art. 30 n.º 6 (vigor 1900-01-01). If the change means no more contributions for participants without vested rights or with
conditional vested rights, the value assigned to them counts as unconditional vested rights. -/
def valorConsideraDireitosAdquiridosIncondicionais (semFuturasContribuicoes semDireitosOuCondicionais : Bool) : Bool :=
  semFuturasContribuicoes && semDireitosOuCondicionais

/-- Source: Lei 27/2020 [anexo] art. 30 n.º 7 (vigor 1900-01-01). Future plan changes following a change of the collective instrument (assumed by the
constitutive or adhesion contract) take effect only 30 days after notification to the ASF. -/
def alteracaoPodeEntrarEmVigor (notificacaoASF entradaEmVigor : Date) : Bool :=
  decide (notificacaoASF.addDays 30 ≤ entradaEmVigor)

/-- Source: Lei 27/2020 [anexo] art. 30 n.º 8 (vigor 1900-01-01). A plan change may take effect retroactively as far back as the date of the change of the
collective instrument that created the plan. -/
def retroacaoAdmissivel (alteracaoIRCT efeitos : Date) : Bool := decide (alteracaoIRCT ≤ efeitos)

/-- The ASF authorisation of n.º 5 never lifts the protection of pensions in payment, own contributions or vested rights. -/
theorem autorizacaoASF_nao_levanta_protecao_dos_direitos_adquiridos (a d : Valores) (b1 b2 b3 b4 b5 b6 : Bool)
    (h : alteracaoPlanoAdmissivel a d b1 b2 b3 b4 b5 b6 = true) :
    a.pensaoEmPagamento ≤ d.pensaoEmPagamento ∧ a.contaContribuicoesProprias ≤ d.contaContribuicoesProprias ∧
      a.direitosAdquiridos ≤ d.direitosAdquiridos ∧ b1 = true := by
  unfold alteracaoPlanoAdmissivel at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, _⟩, _⟩ := h
  exact ⟨h1, h2, h4, h3⟩

/-- The "ou" of n.º 2: since vested-rights liabilities are part of past-service liabilities (the first never exceeds the
second), the literal reading only requires the account to cover the vested-rights liabilities. -/
theorem n2_ou_literal_equivale_a_direitosAdquiridos (conta da sp : Cents) (h : da ≤ sp) :
    transformacaoBDemCD conta da sp = decide (da ≤ conta) := by
  unfold transformacaoBDemCD
  have : min da sp = da := Int.min_eq_left h
  simp [this]

/-! ## Anexo, art. 31: contract changes -/

/-- Instruments whose changes art. 31 regulates. -/
inductive Instrumento
  | contratoConstitutivoFechado
  | regulamentoGestao
  | contratoAdesaoColetiva
  deriving DecidableEq, Repr

/-- The two regimes of art. 31. -/
inductive RegimeAlteracao
  | autorizacaoPrevia
  | notificacaoEm30Dias
  deriving DecidableEq, Repr

/-- Letters of the element lists whose change needs prior authorisation: alíneas d, e, f, g, i, j, k, l of the constitutive
contract (n.º 1); a, h, i, j, k, m, n, o, p of the management regulation (n.º 2); d, e, f, g, j, k, l of the collective
adhesion contract (n.º 3). -/
def elementoComAutorizacao : Instrumento → Char → Bool
  | .contratoConstitutivoFechado, c => ['d', 'e', 'f', 'g', 'i', 'j', 'k', 'l'].contains c
  | .regulamentoGestao, c => ['a', 'h', 'i', 'j', 'k', 'm', 'n', 'o', 'p'].contains c
  | .contratoAdesaoColetiva, c => ['d', 'e', 'f', 'g', 'j', 'k', 'l'].contains c

/-- Source: Lei 27/2020 [anexo] art. 31 n.º 1 (vigor 1900-01-01). Changes to the constitutive contract of closed funds and to collective adhesion contracts of
the funds in art. 23 n.º 1 need prior ASF authorisation when they touch the listed elements or change the associates
(n.ºs 1 and 3); changes to management regulations need it when they touch the listed elements (n.º 2); every other
change, including a change of manager and any change to the contracts of art. 23 n.º 4, is only notified (n.º 5). -/
def regimeAlteracao (i : Instrumento) (art23n1 : Bool) (elementosAlterados : List Char) (alteraAssociados : Bool) :
    RegimeAlteracao :=
  let listados := elementosAlterados.any (elementoComAutorizacao i)
  let precisaAutorizacao :=
    match i with
    | .regulamentoGestao => listados
    | _ => art23n1 && (listados || alteraAssociados)
  if precisaAutorizacao then .autorizacaoPrevia else .notificacaoEm30Dias

/-- Source: Lei 27/2020 [anexo] art. 31 n.º 5 (vigor 1900-01-01). Changes not subject to authorisation are notified to the ASF within 30 days of being
formalised. -/
def alteracaoNotificadaNoPrazo (formalizacao notificacao : Date) : Bool := ateDias formalizacao notificacao 30

/-- Source: Lei 27/2020 [anexo] art. 31 n.º 8 (vigor 1900-01-01). In contributory plans, a change to an essential element (higher fees, substantial change
of investment policy, change of guarantee, transfer of management) is notified individually to contributors, who may
transfer their accumulated own contributions, free of charges, within 15 days of the notification. -/
def transferenciaSemEncargosAdmitida (planoContributivo alteracaoEssencial : Bool) (notificacao pedido : Date) : Bool :=
  planoContributivo && alteracaoEssencial && ateDias notificacao pedido 15

/-- Source: Lei 27/2020 [anexo] art. 31 n.º 4 (vigor 1900-01-01). The tacit authorisation of art. 23 n.º 3 applies, with adaptations, to the authorisations
of art. 31. -/
def autorizacaoAlteracaoPorDecurso (ultimoRecebimento : Date) (pronunciamento : Option Date) (hoje : Date) : Bool :=
  autorizadoPorDecurso ultimoRecebimento pronunciamento hoje

/-- Contracts of funds in art. 23 n.º 4 (outside n.º 1) are never subject to prior authorisation for any change. -/
theorem fora_do_art23n1_so_notificacao (i : Instrumento) (el : List Char) (assoc : Bool) (h : i ≠ .regulamentoGestao) :
    regimeAlteracao i false el assoc = .notificacaoEm30Dias := by
  cases i <;> simp_all [regimeAlteracao]

/-! ## Anexo, art. 40: extinction by transfer -/

/-- Source: Lei 27/2020 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Transfer of a closed fund or collective adhesion of art. 23 n.º 1 needs prior ASF authorisation. -/
def transferenciaFundoAutorizacaoPrevia : RegimeAlteracao := .autorizacaoPrevia

/-- Source: Lei 27/2020 [anexo] art. 40 n.º 2 (vigor 1900-01-01). The extinction contract of a closed fund or adhesion of art. 23 n.º 4 is notified to the ASF within 30
days of signing; for those of art. 23 n.º 1 the prior authorisation of n.º 1 applies. -/
def regimeTransferencia (art23n1 : Bool) : RegimeAlteracao :=
  if art23n1 then transferenciaFundoAutorizacaoPrevia else .notificacaoEm30Dias

/-- Source: Lei 27/2020 [anexo] art. 40 n.º 2 (vigor 1900-01-01). Date test of the 30-day notification of the extinction contract. -/
def contratoExtincaoNotificadoNoPrazo (celebracao notificacao : Date) : Bool := ateDias celebracao notificacao 30

/-! ## Anexo, art. 45: liquidation procedure -/

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 1 (vigor 1900-01-01). Last day to notify individually the beneficiaries and participants of retirement age or older: 15
days from the extinction contract or the unilateral termination, extendable by an ASF decision (`prorrogacaoASF` days). -/
def limiteNotificacaoReforma (formalizacao : Date) (prorrogacaoASF : Nat) : Date := formalizacao.addDays (15 + prorrogacaoASF)

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 2 (vigor 1900-01-01). Last day for a person of retirement age or older to say where the value goes: 15 days from the sending of
the notification (`prazoPronuncia`, also n.º 4). -/
def prazoPronuncia (envio : Date) : Date := envio.addDays 15

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 2 (vigor 1900-01-01). Once the 15 days pass without an answer the manager transfers the value to a pension fund of its choice
(`cabeTransferenciaPorOmissao`), and informs the person within 15 days of the end of that period. -/
def cabeTransferenciaPorOmissao (pronunciou : Bool) (envio hoje : Date) : Bool := !pronunciou && decide (prazoPronuncia envio < hoje)

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 2 (vigor 1900-01-01). Information on the default transfer is due within 15 days of the end of the answer period. -/
def informacaoTransferenciaNoPrazo (envio info : Date) : Bool := ateDias (prazoPronuncia envio) info 15

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 3 (vigor 1900-01-01). The other participants are notified within 15 days after the end of the answer period of n.º 2, extendable by the ASF. -/
def limiteNotificacaoOutrosParticipantes (envioNotificacaoReforma : Date) (prorrogacaoASF : Nat) : Date :=
  (prazoPronuncia envioNotificacaoReforma).addDays (15 + prorrogacaoASF)

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 4 (vigor 1900-01-01). A participant who does not answer within 15 days of the sending of the notification has the value transferred by the
manager to a fund of its choice, with information within 15 days of the end of that period. -/
def cabeTransferenciaParticipante (pronunciou : Bool) (envio hoje : Date) : Bool := cabeTransferenciaPorOmissao pronunciou envio hoje

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 5 (vigor 1900-01-01). The information of n.ºs 1 to 4 goes personally to the person, on paper or another durable medium. -/
def informacaoPessoalEmSuporteDuradouro (pessoal papelOuSuporteDuradouro : Bool) : Bool := pessoal && papelOuSuporteDuradouro

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 6 (vigor 1900-01-01). The default transfers of n.ºs 2 and 4 give no right of termination or renunciation under arts. 36 and 37
of the RJFP; `outraFonte` is whether such a right would exist otherwise. Later transfers to another fund are free of charge. -/
def direitoResolucaoOuRenuncia (transferenciaPorOmissao outraFonte : Bool) : Bool := !transferenciaPorOmissao && outraFonte

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 6 (vigor 1900-01-01). Cost of a later transfer of the amounts to another fund chosen by the person. -/
def custoTransferenciaPosterior : Cents := 0

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 7 (vigor 1900-01-01). Art. 45 does not apply to the transfers of art. 40. -/
def art45Aplica (transferenciaDoArt40 : Bool) : Bool := !transferenciaDoArt40

/-- Source: Lei 27/2020 [anexo] art. 45 n.º 8 (vigor 1900-01-01). On liquidation of a closed fund or collective adhesion financing a special social security regime
(Lei 4/2007), the ASF informs the Instituto da Segurança Social. -/
def asfComunicaAoISS (financiaRegimeEspecialSegurancaSocial : Bool) : Bool := financiaRegimeEspecialSegurancaSocial

/-- A person who answers in time is never subject to the default transfer; one who does not is, only after day 15. -/
theorem transferenciaPorOmissao_so_apos_prazo (envio hoje : Date) (p : Bool) :
    cabeTransferenciaPorOmissao p envio hoje = true → p = false ∧ envio.addDays 15 < hoje := by
  intro h
  simp [cabeTransferenciaPorOmissao, prazoPronuncia] at h
  exact h

/-! ## Anexo, art. 48: units of participation -/

/-- Source: Lei 27/2020 [anexo] art. 48 n.º 2 (vigor 1900-01-01). Value of a unit: net global value of the fund (or subfund) divided by the number of units, counted in thousandths of a unit
(units may be fractional, n.º 1); result in 10⁻⁵ cents per whole unit, truncated (the text gives no rounding rule). For open funds
(n.º 5) the same with the net value and units of the category. -/
def valorUnidadeParticipacao (valorLiquidoGlobal : Cents) (unidadesMilesimas : Nat) : Option Int :=
  if unidadesMilesimas = 0 then none else some (valorLiquidoGlobal * 100000 * 1000 / unidadesMilesimas)

/-- Source: Lei 27/2020 [anexo] art. 48 n.º 3 (vigor 1900-01-01). Different categories of units (by manager remuneration or other ASF criteria) are possible only in open funds and when identified in the
management regulation; n.º 4: they are not separate assets and the regulation must say so. -/
def categoriasAdmissiveis (fundoAberto identificadasNoRegulamento naoSaoAtivosAutonomosExplicitado : Bool) : Bool :=
  fundoAberto && identificadasNoRegulamento && naoSaoAtivosAutonomosExplicitado

/-- Means of payment of art. 48 n.º 6. -/
inductive MeioSubscricao
  | numerario | chequeBancario | transferenciaBancaria | valePostal | cartaoCredito | cartaoDebito | outroMeioEletronico
  | emEspecie
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 48 n.º 6 (vigor 1900-01-01). Subscription of units of open funds must be in cash, by bank cheque, bank transfer, postal order, credit or debit card or
other electronic means of payment; a subscription in kind is not allowed. -/
def meioSubscricaoAdmitido : MeioSubscricao → Bool
  | .emEspecie => false
  | _ => true

/-- Source: Lei 27/2020 [anexo] art. 48 n.º 7 (vigor 1900-01-01). Collective and individual adhesion to an open fund is made by initial subscription of units by contributors; n.º 8: in an individual
adhesion the units belong to the participants. -/
def adesaoAFundoAbertoValida (subscricaoInicialPorContribuintes : Bool) : Bool := subscricaoInicialPorContribuintes

/-- Source: Lei 27/2020 [anexo] art. 48 n.º 8 (vigor 1900-01-01). In an individual adhesion to an open fund, the units belong to the participants (not to the contributor). -/
def unidadesPertencemAosParticipantes (adesaoIndividual : Bool) : Bool := adesaoIndividual

/-- Source: Lei 27/2020 [anexo] art. 48 n.º 9 (vigor 1900-01-01). The values of units of open funds are computed daily and (n.º 10) published daily where the units are sold. -/
def valoresCalculadosEDivulgadosDiariamente (calculadoNoDia divulgadoNoDia : Bool) : Bool := calculadoNoDia && divulgadoNoDia

/-- Last day allowed for the quarterly disclosure of art. 48 n.º 11: the last day of the month after quarter `q` (1-4) of `ano`. -/
def limiteDivulgacaoTrimestral (ano q : Nat) : Date :=
  let m := q * 3
  let y2 := if m = 12 then ano + 1 else ano
  let m2 := if m = 12 then 1 else m + 1
  ⟨y2, m2, Date.daysInMonth y2 m2⟩

/-- Source: Lei 27/2020 [anexo] art. 48 n.º 11 (vigor 1900-01-01). In open funds, unit values, the itemised composition of investments and the number of units in circulation are disclosed at
least quarterly, by the last day of the month after the quarter, on the manager's website, and kept available for at least one year. -/
def divulgacaoTrimestralConforme (ano q : Nat) (noSitioDaGestora : Bool) (divulgadoEm disponivelAte : Date) : Bool :=
  noSitioDaGestora && decide (divulgadoEm ≤ limiteDivulgacaoTrimestral ano q) && decide (addMonths divulgadoEm 12 ≤ disponivelAte)

/-- Disclosure for the last quarter falls in January of the next year, on its 31st. -/
theorem limiteDivulgacao_quarto_trimestre (ano : Nat) : limiteDivulgacaoTrimestral ano 4 = ⟨ano + 1, 1, 31⟩ := by
  simp [limiteDivulgacaoTrimestral, Date.daysInMonth]

/-! ## Anexo, art. 53: investment rules -/

/-- Source: Lei 27/2020 [anexo] art. 53 n.º 3 (vigor 1900-01-01). Investments in the associate or in a company in a control or group relation with it are at most 5 % of the portfolio
value each (read: each entity), and all companies of the associate's group together at most 10 %. `investimentos` are the amounts
per entity of the associate's group, `carteira` the portfolio value. -/
def limitesAssociadoRespeitados (carteira : Cents) (investimentos : List Cents) : Bool :=
  investimentos.all (fun v => decide (v * 100 ≤ carteira * 5)) &&
  decide ((investimentos.foldl (· + ·) 0) * 100 ≤ carteira * 10)

/-- Source: Lei 27/2020 [anexo] art. 53 n.º 2 (vigor 1900-01-01). The prudent-person principle: assets invested in the long-term interest of beneficiaries (in conflict, in their exclusive interest), for security, quality, liquidity
and return of the portfolio, predominantly on regulated or organised markets, derivatives only to reduce risk or manage the portfolio efficiently
and valued prudentially without excessive counterparty exposure, and diversified; n.º 1 and n.º 3 b) (several contributing companies: prudent diversification) are flags. -/
structure PrincipioGestorPrudente where
  melhorInteresseDosBeneficiarios : Bool
  seguranca : Bool
  predominanciaMercadosOrganizados : Bool
  derivadosSoParaReducaoDeRiscoOuGestaoEficiente : Bool
  derivadosAvaliadosPrudencialmente : Bool
  semExposicaoExcessivaAUmaContraparte : Bool
  diversificacao : Bool

/-- Source: Lei 27/2020 [anexo] art. 53 n.º 2 (vigor 1900-01-01). All elements of the prudent-person principle hold. -/
def investimentoConforme (p : PrincipioGestorPrudente) : Bool :=
  p.melhorInteresseDosBeneficiarios && p.seguranca && p.predominanciaMercadosOrganizados &&
  p.derivadosSoParaReducaoDeRiscoOuGestaoEficiente && p.derivadosAvaliadosPrudencialmente &&
  p.semExposicaoExcessivaAUmaContraparte && p.diversificacao

/-- With two entities in the associate's group, the 10 % group cap is implied by the 5 % individual caps (it only binds when
three or more entities are involved). -/
theorem limite10_redundante_para_duas_entidades (carteira a b : Int)
    (h : limitesAssociadoRespeitados carteira [a, b] = true) : (a + b) * 100 ≤ carteira * 10 := by
  unfold limitesAssociadoRespeitados at h
  simp only [List.all_cons, List.all_nil, List.foldl_cons, List.foldl_nil, Bool.and_true, Bool.and_eq_true,
    decide_eq_true_eq] at h
  obtain ⟨_, h3⟩ := h
  have h4 : (a + b) * 100 ≤ carteira * 10 := by simpa using h3
  exact h4

/-- The group cap binds from three entities on: three entities of 5 % each exceed it. -/
theorem limite10_vincula_com_tres_entidades :
    limitesAssociadoRespeitados 1000000 [50000, 50000, 50000] = false := by decide

/-! ## Anexo, art. 57: investment policy -/

/-- Source: Lei 27/2020 [anexo] art. 57 n.º 2 (vigor 1900-01-01). The investment policy is included in the management contract of closed funds (art. 26 n.º 1 d)) or in the
management regulation of open funds. -/
def politicaIncluidaNoInstrumento (fundoAberto noContratoGestao noRegulamentoGestao : Bool) : Bool :=
  if fundoAberto then noRegulamentoGestao else noContratoGestao

/-- Source: Lei 27/2020 [anexo] art. 57 n.º 3 (vigor 1900-01-01). The statement of investment policy principles includes at least the risk evaluation methods, the risk management processes, the asset
allocation strategy (given the nature and duration of the liabilities) and how ESG factors are taken into account; n.º 4 a): it is published on the manager's website. -/
def declaracaoPrincipiosConforme (metodosAvaliacaoRisco processosGestaoRiscos estrategiaAfetacaoAtivos fatoresASG publicadaNoSitio : Bool) : Bool :=
  metodosAvaliacaoRisco && processosGestaoRiscos && estrategiaAfetacaoAtivos && fatoresASG && publicadaNoSitio

/-- Latest date of the next review of the statement: three years after the last review, or the date of a significant change
in the investment policy if earlier ("imediatamente na sequência" is read as: no later than that date). -/
def limiteRevisaoDeclaracao (ultimaRevisao : Date) (alteracaoSignificativa : Option Date) : Date :=
  match alteracaoSignificativa with
  | none => addMonths ultimaRevisao 36
  | some a => if a ≤ addMonths ultimaRevisao 36 then a else addMonths ultimaRevisao 36

/-- Source: Lei 27/2020 [anexo] art. 57 n.º 4 (vigor 1900-01-01). The statement is reviewed at least every three years and immediately after significant changes of the investment policy. -/
def declaracaoRevistaNoPrazo (ultimaRevisao revisao : Date) (alteracaoSignificativa : Option Date) : Bool :=
  decide (revisao ≤ limiteRevisaoDeclaracao ultimaRevisao alteracaoSignificativa)

/-- Source: Lei 27/2020 [anexo] art. 57 n.º 5 (vigor 1900-01-01). A manager using external credit ratings must assess their adequacy, with additional assessments where possible, to reduce exclusive and automatic reliance. -/
def usoDeNotacoesExternasConforme (usaNotacoes avaliouAdequacao reduziuDependenciaExclusiva : Bool) : Bool :=
  !usaNotacoes || (avaliouAdequacao && reduziuDependenciaExclusiva)

/-! ## Anexo, art. 63: excess funding -/

/-- Excess of the assets over `pct` milli-percent of the sum of present values of pensions in payment, past-service liabilities
and future-service liabilities, in units of 10⁻⁵ cents. -/
def excessoEscalado (patrimonio pensoes servicosPassados servicosFuturos : Cents) (pct : Rate) : Int :=
  patrimonio * 100000 - (pensoes + servicosPassados + servicosFuturos) * pct

/-- Source: Lei 27/2020 [anexo] art. 63 n.º 1 (vigor 1900-01-01). Excess can be returned to the associate only if, for five consecutive years and for structural reasons, the assets exceeded each year the ASF percentage
of the sum of the liabilities, and a minimum funding percentage is kept after the return. -/
def excessoElegivel (anosConsecutivosComExcesso : Nat) (razoesEstruturais : Bool) : Bool :=
  decide (5 ≤ anosConsecutivosComExcesso) && razoesEstruturais

/-- Source: Lei 27/2020 [anexo] art. 63 n.º 1 (vigor 1900-01-01). Largest amount that can be returned (10⁻⁵ cents): the excess, but not so much that funding falls below the minimum percentage `pctMinimo`. -/
def devolucaoMaxima (patrimonio pensoes servicosPassados servicosFuturos : Cents) (pctExcesso pctMinimo : Rate) : Int :=
  let excesso := excessoEscalado patrimonio pensoes servicosPassados servicosFuturos pctExcesso
  let folga := excessoEscalado patrimonio pensoes servicosPassados servicosFuturos pctMinimo
  max 0 (min excesso folga)

/-- Causes that, if found in the last five consecutive years, prevent the return (n.º 4). -/
structure CausasDoExcesso where
  mudancaPressupostosOuMetodos : Bool
  alteracaoDoPlano : Bool
  reducaoDrasticaParticipantesSemDireitos : Bool

/-- Source: Lei 27/2020 [anexo] art. 63 n.º 4 (vigor 1900-01-01). The ASF does not authorise the return when the excess resulted, directly or indirectly, from a change of assumptions or calculation methods, a plan change or a
drastic reduction of participants without vested rights in the last five consecutive years; n.º 5: when no more participants are admitted, a drastic reduction blocks the return whatever
the time elapsed; n.º 6: a drastic reduction through termination agreements with express waiver of plan rights does not block. -/
def devolucaoProibida (c : CausasDoExcesso) (reducaoDrasticaEmQualquerData : Bool) (naoSaoAdmitidosMaisParticipantes acordosComRenuncia : Bool) : Bool :=
  c.mudancaPressupostosOuMetodos || c.alteracaoDoPlano ||
  (!acordosComRenuncia &&
    (c.reducaoDrasticaParticipantesSemDireitos || (naoSaoAdmitidosMaisParticipantes && reducaoDrasticaEmQualquerData)))

/-- Source: Lei 27/2020 [anexo] art. 63 n.º 3 (vigor 1900-01-01). The return needs prior ASF approval, requested jointly and with reasons by the manager and the associate, with the report of the plan's responsible actuary. -/
def pedidoDevolucaoInstruido (conjuntoManagerEAssociado fundamentado relatorioAtuario : Bool) : Bool :=
  conjuntoManagerEAssociado && fundamentado && relatorioAtuario

/-- Source: Lei 27/2020 [anexo] art. 63 n.º 8 (vigor 1900-01-01). If the associate funds several plans (through pension funds or collective adhesions, mechanisms equivalent to these apart), the return in one needs no financial insufficiency in the others. -/
def outrosPlanosSemInsuficiencia (insuficienciaFinanceiraDosOutros : List Bool) : Bool := insuficienciaFinanceiraDosOutros.all (!·)

/-- Source: Lei 27/2020 [anexo] art. 63 n.º 7 (vigor 1900-01-01). The article applies, with adaptations, to defined-contribution funds (on the values not allocated to participants) and to health-benefit plans. -/
def art63Aplicavel (beneficioDefinido contribuicaoDefinidaValoresNaoAlocados planoBeneficiosSaude : Bool) : Bool :=
  beneficioDefinido || contribuicaoDefinidaValoresNaoAlocados || planoBeneficiosSaude

/-- Source: Lei 27/2020 [anexo] art. 63 n.º 2 (vigor 1900-01-01). The percentage of n.º 1 is set by the ASF case by case, considering the value and risks of the assets and liabilities; the ASF may authorise the return only if all conditions hold. -/
def devolucaoPodeSerAutorizada (anos : Nat) (estrutural : Bool) (c : CausasDoExcesso) (reducaoQualquerData semNovosParticipantes acordos : Bool)
    (pedidoInstruido outrosPlanosOk : Bool) : Bool :=
  excessoElegivel anos estrutural && !devolucaoProibida c reducaoQualquerData semNovosParticipantes acordos &&
  pedidoInstruido && outrosPlanosOk

/-- n.º 5 is stricter than n.º 4: a drastic reduction older than five years does not block under n.º 4 alone, but blocks a plan
closed to new participants. -/
theorem n5_mais_estrito_que_n4 :
    devolucaoProibida ⟨false, false, false⟩ true false false = false ∧
    devolucaoProibida ⟨false, false, false⟩ true true false = true := by decide

/-- n.º 6 lifts only the block by drastic reduction: a change of assumptions still blocks even with termination agreements. -/
theorem n6_so_levanta_a_reducao_drastica (c : CausasDoExcesso) (q ns : Bool) (h : c.mudancaPressupostosOuMetodos = true ∨ c.alteracaoDoPlano = true) :
    devolucaoProibida c q ns true = true := by
  unfold devolucaoProibida
  rcases h with h | h <;> simp [h]

/-- With agreements waiving the rights, a drastic reduction never blocks (n.º 6 prevails over n.ºs 4 and 5 for that cause). -/
theorem n6_agreements_levantam_bloqueio (q ns : Bool) :
    devolucaoProibida ⟨false, false, true⟩ q ns true = false := by
  simp [devolucaoProibida]

/-! ## Anexo, art. 70: examination of the authorisation request (management companies) -/

/-- Source: Lei 27/2020 [anexo] art. 70 n.º 1 (vigor 1900-01-01). If the request is not properly instructed, the ASF informs the applicants' representative of the irregularities within one month; the
representative has one month to correct them, otherwise the request lapses and is filed. -/
def irregularidadesComunicadasNoPrazo (recebimento comunicacao : Date) : Bool := ateMeses recebimento comunicacao 1

/-- Source: Lei 27/2020 [anexo] art. 70 n.º 1 (vigor 1900-01-01). The request lapses when the irregularities are not corrected within one month of the ASF notice. -/
def pedidoCaduca (comunicacao : Date) (suprimidasEm : Option Date) (hoje : Date) : Bool :=
  match suprimidasEm with
  | some d => !ateMeses comunicacao d 1
  | none => decide (addMonths comunicacao 1 < hoje)

/-- Source: Lei 27/2020 [anexo] art. 70 n.º 3 (vigor 1900-01-01). The ASF decides on conformity within three months of the request being correctly and completely instructed. -/
def decisaoConformidadeNoPrazo (instrucaoCompleta decisao : Date) : Bool := ateMeses instrucaoCompleta decisao 3

/-- Source: Lei 27/2020 [anexo] art. 70 n.º 5 (vigor 1900-01-01). The ASF must consult the Banco de Portugal or the CMVM before authorising a management company that is a subsidiary of a
credit institution, investment firm, UCITS/AIF manager or self-managed collective undertaking (alínea a), a subsidiary of the parent of such an entity (b), or controlled by the same person that controls one (c). -/
def consultaObrigatoria (filialDeEntidade filialDaEmpresaMaeDeEntidade controladaPelaMesmaPessoa : Bool) : Bool :=
  filialDeEntidade || filialDaEmpresaMaeDeEntidade || controladaPelaMesmaPessoa

/-- Source: Lei 27/2020 [anexo] art. 70 n.º 6 (vigor 1900-01-01). The authority consulted has two months to reply. -/
def respostaConsultaNoPrazo (consulta resposta : Date) : Bool := ateMeses consulta resposta 2

/-! ## Anexo, art. 73: registration of directors and key function holders -/

/-- Source: Lei 27/2020 [anexo] art. 73 n.º 1 (vigor 1900-01-01). Prior registration with the ASF is required for the members of the management body and other effective directors, the members of the supervisory
body and the statutory auditor, and the key function holders other than the actuarial function. -/
def exigeRegistoPrevio (membroAdministracaoOuDirecaoEfetiva membroFiscalizacaoOuROC responsavelFuncaoChave funcaoAtuarial : Bool) : Bool :=
  membroAdministracaoOuDirecaoEfetiva || membroFiscalizacaoOuROC || (responsavelFuncaoChave && !funcaoAtuarial)

/-- Source: Lei 27/2020 [anexo] art. 73 n.º 2 (vigor 1900-01-01). Registration is a necessary condition to perform the functions, except where the ASF authorises transitional performance because it is
essential to sound and prudent management. -/
def exercicioDeFuncoesAdmitido (registado autorizacaoTransitoriaASF : Bool) : Bool := registado || autorizacaoTransitoriaASF

/-- Source: Lei 27/2020 [anexo] art. 73 n.º 7 (vigor 1900-01-01). Registration is deemed done if the ASF does not pronounce within 30 days of receiving the duly instructed request or, if it asked for further information, within 30
days of receiving it. -/
def registoPorDecurso (instrucao : Date) (informacaoComplementarRecebidaEm : Option Date) (pronunciamento : Option Date) (hoje : Date) : Bool :=
  let inicio := match informacaoComplementarRecebidaEm with | some d => d | none => instrucao
  (match pronunciamento with
   | some p => !ateDias inicio p 30
   | none => true) && decide (inicio.addDays 30 < hoje)

/-- Source: Lei 27/2020 [anexo] art. 73 n.º 8 (vigor 1900-01-01). When legal persons are elected or designated to the management or supervisory bodies, the natural persons they appoint must be registered as well. -/
def pessoasSingularesDePessoaColetivaRegistadas (pessoaColetivaDesignada pessoasSingularesRegistadas : Bool) : Bool :=
  !pessoaColetivaDesignada || pessoasSingularesRegistadas

/-- Source: Lei 27/2020 [anexo] art. 73 n.º 9 (vigor 1900-01-01). The definitive commercial registry of the designation of a member of the management or supervisory body depends on the registration with the ASF. -/
def registoComercialDefinitivoAdmitido (registoASFEfetuado : Bool) : Bool := registoASFEfetuado

/-- Source: Lei 27/2020 [anexo] art. 73 n.º 6 (vigor 1900-01-01). The ASF consults the Banco de Portugal or the CMVM whenever the person is registered with them. -/
def consultaRegistoObrigatoria (pessoaRegistadaNoutraAutoridade : Bool) : Bool := pessoaRegistadaNoutraAutoridade

/-! ## Anexo, art. 74: refusal of registration -/

/-- Outcome of a refusal of registration. -/
inductive AmbitoRecusa
  | soPessoasEmCausa
  | prazoParaRegularizar
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 74 n.º 2 (vigor 1900-01-01). A refusal covers only the persons who fail the requirements, unless they are the majority of the members of the body or the legal or statutory requirements for the body's normal
functioning are no longer met, in which case the ASF sets a period to regularise. `naoCumprem` of `total` members fail. -/
def ambitoRecusa (naoCumprem total : Nat) (funcionamentoNormalPerdido : Bool) : AmbitoRecusa :=
  if 2 * naoCumprem > total || funcionamentoNormalPerdido then .prazoParaRegularizar else .soPessoasEmCausa

/-- Source: Lei 27/2020 [anexo] art. 74 n.º 1 (vigor 1900-01-01). A refusal based on a missing requirement is communicated to the interested persons and to the manager. -/
def recusaComunicada (aosInteressados aGestora : Bool) : Bool := aosInteressados && aGestora

/-- Exactly half of the members failing is not a majority. -/
theorem metade_nao_e_maioria (n : Nat) :
    ambitoRecusa n (2 * n) false = .soPessoasEmCausa := by
  unfold ambitoRecusa
  simp

/-! ## Anexo, art. 81: attribution of voting rights -/

/-- How the votes of one holder relate to the acquirer (alíneas a) to i) of n.º 1 and exceptions of n.ºs 2 to 4). -/
structure RelacaoDeVoto where
  emNomeProprioPorContaDoAdquirente : Bool
  sociedadeEmDominioOuRelacaoEstreita : Bool
  /-- n.º 2: the dominating company of a fund manager and the funds' associates, with the manager voting independently -/
  excecaoGestoraIndependente : Bool
  acordoDeExercicio : Bool
  vinculadoAInstrucoesDeTerceiro : Bool
  adquirenteESociedadeEMembroDeOrgao : Bool
  acordoParaAdquirirVotos : Bool
  acoesEmGarantiaOuDepositadasComVotosAtribuidos : Bool
  poderesDiscricionarios : Bool
  acordoParaDominioOuFrustrarAlteracao : Bool
  acordoSobreTransmissibilidade : Bool
  presuncaoIlidida : Bool
  imputavelAOutraPessoaDaLista : Bool

/-- Source: Lei 27/2020 [anexo] art. 81 n.º 1 (vigor 1900-01-01). Votes attributed to the acquirer besides those of shares it owns or has usufruct of: held by third parties for its account (a); by a company in control or close relation (b), save n.º 2;
by holders with an exercise agreement unless bound to follow third-party instructions (c); by board members if the acquirer is a company (d); that it may acquire by agreement (e); of shares held in guarantee, administered or deposited with it with
votes attributed (f); of holders who gave it discretionary powers (g); of persons with an agreement to gain control or frustrate a change of control or otherwise a concerted influence (h), where n.ºs 3-4 presume concert in agreements on share
transferability unless rebutted before the ASF; and those attributable to any of these persons by a similar criterion (i). -/
def votosImputaveis (r : RelacaoDeVoto) : Bool :=
  r.emNomeProprioPorContaDoAdquirente ||
  (r.sociedadeEmDominioOuRelacaoEstreita && !r.excecaoGestoraIndependente) ||
  (r.acordoDeExercicio && !r.vinculadoAInstrucoesDeTerceiro) ||
  r.adquirenteESociedadeEMembroDeOrgao || r.acordoParaAdquirirVotos || r.acoesEmGarantiaOuDepositadasComVotosAtribuidos ||
  r.poderesDiscricionarios || r.acordoParaDominioOuFrustrarAlteracao ||
  (r.acordoSobreTransmissibilidade && !r.presuncaoIlidida) || r.imputavelAOutraPessoaDaLista

/-- Source: Lei 27/2020 [anexo] art. 81 n.º 5 (vigor 1900-01-01). Voting rights are computed over all shares with voting rights, whether or not their exercise is suspended: `votos * 100000 ≥ totalAcoesComVoto * limiteMilliPercent`. -/
def atingeLimite (votos totalAcoesComDireitoDeVoto : Nat) (limiteMilliPercent : Nat) : Bool :=
  decide (votos * 100000 ≥ totalAcoesComDireitoDeVoto * limiteMilliPercent)

/-- Source: Lei 27/2020 [anexo] art. 81 n.º 6 (vigor 1900-01-01). Votes not counted: (a) held by investment firms or credit institutions from firm-commitment underwriting or placement with guarantee, if not exercised or used to intervene in management and
transferred within one year of acquisition; (b) shares traded only for clearing and settlement in the usual short cycle; (c) shares held by custodians acting as such and voting only on written or electronic instructions; (d) holdings
of a market maker that reach or exceed 5 % of voting rights, if it does not intervene in management nor influence the acquisition of the shares or support their price. -/
def votosExcluidos (aquisicao cessao : Date) (tomadaFirme naoExercidosNemUsados : Bool) (soCompensacaoLiquidacao : Bool)
    (custodia soComInstrucoes : Bool) (criadorMercado : Bool) (pctCriador : Nat) (naoIntervemNemInfluencia : Bool) : Bool :=
  (tomadaFirme && naoExercidosNemUsados && ateMeses aquisicao cessao 12) || soCompensacaoLiquidacao ||
  (custodia && soComInstrucoes) || (criadorMercado && decide (5000 ≤ pctCriador) && naoIntervemNemInfluencia)

/-- A concerted-influence presumption on transferability agreements can be rebutted (n.º 4): with the rebuttal, such an agreement alone attributes no votes. -/
theorem presuncao_ilidida_afasta_imputacao (r : RelacaoDeVoto)
    (h : r.emNomeProprioPorContaDoAdquirente = false) (h2 : r.sociedadeEmDominioOuRelacaoEstreita = false)
    (h3 : r.acordoDeExercicio = false) (h4 : r.adquirenteESociedadeEMembroDeOrgao = false) (h5 : r.acordoParaAdquirirVotos = false)
    (h6 : r.acoesEmGarantiaOuDepositadasComVotosAtribuidos = false) (h7 : r.poderesDiscricionarios = false)
    (h8 : r.acordoParaDominioOuFrustrarAlteracao = false) (h9 : r.imputavelAOutraPessoaDaLista = false)
    (h10 : r.presuncaoIlidida = true) : votosImputaveis r = false := by
  simp [votosImputaveis, h, h2, h3, h4, h5, h6, h7, h8, h9, h10]

/-! ## Anexo, art. 90: statute changes of management companies -/

/-- Statute changes distinguished by art. 90. -/
inductive AlteracaoEstatutos
  | firmaOuDenominacao
  | objeto
  | capital (reducao : Bool)
  | categoriasDeAcoes
  | estruturaAdministracaoOuFiscalizacao
  | dissolucao
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 90 n.º 1 (vigor 1900-01-01). Changes that need prior ASF authorisation: name, object, share capital (only a reduction), creation or change of share categories, structure of the management or supervision, dissolution. -/
def carecedeAutorizacaoPrevia : AlteracaoEstatutos → Bool
  | .capital reducao => reducao
  | .outra => false
  | _ => true

/-- Source: Lei 27/2020 [anexo] art. 90 n.º 2 (vigor 1900-01-01). Other changes need no prior authorisation but are communicated to the ASF within five days (read: of the change). -/
def comunicacaoNoPrazo (a : AlteracaoEstatutos) (alteracao comunicacao : Date) : Bool :=
  carecedeAutorizacaoPrevia a || ateDias alteracao comunicacao 5

/-- Increasing the share capital never needs authorisation, only a reduction does. -/
theorem aumentoDeCapital_sem_autorizacao : carecedeAutorizacaoPrevia (.capital false) = false := rfl

/-! ## Anexo, art. 91: revocation of the authorisation of management companies -/

/-- The grounds of art. 91 n.º 1 as facts. -/
structure FundamentosRevogacao where
  obtidaPorFalsasDeclaracoes : Bool
  /-- cessou a atividade, sem interrupção, neste dia; `none`, não a cessou -/
  semAtividadeDesde : Option Date
  /-- o dia da apreciação, ou aquele em que a atividade foi retomada -/
  hoje : Date
  deixouDeCumprirFundosPropriosEPlanoInadequadoOuIncumprido : Bool
  comunicacaoOuDesignacaoOmitidaOuRecusada : Bool
  /-- n.º 2: the company did the communication or designated another accepted director in the ASF's deadline -/
  regularizadoNoPrazoDaASF : Bool
  programaDeAtividadesSemAprovacaoOuAlteracaoNaoAutorizada : Bool
  irregularidadesGraves : Bool
  condicoesDeAcessoPerdidas : Bool
  violacaoDeLeisPondoEmRisco : Bool

/-- Source: Lei 27/2020 [anexo] art. 91 n.º 1 (vigor 1900-01-01). The authorisation may be revoked if any ground holds: false statements or illicit means (a); ceasing activity for an uninterrupted period of more than 12 months (b); own-funds
shortfall with an inadequate plan or a breach of the approved plan (c); no communication or refused designation of a board or supervisory member (d), which by n.º 2 is not a ground if the company regularised it within the ASF's deadline; programme of
activities withdrawn or unauthorised change (e); serious irregularities (f); loss of access conditions (g); breaches of law risking the interests of participants or market functioning (h). -/
def podeRevogar (f : FundamentosRevogacao) : Bool :=
  f.obtidaPorFalsasDeclaracoes ||
  (f.semAtividadeDesde.any fun d => decide (addMonths d 12 < f.hoje)) ||
  f.deixouDeCumprirFundosPropriosEPlanoInadequadoOuIncumprido ||
  (f.comunicacaoOuDesignacaoOmitidaOuRecusada && !f.regularizadoNoPrazoDaASF) ||
  f.programaDeAtividadesSemAprovacaoOuAlteracaoNaoAutorizada || f.irregularidadesGraves ||
  f.condicoesDeAcessoPerdidas || f.violacaoDeLeisPondoEmRisco

/-- Up to the last day of the twelve months, inactivity is not a ground: it takes "superior a 12
meses". -/
theorem doze_meses_nao_bastam (f : FundamentosRevogacao) (d : Date)
    (h : f.semAtividadeDesde = some d) (h0 : ¬ addMonths d 12 < f.hoje)
    (h1 : f.obtidaPorFalsasDeclaracoes = false) (h2 : f.deixouDeCumprirFundosPropriosEPlanoInadequadoOuIncumprido = false)
    (h3 : f.comunicacaoOuDesignacaoOmitidaOuRecusada = false) (h4 : f.programaDeAtividadesSemAprovacaoOuAlteracaoNaoAutorizada = false)
    (h5 : f.irregularidadesGraves = false) (h6 : f.condicoesDeAcessoPerdidas = false) (h7 : f.violacaoDeLeisPondoEmRisco = false) :
    podeRevogar f = false := by
  simp [podeRevogar, h, h0, h1, h2, h3, h4, h5, h6, h7]

/-- Sem atividade desde 10 de janeiro de 2025: fundamento a partir de 11 de janeiro de 2026. -/
example : [10, 11].map (fun d => podeRevogar ⟨false, some ⟨2025, 1, 10⟩, ⟨2026, 1, d⟩, false, false,
    false, false, false, false, false⟩) = [false, true] := by decide

/-- A regularised omission of communication (n.º 2) is no ground. -/
theorem regularizacao_afasta_alinea_d (f : FundamentosRevogacao) (h : f.regularizadoNoPrazoDaASF = true)
    (h0 : f.semAtividadeDesde = none)
    (h1 : f.obtidaPorFalsasDeclaracoes = false) (h2 : f.deixouDeCumprirFundosPropriosEPlanoInadequadoOuIncumprido = false)
    (h4 : f.programaDeAtividadesSemAprovacaoOuAlteracaoNaoAutorizada = false)
    (h5 : f.irregularidadesGraves = false) (h6 : f.condicoesDeAcessoPerdidas = false) (h7 : f.violacaoDeLeisPondoEmRisco = false) :
    podeRevogar f = false := by
  simp [podeRevogar, h, h0, h1, h2, h4, h5, h6, h7]

/-! ## Anexo, art. 101: regulatory own funds of insurers managing pension funds -/

/-- Source: Lei 27/2020 [anexo] art. 101 n.º 1 (vigor 1900-01-01). Insurers managing pension funds must at all times hold regulatory own funds at least equal to the required solvency margin computed under art. 98 of the RJFP. -/
def fundosPropriosRegulamentaresAdequados (fundosPropriosRegulamentares margemSolvenciaExigida : Cents) : Bool :=
  decide (margemSolvenciaExigida ≤ fundosPropriosRegulamentares)

/-- Source: Lei 27/2020 [anexo] art. 101 n.º 3 (vigor 1900-01-01). The basic own funds counted for the regulatory own funds are not eligible own funds to cover the solvency capital requirement and the minimum capital
requirement of the insurance regime; what remains eligible is the rest. -/
def fundosPropriosElegiveisParaSCRouMCR (fundosPropriosDeBase afetosAosFundosPropriosRegulamentares : Cents) : Cents :=
  max 0 (fundosPropriosDeBase - afetosAosFundosPropriosRegulamentares)

/-- Source: Lei 27/2020 [anexo] art. 101 n.º 2 (vigor 1900-01-01). The elements of the regulatory own funds are those of the pension fund managers' own funds, matched where applicable to the basic own funds of the insurance regime. -/
def elementosCorrespondemAFundosDeBase (elementoPrevistoNoRegimeDasGestoras correspondeAFundoPropriosDeBase : Bool) : Bool :=
  elementoPrevistoNoRegimeDasGestoras && correspondeAFundoPropriosDeBase

/-- The same own funds are not counted twice: the eligible amount plus the amount tied to pension fund management never exceeds the basic own funds. -/
theorem sem_dupla_contagem (base afetos : Int) (_h : 0 ≤ afetos) (h2 : afetos ≤ base) :
    fundosPropriosElegiveisParaSCRouMCR base afetos + afetos ≤ base := by
  unfold fundosPropriosElegiveisParaSCRouMCR
  rw [Int.max_def]
  split <;> (dsimp only [Cents, Law.Cents] at *; omega)

/-! ## Anexo, art. 106: forbidden or conditioned acts -/

/-- Acts considered by art. 106 n.ºs 1 and 2. -/
inductive Ato
  | adquirirAcoesProprias
  | concederEmprestimos
  | contrairEmprestimos
  | oferecerAtivosDoFundoEmGarantia
  deriving DecidableEq, Repr

/-- Source: Lei 27/2020 [anexo] art. 106 n.º 1 (vigor 1900-01-01). A manager acting on its own account may not acquire own shares nor grant loans. -/
def vedadoPorContaPropria : Ato → Bool
  | .adquirirAcoesProprias => true
  | .concederEmprestimos => true
  | _ => false

/-- Source: Lei 27/2020 [anexo] art. 106 n.º 2 (vigor 1900-01-01). A manager acting as manager of the pension fund may not acquire own shares, grant loans, borrow (except for clear liquidity need and temporarily), or offer the fund's assets as guarantee
(except under repo or securities lending contracts, or others for efficient portfolio management as set by ASF regulation). -/
def vedadoComoGestora (a : Ato) (necessidadeInequivocaDeLiquidez temporario : Bool) (reporteEmprestimoOuGestaoEficazNosTermosDaASF : Bool) : Bool :=
  match a with
  | .adquirirAcoesProprias => true
  | .concederEmprestimos => true
  | .contrairEmprestimos => !(necessidadeInequivocaDeLiquidez && temporario)
  | .oferecerAtivosDoFundoEmGarantia => !reporteEmprestimoOuGestaoEficazNosTermosDaASF

/-- Source: Lei 27/2020 [anexo] art. 106 n.º 3 (vigor 1900-01-01). The manager, its subcontractors (art. 123 of the RJFP), their governing bodies and companies in a control or group relation may not buy fund assets for themselves nor sell their own assets to the funds
managed (directly or through an intermediary); n.º 4: the same for the associate, its governing bodies and its group companies as to the fund it finances. -/
def negocioComPartesRelacionadas (entidadeOuSubcontratadaOuOrgaoOuGrupo associadoOuOrgaoOuGrupo compraAoFundoOuVendeAoFundo : Bool) : Bool :=
  (entidadeOuSubcontratadaOuOrgaoOuGrupo || associadoOuOrgaoOuGrupo) && compraAoFundoOuVendeAoFundo

/-- Source: Lei 27/2020 [anexo] art. 106 n.º 5 (vigor 1900-01-01). Such acts are allowed when done on regulated markets, multilateral or organised trading systems with unknown counterparty (a); or when notified to the ASF at least 30 days ahead, with transparency, proven
prevalence of the fund's interest and unequivocal advantage to the fund (b). -/
def negocioAdmitido (viaMercadoOrganizado contraparteDesconhecida : Bool) (notificacao ato : Date)
    (transparencia prevalenciaInteresseDoFundo vantagemInequivoca : Bool) : Bool :=
  (viaMercadoOrganizado && contraparteDesconhecida) ||
  (decide (notificacao.addDays 30 ≤ ato) && transparencia && prevalenciaInteresseDoFundo && vantagemInequivoca)

/-- Source: Lei 27/2020 [anexo] art. 106 n.º 3 (vigor 1900-01-01). A related-party purchase or sale of n.ºs 3 and 4 is forbidden unless it is admitted under n.º 5 (the n.ºs 3 and 4 are "sem prejuízo" of n.º 5). -/
def negocioVedado (viaMercadoOrganizado contraparteDesconhecida : Bool) (notificacao ato : Date)
    (transparencia prevalenciaInteresseDoFundo vantagemInequivoca : Bool)
    (entidadeOuSubcontratadaOuOrgaoOuGrupo associadoOuOrgaoOuGrupo compraAoFundoOuVendeAoFundo : Bool) : Bool :=
  negocioComPartesRelacionadas entidadeOuSubcontratadaOuOrgaoOuGrupo associadoOuOrgaoOuGrupo compraAoFundoOuVendeAoFundo &&
  !negocioAdmitido viaMercadoOrganizado contraparteDesconhecida notificacao ato transparencia prevalenciaInteresseDoFundo vantagemInequivoca

/-- The prohibitions of n.º 1 (own account) and n.º 2 (as manager) coincide for own shares and loans granted: acting as manager
adds only the borrowing and guarantee limits. -/
theorem vedacoes_a_e_b_coincidem (a : Ato) (h : a = .adquirirAcoesProprias ∨ a = .concederEmprestimos)
    (x y z : Bool) : vedadoPorContaPropria a = vedadoComoGestora a x y z := by
  rcases h with rfl | rfl <;> rfl

/-- Notification on the day before 30 days is too late: the act on day 29 after notification is not admitted by alínea b). -/
theorem notificacao_29_dias_nao_basta :
    negocioAdmitido false false ⟨2026, 1, 1⟩ ⟨2026, 1, 30⟩ true true true = false := by decide

/-! ## Anexo, art. 108: governance requirements -/

/-- Source: Lei 27/2020 [anexo] art. 108 n.º 1 (vigor 2025-12-28). An effective system of governance with sound and prudent management: organisation with segregated responsibilities and an effective information flow (n.º 2 a)),
proportionate (b), ESG factors in investment decisions (c), periodically reviewed (n.º 3), documented policies on risk management, internal control, internal audit, remuneration and, where applicable, actuarial matters and
outsourcing (n.º 4), and continuity measures with network and information systems compliant with Regulation (EU) 2022/2554 (n.º 6). -/
structure SistemaGovernacao where
  estruturaAdequadaEResponsabilidadesSegregadas : Bool
  proporcionalAosRiscos : Bool
  fatoresASGConsiderados : Bool
  revistoPeriodicamente : Bool
  politicaGestaoRiscos : Bool
  politicaControloInterno : Bool
  politicaAuditoriaInterna : Bool
  politicaRemuneracao : Bool
  politicaAtuarialQuandoAplicavel : Bool
  politicaSubcontratacaoQuandoAplicavel : Bool
  continuidadeESistemasDORA : Bool

/-- Source: Lei 27/2020 [anexo] art. 108 n.º 2 (vigor 2025-12-28). The governance system meets every requirement listed. -/
def sistemaGovernacaoConforme (s : SistemaGovernacao) : Bool :=
  s.estruturaAdequadaEResponsabilidadesSegregadas && s.proporcionalAosRiscos && s.fatoresASGConsiderados && s.revistoPeriodicamente &&
  s.politicaGestaoRiscos && s.politicaControloInterno && s.politicaAuditoriaInterna && s.politicaRemuneracao &&
  s.politicaAtuarialQuandoAplicavel && s.politicaSubcontratacaoQuandoAplicavel && s.continuidadeESistemasDORA

/-- Source: Lei 27/2020 [anexo] art. 108 n.º 5 (vigor 2025-12-28). The policies are approved beforehand by the management body, reviewed at least every three years and adapted whenever there is a significant change in the governance system or the area. -/
def politicasRevistasNoPrazo (aprovadasPeloOrgaoDeAdministracao : Bool) (ultimaRevisao hoje : Date) (alteracaoSignificativaNaoRefletida : Bool) : Bool :=
  aprovadasPeloOrgaoDeAdministracao && decide (hoje ≤ addMonths ultimaRevisao 36) && !alteracaoSignificativaNaoRefletida

/-- Source: Lei 27/2020 [anexo] art. 108 n.º 7 (vigor 2025-12-28). At least two persons must effectively run the entity, unless the ASF, on a reasoned assessment of size, nature, scale and complexity, authorises a single one. -/
def pessoasQueDirigemEfetivamente (n : Nat) (asfAutorizaApenasUma : Bool) : Bool :=
  decide (2 ≤ n) || (decide (n = 1) && asfAutorizaApenasUma)

/-- No authorisation by the ASF means at least two persons; nobody running the entity is never admissible. -/
theorem zero_pessoas_nunca_admitido (b : Bool) : pessoasQueDirigemEfetivamente 0 b = false := by
  simp [pessoasQueDirigemEfetivamente]

end Law.Acts.Lei_27_2020.P001
