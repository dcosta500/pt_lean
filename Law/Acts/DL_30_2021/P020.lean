import Law.Common
import Law.Coimas.Frames

/-!
# DL 30/2021 (geological resources: mineral deposits), batch 020: arts. 28 to 69

## Articles formalized
art. 28 (instruction of a concession request: extra liminary-rejection grounds, AIA condition on works, 10 days to
open public participation), 29 (60 days to fix the contract conditions, seat obligation, art. 15 n.ºs 4–5 deadlines
plus 10 days), 30 (direct award on request: who may ask, extra rejection grounds, contest on overlap, 10-day
publicity, EDM contribution of 50 %), 32 (start of works within one year, caducity after 50 days), 38 (grouping of
concessions: 20 + 45 days), 39 (mining plan: certification of metallic deposits, 20 / 30-day periods, tacit approval
or tacit refusal of revisions, start of the period at the DIA), 40 (work programmes: 4 / 3-year maxima, 1 November /
1 October filing dates, approval needed to operate, 45-day tacit regime), 42 (technical director: 30 days, more than
three months without one, 5-day communication), 43 (authorised suspension: 60 days, 1 November renewal, five-year
total cap save force majeure, economic justification beyond two years, 10-day communication), 47 (resolution grounds,
hearing period of at least 30 days, two-year affectation, 60-day purchase proposal), 48 (redemption and its
indemnity), 51 (disaffection of mining annexes: financial-entity exception, 20 / 10 / 30 / 30-day timeline),
55 (servitudes: seven-year cap, lapse after 30 days or one year), 56 (tacit authorisation after 30 days),
60 (guarantee: 2 % of the investment capped at 10 M€, 30-day restoration, substitution three months ahead),
62 (mining charges: 3 % floor, 2 % floor and its conditions, 5 % deductions, calculation methods, sum over deposits,
end-of-May filing, IRC exemption), 63 (municipal share between one third and one half, recycling up to one third),
69 (coima frames, negligence halving, attempt specially attenuated).

Triaged: none.

## Modelling choices and readings
* Day periods are offsets on an abstract day index (`Nat`); how days are counted (CPA, working days) is outside this
  batch. Periods in years are added to `Law.Date` by moving the year (`addYears`; a 29 February start gives an
  invalid date, left as is). Months are counted as whole months (`Nat`).
* Money in `Cents`; rates in milli-percent (`Rate`); `Law.scaled` products are exact in units of 10⁻⁵ cent.
* Art. 38 n.º 2: when no clarification is requested, the 45 days are read as running from the end of the 20-day
  window (`prazoParecer38`); the text only says "findo o qual".
* Art. 39 n.º 15 "novas áreas de extração e de outras atividades complementares" is one Boolean input.
  Art. 40 n.º 8 applies the same tacit regime to work programmes with 45 days (`decisaoTacita39`).
* Art. 47 n.º 3 is non-exhaustive ("designadamente"): other breaches are an input.
* Art. 48 n.º 4 c): "lucros líquidos de quatro anos, apurados ... em função da média dos ... três anos anteriores" is
  4 × the average, kept exact in thirds of a cent. The text sets no floor at zero: with an average loss the literal
  formula lowers the indemnity below the asset value (`indemnizacao48_abaixo_bens`). Reading note, not a finding.
* Art. 51 n.º 5: when no additional elements are requested the start of the 30 days is not stated; the model takes
  the deadline of the elements as an input.
* Art. 62 n.º 5 "até uma percentagem de 5 %" is read as deductions of at most 5 % of the gross value of the method
  used; method b) (reference price) admits no deductions in n.º 7. The order between methods a) and b) is not given:
  both are admissible when available, c) only when neither is (`metodoAdmissivel62`).
* Art. 69 n.ºs 4 and 5: negligence halves both limits (n.º 4); attempt is "especialmente atenuada", i.e. RGCO
  art. 18 n.º 3 (halving, `Law.Coimas.attenAllows`). A negligent attempt is not modelled as a double halving.

## Findings
* `isento62_literal_vazio`, `isento62_leituras_diferem`: art. 62 n.º 10 has a writing error. It
  exempts from the charge the holder with «um valor de matéria coletável inferior em 150 % do valor
  do encargo de exploração»; nothing can be lower by 150 %, and only a limit of 150 % of the charge
  makes sense, so the preposition «em» is wrong. Only the writing error is claimed, not that the
  exemption never applies.
* `suspensao_dupla_qualificacao`: depends on the reading. Art. 69 n.º 1 d) punishes as muito grave
  the breach of art. 32 n.º 3 b), «Manter a exploração em estado de laboração, salvo se a suspensão
  da mesma tiver sido previamente autorizada»; art. 69 n.º 2 e) punishes as grave «A suspensão não
  autorizada da exploração, nos termos previstos nos artigos 43.º e 44.º».
  - an unauthorized suspension is the same conduct in both alíneas: it falls in two classes, with
    different frames, and the act does not say which prevails;
  - n.º 2 e) is the special rule for the suspension of arts. 43 and 44, and only it applies. No
    defect.

## Notes (not findings)
* Art. 28 n.º 5 counts the consultations "No prazo referido no n.º 2", but n.º 2 is revoked in the DB text: the
  period has no anchor left. Art. 28 n.º 6 still fixes 10 days from the end of the consulted entities' period.
* Art. 69 n.º 1 j) refers to "elementos de informação previstos no n.º 7 do artigo 62.º"; n.º 7 sets the calculation
  methods, the filing duty is in n.º 9. Not modelled as a finding (the intended object is clear).
* Art. 63 n.º 6 (municipal share "pode ser estabelecida pelo seu limite máximo" when there is no recycling
  allocation) adds no permission: n.º 1's maximum and n.º 4's maximum are always jointly admissible
  (`afetacao63_compativel`).
* Art. 42 n.º 5 (no director for more than three months) is implied by art. 47 n.º 3 h) (no *accepted* director),
  `resolucao42_implica_47h`.

## Left out
Art. 28 n.º 4 (referral to DL 232/2007); art. 29 n.º 1 a), b), d) to ff) (contract content without a decidable
condition); art. 30 n.ºs 2, 7, 9 (instruction, referrals); art. 32 n.ºs 1, 2 and 3 c) to h) (rights and duties
without thresholds); art. 39 n.ºs 1 to 3, 6 to 8, 10, 11, 14; art. 40 n.ºs 1, 5 to 7, 9; art. 42 n.ºs 1 to 3, 7 to
9; art. 43 n.ºs 1, 2 a) to d); art. 47 n.ºs 1, 2, 4, 5, 7; art. 48 n.ºs 2, 3; art. 55 n.ºs 1, 2, 5 to 9 (referrals,
competences); art. 56 n.ºs 2, 3; art. 60 n.ºs 2, 3, 6, 8; art. 62 n.º 6; art. 63 n.ºs 2, 3, 5, 7; art. 69 n.ºs 6, 7
(publicity and accessory sanctions).
-/

namespace Law.Acts.DL_30_2021.P020

open Law

/-- Add `k` years to a date by moving the year (a 29 February start is not adjusted). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 28 — instruction of a concession request -/

/-- Source: DL 30/2021 [decreto] art. 28 n.º 1 (vigor 2023-02-11). Liminary rejection: the art. 10 n.ºs 3–7 grounds
(input), a) breach of earlier prior-evaluation / prospection / experimental contracts, b) suitability, technical or
financial capacity not proven ("e ou": any one missing suffices). -/
def rejeicaoLiminar28 (fundamentoArt10 incumprimentoAnterior idoneidadeProvada capTecnicaProvada
    capFinanceiraProvada : Bool) : Bool :=
  fundamentoArt10 || incumprimentoAnterior ||
    !(idoneidadeProvada && capTecnicaProvada && capFinanceiraProvada)

/-- Outcome of an AIA procedure. -/
inductive DecisaoAIA | favoravel | favoravelCondicionada | desfavoravel | pendente
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 28 n.º 3 (vigor 2023-02-11). When AIA was determined, no exploration works
before a favourable or conditionally favourable decision. -/
def trabalhosPermitidos28 (aiaDeterminada : Bool) (d : DecisaoAIA) : Bool :=
  !aiaDeterminada || d == .favoravel || d == .favoravelCondicionada

/-- Source: DL 30/2021 [decreto] art. 28 n.º 6 (vigor 2023-02-11). Last day to open public participation on
Participa.pt: 10 days after the end of the consulted entities' period; nothing if the request was refused or if AIA
applies (participation then happens in the AIA). -/
def prazoParticipacao28 (indeferido aia : Bool) (fimPronuncia : Nat) : Option Nat :=
  if indeferido || aia then none else some (fimPronuncia + 10)

/-! ## Art. 29 — concession contract -/

/-- Source: DL 30/2021 [decreto] art. 29 n.º 1 (vigor 2022-01-13). DGEG fixes the essential elements and contract
conditions within 60 days after the public-participation period. -/
def prazoCondicoes29 (fimParticipacao : Nat) : Nat := fimParticipacao + 60

/-- Source: DL 30/2021 [decreto] art. 29 n.º 1 c) (vigor 2022-01-13). Seat in the municipality of the area,
unless the concessionaire already has its seat in another municipality where it holds a concession in force. -/
def sedeLocalExigida29 (sedeNoutroMunicipioComConcessao : Bool) : Bool := !sedeNoutroMunicipioComConcessao

/-- Source: DL 30/2021 [decreto] art. 15 n.º 4 (vigor 1900-01-01). 30 days for the applicant to accept or
counter-propose once; 30 days for DGEG to accept the counterproposal expressly. -/
def art15PrazoResposta : Nat := 30
/-- Source: DL 30/2021 [decreto] art. 15 n.º 4 (vigor 1900-01-01). DGEG's 30 days on a counterproposal. -/
def art15PrazoContraproposta : Nat := 30
/-- Source: DL 30/2021 [decreto] art. 15 n.º 5 (vigor 1900-01-01). 10 days to submit the proposal for decision. -/
def art15PrazoSubmissao : Nat := 10

/-- Source: DL 30/2021 [decreto] art. 29 n.º 2 (vigor 2022-01-13). Art. 15 n.ºs 4–5 apply with each period
increased by 10 days: (applicant, DGEG on a counterproposal, submission). -/
def prazos29 : Nat × Nat × Nat :=
  (art15PrazoResposta + 10, art15PrazoContraproposta + 10, art15PrazoSubmissao + 10)

/-- Source: DL 30/2021 [decreto] art. 29 n.º 2 (vigor 2022-01-13). A counterproposal not expressly accepted by
DGEG within its (40-day) period means refusal; `aceiteEm` is the day of acceptance counted from receipt. -/
def indeferido29 (contraproposta : Bool) (aceiteEm : Option Nat) : Bool :=
  contraproposta && match aceiteEm with
    | some u => decide (u > prazos29.2.1)
    | none => true

/-! ## Art. 30 — direct award on request -/

/-- Source: DL 30/2021 [decreto] art. 30 n.º 1 (vigor 2021-05-08). A legal person may request a concession over a
deposit in an available area, or in one under prospection rights in force not on the same resource. -/
def podeRequerer30 (pessoaColetiva areaDisponivel ppEmVigor ppMesmoRecurso : Bool) : Bool :=
  pessoaColetiva && (areaDisponivel || (ppEmVigor && !ppMesmoRecurso))

/-- Source: DL 30/2021 [decreto] art. 30 n.º 3 (vigor 2021-05-08). Liminary rejection: art. 10 grounds, a) other
substances in the same area already under prospection or exploration rights, b) contest opened by the minister. -/
def rejeicao30 (fundamentoArt10 outrasSubstanciasComDireitos concursoDecidido : Bool) : Bool :=
  fundamentoArt10 || outrasSubstanciasComDireitos || concursoDecidido

/-- Source: DL 30/2021 [decreto] art. 30 n.º 5 (vigor 2021-05-08). Overlapping requests up to the end of public
participation lead to a contest (art. 18). -/
def concurso30 (sobreposicaoAteFimParticipacao : Bool) : Bool := sobreposicaoAteFimParticipacao

/-- Source: DL 30/2021 [decreto] art. 30 n.º 6 (vigor 2021-05-08). With AIA, the request is published for 10 days;
after that the area ceases to be available. -/
def areaDisponivel30 (aia : Bool) (inicioPublicitacao dia : Nat) : Bool :=
  !aia || dia ≤ inicioPublicitacao + 10

/-- Source: DL 30/2021 [decreto] art. 30 n.º 8 d) (vigor 2021-05-08). EDM's contribution to recovering the
environmental liability: 50 % of the budgeted amount in its plan, otherwise the amount fixed by despacho
(units 10⁻⁵ cent). -/
def contribuicaoEDM30 (orcamentado : Option Cents) (despacho : Cents) : Int :=
  match orcamentado with
  | some v => scaled v 50000
  | none => despacho * 100000

/-! ## Art. 32 — rights and duties of the concessionaire -/

/-- Source: DL 30/2021 [decreto] art. 32 n.º 3 a) (vigor 1900-01-01). Works must start within one year of the
contract, or of the AIA decision if there was one, unless the contract fixes another date. -/
def limiteInicioTrabalhos32 (celebracao : Date) (decisaoAIA : Option Date) (contratual : Option Date) : Date :=
  match contratual with
  | some d => d
  | none => addYears (decisaoAIA.getD celebracao) 1

/-- Source: DL 30/2021 [decreto] art. 32 n.º 4 (vigor 1900-01-01). The procedure lapses if, for reasons imputable
to the applicant, the contract is not signed within 50 days of the n.º 1 notification. -/
def caduca32 (notificacao : Nat) (celebradoEm : Option Nat) (imputavelRequerente : Bool) : Bool :=
  imputavelRequerente && match celebradoEm with
    | some t => decide (t > notificacao + 50)
    | none => true

/-! ## Art. 38 — grouping of concessions -/

/-- Source: DL 30/2021 [decreto] art. 38 n.º 2 (vigor 1900-01-01). One request for clarification, within 20 days
of receipt. -/
def pedidoEsclarecimentoValido38 (rececao dia pedidosAnteriores : Nat) : Bool :=
  dia ≤ rececao + 20 && pedidosAnteriores == 0

/-- Source: DL 30/2021 [decreto] art. 38 n.º 2 (vigor 1900-01-01). DGEG submits the request with its opinion within
45 days of the end of the clarification period (reading: of the 20-day window if none was asked). -/
def prazoParecer38 (rececao : Nat) (fimEsclarecimentos : Option Nat) : Nat :=
  match fimEsclarecimentos with
  | some f => f + 45
  | none => rececao + 20 + 45

/-! ## Art. 39 — mining plan -/

/-- Source: DL 30/2021 [decreto] art. 39 n.º 4 (vigor 1900-01-01). Plans for metallic deposits also need
certification (DGEG, APA, ACT). -/
def certificacaoExigida39 (metalico : Bool) : Bool := metalico

/-- Source: DL 30/2021 [decreto] art. 39 n.º 5 (vigor 1900-01-01). APA and ACT certify or refuse within 20 days. -/
def prazoCertificacao39 (pedido : Nat) : Nat := pedido + 20

/-- Source: DL 30/2021 [decreto] art. 39 n.º 9 (vigor 1900-01-01). DGEG approves within 30 days of the duly
instructed plan. -/
def prazoAprovacao39 (apresentacao : Nat) : Nat := apresentacao + 30

/-- Source: DL 30/2021 [decreto] art. 39 n.º 12 (vigor 1900-01-01). A revision ordered by DGEG not submitted in time
suspends the exploration. -/
def suspensao39 (revisaoDeterminada : Bool) (prazo : Nat) (apresentadaEm : Option Nat) : Bool :=
  revisaoDeterminada && match apresentadaEm with
    | some t => decide (t > prazo)
    | none => true

/-- Subjects of a revision that turn silence into refusal (art. 39 n.º 15). -/
structure Revisao39 where
  metodosExploracao : Bool
  tratamentoMinerio : Bool
  gestaoResiduos : Bool
  segurancaSaude : Bool
  recuperacaoPaisagistica : Bool
  novasAreas : Bool

/-- Source: DL 30/2021 [decreto] art. 39 n.º 15 (vigor 1900-01-01). Revisions on these subjects are tacitly refused. -/
def revisaoSensivel39 (r : Revisao39) : Bool :=
  r.metodosExploracao || r.tratamentoMinerio || r.gestaoResiduos || r.segurancaSaude ||
    r.recuperacaoPaisagistica || r.novasAreas

/-- Source: DL 30/2021 [decreto] art. 39 n.º 13 (vigor 1900-01-01). Consulted entities have 30 days. -/
def fimPronuncia39 (consulta : Nat) : Nat := consulta + 30

/-- Source: DL 30/2021 [decreto] art. 39 n.ºs 15 e 16 (vigor 1900-01-01). Decision deadline: `dias` (30 for plan
revisions) from the end of the consultation, or from the DIA when AIA was determined. -/
def prazoDecisao39 (dias fimPronuncia : Nat) (emissaoDIA : Option Nat) : Nat :=
  (emissaoDIA.getD fimPronuncia) + dias

/-- Source: DL 30/2021 [decreto] art. 39 n.º 15 (vigor 1900-01-01). Outcome (true = granted): the express decision
within the deadline, otherwise tacit approval, except for the sensitive subjects (tacit refusal). -/
def decisaoTacita39 (r : Revisao39) (expressa : Option Bool) : Bool :=
  match expressa with
  | some b => b
  | none => !revisaoSensivel39 r

theorem silencio39_iff (r : Revisao39) : decisaoTacita39 r none = true ↔ revisaoSensivel39 r = false := by
  simp [decisaoTacita39]

/-! ## Art. 40 — work programme -/

/-- Source: DL 30/2021 [decreto] art. 40 n.º 2 (vigor 2021-05-08). Initial programme at most four years; later
ones (calendar years) at most three. -/
def duracaoValida40 (inicial : Bool) (anos : Nat) : Bool := if inicial then anos ≤ 4 else anos ≤ 3

/-- Source: DL 30/2021 [decreto] art. 40 n.º 3 (vigor 2021-05-08). Filing date unless DGEG fixes another: annual
programmes by 1 November of the previous year, others by 1 October of the year before the period. -/
def dataApresentacao40 (anual : Bool) (anoInicio : Nat) (fixadaDGEG : Option Date) : Date :=
  match fixadaDGEG with
  | some d => d
  | none => if anual then ⟨anoInicio - 1, 11, 1⟩ else ⟨anoInicio - 1, 10, 1⟩

/-- Multi-year programmes are due one month earlier than annual ones. -/
theorem plurianual40_antes (y : Nat) : dataApresentacao40 false y none < dataApresentacao40 true y none := by
  show Date.key _ < Date.key _
  simp [dataApresentacao40, Date.key]

/-- Source: DL 30/2021 [decreto] art. 40 n.º 4 (vigor 2021-05-08). No exploration activity without an approved
work programme. -/
def podeExplorar40 (programaAprovado : Bool) : Bool := programaAprovado

/-- Source: DL 30/2021 [decreto] art. 40 n.º 8 (vigor 2021-05-08). Approval of the programme follows art. 39 n.º 15
with a 45-day period. -/
def prazoAprovacao40 (fimPronuncia : Nat) (emissaoDIA : Option Nat) : Nat := prazoDecisao39 45 fimPronuncia emissaoDIA

/-! ## Art. 42 — technical director -/

/-- Source: DL 30/2021 [decreto] art. 42 n.º 4 (vigor 1900-01-01). DGEG has 30 days to accept a replacement; the
outgoing director stays liable until then. -/
def fimResponsabilidade42 (comunicacao : Nat) : Nat := comunicacao + 30

/-- Source: DL 30/2021 [decreto] art. 42 n.º 5 (vigor 1900-01-01). More than three months without a director is a
ground for resolution, with or without activity. -/
def resolucao42 (mesesSemDiretor : Nat) : Bool := mesesSemDiretor > 3

/-- Source: DL 30/2021 [decreto] art. 42 n.º 6 (vigor 1900-01-01). Cessation or replacement is communicated within
five days; functions cannot start before DGEG accepts the designation. -/
def comunicacaoTempestiva42 (cessacao comunicacao : Nat) : Bool := comunicacao ≤ cessacao + 5

/-- Source: DL 30/2021 [decreto] art. 42 n.º 6 (vigor 1900-01-01). Start of functions requires prior acceptance. -/
def podeIniciarFuncoes42 (designacaoAceite : Bool) : Bool := designacaoAceite

/-! ## Art. 43 — authorised suspension -/

/-- Source: DL 30/2021 [decreto] art. 43 n.º 2 e) (vigor 1900-01-01). A reserve-building suspension requested for
more than two years needs a detailed economic justification. -/
def justificacaoEconomica43 (paraReserva : Bool) (mesesPedidos : Nat) : Bool := paraReserva && mesesPedidos > 24

/-- Source: DL 30/2021 [decreto] art. 43 n.º 3 (vigor 1900-01-01). DGEG decides within 60 days of having all the
information. -/
def prazoDecisao43 (informacaoCompleta : Nat) : Nat := informacaoCompleta + 60

/-- Source: DL 30/2021 [decreto] art. 43 n.º 4 (vigor 1900-01-01). Renewal requested by 1 November. -/
def dataRenovacao43 (ano : Nat) : Date := ⟨ano, 11, 1⟩

/-- Source: DL 30/2021 [decreto] art. 43 n.º 5 (vigor 1900-01-01). Total suspension at most five years, unless
imposed by force majeure recognised by DGEG. -/
def suspensaoAdmissivel43 (mesesTotal : Nat) (forcaMaior : Bool) : Bool := forcaMaior || mesesTotal ≤ 60

/-- Source: DL 30/2021 [decreto] art. 43 n.º 6 (vigor 1900-01-01). Suspension and resumption are reported to the
AIA authority within 10 days if the exploration underwent AIA. -/
def comunicacaoAIA43 (aia : Bool) (evento : Nat) : Option Nat := if aia then some (evento + 10) else none

/-! ## Art. 47 — termination by agreement or resolution -/

/-- Breaches listed in art. 47 n.º 3. -/
structure Incumprimento47 where
  providenciasUrgentes : Bool  -- a)
  garantia : Bool              -- b)
  inicioTrabalhos : Bool       -- c)
  suspensaoIlicita : Bool      -- d)
  programas : Bool             -- e)
  trabalhosForaPlano : Bool    -- f)
  encargos : Bool              -- g)
  mesesSemDiretorAceite : Nat  -- h)
  medidasDIA : Bool            -- i)

/-- Source: DL 30/2021 [decreto] art. 47 n.º 3 (vigor 2022-01-13). Breach grounding resolution (non-exhaustive:
`outro` covers other breaches of legal or contractual duties). h) more than three months without an accepted
director. -/
def fundamentoResolucao47 (x : Incumprimento47) (outro : Bool) : Bool :=
  x.providenciasUrgentes || x.garantia || x.inicioTrabalhos || x.suspensaoIlicita || x.programas ||
    x.trabalhosForaPlano || x.encargos || decide (x.mesesSemDiretorAceite > 3) || x.medidasDIA || outro

/-- Art. 42 n.º 5 is covered by art. 47 n.º 3 h): a period without any director is a period without an accepted one. -/
theorem resolucao42_implica_47h (semDiretor : Nat) (x : Incumprimento47) (outro : Bool)
    (hle : semDiretor ≤ x.mesesSemDiretorAceite) (h : resolucao42 semDiretor = true) :
    fundamentoResolucao47 x outro = true := by
  simp only [resolucao42, decide_eq_true_eq] at h
  have : x.mesesSemDiretorAceite > 3 := by omega
  simp [fundamentoResolucao47, this]

/-- Source: DL 30/2021 [decreto] art. 47 n.º 6 (vigor 2022-01-13). The hearing period is never below 30 days. -/
def audienciaValida47 (prazo : Nat) : Bool := 30 ≤ prazo

/-- Source: DL 30/2021 [decreto] art. 47 n.ºs 8 e 9 (vigor 2022-01-13). Assets may stay affected to the concession
for two years after resolution (or for a new concessionaire). -/
def fimAfetacao47 (resolucao : Date) : Date := addYears resolucao 2

/-- Source: DL 30/2021 [decreto] art. 47 n.º 10 (vigor 2022-01-13). The new concessionaire proposes the purchase
within 60 days of the contract. -/
def prazoProposta47 (outorga : Nat) : Nat := outorga + 60

/-! ## Art. 48 — redemption -/

/-- Source: DL 30/2021 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Grounds: public interest or coercive
integration of concessions (art. 37). -/
def resgatePossivel48 (interessePublico integracaoCoerciva : Bool) : Bool := interessePublico || integracaoCoerciva

/-- Source: DL 30/2021 [decreto] art. 48 n.º 4 (vigor 1900-01-01). Indemnity = real estate (expropriation code) +
movables (book value) + lost profits = 4 × the average net profit of the three previous years. Exact, in thirds of
a cent. -/
def indemnizacao48x3 (imoveis moveis p1 p2 p3 : Cents) : Int :=
  3 * (imoveis + moveis) + 4 * (p1 + p2 + p3)

/-- With an average loss, the literal formula falls below the asset value (no floor at zero in the text). -/
theorem indemnizacao48_abaixo_bens (imoveis moveis p1 p2 p3 : Cents) (h : p1 + p2 + p3 < 0) :
    indemnizacao48x3 imoveis moveis p1 p2 p3 < 3 * (imoveis + moveis) := by
  unfold indemnizacao48x3; simp only [Cents] at *; omega

/-! ## Art. 51 — disaffection of mining annexes -/

/-- An operation on a mining annex. -/
inductive Operacao51 | oneracao (aFavorEntidadeFinanceira : Bool) | transmissao | alienacao
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Prior disaffection is needed, except for
encumbrances in favour of financial entities. -/
def precisaDesafetacao51 : Operacao51 → Bool
  | .oneracao fin => !fin
  | _ => true

/-- Source: DL 30/2021 [decreto] art. 51 n.ºs 3 e 4 (vigor 1900-01-01). Additional elements once within 20 days;
consultation within 10 days of receiving them. -/
def tramitacaoValida51 (rececao : Nat) (pedidoElementos : Option Nat) (rececaoElementos : Nat)
    (consulta : Option Nat) : Bool :=
  (match pedidoElementos with | some p => decide (p ≤ rececao + 20) | none => true) &&
  (match consulta with | some c => decide (c ≤ rececaoElementos + 10) | none => true)

/-- Source: DL 30/2021 [decreto] art. 51 n.º 5 (vigor 1900-01-01). Proposal within 30 days of the end of the
entities' 30-day period, or of the deadline for the elements if no consultation. -/
def prazoProposta51 (fimPrazoElementos : Nat) (consulta : Option Nat) : Nat :=
  match consulta with
  | some c => c + 30 + 30
  | none => fimPrazoElementos + 30

/-- With a timely consultation the proposal is due at most 70 days after the elements arrive. -/
theorem proposta51_le70 (rececao rececaoElementos fimPrazoElementos c : Nat) (p : Option Nat)
    (h : tramitacaoValida51 rececao p rececaoElementos (some c) = true) :
    prazoProposta51 fimPrazoElementos (some c) ≤ rececaoElementos + 70 := by
  cases p <;> simp_all [tramitacaoValida51, prazoProposta51] <;> omega

/-! ## Art. 55 / 56 — servitudes and authorisations -/

/-- Source: DL 30/2021 [decreto] art. 55 n.º 3 (vigor 1900-01-01). Servitudes last at most seven years, unless the
owner consents to continued use. -/
def servidaoPermitida55 (anos : Nat) (consentimento : Bool) : Bool := anos ≤ 7 || consentimento

/-- Source: DL 30/2021 [decreto] art. 55 n.º 4 (vigor 1900-01-01). Lapse 30 days after the contract ends; one year
if a concession has been requested. -/
def caducidadeServidao55 (extincao : Date) (pedidoConcessao : Bool) : Date :=
  if pedidoConcessao then addYears extincao 1 else extincao.addDays 30

/-- Source: DL 30/2021 [decreto] art. 56 n.º 1 (vigor 1900-01-01). For art. 55 n.ºs 7 and 9, no decision within 30
days of the request means authorisation as requested. -/
def autorizacaoTacita56 (apresentacao : Nat) (decisaoEm : Option Nat) : Bool :=
  match decisaoEm with
  | some t => decide (t > apresentacao + 30)
  | none => true

/-! ## Art. 60 — guarantee -/

/-- 10 million euros in cents. Source: DL 30/2021 [decreto] art. 60 n.º 4 (vigor 1900-01-01). Guarantee ceiling. -/
def tetoGarantia60 : Cents := 1000000000

/-- Source: DL 30/2021 [decreto] art. 60 n.º 4 (vigor 1900-01-01). Guarantee: 2 % of the investment when the
contract states it, capped at 10 M€; otherwise the value fixed by DGEG (units 10⁻⁵ cent). -/
def garantia60 (investimento : Option Cents) (fixadaDGEG : Cents) : Int :=
  match investimento with
  | some v => min (scaled v 2000) (tetoGarantia60 * 100000)
  | none => fixadaDGEG * 100000

/-- The cap binds exactly for investments above 500 M€. -/
theorem garantia60_teto_iff (v : Cents) :
    garantia60 (some v) 0 < scaled v 2000 ↔ v > 50000000000 := by
  simp only [garantia60, scaled, tetoGarantia60, Cents] at *
  rw [Int.min_def]; split <;> omega

/-- Source: DL 30/2021 [decreto] art. 60 n.ºs 5, 7, 9, 10 (vigor 1900-01-01). Resolution trigger: guarantee not
restored within 30 days of a payment, reinforcement not made by the fixed date, or no new guarantee three months
before the end of its term (`fimGarantia` minus 3 months, month index). -/
def resolucaoGarantia60 (pagamento reposicao : Option Nat) (reforcoEmFalta : Bool)
    (mesFim mesNova : Nat) : Bool :=
  (match pagamento, reposicao with
    | some p, some r => decide (r > p + 30)
    | some _, none => true
    | none, _ => false) ||
  reforcoEmFalta || decide (mesNova + 3 > mesFim)

/-! ## Art. 62 — mining charges -/

/-- Conditions of art. 62 n.º 3. -/
structure Condicoes62 where
  dominaTratamento : Bool        -- a)
  dominadoPorTratamento : Bool   -- b)
  terceiroDominaAmbos : Bool     -- c)
  anosAprovisionamento : Nat     -- d) duration of the supply contract
  maioriaAlienada : Bool         -- d) majority of the ore secured

/-- Source: DL 30/2021 [decreto] art. 62 n.ºs 1, 3 e 4 (vigor 1900-01-01). Negotiation floor: 3 % of the
pit-mouth value, 2 % while one of the n.º 3 conditions holds (d: contract over 10 years assuring the majority of
the ore); when the condition ceases, 3 % again (n.º 4). -/
def taxaMinima62 (c : Condicoes62) : Rate :=
  if c.dominaTratamento || c.dominadoPorTratamento || c.terceiroDominaAmbos ||
      (decide (c.anosAprovisionamento > 10) && c.maioriaAlienada) then 2000 else 3000

/-- A ten-year supply contract does not qualify ("superior a 10 anos"). -/
theorem dez_anos_nao_qualifica :
    taxaMinima62 ⟨false, false, false, 10, true⟩ = 3000 ∧ taxaMinima62 ⟨false, false, false, 11, true⟩ = 2000 := by
  decide

/-- Calculation method of art. 62 n.º 7. -/
inductive Metodo62 | cotacao | precoReferencia | vendas
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 62 n.º 7 (vigor 1900-01-01). a) needs an international quotation, b) a DGEG
reference price; c) (sales) only if neither exists. -/
def metodoAdmissivel62 (temCotacao temPrecoRef : Bool) : Metodo62 → Bool
  | .cotacao => temCotacao
  | .precoReferencia => temPrecoRef
  | .vendas => !temCotacao && !temPrecoRef

/-- Source: DL 30/2021 [decreto] art. 62 n.º 5 (vigor 1900-01-01). Deductions (treatment, processing, storage,
transport) up to 5 % (of the gross value: reading); method b) admits none (n.º 7 b)). -/
def deducaoValida62 (m : Metodo62) (bruto deducao : Cents) : Prop :=
  0 ≤ deducao ∧ (if m = .precoReferencia then deducao = 0 else 100 * deducao ≤ 5 * bruto)

/-- Source: DL 30/2021 [decreto] art. 62 n.º 7 (vigor 1900-01-01). Minimum yearly charge of one deposit: the floor
rate on the gross value net of admissible deductions (units 10⁻⁵ cent). -/
def encargoMinimo62 (c : Condicoes62) (bruto deducao : Cents) : Int := scaled (bruto - deducao) (taxaMinima62 c)

/-- Source: DL 30/2021 [decreto] art. 62 n.º 8 (vigor 1900-01-01). Several deposits: sum of the individual charges. -/
def encargoTotal62 (ds : List Int) : Int := ds.foldr (· + ·) 0

/-- With admissible deductions the floor is at least 95 % of the nominal rate on the gross value: 2,85 % (or
1,9 % under n.º 3). -/
theorem encargoMinimo62_ge (c : Condicoes62) (m : Metodo62) (bruto deducao : Cents)
    (hb : 0 ≤ bruto) (h : deducaoValida62 m bruto deducao) :
    20 * encargoMinimo62 c bruto deducao ≥ 19 * scaled bruto (taxaMinima62 c) := by
  unfold deducaoValida62 at h
  unfold encargoMinimo62 scaled taxaMinima62
  split at h <;> split <;> (simp only [Cents] at *; omega)

/-- Source: DL 30/2021 [decreto] art. 62 n.º 9 (vigor 1900-01-01). Accounts and calculation proposal due by the end
of May. -/
def dataEntrega62 (ano : Nat) : Date := ⟨ano, 5, 31⟩

/-- Source: DL 30/2021 [decreto] art. 62 n.º 10 (vigor 1900-01-01). Exemption, literal reading: taxable amount
"inferior em 150 %" of the charge, i.e. below charge − 1,5 × charge. -/
def isento62Literal (materiaColetavel encargo : Int) : Prop := 2 * materiaColetavel < 2 * encargo - 3 * encargo

/-- Source: DL 30/2021 [decreto] art. 62 n.º 10 (vigor 1900-01-01). Exemption, corrective reading: taxable amount
below 150 % of the charge. -/
def isento62Corretiva (materiaColetavel encargo : Int) : Prop := 2 * materiaColetavel < 3 * encargo

/-- Finding: art. 62 n.º 10 has a writing error, the preposition «em». The theorem proves that the
printed words admit no non-negative taxable amount; it is not claimed that the exemption never
applies. -/
theorem isento62_literal_vazio (mc enc : Int) (hmc : 0 ≤ mc) (henc : 0 ≤ enc) : ¬ isento62Literal mc enc := by
  unfold isento62Literal; omega

/-- Why the error matters: with a limit of 150 % of the charge, a zero taxable amount and a positive
charge exempt; with the printed words they do not. -/
theorem isento62_leituras_diferem : isento62Corretiva 0 1 ∧ ¬ isento62Literal 0 1 := by
  unfold isento62Corretiva isento62Literal; omega

/-! ## Art. 63 — allocation of the mining charges -/

/-- Source: DL 30/2021 [decreto] art. 63 n.ºs 1 e 4 (vigor 2022-01-13). Allocation of a charge `enc`: municipal
amount between one third and one half; recycling amount up to one third (when justified); the rest to the State
(Fundo dos Recursos Geológicos). -/
def afetacaoValida63 (enc municipio reciclagem : Int) : Prop :=
  enc ≤ 3 * municipio ∧ 2 * municipio ≤ enc ∧ 0 ≤ reciclagem ∧ 3 * reciclagem ≤ enc

/-- Source: DL 30/2021 [decreto] art. 63 n.º 1 (vigor 2022-01-13). The State's remainder. -/
def receitaEstado63 (enc municipio reciclagem : Int) : Int := enc - municipio - reciclagem

/-- Both maxima together are admissible and the State keeps at least one sixth: n.º 6 adds no permission. -/
theorem afetacao63_compativel (enc m r : Int) (h : afetacaoValida63 enc m r) :
    enc ≤ 6 * receitaEstado63 enc m r := by
  unfold afetacaoValida63 at h; unfold receitaEstado63; omega

/-! ## Art. 69 — contra-ordenações -/

/-- Class of offence. -/
inductive Classe69 | muitoGrave | grave | leve
  deriving DecidableEq, Repr

/-- Kind of offender. -/
inductive Pessoa69 | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 69 n.ºs 1 a 3 (vigor 2021-05-08). Coima frames in cents (min, max). -/
def moldura69 : Classe69 → Pessoa69 → Nat × Nat
  | .muitoGrave, .singular => (150000, 350000)
  | .muitoGrave, .coletiva => (1500000, 4400000)
  | .grave, .singular => (100000, 300000)
  | .grave, .coletiva => (1000000, 3000000)
  | .leve, .singular => (80000, 250000)
  | .leve, .coletiva => (500000, 2000000)

/-- Source: DL 30/2021 [decreto] art. 69 n.ºs 4 e 5 (vigor 2021-05-08). Admissible coima: negligence halves both
limits (n.º 4); attempt is specially attenuated (RGCO art. 18 n.º 3, halving). -/
def coimaAdmissivel69 (cl : Classe69) (p : Pessoa69) (negligencia tentativa : Bool) (x : Nat) : Prop :=
  let (lo, hi) := moldura69 cl p
  if negligencia || tentativa then Law.Coimas.attenAllows lo hi x else lo ≤ x ∧ x ≤ hi

/-- Frames grow with the class, at both ends, for both kinds of offender. -/
theorem molduras69_ordenadas : ∀ p,
    (moldura69 .leve p).1 < (moldura69 .grave p).1 ∧ (moldura69 .grave p).1 < (moldura69 .muitoGrave p).1 ∧
    (moldura69 .leve p).2 < (moldura69 .grave p).2 ∧ (moldura69 .grave p).2 < (moldura69 .muitoGrave p).2 := by
  intro p; cases p <;> decide

/-- Alíneas of art. 69 referred to below. -/
inductive Alinea69 | n1d_art32n3b | n2e_suspensaoNaoAutorizada
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 69 n.ºs 1 d) e 2 e) (vigor 2021-05-08). n.º 1 d) covers breaches of art. 32
n.º 3 b) (keeping the mine working unless the suspension was authorised): muito grave; n.º 2 e) covers unauthorised
suspension (arts. 43, 44): grave. -/
def classe69 : Alinea69 → Classe69
  | .n1d_art32n3b => .muitoGrave
  | .n2e_suspensaoNaoAutorizada => .grave

/-- Source: DL 30/2021 [decreto] art. 69 n.ºs 1 d) e 2 e) (vigor 2021-05-08). Which alíneas an unauthorised
suspension by a concessionaire fulfils. -/
def alineasSuspensao69 (suspensaoNaoAutorizada : Bool) : List Alinea69 :=
  if suspensaoNaoAutorizada then [.n1d_art32n3b, .n2e_suspensaoNaoAutorizada] else []

/-- Finding that depends on the reading: if an unauthorized suspension fulfils both alíneas, their
frames disagree: for a legal person 12 000 € is admissible only as grave, 40 000 € only as muito
grave. No defect if art. 69 n.º 2 e) is the special rule. -/
theorem suspensao_dupla_qualificacao :
    alineasSuspensao69 true = [.n1d_art32n3b, .n2e_suspensaoNaoAutorizada] ∧
    coimaAdmissivel69 (classe69 .n2e_suspensaoNaoAutorizada) .coletiva false false 1200000 ∧
    ¬ coimaAdmissivel69 (classe69 .n1d_art32n3b) .coletiva false false 1200000 ∧
    coimaAdmissivel69 (classe69 .n1d_art32n3b) .coletiva false false 4000000 ∧
    ¬ coimaAdmissivel69 (classe69 .n2e_suspensaoNaoAutorizada) .coletiva false false 4000000 := by
  simp [alineasSuspensao69, coimaAdmissivel69, classe69, moldura69]

/-- A negligent offence and an intentional attempt have the same admissible range. -/
theorem negligencia_igual_tentativa69 (cl : Classe69) (p : Pessoa69) (x : Nat) :
    coimaAdmissivel69 cl p true false x ↔ coimaAdmissivel69 cl p false true x := by
  simp [coimaAdmissivel69]

end Law.Acts.DL_30_2021.P020
