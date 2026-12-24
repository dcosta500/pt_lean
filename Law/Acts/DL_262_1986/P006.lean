import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Societario.CSC

/-!
# Código das Sociedades Comerciais (DL 262/1986, anexo): sociedades anónimas, shares and bonds

## Articles formalized
286 (liability of previous holders), 288, 289, 291 (information), 297 (advances on profits), 304 (certificates),
319, 320, 323, 325 (own shares), 329 (consent to transfer), 341, 344 (shares without vote), 345 (redeemable shares),
346, 347 (amortization), 348, 350 (bond issues), 355, 357, 359 (bondholders), 362 (profit for variable-interest bonds),
366, 367 (convertible bonds).

## Modelling choices and readings
* Money in cents, percentages in milli-percent (`Law.Common`). Periods in months or years end on
  the corresponding day (`Law.Prazos.addMonths`); a period of `n` days after day `d` has `d + n`
  as last day. "Oito" and "quinze" days (289, 291) are counted as such; the Código Civil, art. 279
  d), treats them as one and two weeks, which end one day earlier.
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `passaFim`), because the Code has no rule of its own. It does not pass in the
  three years of 323 n.º 1, the eighteen months of 319 and 320, the minimum of 90 days of 344 n.º 2,
  nor the five years of 350 n.º 3.
* An act dated after `hoje` does not exist yet: it is left out before the period is checked.
* "Valor" of a share is the nominal value or, for shares without one, the issue value: CSC 341 and 345 say so, and for
  every other reference to "valor nominal" DL 49/2010 art. 5 does. So 346 and 347 n.º 7 b) have no gap here.
* 286 n.º 2: the second notice goes out after one month and up to two months from the first. The end
  of that second month does not pass, as in 285 n.º 4: "durante o segundo desses meses" says in
  which month the notice is repeated. In the other reading it is a period for an act, and its end
  passes from a Sunday or holiday.
* 288 n.º 4: a company with a site discharges the duty by publishing on it; one without a site, by e-mail on request.
* 288 n.º 1 b): the three years are counted forward from the meeting. Counting them back from today
  differs only around 29 February.
* 288 n.º 2 and 4: "os elementos referidos nas alíneas" are only those of the period of n.º 1.
* 289 n.º 3: the eight days run from the request (the text does not say).
* 291: when the request falls in n.º 2 (and its stated aim is not patently false), the grounds of n.º 4 are not available,
  because n.º 4 opens with "Fora do caso mencionado no n.º 2". If the aim is patently false, the request is outside n.º 2
  and is treated like any other: it may be refused only on a ground of n.º 4.
* 297: a financial year of twelve months splits into six and six; the half of any other is counted
  in days. The other reading always counts days: in a calendar year the second half would start on
  3 July (2 July in a leap year), not on 1 July. The 30 days of the interim balance sheet are
  measured to the resolution, which it must precede.
* 323 n.º 1: the three years run from the day the excess began (an input). n.º 3: quantities are numbers of shares; all
  shares represent the same fraction of the capital (CSC 276 n.º 4).
* 341 n.º 3: the dividends are per share, for a year in which the priority dividend is fully paid.
* 341 n.º 6 and 367 n.º 2: the shares that do not count leave both the present capital and the capital of reference.
* 344 n.º 2: the period for requests is taken to start with the publication, because its minimum is
  counted from there. The other reading lets the resolution set a later or earlier start.
* 347 n.º 6: a contractual period above one year is not valid; the text does not say what replaces it (`none`). The
  one-year and six-month periods both run from the fact.
* 350 n.º 3: the five years run from the resolution of the shareholders (the text does not say).
* 355 n.º 9: the unanimity exception is attached to the increase of charges only, as the sentence is built.
* 366 n.º 5: "e ou" is kept as two readings. Where the simple majority is not enough and there is no
  capital increase, the bonds need that majority and what the articles ask, because n.º 5 refers to
  n.os 2 and 4 only. The other reading falls back on n.º 1, and so on the majority for a capital
  increase. 366 n.º 3 is not extended to other securities by n.º 5, so a capital increase
  that the bonds may lead to still needs its own resolution.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* CSC 366 n.º 5, "se não conduzir, imediata ou mediatamente, ao aumento do capital social e ou se o
  contrato de sociedade não estabelecer quórum mais exigente": an ambiguity of drafting, "e ou"
  (`leituras366_diferem`). Read as "e", the simple majority needs both conditions and no increase
  passes without the qualified majority, in line with n.º 1. Only read as "ou" does an increase pass
  with a simple majority (`leituraOu366_aumento_sem_maioria_qualificada`).
* CSC 355 n.º 7, "por metade dos votos correspondentes a todos os obrigacionistas": `empate355`. It depends on reading
  "por metade" as "at least half" and the sentence as replacing the ordinary majority; if the ordinary majority is also
  required, or "metade" means more than half, there is no tie problem. `primeira_implica_segunda` shows that the two
  dates are otherwise consistent (the first being the harder up to a turnout of three quarters). That at full turnout the
  first date can be easier than the second is not claimed as a defect: the second date has no quorum, so a higher
  proportion is asked.

## Left out
The valuations of CSC 105 and Código Civil 1021; the order of priority between categories (CSC 458 n.º 4); the list of
powers of the representative (359 n.º 1); the tax ceilings on depreciation and provisions (362 n.º 1: the excess is an input).
-/

namespace Law.Acts.DL_262_1986.P006

open Law Law.Prazos Law.Societario.CSC

/-! ## Helpers -/

/-- `x` is on or after `d` and no later than `n` days after it. -/
def dentroDeDias (d : Date) (n : Nat) (x : Date) : Bool := decide (d ≤ x) && decide (x ≤ d.addDays n)

/-- `x` is on or after `d` and no later than `n` months after it. -/
def dentroDeMeses (d : Date) (n : Nat) (x : Date) : Bool := decide (d ≤ x) && decide (x ≤ addMonths d n)

/-- The holding is at least `p` per cent of the capital. -/
def atinge (p : Int) (accoes capital : Cents) : Bool := decide (p * capital ≤ 100 * accoes)

/-! ## CSC 286 — previous holders of a share lost for default -/

/-- A previous holder of the lost share. -/
structure Antecessor where
  id : Nat
  prescrita : Bool
  /-- Comes forward and pays the debt and interest within the period of the notice. -/
  apresentaSeEPaga : Bool
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 286 n.º 1 (vigor 1900-01-01). Each previous holder, jointly with the others and with the
shareholder in default, owes the whole debt and interest as they stand on the day the share is lost (unless barred). -/
def divida286 (a : Antecessor) (capitalEmDivida jurosAteAPerda : Cents) : Cents :=
  if a.prescrita then 0 else capitalEmDivida + jurosAteAPerda

/-- Source: DL 262/1986 [anexo] art. 286 n.º 2 (vigor 1900-01-01). Valid notice to a previous holder: after the loss is
announced, by registered letter, with at least three months to acquire the share, repeated during the second month. -/
def notificacaoValida286 (anuncioDaPerda notificacao fimDoPrazo repeticao : Date) (cartaRegistada : Bool) : Bool :=
  cartaRegistada && decide (anuncioDaPerda ≤ notificacao) && decide (addMonths notificacao 3 ≤ fimDoPrazo) &&
  decide (addMonths notificacao 1 < repeticao) && decide (repeticao ≤ addMonths notificacao 2)

/-- Source: DL 262/1986 [anexo] art. 286 n.ºs 2, 3, 4 (vigor 1900-01-01). Who acquires the share, from the list of previous
holders ordered from the nearest to the last holder: the nearest one, not barred, who pays. `none`: the company must sell
the share with the greatest urgency (broker on the exchange, or public auction). -/
def adquirente286 (antecessoresPorProximidade : List Antecessor) : Option Antecessor :=
  antecessoresPorProximidade.find? fun a => !a.prescrita && a.apresentaSeEPaga

/-- Source: DL 262/1986 [anexo] art. 286 n.º 5 (vigor 1900-01-01). After the sale: the shortfall the company must claim from the
last holder and each previous one, and the surplus that belongs to the last holder. -/
structure Acerto286 where
  diferencaAExigir : Cents
  excessoDoUltimoTitular : Cents

/-- Source: DL 262/1986 [anexo] art. 286 n.º 5 (vigor 1900-01-01). Settlement of the price against debt, interest and expenses. -/
def acerto286 (preco divida juros despesas : Cents) : Acerto286 :=
  let total := divida + juros + despesas
  ⟨max 0 (total - preco), max 0 (preco - total)⟩

/-- Source: DL 262/1986 [anexo] art. 286 n.º 6 (vigor 1900-01-01). A measure taken by the company complies only if it covers at
the same time every share of that shareholder that is in default (`emMora`, `abrangidas`: share numbers). -/
def simultanea286 (emMora abrangidas : List Nat) : Bool := emMora.all (abrangidas.contains ·)

/-! ## CSC 288 — minimum right to information -/

/-- Source: DL 262/1986 [anexo] art. 288 n.º 1 (vigor 2006-06-30). The items that may be consulted. `recuo` is 1 for the last
financial year (or year), 2 for the one before, etc. -/
inductive Elemento288
  /-- a) Management reports, accounts, opinions of the supervisory body, public reports of the auditor. -/
  | relatoriosEContas (recuo : Nat)
  /-- b) Notices, minutes and attendance lists of meetings of shareholders and bondholders. -/
  | actasEConvocatorias (reuniao : Date)
  /-- c) Global remuneration of the members of the corporate bodies. -/
  | remuneracoesDosOrgaos (recuo : Nat)
  /-- d) Global remuneration of the best paid employees. -/
  | remuneracoesDosMaisBemPagos (recuo : Nat)
  /-- e) Share register document. -/
  | registoDeAccoes

/-- Source: DL 262/1986 [anexo] art. 288 n.º 1 d) (vigor 2006-06-30). How many of the best paid employees are covered: ten if
the staff exceeds 200, otherwise five. -/
def maisBemPagos288 (efectivos : Nat) : Nat := if 200 < efectivos then 10 else 5

/-- Source: DL 262/1986 [anexo] art. 288 n.º 1 a) a e) (vigor 2006-06-30). The item is in the period covered: the last three
financial years or years; meetings held in the last three years before `hoje`; the share register always. -/
def noPeriodo288 (e : Elemento288) (hoje : Date) : Bool :=
  match e with
  | .relatoriosEContas k | .remuneracoesDosOrgaos k | .remuneracoesDosMaisBemPagos k => decide (1 ≤ k ∧ k ≤ 3)
  | .actasEConvocatorias r => decide (r ≤ hoje) && decide (hoje ≤ addMonths r 36)
  | .registoDeAccoes => true

/-- Source: DL 262/1986 [anexo] art. 288 n.º 1 (vigor 2006-06-30). Right to consult at the seat: at least 1 % of the capital and
an alleged justified reason. -/
def podeConsultar288 (accoes capital : Cents) (motivoJustificado : Bool) (e : Elemento288) (hoje : Date) : Bool :=
  atinge 1 accoes capital && motivoJustificado && noPeriodo288 e hoje

/-- Source: DL 262/1986 [anexo] art. 288 n.º 2 (vigor 2006-06-30). The auditor must certify the figures of c) and d) if the
shareholder asks. -/
def certificacaoDevida288 (e : Elemento288) (requerida : Bool) (hoje : Date) : Bool :=
  noPeriodo288 e hoje && match e with
  | .remuneracoesDosOrgaos _ | .remuneracoesDosMaisBemPagos _ => requerida
  | _ => false

/-- Source: DL 262/1986 [anexo] art. 288 n.º 3 (vigor 2006-06-30). Who may carry out the consultation: the shareholder or a
person who can represent him at the general meeting; an auditor or other expert may only assist. -/
inductive Consulente288 | accionista | representanteAdmissivel | peritoSemRepresentacao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 288 n.º 3 (vigor 2006-06-30). Admission of the person who comes to consult. -/
def admitido288 (c : Consulente288) (acompanhaQuemPodeConsultar : Bool) : Bool :=
  match c with
  | .accionista | .representanteAdmissivel => true
  | .peritoSemRepresentacao => acompanhaQuemPodeConsultar

/-- What the company must do with the items of a) to d) besides keeping them at the seat. -/
inductive Envio288 | nada | correioElectronico | divulgarNoSitio
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 288 n.º 4 (vigor 2006-06-30). Duty for an item, unless the articles forbid it: publication
on the site if there is one, otherwise e-mail to a shareholder who meets n.º 1 and asks. Never for the share register. -/
def envio288 (proibidoPelosEstatutos temSitio : Bool) (e : Elemento288) (cumpreN1 requereu : Bool)
    (hoje : Date) : Envio288 :=
  match e with
  | .registoDeAccoes => .nada
  | _ =>
    if proibidoPelosEstatutos || !noPeriodo288 e hoje then .nada
    else if temSitio then .divulgarNoSitio
    else if cumpreN1 && requereu then .correioElectronico
    else .nada

/-- The accounts of ten financial years ago need not be on the site; those of last year do. -/
example : [10, 1].map (fun k => envio288 false true (.relatoriosEContas k) false false
    ⟨2026, 10, 1⟩) = [.nada, .divulgarNoSitio] := by decide

/-! ## CSC 289 — information before the general meeting -/

/-- Source: DL 262/1986 [anexo] art. 289 n.ºs 1, 2 (vigor 2006-06-30). Documents to be made available. -/
inductive Documento289
  /-- n.º 1 a): names of the members of the bodies and of the board of the meeting. -/
  | membrosDosOrgaos
  /-- n.º 1 b): other companies where they hold office, except companies of professionals. -/
  | outrosCargos
  /-- n.º 1 c): proposals of the management body with their reports or justification. -/
  | propostas
  /-- n.º 1 d): names, qualifications, last five years of activity and shares of the persons to be proposed. -/
  | candidatos
  /-- n.º 1 e): annual report, accounts, certification, opinion and report of the supervisory body. -/
  | contasAnuais
  /-- n.º 2: requests to add items to the agenda (CSC 378). -/
  | requerimentosDeInclusao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 289 n.ºs 1, 2 (vigor 2006-06-30). Documents due for a given meeting: d) only if an election
of members of the bodies is on the agenda, e) only for the annual meeting (CSC 376 n.º 1), n.º 2 if there are requests. -/
def devido289 (eleicaoNaOrdemDoDia anual haRequerimentos : Bool) : Documento289 → Bool
  | .membrosDosOrgaos | .outrosCargos | .propostas => true
  | .candidatos => eleicaoNaOrdemDoDia
  | .contasAnuais => anual
  | .requerimentosDeInclusao => haRequerimentos

/-- Source: DL 262/1986 [anexo] art. 289 n.º 1 (vigor 2006-06-30). `x` is one of the 15 days before the meeting, when the
documents must be open to consultation at the seat by any shareholder. -/
def diaDeConsulta289 (assembleia x : Date) : Bool :=
  decide (assembleia.toDays ≤ x.toDays + 15) && decide (x.toDays < assembleia.toDays)

/-- Means of sending. -/
inductive Via289 | carta | correioElectronico
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 289 n.º 3 (vigor 2006-06-30). Whether a shareholder who asks must be sent the documents by
the given means: by letter with at least 1 % of the capital; by e-mail with any holding, if they are not on the site. -/
def envioDevido289 (accoes capital : Cents) (requereu divulgadosNoSitio : Bool) : Via289 → Bool
  | .carta => requereu && atinge 1 accoes capital
  | .correioElectronico => requereu && decide (0 < accoes) && !divulgadosNoSitio

/-- Source: DL 262/1986 [anexo] art. 289 n.º 3 (vigor 2006-06-30). Last day to send: eight days from the request. -/
def ultimoDiaEnvio289 (requerimento : Date) : Date := passaFim (requerimento.addDays 8)

/-- Asked on 3 October 2026: Sunday, the 11th, passes to Monday. -/
example : ultimoDiaEnvio289 ⟨2026, 10, 3⟩ = ⟨2026, 10, 12⟩ := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 289 n.º 4 (vigor 2006-06-30). Whether the document must be on the site on day `x`: if there
is a site and the articles do not forbid it, from the 15th day before the meeting, for one year in the cases of c), d), e)
and n.º 2, permanently for a) and b). `inicio` is that 15th day; `devido`: the documents due for the
meeting (`devido289`). -/
def noSitio289 (temSitio proibidoPelosEstatutos : Bool) (devido : Documento289 → Bool)
    (d : Documento289) (inicio x : Date) : Bool :=
  temSitio && !proibidoPelosEstatutos && devido d && decide (inicio ≤ x) &&
  match d with
  | .membrosDosOrgaos | .outrosCargos => true
  | _ => decide (x ≤ addMonths inicio 12)

/-! ## CSC 291 — collective right to information -/

/-- What the information is about. -/
inductive Facto291 | praticado | esperado
  deriving DecidableEq

/-- A request for information to the board. -/
structure Pedido291 where
  accoes : Cents
  capital : Cents
  escrito : Bool
  facto : Facto291
  /-- The request says that the information is to establish the liability of members of the board, of the conselho fiscal
  or of the conselho geral e de supervisão. -/
  mencionaResponsabilidade : Bool
  /-- By its content or other circumstances it is patent that this is not the aim. -/
  patenteOutroFim : Bool
  /-- The expected act may give rise to that liability. -/
  podeResultarResponsabilidade : Bool
  /-- n.º 4 a): fear of use for purposes foreign to the company and to its detriment or that of a shareholder. -/
  receioUsoEstranho : Bool
  /-- n.º 4 b): disclosure may cause relevant harm to the company or the shareholders. -/
  prejuizoRelevante : Bool
  /-- n.º 4 c): breach of a secret imposed by law. -/
  segredoLegal : Bool

/-- Source: DL 262/1986 [anexo] art. 291 n.ºs 1, 3 (vigor 2006-06-30). Admissible request: in writing, shares reaching 10 % of
the capital, on acts already done, or on expected acts if the liability of n.º 2 may result from them. -/
def admissivel291 (p : Pedido291) : Bool :=
  atinge 10 p.accoes p.capital && p.escrito && (decide (p.facto = .praticado) || p.podeResultarResponsabilidade)

/-- Source: DL 262/1986 [anexo] art. 291 n.ºs 2, 4 (vigor 2006-06-30). Whether the board may lawfully refuse an admissible
request: never if it states the aim of n.º 2 and that aim is not patently false; otherwise only on a ground of n.º 4. -/
def recusaLicita291 (p : Pedido291) : Bool :=
  if p.mencionaResponsabilidade && !p.patenteOutroFim then false
  else p.receioUsoEstranho || p.prejuizoRelevante || p.segredoLegal

/-- Source: DL 262/1986 [anexo] art. 291 n.º 5 (vigor 2006-06-30). On day `hoje` the information counts as refused if it was not
given in the 15 days after the request was received. -/
def consideraSeRecusada291 (recepcao : Date) (prestacao : Option Date) (hoje : Date) : Bool :=
  let fim := passaFim (recepcao.addDays 15)
  decide (fim < hoje) && !(prestacao.any fun d => decide (d ≤ fim))

/-- Source: DL 262/1986 [anexo] art. 291 n.º 6 (vigor 2006-06-30). The shareholder who uses the information is liable if he
causes unjust damage to the company or to other shareholders. -/
def responde291 (utilizou danoInjusto : Bool) : Bool := utilizou && danoInjusto

/-- Source: DL 262/1986 [anexo] art. 291 n.º 7 (vigor 2006-06-30). Information given, voluntarily or by court order, is open to
every other shareholder at the seat, whatever the holding. -/
def disponivelAosOutros291 (prestada : Bool) (_accoesDoOutro : Cents) : Bool := prestada

/-- If the request states the aim of n.º 2 and nothing shows that aim to be false, not even a legal secret is a ground for
refusal, while the same request without the statement could be refused. -/
theorem mencao_afasta_segredo (p : Pedido291) (h1 : p.patenteOutroFim = false) (h2 : p.segredoLegal = true) :
    recusaLicita291 { p with mencionaResponsabilidade := true } = false ∧
    recusaLicita291 { p with mencionaResponsabilidade := false } = true := by
  simp [recusaLicita291, h1, h2]

/-! ## CSC 297 — advances on profits during the year -/

/-- One advance to shareholders. -/
structure Adiantamento297 where
  autorizadoPeloContrato : Bool
  /-- Day of the amendment that introduced the authorization; `none` if it is in the original articles. -/
  alteracaoQueAutorizou : Option Date
  inicioExercicio : Date
  fimExercicio : Date
  /-- Resolution of the management body. -/
  resolucao : Date
  /-- Consent of the conselho fiscal, comissão de auditoria or conselho geral e de supervisão. -/
  consentimentoFiscalizacao : Bool
  balancoIntercalar : Date
  balancoCertificado : Bool
  /-- Amount the interim balance sheet shows as distributable under CSC 32 and 33, with the results of the elapsed part. -/
  distribuivel : Cents
  pagamento : Date
  montante : Cents
  /-- Advances already made in the same year. -/
  anterioresNoExercicio : Nat

/-- First day of the second half of a financial year: after six months, if it has twelve; otherwise
after half of its days. Source: DL 262/1986 [anexo] art. 297 n.º 1 c) (vigor 2006-06-30). -/
def inicioSegundaMetade297 (inicio fim : Date) : Date :=
  if addMonths inicio 12 = fim.addDays 1 then addMonths inicio 6
  else inicio.addDays ((fim.toDays + 1 - inicio.toDays + 1) / 2)

/-- A calendar year, and a first financial year of eighteen months. -/
example : inicioSegundaMetade297 ⟨2026, 1, 1⟩ ⟨2026, 12, 31⟩ = ⟨2026, 7, 1⟩ ∧
    inicioSegundaMetade297 ⟨2026, 1, 1⟩ ⟨2027, 6, 30⟩ = ⟨2026, 10, 1⟩ := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 297 n.ºs 1, 2 (vigor 2006-06-30). The advance is lawful: authorized by the articles (if by
an amendment, made before the year began), resolved with consent, after a certified interim balance sheet at most 30 days
old, the only one of the year, in its second half, and at most half of the distributable amount. -/
def adiantamentoLicito297 (a : Adiantamento297) : Bool :=
  a.autorizadoPeloContrato && (a.alteracaoQueAutorizou.all fun d => decide (d < a.inicioExercicio)) &&
  a.consentimentoFiscalizacao && a.balancoCertificado &&
  dentroDeDias a.balancoIntercalar 30 a.resolucao && decide (a.resolucao ≤ a.pagamento) &&
  decide (a.anterioresNoExercicio = 0) &&
  decide (inicioSegundaMetade297 a.inicioExercicio a.fimExercicio ≤ a.pagamento) &&
  decide (a.pagamento ≤ a.fimExercicio) &&
  decide (0 ≤ a.montante) && decide (2 * a.montante ≤ a.distribuivel)

/-- With `CP`, `C`, `R` from the interim balance sheet (CSC 32), a lawful advance leaves at least its own amount still
distributable: the same sum could be paid again without breaching CSC 32. -/
theorem adiantamento_deixa_margem (a : Adiantamento297) (CP C R : Int) (hd : a.distribuivel ≤ CP - C - R)
    (h : adiantamentoLicito297 a = true) : art32Allowed (CP - a.montante) C R a.montante := by
  simp only [adiantamentoLicito297, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold art32Allowed; unfold Cents at *; omega

/-! ## CSC 304 — provisional and definitive certificates -/

/-- A paper held by the shareholder. -/
inductive Titulo304 | definitivo | provisorioNominativo | comprovativoDeSubscricao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 304 n.ºs 1, 2, 8 (vigor 2006-06-30). Whether the paper serves as the share certificate: a
registered provisional one does, for all purposes, if it has the required indications and until the definitive ones are
issued; proof of subscription does not by itself. -/
def valeComoTitulo304 (t : Titulo304) (definitivosEmitidos indicacoesExigidas : Bool) : Bool :=
  match t with
  | .definitivo => indicacoesExigidas
  | .provisorioNominativo => !definitivosEmitidos && indicacoesExigidas
  | .comprovativoDeSubscricao => false

/-- Source: DL 262/1986 [anexo] art. 304 n.º 3 (vigor 2006-06-30). Last day to deliver the definitive certificates: six months
from the definitive registration of the articles or of the capital increase. -/
def ultimoDiaEntrega304 (registoDefinitivo : Date) : Date :=
  passaFim (addMonths registoDefinitivo 6)

/-- Registered on 4 April 2026: 4 October is a Sunday and the 5th a holiday. -/
example : ultimoDiaEntrega304 ⟨2026, 4, 4⟩ = ⟨2026, 10, 6⟩ := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 304 n.º 7 (vigor 2006-06-30). Dissolution does not end negotiability; the closing of the
liquidation does. -/
def negociavel304 (_dissolvida : Bool) (encerramentoDaLiquidacao : Option Date) (hoje : Date) : Bool :=
  encerramentoDaLiquidacao.all fun d => decide (hoje ≤ d)

/-! ## CSC 319, 320 — resolutions to acquire and to dispose of own shares -/

/-- The cases of CSC 317 n.º 3 in which the 10 % limit may be exceeded. -/
inductive Caso317
  | cumprimentoDaLei          -- a)
  | reducaoDeCapital          -- b)
  | patrimonioUniversal       -- c)
  | gratuita                  -- d)
  | processoExecutivo         -- e)
  | faltaDeLiberacao          -- f)
  deriving DecidableEq

/-- What the resolution of the general meeting says about an acquisition. -/
structure DeliberacaoAquisicao where
  data : Date
  numeroMaximo : Option Nat
  /-- The meeting wants a minimum, and the minimum it stated. -/
  haMinimo : Bool
  numeroMinimo : Option Nat
  fimDoPrazo : Option Date
  mercadoRegulamentado : Bool
  /-- It is lawful to acquire from given shareholders. -/
  licitaADeterminados : Bool
  indicaPessoas : Bool
  onerosa : Bool
  contrapartidaMinima : Option Cents
  contrapartidaMaxima : Option Cents

/-- Source: DL 262/1986 [anexo] art. 319 n.º 1 (vigor 2006-06-30). The resolution has every mandatory item: maximum number and the
minimum if there is one; a period of at most 18 months from its date; the persons, when not bought on a regulated market
and buying from given shareholders is lawful; minimum and maximum price if for consideration. -/
def deliberacaoCompleta319 (d : DeliberacaoAquisicao) : Bool :=
  d.numeroMaximo.isSome && (!d.haMinimo || d.numeroMinimo.isSome) &&
  (d.fimDoPrazo.any fun f => decide (f ≤ addMonths d.data 18)) &&
  (d.mercadoRegulamentado || !d.licitaADeterminados || d.indicaPessoas) &&
  (!d.onerosa || (d.contrapartidaMinima.isSome && d.contrapartidaMaxima.isSome))

/-- The company at the moment of the acquisition. Own shares and capital in cents of capital represented. -/
structure Momento319 where
  capital : Cents
  propriasDepois : Cents
  caso : Option Caso317
  distribuivel : Cents
  valorAPagar : Cents
  inteiramenteLiberadas : Bool

/-- Source: DL 262/1986 [anexo] art. 319 n.º 2 (vigor 2006-06-30). Requirements at the moment of acquisition without which the
managers may not carry out, or go on carrying out, the resolution: the 10 % limit or a case of CSC 317 n.º 3; price out of
distributable assets worth at least twice as much (317 n.º 4); fully paid shares, except in cases b), c), e), f) (318
n.º 1). -/
def podeExecutar319 (m : Momento319) : Bool :=
  (decide (10 * m.propriasDepois ≤ m.capital) || m.caso.isSome) &&
  (decide (m.valorAPagar = 0) || decide (2 * m.valorAPagar ≤ m.distribuivel)) &&
  (m.inteiramenteLiberadas ||
    match m.caso with
    | some .reducaoDeCapital | some .patrimonioUniversal | some .processoExecutivo | some .faltaDeLiberacao => true
    | _ => false)

/-- Source: DL 262/1986 [anexo] art. 319 n.º 3 (vigor 2006-06-30). The management body may decide the acquisition only to avoid
serious and imminent harm, presumed in cases a) and e) of CSC 317 n.º 3 (`ilidida`: the presumption is rebutted). -/
def podeDecidirAdministracao319 (provadoPrejuizoGraveEIminente : Bool) (caso : Option Caso317) (ilidida : Bool) : Bool :=
  provadoPrejuizoGraveEIminente ||
  ((decide (caso = some .cumprimentoDaLei) || decide (caso = some .processoExecutivo)) && !ilidida)

/-- Who took the decision. -/
inductive Decisor | assembleiaGeral | administracao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 319 n.º 4 (vigor 2006-06-30). The managers must explain the reasons and conditions at the
first following general meeting when the acquisition was decided by the management body. -/
def deveExpor319 (d : Decisor) (aquisicaoEfectuada : Bool) : Bool := decide (d = .administracao) && aquisicaoEfectuada

/-- What the resolution of the general meeting says about a disposal. -/
structure DeliberacaoAlienacao where
  data : Date
  numeroMinimo : Option Nat
  haMaximo : Bool
  numeroMaximo : Option Nat
  fimDoPrazo : Option Date
  indicaModalidade : Bool
  onerosa : Bool
  /-- States a minimum price or other consideration. -/
  indicaPrecoMinimo : Bool

/-- Source: DL 262/1986 [anexo] art. 320 n.º 1 (vigor 2006-06-30). Mandatory items of the disposal resolution: minimum number and
the maximum if there is one; a period of at most 18 months; the form; the minimum price if for consideration. -/
def deliberacaoCompleta320 (d : DeliberacaoAlienacao) : Bool :=
  d.numeroMinimo.isSome && (!d.haMaximo || d.numeroMaximo.isSome) &&
  (d.fimDoPrazo.any fun f => decide (f ≤ addMonths d.data 18)) &&
  d.indicaModalidade && (!d.onerosa || d.indicaPrecoMinimo)

/-- Source: DL 262/1986 [anexo] art. 320 n.ºs 1, 2 (vigor 2006-06-30). Who may decide a disposal: the general meeting; the
management body only if the law imposes the disposal. -/
def podeDecidir320 (d : Decisor) (impostaPorLei : Bool) : Bool :=
  match d with
  | .assembleiaGeral => true
  | .administracao => impostaPorLei

/-- Source: DL 262/1986 [anexo] art. 320 n.º 3 (vigor 2006-06-30). Duty to explain reasons and all conditions at the first
following general meeting, in the case of n.º 2. -/
def deveExpor320 (d : Decisor) : Bool := decide (d = .administracao)

/-- The power of the board to avoid harm (319 n.º 3) does not lift the other limits: above 10 %, outside CSC 317 n.º 3, it
may decide but may not execute. -/
theorem urgencia_nao_levanta_limite (m : Momento319) (h1 : m.caso = none) (h2 : m.capital < 10 * m.propriasDepois) :
    podeDecidirAdministracao319 true m.caso false = true ∧ podeExecutar319 m = false := by
  have : ¬ 10 * m.propriasDepois ≤ m.capital := by unfold Cents at *; omega
  simp [podeDecidirAdministracao319, podeExecutar319, h1, this]

/-! ## CSC 325, 323 — pledge of own shares; time limits for holding them -/

/-- Source: DL 262/1986 [anexo] art. 325 n.º 1 (vigor 2006-06-30). Shares that count for the 10 % limit: those held plus those
received in pledge or security, except the ones that secure liability for holding office in the company. -/
def contadas325 (detidas emPenhorOuCaucao caucaoDeCargosSociais : Nat) : Nat :=
  detidas + (emPenhorOuCaucao - caucaoDeCargosSociais)

/-- Source: DL 262/1986 [anexo] art. 325 n.º 1 (vigor 2006-06-30). The limit of CSC 317 n.º 2 tested on the shares that count. -/
def limiteCumprido325 (detidas emPenhorOuCaucao caucaoDeCargosSociais total : Nat) : Bool :=
  decide (10 * contadas325 detidas emPenhorOuCaucao caucaoDeCargosSociais ≤ total)

/-- Source: DL 262/1986 [anexo] art. 325 n.º 2 (vigor 2006-06-30). Managers who accepted the pledge answer (as in CSC 323 n.º 4)
if the company comes to acquire the shares, whether or not the limit is exceeded. -/
def administradoresRespondem325 (aceitaramPenhor _limiteExcedido vieramASerAdquiridas : Bool) : Bool :=
  aceitaramPenhor && vieramASerAdquiridas

/-- Source: DL 262/1986 [anexo] art. 323 n.º 1 (vigor 2006-06-30). Number of own shares above the limit of CSC 317 n.º 2, out of
`total` shares issued. -/
def excesso323 (detidas total : Nat) : Nat := detidas - total / 10

/-- Source: DL 262/1986 [anexo] art. 323 n.º 1 (vigor 2006-06-30). Breach: an excess, even lawfully acquired, kept for more than
three years. -/
def violaTresAnos323 (detidas total : Nat) (inicioDoExcesso hoje : Date) : Bool :=
  decide (0 < excesso323 detidas total) && decide (addMonths inicioDoExcesso 36 < hoje)

/-- A lot of own shares still held. -/
structure Lote where
  numero : Nat
  aquisicao : Date
  licita : Bool
  /-- The law makes the acquisition void (e.g. CSC 318 n.º 2). -/
  nula : Bool

/-- Source: DL 262/1986 [anexo] art. 323 n.º 2 (vigor 2006-06-30). Last day to dispose of an unlawfully acquired lot: one year from
the acquisition. `none`: the rule does not apply (lawful, or void acquisition). -/
def prazoAlienar323 (l : Lote) : Option Date :=
  if l.licita || l.nula then none else some (passaFim (addMonths l.aquisicao 12))

/-- Source: DL 262/1986 [anexo] art. 323 n.º 3 (vigor 2006-06-30). The unlawful lot must be annulled on day `hoje`. -/
def anulaIlicito323 (l : Lote) (hoje : Date) : Bool := (prazoAlienar323 l).any fun f => decide (f < hoje)

/-- Source: DL 262/1986 [anexo] art. 323 n.º 3 (vigor 2006-06-30). Annulment of `excesso` lawfully acquired shares, from lots listed
from the most recent to the oldest: how many are annulled in each lot. -/
def anulaLicitas323 : Nat → List Nat → List Nat
  | _, [] => []
  | excesso, n :: lotes => min excesso n :: anulaLicitas323 (excesso - n) lotes

/-- Source: DL 262/1986 [anexo] art. 323 n.º 4 (vigor 2006-06-30). Facts for whose damage to the company, its creditors or third
parties the managers answer. -/
inductive Causa323 | aquisicaoIlicita | anulacao | faltaDeAnulacao | outra
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 323 n.º 4 (vigor 2006-06-30). Liability of the managers, on the general terms (fault, causal
link: `pressupostosGerais`). -/
def administradoresRespondem323 (c : Causa323) (pressupostosGerais : Bool) : Bool :=
  decide (c ≠ .outra) && pressupostosGerais

/-- The annulment removes exactly the excess, if the lots hold that many shares. -/
theorem anulacao_total (e : Nat) (ls : List Nat) : (anulaLicitas323 e ls).sum = min e ls.sum := by
  induction ls generalizing e with
  | nil => simp [anulaLicitas323]
  | cons n t ih => simp only [anulaLicitas323, List.sum_cons, ih]; omega

/-- After annulling the excess, the remaining own shares can still be above 10 % of the remaining shares, because the
annulled shares leave the total as well: 200 of 1000, annulling 100, leaves 100 of 900. -/
theorem anulacao_pode_nao_bastar : excesso323 200 1000 = 100 ∧ 0 < excesso323 (200 - 100) (1000 - 100) := by decide

/-! ## CSC 329 — consent to the transfer of registered shares -/

/-- Source: DL 262/1986 [anexo] art. 329 n.º 1 (vigor 1900-01-01). Body that gives or refuses consent: the general meeting, unless
the articles give the power to another body. -/
def competente329 {Orgao : Type} (assembleiaGeral : Orgao) (contrato : Option Orgao) : Orgao :=
  contrato.getD assembleiaGeral

/-- Source: DL 262/1986 [anexo] art. 329 n.º 2 (vigor 1900-01-01). Lawful refusal: the resolution states the ground; it is one of
those in the articles or, if they specify none, any relevant interest of the company. -/
def recusaLicita329 (indicaMotivo contratoEspecificaMotivos motivoPrevistoNoContrato interesseRelevante : Bool) : Bool :=
  indicaMotivo && (if contratoEspecificaMotivos then motivoPrevistoNoContrato else interesseRelevante)

/-- Clause of the articles that requires consent. -/
structure Clausula329 where
  /-- Days the company has to answer. -/
  prazo : Option Nat
  livreSeSilencio : Bool
  obrigaAFazerAdquirir : Bool

/-- Source: DL 262/1986 [anexo] art. 329 n.º 3 a), b), c) (vigor 1900-01-01). The clause is not void: period of at most 60 days,
free transfer on silence, duty to have the shares acquired after a lawful refusal. -/
def clausulaValida329 (c : Clausula329) : Bool :=
  (c.prazo.any fun n => decide (n ≤ 60)) && c.livreSeSilencio && c.obrigaAFazerAdquirir

/-- Outcome of a request for consent. -/
inductive Resultado329 | livre | aguarda | consentida | adquiridaPorOutrem
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 329 n.º 3 (vigor 1900-01-01). Outcome on day `hoje` of a request received on `pedido`. A void
clause leaves the transfer free. `resposta`: day of the answer and whether consent was given (a refusal is taken as
lawful; then the company must have the shares acquired by someone else). -/
def resultado329 (c : Clausula329) (pedido : Date) (resposta : Option (Date × Bool)) (hoje : Date) : Resultado329 :=
  if clausulaValida329 c then
    let fim := passaFim (pedido.addDays (c.prazo.getD 0))
    match resposta.filter (fun x => decide (x.1 ≤ hoje)) with
    | some (d, consente) =>
      if d ≤ fim then (if consente then .consentida else .adquiridaPorOutrem) else .livre
    | none => if fim < hoje then .livre else .aguarda
  else .livre

/-- Asked on 12 August 2026: the 60 days end on Sunday, 11 October, and the refusal of Monday is in
time. -/
example : resultado329 ⟨some 60, true, true⟩ ⟨2026, 8, 12⟩ (some (⟨2026, 10, 12⟩, false))
    ⟨2026, 10, 13⟩ = .adquiridaPorOutrem := by decide +kernel

/-- Asked on 1 September 2026: on 1 October, answers dated 20 October and 10 November do not
count. -/
example : [(⟨2026, 10, 20⟩, true), (⟨2026, 11, 10⟩, false)].map (fun r =>
    resultado329 ⟨some 60, true, true⟩ ⟨2026, 9, 1⟩ (some r) ⟨2026, 10, 1⟩) =
    [.aguarda, .aguarda] := by decide +kernel

/-- Source: DL 262/1986 [anexo] art. 329 n.º 3 c) (vigor 1900-01-01). Price at which the other person acquires: that of the proposed
deal; the real value (CSC 105 n.º 2) if the transfer is gratuitous or the company proves a simulated price. -/
def preco329 (gratuita simulacaoProvada : Bool) (precoDoNegocio valorReal : Cents) : Cents :=
  if gratuita || simulacaoProvada then valorReal else precoDoNegocio

/-! ## CSC 341 — preferred shares without vote -/

/-- Source: DL 262/1986 [anexo] art. 341 n.º 1 (vigor 2015-03-02). Issue allowed: authorized by the articles and shares without
vote up to half of the capital. -/
def emissaoLicita341 (autorizadaPeloContrato : Bool) (semVoto capital : Cents) : Bool :=
  autorizadaPeloContrato && decide (2 * semVoto ≤ capital)

/-- Source: DL 262/1986 [anexo] art. 341 n.º 2 (vigor 2015-03-02). Base of the priority dividend: nominal value or, without one, the
issue value less any issue premium. -/
def base341 (valorNominal : Option Cents) (valorEmissao premio : Cents) : Cents :=
  valorNominal.getD (valorEmissao - premio)

/-- Source: DL 262/1986 [anexo] art. 341 n.º 2 (vigor 2015-03-02). The priority dividend `d` per share reaches 1 % of the base. -/
def dividendoSuficiente341 (d base : Cents) : Bool := decide (base ≤ 100 * d)

/-- Source: DL 262/1986 [anexo] art. 341 n.º 2 (vigor 2015-03-02). Priority dividend paid to all shares without vote: only out of
the profits distributable under CSC 32 and 33. -/
def prioritarioPago341 (accoesSemVoto : Nat) (d distribuivel : Cents) : Cents :=
  min (accoesSemVoto * d) (max 0 distribuivel)

/-- Source: DL 262/1986 [anexo] art. 341 n.º 2 (vigor 2015-03-02). In the liquidation, the nominal or issue value of these shares
is reimbursed first: what they receive, and what is left for the others, out of the balance `saldo`.
A negative balance pays nothing. -/
def reembolsoPrioritario341 (valorTotalSemVoto saldo : Cents) : Cents × Cents :=
  let disponivel := max 0 saldo
  (min valorTotalSemVoto disponivel, disponivel - min valorTotalSemVoto disponivel)

/-- How the priority dividend relates to the rest of the dividends. -/
inductive Modo341
  /-- Default of n.º 3: only priority in receiving it. -/
  | prioridade
  /-- n.º 3, if the articles say so: additional to the dividends of every share. -/
  | adicional
  /-- n.º 4: only the priority dividend, no share in the rest. -/
  | apenasPrioritario
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 341 n.ºs 3, 4 (vigor 2015-03-02). The mode that applies. The exclusion from the rest needs a
clause, subscription only by qualified investors and no admission to a regulated market. `none`: clause not allowed. -/
def modoAplicavel341 (clausula : Option Modo341) (soInvestidoresQualificados admitidasEmMercado : Bool) : Option Modo341 :=
  match clausula with
  | none => some .prioridade
  | some .apenasPrioritario =>
    if soInvestidoresQualificados && !admitidasEmMercado then some .apenasPrioritario else none
  | some m => some m

/-- Source: DL 262/1986 [anexo] art. 341 n.ºs 3, 4 (vigor 2015-03-02). Dividend of a share without vote when the priority dividend
`d` was fully paid and each ordinary share receives `x`. -/
def dividendoSemVoto341 (m : Modo341) (d x : Cents) : Cents :=
  match m with
  | .prioridade => max d x
  | .adicional => d + x
  | .apenasPrioritario => d

/-- Source: DL 262/1986 [anexo] art. 341 n.º 5 (vigor 2015-03-02). Rights that are not about assets: those of the ordinary shares,
except the vote. -/
inductive Direito341 | voto | outroNaoPatrimonial
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 341 n.º 5 (vigor 2015-03-02). Whether a share without vote has a right that ordinary shares have. -/
def temDireito341 (d : Direito341) : Bool := decide (d ≠ .voto)

/-- Source: DL 262/1986 [anexo] art. 341 n.º 6 (vigor 2015-03-02). Capital of reference for the representation required by law or
by the articles: shares without vote are left out. -/
def capitalDeReferencia341 (capital semVoto : Cents) : Cents := capital - semVoto

/-- With a lawful issue of shares without vote, the one third of CSC 383 n.º 2 never needs more than one third of the
capital, and can be reached with one sixth; below one sixth it is never reached. -/
theorem quorum_com_accoes_sem_voto (p v C : Int) (h : emissaoLicita341 true v C = true)
    (hq : quorum383 p (capitalDeReferencia341 C v)) : C ≤ 6 * p := by
  simp [emissaoLicita341] at h
  unfold quorum383 capitalDeReferencia341 at hq; unfold Cents at *; omega

theorem quorum_um_sexto (p : Int) : quorum383 p (capitalDeReferencia341 (6 * p) (3 * p)) := by
  unfold quorum383 capitalDeReferencia341; omega

/-! ## CSC 344 — conversion of ordinary shares into shares without vote -/

/-- A resolution to convert. -/
structure Conversao344 where
  deliberadaPelaAssembleiaGeral : Bool
  publicacao : Option Date
  fimDoPeriodo : Date
  /-- Special rights are suppressed or limited, and the special meeting (CSC 24 n.º 6, 389) consented. -/
  afectaDireitosEspeciais : Bool
  consentimentoDaCategoria : Bool
  /-- CSC 341 n.º 1: the articles authorize the shares without vote. -/
  autorizadasPeloContrato : Bool
  semVotoDepois : Cents
  capital : Cents

/-- Source: DL 262/1986 [anexo] art. 344 n.ºs 1, 2 (vigor 2015-03-02). The resolution is regular: general meeting, published, limits
of CSC 24, 341 n.º 1 and 389, and a period for requests of at least 90 days from publication. -/
def conversaoRegular344 (c : Conversao344) : Bool :=
  c.deliberadaPelaAssembleiaGeral && (!c.afectaDireitosEspeciais || c.consentimentoDaCategoria) &&
  emissaoLicita341 c.autorizadasPeloContrato c.semVotoDepois c.capital &&
  (c.publicacao.any fun p => decide (p.addDays 90 ≤ c.fimDoPeriodo))

/-- Source: DL 262/1986 [anexo] art. 344 n.º 2 (vigor 2015-03-02). The shares of one shareholder are converted only if he asks for
it in the period. -/
def convertidas344 (c : Conversao344) (requerimento : Option Date) : Bool :=
  conversaoRegular344 c && requerimento.any fun r =>
    c.publicacao.any fun p => decide (p ≤ r) && decide (r ≤ passaFim c.fimDoPeriodo)

/-! ## CSC 345 — redeemable shares -/

/-- Source: DL 262/1986 [anexo] art. 345 n.º 1 (vigor 2015-03-02). Shares may be made redeemable: the articles authorize it, they
have some patrimonial privilege (with or without vote), and it is set when they are issued. -/
def podemSerRemiveis345 (autorizadoPeloContrato privilegioPatrimonial fixadoNaEmissao : Bool) : Bool :=
  autorizadoPeloContrato && privilegioPatrimonial && fixadoNaEmissao

/-- A redemption. `valor` is the total nominal value (or issue value) of the redeemed shares. -/
structure Remicao345 where
  inteiramenteLiberadas : Bool
  valor : Cents
  /-- Premium, if the articles provide for one. -/
  premio : Option Cents

/-- Source: DL 262/1986 [anexo] art. 345 n.º 4 (vigor 2015-03-02). Amount paid: the value, plus the premium if the articles give one. -/
def contrapartida345 (r : Remicao345) : Cents := r.valor + r.premio.getD 0

/-- Source: DL 262/1986 [anexo] art. 345 n.ºs 3, 5 (vigor 2015-03-02). Lawful redemption: fully paid shares, and the whole payment
with premium out of funds distributable under CSC 32 and 33. -/
def remicaoLicita345 (r : Remicao345) (distribuivel : Cents) : Bool :=
  r.inteiramenteLiberadas && decide (contrapartida345 r ≤ distribuivel)

/-- Capital, net equity and non-distributable reserves. -/
structure Balanco where
  capital : Cents
  capitalProprio : Cents
  reservasIndisponiveis : Cents

/-- Margin for distributions under CSC 32 n.º 1. -/
def margem32 (b : Balanco) : Cents := b.capitalProprio - b.capital - b.reservasIndisponiveis

/-- Source: DL 262/1986 [anexo] art. 345 n.ºs 6, 7 (vigor 2015-03-02). Effect on the balance sheet: the payment leaves, the capital is
not reduced, and a special reserve equal to the value of the redeemed shares (not the premium) is formed. -/
def aposRemicao345 (b : Balanco) (r : Remicao345) : Balanco :=
  ⟨b.capital, b.capitalProprio - contrapartida345 r, b.reservasIndisponiveis + r.valor⟩

/-- Uses that could be made of the special reserve. -/
inductive Uso345 | incorporacaoNoCapital | distribuicao | coberturaDePrejuizos | eliminacaoPorReducaoDoCapital
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 345 n.º 6 (vigor 2015-03-02). The special reserve is only for incorporation in the capital, and may
be eliminated if the capital is reduced. -/
def usoPermitido345 : Uso345 → Bool
  | .incorporacaoNoCapital | .eliminacaoPorReducaoDoCapital => true
  | _ => false

/-- Source: DL 262/1986 [anexo] art. 345 n.º 7 (vigor 2015-03-02). The general meeting may issue new shares of the same kind in place of
the redeemed ones, unless the articles say otherwise. -/
def novasAccoes345 (proibidoPeloContrato deliberadoPelaAssembleia : Bool) : Bool :=
  !proibidoPeloContrato && deliberadoPelaAssembleia

/-- Source: DL 262/1986 [anexo] art. 345 n.º 8 (vigor 2015-03-02). Formalities of the resolution to redeem. -/
def formalidades345 (registada publicada : Bool) : Bool := registada && publicada

/-- Source: DL 262/1986 [anexo] art. 345 n.ºs 9, 10 (vigor 2015-03-02). On day `hoje` a holder may ask for the administrative dissolution:
the articles provide no sanction, one year has passed since the redemption was due, and it was not made. -/
def podeRequererDissolucao345 (contratoPreveSancao : Bool) (dataDevida : Date) (remida : Bool) (hoje : Date) : Bool :=
  !contratoPreveSancao && !remida && decide (addMonths dataDevida 12 < hoje)

/-- The value of the redeemed shares is taken twice from the margin of CSC 32: once by the payment and once by the special
reserve, since the capital stays the same. -/
theorem remicao_consome_dobro (b : Balanco) (r : Remicao345) :
    margem32 (aposRemicao345 b r) = margem32 b - 2 * r.valor - r.premio.getD 0 := by
  simp only [margem32, aposRemicao345, contrapartida345]; unfold Cents at *; omega

/-- So a redemption that passes n.º 5 can still leave the company below the line of CSC 32: n.º 5 tests the payment, not
the reserve. -/
theorem remicao_licita_margem_negativa :
    ∃ (b : Balanco) (r : Remicao345), remicaoLicita345 r (margem32 b) = true ∧ margem32 (aposRemicao345 b r) < 0 :=
  ⟨⟨5000000, 6000000, 0⟩, ⟨true, 1000000, none⟩, by decide, by decide⟩

/-! ## CSC 346 — amortization without reduction of the capital -/

/-- A share and the part of its value already reimbursed. -/
structure Accao346 where
  valor : Cents
  reembolsado : Cents

/-- Source: DL 262/1986 [anexo] art. 346 n.ºs 1, 2 (vigor 2000-03-01). The reimbursement may be resolved: majority required to amend the
articles (CSC 383 n.º 2, 386 n.ºs 3, 4) and only distributable funds. The capital is not reduced. -/
def reembolsoLicito346 (segundaConvocacao : Bool) (capital presente favor contra total distribuivel : Int) : Prop :=
  saQualified segundaConvocacao capital presente favor contra ∧ 0 < total ∧ total ≤ distribuivel

/-- Ways of choosing what is reimbursed. -/
inductive Modo346
  /-- The same part of the value of every existing share. -/
  | parcialPorIgual
  /-- Part of the value, not the same for every share. -/
  | parcialDesigual
  /-- The whole value of every share. -/
  | totalTodas
  /-- The value of certain shares, drawn by lot or not. -/
  | certasAccoes (porSorteio : Bool)

/-- Source: DL 262/1986 [anexo] art. 346 n.º 3 (vigor 2000-03-01). Partial reimbursement must be equal for all shares; that of certain
shares only by lot and if the articles allow it (redeemable shares follow CSC 345). -/
def modoLicito346 (contratoPermiteSorteio : Bool) : Modo346 → Bool
  | .parcialPorIgual | .totalTodas => true
  | .parcialDesigual => false
  | .certasAccoes porSorteio => porSorteio && contratoPermiteSorteio

/-- Source: DL 262/1986 [anexo] art. 346 n.º 4 a) (vigor 2000-03-01). Maximum rate of the dividend given first to the other shares: the
one in the articles or else the legal interest rate. -/
def taxaPrimeiroDividendo346 (contrato : Option Rate) (juroLegal : Rate) : Rate := contrato.getD juroLegal

/-- Source: DL 262/1986 [anexo] art. 346 n.º 4 a) (vigor 2000-03-01). First dividend of a share at rate `t`, in units of 10⁻⁵ cent: full
for a share not reimbursed, none for one totally reimbursed, in proportion to the part not reimbursed otherwise. -/
def primeiroDividendo346 (a : Accao346) (t : Rate) : Int := scaled (a.valor - a.reembolsado) t

/-- Source: DL 262/1986 [anexo] art. 346 n.º 4 b) (vigor 2000-03-01). First share in the liquidation: the part of the value that was not
reimbursed. Only the rest is divided among all shares. -/
def primeiraPartilha346 (a : Accao346) : Cents := a.valor - a.reembolsado

/-- Source: DL 262/1986 [anexo] art. 346 n.º 5 (vigor 2000-03-01). A totally reimbursed share is an "acção de fruição", a category of its own,
which must be stated on the certificate or register. -/
def accaoDeFruicao346 (a : Accao346) : Bool := decide (a.reembolsado = a.valor)

/-- Source: DL 262/1986 [anexo] art. 346 n.ºs 6, 8 (vigor 2000-03-01). Conversion back into capital shares (or restoring shares partly
reimbursed): both the general meeting and the special meeting of the holders, each by the majority for amendments. -/
def conversaoDeliberada346 (maioriaNaAssembleiaGeral maioriaNaAssembleiaEspecial : Bool) : Bool :=
  maioriaNaAssembleiaGeral && maioriaNaAssembleiaEspecial

/-- Source: DL 262/1986 [anexo] art. 346 n.ºs 7, 8 (vigor 2000-03-01). How the conversion is paid for. -/
inductive Meio346
  /-- Default: retention of the profits due to these shares (day and amount of each retention, in order). -/
  | retencao (dividendos : List (Date × Cents))
  /-- Contributions offered by the shareholders, if both meetings allow it; end of the year in which they were made. -/
  | entradas (autorizadasPelasAssembleias : Bool) (fimDoExercicio : Date)

/-- Day on which the retained dividends reach `falta`. -/
def atinge346 (falta : Cents) : List (Date × Cents) → Option Date
  | [] => none
  | (d, x) :: t => if falta ≤ x then some d else atinge346 (falta - x) t

/-- Source: DL 262/1986 [anexo] art. 346 n.ºs 7, 9 (vigor 2000-03-01). Day on which the conversion takes effect: when the retained
dividends reach the sum reimbursed; with contributions, at the end of the year in which they were made. -/
def dataConversao346 (reembolsado : Cents) : Meio346 → Option Date
  | .retencao ds => atinge346 reembolsado ds
  | .entradas autorizadas fim => if autorizadas then some fim else none

/-- Source: DL 262/1986 [anexo] art. 346 n.º 10 (vigor 2000-03-01). Amortization and conversion resolutions must be registered and published. -/
def formalidades346 (registada publicada : Bool) : Bool := registada && publicada

/-! ## CSC 347 — amortization with reduction of the capital -/

/-- Whether the articles impose or allow the amortization. -/
inductive Amortizacao347 | imposta | permitida
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 347 n.ºs 1, 3, 4, 8 (vigor 2024-01-04). The articles give a basis for amortizing without the holder's
consent: the facts are defined concretely and, if imposed, all essential conditions are set. Not in bank resolution. -/
def clausulaSuficiente347 (a : Amortizacao347) (factosConcretos condicoesEssenciais ambitoDeResolucao : Bool) : Bool :=
  !ambitoDeResolucao && factosConcretos && (decide (a = .permitida) || condicoesEssenciais)

/-- Source: DL 262/1986 [anexo] art. 347 n.ºs 4, 5 (vigor 2024-01-04). Who acts: the management body only declares an imposed amortization;
the general meeting resolves an allowed one and sets the conditions missing in the articles. -/
def competente347 : Amortizacao347 → Decisor
  | .imposta => .administracao
  | .permitida => .assembleiaGeral

/-- Source: DL 262/1986 [anexo] art. 347 n.º 6 (vigor 2024-01-04). Months to resolve an allowed amortization: those of the articles, up to
twelve; six if they are silent; `none` if they set more than twelve. -/
def meses347 : Option Nat → Option Nat
  | none => some 6
  | some m => if m ≤ 12 then some m else none

/-- Source: DL 262/1986 [anexo] art. 347 n.ºs 4, 6 (vigor 2024-01-04). Last day to act: imposed, 90 days from the day the management body knew of
the fact; allowed, the period of n.º 6 from the fact itself. -/
def ultimoDia347 (a : Amortizacao347) (facto conhecimento : Date) (mesesDoContrato : Option Nat) : Option Date :=
  match a with
  | .imposta => some (passaFim (conhecimento.addDays 90))
  | .permitida => (meses347 mesesDoContrato).map fun n => passaFim (addMonths facto n)

/-- How the amortized shares were obtained or paid for. -/
structure Operacao347 where
  inteiramenteLiberadas : Bool
  postasADisposicaoGratuitamente : Bool
  soFundosDistribuiveis : Bool
  /-- Total nominal value (or issue value) of the amortized shares. -/
  valor : Cents

/-- Source: DL 262/1986 [anexo] art. 347 n.º 7 (vigor 2024-01-04). Whether CSC 95 applies to the reduction: not for fully paid shares given
free to the company (a) or paid only with distributable funds (b). -/
def aplicaArt95 (o : Operacao347) : Bool :=
  !(o.inteiramenteLiberadas && (o.postasADisposicaoGratuitamente || o.soFundosDistribuiveis))

/-- Source: DL 262/1986 [anexo] art. 347 n.º 7 b) (vigor 2024-01-04). Reserve to be formed, under the regime of the legal reserve: the total
value of the amortized shares, in case b) only. -/
def reserva347 (o : Operacao347) : Cents :=
  if o.inteiramenteLiberadas && !o.postasADisposicaoGratuitamente && o.soFundosDistribuiveis then o.valor else 0

/-- Source: DL 262/1986 [anexo] art. 347 n.ºs 2, 7 (vigor 2024-01-04). Effect on the balance sheet: the capital always falls by the value of the
amortized shares, which are extinguished on the day of the reduction; `pago` leaves the company. -/
def aposAmortizacao347 (b : Balanco) (o : Operacao347) (pago : Cents) : Balanco :=
  ⟨b.capital - o.valor, b.capitalProprio - pago, b.reservasIndisponiveis + reserva347 o⟩

/-- In case b) the reserve replaces the capital that was reduced: creditors keep the same protected amount, and only the
price reduces the margin of CSC 32. Compare `remicao_consome_dobro` for redeemable shares. -/
theorem amortizacao_consome_so_o_preco (b : Balanco) (o : Operacao347) (pago : Cents) (h1 : o.inteiramenteLiberadas = true)
    (h2 : o.postasADisposicaoGratuitamente = false) (h3 : o.soFundosDistribuiveis = true) :
    margem32 (aposAmortizacao347 b o pago) = margem32 b - pago := by
  simp only [margem32, aposAmortizacao347, reserva347, h1, h2, h3]; simp; unfold Cents at *; omega

/-- An allowed amortization can expire before the company knows of the fact (the period runs from the fact), while an imposed
one is still in time: fact on 1 January 2026, known on 1 August 2026, articles silent. -/
theorem permitida_caduca_antes_do_conhecimento :
    ultimoDia347 .permitida ⟨2026, 1, 1⟩ ⟨2026, 8, 1⟩ none = some ⟨2026, 7, 1⟩ ∧
    ultimoDia347 .imposta ⟨2026, 1, 1⟩ ⟨2026, 8, 1⟩ none = some ⟨2026, 10, 30⟩ := by decide +kernel

/-! ## CSC 348, 350 — issue of bonds -/

/-- The issuer (an SA) on the day of the issue. -/
structure Emitente348 where
  registoDefinitivo : Option Date
  /-- Registration dates of the companies whose merger or division gave rise to the issuer; empty if none. -/
  registosDasSociedadesDeOrigem : List Date
  maioriaDoEstado : Bool
  /-- The bonds are guaranteed by a credit institution, the State or an equivalent public entity. -/
  garantia : Bool
  /-- Date of reference of financial information on the issuer, audited by an independent auditor registered with the
  CMVM, drawn up under the accounting rules and made available to investors. -/
  informacaoAuditada : Option Date
  /-- Ministerial order (Finanças and Justiça) waives the requirements of n.º 2. -/
  dispensaPorPortaria : Bool
  capitalInteiramenteLiberado : Bool
  /-- Every shareholder who did not pay up in time is at least in default. -/
  todosOsFaltososEmMora : Bool

/-- `registo` was made more than one year before `emissao`. -/
def haMaisDeUmAno (registo emissao : Date) : Bool := decide (addMonths registo 12 < emissao)

/-- Source: DL 262/1986 [anexo] art. 348 n.ºs 2, 3 (vigor 2015-03-02); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back in n.º 2 d). Seniority requirement: articles definitively
registered for more than a year, or one of the exceptions a) to d), or a waiver by portaria. -/
def antiguidadeOuExcepcao348 (e : Emitente348) (emissao : Date) : Bool :=
  (e.registoDefinitivo.any fun r => haMaisDeUmAno r emissao) ||
  (e.registosDasSociedadesDeOrigem.any fun r => haMaisDeUmAno r emissao) ||
  e.maioriaDoEstado || e.garantia ||
  (e.informacaoAuditada.any fun d => decide (mesesAntes emissao 3 ≤ d) && decide (d ≤ emissao)) ||
  e.dispensaPorPortaria

/-- An issuer with nothing but audited information at 28 February may issue on 31 May; with
information at the 27th it may not. -/
example :
    let emitente := fun d : Date => Emitente348.mk none [] false false (some d) false true true
    antiguidadeOuExcepcao348 (emitente ⟨2026, 2, 28⟩) ⟨2026, 5, 31⟩ = true ∧
    antiguidadeOuExcepcao348 (emitente ⟨2026, 2, 27⟩) ⟨2026, 5, 31⟩ = false := by decide

/-- Source: DL 262/1986 [anexo] art. 348 n.ºs 2, 3, 4 (vigor 2015-03-02). The SA may issue bonds on that day: n.º 2 (or waiver) and the capital fully
paid or all late shareholders in default. The waiver does not reach n.º 4. -/
def podeEmitir348 (e : Emitente348) (emissao : Date) : Bool :=
  antiguidadeOuExcepcao348 e emissao && (e.capitalInteiramenteLiberado || e.todosOsFaltososEmMora)

/-- Source: DL 262/1986 [anexo] art. 350 n.º 1 (vigor 1987-07-13). Who may resolve the issue: the shareholders, or the conselho de administração if
the articles authorize it. -/
def podeDeliberar350 (d : Decisor) (contratoAutorizaConselho : Bool) : Bool :=
  match d with
  | .assembleiaGeral => true
  | .administracao => contratoAutorizaConselho

/-- An earlier issue, or an earlier series. -/
structure Emissao350 where
  subscrita : Bool
  realizada : Bool

/-- Source: DL 262/1986 [anexo] art. 350 n.ºs 2, 4 (vigor 1987-07-13). No new issue may be resolved, and no new series launched, while an earlier
one is not subscribed and paid. -/
def livreDeAnteriores350 (anteriores : List Emissao350) : Bool := anteriores.all fun e => e.subscrita && e.realizada

/-- Source: DL 262/1986 [anexo] art. 350 n.ºs 3, 4 (vigor 1987-07-13). A series may be launched on day `hoje`: the shareholders authorized the issue in
series (fixed by them or by the conselho de administração), at most five years have passed, and the earlier series are subscribed and paid. -/
def podeLancarSerie350 (autorizacao : Option Date) (seriesAnteriores : List Emissao350) (hoje : Date) : Bool :=
  (autorizacao.any fun d => dentroDeMeses d 60 hoje) && livreDeAnteriores350 seriesAnteriores

/-! ## CSC 355 — meeting of bondholders -/

/-- Who convenes the meeting. -/
inductive Convocante355 | representanteComum | presidenteDaMesaDosAccionistas | tribunal
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 355 n.ºs 2, 3 (vigor 2015-03-02). Who may convene: the common representative; the chair of the shareholders' meeting
if there is no representative yet or he refuses; the court, if both refuse (the chair alone, if there is no representative
to refuse), at the request of holders of 5 % of the bonds. -/
def podeConvocar355 (representanteEleito representanteRecusa presidenteRecusa : Bool)
    (obrigacoesDosRequerentes obrigacoes : Nat) : Convocante355 → Bool
  | .representanteComum => representanteEleito
  | .presidenteDaMesaDosAccionistas => !representanteEleito || representanteRecusa
  | .tribunal => presidenteRecusa && (!representanteEleito || representanteRecusa) &&
      decide (5 * obrigacoes ≤ 100 * obrigacoesDosRequerentes)

/-- Source: DL 262/1986 [anexo] art. 355 n.º 5 (vigor 2015-03-02). One vote per bond. -/
def votos355 (obrigacoesDetidas : Nat) : Nat := obrigacoesDetidas

/-- Date of the meeting among those fixed in the notice. -/
inductive Data355 | primeira | segunda
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 355 n.º 7 (vigor 2015-03-02). An ordinary resolution passes by a majority of the votes cast. -/
def ordinaria355 (favor contra : Nat) : Bool := decide (contra < favor)

/-- Source: DL 262/1986 [anexo] art. 355 n.º 7 (vigor 2015-03-02). A change in the conditions of the bondholders' credits passes, on the first date, with
half of the votes of all bondholders (`total`); on the second, with two thirds of the votes cast. -/
def modificacao355 (d : Data355) (total favor contra : Nat) : Bool :=
  match d with
  | .primeira => decide (total ≤ 2 * favor)
  | .segunda => decide (0 < favor) && decide (2 * (favor + contra) ≤ 3 * favor)

/-- Source: DL 262/1986 [anexo] art. 355 n.ºs 8, 9 (vigor 2015-03-02). Whether a measure that got the votes it needs binds a bondholder, even absent or
dissenting: more charges need the unanimity of the holders of those bonds; unequal treatment is never allowed. -/
def vincula355 (aprovada aumentaEncargos unanimeDosTitulares tratamentoDesigual : Bool) : Bool :=
  aprovada && (!aumentaEncargos || unanimeDosTitulares) && !tratamentoDesigual

/-- FINDING (n.º 7), if "por metade" is read literally (one half is enough, and the sentence replaces the ordinary majority): with
every bond voting and an exact tie, a change of the credit conditions passes on the first date, while an ordinary resolution
with the same votes fails. -/
theorem empate355 (n : Nat) (h : 0 < n) :
    modificacao355 .primeira (2 * n) n n = true ∧ ordinaria355 n n = false := by
  exact ⟨by simp [modificacao355], by simp [ordinaria355]⟩

/-- Counter-check of the finding: if at most three quarters of the bonds vote, the first date asks for at least as much as the
second (whatever passes on the first date passes on the second), so the two dates are consistent in the cases where the
second date is likely to be used. -/
theorem primeira_implica_segunda (total favor contra : Nat) (h0 : 0 < total) (hv : 4 * (favor + contra) ≤ 3 * total)
    (h : modificacao355 .primeira total favor contra = true) : modificacao355 .segunda total favor contra = true := by
  simp [modificacao355] at *; omega

/-! ## CSC 357, 359 — common representative of the bondholders -/

/-- Who the candidate is. -/
inductive Tipo357
  | sociedadeDeAdvogados | sociedadeDeRevisores | intermediarioFinanceiro
  /-- Entity authorized in a Member State of the EU to represent investors. -/
  | entidadeAutorizadaUE
  | pessoaSingular (capacidadePlena : Bool)
  | outro
  deriving DecidableEq

/-- Items of CSC 414-A n.º 1. -/
inductive Alinea414A | a | b | c | d | e | f | g | h | i | j
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 357 n.º 2 (vigor 2015-03-02). Who may be common representative; being a bondholder is not required. -/
def tipoAdmitido357 : Tipo357 → Bool
  | .pessoaSingular capacidade => capacidade
  | .outro => false
  | _ => true

/-- Source: DL 262/1986 [anexo] art. 357 n.º 4 d) (vigor 2015-03-02). Items of CSC 414-A n.º 1 that exclude the representative: a) to g) and j). -/
def impede357 : Alinea414A → Bool
  | .h | .i => false
  | _ => true

/-- A candidate to common representative. -/
structure Candidato357 where
  tipo : Tipo357
  /-- Direct or indirect holding in the capital of the issuer, in milli-percent. -/
  participacao : Rate
  dominioOuGrupo : Bool
  /-- Legal or financial advice to the company on the issue, or to intermediaries or promoters involved in it. -/
  assessoriaNaEmissao : Bool
  situacoes414A : List Alinea414A
  /-- Associated with a specific interest group in the company, or other circumstance that may affect impartiality. -/
  outraFaltaDeIsencao : Bool

/-- Source: DL 262/1986 [anexo] art. 357 n.º 4 (vigor 2015-03-02). Independence: holding below 2 %, no control or group relation, no advice on the issue,
none of the listed situations of CSC 414-A, and no other circumstance (the list is not exhaustive). -/
def independente357 (c : Candidato357) : Bool :=
  decide (c.participacao < 2000) && !c.dominioOuGrupo && !c.assessoriaNaEmissao &&
  !(c.situacoes414A.any impede357) && !c.outraFaltaDeIsencao

/-- Source: DL 262/1986 [anexo] art. 357 n.ºs 1, 2, 4 (vigor 2015-03-02). The candidate may be the (one) common representative of an issue. -/
def elegivel357 (c : Candidato357) : Bool := tipoAdmitido357 c.tipo && independente357 c

/-- Source: DL 262/1986 [anexo] art. 357 n.º 5 (vigor 2015-03-02). Remuneration, always paid by the company: the one the bondholders fixed or, if the
company disagrees and it or the representative asks the court, the one the court fixes. -/
def remuneracao357 (fixadaPelosObrigacionistas : Cents) (sociedadeDiscorda : Bool) (decisaoJudicial : Option Cents) : Cents :=
  if sociedadeDiscorda then decisaoJudicial.getD fixadaPelosObrigacionistas else fixadaPelosObrigacionistas

/-- Source: DL 262/1986 [anexo] art. 359 n.º 3 (vigor 2015-03-02). A limit on the liability of the representative is valid if it is at least ten times
the annual remuneration. -/
def limiteValido359 (limite remuneracaoAnual : Cents) : Bool := decide (10 * remuneracaoAnual ≤ limite)

/-- Source: DL 262/1986 [anexo] art. 359 n.ºs 3, 4 (vigor 2015-03-02). What the representative pays for a damage due on the general terms: all of it in case
of intent or gross negligence, or without a valid limit; otherwise up to the limit. -/
def responsabilidade359 (dano : Cents) (limite : Option Cents) (remuneracaoAnual : Cents) (doloOuNegligenciaGrosseira : Bool) :
    Cents :=
  match limite with
  | some l => if limiteValido359 l remuneracaoAnual && !doloOuNegligenciaGrosseira then min dano l else dano
  | none => dano

/-- Source: DL 262/1986 [anexo] art. 359 n.º 6 (vigor 2015-03-02). The representative may not receive interest or other sums the company owes to
individual bondholders. -/
def podeReceber359 (devidoAObrigacionistasIndividualmente : Bool) : Bool := !devidoAObrigacionistasIndividualmente

/-- Whatever clause is agreed, the representative answers for the damage up to ten times the annual remuneration. -/
theorem responsabilidade_minima (dano rem : Cents) (l : Option Cents) (g : Bool) :
    min dano (10 * rem) ≤ responsabilidade359 dano l rem g := by
  unfold responsabilidade359 limiteValido359
  cases l with
  | none => simp only; unfold Cents at *; omega
  | some l =>
    simp only
    split
    · rename_i h; simp at h; unfold Cents at *; omega
    · unfold Cents at *; omega

/-! ## CSC 362 — profit for bonds with variable interest or premium -/

/-- Source: DL 262/1986 [anexo] art. 362 n.º 1 (vigor 2015-03-02). Profit to consider: net result, less what goes to the legal or mandatory reserves,
adding back depreciation, adjustments and provisions above the maximum accepted for IRC. -/
def lucroAConsiderar362 (resultadoLiquido reservasObrigatorias amortizacoesEProvisoesAlemDoMaximoFiscal : Cents) : Cents :=
  resultadoLiquido - reservasObrigatorias + amortizacoesEProvisoesAlemDoMaximoFiscal

/-- Basis of the calculation for one year of the loan. -/
inductive Base362
  /-- Profit of the given financial year. -/
  | lucroDoExercicio (ano : Nat)
  /-- Criteria set in the issue. -/
  | criteriosDaEmissao
  deriving DecidableEq

/-- Source: DL 262/1986 [anexo] art. 362 n.ºs 5, 6 (vigor 2015-03-02). Basis for the year `ano`: the profit of the year before; in the year of the issue, if
its conditions already give extra interest or premium, the criteria set in the issue (`none` if they give nothing). -/
def base362 (anoDaEmissao ano : Nat) (condicoesPrevemNoProprioAno : Bool) : Option Base362 :=
  if ano = anoDaEmissao then (if condicoesPrevemNoProprioAno then some .criteriosDaEmissao else none)
  else if anoDaEmissao < ano then some (.lucroDoExercicio (ano - 1)) else none

/-- Source: DL 262/1986 [anexo] art. 362 n.º 2 (vigor 2015-03-02). The determination of the profit and the calculation of the sums both go, with the annual
report and accounts, to the opinion of the auditor. -/
def apuramentoRegular362 (parecerSobreLucro parecerSobreImportancias : Bool) : Bool :=
  parecerSobreLucro && parecerSobreImportancias

/-- Source: DL 262/1986 [anexo] art. 362 n.º 3 (vigor 2015-03-02). Last day for the bondholders to appoint the auditor: 60 days from the end of the first
subscription, or from the vacancy. -/
def ultimoDiaDesignacao362 (fimDaPrimeiraSubscricaoOuVacatura : Date) : Date :=
  passaFim (fimDaPrimeiraSubscricaoOuVacatura.addDays 60)

/-- Source: DL 262/1986 [anexo] art. 362 n.º 4 (vigor 2015-03-02). Items of CSC 414-A n.º 1 that exclude this auditor: all except h). -/
def impede362 : Alinea414A → Bool
  | .h => false
  | _ => true

/-! ## CSC 366, 367 — convertible bonds -/

/-- Votes on one proposal in the general meeting, with the majority that the articles specify. -/
structure Votacao366 where
  segundaConvocacao : Bool
  capital : Int
  presente : Int
  favor : Int
  contra : Int
  /-- The majority or quorum set by the articles was reached (`true` if they set none). -/
  atingeExigenciaDoContrato : Bool

/-- Source: DL 262/1986 [anexo] art. 366 n.º 1 (vigor 2015-03-02). Bonds convertible into shares: the majority of the articles, but never less than that for
a capital increase by new contributions, which is an amendment of the articles (CSC 383 n.ºs 2, 3 and 386 n.ºs 3, 4). -/
def aprovada366 (v : Votacao366) : Prop :=
  v.atingeExigenciaDoContrato = true ∧ saQualified v.segundaConvocacao v.capital v.presente v.favor v.contra

/-- Source: DL 262/1986 [anexo] art. 366 n.º 2 (vigor 2015-03-02). Items of the proposal. -/
structure Proposta366 where
  /-- a) Total amount and reasons, value of the bonds, issue and redemption price, interest rate, amortization plan. -/
  montanteECondicoes : Bool
  /-- b) Bases and terms of the conversion. -/
  termosDaConversao : Bool
  /-- c) Whether the pre-emption right is to be removed, and why. -/
  indicaSobrePreferencia : Bool
  subscricaoPublica : Bool
  /-- d) Subscribers and number of bonds of each. -/
  identificaSubscritores : Bool

/-- Source: DL 262/1986 [anexo] art. 366 n.º 2 (vigor 2015-03-02). The proposal is complete; item d) only when there is no public subscription. -/
def propostaCompleta366 (p : Proposta366) : Bool :=
  p.montanteECondicoes && p.termosDaConversao && p.indicaSobrePreferencia && (p.subscricaoPublica || p.identificaSubscritores)

/-- Source: DL 262/1986 [anexo] art. 366 n.º 3 (vigor 2015-03-02). Capital increase that the resolution implies: the new shares needed for the conversion
requests, at their value. -/
def aumentoImplicito366 (novasAccoesPedidas : Nat) (valorPorAccao : Cents) : Cents := novasAccoesPedidas * valorPorAccao

/-- Source: DL 262/1986 [anexo] art. 366 n.º 4 (vigor 2015-03-02). The conditions may be changed: with the consent of the bondholders, or without it if
the change neither reduces their advantages or rights nor increases their charges. -/
def podeAlterar366 (consentimento reduzVantagensOuDireitos aumentaEncargos : Bool) : Bool :=
  consentimento || (!reduzVantagensOuDireitos && !aumentaEncargos)

/-- Source: DL 262/1986 [anexo] art. 366 n.º 5 (vigor 2015-03-02). Bonds convertible into other securities, "e" reading of "e ou": a simple majority is
enough only if the issue does not lead to a capital increase and the articles do not ask for more. -/
def maioriaSimplesBasta366E (conduzAAumento contratoMaisExigente : Bool) : Bool := !conduzAAumento && !contratoMaisExigente

/-- Source: DL 262/1986 [anexo] art. 366 n.º 5 (vigor 2015-03-02). "Ou" reading: either of the two facts is enough. -/
def maioriaSimplesBasta366Ou (conduzAAumento contratoMaisExigente : Bool) : Bool := !conduzAAumento || !contratoMaisExigente

/-- Source: DL 262/1986 [anexo] art. 366 n.º 5 (vigor 2015-03-02). Approval of bonds convertible into other securities, given which reading says that the
simple majority is enough (`basta`). Otherwise: the rule of n.º 1 if there is a capital increase; if
there is none, the simple majority and what the articles ask. -/
def aprovadaOutros366 (basta : Bool → Bool → Bool) (conduzAAumento contratoMaisExigente : Bool) (v : Votacao366) : Prop :=
  if basta conduzAAumento contratoMaisExigente = true then simpleMaj v.favor v.contra
  else if conduzAAumento = true then aprovada366 v
  else simpleMaj v.favor v.contra ∧ v.atingeExigenciaDoContrato = true

/-- No capital increase, and articles that ask for 55 %: 60 votes against 40 are enough, although
they are not two thirds. -/
example : aprovadaOutros366 maioriaSimplesBasta366E false true ⟨false, 100, 100, 60, 40, true⟩ ∧
    ¬ aprovada366 ⟨false, 100, 100, 60, 40, true⟩ := by
  simp [aprovadaOutros366, maioriaSimplesBasta366E, aprovada366, saQualified, twoThirds, simpleMaj]

/-- Source: DL 262/1986 [anexo] art. 366 n.º 6 (vigor 2015-03-02). The management body may resolve the issue: the articles authorize it to issue bonds and to
increase the capital up to `limite`, which covers the largest increase the conversion may bring; the draft goes to the
supervisory body (CSC 456 n.º 3) and, without a favourable opinion, needs the general meeting. -/
def podeDeliberarAdministracao366 (autorizadaAEmitir : Bool) (limite : Option Cents) (aumentoMaximoDaConversao : Cents)
    (submetidoAFiscalizacao parecerFavoravel aprovadoPelaAssembleia : Bool) : Bool :=
  autorizadaAEmitir && (limite.any fun l => decide (aumentoMaximoDaConversao ≤ l)) &&
  submetidoAFiscalizacao && (parecerFavoravel || aprovadoPelaAssembleia)

/-- FINDING (n.º 5, an ambiguity of drafting). The two readings of "e ou" differ exactly when one,
and only one, of the two facts holds. -/
theorem leituras366_diferem (aumento exigente : Bool) :
    maioriaSimplesBasta366E aumento exigente ≠ maioriaSimplesBasta366Ou aumento exigente ↔ aumento ≠ exigente := by
  cases aumento <;> cases exigente <;> decide

/-- FINDING (n.º 5, only if "e ou" is read as "ou"; read as "e" it does not happen). If the articles
are silent, bonds that lead to a capital increase through other securities pass with 51 votes
against 49, which are not enough for the increase itself nor for bonds convertible directly into
shares. -/
theorem leituraOu366_aumento_sem_maioria_qualificada :
    ∃ v : Votacao366, aprovadaOutros366 maioriaSimplesBasta366Ou true false v ∧ ¬ aprovada366 v ∧
      ¬ aprovadaOutros366 maioriaSimplesBasta366E true false v :=
  ⟨⟨false, 100, 100, 51, 49, true⟩, by
    simp [aprovadaOutros366, maioriaSimplesBasta366Ou, maioriaSimplesBasta366E, aprovada366, saQualified, twoThirds, simpleMaj]⟩

/-- Source: DL 262/1986 [anexo] art. 367 n.º 1 (vigor 2015-03-02). Who has preference in the subscription of bonds convertible into shares of the issuer: every
shareholder, unless the general meeting removed or limited the right (CSC 460). -/
def temPreferencia367 (accionista suprimida : Bool) : Bool := accionista && !suprimida

/-- A shareholder in the meeting that votes on removing the preference. -/
structure Votante367 where
  accoes : Nat
  presente : Bool
  /-- May specifically benefit from the removal or limitation. -/
  beneficiaEspecificamente : Bool
  votaAFavor : Bool
  votaContra : Bool

/-- Sum of the shares of the holders that satisfy `p`. -/
def soma367 (p : Votante367 → Bool) (vs : List Votante367) : Nat := ((vs.filter p).map (·.accoes)).sum

/-- Source: DL 262/1986 [anexo] art. 367 n.º 2 (vigor 2015-03-02). Votes on the removal, without the holders who may specifically benefit: their shares are left out
of the capital of reference, of the present shares and of the votes. -/
def votacao367 (segunda exigenciaDoContrato : Bool) (vs : List Votante367) : Votacao366 where
  segundaConvocacao := segunda
  capital := soma367 (fun v => !v.beneficiaEspecificamente) vs
  presente := soma367 (fun v => !v.beneficiaEspecificamente && v.presente) vs
  favor := soma367 (fun v => !v.beneficiaEspecificamente && v.presente && v.votaAFavor) vs
  contra := soma367 (fun v => !v.beneficiaEspecificamente && v.presente && v.votaContra && !v.votaAFavor) vs
  atingeExigenciaDoContrato := exigenciaDoContrato

/-- Source: DL 262/1986 [anexo] art. 367 n.º 2 (vigor 2015-03-02). The removal passes, by the majority for a capital increase (CSC 460 n.º 4). -/
def supressaoAprovada367 (segunda exigenciaDoContrato : Bool) (vs : List Votante367) : Prop :=
  aprovada366 (votacao367 segunda exigenciaDoContrato vs)

/-- If the shares of those who benefit stayed in the capital of reference, a removal that favours a holder of more than two
thirds could never be voted in first call, even with everyone else present. In the reading used here, it can. -/
theorem beneficiario_maioritario (beneficiario outros presentes : Int) (h : 2 * outros < beneficiario) (hp : presentes ≤ outros) :
    ¬ quorum383 presentes (beneficiario + outros) ∧ (0 ≤ outros → quorum383 outros outros) := by
  unfold quorum383; omega

end Law.Acts.DL_262_1986.P006
