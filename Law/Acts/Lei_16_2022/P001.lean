import Law.Common
import Law.Prazos.Counting

/-!
# Lei das Comunicações Eletrónicas (Lei 16/2022): transitional rules, ARN procedures, market-analysis calendar,
# commitments and co-investment, contract deposit

## Articles formalized (source: `Lei 16/2022`, consolidated text in `data/dre.sqlite3`)
* `[decreto]` art. 10 (n.ºs 2, 3, 4), art. 12 (n.ºs 1-4), art. 13 (n.ºs 1, 2).
* `[anexo]` (the Lei das Comunicações Eletrónicas, "LCE"): art. 10 (public consultation), 12 and 14 (disputes),
  19 (register), 23 (rights of way), 29 (accounting separation), 71 and 72 (internal-market consolidation),
  75 (review of market analyses), 79 (opinion of the AdC), 81 (access and interconnection), 95 (termination rates),
  96 (co-investment), 99 (voluntary separation), 100 (commitments), 121 (contract deposit).
* Triaged (see `results/triage/Lei_16_2022_001.jsonl`): `[anexo]` art. 115.

## Modelling choices and readings
* Units are those the text uses: months (via `Law.Prazos.addMonths`), calendar days (`Date.addDays`), and "dias úteis" /
  "semanas" as plain counts. Working days are not converted to calendar days, and the rules on counting periods
  (`Law.Prazos.Counting`) are not applied.
* Facts left to judgment ("circunstâncias excecionais devidamente fundamentadas", "objetivas, proporcionais,
  transparentes e não discriminatórias") are `Bool` inputs.
* Decreto art. 13 n.º 1: "90 dias após a sua publicação" is read as publication date + 90 days; with publication on
  2022-08-16 this gives 2022-11-14, the vigor date the DB shows (example after `entradaEmVigor`).
* LCE art. 71 n.º 5: the "prazo adicional de dois meses" is counted from the Commission's notice of serious doubts; the text
  does not say from when. LCE art. 14 n.º 5: "aguarda quatro meses pelo parecer" is read as: the ARN may adopt the
  definitive measure once the opinion has arrived or four months have run, whichever comes first.
* LCE art. 75 n.º 2: "até quatro meses antes do termo" is read as
  `apresentação ≤ mesesAntes termo 4`; an objection of the Commission after one month
  from the proposal has no effect.
* LCE art. 23 n.º 7: compensation is read as due whenever a right of use is restricted or revoked before its term under n.º 6.
* LCE art. 96 n.º 2 c) and art. 100 n.º 11 contain cross-references that point to provisions with another content; the
  two readings are modelled side by side (see findings).
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* LCE art. 187 n.º 1: «à contagem dos prazos administrativos previstos na presente lei aplicam-se as
  regras constantes do artigo 87.º do Código do Procedimento Administrativo» (working days). For the
  periods of arts. 14 and 45, n.º 2 sends to the rules of the European Commission.
* Decreto art. 12 n.º 1: the 60 days are for companies to comply, and the text does not say whether
  that is a "prazo administrativo". `fimDoPrazo12_1` counts consecutive days and does not move the
  end. Other reading: art. 187 applies, and the period, counted in working days, ends later.

## Findings
* Art. 96 n.º 2 c) lets a firm with "as caraterísticas enumeradas no n.º 1 do artigo 100.º" publish
  "atempadamente" instead of six months ahead. The reference is wrong: art. 100 n.º 1 lists three
  kinds of commitment (a, b, c), not characteristics of a firm; those are in art. 101 n.º 1, which
  gives the exception its content, wholesale-only firms (`condicaoC_art101_dispensa`). The theorems
  `condicaoC_leituras_divergem` (∀ co-investments) and `condicaoC_literal_ignora_art101` compare
  this with the article as cited.
* Art. 100 n.ºs 9 and 11 cite the wrong article. N.º 11 sets a seven-year minimum for co-investment
  commitments «tornados vinculativos nos termos do n.º 4 do artigo 95.º», and n.º 9 applies «Sem
  prejuízo do disposto no n.º 4 do artigo 95.º». Art. 95 n.º 4 has the ARN supervise the Union voice
  termination rates and makes nothing binding; the rule that makes a co-investment commitment
  binding is art. 96 n.º 4 («torna esse compromisso vinculativo»), which art. 72 n.º 4 b) cites
  correctly. Only the reference is wrong: n.º 11 describes the commitments in its own words, so the
  minimum is read with art. 96 n.º 4 and applies (`minAnosCorrigido_96n4`).
  `minAnosLiteral_nunca_aplica` shows what the printed reference would give, and it is not claimed
  as an effect.

## Left out
Pure organisational or declaratory provisions: Decreto art. 10 n.º 1, LCE art. 10 n.ºs 3-5 (publication duties), art. 12 n.ºs 5-7,
art. 14 n.ºs 1-3, 7, art. 19 n.ºs 1, 3, 4, art. 23 n.ºs 4-5, art. 29 n.º 3's content of the audit, art. 71 n.ºs 2, 3, 8, 9, art. 72
n.ºs 2, 6, art. 81 n.ºs 1, 2, 4, 6, art. 95 n.ºs 4, 6, art. 96 n.ºs 5-8, art. 99 n.ºs 2-7, 9, 10, art. 100 n.ºs 1-3, 5-10, 12-16;
the detailed cost criteria of art. 95 n.º 2 a)-g), i), j) are inputs only. The text of art. 99 n.º 9 refers to "objetivos gerais previstos
no artigo 4.º" while the general objectives are in art. 5 (art. 4 is on the independence of the ARN); this is noted but not modelled.
-/

namespace Law.Acts.Lei_16_2022.P001

open Law
open Law.Prazos (addMonths mesesAntes)

/-! ## Decreto, art. 10, 12, 13 -/

/-- Source: Lei 16/2022 [decreto] art. 10 n.º 2 (vigor 2022-11-14). A regulation or act of the ANACOM adopted under Lei 5/2004
stays in force until replaced or revoked, if not incompatible with the new LCE. -/
def regulamentoAnteriorMantemSe (adotadoAoAbrigoDaLei5_2004 incompativelComALCE substituidoOuRevogado : Bool) : Bool :=
  adotadoAoAbrigoDaLei5_2004 && !incompativelComALCE && !substituidoOuRevogado

/-- Source: Lei 16/2022 [decreto] art. 10 n.º 3 (vigor 2022-11-14). Portaria 1473-B/2008 stays in force until revoked by the
portaria of LCE arts. 167 and 168. -/
def portaria1473B2008EmVigor (revogadaPelaPortariaDosArts167e168 : Bool) : Bool := !revogadaPelaPortariaDosArts167e168

/-- Source: Lei 16/2022 [decreto] art. 10 n.º 4 (vigor 2022-11-14). The technical and security conditions must be approved,
after consulting operators and providers, within 90 days after publication of the law. -/
def condicoesTecnicasAprovadasNoPrazo (consultouOperadores : Bool) (publicacao aprovacao : Date) : Bool :=
  consultouOperadores && decide (aprovacao ≤ publicacao.addDays 90)

/-- Source: Lei 16/2022 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The provisions of the LCE that enter into force on the
day after publication: art. 59, art. 62 n.ºs 3-7, art. 65, art. 177, art. 178 n.º 3 q), arts. 179 to 183.
`num` is the n.º and `alinea` the alínea of the provision (`none` for the whole article). -/
def antecipado (art : Nat) (num : Option Nat) (alinea : Option Char) : Bool :=
  art == 59 || (art == 62 && (match num with | some n => decide (3 ≤ n ∧ n ≤ 7) | none => false)) || art == 65 ||
  art == 177 || (art == 178 && num == some 3 && alinea == some 'q') || decide (179 ≤ art ∧ art ≤ 183)

/-- Source: Lei 16/2022 [decreto] art. 13 n.º 1 (vigor 1900-01-01). General entry into force: 90 days after publication. -/
def entradaEmVigorGeral (publicacao : Date) : Date := publicacao.addDays 90

/-- Source: Lei 16/2022 [decreto] art. 13 n.ºs 1, 2 (vigor 1900-01-01). Date a provision of the LCE enters into force:
the day after publication for the provisions of n.º 2, otherwise 90 days after publication. -/
def entradaEmVigor (publicacao : Date) (art : Nat) (num : Option Nat) (alinea : Option Char) : Date :=
  if antecipado art num alinea then publicacao.addDays 1 else entradaEmVigorGeral publicacao

example : entradaEmVigorGeral ⟨2022, 8, 16⟩ = ⟨2022, 11, 14⟩ := by decide
example : entradaEmVigor ⟨2022, 8, 16⟩ 177 none none = ⟨2022, 8, 17⟩ := by decide
example : entradaEmVigor ⟨2022, 8, 16⟩ 178 (some 3) (some 'p') = ⟨2022, 11, 14⟩ := by decide
example : entradaEmVigor ⟨2022, 8, 16⟩ 178 (some 3) (some 'q') = ⟨2022, 8, 17⟩ := by decide

/-- Source: Lei 16/2022 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Who must comply with art. 136 n.ºs 4 and 5 LCE: companies
offering publicly available networks and services, except number-independent interpersonal services and machine-to-machine
transmission services. -/
def sujeitaAoPrazo12_1 (acessivelAoPublico interpessoalIndependenteDeNumeros transmissaoMaquinaAMaquina : Bool) : Bool :=
  acessivelAoPublico && !interpessoalIndependenteDeNumeros && !transmissaoMaquinaAMaquina

/-- Source: Lei 16/2022 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Last day to comply: 60 days after the (general) entry into force. -/
def fimDoPrazo12_1 (entradaEmVigor : Date) : Date := entradaEmVigor.addDays 60

/-- Source: Lei 16/2022 [decreto] art. 12 n.º 1 (vigor 1900-01-01). A subject company is in default on `hoje` if it has not
complied and the 60 days have passed. -/
def emIncumprimento12_1 (sujeita cumpriu : Bool) (entradaEmVigor hoje : Date) : Bool :=
  sujeita && !cumpriu && decide (fimDoPrazo12_1 entradaEmVigor < hoje)

/-- Source: Lei 16/2022 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Art. 120 n.ºs 6 and 7 LCE apply to contracts already
concluded only if they are altered (new contracts are outside this rule and always covered). -/
def aplica120_6e7 (celebradoAntesDaEntradaEmVigor alterado : Bool) : Bool := !celebradoAntesDaEntradaEmVigor || alterado

/-- Source: Lei 16/2022 [decreto] art. 12 n.º 3 (vigor 1900-01-01). The emergency-access obligations of art. 67 LCE bind from the
opening to the public of each means of access (`abertura = none` while it is not open). -/
def vinculativoAcessoEmergencia (abertura : Option Date) (hoje : Date) : Bool :=
  match abertura with
  | some a => decide (a ≤ hoje)
  | none => false

/-- Source: Lei 16/2022 [decreto] art. 12 n.º 4 (vigor 1900-01-01). The ANACOM's first geographic survey (art. 173 LCE) is due by 2023-12-21. -/
def primeiroLevantamentoNoPrazo (concluidoEm : Date) : Bool := decide (concluidoEm ≤ ⟨2023, 12, 21⟩)

/-- Art. 136 LCE is not among the provisions that enter into force early, so the 60 days of Decreto art. 12 n.º 1 run from the
general entry into force. -/
theorem art136_nao_antecipado (n : Option Nat) (a : Option Char) : antecipado 136 n a = false := by
  simp [antecipado]

/-! ## LCE art. 10, 12, 14, 19, 23, 29 -/

/-- Source: Lei 16/2022 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Public consultation is due when a measure with significant
market impact (including restrictions under art. 34 and end-user rights measures) is intended. -/
def consultaPublicaDevida (medidaComImpactoSignificativoNoMercado : Bool) : Bool := medidaComImpactoSignificativoNoMercado

/-- Source: Lei 16/2022 [anexo] art. 10 n.º 2 (vigor 1900-01-01). The period for comments may not be shorter than 30 working
days, save exceptional duly justified circumstances. -/
def prazoConsultaValido (diasUteis : Nat) (excecionalFundamentada : Bool) : Bool :=
  decide (30 ≤ diasUteis) || excecionalFundamentada

/-- Source: Lei 16/2022 [anexo] art. 12 n.º 1 (vigor 1900-01-01). The ARN decides, at the request of a party, disputes between
subject companies, between those and companies benefiting from access or interconnection obligations, or between companies and
providers of associated facilities. -/
def litigioAbrangido12 (entreEmpresasSujeitas entreSujeitaEBeneficiaria entreEmpresaEFornecedorRecursosConexos : Bool) : Bool :=
  entreEmpresasSujeitas || entreSujeitaEBeneficiaria || entreEmpresaEFornecedorRecursosConexos

/-- Source: Lei 16/2022 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The request must say expressly that the ARN's intervention is
sought and be accompanied by all the information needed to decide. -/
def pedidoRegular12 (indicaIntervencaoDaARN instruidoComElementosNecessarios : Bool) : Bool :=
  indicaIntervencaoDaARN && instruidoComElementosNecessarios

/-- Source: Lei 16/2022 [anexo] art. 12 n.º 3 (vigor 1900-01-01). The ARN's intervention must be requested within one year from the
start of the dispute. -/
def intervencaoSolicitadaNoPrazo12 (inicioDoLitigio pedido : Date) : Bool := decide (pedido ≤ addMonths inicioDoLitigio 12)

/-- Source: Lei 16/2022 [anexo] art. 12 n.º 4 (vigor 1900-01-01). The ARN's decision must be given within 90 working days of the
request, save exceptional duly justified circumstances. -/
def decisaoNoPrazo12 (diasUteisDesdeOPedido : Nat) (excecionalFundamentada : Bool) : Bool :=
  decide (diasUteisDesdeOPedido ≤ 90) || excecionalFundamentada

/-- Source: Lei 16/2022 [anexo] art. 12 n.º 8 (vigor 1900-01-01).
Source: Lei 16/2022 [anexo] art. 14 n.º 7 (vigor 1900-01-01). The public consultation of art. 10 does not apply to dispute decisions. -/
def consultaPublicaAplicavel (decisaoDeLitigio : Bool) : Bool := !decisaoDeLitigio

/-- Source: Lei 16/2022 [anexo] art. 14 n.º 4 (vigor 1900-01-01). The ARN notifies the BEREC (ORECE) when a cross-border dispute
affects trade between Member States. -/
def deveNotificarORECE (afetaTrocasComerciais : Bool) : Bool := afetaTrocasComerciais

/-- Source: Lei 16/2022 [anexo] art. 14 n.º 5 (vigor 1900-01-01). In a dispute affecting trade, the ARN waits four months for the
BEREC opinion before adopting measures. Exception: provisional measures that it considers necessary, in exceptional
circumstances (art. 11), may be adopted at once. -/
def podeAdotarMedidasDefinitivas14 (afetaTrocasComerciais : Bool) (mesesDesdeANotificacao : Nat) (parecerRecebido : Bool) : Bool :=
  !afetaTrocasComerciais || parecerRecebido || decide (4 ≤ mesesDesdeANotificacao)

/-- Source: Lei 16/2022 [anexo] art. 14 n.º 5 (vigor 1900-01-01). Provisional measures during the wait: only in exceptional
circumstances and if necessary to safeguard competition or end-user interests. -/
def podeAdotarMedidasProvisorias14 (circunstanciaExcecional necessariaParaConcorrenciaOuUtilizadores : Bool) : Bool :=
  circunstanciaExcecional && necessariaParaConcorrenciaOuUtilizadores

/-- Source: Lei 16/2022 [anexo] art. 14 n.º 6 (vigor 1900-01-01). The ARN's decision must be taken within 22 working days after the BEREC opinion. -/
def decisaoNoPrazo14 (diasUteisAposOParecer : Nat) : Bool := decide (diasUteisAposOParecer ≤ 22)

/-- Source: Lei 16/2022 [anexo] art. 14 n.º 8 (vigor 1900-01-01). The cross-border dispute regime does not apply to radio-spectrum
coordination disputes covered by art. 49. -/
def regimeTransfronteirico14Aplicavel (coordenacaoDeEspectroDoArt49 : Bool) : Bool := !coordenacaoDeEspectroDoArt49

/-- Source: Lei 16/2022 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Companies that must be in the register: those subject to the
notification duties of art. 17. -/
def devemConstarDoRegisto (oferecePublicamente sujeitaAoArt17 : Bool) : Bool := oferecePublicamente && sujeitaAoArt17

/-- Source: Lei 16/2022 [anexo] art. 19 n.º 2 (vigor 1900-01-01). The ARN must register the company and issue the declaration
within five working days of a duly presented notification. -/
def inscricaoNoPrazo19 (diasUteisDesdeAComunicacao : Nat) : Bool := decide (diasUteisDesdeAComunicacao ≤ 5)

/-- A right granted by art. 23 LCE. -/
inductive Direito
  | expropriacaoEServidoes
  | usoDominioPublicoEmIgualdade
  | requererUsoDominioPublico
  deriving DecidableEq, Repr

/-- Source: Lei 16/2022 [anexo] art. 23 n.ºs 1, 2 (vigor 1900-01-01). Rights guaranteed: public networks and publicly available
services have the rights of n.º 1 a) and b); non-public networks and services not available to the public only the right to
request use of the public domain. -/
def direitos (redePublicaOuServicoAcessivelAoPublico : Bool) : List Direito :=
  if redePublicaOuServicoAcessivelAoPublico then [.expropriacaoEServidoes, .usoDominioPublicoEmIgualdade]
  else [.requererUsoDominioPublico]

/-- Source: Lei 16/2022 [anexo] art. 23 n.º 3 (vigor 1900-01-01). The authority must decide a right-of-way request within six
consecutive months of its presentation, except in expropriation procedures. -/
def decisaoDominioPublicoNoPrazo (pedido decisao : Date) (processoDeExpropriacao : Bool) : Bool :=
  processoDeExpropriacao || decide (decisao ≤ addMonths pedido 6)

/-- Source: Lei 16/2022 [anexo] art. 23 n.º 6 (vigor 1900-01-01). A right of use of the public domain may not be restricted or
revoked before its term, except with the holder's consent or in justified cases. -/
def restricaoAdmissivel (antesDoTermo consentimentoDoTitular casoJustificado : Bool) : Bool :=
  !antesDoTermo || consentimentoDoTitular || casoJustificado

/-- Source: Lei 16/2022 [anexo] art. 23 n.º 7 (vigor 1900-01-01). Holders are compensated (fully or partly) for special and
abnormal burdens or damage when the right is restricted or revoked before its term. -/
def compensacaoDevida (restringidoAntesDoTermo : Bool) : Bool := restringidoAntesDoTermo

/-- Only the holders of public networks and publicly available services have the right to expropriation and easements. -/
theorem expropriacao_so_publicas (b : Bool) (h : Direito.expropriacaoEServidoes ∈ direitos b) : b = true := by
  cases b <;> simp_all [direitos]

/-- Source: Lei 16/2022 [anexo] art. 29 n.º 1 (vigor 1900-01-01). A company offering public networks or publicly available
services with special or exclusive rights in other sectors must keep separate accounts (independently audited) or create legally
distinct entities. -/
def deveTerContabilidadeSeparada (oferecePublicamente direitosEspeciaisOuExclusivosNoutroSetor : Bool) : Bool :=
  oferecePublicamente && direitosEspeciaisOuExclusivosNoutroSetor

/-- Source: Lei 16/2022 [anexo] art. 29 n.º 2 (vigor 1900-01-01). The ARN may exempt a company whose annual turnover in
electronic-communications activities in the Union is below 50 000 000 € (amount in cents). -/
def dispensavelPelaARN (volumeDeNegociosAnualEmCentimos : Int) : Bool := decide (volumeDeNegociosAnualEmCentimos < 5000000000)

/-- Source: Lei 16/2022 [anexo] art. 29 n.º 3 (vigor 1900-01-01). A company not subject to accounting control under its own law
must have its annual financial reports independently audited and published. -/
def deveAuditarEPublicarRelatorios (oferecePublicamente sujeitaAControloContabilistico : Bool) : Bool :=
  oferecePublicamente && !sujeitaAControloContabilistico

/-- The threshold is strict: a turnover of exactly 50 000 000 € is not "inferior". -/
theorem cinquenta_milhoes_nao_dispensavel : dispensavelPelaARN 5000000000 = false := by decide

/-! ## LCE art. 71, 72, 75, 79, 81 -/

/-- Subject of a draft decision, for art. 71 n.º 4. -/
inductive Materia71
  | mercadoRelevanteDiferenteDaRecomendacao
  | designacaoDeEmpresaComPMS
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 16/2022 [anexo] art. 71 n.º 1 b) (vigor 1900-01-01). End of the (non-extendable) one-month period within which
the Commission, BEREC and other regulators may comment on the notified draft. -/
def fimDoPrazoDeComentarios71 (notificacao : Date) : Date := addMonths notificacao 1

/-- Source: Lei 16/2022 [anexo] art. 71 n.ºs 4, 5 (vigor 1900-01-01). The ARN must postpone approval of a draft on a market
definition different from the recommendation, or on SMP designation, that affects trade between Member States, when the
Commission has said it sees a barrier to the internal market or has serious doubts. -/
def exigeAdiamento71 (m : Materia71) (afetaComercioEntreEstadosMembros comissaoManifestouDuvidas : Bool) : Bool :=
  decide (m ≠ .outra) && afetaComercioEntreEstadosMembros && comissaoManifestouDuvidas

/-- Reaction of the Commission during the additional period of art. 71 n.º 5. -/
inductive ReacaoCE71
  | nada
  | pedeRetirada
  | retiraReservas
  deriving DecidableEq, Repr

/-- Source: Lei 16/2022 [anexo] art. 71 n.ºs 5, 6, 7 (vigor 1900-01-01). May the ARN adopt the definitive decision? Without a
postponement requirement, yes. With it: not during the two additional months (counted from the Commission's notice) unless the
Commission withdraws its reservations (n.º 7); never if the Commission asks for the draft's withdrawal (n.º 6). -/
def podeAprovarDecisaoDefinitiva71 (adiamento : Bool) (mesesDesdeOAviso : Nat) (r : ReacaoCE71) : Bool :=
  if adiamento then
    match r with
    | .retiraReservas => true
    | .pedeRetirada => false
    | .nada => decide (2 ≤ mesesDesdeOAviso)
  else true

/-- Action of the ARN after the Commission asks for withdrawal, art. 71 n.º 6. -/
inductive Acao71
  | retirar (comunicouACEEAoORECE : Bool)
  | alterar (resubmeteuAConsultaPublica resubmeteuAConsolidacao : Bool)

/-- Source: Lei 16/2022 [anexo] art. 71 n.º 6 (vigor 1900-01-01). Within six months of the notification of the Commission's request the ARN
must either withdraw the draft (informing the Commission and BEREC) or amend it and submit it again to both procedures. -/
def cumpre71_6 (a : Option Acao71) (mesesDesdeANotificacao : Nat) : Bool :=
  decide (mesesDesdeANotificacao ≤ 6) &&
  (match a with
   | some (.retirar c) => c
   | some (.alterar c1 c2) => c1 && c2
   | none => false)

/-- Without a withdrawal request, the postponement ends after two months. -/
theorem adiamento71_termina (a : Bool) (r : ReacaoCE71) (h : r ≠ .pedeRetirada) :
    podeAprovarDecisaoDefinitiva71 a 2 r = true := by
  cases a <;> cases r <;> simp_all [podeAprovarDecisaoDefinitiva71]

/-- A withdrawal request blocks approval at any time, however long the ARN waits. -/
theorem pedido_retirada_bloqueia (m : Nat) : podeAprovarDecisaoDefinitiva71 true m .pedeRetirada = false := by
  simp [podeAprovarDecisaoDefinitiva71]

/-- Source: Lei 16/2022 [anexo] art. 72 n.º 1 (vigor 1900-01-01). When the Commission notifies, within the one-month period of art. 71, that
a draft imposing, maintaining, altering or removing specific obligations would create an obstacle or raises serious doubts, the ARN
postpones approval for three months from the notification; this is the end of that period. -/
def fimDoAdiamento72 (notificacaoDaComissao : Date) : Date := addMonths notificacaoDaComissao 3

/-- Source: Lei 16/2022 [anexo] art. 72 n.º 3 (vigor 1900-01-01). The ARN may, before the end of the three months, amend or withdraw the draft
or keep it, if BEREC has issued and published within six weeks of the start of the period an opinion sharing the Commission's doubts
and proposing amendments. -/
def facultadeAntesDoFim72_3 (oreceEmitiuEPublicouParecerPartilhandoDuvidas : Bool) (semanasDesdeOInicio : Nat) : Bool :=
  oreceEmitiuEPublicouParecerPartilhandoDuvidas && decide (semanasDesdeOInicio ≤ 6)

/-- Source: Lei 16/2022 [anexo] art. 72 n.º 4 a) (vigor 1900-01-01). Last day of the Commission's window to recommend amendment or
withdrawal: one month after the three months. -/
def fimDaJanelaDaComissao72 (notificacaoDaComissao : Date) : Date := addMonths (fimDoAdiamento72 notificacaoDaComissao) 1

/-- Source: Lei 16/2022 [anexo] art. 72 n.ºs 4 a), 5 (vigor 1900-01-01). Time (months) the ARN has to communicate its final decision after the
Commission's recommendation or withdrawal of reservations: one month, extendable (`none`: no bound stated) if the amended
draft goes back to public consultation. -/
def prazoDecisaoFinal72_4a (voltaAConsultaPublica : Bool) : Option Nat := if voltaAConsultaPublica then none else some 1

/-- Source: Lei 16/2022 [anexo] art. 72 n.º 4 a) (vigor 1900-01-01). A reasoned justification is due when the ARN did not follow the Commission's recommendation. -/
def exigeJustificacao72_4a (acolheuARecomendacao : Bool) : Bool := !acolheuARecomendacao

/-- Source: Lei 16/2022 [anexo] art. 72 n.º 4 b) (vigor 1900-01-01). The procedure of art. 71 n.º 6 applies (withdrawal or amendment within six
months) when the Commission requires withdrawal of a draft under art. 96 n.º 4 or art. 104 n.º 3 and BEREC shares its doubts. -/
def aplicaProcedimento71_6 (comissaoExigeRetirada oreceCompartilhaDuvidas abrangidoPor96n4Ou104n3 : Bool) : Bool :=
  comissaoExigeRetirada && oreceCompartilhaDuvidas && abrangidoPor96n4Ou104n3

/-- Earlier of two dates. -/
def minData (a b : Date) : Date := if a ≤ b then a else b

/-- Source: Lei 16/2022 [anexo] art. 75 n.º 1 a), b) (vigor 1900-01-01). Latest date for analysing a relevant market and notifying the draft: five years
from the approval of the latest analysis (a); three years from the Commission's approval of the revised recommendation for markets not
previously notified (b). Both limbs apply where both exist; the earlier governs. Limb c) (when justified) is not a deadline. -/
def limiteDaAnalise75 (aprovacaoDaAnaliseMaisRecente : Option Date) (aprovacaoDaRevisaoDaRecomendacao : Option Date)
    (mercadoNaoNotificadoAnteriormente : Bool) : Option Date :=
  let a := aprovacaoDaAnaliseMaisRecente.map (fun d => addMonths d 60)
  let b := if mercadoNaoNotificadoAnteriormente then aprovacaoDaRevisaoDaRecomendacao.map (fun d => addMonths d 36) else none
  match a, b with
  | some x, some y => some (minData x y)
  | some x, none => some x
  | none, y => y

/-- Source: Lei 16/2022 [anexo] art. 75 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. The five-year period of a) may exceptionally be extended by one
year if the ARN submitted a justified proposal to the Commission at least four months before its end
and the Commission did not object within one month of the submission. -/
def prorrogacaoAdmitida75 (fimDoPrazo apresentacao : Date) (objecaoDaComissao : Option Date) : Bool :=
  decide (apresentacao ≤ mesesAntes fimDoPrazo 4) &&
  (match objecaoDaComissao with
   | none => true
   | some o => decide (addMonths apresentacao 1 < o))

/-- Source: Lei 16/2022 [anexo] art. 75 n.º 2 (vigor 1900-01-01). End of the extended period. -/
def fimDoPrazoProrrogado75 (fimDoPrazo : Date) : Date := addMonths fimDoPrazo 12

/-- Source: Lei 16/2022 [anexo] art. 75 n.º 3 (vigor 1900-01-01). With BEREC's assistance (requested when the ARN will not finish in time) the analysis and
the imposition of specific obligations must be completed and notified within six months of the deadline. -/
def fimDoPrazoComAssistenciaORECE75 (prazoVencido : Date) : Date := addMonths prazoVencido 6

/-- Longest horizon: five years, one year of extension and six months of BEREC assistance. -/
example : fimDoPrazoComAssistenciaORECE75 (fimDoPrazoProrrogado75 (addMonths ⟨2024, 3, 15⟩ 60)) = ⟨2030, 9, 15⟩ := by decide

/-- Source: Lei 16/2022 [anexo] art. 79 n.º 1 (vigor 1900-01-01). Market-analysis and SMP-determination drafts require the AdC's prior opinion. -/
def parecerPrevioDaAdCObrigatorio (projetoDeAnaliseDeMercadoOuPMS : Bool) : Bool := projetoDeAnaliseDeMercadoOuPMS

/-- Source: Lei 16/2022 [anexo] art. 79 n.º 1 (vigor 1900-01-01). The AdC's opinion must be given within 30 working days of the request. -/
def parecerDaAdCNoPrazo (diasUteisDesdeASolicitacao : Nat) : Bool := decide (diasUteisDesdeASolicitacao ≤ 30)

/-- Source: Lei 16/2022 [anexo] art. 81 n.º 3 (vigor 1900-01-01). Access and interconnection obligations must be objective, proportional,
transparent and non-discriminatory. -/
def obrigacaoDeAcessoConforme (objetiva proporcional transparente naoDiscriminatoria : Bool) : Bool :=
  objetiva && proporcional && transparente && naoDiscriminatoria

/-- Source: Lei 16/2022 [anexo] art. 81 n.º 5 (vigor 1900-01-01). The ARN must assess the results of specific access and interconnection obligations within five
years of the previous measure applied to the same companies. -/
def avaliacaoNoPrazo81 (medidaAnterior avaliacao : Date) : Bool := decide (avaliacao ≤ addMonths medidaAnterior 60)

/-! ## LCE art. 95, 96, 99, 100 -/

/-- Source: Lei 16/2022 [anexo] art. 95 n.º 1 (vigor 1900-01-01). The ARN may analyse the voice-termination markets when the Commission
decided not to impose a maximum termination rate on mobile networks, on fixed networks, or on neither. -/
def podeAnalisarMercadosDeTerminacao (comissaoImpoeMovel comissaoImpoeFixa : Bool) : Bool := !comissaoImpoeMovel || !comissaoImpoeFixa

/-- Inputs for the principles of art. 95 n.º 2. Each field says whether the cost study complies with the limb. -/
structure CriteriosTerminacao where
  operadorEficiente : Bool
  custoIncrementalPorDiferenca : Bool
  soCustosEvitaveis : Bool
  capacidadeSuplementarSoParaTerminacao : Bool
  semTaxasDeFrequencias : Bool
  soCustosComerciaisDiretos : Bool
  mesmosCustosUnitariosParaTodasAsRedesFixas : Bool
  /-- market share assumed for the minimum efficient scale, in milli-percent. -/
  quotaDeMercadoEscalaEficiente : Int
  depreciacaoEconomica : Bool
  tecnologiaProspetivaIP : Bool
  vozFixaSoEmPacotes : Bool
  custosCorrentes : Bool
  modelizacaoAscendenteLRIC : Bool

/-- Source: Lei 16/2022 [anexo] art. 95 n.º 2 a)-j) (vigor 1900-01-01). Cost-oriented termination rates must observe all the principles: for mobile
networks, e) (no spectrum fees) and h) (minimum efficient scale at a market share of at least 20 %) apply; for fixed networks, g) (same unit
costs for all operators) applies and j) requires voice to be treated as carried exclusively in packets. -/
def criteriosn2Cumpridos (redeMovel : Bool) (c : CriteriosTerminacao) : Bool :=
  c.operadorEficiente && c.custoIncrementalPorDiferenca && c.soCustosEvitaveis && c.capacidadeSuplementarSoParaTerminacao &&
  (!redeMovel || c.semTaxasDeFrequencias) && c.soCustosComerciaisDiretos &&
  (redeMovel || c.mesmosCustosUnitariosParaTodasAsRedesFixas) &&
  (!redeMovel || decide (20000 ≤ c.quotaDeMercadoEscalaEficiente)) &&
  c.depreciacaoEconomica && c.tecnologiaProspetivaIP && (redeMovel || c.vozFixaSoEmPacotes)

/-- Source: Lei 16/2022 [anexo] art. 95 n.º 3 (vigor 1900-01-01). The costs of the efficient operator are assessed on current costs and by a bottom-up
long-run incremental cost model. -/
def metodologiaN3Cumprida (c : CriteriosTerminacao) : Bool := c.custosCorrentes && c.modelizacaoAscendenteLRIC

/-- Source: Lei 16/2022 [anexo] art. 95 n.º 5 (vigor 1900-01-01). The ARN may at any time require a company that does not respect the
Commission's termination rates to correct its prices, following the procedure of art. 181. -/
def podeExigirCorrecaoDePrecos (empresaNaoRespeitaPrecosDaComissao : Bool) : Bool := empresaNaoRespeitaPrecosDaComissao

/-- The 20 % floor of art. 95 n.º 2 h) is inclusive ("não inferior a 20 %"): 20 % passes, 19,999 % fails. -/
theorem escala_minima_20 (c : CriteriosTerminacao) :
    (criteriosn2Cumpridos true { c with quotaDeMercadoEscalaEficiente := 19999 }) = false := by
  simp [criteriosn2Cumpridos]

/-- Co-investment offer, for art. 96 n.º 2. -/
structure Coinvestimento where
  abertaAQualquerEmpresaDuranteAVidaDaRede : Bool
  acessoACapacidadeTotal : Bool
  flexibilidadeDeValorEMomento : Bool
  possibilidadeDeReforcarParticipacao : Bool
  direitosReciprocosAposImplantacao : Bool
  mesesDePublicidadeAntesDaImplantacao : Nat
  /-- extension of the six months "com fundamento em circunstâncias nacionais", in months. -/
  prolongamentoPorCircunstanciasNacionais : Nat
  /-- the firm has the characteristics of a wholesale-only firm (art. 101 n.º 1). -/
  empresaExclusivamenteGrossista : Bool
  publicadaAtempadamente : Bool
  mecanismoDeAdaptacaoConfirmadoPelaARN : Bool
  cumpreCriteriosDoArt97 : Bool
  boaFe : Bool

/-- Reading of the reference in art. 96 n.º 2 c). -/
inductive Leitura
  | literal   -- "n.º 1 do artigo 100.º"
  | art101    -- art. 101 n.º 1, wholesale-only firms
  deriving DecidableEq, Repr

/-- Source: Lei 16/2022 [anexo] art. 96 n.º 2 c) (vigor 1900-01-01). The offer must be made public at least six months before the start of deployment (this
period may be lengthened for national circumstances), or "atempadamente" if the firm has the characteristics listed in the cited
provision. Under `Leitura.literal` the cited art. 100 n.º 1 lists no characteristics, so the alternative never applies. -/
def condicaoC (l : Leitura) (c : Coinvestimento) : Bool :=
  decide (6 + c.prolongamentoPorCircunstanciasNacionais ≤ c.mesesDePublicidadeAntesDaImplantacao) ||
  (decide (l = .art101) && c.empresaExclusivamenteGrossista && c.publicadaAtempadamente)

/-- Source: Lei 16/2022 [anexo] art. 96 n.º 2 (vigor 1900-01-01). All of a)-e) must hold cumulatively when the ARN evaluates the commitments. -/
def propostaCumpreN2 (l : Leitura) (c : Coinvestimento) : Bool :=
  c.abertaAQualquerEmpresaDuranteAVidaDaRede &&
  (c.acessoACapacidadeTotal && c.flexibilidadeDeValorEMomento && c.possibilidadeDeReforcarParticipacao && c.direitosReciprocosAposImplantacao) &&
  condicaoC l c && c.mecanismoDeAdaptacaoConfirmadoPelaARN && c.cumpreCriteriosDoArt97 && c.boaFe

/-- Source: Lei 16/2022 [anexo] art. 96 n.º 4 (vigor 1900-01-01). The ARN makes the commitment binding and imposes no further specific obligations on the new elements,
provided the conditions hold and at least one potential co-investor has concluded a co-investment agreement. -/
def semObrigacoesAdicionais (condicoesCumpridas : Bool) (acordosDeCoinvestimentoCelebrados : Nat) : Bool :=
  condicoesCumpridas && decide (1 ≤ acordosDeCoinvestimentoCelebrados)

/-- The two readings of art. 96 n.º 2 c) differ exactly for a wholesale-only firm that published timely but less than six months ahead. -/
theorem condicaoC_leituras_divergem (c : Coinvestimento) :
    condicaoC .literal c ≠ condicaoC .art101 c ↔
      (c.empresaExclusivamenteGrossista = true ∧ c.publicadaAtempadamente = true ∧
        c.mesesDePublicidadeAntesDaImplantacao < 6 + c.prolongamentoPorCircunstanciasNacionais) := by
  unfold condicaoC
  by_cases h1 : 6 + c.prolongamentoPorCircunstanciasNacionais ≤ c.mesesDePublicidadeAntesDaImplantacao <;>
    cases h2 : c.empresaExclusivamenteGrossista <;> cases h3 : c.publicadaAtempadamente <;> simp [h1] <;> omega

/-- For comparison only: with art. 100 n.º 1 taken as cited, `condicaoC .literal` is exactly the
six-month test. The "caraterísticas" are in art. 101 n.º 1, so this is not the effect of the
exception. -/
theorem condicaoC_literal_ignora_art101 (c : Coinvestimento) :
    condicaoC .literal c = decide (6 + c.prolongamentoPorCircunstanciasNacionais ≤ c.mesesDePublicidadeAntesDaImplantacao) := by
  simp [condicaoC]

/-- Read as a reference to art. 101, a wholesale-only firm that publishes in time and a few days ahead satisfies c). -/
theorem condicaoC_art101_dispensa (c : Coinvestimento) (h1 : c.empresaExclusivamenteGrossista = true)
    (h2 : c.publicadaAtempadamente = true) : condicaoC .art101 c = true := by
  simp [condicaoC, h1, h2]

/-- Source: Lei 16/2022 [anexo] art. 99 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. A vertically integrated company designated with SMP must inform
the ARN at least three months before transferring its local access assets (or a substantial part) to
a separate legal entity or setting up a separate business entity offering fully equivalent access.
-/
def informacaoTempestiva99 (informadaEm implementacaoEm : Date) : Bool :=
  decide (informadaEm ≤ mesesAntes implementacaoEm 3)

/-- Notice on 30 November for 28 February: the last day was 28 November. -/
example : informacaoTempestiva99 ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: Lei 16/2022 [anexo] art. 100 n.º 4 (vigor 1900-01-01). The ARN must run a market test on the proposed commitments, except when they manifestly do not meet one
or more of the relevant conditions or criteria. -/
def testeDeMercadoObrigatorio (manifestamenteNaoPreenchemCondicao : Bool) : Bool := !manifestamenteNaoPreenchemCondicao

/-- How a co-investment commitment can become binding. `art95n4` is the provision that art. 100 n.º 9 and 11 literally cite. -/
inductive ViaVinculativa
  | art95n4
  | art96n4
  | art100n9
  deriving DecidableEq, Repr

/-- Whether the route really makes commitments binding: art. 95 n.º 4 only entrusts the ARN with supervising the Union termination rates. -/
def viaExiste : ViaVinculativa → Bool
  | .art95n4 => false
  | .art96n4 => true
  | .art100n9 => true

/-- Source: Lei 16/2022 [anexo] art. 100 n.º 11 (vigor 1900-01-01). Minimum binding period (years) of co-investment commitments, read literally: seven years
for commitments made binding "nos termos do n.º 4 do artigo 95.º". -/
def minAnosLiteral : ViaVinculativa → Nat
  | .art95n4 => 7
  | _ => 0

/-- Source: Lei 16/2022 [anexo] art. 100 n.º 11 (vigor 1900-01-01). Same, reading the reference as art. 96 n.º 4 (where co-investment commitments are made
binding; compare art. 72 n.º 4 b)). -/
def minAnosCorrigido : ViaVinculativa → Nat
  | .art96n4 => 7
  | _ => 0

/-- Why the reference of art. 100 n.º 11 is wrong: art. 95 n.º 4 makes no commitment binding, so
with the printed reference no actual route gets the minimum. It is not claimed that the minimum
never applies: the reference is read as art. 96 n.º 4 (`minAnosCorrigido_96n4`). -/
theorem minAnosLiteral_nunca_aplica (v : ViaVinculativa) (h : viaExiste v = true) : minAnosLiteral v = 0 := by
  cases v <;> simp_all [viaExiste, minAnosLiteral]

/-- With the right reference, commitments made binding under art. 96 n.º 4 get the seven years. -/
theorem minAnosCorrigido_96n4 : minAnosCorrigido .art96n4 = 7 := rfl

/-! ## LCE art. 121 -/

/-- Source: Lei 16/2022 [anexo] art. 121 n.º 1 (vigor 1900-01-01). Providers of publicly available services (except machine-to-machine transmission) must deposit with the
ARN and the Direção-Geral do Consumidor a copy of contracts involving, even partly, general contractual clauses. -/
def deveDepositarContrato (servicoAcessivelAoPublico transmissaoMaquinaAMaquina contratoComClausulasGerais : Bool) : Bool :=
  servicoAcessivelAoPublico && !transmissaoMaquinaAMaquina && contratoComClausulasGerais

/-- Source: Lei 16/2022 [anexo] art. 121 n.º 2 (vigor 1900-01-01). The deposit must be made electronically within two working days of the start of use of the contract; if it
replaces a previous contract the model replaced must be indicated. -/
def depositoRegular (diasUteisDesdeOInicioDeUtilizacao : Nat) (porMeioEletronico substituiContratoAnterior indicouModeloSubstituido : Bool) : Bool :=
  decide (diasUteisDesdeOInicioDeUtilizacao ≤ 2) && porMeioEletronico && (!substituiContratoAnterior || indicouModeloSubstituido)

/-- Source: Lei 16/2022 [anexo] art. 121 n.º 3 (vigor 1900-01-01). The ARN determines the immediate cessation or adaptation of practices and contracts in use when they do not comply with the
rules it supervises or its determinations, or are manifestly disproportionate to the offer (notably in duration). -/
def arnDeterminaCessacaoOuAdaptacao (desconformidade manifestaDesproporcao : Bool) : Bool := desconformidade || manifestaDesproporcao

end Law.Acts.Lei_16_2022.P001
